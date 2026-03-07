use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::env;
use std::fs;
use std::io::{BufRead, BufReader, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, ChildStderr, ChildStdin, ChildStdout, Command, Stdio};
use std::sync::atomic::{AtomicU32, Ordering};
use std::sync::{Arc, Mutex};
use tauri::{AppHandle, Emitter, Manager, State};

#[derive(Clone)]
struct SessionEntry {
    stdin: Arc<Mutex<ChildStdin>>,
    child: Arc<Mutex<Child>>,
}

struct AppState {
    next_id: AtomicU32,
    sessions: Arc<Mutex<HashMap<u32, SessionEntry>>>,
}

impl Default for AppState {
    fn default() -> Self {
        Self {
            next_id: AtomicU32::new(1),
            sessions: Arc::new(Mutex::new(HashMap::new())),
        }
    }
}

#[derive(Deserialize)]
struct StartReviewRequest {
    repo_root: Option<String>,
    dry_run: Option<bool>,
    text_only: Option<bool>,
    limit: Option<u32>,
    include_folders: Option<Vec<String>>,
    exclude_folders: Option<Vec<String>>,
}

#[derive(Serialize)]
struct AppDefaults {
    repo_root: String,
    session_dir: String,
}

#[derive(Clone, Serialize)]
struct ReviewOutputEvent {
    session_id: u32,
    stream: String,
    line: String,
}

#[derive(Clone, Serialize)]
struct ReviewExitEvent {
    session_id: u32,
    code: i32,
}

#[derive(Serialize)]
struct SessionLogMeta {
    file_name: String,
    path: String,
    modified_unix_ms: u128,
}

fn default_repo_root() -> PathBuf {
    let manifest_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    manifest_dir
        .parent()
        .and_then(|parent| parent.parent())
        .map(Path::to_path_buf)
        .unwrap_or(manifest_dir)
}

fn default_session_dir() -> PathBuf {
    if let Ok(custom) = env::var("VOCAL_REVIEW_SESSION_DIR") {
        return PathBuf::from(custom);
    }

    if let Ok(home) = env::var("HOME") {
        return PathBuf::from(home)
            .join("Documents")
            .join("Vocal Review")
            .join("sessions");
    }

    PathBuf::from(".").join("sessions")
}

fn resolve_bun_executable() -> Result<PathBuf, String> {
    if let Ok(custom) = env::var("BUN_PATH") {
        let custom_path = PathBuf::from(custom);
        if custom_path.exists() {
            return Ok(custom_path);
        }
    }

    if let Ok(output) = Command::new("which").arg("bun").output() {
        if output.status.success() {
            let discovered = String::from_utf8_lossy(&output.stdout).trim().to_string();
            if !discovered.is_empty() {
                let discovered_path = PathBuf::from(discovered);
                if discovered_path.exists() {
                    return Ok(discovered_path);
                }
            }
        }
    }

    if let Ok(home) = env::var("HOME") {
        let user_bun = PathBuf::from(home).join(".bun").join("bin").join("bun");
        if user_bun.exists() {
            return Ok(user_bun);
        }
    }

    for candidate in ["/opt/homebrew/bin/bun", "/usr/local/bin/bun"] {
        let candidate_path = PathBuf::from(candidate);
        if candidate_path.exists() {
            return Ok(candidate_path);
        }
    }

    Err(
        "Could not find Bun executable. Set BUN_PATH, or ensure bun is installed at /opt/homebrew/bin/bun."
            .to_string(),
    )
}

fn spawn_output_reader(
    app: AppHandle,
    session_id: u32,
    stream_name: &'static str,
    stream: impl std::io::Read + Send + 'static,
) {
    std::thread::spawn(move || {
        let reader = BufReader::new(stream);
        for line_result in reader.lines() {
            if let Ok(line) = line_result {
                let payload = ReviewOutputEvent {
                    session_id,
                    stream: stream_name.to_string(),
                    line,
                };
                let _ = app.emit("review-output", payload);
            }
        }
    });
}

fn spawn_exit_watcher(
    app: AppHandle,
    sessions: Arc<Mutex<HashMap<u32, SessionEntry>>>,
    session_id: u32,
    child: Arc<Mutex<Child>>,
) {
    std::thread::spawn(move || {
        let code = child
            .lock()
            .ok()
            .and_then(|mut process| process.wait().ok())
            .and_then(|status| status.code())
            .unwrap_or(-1);

        let payload = ReviewExitEvent { session_id, code };
        let _ = app.emit("review-exit", payload);

        if let Ok(mut all) = sessions.lock() {
            all.remove(&session_id);
        }
    });
}

#[tauri::command]
fn get_defaults() -> AppDefaults {
    AppDefaults {
        repo_root: default_repo_root().to_string_lossy().to_string(),
        session_dir: default_session_dir().to_string_lossy().to_string(),
    }
}

