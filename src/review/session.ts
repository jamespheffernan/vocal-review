import { MacSaySpeaker, Speaker } from "../audio/speaker.js";
import {
  buildCheckpointPrompt,
  buildClarificationPrompt,
  buildIntentConfirmationPrompt,
  buildPausePrompt,
  buildProjectTurnPrompt,
  buildSessionKickoff,
  describeIntentForProject,
  type DialogueMode,
} from "../dialogue/prompting.js";
import { IntentResolver } from "../dialogue/intentResolver.js";
import { InputChannel } from "../io/input.js";
import { Terminal } from "../io/terminal.js";
import { OmniFocusService } from "../omni/service.js";
import { persistTranscript } from "../storage/transcript.js";
import { OmniProject, OmniTask, ParsedIntent, SessionOptions, SessionTurn } from "../types.js";
import { ReviewStateMachine } from "./stateMachine.js";
import { ActionStager } from "./staging.js";

export class WeeklyReviewSession {
  private readonly turns: SessionTurn[] = [];
  private readonly stager = new ActionStager();
  private readonly localFallbackSpeaker = new MacSaySpeaker();
  private primaryTtsDisabled = false;
  private readonly dialogueMode: DialogueMode =
    process.env.VOCAL_REVIEW_DIALOGUE_MODE?.toLowerCase() === "coach" ? "coach" : "rapid";
  private readonly checkpointEvery = 5;

  constructor(
    private readonly service: OmniFocusService,
    private readonly terminal: Terminal,
    private readonly speaker: Speaker,
    private readonly input: InputChannel,
    private readonly intentResolver: IntentResolver,
    private readonly options: SessionOptions,
  ) {}

  private addTurn(role: SessionTurn["role"], content: string): void {
    this.turns.push({
      at: new Date().toISOString(),
      role,
      content,
    });
  }

  private async withTimeout<T>(promise: Promise<T>, timeoutMs: number, label: string): Promise<T> {
    let timer: ReturnType<typeof setTimeout> | undefined;
    try {
      const timeout = new Promise<T>((_, reject) => {
        timer = setTimeout(() => reject(new Error(`${label} timed out after ${timeoutMs}ms`)), timeoutMs);
      });
      return await Promise.race([promise, timeout]);
    } finally {
      if (timer) clearTimeout(timer);
    }
  }

  private async assistant(message: string): Promise<void> {
    this.terminal.print(`\nAssistant:\n${message}\n`);
    this.addTurn("assistant", message);

    const spoken = message.split("\n")[0] ?? message;

    if (this.primaryTtsDisabled) {
      try {
        await this.withTimeout(this.localFallbackSpeaker.speak(spoken), 3500, "Local TTS fallback");
      } catch {
        // Local fallback is best-effort.
      }
      return;
    }

    const configuredTtsTimeout = Number(process.env.VOCAL_REVIEW_TTS_TIMEOUT_MS ?? 12000);
    const hasTtsTimeout = Number.isFinite(configuredTtsTimeout) && configuredTtsTimeout > 0;
    try {
      if (hasTtsTimeout) {
        await this.withTimeout(this.speaker.speak(spoken), configuredTtsTimeout, "TTS");
      } else {
        await this.speaker.speak(spoken);
      }
    } catch (error) {
      this.terminal.print(`[audio] Primary TTS failed (${String(error)}). Trying local voice fallback...`);
      this.addTurn("system", `Primary TTS failed: ${String(error)}`);
      this.primaryTtsDisabled = true;
      this.terminal.print("[audio] Primary network TTS disabled for the rest of this session.");

      try {
        await this.withTimeout(this.localFallbackSpeaker.speak(spoken), 3500, "Local TTS fallback");
      } catch (fallbackError) {
        this.terminal.print(`[audio] TTS skipped (${String(fallbackError)}); continuing in text.`);
        this.addTurn("system", `TTS skipped: ${String(fallbackError)}`);
      }
    }
  }

