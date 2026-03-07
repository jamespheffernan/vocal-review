import fs from "node:fs/promises";
import path from "node:path";
import { ReviewSummary, SessionTurn, StagedAction } from "../types.js";

function formatDate(dateIso: string): string {
  return new Date(dateIso).toISOString();
}

function buildFilename(startedAtIso: string): string {
  const stamp = startedAtIso.replace(/[:]/g, "-");
  return `${stamp}.md`;
}

export async function persistTranscript(options: {
  sessionDir: string;
  turns: SessionTurn[];
  summary: ReviewSummary;
  stagedActions: StagedAction[];
}): Promise<string> {
  await fs.mkdir(options.sessionDir, { recursive: true });

  const filePath = path.join(options.sessionDir, buildFilename(options.summary.startedAt));

  const lines: string[] = [];
  lines.push("# Vocal Review Session");
  lines.push("");
  lines.push(`- Started: ${formatDate(options.summary.startedAt)}`);
  lines.push(`- Ended: ${formatDate(options.summary.endedAt)}`);
  lines.push(`- Reviewed projects: ${options.summary.reviewedCount}`);
  lines.push(`- Skipped projects: ${options.summary.skippedCount}`);
  lines.push(`- Staged actions: ${options.summary.stagedCount}`);
  lines.push(`- Committed: ${options.summary.committed ? "yes" : "no"}`);
  lines.push("");

  if (options.stagedActions.length) {
    lines.push("## Staged Actions");
    lines.push("");
    options.stagedActions.forEach((action, idx) => {
      lines.push(`${idx + 1}. ${action.description}`);
    });
    lines.push("");
  }

  if (options.summary.appliedResults.length) {
    lines.push("## Apply Results");
    lines.push("");
    options.summary.appliedResults.forEach((result) => {
      const marker = result.ok ? "OK" : "ERR";
      lines.push(`- [${marker}] ${result.message}`);
    });
    lines.push("");
  }

  lines.push("## Transcript");
  lines.push("");
  options.turns.forEach((turn) => {
    lines.push(`### ${turn.role.toUpperCase()} @ ${formatDate(turn.at)}`);
    lines.push(turn.content);
    lines.push("");
  });

  await fs.writeFile(filePath, `${lines.join("\n")}\n`, "utf8");
  return filePath;
}
