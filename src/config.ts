import os from "node:os";
import path from "node:path";
import { SessionOptions } from "./types.js";

interface ParsedArgs {
  textOnly: boolean;
  dryRun: boolean;
  limit?: number;
  includeFolders?: string[];
  excludeFolders?: string[];
  ofPath: string;
  sessionDir: string;
}

function parseCsvFlag(value: string | undefined): string[] | undefined {
  if (!value) return undefined;
  const parts = value
    .split(",")
    .map((part) => part.trim())
    .filter(Boolean);
  return parts.length ? parts : undefined;
}

export function parseArgs(argv: string[]): ParsedArgs {
  const args = new Map<string, string | boolean>();

  for (let index = 0; index < argv.length; index += 1) {
    const token = argv[index];
    if (!token.startsWith("--")) continue;

    const [key, inlineValue] = token.split("=", 2);
    if (inlineValue !== undefined) {
      args.set(key, inlineValue);
      continue;
    }

    const next = argv[index + 1];
    if (next && !next.startsWith("--")) {
      args.set(key, next);
      index += 1;
      continue;
    }

    args.set(key, true);
  }

  const limitValue = args.get("--limit");
  const limit =
    typeof limitValue === "string" && Number.isFinite(Number(limitValue))
      ? Number(limitValue)
      : undefined;

  const home = os.homedir();

  return {
    textOnly: Boolean(args.get("--text-only")),
    dryRun: Boolean(args.get("--dry-run")),
    limit,
    includeFolders: parseCsvFlag(args.get("--include-folders") as string | undefined),
    excludeFolders: parseCsvFlag(args.get("--exclude-folders") as string | undefined),
    ofPath:
      (args.get("--of-path") as string | undefined) ??
      process.env.OF_CLI_PATH ??
      path.join(home, ".bun", "bin", "of"),
    sessionDir:
      (args.get("--session-dir") as string | undefined) ??
      process.env.VOCAL_REVIEW_SESSION_DIR ??
      path.join(home, "Documents", "Vocal Review", "sessions"),
  };
}

export function toSessionOptions(parsed: ParsedArgs): SessionOptions {
  return {
    textOnly: parsed.textOnly,
    dryRun: parsed.dryRun,
    limit: parsed.limit,
    includeFolders: parsed.includeFolders,
    excludeFolders: parsed.excludeFolders,
    ofPath: parsed.ofPath,
    sessionDir: parsed.sessionDir,
  };
}
