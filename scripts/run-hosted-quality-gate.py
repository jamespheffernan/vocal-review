#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import glob
import hashlib
import json
import os
from pathlib import Path
import select
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MATRIX = ROOT / "docs/coach/eval-local/openrouter-repeat-all-golden-shortlist-matrix.json"
DEFAULT_MANIFEST = ROOT / "Fixtures/golden-opsets/corpus-manifest.json"
DEFAULT_CACHE_DIR = ROOT / ".cache/vocal-review-eval/hosted-quality-gate"
DEFAULT_THRESHOLD = 0.8
DEFAULT_TRIALS = 5

PROMPT_AND_SCHEMA_DEPS = [
  ROOT / "docs/coach/coach-system-prompt-v5.txt",
  ROOT / "docs/coach/turn-module-review-opening.txt",
  ROOT / "docs/coach/turn-module-inbox-processing.txt",
  ROOT / "VocalReviewIntegrations/LLM/GoldenEditExemplarSelector.swift",
  ROOT / "VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift",
  ROOT / "VocalReviewIntegrations/LLM/OpenRouterRequestPolicy.swift",
  ROOT / "VocalReviewIntegrations/LLM/SubmitTurnJSONSchema.swift",
]


def main() -> int:
  args = parse_args()
  matrix_path = resolve_path(args.matrix)
  manifest_path = resolve_path(args.manifest)
  output_json, output_md = output_paths(args)

  try:
    matrix_config = load_json(matrix_path)
    validate_matrix_config(matrix_path, matrix_config)
    manifest = load_json(manifest_path)
    validate_manifest(manifest_path, manifest)
    trials = args.trials or int(matrix_config.get("trials", DEFAULT_TRIALS))
    binary = find_replay_binary(args.replay_binary)
    if binary is None:
      raise FileNotFoundError(
        "VocalReviewReplay binary not found. Build it first with "
        "xcodebuild -project VocalReview.xcodeproj -scheme VocalReviewReplay -configuration Debug build."
      )
    replay_binary = replay_binary_metadata(binary)
    cache_key, cache_payload = build_cache_key(
      matrix_path=matrix_path,
      matrix_config=matrix_config,
      manifest_path=manifest_path,
      manifest=manifest,
      trials=trials,
      threshold=args.semantic_pass_rate_threshold,
      deterministic_policy_mode=args.deterministic_policy_mode,
      exemplar_count=args.exemplar_count,
      replay_binary=replay_binary,
    )
  except Exception as error:
    print(f"FAIL hosted quality gate setup: {error}", file=sys.stderr)
    return 2

  cache_dir = resolve_path(args.cache_dir)
  cache_entry = cache_dir / cache_key
  cached_json = cache_entry / "matrix.json"
  cached_md = cache_entry / "matrix.md"
  cached_meta = cache_entry / "metadata.json"

  if args.print_cache_key:
    print_cache_key(cache_key, cache_payload)
    return 0

  if args.dry_run:
    credential_source, _, credential_error = openrouter_credential_source(binary)
    if credential_source is None:
      print(
        "FAIL hosted quality gate setup: OPENROUTER_API_KEY is required in the environment "
        "or in the Vocal Review credential store.",
        file=sys.stderr,
      )
      if credential_error:
        print(credential_error, file=sys.stderr)
      return 2
    print("PASS hosted quality gate setup check")
    print(f"cache-key: {cache_key}")
    print(f"matrix: {path_for_report(matrix_path)}")
    print(f"manifest: {path_for_report(manifest_path)}")
    print(f"trials: {trials}")
    print(f"deterministic-policy-mode: {args.deterministic_policy_mode}")
    print(f"openrouter-exemplar-count: {args.exemplar_count}")
    print(f"replay-binary: {replay_binary['path']}")
    print(f"replay-binary-sha256: {replay_binary['sha256']}")
    print(f"credential-source: {credential_source}")
    print_cache_status(cached_json, cached_md, cached_meta, args.reuse_failure_cache)
    return 0

  if not args.refresh_cache:
    try:
      cached_entry_status = read_cache_entry(cached_json, cached_md, cached_meta)
    except Exception as error:
      cached_entry_status = None
      print(f"SKIP hosted quality gate cache read: {error}", file=sys.stderr)
    if cached_entry_status is not None:
      metadata, result_summary = cached_entry_status
      allowed, reason = cache_entry_allowed(result_summary, args.reuse_failure_cache)
      if allowed:
        copy_outputs(cached_json, cached_md, output_json, output_md)
        return_code = safe_int(metadata.get("returnCode"), 0)
        status = "PASS" if return_code == 0 else "FAIL"
        print(f"{status} hosted quality gate cache hit: {cache_key}")
        print(f"cache-outcome: {result_summary['cacheOutcome']}")
        print_outputs(output_json, output_md)
        return return_code
      print(f"SKIP hosted quality gate cache hit: {cache_key} ({reason})")

  if args.cache_only:
    print(f"FAIL hosted quality gate cache miss: {cache_key}", file=sys.stderr)
    return 2

  credential_source, credential_environment, credential_error = openrouter_credential_source(binary)
  if credential_source is None:
    print(
      "FAIL hosted quality gate: OPENROUTER_API_KEY is required in the environment "
      "or in the Vocal Review credential store.",
      file=sys.stderr,
    )
    if credential_error:
      print(credential_error, file=sys.stderr)
    return 2

  with tempfile.TemporaryDirectory(prefix="hosted-quality-gate-") as tmp:
    tmpdir = Path(tmp)
    tmp_json = tmpdir / "matrix.json"
    tmp_md = tmpdir / "matrix.md"
    command = [
      str(binary),
      "matrix",
      "--models-file",
      path_for_command(matrix_path),
      "--all-golden",
      "--trials",
      str(trials),
      "--semantic-pass-rate-threshold",
      str(args.semantic_pass_rate_threshold),
      "--deterministic-policy-mode",
      args.deterministic_policy_mode,
      "--require-semantic-pass",
      "--output",
      str(tmp_json),
      "--markdown",
      str(tmp_md),
    ]
    print("hosted-quality-gate-start")
    print(f"cache-key: {cache_key}")
    print(f"trials: {trials}")
    print(f"deterministic-policy-mode: {args.deterministic_policy_mode}")
    print(f"openrouter-exemplar-count: {args.exemplar_count}")
    print(f"replay-binary: {replay_binary['path']}")
    print(f"replay-binary-sha256: {replay_binary['sha256']}")
    print(f"credential-source: {credential_source}")
    print("command: " + " ".join(command))
    replay_environment = dict(credential_environment or {})
    replay_environment["VOCAL_REVIEW_OPENROUTER_EXEMPLAR_COUNT"] = str(args.exemplar_count)
    result = run_command(command, args.timeout_seconds, replay_environment)

    artifacts_exist = tmp_json.exists() and tmp_md.exists()
    if artifacts_exist:
      copy_outputs(tmp_json, tmp_md, output_json, output_md)
      try:
        result_summary = summarize_matrix_result(load_json(tmp_json), safe_int(result["returnCode"], 2))
      except Exception as error:
        result["returnCode"] = 2
        result["stderr"] = append_stderr(result["stderr"], f"matrix artifact classification failed: {error}")
        result_summary = {
          "cacheOutcome": "unclassified_failure",
          "cacheableByDefault": False,
          "returnCode": 2,
          "rows": 0,
          "verdicts": 0,
          "providerErrors": 0,
          "providerErrorClasses": [],
          "semanticFailedRows": 0,
          "failedVerdicts": 0,
          "finalStateFailures": 0,
        }
      allowed, reason = cache_entry_allowed(result_summary, args.reuse_failure_cache)
      if allowed:
        cache_entry.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(tmp_json, cached_json)
        shutil.copyfile(tmp_md, cached_md)
        metadata = {
          "cacheKey": cache_key,
          "cacheOutcome": result_summary["cacheOutcome"],
          "cachePolicy": {
            "cacheableByDefault": result_summary["cacheableByDefault"],
            "reuseFailureCache": args.reuse_failure_cache,
          },
          "createdAt": now_stamp(),
          "returnCode": result["returnCode"],
          "command": command,
          "matrix": path_for_report(matrix_path),
          "manifest": path_for_report(manifest_path),
          "trials": trials,
          "semanticPassRateThreshold": args.semantic_pass_rate_threshold,
          "deterministicPolicyMode": args.deterministic_policy_mode,
          "openRouterExemplarCount": args.exemplar_count,
          "credentialSource": credential_source,
          "replayBinary": replay_binary,
          "dependencies": cache_payload["dependencies"],
          "resultSummary": result_summary,
        }
        cached_meta.write_text(json.dumps(metadata, indent=2, sort_keys=True) + "\n", encoding="utf-8")
      else:
        print(f"SKIP hosted quality gate cache write: {reason}")
    elif result["returnCode"] == 0:
      result["returnCode"] = 2
      result["stderr"] = "matrix command exited 0 but did not write JSON and Markdown artifacts"

    if result["returnCode"] == 0:
      print(f"PASS hosted quality gate: {cache_key}")
    else:
      print(f"FAIL hosted quality gate: {cache_key}", file=sys.stderr)
      if result["stderr"]:
        print(result["stderr"][-1200:], file=sys.stderr)
    print_outputs(output_json, output_md)
    return int(result["returnCode"])


