import { describe, expect, test } from "bun:test";
import { parseIntent } from "../src/dialogue/intent.js";

describe("parseIntent", () => {
  test("parses next action prefix", () => {
    const parsed = parseIntent("next action: call supplier");
    expect(parsed.kind).toBe("next_action");
    expect(parsed.taskTitle).toBe("call supplier");
  });

  test("parses on hold", () => {
    const parsed = parseIntent("put this on hold");
    expect(parsed.kind).toBe("on_hold");
  });

  test("parses brain dump", () => {
    const parsed = parseIntent("inbox: replace kitchen bulb");
    expect(parsed.kind).toBe("brain_dump");
    expect(parsed.note).toBe("replace kitchen bulb");
  });

  test("falls back to next action for short imperative", () => {
    const parsed = parseIntent("Email landlord about renewal");
    expect(parsed.kind).toBe("next_action");
    expect(parsed.taskTitle).toBe("Email landlord about renewal");
  });
});
