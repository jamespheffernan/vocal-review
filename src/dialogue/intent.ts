import { ParsedIntent } from "../types.js";

function extractAfterPrefix(text: string, prefixes: string[]): string | undefined {
  const normalized = text.trim();

  for (const prefix of prefixes) {
    const lowerPrefix = prefix.toLowerCase();
    if (normalized.toLowerCase().startsWith(lowerPrefix)) {
      const value = normalized.slice(prefix.length).replace(/^[:\-\s]+/, "").trim();
      if (value) return value;
    }
  }

  return undefined;
}

export function parseIntent(raw: string): ParsedIntent {
  const input = raw.trim();
  const lowered = input.toLowerCase();

  if (!input) return { kind: "unknown" };

  const directTask = extractAfterPrefix(input, ["next action", "task", "add task", "next"]);
  if (directTask) {
    return { kind: "next_action", taskTitle: directTask };
  }

  const brainDump = extractAfterPrefix(input, ["inbox", "brain dump", "capture"]);
  if (brainDump) {
    return { kind: "brain_dump", note: brainDump };
  }

  const note = extractAfterPrefix(input, ["note", "comment"]);
  if (note) {
    return { kind: "note", note };
  }

  if (lowered === "skip" || lowered.includes("skip this")) {
    return { kind: "skip" };
  }

  if (lowered === "defer" || lowered.includes("defer")) {
    return { kind: "defer" };
  }

  if (lowered.includes("on hold") || lowered === "hold") {
    return { kind: "on_hold" };
  }

  if (lowered === "complete" || lowered.includes("mark complete") || lowered.includes("done")) {
    return { kind: "complete" };
  }

  // Treat a short imperative sentence as a likely next action to reduce friction.
  if (input.length <= 140 && !/[.?]$/.test(input)) {
    return { kind: "next_action", taskTitle: input };
  }

  return { kind: "unknown", note: input };
}