def parse_args() -> argparse.Namespace:
  parser = argparse.ArgumentParser(description="Run the full-corpus hosted Vocal Review quality gate with cache keys.")
  parser.add_argument("--matrix", default=str(DEFAULT_MATRIX))
  parser.add_argument("--manifest", default=str(DEFAULT_MANIFEST))
  parser.add_argument("--trials", type=int)
  parser.add_argument("--semantic-pass-rate-threshold", type=float, default=DEFAULT_THRESHOLD)
  parser.add_argument("--deterministic-policy-mode", choices=["enabled", "disabled"], default="enabled")
  parser.add_argument("--output-json")
  parser.add_argument("--output-md")
  parser.add_argument("--replay-binary")
  parser.add_argument("--cache-dir", default=str(DEFAULT_CACHE_DIR))
  parser.add_argument("--refresh-cache", action="store_true")
  parser.add_argument("--cache-only", action="store_true")
  parser.add_argument("--print-cache-key", action="store_true")
  parser.add_argument("--dry-run", "--setup-check", dest="dry_run", action="store_true")
  parser.add_argument(
    "--exemplar-count",
    type=int,
    default=None,
    help="Number of non-held-out golden edit examples to inject into the OpenRouter edit lane. Use 0 to disable.",
  )
  parser.add_argument(
    "--reuse-failure-cache",
    action="store_true",
    help="Allow cached provider-error or unclassified failed artifacts to satisfy the gate.",
  )
  parser.add_argument("--timeout-seconds", type=int, default=3600)
  args = parser.parse_args()
  if args.exemplar_count is None:
    args.exemplar_count = environment_int("VOCAL_REVIEW_OPENROUTER_EXEMPLAR_COUNT", 0)
  if args.exemplar_count < 0:
    parser.error("--exemplar-count must be zero or a positive integer")
  return args


