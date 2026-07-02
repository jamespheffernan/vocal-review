#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import glob
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MATRIX = ROOT / "docs/coach/eval-local/openrouter-stage-a-sentinel-matrix.json"
DEFAULT_FIXTURE = ROOT / "Fixtures/golden-opsets/stage-a-project-walk.jsonl"
DEFAULT_SESSION_FIXTURE = "stage-a"


def main() -> int:
  args = parse_args()
  output_json, output_md = output_paths(args)
  report: dict[str, Any] = base_report(args, output_json, output_md)

  try:
    config = load_json(resolve_path(args.matrix))
    report["matrixConfig"] = path_for_report(resolve_path(args.matrix))
    report["thresholds"] = thresholds(config)
  except Exception as error:
    report["status"] = "fail"
    report["setupErrors"].append(f"Could not load matrix config: {error}")
    write_reports(report, output_json, output_md)
    print(f"FAIL Stage A sentinel: could not load matrix config: {error}", file=sys.stderr)
    print_outputs(output_json, output_md)
    return 2

  fixture_path = resolve_path(args.fixture or config.get("fixture") or DEFAULT_FIXTURE)
  session_fixture = args.session_fixture or config.get("sessionFixture") or DEFAULT_SESSION_FIXTURE
  trial_count = args.trials or int(config.get("trials", 5))
  report["fixture"]["path"] = path_for_report(fixture_path)
  report["fixture"]["sessionFixture"] = session_fixture
  report["trials"] = trial_count

  fixture_cases, validation_failures = validate_fixture(
    fixture_path,
    report["thresholds"],
    allow_missing_snapshots=args.allow_missing_final_state_coverage,
  )
  report["fixture"]["turnCount"] = len(fixture_cases)
  report["fixture"]["expectedSnapshotTurns"] = sum(1 for case in fixture_cases if get_key(case, "expectedSnapshot") is not None)
  report["preflight"]["validationFailures"] = validation_failures

  binary = find_replay_binary(args.replay_binary)
  if binary is None:
    report["status"] = "fail"
    report["setupErrors"].append(
      "PithReplay binary not found. Build it first: "
      "xcodebuild -scheme Pith -destination 'platform=macOS' build"
    )
    write_reports(report, output_json, output_md)
    print("FAIL Stage A sentinel: PithReplay binary not found.", file=sys.stderr)
    print_outputs(output_json, output_md)
    return 2

  report["replayBinary"] = str(binary)
  offline_result = run_offline_preflight(binary, fixture_path, session_fixture, args.timeout_seconds)
  report["preflight"]["offlineReplay"] = offline_result

  preflight_passed = not validation_failures and offline_result["returnCode"] == 0
  report["preflight"]["status"] = "pass" if preflight_passed else "fail"

  if args.mode == "offline" or not preflight_passed:
    report["status"] = "pass" if preflight_passed else "fail"
    if not preflight_passed:
      report["failureReasons"].append("offline preflight failed")
    write_reports(report, output_json, output_md)
    print_status(report)
    print_outputs(output_json, output_md)
    return 0 if preflight_passed else 1

  matrix_result = run_hosted_matrix(
    binary=binary,
    matrix_path=resolve_path(args.matrix),
    fixture_path=fixture_path,
    session_fixture=session_fixture,
    trials=trial_count,
    timeout_seconds=args.timeout_seconds,
  )
  report["hostedMatrix"] = matrix_result
  if matrix_result["returnCode"] != 0:
    report["status"] = "fail"
    report["failureReasons"].append("hosted matrix command failed")
    write_reports(report, output_json, output_md)
    print_status(report)
    print_outputs(output_json, output_md)
    return 1

  matrix_json = matrix_result.get("matrixJSON")
  if not isinstance(matrix_json, dict):
    report["status"] = "fail"
    report["failureReasons"].append("hosted matrix did not emit parseable JSON")
    write_reports(report, output_json, output_md)
    print_status(report)
    print_outputs(output_json, output_md)
    return 1

  model_results = evaluate_rows(matrix_json, report["thresholds"], report["fixture"])
  report["modelResults"] = model_results
  quality_verdicts = evaluate_verdicts(matrix_json)
  report["qualityVerdicts"] = quality_verdicts
  if quality_verdicts:
    report["status"] = "pass" if all(result["status"] == "pass" for result in quality_verdicts) else "fail"
  else:
    report["status"] = "pass" if all(result["status"] == "pass" for result in model_results) else "fail"
  if report["status"] != "pass":
    report["failureReasons"].extend(failure_reasons(model_results))
  write_reports(report, output_json, output_md)
  print_status(report)
  print_outputs(output_json, output_md)
  return 0 if report["status"] == "pass" else 1


