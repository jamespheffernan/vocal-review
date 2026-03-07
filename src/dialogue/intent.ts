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

  const normalized = lowered
    .replace(/[.!]+$/g, "")
    .replace(/\s+/g, " ")
    .trim();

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

  if (
    normalized === "skip" ||
    normalized.includes("skip this") ||
    normalized === "no change" ||
    normalized.includes("leave it as is")
  ) {
    return { kind: "skip" };
  }

  if (
    normalized === "defer" ||
    normalized.includes("defer") ||
    normalized.includes("later") ||
    normalized.includes("not this week") ||
    normalized.includes("next week") ||
    normalized.includes("not now")
  ) {
    return { kind: "defer" };
  }

  if (
    normalized.includes("on hold") ||
    normalized === "hold" ||
    normalized.includes("put this on hold") ||
    normalized.includes("park this")
  ) {
    return { kind: "on_hold" };
  }

  if (
    normalized === "complete" ||
    normalized.includes("mark complete") ||
    normalized.includes("this is done") ||
    normalized.includes("already done") ||
    normalized === "done"
  ) {
    return { kind: "complete" };
  }

  if (normalized.startsWith("capture ")) {
    const value = input.slice(input.toLowerCase().indexOf("capture ") + "capture ".length).trim();
    return value ? { kind: "brain_dump", note: value } : { kind: "brain_dump" };
  }

  if (normalized.startsWith("note that ")) {
    const value = input.slice(input.toLowerCase().indexOf("note that ") + "note that ".length).trim();
    return value ? { kind: "note", note: value } : { kind: "note" };
  }

  // Treat a short imperative sentence as a likely next action to reduce friction.
  if (input.length <= 180 && !/[?]$/.test(input)) {
    return { kind: "next_action", taskTitle: input };
  }

  return { kind: "unknown", note: input };
}