def resolve_path(value: str | Path) -> Path:
  path = Path(value)
  return path if path.is_absolute() else ROOT / path


def output_paths(args: argparse.Namespace) -> tuple[Path, Path]:
  stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H-%M-%SZ")
  output_json = resolve_path(args.output_json) if args.output_json else ROOT / f"docs/review-artifacts/{stamp}-hosted-quality-gate.json"
  output_md = resolve_path(args.output_md) if args.output_md else output_json.with_suffix(".md")
  return output_json, output_md


def build_cache_key(
  matrix_path: Path,
  matrix_config: dict[str, Any],
  manifest_path: Path,
  manifest: dict[str, Any],
  trials: int,
  threshold: float,
  deterministic_policy_mode: str,
  exemplar_count: int,
  replay_binary: dict[str, Any],
) -> tuple[str, dict[str, Any]]:
  dependencies = dependency_hashes(matrix_path, manifest_path, manifest)
  key_payload = {
    "version": 3,
    "matrix": canonical_json(matrix_config),
    "models": matrix_config.get("models", []),
    "policies": matrix_config.get("policies", []),
    "spokenModel": matrix_config.get("spokenModel"),
    "trials": trials,
    "semanticPassRateThreshold": threshold,
    "deterministicPolicyMode": deterministic_policy_mode,
    "openRouterExemplarCount": exemplar_count,
    "replayBinary": {
      "sha256": replay_binary["sha256"],
    },
    "dependencies": dependencies,
  }
  report_payload = dict(key_payload)
  report_payload["replayBinary"] = replay_binary
  raw = canonical_json(key_payload).encode("utf-8")
  return hashlib.sha256(raw).hexdigest(), report_payload


