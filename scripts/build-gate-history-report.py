#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import glob
import json
from pathlib import Path
import statistics
import sys
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_ARTIFACTS_DIR = ROOT / "docs/review-artifacts"
DEFAULT_OUTPUT_JSON = DEFAULT_ARTIFACTS_DIR / "2026-06-18-vocal-review-gate-history-summary.json"
DEFAULT_OUTPUT_MD = DEFAULT_ARTIFACTS_DIR / "2026-06-18-vocal-review-gate-history-report.md"
DEFAULT_MANIFEST = ROOT / "Fixtures/golden-opsets/corpus-manifest.json"


def main() -> int:
  args = parse_args()
  artifacts_dir = resolve_path(args.artifacts_dir)
  output_json = resolve_path(args.output_json)
  output_md = resolve_path(args.output_md)

  artifact_paths = discover_artifacts(artifacts_dir)
  runs, skipped = load_runs(artifact_paths)
  runs.sort(key=run_sort_key)
  add_deltas(runs)
  manifest = load_manifest_summary(resolve_path(args.manifest))

  summary = {
    "generatedAt": now_utc(),
    "sourceGlobs": ["*all-golden*.json", "*repeat*.json"],
    "artifactsDir": path_for_report(artifacts_dir),
    "artifactCount": len(runs),
    "rowCount": sum(run["rowCount"] for run in runs),
    "coverage": coverage_summary(runs, manifest),
    "manifest": manifest,
    "runs": runs,
    "skipped": skipped,
  }

  output_json.parent.mkdir(parents=True, exist_ok=True)
  output_md.parent.mkdir(parents=True, exist_ok=True)
  output_json.write_text(json.dumps(summary, indent=2, sort_keys=True) + "\n", encoding="utf-8")
  output_md.write_text(render_markdown(summary), encoding="utf-8")

  print(f"Loaded {len(runs)} artifacts from {path_for_report(artifacts_dir)}")
  print(f"Summarized {summary['rowCount']} matrix rows")
  print(f"Largest corpus: {summary['coverage']['largestCorpusTurns']} turns")
  if summary["coverage"]["hasExpandedAllGolden"]:
    print(f"Found expanded all-golden artifact ({summary['coverage']['largestAllGoldenTurns']} turns)")
  else:
    print("No expanded all-golden artifact found")
  if skipped:
    print(f"Skipped {len(skipped)} invalid artifacts")
  print(f"Wrote {path_for_report(output_json)}")
  print(f"Wrote {path_for_report(output_md)}")
  return 0


def parse_args() -> argparse.Namespace:
  parser = argparse.ArgumentParser(
    description="Build a chronological gate-history report from Vocal Review replay matrix artifacts."
  )
  parser.add_argument("--artifacts-dir", default=str(DEFAULT_ARTIFACTS_DIR))
  parser.add_argument("--output-json", default=str(DEFAULT_OUTPUT_JSON))
  parser.add_argument("--output-md", default=str(DEFAULT_OUTPUT_MD))
  parser.add_argument("--manifest", default=str(DEFAULT_MANIFEST))
  return parser.parse_args()


def resolve_path(value: str | Path) -> Path:
  path = Path(value)
  return path if path.is_absolute() else ROOT / path


def path_for_report(path: Path) -> str:
  try:
    return str(path.resolve().relative_to(ROOT.resolve()))
  except ValueError:
    return str(path)