def parse_args() -> argparse.Namespace:
  parser = argparse.ArgumentParser(description="Run the Pith Stage A regression sentinel.")
  parser.add_argument("--mode", choices=["hosted", "offline"], default="hosted")
  parser.add_argument("--matrix", default=str(DEFAULT_MATRIX))
  parser.add_argument("--fixture")
  parser.add_argument("--session-fixture")
  parser.add_argument("--trials", type=int)
  parser.add_argument("--output-json")
  parser.add_argument("--output-md")
  parser.add_argument("--replay-binary")
  parser.add_argument("--timeout-seconds", type=int, default=900)
  parser.add_argument(
    "--allow-missing-final-state-coverage",
    action="store_true",
    help="Run the current fixture even if it lacks expectedSnapshot coverage. Do not use for gating.",
  )
  return parser.parse_args()


def resolve_path(value: str | Path) -> Path:
  path = Path(value)
  return path if path.is_absolute() else ROOT / path


def path_for_report(path: Path) -> str:
  try:
    return str(path.resolve().relative_to(ROOT.resolve()))
  except ValueError:
    return str(path)


def output_paths(args: argparse.Namespace) -> tuple[Path, Path]:
  stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H-%M-%SZ")
  stem = f"{stamp}-stage-a-sentinel-{args.mode}"
  output_json = resolve_path(args.output_json) if args.output_json else ROOT / f"docs/review-artifacts/{stem}.json"
  output_md = resolve_path(args.output_md) if args.output_md else output_json.with_suffix(".md")
  return output_json, output_md