def dependency_hashes(matrix_path: Path, manifest_path: Path, manifest: dict[str, Any]) -> list[dict[str, str]]:
  paths: list[Path] = [matrix_path, manifest_path]
  for entry in manifest.get("fixtures", []):
    if not isinstance(entry, dict) or not entry.get("path"):
      continue
    paths.append(resolve_path(entry["path"]))
  paths.extend(PROMPT_AND_SCHEMA_DEPS)

  unique_paths = sorted({path.resolve() for path in paths}, key=lambda path: str(path))
  dependencies: list[dict[str, str]] = []
  for path in unique_paths:
    if not path.exists():
      raise FileNotFoundError(f"cache dependency missing: {path_for_report(path)}")
    dependencies.append({
      "path": path_for_report(path),
      "sha256": sha256_file(path),
    })
  return dependencies


def sha256_file(path: Path) -> str:
  hasher = hashlib.sha256()
  with path.open("rb") as handle:
    for chunk in iter(lambda: handle.read(1024 * 1024), b""):
      hasher.update(chunk)
  return hasher.hexdigest()


def canonical_json(value: Any) -> str:
  return json.dumps(value, sort_keys=True, separators=(",", ":"))


def load_json(path: Path) -> dict[str, Any]:
  with path.open("r", encoding="utf-8") as handle:
    data = json.load(handle)
  if not isinstance(data, dict):
    raise ValueError(f"{path_for_report(path)} must contain a JSON object")
  return data


def validate_matrix_config(path: Path, config: dict[str, Any]) -> None:
  spoken_model = config.get("spokenModel")
  models = config.get("models")
  policies = config.get("policies")

  if not isinstance(spoken_model, str) or not spoken_model:
    raise ValueError(f"{path_for_report(path)} must define spokenModel")
  if not is_non_empty_string_list(models):
    raise ValueError(f"{path_for_report(path)} must define at least one model")
  if not is_non_empty_string_list(policies):
    raise ValueError(f"{path_for_report(path)} must define at least one policy")

  if "trials" in config and (not isinstance(config["trials"], int) or config["trials"] <= 0):
    raise ValueError(f"{path_for_report(path)} trials must be a positive integer")


def validate_manifest(path: Path, manifest: dict[str, Any]) -> None:
  fixtures = manifest.get("fixtures")
  if not isinstance(fixtures, list) or not fixtures:
    raise ValueError(f"{path_for_report(path)} must define at least one fixture")

  for index, fixture in enumerate(fixtures):
    if not isinstance(fixture, dict):
      raise ValueError(f"{path_for_report(path)} fixture {index + 1} must be an object")
    if not isinstance(fixture.get("id"), str) or not fixture["id"]:
      raise ValueError(f"{path_for_report(path)} fixture {index + 1} must define id")
    if not isinstance(fixture.get("path"), str) or not fixture["path"]:
      raise ValueError(f"{path_for_report(path)} fixture {fixture['id']} must define path")


