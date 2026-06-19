# OmniFocus Operation Contract

Vocal Review treats OmniFocus writes as a verified contract. An operation is not considered supported unless it is classified here, covered by fast contract tests, and either verified through the raw adapter or explicitly handled by the cross-system applier.

## Classification

| Operation | Classification | Verification boundary |
| --- | --- | --- |
| `createNextAction` | Raw OmniFocus adapter | Creates a task under the target project, applies existing tags, reads the task back. |
| `createProject` | Raw OmniFocus adapter | Creates a project, applies existing tags to the project task, and, when created from Inbox, verifies the original capture left Inbox. |
| `processInboxItem` | Raw OmniFocus adapter | Rewrites and routes the original Inbox task to a project or single-action list, compacts, then verifies the task is no longer an unassigned Inbox item. |
| `markTaskDone` | Raw OmniFocus adapter | Marks the task complete and reads `completed == true`. |
| `dropTask` | Raw OmniFocus adapter | Drops the task and verifies dropped status or drop date. |
| `updateTaskTitle` | Raw OmniFocus adapter | Rewrites the task title, optionally applies existing tags, then reads the title/tags back. |
| `updateProjectTitle` | Raw OmniFocus adapter | Rewrites both project and project-task titles, then reads both back. |
| `applyTags` | Raw OmniFocus adapter | Applies only existing tags to an existing task or project task and verifies those tags are present. |
| `setProjectStatus` | Raw OmniFocus adapter | Sets `active`, `onHold`, `dropped`, or `done` using OmniFocus status constants and reads status back. |
| `markProjectReviewed` | Raw OmniFocus adapter | Sets the last review date through Omni Automation JavaScript and verifies last-review plus next-review behavior. |
| `setDeferDate` | Raw OmniFocus adapter | Sets defer date on a task or project task and verifies the written date matches the requested date within tolerance. |
| `setDueDate` | Raw OmniFocus adapter | Sets due date on a task or project task and verifies the written date matches the requested date within tolerance. |
| `addWaitingFor` | Raw OmniFocus adapter | Creates a normal task under the project and converges tags to an existing Waiting root/subtype. |
| `archiveReference` | Wrapped by `ReviewOperationApplier` | Writes Obsidian reference first, then drops the original OmniFocus Inbox task and verifies the drop. |
| `addNote` | Wrapped by `ReviewOperationApplier` | Appends to the Obsidian project note; does not write to OmniFocus. |
| `moveToSomeday` | Wrapped by `ReviewOperationApplier` | Writes Obsidian Someday/Maybe first. Project targets are set to dropped; Inbox task targets are dropped after the write verifies. |
| `retract` | Internal staged-buffer operation | Never reaches OmniFocus. |
| `captureInbox` | Unsupported | Must not reach the raw adapter until implemented and live-verified. |
| `resolveWaitingFor` | Unsupported | Must not reach the raw adapter until implemented and live-verified. |
| `activateSomeday` | Unsupported | Must not reach the raw adapter until implemented and live-verified. |

The code-level source of truth is `OmniFocusOperationSupport`.

## Test Layers

Fast contract tests:

```sh
./scripts/run-omni-operation-suite.sh
```

These run without touching OmniFocus. They assert that every app operation is classified, every raw adapter operation emits the expected write plus read-back verification, and every non-raw operation fails explicitly at the raw adapter boundary.

Live sacrificial tests:

```sh
./scripts/run-omni-operation-suite.sh --live
```

These create a unique `[VocalReview Test ...]` namespace in the real OmniFocus database, run the supported raw adapter operations, read OmniFocus back to verify each result, then delete any project, task, or tag carrying the namespace token. If the test fails, teardown still attempts cleanup before surfacing the failure.

Run live tests before trusting a new OmniFocus operation in a real review.
