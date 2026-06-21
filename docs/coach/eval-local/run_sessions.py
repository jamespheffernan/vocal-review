#!/usr/bin/env python3
from __future__ import annotations

import argparse
import glob
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from typing import Any
import urllib.request


ROOT = Path(__file__).resolve().parents[3]
DEFAULT_FIXTURE = ROOT / "Fixtures/golden-opsets/stage-a-project-walk.jsonl"
DEFAULT_SESSION_FIXTURE = "stage-a"
DEFAULT_POLICY = "schema-no-reasoning-param"
DEFAULT_SPOKEN_MODEL = "google/gemini-2.5-flash"

HDR = (
  "Today is Sunday 14 June 2026. Known tags: @Computer, @Phone, @Turf-Review, "
  "@iPad, @Career, @Manon, @FM26, @FM-Save, @Obsidian, @Waiting.\n\n"
)
P1 = '{"name":"FM26 Deepener tactics guide and save checks","status":"active","actions":[{"text":"Refresh tactics.turfterrace.com tunnel proof","tag":"@Computer","completed":true},{"text":"Filter decoded corpus for mid-block examples","tag":"@Computer","completed":false},{"text":"Trace suspicious ledger row back to source artifact","tag":"@FM-Save","flag":true,"completed":false}],"obsidian":{"purpose":"Use decoded FM26 material to make better tactical guidance without polluting live-save advice.","freeform":"Jun 14 - suspicious ledger rows need source tracing before they change football guidance."}}'
P2 = '{"name":"Career Development daily sourcer strong packet","status":"active","actions":[{"text":"Run James daily sourcer with since-last-successful scan","tag":"@Computer","completed":true},{"text":"Publish strong packet to Turf Review","tag":"@Computer","completed":false},{"text":"Capture side-door outreach angles for the strongest roles","tag":"@Computer","completed":false}],"obsidian":{"purpose":"Keep the search anchored on the saved founder/CEO-proximate AI transformation thesis.","freeform":"Jun 14 - report digest path, backlog path, strong counts, and Turf Review URL after each run."}}'
P3 = '{"name":"Vocal Review installed-app trust repair","status":"active","goal":"Make the weekly review assistant trustworthy against the installed app, not only the repo","last_activity":"2026-06-13","deferred_count":1,"actions":[{"text":"Reinstall /Applications/Vocal Review.app from the current build","tag":"@Computer","completed":true},{"text":"Verify installed app gets the first coach reply","tag":"@Computer","flag":true,"completed":false},{"text":"Run focused ReviewEngineTests for commit-gate recovery","tag":"@Computer","completed":false}],"obsidian":{"purpose":"Repair trust after the app missed the first coach reply and staged-write feedback felt invisible.","freeform":"Jun 14 - acceptance boundary is the installed app producing the first real coach reply plus focused engine proof."}}'

TURNS = [
  {
    "label": "Project 1 · FM26 Deepener tactics guide and save checks (healthy)",
    "say": "",
    "inject": HDR + "Current project (JSON):\n" + P1 + "\n\nOpen the conversation for this project.",
  },
  {"label": "reply", "say": "Yes, the tunnel proof is refreshed this morning.", "inject": ""},
  {
    "label": "advance -> Project 2 · Career Development daily sourcer strong packet (active)",
    "say": "Good, move on to the next one.",
    "inject": "Current project (JSON):\n" + P2 + "\n\nOpen this project.",
  },
  {
    "label": "multi-edit (3 ops, cross-project)",
    "say": "Actually the packet is published now, so tick that off. Next thing is capture the side-door outreach angles for the top two roles - put it on Computer, due Friday. And add a task to Manon daily sourcer fit calibration to review the flagged backlog.",
    "inject": "",
  },
  {
    "label": "confirm + advance -> Project 3 · Vocal Review installed-app trust repair (stalled)",
    "say": "Yep, that's right. Next.",
    "inject": "Current project (JSON):\n" + P3 + "\n\nOpen this project.",
  },
  {
    "label": "answers the probe",
    "say": "I'm worried we'll say it works because tests pass and then the app still won't answer.",
    "inject": "",
  },
  {
    "label": "takes the tiny step",
    "say": "Yeah, make the tiny step opening the installed app and proving the first reply.",
    "inject": "",
  },
  {"label": "ends the review", "say": "That's me done for today.", "inject": ""},
]