  private async captureUserResponse(): Promise<string> {
    const response = await this.input.captureResponse();
    this.addTurn("user", response);
    return response;
  }

  private logLlmResolution(kind: ParsedIntent["kind"], confidence: number): void {
    this.addTurn("system", `Intent via LLM fallback (confidence ${confidence.toFixed(2)}): ${kind}`);
  }

  private parseYesNo(value: string): boolean | null {
    const normalized = value.toLowerCase().trim();
    if (!normalized) return null;

    const yesSignals = [
      "y",
      "yes",
      "yep",
      "yeah",
      "correct",
      "right",
      "do it",
      "sounds good",
      "confirm",
      "go ahead",
    ];
    if (yesSignals.some((signal) => normalized === signal || normalized.startsWith(`${signal} `))) {
      return true;
    }

    const noSignals = [
      "n",
      "no",
      "nope",
      "nah",
      "incorrect",
      "change",
      "not right",
      "not quite",
      "cancel",
    ];
    if (noSignals.some((signal) => normalized === signal || normalized.startsWith(`${signal} `))) {
      return false;
    }

    return null;
  }

  private parseCheckpointChoice(value: string): "continue" | "pause" | "wrap" {
    const normalized = value.toLowerCase().trim();
    if (!normalized) return "continue";

    if (
      normalized.includes("wrap") ||
      normalized.includes("stop") ||
      normalized.includes("end session") ||
      normalized === "end"
    ) {
      return "wrap";
    }

    if (normalized.includes("pause") || normalized.includes("break")) {
      return "pause";
    }

    return "continue";
  }

  private shouldConfirmIntent(intent: ParsedIntent, source: "rule" | "llm"): boolean {
    if (this.dialogueMode === "coach") return true;
    if (source === "llm") return true;

    return intent.kind === "complete" || intent.kind === "on_hold" || intent.kind === "defer";
  }

  private async resolveIntent(project: OmniProject, tasks: OmniTask[], response: string) {
    const resolution = await this.intentResolver.resolve({
      userInput: response,
      projectName: project.name,
      projectFolder: project.folder,
      tasks,
    });

    if (resolution.source === "llm") {
      this.logLlmResolution(resolution.intent.kind, resolution.confidence);
    }

    return resolution;
  }

  private async resolveIntentForProject(
    project: OmniProject,
    tasks: OmniTask[],
  ): Promise<ParsedIntent> {
    let response = await this.captureUserResponse();

    for (let attempt = 0; attempt < 4; attempt += 1) {
      const resolution = await this.resolveIntent(project, tasks, response);
      const intent = resolution.intent;

      if (intent.kind === "unknown") {
        await this.assistant(buildClarificationPrompt(project.name));
        response = await this.captureUserResponse();
        continue;
      }

      if (!this.shouldConfirmIntent(intent, resolution.source)) {
        return intent;
      }

      const summary = describeIntentForProject(intent, project.name);
      await this.assistant(buildIntentConfirmationPrompt(summary));
      const confirmation = await this.captureUserResponse();
      const yesNo = this.parseYesNo(confirmation);
      if (yesNo === true) return intent;

      if (yesNo === false) {
        await this.assistant(`Okay, what should I change for ${project.name}?`);
        response = await this.captureUserResponse();
        continue;
      }

      // If the user responded with content rather than "yes/no", treat it as a correction.
      response = confirmation;
    }

    return { kind: "unknown", note: response };
  }

  private async runCheckpoint(reviewedCount: number, total: number): Promise<"continue" | "wrap"> {
    await this.assistant(buildCheckpointPrompt(reviewedCount, total));
    let response = await this.captureUserResponse();
    let choice = this.parseCheckpointChoice(response);

    if (choice === "continue") return "continue";
    if (choice === "wrap") return "wrap";

    await this.assistant(buildPausePrompt());
    for (let attempt = 0; attempt < 5; attempt += 1) {
      response = await this.captureUserResponse();
      choice = this.parseCheckpointChoice(response);
      if (choice === "continue") return "continue";
      if (choice === "wrap") return "wrap";
      await this.assistant("Still paused. Say continue when ready, or wrap to end.");
    }

    return "continue";
  }

