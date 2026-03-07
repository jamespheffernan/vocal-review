import { ParsedIntent, ReviewContext } from "../types.js";

export type DialogueMode = "rapid" | "coach";

function summarizeTasksInline(tasks: ReviewContext["tasks"], max = 2): string {
  if (!tasks.length) return "No open tasks listed.";

  const names = tasks
    .slice(0, max)
    .map((task) => task.name.trim())
    .filter(Boolean)
    .join("; ");

  const extra = tasks.length > max ? ` plus ${tasks.length - max} more` : "";
  return `${names}${extra}.`;
}

export function buildSessionKickoff(totalProjects: number, mode: DialogueMode): string {
  if (mode === "coach") {
    return `Loaded ${totalProjects} active projects. We will move project by project. Speak naturally and I will confirm each decision before staging it.`;
  }

  return `Loaded ${totalProjects} active projects. We will move quickly project by project. Speak naturally and I will only ask extra confirmation when needed.`;
}

export function buildProjectTurnPrompt(context: ReviewContext, mode: DialogueMode): string {
  const { project, tasks, index, total } = context;
  const remaining = project.remainingCount ?? tasks.length;
  const folder = project.folder ? ` Folder: ${project.folder}.` : "";
  const taskSummary = summarizeTasksInline(tasks);
  const question =
    mode === "coach"
      ? "What outcome matters most this week, and what is the next physical action?"
      : "What is the next move?";

  return `Project ${index} of ${total}: ${project.name}.${folder} ${remaining} remaining. Open tasks: ${taskSummary} ${question}`;
}

export function buildClarificationPrompt(projectName: string): string {
  return `I did not catch that for ${projectName}. Say the next action, or say skip, defer, on hold, complete, inbox, or note.`;
}

export function describeIntentForProject(intent: ParsedIntent, projectName: string): string {
  switch (intent.kind) {
    case "next_action":
      return intent.taskTitle
        ? `add next action "${intent.taskTitle}" and mark ${projectName} reviewed`
        : `add a next action and mark ${projectName} reviewed`;
    case "skip":
      return `mark ${projectName} reviewed with no action changes`;
    case "defer":
      return `defer ${projectName} for now and mark it reviewed`;
    case "on_hold":
      return `set ${projectName} to on hold`;
    case "complete":
      return `mark ${projectName} complete`;
    case "brain_dump":
      return intent.note
        ? `capture "${intent.note}" to inbox and mark ${projectName} reviewed`
        : `capture an inbox item and mark ${projectName} reviewed`;
    case "note":
      return intent.note
        ? `save note "${intent.note}" and mark ${projectName} reviewed`
        : `save a note and mark ${projectName} reviewed`;
    case "unknown":
    default:
      return `log this as a note and mark ${projectName} reviewed`;
  }
}

export function buildIntentConfirmationPrompt(intentSummary: string): string {
  return `I heard: ${intentSummary}. Say yes to confirm, or tell me the correction.`;
}

export function buildCheckpointPrompt(reviewed: number, total: number): string {
  return `Checkpoint: ${reviewed} of ${total} reviewed. Say continue, pause, or wrap.`;
}

export function buildPausePrompt(): string {
  return "Paused. Say continue when you are ready, or say wrap to end this session.";
}
