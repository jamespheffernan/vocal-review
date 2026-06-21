# OmniFocus Private Write Path Research Execution

Date: 2026-06-13

Source plan: `docs/plans/2026-06-13-002-research-omnifocus-private-write-paths-plan.md`

## Scope Executed

This pass executed the safe, non-live parts of the research plan:

- Validated the source plan path and read the plan.
- Inventoried Vocal Review's current OmniFocus write surface.
- Ran the non-Hopper OmniFocus app inventory.
- Sampled exported/private symbols and strings from OmniFocus 4.8.11.
- Ran the existing fast OmniFocus adapter contract suite.

No live OmniFocus write tests were run in this pass. No sacrificial OmniFocus objects were created.

## Current Vocal Review Write Surface

Current implementation path:

- `VocalReviewIntegrations/OmniFocus/AppleEventOmniRunner.swift` sends Apple Events to OmniFocus.
- Most writes use AppleScript `tell application "OmniFocus" -> tell default document -> evaluate javascript`.
- Writes are serialized through a static `AppleEventOmniQueue` actor.
- AppleScript is still used directly for `compact` after inbox-routing/project-from-inbox paths.
- `markProjectReviewed` is now implemented through Omni Automation JavaScript by setting `project.lastReviewDate`, not the older AppleScript review-date workaround described in older planning docs.

Raw adapter-supported operations in `OmniFocusOperationSupport`:

- `createNextAction`
- `createProject`
- `processInboxItem`
- `markTaskDone`
- `dropTask`
- `updateTaskTitle`
- `updateProjectTitle`
- `applyTags`
- `setProjectStatus`
- `markProjectReviewed`
- `setDeferDate`
- `setDueDate`
- `addWaitingFor`

Wrapped by cross-system applier:

- `archiveReference`
- `addNote`
- `moveToSomeday`

Internal only:

- `retract`

Unsupported at raw OmniFocus boundary:

- `captureInbox`
- `resolveWaitingFor`
- `activateSomeday`

Existing contract document: `docs/omni-operation-contract.md`.

Existing test layers:

- Fast contract tests: `scripts/run-omni-operation-suite.sh`
- Live sacrificial tests: `scripts/run-omni-operation-suite.sh --live`

## Operation Matrix Draft

| Operation | Current entry point | Current write path | Current read-back | Batch-ready now? | Notes |
| --- | --- | --- | --- | --- | --- |
| Create task under project | `createTask` | Omni JS `new Task(title, project)` | `Task.byIdentifier(task.id.primaryKey)` and tags | No | One Apple Event per staged operation. |
| Create project | `createProject` | Omni JS `new Project(title)` plus optional `project.task.addTags` | `Project.byIdentifier(id)`, tag paths, optional inbox-consumed verification | No | Runs AppleScript `compact` when consuming an inbox task. |
| Route inbox task | `processInboxItem` | Omni JS rename + `task.assignedContainer = destination` + tags | `Task.byIdentifier(id)`, inbox absence, destination id, tags | No | Runs AppleScript `compact`, then a second JS verification call. |
| Mark task complete | `markTaskDone` | Omni JS `task.markComplete()` | `Task.byIdentifier(id).completed === true` | No | Supported bridge. |
| Drop task | `dropTask` | Omni JS `task.active = false` | dropped status or `dropDate` | No | Uses public object model property mutation. |
| Update task title | `updateTaskTitle` | Omni JS `task.name = title`, optional tags | name and tags | No | Adds existing tags only. |
| Update project title | `updateProjectTitle` | Omni JS `project.name = title`; `project.task.name = title` | project name and project task name | No | Supported bridge. |
| Apply tags | `applyTags` | Omni JS `target.addTags(tagRefs)` | tag paths | No | Never creates tags. |
| Set project status | `setProjectStatus` | Omni JS `project.status = Project.Status.*` | exact status constant | No | Covers active, on hold, dropped, done. |
| Mark project reviewed | `markProjectReviewed` | Omni JS `project.lastReviewDate = new Date()` | `lastReviewDate` within tolerance | No | Current code does not set `nextReviewDate`; verify semantics before relying on old AppleScript behavior. |
| Set defer date | `setDate(..., "deferDate")` | Omni JS task/project-task date property set | presence of date only | No | Read-back currently checks non-null, not equality. |
| Set due date | `setDate(..., "dueDate")` | Omni JS task/project-task date property set | presence of date only | No | Read-back currently checks non-null, not equality. |
| Add waiting-for | `createTask(... requiresWaitingTag: true)` | Omni JS `new Task`, converge to existing Waiting root/subtype | task exists, project, waiting tag | No | Does not create Waiting tag except live-test seed may create sacrificial fallback. |

## Non-Hopper OmniFocus App Inventory

Observed app:

- App path: `/Applications/OmniFocus.app`
- Version: `4.8.11`
- Build: `185.15.0`
- Bundle ID: `com.omnigroup.OmniFocus4`
- Team ID: `34YW5XSRB7`
- Hardened runtime enabled.
- Sandboxed: yes.
- Apple Events entitlement: `com.apple.security.automation.apple-events = true`.
- URL schemes include `omnifocus`, `com.omnigroup.omnifocus`, `omnifocus4`, `com.omnigroup.omnifocus4`, versioned `com.omnigroup.omnifocus4+4.8.11`, and `x-omnifocus-settings`.

Bundled extension/framework signals:

- Extensions include Widgets, Share, Intents, and AppIntents.
- Relevant frameworks include `OmniFocusModel.framework`, `OmniFocusUI.framework`, `OmniJS.framework`, `OmniDataObjects.framework`, `OmniFileStore.framework`, `OmniDAV.framework`, and `OmniCalDav.framework`.
- Linked libraries include `libsqlite3`, `OSAKit`, `EventKit`, `AppIntents`, and the Omni model/UI/JS frameworks.

Local storage signals:

- Container database: `~/Library/Containers/com.omnigroup.OmniFocus4/Data/Library/Application Support/com.omnigroup.OmniFocus4/OmniFocusDatabase.db`
- Document store: `~/Library/Containers/com.omnigroup.OmniFocus4/Data/Library/Application Support/OmniFocus/OmniFocus.ofocus`
- Group container database and WAL: `~/Library/Group Containers/34YW5XSRB7.com.omnigroup.OmniFocus/com.omnigroup.OmniFocus4/com.omnigroup.OmniFocusModel/OmniFocusDatabase.db`, `-wal`, `-shm`
- Installed Omni Automation plugins include `OF-Date Controls.omnifocusjs`, `estimateTotalTime.omnifocusjs`, and `com.example.blinders.omnifocusjs`.

## Static Symbol/String Signals

Initial non-Hopper binary inspection found these useful signals:

- `OmniFocusModel.framework` exports Swift/Objective-C-visible model concepts, including `OFMTask`, `OFMEditingContext`, `OFMXMLDataStore`, and `TaskMutationEvent`.
- Task mutation symbols include event posters for completion, dropping, name changes, due dates, defer dates, active state, flagging, deletion, copy/cut, and attachments.
- Strings show XML transaction machinery: `BEGIN TRANSACTION`, `COMMIT TRANSACTION`, `ROLLBACK TRANSACTION`, `SAVE XACTION`, `XMLTransaction`, transaction graph, incorporated transactions, and sync validation.
- Strings show TaskPaper/paste internals: `com.omnigroup.omnifocus.taskpaper`, `newTaskPaperPaste`, `PasteItemsEvent`, `OFMTask(PasteboardSupport)`, `PasteboardXMLImporter`, and `PasteboardXMLExporter`.

Interpretation:

- OmniFocus appears to have a real model/editing-context/transaction layer under Omni Automation.
- Direct database mutation remains unsafe: the visible transaction/sync system is richer than raw SQLite rows.
- A private API spike should not begin until a clean editing-context transaction surface is mapped. The promising term cluster is `TaskMutationEvent` + `OFMEditingContext`, not raw DB tables.
- TaskPaper/paste deserves a first-class supported-surface spike before private API work because OmniFocus has explicit paste/import machinery and TaskPaper type support.

## Verification Run

Command:

```sh
./scripts/run-omni-operation-suite.sh
```

Result:

- `OmniFocusAutomationContractTests`: 12 tests passed, 0 failures.
- No live OmniFocus tests were run.
- Xcode result bundle: `/Users/jamesheffernan/Library/Developer/Xcode/DerivedData/VocalReview-bfvcxanrannmgkayojrqzzpxevre/Logs/Test/Test-VocalReview-2026.06.13_17-10-04-+0100.xcresult`

## Findings

1. The current Vocal Review adapter is already more verified than the proposed plan implies. It has explicit operation classification, fast contract tests, and a live sacrificial suite.
2. The biggest immediate gap is not "find any write path"; it is batching and verification quality. Every current operation still runs as one or more Apple Event calls.
3. Date verification is weak. `setDeferDate` and `setDueDate` verify presence, not equality to the requested date.
4. `markProjectReviewed` semantics should be rechecked. The current code sets `lastReviewDate` via JavaScript and verifies it, but does not prove OmniFocus recalculates `nextReviewDate` the way older AppleScript guidance expected.
5. The app inventory supports the plan's warning against raw database writes: OmniFocus uses a transaction/sync machinery that direct SQLite writes would almost certainly bypass.
6. The best next step is a supported in-process Omni Automation batch plugin or batch-evaluate script, not Hopper-first private API work.

## Recommendation

Proceed in this order:

1. Tighten the existing supported bridge contract:
   - Verify date equality/tolerance, not just non-null.
   - Verify `markProjectReviewed` also produces acceptable `nextReviewDate` behavior.
   - Add benchmark output to the existing live suite.
2. Spike one supported batch writer:
   - Accept a JSON array of operations.
   - Execute inside one OmniFocus-side JavaScript/plugin invocation.
   - Return structured per-operation result objects.
   - Keep per-operation read-back verification.
3. Spike TaskPaper/paste only for bulk creation/import:
   - Measure whether it beats `new Task` loops.
   - Reject it for updates unless matching stable IDs is deterministic.
4. Use Hopper/static deep dive only after the supported batch path is measured.
5. Keep private API and direct DB paths gated:
   - No process injection.
   - No binary patching.
   - No raw database writer.
   - No live write tests without an explicit sacrificial-test approval gate.

## Suggested Child Actions

- Implement `omnifocus-write-benchmark.json` generation in the existing live suite.
- Add contract tests that date writes round-trip to the intended day/time.
- Add a contract/live test for `markProjectReviewed` next-review behavior.
- Build a lab-only supported batch Omni Automation runner and compare against current per-operation Apple Event calls.