def is_non_empty_string_list(value: Any) -> bool:
  return isinstance(value, list) and bool(value) and all(isinstance(item, str) and item for item in value)


def find_replay_binary(raw_path: str | None) -> Path | None:
  if raw_path:
    candidate = resolve_path(raw_path)
    return candidate if candidate.exists() and os.access(candidate, os.X_OK) else None

  env_path = os.environ.get("VOCAL_REVIEW_REPLAY_BIN")
  if env_path:
    candidate = resolve_path(env_path)
    return candidate if candidate.exists() and os.access(candidate, os.X_OK) else None

  pattern = str(Path.home() / "Library/Developer/Xcode/DerivedData/VocalReview-*/Build/Products/Debug/VocalReviewReplay")
  candidates = [Path(path) for path in glob.glob(pattern)]
  existing = [candidate for candidate in candidates if candidate.exists() and os.access(candidate, os.X_OK)]
  if not existing:
    return None
  return max(existing, key=lambda path: path.stat().st_mtime)


def replay_binary_metadata(path: Path) -> dict[str, Any]:
  resolved = path.resolve()
  stat = resolved.stat()
  modified = dt.datetime.fromtimestamp(stat.st_mtime, dt.timezone.utc)
  return {
    "path": path_for_report(resolved),
    "sha256": sha256_file(resolved),
    "sizeBytes": stat.st_size,
    "modifiedAt": modified.replace(microsecond=0).isoformat().replace("+00:00", "Z"),
  }


def print_cache_key(cache_key: str, cache_payload: dict[str, Any]) -> None:
  print(cache_key)
  replay_binary = cache_payload["replayBinary"]
  print(f"{replay_binary['sha256']}  {replay_binary['path']} (replay-binary)")
  for dep in cache_payload["dependencies"]:
    print(f"{dep['sha256']}  {dep['path']}")


def print_cache_status(cached_json: Path, cached_md: Path, cached_meta: Path, reuse_failure_cache: bool) -> None:
  try:
    cached_entry_status = read_cache_entry(cached_json, cached_md, cached_meta)
  except Exception as error:
    print(f"cache-status: unreadable ({error})")
    return

  if cached_entry_status is None:
    print("cache-status: miss")
    return

  metadata, result_summary = cached_entry_status
  allowed, reason = cache_entry_allowed(result_summary, reuse_failure_cache)
  status = "usable" if allowed else "skipped"
  print(f"cache-status: hit {status}")
  print(f"cache-outcome: {result_summary['cacheOutcome']}")
  print(f"cache-return-code: {safe_int(metadata.get('returnCode'), 0)}")
  if not allowed:
    print(f"cache-skip-reason: {reason}")


def read_cache_entry(cached_json: Path, cached_md: Path, cached_meta: Path) -> tuple[dict[str, Any], dict[str, Any]] | None:
  if not (cached_json.exists() and cached_md.exists() and cached_meta.exists()):
    return None

  metadata = load_json(cached_meta)
  raw_summary = metadata.get("resultSummary")
  if isinstance(raw_summary, dict) and "cacheOutcome" in raw_summary:
    result_summary = raw_summary
  else:
    result_summary = summarize_matrix_result(load_json(cached_json), safe_int(metadata.get("returnCode"), 0))
  return metadata, result_summary


