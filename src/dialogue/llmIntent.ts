import { OmniTask, ParsedIntent } from "../types.js";

export interface LlmIntentResult {
  intent: ParsedIntent;
  confidence: number;
}

export interface LlmIntentExtractor {
  extract(args: {
    userInput: string;
    projectName: string;
    projectFolder?: string;
    tasks: OmniTask[];
  }): Promise<LlmIntentResult | null>;
}

interface OpenAiChatCompletionResponse {
  choices?: Array<{
    message?: {
      content?: string | null;
    };
  }>;
}

function normalizeKind(value: string | undefined): ParsedIntent["kind"] {
  const normalized = (value ?? "").trim().toLowerCase();

  switch (normalized) {
    case "next_action":
    case "skip":
    case "defer":
    case "complete":
    case "on_hold":
    case "brain_dump":
    case "note":
      return normalized;
    default:
      return "unknown";
  }
}

export class OpenAiIntentExtractor implements LlmIntentExtractor {
  constructor(
    private readonly apiKey: string,
    private readonly model = process.env.OPENAI_INTENT_MODEL ?? "gpt-4.1-mini",
  ) {}

  async extract(args: {
    userInput: string;
    projectName: string;
    projectFolder?: string;
    tasks: OmniTask[];
  }): Promise<LlmIntentResult | null> {
    const taskSnippet = args.tasks
      .slice(0, 6)
      .map((task) => `- ${task.name}`)
      .join("\n");

    const systemPrompt = [
      "You convert GTD weekly-review user utterances into a single structured intent.",
      "Return STRICT JSON only with keys: kind, taskTitle, note, confidence.",
      "kind must be one of: next_action, skip, defer, complete, on_hold, brain_dump, note, unknown.",
      "confidence must be a number between 0 and 1.",
      "If uncertain, output kind='unknown' and confidence < 0.6.",
      "Prefer safety: never infer destructive actions from vague language.",
    ].join(" ");

    const userPrompt = [
      `Project: ${args.projectName}`,
      `Folder: ${args.projectFolder ?? "Unknown"}`,
      "Open tasks:",
      taskSnippet || "(none)",
      "",
      `User said: ${args.userInput}`,
      "",
      "Produce JSON now.",
    ].join("\n");

    const response = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${this.apiKey}`,
      },
      body: JSON.stringify({
        model: this.model,
        temperature: 0,
        response_format: { type: "json_object" },
        messages: [
          { role: "system", content: systemPrompt },
          { role: "user", content: userPrompt },
        ],
      }),
    });

    if (!response.ok) {
      return null;
    }

    const payload = (await response.json()) as OpenAiChatCompletionResponse;
    const content = payload.choices?.[0]?.message?.content;
    if (!content) return null;

    let parsed: Record<string, unknown>;
    try {
      parsed = JSON.parse(content) as Record<string, unknown>;
    } catch {
      return null;
    }

    const intent: ParsedIntent = {
      kind: normalizeKind(typeof parsed.kind === "string" ? parsed.kind : undefined),
      taskTitle: typeof parsed.taskTitle === "string" ? parsed.taskTitle.trim() : undefined,
      note: typeof parsed.note === "string" ? parsed.note.trim() : undefined,
    };

    const confidenceRaw = parsed.confidence;
    const confidence = typeof confidenceRaw === "number" ? Math.min(1, Math.max(0, confidenceRaw)) : 0;

    return {
      intent,
      confidence,
    };
  }
}