  private async askYesNoVoice(prompt: string, defaultValue: boolean): Promise<boolean> {
    await this.assistant(`${prompt} Say yes or no.`);
    let response = await this.captureUserResponse();
    let parsed = this.parseYesNo(response);
    if (parsed !== null) return parsed;

    await this.assistant("I did not catch yes or no. Please answer yes or no.");
    response = await this.captureUserResponse();
    parsed = this.parseYesNo(response);
    if (parsed !== null) return parsed;

    return defaultValue;
  }

  private ensureProjectReviewed(projectId: string): void {
    const alreadyStaged = this.stager
      .all()
      .some((action) => action.type === "mark_project_reviewed" && action.payload.projectId === projectId);

    if (!alreadyStaged) {
      const project = this.currentProjectMap.get(projectId);
      if (project) this.stager.stageProjectReviewed(project);
    }
  }

  private readonly currentProjectMap = new Map<string, OmniProject>();

  private async handleIntent(projectId: string, intent: ParsedIntent): Promise<void> {
    const project = this.currentProjectMap.get(projectId);
    if (!project) return;

    switch (intent.kind) {
      case "next_action": {
        if (!intent.taskTitle) {
          await this.assistant("I need the task title. Say: next action: call supplier.");
          return;
        }

        this.stager.stageCreateTask(project, intent.taskTitle);
        this.ensureProjectReviewed(project.id);
        await this.assistant(`Staged: add task '${intent.taskTitle}' to ${project.name}.`);
        break;
      }
      case "brain_dump": {
        if (intent.note) {
          this.stager.stageInboxItem(intent.note);
          await this.assistant(`Captured to inbox: ${intent.note}`);
        }
        this.ensureProjectReviewed(project.id);
        break;
      }
      case "skip": {
        this.ensureProjectReviewed(project.id);
        await this.assistant(`Okay, skipping action changes for ${project.name} and marking it reviewed.`);
        break;
      }
      case "defer": {
        this.stager.stageNote(`Deferred discussion for ${project.name}`, intent.note ?? "User deferred this project.");
        this.ensureProjectReviewed(project.id);
        await this.assistant(`Logged as deferred for now and marked ${project.name} reviewed.`);
        break;
      }
      case "on_hold": {
        this.stager.stageProjectStatus(project, "on hold");
        this.ensureProjectReviewed(project.id);
        await this.assistant(`Staged: set ${project.name} to on hold.`);
        break;
      }
      case "complete": {
        this.stager.stageProjectComplete(project);
        this.ensureProjectReviewed(project.id);
        await this.assistant(`Staged: mark ${project.name} complete.`);
        break;
      }
      case "note": {
        this.stager.stageNote(`Project note for ${project.name}`, intent.note ?? "");
        this.ensureProjectReviewed(project.id);
        await this.assistant("Noted.");
        break;
      }
      case "unknown": {
        this.stager.stageNote(`Unparsed response for ${project.name}`, intent.note ?? "Unparsed response");
        this.ensureProjectReviewed(project.id);
        await this.assistant("I logged that as a note and marked the project reviewed.");
        break;
      }
      default:
        break;
    }
  }