def summarize_matrix_result(matrix_result: dict[str, Any], return_code: int) -> dict[str, Any]:
  raw_rows = matrix_result.get("rows")
  rows = raw_rows if isinstance(raw_rows, list) else []
  raw_verdicts = matrix_result.get("verdicts")
  verdicts = raw_verdicts if isinstance(raw_verdicts, list) else []

  if rows:
    provider_errors = sum(safe_int(row.get("providerErrors"), 0) for row in rows if isinstance(row, dict))
  else:
    provider_errors = sum_provider_errors(matrix_result)

  final_state_failures = sum(safe_int(row.get("finalStateFailures"), 0) for row in rows if isinstance(row, dict))
  semantic_failed_rows = [
    row for row in rows
    if isinstance(row, dict) and safe_int(row.get("semanticPassed"), 0) < safe_int(row.get("totalTurns"), 0)
  ]
  failed_verdicts = [
    verdict for verdict in verdicts
    if isinstance(verdict, dict) and verdict.get("passesHostedGate") is False
  ]
  provider_error_classes = sorted(collect_provider_error_classes(matrix_result))

  if provider_errors > 0:
    cache_outcome = "provider_failure"
  elif rows and return_code == 0:
    cache_outcome = "pass"
  elif rows:
    cache_outcome = "quality_failure"
  else:
    cache_outcome = "unclassified_failure"

  return {
    "cacheOutcome": cache_outcome,
    "cacheableByDefault": cache_outcome in {"pass", "quality_failure"},
    "returnCode": return_code,
    "rows": len(rows),
    "verdicts": len(verdicts),
    "providerErrors": provider_errors,
    "providerErrorClasses": provider_error_classes,
    "semanticFailedRows": len(semantic_failed_rows),
    "failedVerdicts": len(failed_verdicts),
    "finalStateFailures": final_state_failures,
  }


def collect_provider_error_classes(value: Any) -> set[str]:
  classes: set[str] = set()
  if isinstance(value, dict):
    raw_classes = value.get("providerErrorClasses")
    if isinstance(raw_classes, list):
      classes.update(item for item in raw_classes if isinstance(item, str) and item)
    for child in value.values():
      classes.update(collect_provider_error_classes(child))
  elif isinstance(value, list):
    for child in value:
      classes.update(collect_provider_error_classes(child))
  return classes


def sum_provider_errors(value: Any) -> int:
  if isinstance(value, dict):
    count = safe_int(value.get("providerErrors"), 0)
    return count + sum(sum_provider_errors(child) for child in value.values())
  if isinstance(value, list):
    return sum(sum_provider_errors(child) for child in value)
  return 0


def cache_entry_allowed(result_summary: dict[str, Any], reuse_failure_cache: bool) -> tuple[bool, str]:
  if result_summary.get("cacheableByDefault") is True:
    return True, "cacheable by default"
  if reuse_failure_cache:
    return True, "allowed by --reuse-failure-cache"

  outcome = result_summary.get("cacheOutcome", "unclassified_failure")
  if outcome == "provider_failure":
    return False, "provider-error result requires --reuse-failure-cache"
  return False, f"{outcome} result requires --reuse-failure-cache"


def safe_int(value: Any, default: int) -> int:
  try:
    return int(value)
  except (TypeError, ValueError):
    return default


def environment_int(name: str, default: int) -> int:
  raw_value = os.environ.get(name)
  if raw_value is None or raw_value == "":
    return default
  return safe_int(raw_value, default)


def append_stderr(existing: str, message: str) -> str:
  if existing:
    return existing.rstrip() + "\n" + message
  return message


def openrouter_credential_source(binary: Path) -> tuple[str | None, dict[str, str] | None, str | None]:
  try:
    result = subprocess.run(
      [str(binary), "check-setup", "--credential", "OPENROUTER_API_KEY"],
      cwd=ROOT,
      text=True,
      stdout=subprocess.PIPE,
      stderr=subprocess.PIPE,
      timeout=15,
      check=False,
    )
  except subprocess.TimeoutExpired:
    return None, None, "VocalReviewReplay check-setup timed out after 15s."
  if result.returncode != 0:
    detail = (result.stderr or result.stdout).strip()
    return None, None, detail or None

  fields = parse_setup_fields(result.stdout)
  credential_source = fields.get("credential-source")
  if credential_source == "environment:OPENROUTER_API_KEY":
    return credential_source, None, None

  service = fields.get("credential-service")
  account = fields.get("credential-account")
  if not service or not account:
    return None, None, "VocalReviewReplay check-setup did not report a credential service and account."

  credential_value, credential_error = read_keychain_credential(service, account)
  if credential_value is None:
    return None, None, credential_error
  return f"keychain:{service}/{account} via wrapper-env", {account: credential_value}, None