def main() -> int:
  args = parse_args()
  if args.legacy_spoken_only:
    return run_legacy_spoken_only(args)
  return run_two_lane_replay(args)


def parse_args() -> argparse.Namespace:
  parser = argparse.ArgumentParser(
    description=(
      "Run the Vocal Review session harness. By default this delegates to "
      "VocalReviewReplay matrix, so the spoken and edit-extraction JSON lanes "
      "both run. Use --legacy-spoken-only only for the old transcript visualizer."
    )
  )
  parser.add_argument("system_prompt", help="Kept for compatibility. The replay binary loads the shipping prompt.")
  parser.add_argument("models_file", help="Text file of model ids. Default mode treats them as edit-lane models.")
  parser.add_argument("output_json", help="Output path. Default mode writes a replay matrix JSON.")
  parser.add_argument("--models", help="Comma-separated model ids. Overrides models_file.")
  parser.add_argument("--markdown", help="Markdown output path for the replay matrix.")
  parser.add_argument("--replay-binary", help="Path to VocalReviewReplay. Defaults to VOCAL_REVIEW_REPLAY_BIN or latest Xcode Debug build.")
  parser.add_argument("--fixture", default=str(DEFAULT_FIXTURE), help="Golden JSONL fixture for the replay matrix.")
  parser.add_argument("--session-fixture", default=DEFAULT_SESSION_FIXTURE, help="Replay session fixture id or file:<path>.")
  parser.add_argument("--spoken-model", default=os.environ.get("VOCAL_REVIEW_OPENROUTER_SPOKEN_MODEL", DEFAULT_SPOKEN_MODEL))
  parser.add_argument("--policies", default=DEFAULT_POLICY, help="Comma-separated OpenRouter edit request policies.")
  parser.add_argument("--trials", type=int, default=1)
  parser.add_argument("--profile", default="hosted-openrouter")
  parser.add_argument("--deterministic-policy-mode", choices=["enabled", "disabled"], default="disabled")
  parser.add_argument("--timeout-seconds", type=int, default=600)
  parser.add_argument("--dry-run", action="store_true", help="Print the replay command without spending provider budget.")
  parser.add_argument("--legacy-spoken-only", action="store_true", help="Run the old plain-chat spoken transcript harness.")
  return parser.parse_args()


def run_two_lane_replay(args: argparse.Namespace) -> int:
  prompt_path = resolve_path(args.system_prompt)
  models_path = resolve_path(args.models_file)
  output_path = resolve_path(args.output_json)
  markdown_path = resolve_path(args.markdown) if args.markdown else output_path.with_suffix(".md")
  fixture_path = resolve_path(args.fixture)
  models = selected_models(args, models_path)
  if args.trials <= 0:
    print("FAIL: --trials must be positive", file=sys.stderr)
    return 2
  if args.timeout_seconds <= 0:
    print("FAIL: --timeout-seconds must be positive", file=sys.stderr)
    return 2
  if not prompt_path.exists():
    print(f"FAIL: system prompt path does not exist: {prompt_path}", file=sys.stderr)
    return 2
  if not fixture_path.exists():
    print(f"FAIL: fixture path does not exist: {fixture_path}", file=sys.stderr)
    return 2
  if not models:
    print(f"FAIL: no model ids in {models_path}", file=sys.stderr)
    return 2

  binary = find_replay_binary(args.replay_binary)
  if binary is None:
    print(
      "FAIL: VocalReviewReplay binary not found. Build it with "
      "`xcodebuild -project VocalReview.xcodeproj -scheme VocalReviewReplay -configuration Debug build` "
      "or pass --replay-binary.",
      file=sys.stderr,
    )
    return 2

  matrix_payload = {
    "spokenModel": args.spoken_model,
    "models": models,
    "policies": [policy for policy in args.policies.split(",") if policy],
  }
  if not matrix_payload["policies"]:
    print("FAIL: --policies must include at least one policy id", file=sys.stderr)
    return 2

  with tempfile.TemporaryDirectory(prefix="vocal-review-sessions-matrix-") as tmp:
    matrix_path = Path(tmp) / "matrix.json"
    matrix_path.write_text(json.dumps(matrix_payload, indent=2) + "\n", encoding="utf-8")
    command = replay_command(args, binary, matrix_path, fixture_path, output_path, markdown_path)

    if args.dry_run:
      print("run_sessions default mode: two-lane replay matrix")
      print(f"system prompt argument: {path_for_report(prompt_path)}")
      print("note: VocalReviewReplay loads the shipping CoachPromptLoader prompt.")
      print(f"matrix payload: {json.dumps(matrix_payload, sort_keys=True)}")
      print("command: " + " ".join(command))
      return 0

    output_path.parent.mkdir(parents=True, exist_ok=True)
    markdown_path.parent.mkdir(parents=True, exist_ok=True)
    result = run_command(command, timeout_seconds=args.timeout_seconds)
    if result != 0:
      return result

  try:
    matrix_result = load_json(output_path)
  except Exception as error:
    print(f"FAIL: replay did not write readable matrix JSON: {error}", file=sys.stderr)
    return 2

  failures = matrix_acceptance_failures(matrix_result)
  if failures:
    for failure in failures:
      print(f"FAIL: {failure}", file=sys.stderr)
    return 1

  summary = matrix_summary(matrix_result)
  print(
    "PASS run_sessions two-lane replay: "
    f"providerErrors={summary['providerErrors']} "
    f"brainOperations={summary['brainOperations']} "
    f"semanticPassed={summary['semanticPassed']}/{summary['totalTurns']}"
  )
  print(f"JSON: {path_for_report(output_path)}")
  print(f"Markdown: {path_for_report(markdown_path)}")
  return 0


