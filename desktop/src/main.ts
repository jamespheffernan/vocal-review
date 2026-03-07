import { invoke } from "@tauri-apps/api/core";
import { listen } from "@tauri-apps/api/event";
import "./styles.css";

type Defaults = {
  repo_root: string;
  session_dir: string;
};

type OutputPayload = {
  session_id: number;
  stream: "stdout" | "stderr";
  line: string;
};

type ExitPayload = {
  session_id: number;
  code: number;
};

type SessionLogMeta = {
  file_name: string;
  path: string;
  modified_unix_ms: number;
};

const ui = {
  repoRoot: document.querySelector<HTMLInputElement>("#repo-root")!,
  sessionDir: document.querySelector<HTMLInputElement>("#session-dir")!,
  limit: document.querySelector<HTMLInputElement>("#limit")!,
  includeFolders: document.querySelector<HTMLInputElement>("#include-folders")!,
  excludeFolders: document.querySelector<HTMLInputElement>("#exclude-folders")!,
  dryRun: document.querySelector<HTMLInputElement>("#dry-run")!,
  textOnly: document.querySelector<HTMLInputElement>("#text-only")!,
  autoRecord: document.querySelector<HTMLInputElement>("#auto-record")!,
  startButton: document.querySelector<HTMLButtonElement>("#start-session")!,
  stopButton: document.querySelector<HTMLButtonElement>("#stop-session")!,
  refreshLogsButton: document.querySelector<HTMLButtonElement>("#refresh-logs")!,
  stream: document.querySelector<HTMLElement>("#output-stream")!,
  inputForm: document.querySelector<HTMLFormElement>("#input-form")!,
  responseInput: document.querySelector<HTMLInputElement>("#response-input")!,
  stateBadge: document.querySelector<HTMLElement>("#session-state")!,
  logsList: document.querySelector<HTMLUListElement>("#logs-list")!,
  logContent: document.querySelector<HTMLElement>("#log-content")!,
};

let activeSessionId: number | null = null;
let autoRecordCooldownUntil = 0;

function setIdleState(message = "Idle"): void {
  activeSessionId = null;
  ui.startButton.disabled = false;
  ui.stopButton.disabled = true;
  ui.responseInput.disabled = true;
  ui.stateBadge.textContent = message;
}

function setRunningState(sessionId: number): void {
  activeSessionId = sessionId;
  ui.startButton.disabled = true;
  ui.stopButton.disabled = false;
  ui.responseInput.disabled = false;
  ui.stateBadge.textContent = `Running session #${sessionId}`;
}

function appendStream(line: string): void {
  ui.stream.textContent += `${line}\n`;
  ui.stream.scrollTop = ui.stream.scrollHeight;
}

function parseCsv(value: string): string[] | undefined {
  const list = value
    .split(",")
    .map((entry) => entry.trim())
    .filter(Boolean);

  return list.length ? list : undefined;
}

async function loadDefaults(): Promise<void> {
  const defaults = await invoke<Defaults>("get_defaults");
  ui.repoRoot.value = defaults.repo_root;
  ui.sessionDir.value = defaults.session_dir;
}

async function refreshLogs(): Promise<void> {
  const logs = await invoke<SessionLogMeta[]>("list_session_logs", {
    sessionDir: ui.sessionDir.value,
  });

  ui.logsList.innerHTML = "";

  if (!logs.length) {
    const empty = document.createElement("li");
    empty.textContent = "No session logs found yet.";
    ui.logsList.appendChild(empty);
    return;
  }

  logs.forEach((log) => {
    const item = document.createElement("li");
    const button = document.createElement("button");
    const timestamp = new Date(log.modified_unix_ms).toLocaleString();
    button.textContent = `${timestamp} · ${log.file_name}`;

    button.addEventListener("click", async () => {
      const content = await invoke<string>("read_session_log", { path: log.path });
      ui.logContent.textContent = content;
    });

    item.appendChild(button);
    ui.logsList.appendChild(item);
  });
}

async function startSession(): Promise<void> {
  ui.stream.textContent = "";
  appendStream("[system] launching session...");
  if (!ui.textOnly.checked) {
    appendStream("[system] voice mode enabled: when prompted, press Send with an empty field to start recording.");
    appendStream("[system] tip: run 'bun run start -- --list-audio-devices' to verify your mic index.");
    if (ui.autoRecord.checked) {
      appendStream("[system] auto-start recording is enabled.");
    }
  }

  const limitValue = ui.limit.value.trim();
  const limit = limitValue ? Number(limitValue) : undefined;

  const sessionId = await invoke<number>("start_review", {
    request: {
      repoRoot: ui.repoRoot.value,
      dryRun: ui.dryRun.checked,
      textOnly: ui.textOnly.checked,
      limit: Number.isFinite(limit) ? limit : undefined,
      includeFolders: parseCsv(ui.includeFolders.value),
      excludeFolders: parseCsv(ui.excludeFolders.value),
    },
  });

  setRunningState(sessionId);
}

async function sendResponse(value: string): Promise<void> {
  if (activeSessionId === null) return;

  await invoke("send_input", {
    sessionId: activeSessionId,
    input: value,
  });
}

async function stopSession(): Promise<void> {
  if (activeSessionId === null) return;

  await invoke("stop_review", {
    sessionId: activeSessionId,
  });

  appendStream("[system] stop requested.");
  setIdleState("Stopping...");
}

window.addEventListener("DOMContentLoaded", async () => {
  setIdleState();
  appendStream("[system] desktop ready. Click Start Session.");
  appendStream("[system] for voice mode, keep Force Text Mode unchecked.");
  await loadDefaults();
  await refreshLogs();

  await listen<OutputPayload>("review-output", (event) => {
    if (activeSessionId === null || event.payload.session_id !== activeSessionId) return;
    const prefix = event.payload.stream === "stderr" ? "[stderr] " : "";
    appendStream(`${prefix}${event.payload.line}`);

    const shouldAutoRecord =
      !ui.textOnly.checked &&
      ui.autoRecord.checked &&
      event.payload.line.includes("Press Enter to record now");

    if (shouldAutoRecord) {
      const now = Date.now();
      if (now > autoRecordCooldownUntil) {
        autoRecordCooldownUntil = now + 2000;
        void sendResponse("")
          .then(() => appendStream("[system] auto-enter sent to start recording."))
          .catch((error) => appendStream(`[error] auto-record failed: ${String(error)}`));
      }
    }
  });

  await listen<ExitPayload>("review-exit", async (event) => {
    if (activeSessionId === null || event.payload.session_id !== activeSessionId) return;
    appendStream(`[system] session exited with code ${event.payload.code}.`);
    setIdleState(`Last exit code: ${event.payload.code}`);
    await refreshLogs();
  });

  ui.startButton.addEventListener("click", async () => {
    try {
      await startSession();
    } catch (error) {
      appendStream(`[error] ${String(error)}`);
      setIdleState("Start failed");
    }
  });

  ui.stopButton.addEventListener("click", async () => {
    try {
      await stopSession();
    } catch (error) {
      appendStream(`[error] ${String(error)}`);
    }
  });

  ui.refreshLogsButton.addEventListener("click", async () => {
    await refreshLogs();
  });

  ui.inputForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const value = ui.responseInput.value.trim();

    ui.responseInput.value = "";
    appendStream(value ? `> ${value}` : "> [ENTER]");

    try {
      await sendResponse(value);
    } catch (error) {
      appendStream(`[error] failed to send input: ${String(error)}`);
    }
  });
});
