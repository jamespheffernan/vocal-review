import { IntentResolution, OmniTask, ParsedIntent } from "../types.js";
import { parseIntent } from "./intent.js";
import { LlmIntentExtractor } from "./llmIntent.js";

function looksAmbiguous(input: string): boolean {
  const lowered = input.toLowerCase();
  const actionKeywords = [
    "next action",
    "inbox",
    "on hold",
    "complete",
    "defer",
    "skip",
    "note",
  ];

  const keywordMatches = actionKeywords.filter((keyword) => lowered.includes(keyword)).length;

  return keywordMatches > 1 || (lowered.includes(" and ") && keywordMatches >= 1);
}

export class IntentResolver {
  constructor(
    private readonly llmExtractor?: LlmIntentExtractor,
    private readonly llmThreshold = 0.65,
  ) {}

  async resolve(args: {
    userInput: string;
    projectName: string;
    projectFolder?: string;
    tasks: OmniTask[];
  }): Promise<IntentResolution> {
    const ruleIntent = parseIntent(args.userInput);
    const shouldTryLlm = ruleIntent.kind === "unknown" || looksAmbiguous(args.userInput);

    if (!shouldTryLlm || !this.llmExtractor) {
      return {
        intent: ruleIntent,
        source: "rule",
        confidence: ruleIntent.kind === "unknown" ? 0.3 : 0.9,
      };
    }

    const llmResult = await this.llmExtractor.extract(args).catch(() => null);
    if (!llmResult) {
      return {
        intent: ruleIntent,
        source: "rule",
        confidence: ruleIntent.kind === "unknown" ? 0.3 : 0.9,
      };
    }

    if (llmResult.confidence < this.llmThreshold) {
      return {
        intent: { kind: "unknown", note: args.userInput },
        source: "llm",
        confidence: llmResult.confidence,
      };
    }

    return {
      intent: normalizeIntent(llmResult.intent),
      source: "llm",
      confidence: llmResult.confidence,
    };
  }
}

function normalizeIntent(intent: ParsedIntent): ParsedIntent {
  return {
    kind: intent.kind,
    taskTitle: intent.taskTitle?.trim() || undefined,
    note: intent.note?.trim() || undefined,
  };
}
