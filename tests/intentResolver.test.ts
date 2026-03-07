import { describe, expect, test } from "bun:test";
import { IntentResolver } from "../src/dialogue/intentResolver.js";
import { LlmIntentExtractor } from "../src/dialogue/llmIntent.js";

const noTasks: any[] = [];

describe("IntentResolver", () => {
  test("uses rule parser for clear next action", async () => {
    const resolver = new IntentResolver();
    const result = await resolver.resolve({
      userInput: "next action: email supplier",
      projectName: "Kitchen",
      tasks: noTasks,
    });

    expect(result.source).toBe("rule");
    expect(result.intent.kind).toBe("next_action");
  });

  test("falls back to llm when ambiguous", async () => {
    const llm: LlmIntentExtractor = {
      async extract() {
        return {
          intent: { kind: "brain_dump", note: "buy shower bulb" },
          confidence: 0.9,
        };
      },
    };

    const resolver = new IntentResolver(llm);
    const result = await resolver.resolve({
      userInput: "skip this and inbox buy shower bulb",
      projectName: "Home",
      tasks: noTasks,
    });

    expect(result.source).toBe("llm");
    expect(result.intent.kind).toBe("brain_dump");
    expect(result.intent.note).toBe("buy shower bulb");
  });

  test("returns unknown when llm confidence is low", async () => {
    const llm: LlmIntentExtractor = {
      async extract() {
        return {
          intent: { kind: "next_action", taskTitle: "uncertain guess" },
          confidence: 0.4,
        };
      },
    };

    const resolver = new IntentResolver(llm);
    const result = await resolver.resolve({
      userInput: "skip this and maybe do something later",
      projectName: "Work",
      tasks: noTasks,
    });

    expect(result.intent.kind).toBe("unknown");
    expect(result.source).toBe("llm");
  });
});
