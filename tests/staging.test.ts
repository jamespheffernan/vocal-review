import { describe, expect, test } from "bun:test";
import { ActionStager } from "../src/review/staging.js";

const project = { id: "p1", name: "Project", status: "active" };

describe("ActionStager", () => {
  test("stages create task and review actions", () => {
    const stager = new ActionStager();
    stager.stageCreateTask(project, "Call supplier");
    stager.stageProjectReviewed(project);

    expect(stager.count()).toBe(2);
    expect(stager.summarize()[0]).toContain("Create task");
    expect(stager.summarize()[1]).toContain("Mark project reviewed");
  });
});