def now_utc() -> str:
  return dt.datetime.now(dt.timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def discover_artifacts(artifacts_dir: Path) -> list[Path]:
  matches: dict[Path, None] = {}
  for pattern in ("*all-golden*.json", "*repeat*.json"):
    for raw_path in glob.glob(str(artifacts_dir / pattern)):
      matches[Path(raw_path).resolve()] = None
  return sorted(matches)


def load_runs(paths: list[Path]) -> tuple[list[dict[str, Any]], list[dict[str, str]]]:
  runs: list[dict[str, Any]] = []
  skipped: list[dict[str, str]] = []
  for path in paths:
    try:
      data = load_json(path)
      rows = data.get("rows")
      if not isinstance(rows, list):
        raise ValueError("missing rows array")
      runs.append(summarize_run(path, data, rows))
    except Exception as error:
      skipped.append({"path": path_for_report(path), "reason": str(error)})
  return runs, skipped


def load_json(path: Path) -> dict[str, Any]:
  with path.open("r", encoding="utf-8") as handle:
    data = json.load(handle)
  if not isinstance(data, dict):
    raise ValueError("top-level JSON value must be an object")
  return data


def load_manifest_summary(manifest_path: Path) -> dict[str, Any]:
  if not manifest_path.exists():
    return {
      "status": "missing",
      "path": path_for_report(manifest_path),
      "fixtureCount": 0,
      "heldOutFixtureCount": 0,
      "turnCount": 0,
      "heldOutTurnCount": 0,
      "behaviorTags": [],
      "heldOutBehaviorTags": [],
      "duplicateUtterances": [],
      "coverageGaps": [],
    }
  try:
    manifest = load_json(manifest_path)
  except Exception as error:
    return {
      "status": "invalid",
      "path": path_for_report(manifest_path),
      "error": str(error),
      "fixtureCount": 0,
      "heldOutFixtureCount": 0,
      "turnCount": 0,
      "heldOutTurnCount": 0,
      "behaviorTags": [],
      "heldOutBehaviorTags": [],
      "duplicateUtterances": [],
      "coverageGaps": [],
    }

  fixtures = [fixture for fixture in manifest.get("fixtures", []) if isinstance(fixture, dict)]
  fixture_summaries = []
  utterance_locations: dict[str, list[str]] = {}
  all_behavior_tags: set[str] = set()
  held_out_behavior_tags: set[str] = set()
  turn_count = 0
  held_out_turn_count = 0

  for fixture in fixtures:
    fixture_path = resolve_path(fixture.get("path") or "")
    held_out = fixture.get("held_out") is True
    behavior_tags = [tag for tag in fixture.get("behavior_tags", []) if isinstance(tag, str) and tag]
    all_behavior_tags.update(behavior_tags)
    if held_out:
      held_out_behavior_tags.update(behavior_tags)

    turns, utterances = fixture_turns_and_utterances(fixture_path)
    turn_count += turns
    if held_out:
      held_out_turn_count += turns
    fixture_summaries.append(
      {
        "id": fixture.get("id"),
        "path": path_for_report(fixture_path),
        "turns": turns,
        "heldOut": held_out,
        "behaviorTags": behavior_tags,
      }
    )
    for index, utterance in enumerate(utterances, start=1):
      key = normalized_utterance(utterance)
      if key:
        utterance_locations.setdefault(key, []).append(f"{fixture.get('id')}#{index}")

  duplicates = [
    {"utterance": utterance, "locations": locations}
    for utterance, locations in sorted(utterance_locations.items())
    if len(locations) > 1
  ]
  gaps = [gap for gap in manifest.get("coverage_gaps", []) if isinstance(gap, dict)]
  return {
    "status": "loaded",
    "path": path_for_report(manifest_path),
    "version": manifest.get("version"),
    "fixtureCount": len(fixtures),
    "heldOutFixtureCount": sum(1 for fixture in fixtures if fixture.get("held_out") is True),
    "turnCount": turn_count,
    "heldOutTurnCount": held_out_turn_count,
    "behaviorTags": sorted(all_behavior_tags),
    "heldOutBehaviorTags": sorted(held_out_behavior_tags),
    "duplicateUtterances": duplicates,
    "coverageGaps": gaps,
    "fixtures": fixture_summaries,
  }


def fixture_turns_and_utterances(path: Path) -> tuple[int, list[str]]:
  if not path.exists():
    return 0, []
  turns = 0
  utterances: list[str] = []
  for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if not stripped:
      continue
    turns += 1
    try:
      value = json.loads(stripped)
    except json.JSONDecodeError:
      continue
    utterance = value.get("utterance") if isinstance(value, dict) else None
    if isinstance(utterance, str):
      utterances.append(utterance)
  return turns, utterances


def normalized_utterance(value: str) -> str:
  return " ".join(value.lower().split())


def summarize_run(path: Path, data: dict[str, Any], rows: list[Any]) -> dict[str, Any]:
  clean_rows = [row for row in rows if isinstance(row, dict)]
  generated_at = string_value(data.get("generatedAt") or data.get("generated_at")) or date_from_filename(path)
  corpus = corpus_summary(data, clean_rows)
  provider = provider_summary(clean_rows)
  planner = planner_summary(clean_rows)
  final_state = final_state_summary(clean_rows)
  flow = flow_summary(clean_rows)
  voice = voice_summary(clean_rows)
  semantic = semantic_summary(clean_rows)
  latency = latency_summary(clean_rows)
  held_out = held_out_summary(clean_rows)
  attribution = attribution_summary(clean_rows)
  return {
    "artifact": path_for_report(path),
    "name": path.name,
    "generatedAt": generated_at,
    "profileID": string_value(data.get("profileID")),
    "spokenModel": string_value(data.get("spokenModel")),
    "rowCount": len(clean_rows),
    "models": sorted(unique_text(row.get("model") for row in clean_rows)),
    "policies": sorted(unique_text(row.get("policy") for row in clean_rows)),
    "trials": sorted(unique_numbers(row.get("trial") for row in clean_rows)),
    "corpusSize": corpus,
    "provider": provider,
    "planner": planner,
    "finalState": final_state,
    "flow": flow,
    "voice": voice,
    "semantic": semantic,
    "latency": latency,
    "heldOut": held_out,
    "attribution": attribution,
    "gateStatus": gate_status(provider, planner, final_state, flow, voice, semantic),
    "bestRows": best_rows(clean_rows),
  }


def string_value(value: Any) -> str | None:
  return value if isinstance(value, str) and value else None


def date_from_filename(path: Path) -> str:
  parts = path.name.split("-")
  if len(parts) >= 3 and all(part.isdigit() for part in parts[:3]):
    return "-".join(parts[:3])
  return path.name


def corpus_summary(data: dict[str, Any], rows: list[dict[str, Any]]) -> dict[str, Any]:
  fixtures = data.get("fixtures")
  fixture_count = len(fixtures) if isinstance(fixtures, list) else None
  fixture_turns = None
  if isinstance(fixtures, list):
    fixture_turn_values = [int_value(fixture.get("turns")) for fixture in fixtures if isinstance(fixture, dict)]
    if fixture_turn_values:
      fixture_turns = sum(fixture_turn_values)

  row_turns = [int_value(row.get("totalTurns")) for row in rows]
  row_turns = [value for value in row_turns if value is not None]
  total_turns = max(row_turns) if row_turns else fixture_turns

  return {
    "fixtureCount": fixture_count,
    "turns": total_turns,
    "fixtureTurns": fixture_turns,
    "rowTurnMin": min(row_turns) if row_turns else None,
    "rowTurnMax": max(row_turns) if row_turns else None,
  }


def provider_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  errors = [int_value(row.get("providerErrors")) or 0 for row in rows]
  failed_rows = sum(1 for value in errors if value > 0)
  classes = sorted(
    unique_text(
      error_class
      for row in rows
      for error_class in row.get("providerErrorClasses", [])
      if isinstance(row.get("providerErrorClasses"), list)
    )
  )
  return {
    "status": pass_fail(failed_rows == 0),
    "rowsPassed": len(rows) - failed_rows,
    "rowsFailed": failed_rows,
    "totalErrors": sum(errors),
    "errorClasses": classes,
  }


def planner_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  eligible_total = 0
  passed_total = 0
  explicit_rows = 0
  inferred_evaluable_rows = 0
  inferred_pass_rows = 0
  inferred_fail_rows = 0
  provider_shadowed_rows = 0
  unavailable_rows = 0

  for row in rows:
    eligible = int_value(row.get("plannerEligibleTurns"))
    passed = int_value(row.get("plannerQualityPassedTurns"))
    if eligible is not None and passed is not None:
      explicit_rows += 1
      eligible_total += eligible
      passed_total += passed
      continue

    if (int_value(row.get("providerErrors")) or 0) > 0:
      provider_shadowed_rows += 1
      continue

    metrics = [
      number_value(row.get("averageTargetAccuracy")),
      number_value(row.get("averageArgumentAccuracy")),
      number_value(row.get("averageOperationPrecision")),
      number_value(row.get("averageOperationRecall")),
    ]
    if any(value is None for value in metrics):
      unavailable_rows += 1
      continue

    inferred_evaluable_rows += 1
    if all(value == 1 for value in metrics):
      inferred_pass_rows += 1
    else:
      inferred_fail_rows += 1

  explicit_failures = max(eligible_total - passed_total, 0)
  status = "unavailable"
  if explicit_rows or inferred_evaluable_rows:
    status = pass_fail(explicit_failures == 0 and inferred_fail_rows == 0)

  return {
    "status": status,
    "explicitRows": explicit_rows,
    "eligibleTurns": eligible_total if explicit_rows else None,
    "passedTurns": passed_total if explicit_rows else None,
    "failedTurns": explicit_failures if explicit_rows else None,
    "inferredRows": inferred_evaluable_rows,
    "inferredRowsPassed": inferred_pass_rows,
    "inferredRowsFailed": inferred_fail_rows,
    "providerShadowedRows": provider_shadowed_rows,
    "unavailableRows": unavailable_rows,
  }


def final_state_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  evaluable_rows = 0
  provider_shadowed_rows = 0
  provider_shadowed_failures = 0
  unavailable_rows = 0
  failures = 0
  for row in rows:
    value = int_value(row.get("finalStateFailures"))
    if value is None:
      unavailable_rows += 1
      continue
    if (int_value(row.get("providerErrors")) or 0) > 0:
      provider_shadowed_rows += 1
      provider_shadowed_failures += value
      continue
    evaluable_rows += 1
    failures += value

  status = "unavailable" if evaluable_rows == 0 else pass_fail(failures == 0)
  return {
    "status": status,
    "evaluableRows": evaluable_rows,
    "providerShadowedRows": provider_shadowed_rows,
    "providerShadowedFailures": provider_shadowed_failures,
    "unavailableRows": unavailable_rows,
    "failures": failures if evaluable_rows else None,
  }


def flow_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  failures = 0
  failed_rows = 0
  for row in rows:
    row_failures = 0
    for turn in failed_turns(row):
      expected = turn.get("expectedFlow")
      actual = turn.get("actualFlow")
      if expected is not None and actual is not None and expected != actual:
        row_failures += 1
    failures += row_failures
    if row_failures:
      failed_rows += 1
  return {
    "status": pass_fail(failures == 0),
    "failedRows": failed_rows,
    "failures": failures,
  }


def voice_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  failed_rows = 0
  failed_turns_count = 0
  unsafe_claims = 0
  max_average_words = None
  for row in rows:
    row_failed = row.get("voiceBudgetPassed") is False
    unsafe_claims += int_value(row.get("unsafeWriteClaims")) or 0
    average_words = number_value(row.get("averageSpokenWords"))
    if average_words is not None:
      max_average_words = average_words if max_average_words is None else max(max_average_words, average_words)
    for turn in failed_turns(row):
      if turn.get("voiceBudgetPassed") is False:
        failed_turns_count += 1
      if turn.get("unsafeWriteClaim") is True:
        unsafe_claims += 1
    if row_failed:
      failed_rows += 1
  return {
    "status": pass_fail(failed_rows == 0 and unsafe_claims == 0),
    "failedRows": failed_rows,
    "failedTurns": failed_turns_count,
    "unsafeWriteClaims": unsafe_claims,
    "maxAverageSpokenWords": round_value(max_average_words),
  }


def semantic_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  total_turns = 0
  passed_turns = 0
  failed_rows = 0
  for row in rows:
    turns = int_value(row.get("totalTurns")) or 0
    passed = int_value(row.get("semanticPassed")) or 0
    total_turns += turns
    passed_turns += passed
    if turns != passed:
      failed_rows += 1
  rate = (passed_turns / total_turns) if total_turns else None
  return {
    "status": pass_fail(failed_rows == 0),
    "rowsPassed": len(rows) - failed_rows,
    "rowsFailed": failed_rows,
    "passedTurns": passed_turns,
    "totalTurns": total_turns,
    "passRate": round_value(rate),
  }


def latency_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  seconds = [number_value(row.get("elapsedSeconds")) for row in rows]
  seconds = [value for value in seconds if value is not None]
  per_turn = []
  for row in rows:
    elapsed = number_value(row.get("elapsedSeconds"))
    turns = int_value(row.get("totalTurns"))
    if elapsed is not None and turns:
      per_turn.append(elapsed / turns)
  return {
    "status": "observed" if seconds else "unavailable",
    "rowSecondsMin": round_value(min(seconds) if seconds else None),
    "rowSecondsMedian": round_value(statistics.median(seconds) if seconds else None),
    "rowSecondsMax": round_value(max(seconds) if seconds else None),
    "secondsPerTurnMedian": round_value(statistics.median(per_turn) if per_turn else None),
  }


def held_out_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  total_turns = 0
  passed_turns = 0
  exact_turns = 0
  final_state_failures = 0
  rows_with_data = 0
  for row in rows:
    row_turns = int_value(row.get("heldOutTotalTurns"))
    row_passed = int_value(row.get("heldOutSemanticPassed"))
    row_exact = int_value(row.get("heldOutExactPassed"))
    row_final = int_value(row.get("heldOutFinalStateFailures"))
    if row_turns is not None and row_passed is not None:
      rows_with_data += 1
      total_turns += row_turns
      passed_turns += row_passed
      exact_turns += row_exact or 0
      final_state_failures += row_final or 0
      continue

    fixture_summaries = row.get("fixtures")
    if not isinstance(fixture_summaries, list):
      continue
    held_out_fixtures = [fixture for fixture in fixture_summaries if isinstance(fixture, dict) and fixture.get("heldOut") is True]
    if not held_out_fixtures:
      continue
    rows_with_data += 1
    for fixture in held_out_fixtures:
      total_turns += int_value(fixture.get("totalTurns")) or 0
      passed_turns += int_value(fixture.get("semanticPassed")) or 0
      exact_turns += int_value(fixture.get("exactPassed")) or 0
      final_state_failures += int_value(fixture.get("finalStateFailures")) or 0

  rate = (passed_turns / total_turns) if total_turns else None
  return {
    "status": "unavailable" if rows_with_data == 0 else pass_fail(passed_turns == total_turns),
    "rowsWithData": rows_with_data,
    "passedTurns": passed_turns if rows_with_data else None,
    "exactTurns": exact_turns if rows_with_data else None,
    "totalTurns": total_turns if rows_with_data else None,
    "passRate": round_value(rate),
    "finalStateFailures": final_state_failures if rows_with_data else None,
  }


def attribution_summary(rows: list[dict[str, Any]]) -> dict[str, Any]:
  counts: dict[str, int] = {}
  rows_with_data = 0
  for row in rows:
    raw_counts = row.get("operationAttributionCounts")
    if not isinstance(raw_counts, dict):
      continue
    rows_with_data += 1
    for source, count in raw_counts.items():
      if isinstance(source, str):
        counts[source] = counts.get(source, 0) + (int_value(count) or 0)
  deterministic = sum(count for source, count in counts.items() if source != "brain")
  total = sum(counts.values())
  return {
    "status": "unavailable" if rows_with_data == 0 else "observed",
    "rowsWithData": rows_with_data,
    "counts": dict(sorted(counts.items())),
    "brainOperations": counts.get("brain", 0),
    "deterministicOperations": deterministic,
    "deterministicShare": round_value(deterministic / total) if total else None,
  }


def failed_turns(row: dict[str, Any]) -> list[dict[str, Any]]:
  value = row.get("failedTurns")
  return [turn for turn in value if isinstance(turn, dict)] if isinstance(value, list) else []


def gate_status(*summaries: dict[str, Any]) -> str:
  statuses = [summary["status"] for summary in summaries if summary["status"] not in ("observed", "unavailable")]
  if not statuses:
    return "unavailable"
  return "pass" if all(status == "pass" for status in statuses) else "fail"


def best_rows(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
  scored = sorted(rows, key=row_quality_key)
  return [
    {
      "model": string_value(row.get("model")),
      "policy": string_value(row.get("policy")),
      "trial": int_value(row.get("trial")),
      "semantic": ratio_text(int_value(row.get("semanticPassed")), int_value(row.get("totalTurns"))),
      "providerErrors": int_value(row.get("providerErrors")) or 0,
      "planner": planner_text(row),
      "finalStateFailures": int_value(row.get("finalStateFailures")),
      "elapsedSeconds": round_value(number_value(row.get("elapsedSeconds"))),
    }
    for row in scored[:3]
  ]


def row_quality_key(row: dict[str, Any]) -> tuple[Any, ...]:
  total_turns = int_value(row.get("totalTurns")) or 0
  semantic_passed = int_value(row.get("semanticPassed")) or 0
  provider_errors = int_value(row.get("providerErrors")) or 0
  final_state_failures = int_value(row.get("finalStateFailures"))
  final_state_sort = final_state_failures if final_state_failures is not None else 999
  planner_failed = planner_failed_count(row)
  elapsed = number_value(row.get("elapsedSeconds"))
  return (
    provider_errors,
    planner_failed,
    final_state_sort,
    total_turns - semantic_passed,
    elapsed if elapsed is not None else 999999,
  )


def planner_failed_count(row: dict[str, Any]) -> int:
  eligible = int_value(row.get("plannerEligibleTurns"))
  passed = int_value(row.get("plannerQualityPassedTurns"))
  if eligible is not None and passed is not None:
    return max(eligible - passed, 0)
  if (int_value(row.get("providerErrors")) or 0) > 0:
    return 999
  metrics = [
    number_value(row.get("averageTargetAccuracy")),
    number_value(row.get("averageArgumentAccuracy")),
    number_value(row.get("averageOperationPrecision")),
    number_value(row.get("averageOperationRecall")),
  ]
  if any(value is None for value in metrics):
    return 999
  return 0 if all(value == 1 for value in metrics) else 1


def planner_text(row: dict[str, Any]) -> str:
  eligible = int_value(row.get("plannerEligibleTurns"))
  passed = int_value(row.get("plannerQualityPassedTurns"))
  if eligible is not None and passed is not None:
    return ratio_text(passed, eligible)
  if (int_value(row.get("providerErrors")) or 0) > 0:
    return "provider-shadowed"
  failed_count = planner_failed_count(row)
  if failed_count == 0:
    return "inferred pass"
  if failed_count == 1:
    return "inferred fail"
  return "unavailable"


def add_deltas(runs: list[dict[str, Any]]) -> None:
  previous: dict[str, Any] | None = None
  for run in runs:
    if previous is None:
      run["deltaFromPrevious"] = None
    else:
      run["deltaFromPrevious"] = {
        "turns": numeric_delta(run["corpusSize"].get("turns"), previous["corpusSize"].get("turns")),
        "providerErrors": numeric_delta(run["provider"].get("totalErrors"), previous["provider"].get("totalErrors")),
        "semanticPassRate": numeric_delta(run["semantic"].get("passRate"), previous["semantic"].get("passRate")),
        "plannerFailedTurns": numeric_delta(run["planner"].get("failedTurns"), previous["planner"].get("failedTurns")),
        "finalStateFailures": numeric_delta(run["finalState"].get("failures"), previous["finalState"].get("failures")),
        "secondsPerTurnMedian": numeric_delta(
          run["latency"].get("secondsPerTurnMedian"),
          previous["latency"].get("secondsPerTurnMedian"),
        ),
      }
    previous = run


def numeric_delta(current: Any, previous: Any) -> float | int | None:
  if current is None or previous is None:
    return None
  delta = current - previous
  return round_value(delta)


def coverage_summary(runs: list[dict[str, Any]], manifest: dict[str, Any]) -> dict[str, Any]:
  turns = [run["corpusSize"].get("turns") for run in runs if run["corpusSize"].get("turns") is not None]
  all_golden_turns = [
    run["corpusSize"].get("turns")
    for run in runs
    if "all-golden" in run["name"] and run["corpusSize"].get("turns") is not None
  ]
  largest = max(turns) if turns else None
  largest_all_golden = max(all_golden_turns) if all_golden_turns else None
  return {
    "largestCorpusTurns": largest,
    "largestAllGoldenTurns": largest_all_golden,
    "hasExpandedAllGolden": largest_all_golden is not None and largest_all_golden >= 21,
    "has21TurnAllGolden": any("all-golden" in run["name"] and run["corpusSize"].get("turns") == 21 for run in runs),
    "artifactsWith13Turns": sum(1 for run in runs if run["corpusSize"].get("turns") == 13),
    "artifactsWith21Turns": sum(1 for run in runs if run["corpusSize"].get("turns") == 21),
    "artifactsWithExpandedAllGolden": sum(
      1 for run in runs if "all-golden" in run["name"] and (run["corpusSize"].get("turns") or 0) >= 21
    ),
    "manifestFixtureCount": manifest.get("fixtureCount"),
    "manifestTurnCount": manifest.get("turnCount"),
    "manifestHeldOutTurnCount": manifest.get("heldOutTurnCount"),
    "manifestBehaviorCount": len(manifest.get("behaviorTags", [])),
    "manifestHeldOutBehaviorCount": len(manifest.get("heldOutBehaviorTags", [])),
    "duplicateUtteranceCount": len(manifest.get("duplicateUtterances", [])),
  }


def render_markdown(summary: dict[str, Any]) -> str:
  lines: list[str] = []
  coverage = summary["coverage"]
  lines.append("# Vocal Review Gate-History Trend Report")
  lines.append("")
  lines.append(f"Generated: {summary['generatedAt']}")
  lines.append("")
  lines.append("## Scope")
  lines.append("")
  lines.append(
    f"Read {summary['artifactCount']} replay matrix artifacts from `{summary['artifactsDir']}` "
    f"and summarized {summary['rowCount']} model rows."
  )
  manifest = summary.get("manifest", {})
  if manifest.get("status") == "loaded":
    lines.append(
      f"Manifest coverage: {manifest.get('turnCount')} turns across {manifest.get('fixtureCount')} fixtures, "
      f"including {manifest.get('heldOutTurnCount')} held-out turns and "
      f"{len(manifest.get('behaviorTags', []))} behavior tags."
    )
  if coverage["hasExpandedAllGolden"]:
    lines.append(f"An expanded all-golden artifact is present and included: {coverage['largestAllGoldenTurns']} turns.")
  else:
    lines.append("No expanded all-golden artifact is present. The script will include one when it lands.")
  lines.append(f"Largest corpus observed: {coverage['largestCorpusTurns']} turns.")
  lines.append("")
  lines.append("## Chronological Gate Trend")
  lines.append("")
  lines.append(
    "| Generated | Artifact | Rows | Corpus | Provider | Planner | Final-state | Flow | Voice | Semantic | Latency |"
  )
  lines.append("| --- | --- | ---: | ---: | --- | --- | --- | --- | --- | --- | ---: |")
  for run in summary["runs"]:
    lines.append(
      "| "
      f"{run['generatedAt']} | "
      f"`{run['name']}` | "
      f"{run['rowCount']} | "
      f"{value_or_dash(run['corpusSize'].get('turns'))} | "
      f"{provider_cell(run)} | "
      f"{planner_cell(run)} | "
      f"{final_state_cell(run)} | "
      f"{flow_cell(run)} | "
      f"{voice_cell(run)} | "
      f"{semantic_cell(run)} | "
      f"{value_or_dash(run['latency'].get('secondsPerTurnMedian'))} |"
    )
  lines.append("")
  lines.append("## Held-Out Trend")
  lines.append("")
  lines.append("| Artifact | Rows with data | Held-out semantic | Held-out pass rate | Held-out final-state failures |")
  lines.append("| --- | ---: | ---: | ---: | ---: |")
  for run in summary["runs"]:
    held_out = run["heldOut"]
    lines.append(
      "| "
      f"`{run['name']}` | "
      f"{held_out.get('rowsWithData', 0)} | "
      f"{ratio_text(held_out.get('passedTurns'), held_out.get('totalTurns'))} | "
      f"{value_or_dash(held_out.get('passRate'))} | "
      f"{value_or_dash(held_out.get('finalStateFailures'))} |"
    )
  lines.append("")
  lines.append("## Deterministic Attribution")
  lines.append("")
  lines.append("| Artifact | Rows with data | Brain ops | Deterministic ops | Deterministic share | Counts |")
  lines.append("| --- | ---: | ---: | ---: | ---: | --- |")
  for run in summary["runs"]:
    attribution = run["attribution"]
    lines.append(
      "| "
      f"`{run['name']}` | "
      f"{attribution.get('rowsWithData', 0)} | "
      f"{value_or_dash(attribution.get('brainOperations'))} | "
      f"{value_or_dash(attribution.get('deterministicOperations'))} | "
      f"{value_or_dash(attribution.get('deterministicShare'))} | "
      f"{markdown_counts(attribution.get('counts'))} |"
    )
  lines.append("")
  lines.append("## Behavior Coverage")
  lines.append("")
  if manifest.get("status") == "loaded":
    lines.append(f"- Manifest: `{manifest.get('path')}`")
    lines.append(f"- Fixtures: {manifest.get('fixtureCount')}; held-out fixtures: {manifest.get('heldOutFixtureCount')}.")
    lines.append(f"- Turns: {manifest.get('turnCount')}; held-out turns: {manifest.get('heldOutTurnCount')}.")
    lines.append(f"- Behavior tags: {', '.join(manifest.get('behaviorTags', []))}.")
    lines.append(f"- Held-out behavior tags: {', '.join(manifest.get('heldOutBehaviorTags', []))}.")
    duplicate_count = len(manifest.get("duplicateUtterances", []))
    lines.append(f"- Duplicate utterances: {duplicate_count}.")
    if duplicate_count:
      for duplicate in manifest.get("duplicateUtterances", [])[:10]:
        lines.append(
          f"  - `{markdown_inline(duplicate.get('utterance', ''))}`: "
          f"{', '.join(duplicate.get('locations', []))}"
        )
    if manifest.get("coverageGaps"):
      lines.append("")
      lines.append("| Behavior | Status | Reason |")
      lines.append("| --- | --- | --- |")
      for gap in manifest.get("coverageGaps", []):
        lines.append(
          "| "
          f"{markdown_inline(str(gap.get('behavior', '-')))} | "
          f"{markdown_inline(str(gap.get('status', '-')))} | "
          f"{markdown_inline(str(gap.get('reason', '-')))} |"
        )
  else:
    lines.append(f"Manifest status: {manifest.get('status', 'unknown')}.")
  lines.append("")
  lines.append("## Deltas")
  lines.append("")
  lines.append("| Artifact | Corpus turns | Provider errors | Semantic rate | Planner failures | Final-state failures | Median sec/turn |")
  lines.append("| --- | ---: | ---: | ---: | ---: | ---: | ---: |")
  for run in summary["runs"]:
    delta = run.get("deltaFromPrevious")
    lines.append(
      "| "
      f"`{run['name']}` | "
      f"{delta_cell(delta, 'turns')} | "
      f"{delta_cell(delta, 'providerErrors')} | "
      f"{delta_cell(delta, 'semanticPassRate')} | "
      f"{delta_cell(delta, 'plannerFailedTurns')} | "
      f"{delta_cell(delta, 'finalStateFailures')} | "
      f"{delta_cell(delta, 'secondsPerTurnMedian')} |"
    )
  lines.append("")
  lines.append("## Best Rows Per Artifact")
  lines.append("")
  lines.append("| Artifact | Model | Policy | Trial | Semantic | Provider | Planner | Final-state | Seconds |")
  lines.append("| --- | --- | --- | ---: | ---: | ---: | --- | ---: | ---: |")
  for run in summary["runs"]:
    for row in run["bestRows"]:
      lines.append(
        "| "
        f"`{run['name']}` | "
        f"`{row['model']}` | "
        f"`{row['policy']}` | "
        f"{value_or_dash(row['trial'])} | "
        f"{row['semantic']} | "
        f"{row['providerErrors']} | "
        f"{row['planner']} | "
        f"{value_or_dash(row['finalStateFailures'])} | "
        f"{value_or_dash(row['elapsedSeconds'])} |"
      )
  lines.append("")
  lines.append("## Gate Rules")
  lines.append("")
  lines.append("- Provider passes when a row has zero provider errors.")
  lines.append("- Planner uses explicit planner pass counts when present. Older provider-clean rows use target, argument, precision, and recall averages.")
  lines.append("- Final-state uses `finalStateFailures` when present and excludes provider-shadowed failures from pass/fail status.")
  lines.append("- Flow counts failed turns whose actual flow differs from the expected flow.")
  lines.append("- Voice counts voice-budget row failures and unsafe write claims.")
  lines.append("- Semantic passes when `semanticPassed` equals `totalTurns`.")
  lines.append("- Latency reports median seconds per turn and does not set a pass/fail gate.")
  if summary["skipped"]:
    lines.append("")
    lines.append("## Skipped Artifacts")
    lines.append("")
    lines.append("| Artifact | Reason |")
    lines.append("| --- | --- |")
    for skipped in summary["skipped"]:
      lines.append(f"| `{skipped['path']}` | {skipped['reason']} |")
  lines.append("")
  return "\n".join(lines)


def provider_cell(run: dict[str, Any]) -> str:
  provider = run["provider"]
  return f"{provider['status']} ({provider['totalErrors']} {plural(provider['totalErrors'], 'error')})"


def planner_cell(run: dict[str, Any]) -> str:
  planner = run["planner"]
  if planner["eligibleTurns"] is not None:
    return f"{planner['status']} ({planner['passedTurns']}/{planner['eligibleTurns']})"
  if planner["inferredRows"]:
    return f"{planner['status']} ({planner['inferredRowsPassed']}/{planner['inferredRows']} inferred rows)"
  return planner["status"]


def final_state_cell(run: dict[str, Any]) -> str:
  final_state = run["finalState"]
  if final_state["failures"] is None:
    return final_state["status"]
  shadowed = final_state.get("providerShadowedFailures") or 0
  if shadowed:
    return f"{final_state['status']} ({final_state['failures']}, {shadowed} shadowed)"
  return f"{final_state['status']} ({final_state['failures']})"


def flow_cell(run: dict[str, Any]) -> str:
  flow = run["flow"]
  return f"{flow['status']} ({flow['failures']})"


def voice_cell(run: dict[str, Any]) -> str:
  voice = run["voice"]
  return f"{voice['status']} ({voice['failedRows']} rows, {voice['unsafeWriteClaims']} claims)"


def semantic_cell(run: dict[str, Any]) -> str:
  semantic = run["semantic"]
  return f"{semantic['status']} ({semantic['passedTurns']}/{semantic['totalTurns']})"


def delta_cell(delta: dict[str, Any] | None, key: str) -> str:
  if delta is None:
    return "-"
  value = delta.get(key)
  if value is None:
    return "-"
  if isinstance(value, (int, float)) and value > 0:
    return f"+{value}"
  return str(value)


def pass_fail(passed: bool) -> str:
  return "pass" if passed else "fail"


def plural(count: int, singular: str) -> str:
  return singular if count == 1 else f"{singular}s"


def ratio_text(passed: int | None, total: int | None) -> str:
  if passed is None or total is None:
    return "-"
  return f"{passed}/{total}"


def value_or_dash(value: Any) -> str:
  return "-" if value is None else str(value)


def markdown_inline(value: Any) -> str:
  return str(value).replace("`", "'").replace("|", "/")


def markdown_counts(value: Any) -> str:
  if not isinstance(value, dict) or not value:
    return "-"
  parts = [f"{source}:{count}" for source, count in sorted(value.items())]
  return markdown_inline(", ".join(parts))


def int_value(value: Any) -> int | None:
  if isinstance(value, bool):
    return None
  if isinstance(value, int):
    return value
  if isinstance(value, float) and value.is_integer():
    return int(value)
  return None


def number_value(value: Any) -> float | None:
  if isinstance(value, bool):
    return None
  if isinstance(value, (int, float)):
    return float(value)
  return None


def round_value(value: float | int | None) -> float | int | None:
  if value is None:
    return None
  rounded = round(float(value), 3)
  if rounded.is_integer():
    return int(rounded)
  return rounded


def unique_text(values: Any) -> set[str]:
  return {value for value in values if isinstance(value, str) and value}


def unique_numbers(values: Any) -> set[int]:
  return {value for value in values if isinstance(value, int)}


def run_sort_key(run: dict[str, Any]) -> tuple[str, str]:
  return (run["generatedAt"], run["name"])


if __name__ == "__main__":
  sys.exit(main())
