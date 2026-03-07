import { ActionResult, OmniProject, OmniTask, ProjectStatus, StagedAction } from "../types.js";
import { runCommand } from "../util/command.js";
import { OfCliClient } from "./ofCliClient.js";
import { markProjectReviewed } from "./markReviewedJxa.js";

export class OmniFocusService {
  constructor(private readonly client: OfCliClient) {}

  async listActiveProjects(filters?: {
    includeFolders?: string[];
    excludeFolders?: string[];
    limit?: number;
  }): Promise<OmniProject[]> {
    const projects = await this.client.listActiveProjects();

    const includeSet = new Set((filters?.includeFolders ?? []).map((value) => value.toLowerCase()));
    const excludeSet = new Set((filters?.excludeFolders ?? []).map((value) => value.toLowerCase()));

    const filtered = projects.filter((project) => {
      const folder = (project.folder ?? "").toLowerCase();

      if (includeSet.size && !includeSet.has(folder)) return false;
      if (excludeSet.size && excludeSet.has(folder)) return false;
      return true;
    });

    const sorted = filtered.sort((a, b) => {
      const folderCompare = (a.folder ?? "").localeCompare(b.folder ?? "");
      if (folderCompare !== 0) return folderCompare;
      return a.name.localeCompare(b.name);
    });

    if (!filters?.limit || filters.limit <= 0) return sorted;
    return sorted.slice(0, filters.limit);
  }

  async listProjectTasks(projectName: string): Promise<OmniTask[]> {
    return this.client.listTasksByProject(projectName);
  }

  async applyStagedAction(action: StagedAction, dryRun: boolean): Promise<ActionResult> {
    if (dryRun) {
      return {
        actionId: action.id,
        ok: true,
        message: `[dry-run] ${action.description}`,
      };
    }

    try {
      switch (action.type) {
        case "create_task": {
          const projectName = String(action.payload.projectName ?? "");
          const title = String(action.payload.title ?? "");
          const tags = Array.isArray(action.payload.tags)
            ? action.payload.tags.map((item) => String(item))
            : undefined;
          await this.client.createTask({ projectName, title, tags });
          break;
        }
        case "mark_project_reviewed": {
          const projectId = String(action.payload.projectId ?? "");
          await markProjectReviewed(projectId);
          break;
        }
        case "mark_project_complete": {
          const projectId = String(action.payload.projectId ?? "");
          await this.markProjectComplete(projectId);
          break;
        }
        case "update_project_status": {
          const projectIdOrName = String(action.payload.projectIdOrName ?? "");
          const status = String(action.payload.status) as ProjectStatus;
          await this.client.updateProjectStatus(projectIdOrName, status);
          break;
        }
        case "add_inbox_item": {
          const title = String(action.payload.title ?? "");
          await this.client.addInboxItem(title);
          break;
        }
        case "note":
          break;
        default:
          throw new Error(`Unsupported action type: ${action.type as string}`);
      }

      return {
        actionId: action.id,
        ok: true,
        message: action.description,
      };
    } catch (error) {
      return {
        actionId: action.id,
        ok: false,
        message: `${action.description} :: ${String(error)}`,
      };
    }
  }

  private async markProjectComplete(projectId: string): Promise<void> {
    const script = `
const of = Application('OmniFocus');
const doc = of.defaultDocument();
const project = doc.flattenedProjects.byId('${projectId.replace(/\\/g, "\\\\").replace(/'/g, "\\'")}');
if (!project) {
  throw new Error('Project not found');
}
of.markComplete(project);
`;
    const result = await runCommand("osascript", ["-l", "JavaScript", "-e", script], {
      timeoutMs: 25_000,
    });
    if (result.code !== 0) {
      throw new Error(`Failed to complete project: ${result.stderr || result.stdout}`);
    }
  }
}
