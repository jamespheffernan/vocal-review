import { describe, expect, test } from "bun:test";
import { ReviewStateMachine } from "../src/review/stateMachine.js";

const projects = [
  { id: "1", name: "A", status: "active" },
  { id: "2", name: "B", status: "active" },
];

describe("ReviewStateMachine", () => {
  test("walks projects and tracks counters", () => {
    const machine = new ReviewStateMachine(projects);

    expect(machine.current()?.id).toBe("1");
    machine.markReviewed("1");
    machine.markSkipped("1");

    expect(machine.next()?.id).toBe("2");
    machine.markReviewed("2");

    expect(machine.next()).toBeNull();
    expect(machine.reviewedCount).toBe(2);
    expect(machine.skippedCount).toBe(1);
  });
});
