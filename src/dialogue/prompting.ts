import { OmniProject, OmniTask, ReviewContext } from "../types.js";

function summarizeTasks(tasks: OmniTask[], max = 3): string {
  if (!tasks.length) return "No open tasks are visible in this project.";

  const snippet = tasks.slice(0, max).map((task) => `- ${task.name}`);
  const extra = tasks.length > max ? `\n- ...and ${tasks.length - max} more` : "";
  return `${snippet.join("\n")}${extra}`;
}

export function buildProjectIntro(context: ReviewContext): string {
  const { project, tasks, index, total } = context;
  const remaining = project.remainingCount ?? tasks.length;

  return [
    `Project ${index}/${total}: ${project.name}`,
    `Folder: ${project.folder ?? "Unfoldered"}`,
    `Remaining actions: ${remaining}`,
    "Current tasks:",
    summarizeTasks(tasks),
  ].join("\n");
}

export function buildPrimaryQuestion(project: OmniProject, turn: number): string {
  const prompts = [
    `What is the single next physical action for '${project.name}'?`,
    `What needs to happen next so '${project.name}' moves forward this week?`,
    `If you had ten minutes for '${project.name}', what would you do first?`,
  ];

  return prompts[turn % prompts.length] ?? prompts[0];
}

export function buildIntentHelp(): string {
  return [
    "Say one of:",
    "- next action: <task title>",
    "- skip",
    "- defer",
    "- on hold",
    "- complete",
    "- inbox: <idea>",
    "- note: <comment>",
  ].join("\n");
}
