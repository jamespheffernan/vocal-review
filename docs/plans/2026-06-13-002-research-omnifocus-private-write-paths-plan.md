# OmniFocus Private Write Path Research Plan

Status: proposed for discussion.

## Goal

Find out whether OmniFocus exposes a write path that is more reliable than the current Apple Events, JXA, and Omni Automation bridge. The output is a decision: keep and harden the supported bridge, move to one in-process batch plugin, call a private API, or stop because the only alternative is unsafe direct database mutation.

This plan does not write production data. Every live test uses sacrificial objects named with a unique `[OF Write Lab ...]` prefix.

## Questions To Answer

- Which code path does OmniFocus use when it creates, updates, completes, drops, reviews, tags, and moves tasks?
- Does that path expose a callable API outside the app process?
- Does it require an internal document, transaction, undo, sync, or encryption context?
- Can we batch many writes through one transaction?
- Can we prove every write with a read-back that survives sync and app restart?
- Which path gives the best reliability-to-maintenance ratio?

## Phase 1: Current Failure Inventory

Information to collect:

- The full list of write operations used by Blinders, Vocal Review, Project Support Materials, and related tools.
- The current implementation path for each operation: AppleScript, JXA `evaluateJavascript`, Omni Automation plugin, URL scheme, or CLI.
- Known failure classes: property/method drift, `-1700`, `-10003`, missing plugin, permissions, lock conflicts, slow batch writes, parse errors, and unverified writes.
- Existing read-back contracts and sacrificial test coverage.

How I would use it:

- Pick the operations worth reverse-engineering first.
- Avoid chasing paths that never failed.
- Build one benchmark and contract matrix that every candidate write path must pass.

Primary target operations:

- Create task under project.
- Create project.
- Update task name, note, flag, due date, defer date, and tags.
- Mark task complete or dropped.
- Mark project reviewed.
- Mark project active, on hold, complete, or dropped.
- Move or route an inbox task.
- Import a batch of tasks or projects.

## Phase 2: Non-Hopper App Inventory

Information to collect from `/Applications/OmniFocus.app`:

- App version, build number, bundle ID, signing team, entitlements, sandbox state, and automation permissions.
- Bundled frameworks, XPC services, login items, helper tools, and app extensions.
- `Info.plist` URL schemes, document types, exported UTIs, and automation-related keys.
- AppleScript dictionary output from `sdef`.
- Linked libraries from `otool -L`.
- Exported Objective-C classes and selectors from `otool`, `nm`, `strings`, and Objective-C runtime dumps.
- Local storage layout: database path, WAL files, Core Data model files, sync metadata files, and app group containers.

How I would use it:

- Separate supported automation surfaces from hidden implementation surfaces.
- Identify candidate modules before opening Hopper.
- Decide whether OmniFocus is built around Core Data, custom SQLite, OmniDataObjects, or another model layer.
- Identify whether an external process can plausibly link to a framework or must go through the running app.

## Phase 3: Hopper Static Analysis

Information to collect in Hopper:

- Class and function names matching task, project, tag, review, due date, defer date, completion, dropped, inbox, paste, TaskPaper, transaction, database, sync, undo, document, and model terms.
- Callers and callees for the public automation methods we already use, such as `markReviewed`, `markComplete`, `markDropped`, `setDueDate`, tag mutation, and paste/import.
- Code paths for URL handlers such as add, paste, and x-callback.
- Code paths for Apple Events and Omni Automation `evaluateJavascript`.
- Internal transaction boundaries: save, commit, undo group, sync journal, compact, notify, and conflict resolution.
- Object identity handling: primary keys, persistent identifiers, deep links, and task/project lookup.
- Validation and coercion logic for dates, tags, statuses, folders, projects, and inbox tasks.

How I would use it:

- Build a map from each external write surface to the internal operation it triggers.
- Identify whether current failures come from the external bridge, the public object model, or the internal model itself.
- Find any internal batch or transaction API that current scripts fail to use.
- Reject any path that skips the transaction, sync, undo, or validation layers.

## Phase 4: Write-Path Reconstruction

For each target operation, collect:

- Entry point.
- Internal model object touched.
- Method or selector that performs the mutation.
- Required preconditions.
- Transaction or save call.
- Sync or change-log side effect.
- Undo manager side effect.
- Post-write notification.
- Read-back field that proves success.
- Failure modes and thrown errors.

How I would use it:

- Produce an operation matrix with one row per write.
- Mark each row as supported bridge, private callable, internal-only, or unsafe.
- Define the minimum adapter contract for any replacement writer.
- Decide whether batch execution is possible without losing per-operation verification.

