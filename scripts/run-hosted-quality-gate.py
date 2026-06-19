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
  ROOT / "docs/coach/coach-system-prompt-v4.txt",
  ROOT / "docs/coach/turn-module-inbox-processing.txt",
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
    manifest = load_json(manifest_path)
    trials = args.trials or int(matrix_config.get("trials", DEFAULT_TRIALS))
    cache_key, cache_payload = build_cache_key(
      matrix_path=matrix_path,
      matrix_config=matrix_config,
      manifest_path=manifest_path,
      manifest=manifest,
      trials=trials,
      threshold=args.semantic_pass_rate_threshold,
      deterministic_policy_mode=args.deterministic_policy_mode,
    )
  except Exception as error:
    print(f"FAIL hosted quality gate setup: {error}", file=sys.stderr)
    return 2

  if args.print_cache_key:
    print(cache_key)
    for dep in cache_payload["dependencies"]:
      print(f"{dep['sha256']}  {dep['path']}")
    return 0

  cache_dir = resolve_path(args.cache_dir)
  cache_entry = cache_dir / cache_key
  cached_json = cache_entry / "matrix.json"
  cached_md = cache_entry / "matrix.md"
  cached_meta = cache_entry / "metadata.json"

  if not args.refresh_cache and cached_json.exists() and cached_md.exists() and cached_meta.exists():
    metadata = load_json(cached_meta)
    copy_outputs(cached_json, cached_md, output_json, output_md)
    print(f"PASS hosted quality gate cache hit: {cache_key}")
    print_outputs(output_json, output_md)
    return int(metadata.get("returnCode", 0))

  if args.cache_only:
    print(f"FAIL hosted quality gate cache miss: {cache_key}", file=sys.stderr)
    return 2

  binary = find_replay_binary(args.replay_binary)
  if binary is None:
    print(
      "FAIL hosted quality gate: VocalReviewReplay binary not found. "
      "Build it first with xcodebuild -project VocalReview.xcodeproj -scheme VocalReviewReplay -configuration Debug build.",
      file=sys.stderr,
    )
    return 2

  credential_source = openrouter_credential_source()
  if credential_source is None:
    print(
      "FAIL hosted quality gate: OPENROUTER_API_KEY is required in the environment "
      "or in the Vocal Review Keychain item.",
      file=sys.stderr,
    )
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
    print(f"credential-source: {credential_source}")
    print("command: " + " ".join(command))
    result = run_command(command, args.timeout_seconds)

    artifacts_exist = tmp_json.exists() and tmp_md.exists()
    if artifacts_exist:
      copy_outputs(tmp_json, tmp_md, output_json, output_md)
      cache_entry.mkdir(parents=True, exist_ok=True)
      shutil.copyfile(tmp_json, cached_json)
      shutil.copyfile(tmp_md, cached_md)
      metadata = {
        "cacheKey": cache_key,
        "createdAt": now_stamp(),
        "returnCode": result["returnCode"],
        "command": command,
        "matrix": path_for_report(matrix_path),
        "manifest": path_for_report(manifest_path),
        "trials": trials,
        "semanticPassRateThreshold": args.semantic_pass_rate_threshold,
        "deterministicPolicyMode": args.deterministic_policy_mode,
        "credentialSource": credential_source,
        "dependencies": cache_payload["dependencies"],
      }
      cached_meta.write_text(json.dumps(metadata, indent=2, sort_keys=True) + "\n", encoding="utf-8")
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
  parser.add_argument("--timeout-seconds", type=int, default=3600)
  return parser.parse_args()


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
) -> tuple[str, dict[str, Any]]:
  dependencies = dependency_hashes(matrix_path, manifest_path, manifest)
  payload = {
    "version": 1,
    "matrix": canonical_json(matrix_config),
    "models": matrix_config.get("models", []),
    "policies": matrix_config.get("policies", []),
    "spokenModel": matrix_config.get("spokenModel"),
    "trials": trials,
    "semanticPassRateThreshold": threshold,
    "deterministicPolicyMode": deterministic_policy_mode,
    "dependencies": dependencies,
  }
  raw = canonical_json(payload).encode("utf-8")
  return hashlib.sha256(raw).hexdigest(), payload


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


def openrouter_credential_source() -> str | None:
  if os.environ.get("OPENROUTER_API_KEY"):
    return "environment:OPENROUTER_API_KEY"
  if shutil.which("security") is None:
    return None

  result = subprocess.run(
    [
      "security",
      "find-generic-password",
      "-s",
      "com.jamesheffernan.VocalReview",
      "-a",
      "OPENROUTER_API_KEY",
    ],
    stdout=subprocess.DEVNULL,
    stderr=subprocess.DEVNULL,
    check=False,
  )
  if result.returncode == 0:
    return "keychain:com.jamesheffernan.VocalReview/OPENROUTER_API_KEY"
  return None


def run_command(command: list[str], timeout_seconds: int) -> dict[str, Any]:
  output_lines: list[str] = []
  process = subprocess.Popen(
    command,
    cwd=ROOT,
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
