export type ProjectStatus = "active" | "on hold" | "dropped" | "completed";

export interface OmniProject {
  id: string;
  name: string;
  note?: string;
  status: ProjectStatus | string;
  folder?: string;
  sequential?: boolean;
  taskCount?: number;
  remainingCount?: number;
  tags?: string[];
}

export interface OmniTask {
  id: string;
  name: string;
  note?: string;
  completed?: boolean;
  dropped?: boolean;
  flagged?: boolean;
  dueDate?: string | null;
  deferDate?: string | null;
  project?: string;
  tags?: string[];
}

export interface SessionOptions {
  textOnly: boolean;
  dryRun: boolean;
  limit?: number;
  includeFolders?: string[];
  excludeFolders?: string[];
  ofPath: string;
  sessionDir: string;
}

export interface ReviewContext {
  project: OmniProject;
  tasks: OmniTask[];
  index: number;
  total: number;
}

export type StagedActionType =
  | "mark_project_reviewed"
  | "mark_project_complete"
  | "create_task"
  | "update_project_status"
  | "add_inbox_item"
  | "note";

export interface StagedAction {
  id: string;
  type: StagedActionType;
  description: string;
  payload: Record<string, unknown>;
}

export interface ActionResult {
  actionId: string;
  ok: boolean;
  message: string;
}

export interface SessionTurn {
  at: string;
  role: "assistant" | "user" | "system";
  content: string;
}

export interface ReviewSummary {
  startedAt: string;
  endedAt: string;
  reviewedCount: number;
  skippedCount: number;
  stagedCount: number;
  committed: boolean;
  appliedResults: ActionResult[];
}

export interface ParsedIntent {
  kind:
    | "next_action"
    | "skip"
    | "defer"
    | "complete"
    | "on_hold"
    | "brain_dump"
    | "note"
    | "unknown";
  taskTitle?: string;
  note?: string;
}

export interface IntentResolution {
  intent: ParsedIntent;
  source: "rule" | "llm";
  confidence: number;
}