#[tauri::command]
fn start_review(
    app: AppHandle,
    state: State<'_, AppState>,
    request: StartReviewRequest,
) -> Result<u32, String> {
    let session_id = state.next_id.fetch_add(1, Ordering::SeqCst);

    let repo_root = request
        .repo_root
        .filter(|value| !value.trim().is_empty())
        .map(PathBuf::from)
        .unwrap_or_else(default_repo_root);

    if !repo_root.exists() {
        return Err(format!(
            "Repo root does not exist: {}",
            repo_root.to_string_lossy()
        ));
    }

    if !repo_root.join("package.json").exists() {
        return Err(format!(
            "Repo root missing package.json: {}",
            repo_root.to_string_lossy()
        ));
    }

    let bun_executable = resolve_bun_executable()?;

    let mut args: Vec<String> = vec![
        "run".to_string(),
        "start".to_string(),
        "--".to_string(),
    ];

    if request.text_only.unwrap_or(false) {
        args.push("--text-only".to_string());
    }

    if request.dry_run.unwrap_or(true) {
        args.push("--dry-run".to_string());
    }

    if let Some(limit) = request.limit {
        args.push("--limit".to_string());
        args.push(limit.to_string());
    }

    if let Some(include) = request.include_folders {
        if !include.is_empty() {
            args.push("--include-folders".to_string());
            args.push(include.join(","));
        }
    }

    if let Some(exclude) = request.exclude_folders {
        if !exclude.is_empty() {
            args.push("--exclude-folders".to_string());
            args.push(exclude.join(","));
        }
    }

    let mut child = Command::new(&bun_executable)
        .args(&args)
        .current_dir(&repo_root)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .map_err(|error| {
            format!(
                "Failed to spawn review process: {error}. bun='{}' cwd='{}'",
                bun_executable.to_string_lossy(),
                repo_root.to_string_lossy()
            )
        })?;

    let stdin = child
        .stdin
        .take()
        .ok_or_else(|| "Failed to capture process stdin".to_string())?;
    let stdout: ChildStdout = child
        .stdout
        .take()
        .ok_or_else(|| "Failed to capture process stdout".to_string())?;
    let stderr: ChildStderr = child
        .stderr
        .take()
        .ok_or_else(|| "Failed to capture process stderr".to_string())?;

    let child = Arc::new(Mutex::new(child));
    let entry = SessionEntry {
        stdin: Arc::new(Mutex::new(stdin)),
        child: child.clone(),
    };

    {
        let mut all = state
            .sessions
            .lock()
            .map_err(|_| "Session state lock poisoned".to_string())?;
        all.insert(session_id, entry);
    }

    spawn_output_reader(app.clone(), session_id, "stdout", stdout);
    spawn_output_reader(app.clone(), session_id, "stderr", stderr);
    spawn_exit_watcher(app, state.sessions.clone(), session_id, child);

    Ok(session_id)
}

#[tauri::command]
fn send_input(
    state: State<'_, AppState>,
    session_id: u32,
    input: String,
) -> Result<(), String> {
    let entry = {
        let all = state
            .sessions
            .lock()
            .map_err(|_| "Session state lock poisoned".to_string())?;
        all.get(&session_id)
            .cloned()
            .ok_or_else(|| format!("No active session with id {session_id}"))?
    };

    let mut stdin = entry
        .stdin
        .lock()
        .map_err(|_| "Session stdin lock poisoned".to_string())?;

    stdin
        .write_all(input.as_bytes())
        .map_err(|error| format!("Failed to write input: {error}"))?;
    stdin
        .write_all(b"\n")
        .map_err(|error| format!("Failed to write newline: {error}"))?;
    stdin
        .flush()
        .map_err(|error| format!("Failed to flush input: {error}"))?;

    Ok(())
}

#[tauri::command]
fn stop_review(state: State<'_, AppState>, session_id: u32) -> Result<(), String> {
    let entry = {
        let mut all = state
            .sessions
            .lock()
            .map_err(|_| "Session state lock poisoned".to_string())?;
        all.remove(&session_id)
            .ok_or_else(|| format!("No active session with id {session_id}"))?
    };

    let mut child = entry
        .child
        .lock()
        .map_err(|_| "Session process lock poisoned".to_string())?;

    child
        .kill()
        .map_err(|error| format!("Failed to stop process: {error}"))?;

    Ok(())
}

#[tauri::command]
fn list_session_logs(session_dir: Option<String>) -> Result<Vec<SessionLogMeta>, String> {
    let dir = session_dir
        .filter(|value| !value.trim().is_empty())
        .map(PathBuf::from)
        .unwrap_or_else(default_session_dir);

    if !dir.exists() {
        return Ok(Vec::new());
    }

    let mut logs: Vec<SessionLogMeta> = fs::read_dir(&dir)
        .map_err(|error| format!("Failed to read session dir: {error}"))?
        .filter_map(|entry_result| entry_result.ok())
        .filter_map(|entry| {
            let path = entry.path();
            if path.extension().and_then(|ext| ext.to_str()) != Some("md") {
                return None;
            }

            let metadata = entry.metadata().ok()?;
            let modified = metadata.modified().ok()?;
            let modified_unix_ms = modified
                .duration_since(std::time::UNIX_EPOCH)
                .ok()?
                .as_millis();

            let file_name = path.file_name()?.to_string_lossy().to_string();

            Some(SessionLogMeta {
                file_name,
                path: path.to_string_lossy().to_string(),
                modified_unix_ms,
            })
        })
        .collect();

    logs.sort_by(|a, b| b.modified_unix_ms.cmp(&a.modified_unix_ms));
    Ok(logs)
}

#[tauri::command]
fn read_session_log(path: String) -> Result<String, String> {
    fs::read_to_string(path).map_err(|error| format!("Failed to read session log: {error}"))
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .setup(|app| {
            println!("Vocal Review Desktop is running. Use the app window to start a session.");

            if let Some(window) = app.get_webview_window("main") {
                let _ = window.show();
                let _ = window.set_focus();
            }

            Ok(())
        })
        .manage(AppState::default())
        .invoke_handler(tauri::generate_handler![
            get_defaults,
            start_review,
            send_input,
            stop_review,
            list_session_logs,
            read_session_log,
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