  async run(): Promise<{ transcriptPath: string }> {
    const startedAt = new Date().toISOString();

    await this.assistant("Starting weekly review. Loading active projects from OmniFocus.");
    this.terminal.print("[system] Fetching active projects from OmniFocus...");

    const projectLoadTimeoutMs = Number(process.env.VOCAL_REVIEW_PROJECT_LOAD_TIMEOUT_MS ?? 60_000);

    const projects = await this.withTimeout(
      this.service.listActiveProjects({
        includeFolders: this.options.includeFolders,
        excludeFolders: this.options.excludeFolders,
        limit: this.options.limit,
      }),
      projectLoadTimeoutMs,
      "OmniFocus project load",
    );

    this.terminal.print(`[system] Loaded ${projects.length} active project(s).`);

    if (!projects.length) {
      await this.assistant("No active projects matched your filters. Ending session.");

      const emptySummary = {
        startedAt,
        endedAt: new Date().toISOString(),
        reviewedCount: 0,
        skippedCount: 0,
        stagedCount: 0,
        committed: false,
        appliedResults: [],
      };

      const transcriptPath = await persistTranscript({
        sessionDir: this.options.sessionDir,
        turns: this.turns,
        summary: emptySummary,
        stagedActions: [],
      });

      return { transcriptPath };
    }

    projects.forEach((project) => {
      this.currentProjectMap.set(project.id, project);
    });

    const machine = new ReviewStateMachine(projects);
    await this.assistant(buildSessionKickoff(projects.length, this.dialogueMode));

    let project = machine.current();
    while (project) {
      const taskLoadTimeoutMs = Number(process.env.VOCAL_REVIEW_TASK_LOAD_TIMEOUT_MS ?? 15_000);
      const tasks = await this.withTimeout(
        this.service.listProjectTasks(project.name),
        taskLoadTimeoutMs,
        `Task load for '${project.name}'`,
      ).catch((error) => {
        this.terminal.print(`[warn] Task load failed for '${project?.name}': ${String(error)}`);
        this.addTurn("system", `Task load failed for '${project?.name}': ${String(error)}`);
        return [];
      });
      const context = {
        project,
        tasks,
        index: machine.index + 1,
        total: machine.total,
      };

      await this.assistant(buildProjectTurnPrompt(context, this.dialogueMode));
      const intent = await this.resolveIntentForProject(project, tasks);

      await this.handleIntent(project.id, intent);
      if (intent.kind === "skip") {
        machine.markSkipped(project.id);
      }
      machine.markReviewed(project.id);

      if (machine.reviewedCount % this.checkpointEvery === 0 && machine.reviewedCount < machine.total) {
        const checkpoint = await this.runCheckpoint(machine.reviewedCount, machine.total);
        if (checkpoint === "wrap") {
          await this.assistant("Wrapping here. I will save progress and prepare your staged summary.");
          break;
        }
      }

      project = machine.next();
    }

    const wantsBrainDump = await this.askYesNoVoice(
      "Any loose ideas to capture to OmniFocus inbox now?",
      false,
    );
    if (wantsBrainDump) {
      await this.assistant("Say one item, or say a comma-separated list.");
      const dump = await this.captureUserResponse();
      dump
        .split(",")
        .map((item) => item.trim())
        .filter(Boolean)
        .forEach((item) => this.stager.stageInboxItem(item));
    }

    if (this.stager.isEmpty()) {
      await this.assistant("No changes were staged this session.");
    } else {
      await this.assistant(`Staged ${this.stager.count()} change(s). Review:`);
      this.stager.summarize().forEach((line) => this.terminal.print(line));
    }

    const shouldCommit = this.stager.isEmpty()
      ? false
      : await this.askYesNoVoice(
          this.options.dryRun
            ? "Apply staged actions in dry-run mode?"
            : "Commit staged changes to OmniFocus?",
          false,
        );

    const appliedResults = shouldCommit
      ? await this.stager.applyAll(this.service, this.options.dryRun)
      : [];

    const endedAt = new Date().toISOString();
    const summary = {
      startedAt,
      endedAt,
      reviewedCount: machine.reviewedCount,
      skippedCount: machine.skippedCount,
      stagedCount: this.stager.count(),
      committed: shouldCommit,
      appliedResults,
    };

    const transcriptPath = await persistTranscript({
      sessionDir: this.options.sessionDir,
      turns: this.turns,
      summary,
      stagedActions: this.stager.all(),
    });

    const finalMessage = shouldCommit
      ? "Weekly review complete. Changes applied and session transcript saved."
      : "Weekly review complete. No OmniFocus writes were committed. Transcript saved.";

    await this.assistant(finalMessage);

    return { transcriptPath };
  }
}