def parse_setup_fields(output: str) -> dict[str, str]:
  fields: dict[str, str] = {}
  for line in output.splitlines():
    if ":" not in line:
      continue
    key, value = line.split(":", 1)
    fields[key.strip()] = value.strip()
  return fields


def read_keychain_credential(service: str, account: str) -> tuple[str | None, str | None]:
  try:
    result = subprocess.run(
      ["security", "find-generic-password", "-s", service, "-a", account, "-w"],
      text=True,
      stdout=subprocess.PIPE,
      stderr=subprocess.PIPE,
      timeout=15,
      check=False,
    )
  except FileNotFoundError:
    return None, "macOS security CLI is required to read the Vocal Review Keychain credential."
  except subprocess.TimeoutExpired:
    return None, f"Keychain credential lookup timed out after 15s: {service}/{account}"

  if result.returncode != 0:
    detail = (result.stderr or result.stdout).strip()
    return None, detail or f"Keychain credential lookup failed: {service}/{account}"

  credential = result.stdout.strip()
  if not credential:
    return None, f"Keychain credential is empty: {service}/{account}"
  return credential, None


def run_command(command: list[str], timeout_seconds: int, environment: dict[str, str] | None = None) -> dict[str, Any]:
  output_lines: list[str] = []
  process_environment = os.environ.copy()
  if environment:
    process_environment.update(environment)
  process = subprocess.Popen(
    command,
    cwd=ROOT,
    env=process_environment,
    text=True,
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    bufsize=1,
  )
  assert process.stdout is not None
  deadline = time.monotonic() + timeout_seconds

  try:
    while True:
      if time.monotonic() > deadline:
        process.kill()
        remaining = process.stdout.read()
        if remaining:
          print(remaining, end="", flush=True)
          output_lines.append(remaining)
        return {
          "command": command,
          "returnCode": 124,
          "stdout": "".join(output_lines),
          "stderr": f"timed out after {timeout_seconds}s",
        }

      ready, _, _ = select.select([process.stdout], [], [], 0.2)
      if ready:
        line = process.stdout.readline()
        if line:
          print(line, end="", flush=True)
          output_lines.append(line)
          continue

      return_code = process.poll()
      if return_code is not None:
        remaining = process.stdout.read()
        if remaining:
          print(remaining, end="", flush=True)
          output_lines.append(remaining)
        return {
          "command": command,
          "returnCode": return_code,
          "stdout": "".join(output_lines),
          "stderr": "",
        }
  except KeyboardInterrupt:
    if process.poll() is None:
      process.send_signal(signal.SIGINT)
      try:
        process.wait(timeout=5)
      except subprocess.TimeoutExpired:
        process.kill()
    return {
      "command": command,
      "returnCode": 130,
      "stdout": "".join(output_lines),
      "stderr": "interrupted",
    }


def copy_outputs(source_json: Path, source_md: Path, output_json: Path, output_md: Path) -> None:
  output_json.parent.mkdir(parents=True, exist_ok=True)
  output_md.parent.mkdir(parents=True, exist_ok=True)
  shutil.copyfile(source_json, output_json)
  shutil.copyfile(source_md, output_md)


def path_for_command(path: Path) -> str:
  try:
    return str(path.resolve().relative_to(ROOT.resolve()))
  except ValueError:
    return str(path)


def path_for_report(path: Path) -> str:
  try:
    return str(path.resolve().relative_to(ROOT.resolve()))
  except ValueError:
    return str(path)


def now_stamp() -> str:
  return dt.datetime.now(dt.timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def print_outputs(output_json: Path, output_md: Path) -> None:
  print(f"JSON: {path_for_report(output_json)}")
  print(f"Markdown: {path_for_report(output_md)}")


if __name__ == "__main__":
  raise SystemExit(main())
