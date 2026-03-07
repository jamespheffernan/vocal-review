import { randomUUID } from "node:crypto";
import { ActionResult, OmniProject, ProjectStatus, StagedAction } from "../types.js";
import { OmniFocusService } from "../omni/service.js";

export class ActionStager {
  private readonly actions: StagedAction[] = [];

  stageProjectReviewed(project: OmniProject): void {
    this.actions.push({
      id: randomUUID(),
      type: "mark_project_reviewed",
      description: `Mark project reviewed: ${project.name}`,
      payload: { projectId: project.id, projectName: project.name },
    });
  }

  stageCreateTask(project: OmniProject, title: string, tags?: string[]): void {
    this.actions.push({
      id: randomUUID(),
      type: "create_task",
      description: `Create task in ${project.name}: ${title}`,
      payload: { projectName: project.name, title, tags: tags ?? [] },
    });
  }

  stageProjectStatus(project: OmniProject, status: ProjectStatus): void {
    this.actions.push({
      id: randomUUID(),
      type: "update_project_status",
      description: `Set project status for ${project.name} => ${status}`,
      payload: { projectIdOrName: project.id, status },
    });
  }

  stageProjectComplete(project: OmniProject): void {
    this.actions.push({
      id: randomUUID(),
      type: "mark_project_complete",
      description: `Mark project complete: ${project.name}`,
      payload: { projectId: project.id, projectName: project.name },
    });
  }

  stageInboxItem(title: string): void {
    this.actions.push({
      id: randomUUID(),
      type: "add_inbox_item",
      description: `Add inbox item: ${title}`,
      payload: { title },
    });
  }

  stageNote(description: string, note: string): void {
    this.actions.push({
      id: randomUUID(),
      type: "note",
      description,
      payload: { note },
    });
  }

  all(): StagedAction[] {
    return [...this.actions];
  }

  count(): number {
    return this.actions.length;
  }

  isEmpty(): boolean {
    return this.actions.length === 0;
  }

  summarize(): string[] {
    return this.actions.map((action, index) => `${index + 1}. ${action.description}`);
  }

  async applyAll(service: OmniFocusService, dryRun: boolean): Promise<ActionResult[]> {
    const results: ActionResult[] = [];

    for (const action of this.actions) {
      const result = await service.applyStagedAction(action, dryRun);
      results.push(result);
    }

    return results;
  }
}