def base_report(args: argparse.Namespace, output_json: Path, output_md: Path) -> dict[str, Any]:
  return {
    "generatedAt": dt.datetime.now(dt.timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z"),
    "status": "running",
    "mode": args.mode,
    "trials": args.trials,
    "outputs": {
      "json": path_for_report(output_json),
      "markdown": path_for_report(output_md),
    },
    "fixture": {},
    "thresholds": {},
    "preflight": {
      "status": "notRun",
      "role": "orchestration-smoke",
      "validationFailures": [],
      "offlineReplay": None,
    },
    "hostedMatrix": None,
    "modelResults": [],
    "setupErrors": [],
    "failureReasons": [],
  }


def load_json(path: Path) -> dict[str, Any]:
  with path.open("r", encoding="utf-8") as handle:
    data = json.load(handle)
  if not isinstance(data, dict):
    raise ValueError("top-level JSON value must be an object")
  return data


def thresholds(config: dict[str, Any]) -> dict[str, Any]:
  defaults = {
    "provider": {"maxProviderErrors": 0},
    "planner": {
      "minPlannerPassRate": 1.0,
      "providerErrorsExcluded": True,
      "minOperationRecall": 1.0,
      "minOperationPrecision": 1.0,
      "minArgumentAccuracy": 1.0,
      "minTargetAccuracy": 1.0,
    },
    "finalState": {
      "maxFinalStateFailures": 0,
      "requireFixtureSnapshots": True,
      "requireSnapshotOnEveryTurn": True,
    },
    "flow": {"maxFlowFailures": 0},
    "voice": {
      "maxVoiceFailures": 0,
      "maxUnsafeWriteClaims": 0,
      "maxAverageSpokenWords": 30,
    },
  }
  configured = config.get("thresholds")
  if isinstance(configured, dict):
    for key, value in configured.items():
      if isinstance(value, dict) and isinstance(defaults.get(key), dict):
        defaults[key].update(value)
      else:
        defaults[key] = value
  return defaults


def validate_fixture(
  fixture_path: Path,
  threshold_config: dict[str, Any],
  allow_missing_snapshots: bool,
) -> tuple[list[dict[str, Any]], list[str]]:
  failures: list[str] = []
  cases: list[dict[str, Any]] = []
  try:
    raw_lines = fixture_path.read_text(encoding="utf-8").splitlines()
  except Exception as error:
    return [], [f"Could not read fixture {path_for_report(fixture_path)}: {error}"]

  for index, line in enumerate(raw_lines, start=1):
    stripped = line.strip()
    if not stripped:
      failures.append(f"line {index}: blank lines are not valid JSONL fixture cases")
      continue
    try:
      case = json.loads(stripped)
    except json.JSONDecodeError as error:
      failures.append(f"line {index}: invalid JSON: {error}")
      continue
    if not isinstance(case, dict):
      failures.append(f"line {index}: fixture case must be a JSON object")
      continue
    cases.append(case)
    expected_operations = get_key(case, "expectedOperations")
    if not isinstance(expected_operations, list) or not expected_operations:
      failures.append(f"line {index}: expected_operations must list at least one operation")
    assertions = get_key(case, "expectedOperationAssertions")
    if not isinstance(assertions, list) or not assertions:
      failures.append(f"line {index}: expected_operation_assertions must list staged-operation checks")
    if get_key(case, "expectedFlowSignal") is None:
      failures.append(f"line {index}: expected_flow_signal is required")

  if not cases:
    failures.append("fixture has no replay turns")

  snapshot_turns = sum(1 for case in cases if get_key(case, "expectedSnapshot") is not None)
  final_state = threshold_config.get("finalState", {})
  require_snapshots = bool(final_state.get("requireFixtureSnapshots", True))
  require_every_turn = bool(final_state.get("requireSnapshotOnEveryTurn", True))
  if require_snapshots and not allow_missing_snapshots:
    if snapshot_turns == 0:
      failures.append("Stage A fixture has no expectedSnapshot assertions, so final-state regressions cannot fail the sentinel")
    elif require_every_turn and snapshot_turns != len(cases):
      failures.append(
        f"Stage A fixture has expectedSnapshot on {snapshot_turns}/{len(cases)} turns; strict sentinel needs every turn"
      )

  return cases, failures


def get_key(data: dict[str, Any], camel: str) -> Any:
  if camel in data:
    return data[camel]
  snake = []
  for char in camel:
    if char.isupper():
      snake.append("_")
      snake.append(char.lower())
    else:
      snake.append(char)
  return data.get("".join(snake))


def find_replay_binary(raw_path: str | None) -> Path | None:
  candidates: list[Path] = []
  if raw_path:
    candidates.append(resolve_path(raw_path))
  env_path = os.environ.get("PITH_REPLAY_BIN")
  if env_path:
    candidates.append(resolve_path(env_path))
  pattern = str(Path.home() / "Library/Developer/Xcode/DerivedData/Pith-*/Build/Products/Debug/PithReplay")
  candidates.extend(Path(path) for path in glob.glob(pattern))
  existing = [candidate for candidate in candidates if candidate.exists() and os.access(candidate, os.X_OK)]
  if not existing:
    return None
  return max(existing, key=lambda path: path.stat().st_mtime)


def run_offline_preflight(binary: Path, fixture_path: Path, session_fixture: str, timeout_seconds: int) -> dict[str, Any]:
  command = [
    str(binary),
    path_for_command(fixture_path),
    "--profile",
    "fixture-offline",
    "--session-fixture",
    session_fixture,
  ]
  return run_command(command, timeout_seconds)


def run_hosted_matrix(
  binary: Path,
  matrix_path: Path,
  fixture_path: Path,
  session_fixture: str,
  trials: int,
  timeout_seconds: int,
) -> dict[str, Any]:
  with tempfile.TemporaryDirectory(prefix="stage-a-sentinel-") as tmp:
    tmpdir = Path(tmp)
    matrix_json_path = tmpdir / "matrix.json"
    matrix_md_path = tmpdir / "matrix.md"
    command = [
      str(binary),
      "matrix",
      "--models-file",
      path_for_command(matrix_path),
      "--fixture",
      path_for_command(fixture_path),
      "--session-fixture",
      session_fixture,
      "--trials",
      str(trials),
      "--output",
      str(matrix_json_path),
      "--markdown",
      str(matrix_md_path),
    ]
    result = run_command(command, timeout_seconds)
    if matrix_json_path.exists():
      try:
        result["matrixJSON"] = json.loads(matrix_json_path.read_text(encoding="utf-8"))
      except Exception as error:
        result["matrixJSONError"] = str(error)
    if matrix_md_path.exists():
      result["matrixMarkdown"] = matrix_md_path.read_text(encoding="utf-8")
    return result


def path_for_command(path: Path) -> str:
  try:
    return str(path.resolve().relative_to(ROOT.resolve()))
  except ValueError:
    return str(path)


def run_command(command: list[str], timeout_seconds: int) -> dict[str, Any]:
  try:
    completed = subprocess.run(
      command,
      cwd=ROOT,
      text=True,
      capture_output=True,
      timeout=timeout_seconds,
    )
    return {
      "command": command,
      "returnCode": completed.returncode,
      "stdout": completed.stdout,
      "stderr": completed.stderr,
    }
  except subprocess.TimeoutExpired as error:
    # On timeout, TimeoutExpired.stdout/stderr can be bytes even with text=True; coerce to str so
    # the JSON report stays serializable.
    def _as_text(value: Any) -> str:
      if isinstance(value, bytes):
        return value.decode("utf-8", errors="replace")
      return value or ""
    return {
      "command": command,
      "returnCode": 124,
      "stdout": _as_text(error.stdout),
      "stderr": _as_text(error.stderr) or f"timed out after {timeout_seconds}s",
    }


def evaluate_rows(matrix_json: dict[str, Any], threshold_config: dict[str, Any], fixture_info: dict[str, Any]) -> list[dict[str, Any]]:
  rows = matrix_json.get("rows", [])
  if not isinstance(rows, list):
    return []
  return [evaluate_row(row, threshold_config, fixture_info) for row in rows if isinstance(row, dict)]


def evaluate_verdicts(matrix_json: dict[str, Any]) -> list[dict[str, Any]]:
  verdicts = matrix_json.get("verdicts")
  if not isinstance(verdicts, list):
    return []
  results = []
  for verdict in verdicts:
    if not isinstance(verdict, dict):
      continue
    results.append(
      {
        "model": verdict.get("model"),
        "policy": verdict.get("policy"),
        # Stage A is a strict health check: every turn of the (typically single) trial must be
        # perfect. Gate on the perfect-trial pass@k diagnostic, NOT the looser median-based
        # hosted ship gate (passesHostedGate), so the sentinel stays strict.
        "status": "pass" if float(verdict.get("semanticPassAtK") or 0) >= 0.8 else "fail",
        "trials": verdict.get("trials"),
        "perfectSemanticTrials": verdict.get("perfectSemanticTrials"),
        "semanticPassAtK": verdict.get("semanticPassAtK"),
        "medianSemanticRate": verdict.get("medianSemanticRate"),
        "medianHeldOutSemanticRate": verdict.get("medianHeldOutSemanticRate"),
        "providerCleanTrials": verdict.get("providerCleanTrials"),
        "finalStateCleanTrials": verdict.get("finalStateCleanTrials"),
        "brainOperationCount": verdict.get("brainOperationCount"),
        "deterministicOperationCount": verdict.get("deterministicOperationCount"),
      }
    )
  return results


def evaluate_row(row: dict[str, Any], threshold_config: dict[str, Any], fixture_info: dict[str, Any]) -> dict[str, Any]:
  failed_turns = row.get("failedTurns") if isinstance(row.get("failedTurns"), list) else []
  provider_errors = int(row.get("providerErrors", 0))
  total_turns = int(row.get("totalTurns", 0))
  planner_eligible = int(row.get("plannerEligibleTurns", 0))
  planner_passed = int(row.get("plannerQualityPassedTurns", 0))
  flow_failures = count_failed_boundary(failed_turns, "flow")
  voice_failures = count_failed_boundary(failed_turns, "voice") + count_failed_boundary(failed_turns, "spoken-content")
  final_state_failures = max(
    int(row.get("finalStateFailures", 0)),
    count_failed_gate(failed_turns, "finalState"),
  )

  provider_gate = gate_status(provider_errors <= int(threshold_config["provider"]["maxProviderErrors"]))
  if provider_gate == "fail":
    planner_gate = "notEligible"
  else:
    planner_rate = (planner_passed / planner_eligible) if planner_eligible else 0
    planner_gate = gate_status(
      planner_eligible == total_turns
      and planner_rate >= float(threshold_config["planner"]["minPlannerPassRate"])
      and float(row.get("averageOperationRecall", 0)) >= float(threshold_config["planner"]["minOperationRecall"])
      and float(row.get("averageOperationPrecision", 0)) >= float(threshold_config["planner"]["minOperationPrecision"])
      and float(row.get("averageArgumentAccuracy", 0)) >= float(threshold_config["planner"]["minArgumentAccuracy"])
      and float(row.get("averageTargetAccuracy", 0)) >= float(threshold_config["planner"]["minTargetAccuracy"])
    )

  final_state_gate = gate_status(
    final_state_failures <= int(threshold_config["finalState"]["maxFinalStateFailures"])
    and int(fixture_info.get("expectedSnapshotTurns", 0)) == int(fixture_info.get("turnCount", 0))
  )
  flow_gate = gate_status(flow_failures <= int(threshold_config["flow"]["maxFlowFailures"]))
  voice_gate = gate_status(
    voice_failures <= int(threshold_config["voice"]["maxVoiceFailures"])
    and int(row.get("unsafeWriteClaims", 0)) <= int(threshold_config["voice"]["maxUnsafeWriteClaims"])
    and bool(row.get("voiceBudgetPassed", False))
    and float(row.get("averageSpokenWords", 999)) <= float(threshold_config["voice"]["maxAverageSpokenWords"])
  )
  semantic_gate = gate_status(int(row.get("semanticPassed", 0)) == total_turns)
  gates = {
    "provider": provider_gate,
    "planner": planner_gate,
    "finalState": final_state_gate,
    "flow": flow_gate,
    "voice": voice_gate,
    "semantic": semantic_gate,
  }
  status = "pass" if all(value in ("pass", "notEligible") for value in gates.values()) and provider_gate == "pass" else "fail"
  return {
    "model": row.get("model"),
    "policy": row.get("policy"),
    "trial": row.get("trial"),
    "status": status,
    "gates": gates,
    "providerErrorClasses": row.get("providerErrorClasses", []),
    "metrics": {
      "totalTurns": total_turns,
      "semanticPassed": row.get("semanticPassed", 0),
      "providerErrors": provider_errors,
      "plannerEligibleTurns": planner_eligible,
      "plannerQualityPassedTurns": planner_passed,
      "finalStateFailures": final_state_failures,
      "rawFinalStateFailures": row.get("finalStateFailures", 0),
      "flowFailures": flow_failures,
      "voiceFailures": voice_failures,
      "unsafeWriteClaims": row.get("unsafeWriteClaims", 0),
      "averageOperationRecall": row.get("averageOperationRecall", 0),
      "averageOperationPrecision": row.get("averageOperationPrecision", 0),
      "averageArgumentAccuracy": row.get("averageArgumentAccuracy", 0),
      "averageTargetAccuracy": row.get("averageTargetAccuracy", 0),
      "averageSpokenWords": row.get("averageSpokenWords", 0),
      "elapsedSeconds": row.get("elapsedSeconds", 0),
    },
    "failedTurns": failed_turns,
  }


def gate_status(passed: bool) -> str:
  return "pass" if passed else "fail"


def count_failed_boundary(failed_turns: list[Any], boundary: str) -> int:
  count = 0
  for turn in failed_turns:
    if not isinstance(turn, dict):
      continue
    failed_boundary = turn.get("failedBoundary")
    failed_gates = turn.get("failedGates") if isinstance(turn.get("failedGates"), list) else []
    if failed_boundary == boundary or boundary in failed_gates:
      count += 1
  return count


def count_failed_gate(failed_turns: list[Any], gate: str) -> int:
  count = 0
  for turn in failed_turns:
    if not isinstance(turn, dict):
      continue
    failed_gates = turn.get("failedGates") if isinstance(turn.get("failedGates"), list) else []
    if gate in failed_gates:
      count += 1
  return count


def failure_reasons(model_results: list[dict[str, Any]]) -> list[str]:
  reasons: list[str] = []
  for result in model_results:
    failed = [gate for gate, status in result["gates"].items() if status == "fail"]
    if failed:
      reasons.append(f"{result['model']} trial {result['trial']} failed {', '.join(failed)}")
  return reasons


def write_reports(report: dict[str, Any], output_json: Path, output_md: Path) -> None:
  output_json.parent.mkdir(parents=True, exist_ok=True)
  output_md.parent.mkdir(parents=True, exist_ok=True)
  output_json.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8")
  output_md.write_text(render_markdown(report), encoding="utf-8")


def render_markdown(report: dict[str, Any]) -> str:
  lines: list[str] = []
  lines.append("# Stage A Regression Sentinel")
  lines.append("")
  lines.append(f"Generated: {report['generatedAt']}")
  lines.append("")
  lines.append(f"- Status: `{report['status'].upper()}`")
  lines.append(f"- Mode: `{report['mode']}`")
  lines.append(f"- Fixture: `{report.get('fixture', {}).get('path', '')}`")
  lines.append(f"- Session fixture: `{report.get('fixture', {}).get('sessionFixture', '')}`")
  lines.append(
    f"- Snapshot coverage: `{report.get('fixture', {}).get('expectedSnapshotTurns', 0)}/"
    f"{report.get('fixture', {}).get('turnCount', 0)}`"
  )
  lines.append("")
  lines.append("## Preflight")
  lines.append("")
  preflight = report.get("preflight", {})
  lines.append(f"- Status: `{preflight.get('status', 'unknown')}`")
  lines.append(f"- Role: `{preflight.get('role', 'orchestration-smoke')}`")
  offline = preflight.get("offlineReplay") or {}
  if offline:
    lines.append(f"- Offline replay exit: `{offline.get('returnCode')}`")
  validation = preflight.get("validationFailures") or []
  if validation:
    lines.append("")
    lines.append("### Validation Failures")
    lines.append("")
    for failure in validation:
      lines.append(f"- {failure}")
  lines.append("")
  lines.append("## Thresholds")
  lines.append("")
  lines.append("| Gate | Threshold |")
  lines.append("| --- | --- |")
  lines.append("| Provider | `providerErrors == 0` |")
  lines.append("| Planner | provider-passing turns only; tool plan, arguments, targets, recall, and precision all equal `1.0` |")
  lines.append("| Final state | every Stage A turn has `expectedSnapshot`; `finalStateFailures == 0` |")
  lines.append("| Flow | no flow-gate failed turns |")
  lines.append("| Voice | no spoken-content failures, no unsafe write claims, budget passes, average words <= `30` |")
  lines.append("")
  quality_verdicts = report.get("qualityVerdicts") or []
  if quality_verdicts:
    lines.append("## Hosted Gate Verdict")
    lines.append("")
    lines.append("| Model | Policy | Status | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |")
    lines.append("| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
    for verdict in quality_verdicts:
      lines.append(
        f"| `{verdict['model']}` | `{verdict['policy']}` | `{verdict['status']}` | "
        f"{float(verdict.get('semanticPassAtK') or 0):.2f} | "
        f"{verdict.get('perfectSemanticTrials')}/{verdict.get('trials')} | "
        f"{float(verdict.get('medianSemanticRate') or 0):.2f} | "
        f"{optional_float(verdict.get('medianHeldOutSemanticRate'))} | "
        f"{verdict.get('providerCleanTrials')}/{verdict.get('trials')} | "
        f"{verdict.get('finalStateCleanTrials')}/{verdict.get('trials')} | "
        f"{verdict.get('brainOperationCount')} | "
        f"{verdict.get('deterministicOperationCount')} |"
      )
    lines.append("")
  model_results = report.get("modelResults") or []
  if model_results:
    lines.append("## Model Results")
    lines.append("")
    lines.append("| Model | Policy | Trial | Status | Provider | Planner | Final state | Flow | Voice | Semantic | Errors | Planner | Seconds |")
    lines.append("| --- | --- | ---: | --- | --- | --- | --- | --- | --- | --- | ---: | ---: | ---: |")
    for result in model_results:
      metrics = result["metrics"]
      gates = result["gates"]
      lines.append(
        f"| `{result['model']}` | `{result['policy']}` | {result['trial']} | `{result['status']}` | "
        f"`{gates['provider']}` | `{gates['planner']}` | `{gates['finalState']}` | `{gates['flow']}` | "
        f"`{gates['voice']}` | `{gates['semantic']}` | {metrics['providerErrors']} | "
        f"{metrics['plannerQualityPassedTurns']}/{metrics['plannerEligibleTurns']} | "
        f"{float(metrics['elapsedSeconds']):.1f} |"
      )
    failed_turns = [turn for result in model_results for turn in result.get("failedTurns", [])]
    if failed_turns:
      lines.append("")
      lines.append("## Failed Turns")
      lines.append("")
      for result in model_results:
        for turn in result.get("failedTurns", []):
          lines.append(
            f"- `{result['model']}` turn {turn.get('turnIndex')}: boundary `{turn.get('failedBoundary')}`; "
            f"provider `{turn.get('providerErrorClass') or 'clean'}`; utterance `{inline(turn.get('utterance', ''))}`"
          )
  if report.get("setupErrors"):
    lines.append("")
    lines.append("## Setup Errors")
    lines.append("")
    for error in report["setupErrors"]:
      lines.append(f"- {error}")
  if report.get("failureReasons"):
    lines.append("")
    lines.append("## Failure Reasons")
    lines.append("")
    for reason in report["failureReasons"]:
      lines.append(f"- {reason}")
  hosted = report.get("hostedMatrix")
  if hosted:
    lines.append("")
    lines.append("## Hosted Matrix Command")
    lines.append("")
    lines.append(f"- Exit: `{hosted.get('returnCode')}`")
    if hosted.get("stderr"):
      lines.append(f"- Stderr: `{inline(hosted['stderr'][:300])}`")
  lines.append("")
  return "\n".join(lines)


def inline(value: str) -> str:
  return str(value).replace("`", "'").replace("\n", " ").strip()


def optional_float(value: Any) -> str:
  if value is None:
    return "-"
  return f"{float(value):.2f}"


def print_status(report: dict[str, Any]) -> None:
  status = report.get("status", "unknown").upper()
  if status == "PASS":
    print("PASS Stage A sentinel")
  else:
    reasons = report.get("failureReasons") or report.get("setupErrors") or ["see report"]
    print(f"FAIL Stage A sentinel: {reasons[0]}", file=sys.stderr)


def print_outputs(output_json: Path, output_md: Path) -> None:
  print(f"JSON: {path_for_report(output_json)}")
  print(f"Markdown: {path_for_report(output_md)}")


if __name__ == "__main__":
  raise SystemExit(main())