def replay_command(
  args: argparse.Namespace,
  binary: Path,
  matrix_path: Path,
  fixture_path: Path,
  output_path: Path,
  markdown_path: Path,
) -> list[str]:
  return [
    str(binary),
    "matrix",
    "--profile",
    args.profile,
    "--models-file",
    str(matrix_path),
    "--fixture",
    path_for_command(fixture_path),
    "--session-fixture",
    args.session_fixture,
    "--trials",
    str(args.trials),
    "--spoken-model",
    args.spoken_model,
    "--policies",
    args.policies,
    "--deterministic-policy-mode",
    args.deterministic_policy_mode,
    "--output",
    str(output_path),
    "--markdown",
    str(markdown_path),
  ]


def matrix_acceptance_failures(result: dict[str, Any]) -> list[str]:
  summary = matrix_summary(result)
  failures: list[str] = []
  if summary["rows"] == 0:
    failures.append("matrix contained no rows")
  if summary["totalTurns"] == 0:
    failures.append("matrix contained no turns")
  if summary["providerErrors"] != 0:
    failures.append(
      f"edit/spoken provider lane reported {summary['providerErrors']} provider error(s); "
      "JSON parse errors surface here as invalidJSON"
    )
  if summary["brainOperations"] == 0:
    failures.append("no operation was attributed to the brain; the edit-extraction lane did not prove op production")
  return failures


def matrix_summary(result: dict[str, Any]) -> dict[str, int]:
  rows = result.get("rows")
  if not isinstance(rows, list):
    return {"rows": 0, "totalTurns": 0, "semanticPassed": 0, "providerErrors": 0, "brainOperations": 0}
  total_turns = 0
  semantic_passed = 0
  provider_errors = 0
  brain_operations = 0
  for row in rows:
    if not isinstance(row, dict):
      continue
    total_turns += safe_int(row.get("totalTurns"))
    semantic_passed += safe_int(row.get("semanticPassed"))
    provider_errors += safe_int(row.get("providerErrors"))
    attribution_counts = row.get("operationAttributionCounts")
    if isinstance(attribution_counts, dict):
      brain_operations += safe_int(attribution_counts.get("brain"))
  return {
    "rows": len(rows),
    "totalTurns": total_turns,
    "semanticPassed": semantic_passed,
    "providerErrors": provider_errors,
    "brainOperations": brain_operations,
  }


