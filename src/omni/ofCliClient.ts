import { runCommand } from "../util/command.js";
import { OmniProject, OmniTask, ProjectStatus } from "../types.js";

interface CreateTaskInput {
  projectName: string;
  title: string;
  tags?: string[];
}

export class OfCliClient {
  constructor(private readonly ofPath: string) {}

  private async runJsonCommand<T>(args: string[]): Promise<T> {
    const result = await runCommand(this.ofPath, args, { timeoutMs: 45_000 });
    if (result.code !== 0) {
      throw new Error(`of command failed: ${result.stderr || result.stdout}`);
    }

    try {
      return JSON.parse(result.stdout) as T;
    } catch (error) {
      throw new Error(`Failed to parse OmniFocus CLI JSON output: ${String(error)}`);
    }
  }

  async listActiveProjects(): Promise<OmniProject[]> {
    const projects = await this.runJsonCommand<OmniProject[]>([
      "project",
      "list",
      "--status",
      "active",
    ]);

    return projects;
  }

  async listTasksByProject(projectName: string): Promise<OmniTask[]> {
    const tasks = await this.runJsonCommand<OmniTask[]>([
      "task",
      "list",
      "--project",
      projectName,
    ]);

    return tasks;
  }

  async createTask(input: CreateTaskInput): Promise<void> {
    const args = ["task", "create", input.title, "--project", input.projectName];

    if (input.tags && input.tags.length) {
      args.push("--tag", ...input.tags);
    }

    const result = await runCommand(this.ofPath, args, { timeoutMs: 30_000 });
    if (result.code !== 0) {
      throw new Error(`Failed to create task: ${result.stderr || result.stdout}`);
    }
  }

  async updateProjectStatus(projectIdOrName: string, status: ProjectStatus): Promise<void> {
    const result = await runCommand(
      this.ofPath,
      ["project", "update", projectIdOrName, "--status", status],
      { timeoutMs: 30_000 },
    );

    if (result.code !== 0) {
      throw new Error(`Failed to update project status: ${result.stderr || result.stdout}`);
    }
  }

  async addInboxItem(title: string): Promise<void> {
    const result = await runCommand(this.ofPath, ["inbox", "add", title], {
      timeoutMs: 30_000,
    });

    if (result.code !== 0) {
      throw new Error(`Failed to add inbox item: ${result.stderr || result.stdout}`);
    }
  }
}