## Phase 5: Runtime Observation

Information to collect during sacrificial writes:

- Timing for one write, ten writes, one hundred writes, and a mixed commit batch.
- `log stream` entries from OmniFocus during each operation.
- File-system changes in the app group container, database, WAL, and sync metadata.
- Read-only SQLite snapshots before and after each operation.
- App restart verification.
- Sync verification after OmniFocus reports idle.
- Stack samples during slow or blocked writes.

How I would use it:

- Confirm whether Hopper's static path matches live behavior.
- Locate the real commit point.
- Measure whether the slow part is process launch, Apple Events, JavaScript evaluation, per-item commits, sync, or verification.
- Detect hidden batching already available through paste/import or internal transaction APIs.

## Phase 6: Candidate Paths

### Candidate A: One Hardened In-Process Omni Automation Plugin

Information needed:

- Whether a plugin can accept a batch payload, execute operations in one app-side call, and return structured per-operation results.
- Whether it can use internal object methods already validated by OmniFocus.
- Whether it can run read-back verification inside the same app-side session.

How I would use it:

- If this works, it becomes the likely production path.
- It keeps writes inside OmniFocus, avoids raw storage mutation, cuts Apple Event round trips, and lets our apps share one writer.

### Candidate B: Private Framework Or API Caller

Information needed:

- Whether OmniFocus ships a private framework with usable exported Objective-C selectors or Swift symbols.
- Whether an external process can load that framework without OmniFocus-only state, entitlements, or a running document controller.
- Whether the private API creates the same transaction, sync, and undo side effects as the app.

How I would use it:

- Build a tiny sacrificial prototype only if the private API is callable without injection or patching.
- Keep it behind a feature flag until it passes the same live contract suite as the current adapter.
- Reject it if it requires unstable memory addresses, process injection, or direct access to a live document object owned by OmniFocus.

### Candidate C: Direct Database Or Core Data Writer

Information needed:

- Full schema, transaction format, sync journal format, object identity format, conflict rules, and encryption or compaction behavior.
- Proof that a direct write survives app restart, sync, and another device reading the change.

How I would use it:

- Treat this as a reject-by-default path.
- Use it only if Hopper reveals a documented or self-contained storage API. Raw row mutation is not enough.

### Candidate D: TaskPaper Or Paste Import As Batch Transport

Information needed:

- Whether TaskPaper paste covers enough operations: create, move, tags, dates, notes, flags, and hierarchy.
- Whether the import path batches writes internally.
- Whether imported objects return stable IDs or can be matched deterministically.

How I would use it:

- Use it for bulk creation if it proves fast and reliable.
- Keep normal updates on another path if paste cannot express them cleanly.

## Phase 7: Decision Matrix

Each candidate gets scored on:

- Reliability under repeated live runs.
- Read-back verification quality.
- Batch performance.
- Sync safety.
- App restart safety.
- Maintenance cost across OmniFocus updates.
- Permission complexity.
- Failure clarity.
- Fit with Vocal Review's commit gate.

Decision rules:

- Ship the supported batch plugin if it passes and private APIs add little value.
- Spike a private API only if Hopper finds a clean, callable transaction surface.
- Keep the current bridge only if batching and locking close the known failure classes.
- Do not ship raw database writes unless they reproduce OmniFocus's own transaction and sync machinery.

## Deliverables

- `omnifocus-write-surface-inventory.md`: supported and private surfaces, with evidence.
- `omnifocus-write-operation-matrix.md`: operation-by-operation write path map.
- `omnifocus-write-benchmark.json`: timing and verification results.
- `omnifocus-private-api-risk-register.md`: maintenance, legal, sync, and data-loss risks.
- `omnifocus-writer-recommendation.md`: final recommendation with go/no-go criteria.
- Optional prototype under a separate lab folder, gated to sacrificial objects only.

## Stop Conditions

- Hopper shows only raw database mutation beneath public automation.
- Private paths require code injection, binary patching, or disabling app protections.
- Sacrificial writes fail restart or sync verification.
- The maintenance burden is higher than hardening a batch plugin.

## First Concrete Pass

1. Freeze the operation list from Vocal Review, Blinders, and Project Support Materials.
2. Run the non-Hopper app inventory.
3. Open OmniFocus in Hopper and search for the primary operation terms.
4. Trace `markReviewed`, due date mutation, tag mutation, TaskPaper paste, and task creation first.
5. Write the operation matrix before building any prototype.
6. Review the matrix before touching live OmniFocus, even with sacrificial data.