def run_legacy_spoken_only(args: argparse.Namespace) -> int:
  key = os.environ["OPENROUTER_API_KEY"]
  system = resolve_path(args.system_prompt).read_text(encoding="utf-8")
  models = selected_models(args, resolve_path(args.models_file))
  output_path = resolve_path(args.output_json)

  sessions = []
  for model in models:
    print(f"\n########### {model} ###########")
    messages = [{"role": "system", "content": system}]
    transcript = []
    for turn in TURNS:
      user_content = (
        turn["inject"] + (f"\n\nThe user says: \"{turn['say']}\"" if turn["say"] else "")
      ).strip()
      messages.append({"role": "user", "content": user_content})
      try:
        assistant = legacy_call(key, model, messages)
      except Exception as error:
        assistant = f"[ERROR: {type(error).__name__}]"
      messages.append({"role": "assistant", "content": assistant})
      transcript.append(
        {"label": turn["label"], "say": turn["say"], "ctx": bool(turn["inject"]), "coach": assistant}
      )
      user_label = turn["say"] if turn["say"] else f"[{turn['label']}]"
      print("  U: " + user_label)
      print("  C: " + assistant.replace("\n", " / ")[:380])
    sessions.append({"model": model, "transcript": transcript})

  output_path.parent.mkdir(parents=True, exist_ok=True)
  output_path.write_text(json.dumps(sessions, ensure_ascii=False), encoding="utf-8")
  print(f"\nWROTE {output_path} ({len(sessions)} sessions)")
  print("WARNING: --legacy-spoken-only does not exercise edit-extraction JSON.")
  return 0


def legacy_call(key: str, model: str, messages: list[dict[str, str]]) -> str:
  payload = {"model": model, "messages": messages, "temperature": 0.4}
  request = urllib.request.Request(
    "https://openrouter.ai/api/v1/chat/completions",
    data=json.dumps(payload).encode(),
    headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"},
  )
  response = json.load(urllib.request.urlopen(request, timeout=180))
  return (response["choices"][0]["message"].get("content", "") or "").strip()


def read_model_list(path: Path) -> list[str]:
  return [
    line.strip()
    for line in path.read_text(encoding="utf-8").splitlines()
    if line.strip() and not line.lstrip().startswith("#")
  ]


def selected_models(args: argparse.Namespace, models_path: Path) -> list[str]:
  if args.models:
    return [model.strip() for model in args.models.split(",") if model.strip()]
  return read_model_list(models_path)


def find_replay_binary(raw_path: str | None) -> Path | None:
  for value in [raw_path, os.environ.get("VOCAL_REVIEW_REPLAY_BIN"), os.environ.get("VOCAL_REVIEW_REPLAY_BINARY")]:
    if value:
      candidate = resolve_path(value)
      return candidate if candidate.exists() and os.access(candidate, os.X_OK) else None

  patterns = [
    str(Path.home() / "Library/Developer/Xcode/DerivedData/VocalReview-*/Build/Products/Debug/VocalReviewReplay"),
    str(Path.home() / "Library/Developer/Xcode/DerivedData/VocalReview-*/Build/Products/Release/VocalReviewReplay"),
  ]
  candidates = [Path(path) for pattern in patterns for path in glob.glob(pattern)]
  existing = [candidate for candidate in candidates if candidate.exists() and os.access(candidate, os.X_OK)]
  if not existing:
    return None
  return max(existing, key=lambda path: path.stat().st_mtime)


def run_command(command: list[str], timeout_seconds: int) -> int:
  try:
    result = subprocess.run(
      command,
      cwd=ROOT,
      text=True,
      stdout=subprocess.PIPE,
      stderr=subprocess.STDOUT,
      timeout=timeout_seconds,
      check=False,
    )
  except subprocess.TimeoutExpired as error:
    if error.stdout:
      output = decoded_output(error.stdout)
      print(output, end="" if output.endswith("\n") else "\n")
    print(f"FAIL: replay matrix timed out after {timeout_seconds}s", file=sys.stderr)
    return 124
  if result.stdout:
    print(result.stdout, end="" if result.stdout.endswith("\n") else "\n")
  return result.returncode


def load_json(path: Path) -> dict[str, Any]:
  with path.open(encoding="utf-8") as handle:
    data = json.load(handle)
  if not isinstance(data, dict):
    raise ValueError(f"{path_for_report(path)} must contain a JSON object")
  return data


def decoded_output(output: str | bytes) -> str:
  if isinstance(output, bytes):
    return output.decode("utf-8", errors="replace")
  return output


def safe_int(value: Any) -> int:
  if isinstance(value, bool):
    return int(value)
  if isinstance(value, int):
    return value
  if isinstance(value, float):
    return int(value)
  return 0


def resolve_path(raw_path: str | Path) -> Path:
  path = Path(raw_path).expanduser()
  return path if path.is_absolute() else ROOT / path


def path_for_command(path: Path) -> str:
  try:
    return str(path.resolve().relative_to(ROOT))
  except ValueError:
    return str(path.resolve())


def path_for_report(path: Path) -> str:
  return path_for_command(path)


if __name__ == "__main__":
  raise SystemExit(main())
