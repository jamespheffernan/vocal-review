# Pith Native Task System Plan

Date: 2026-06-22

## Summary

Build a real OmniFocus-class task system as the trusted backend for Pith. This is not an OmniFocus cache. It replaces OmniFocus as the source of truth for inbox capture, projects, action groups, single-action lists, tags, notes, defer dates, due dates, reminders, recurrence, perspectives, review state, search, and export.

The product should feel familiar to an OmniFocus power user, but its internals should be cleaner. Model the system as a local-first item graph with typed capabilities. Map OmniFocus concepts onto that graph during import and export.

Recommended technology stack:

- Native Swift app for Mac and iPhone.
- Shared Swift packages for domain, store, commands, sync, recurrence, import/export, and agent API.
- GRDB/SQLite or SQLiteData as the canonical local store.
- CloudKit private database as the sync layer.
- CKSyncEngine, or SQLiteData's CloudKit layer if a spike proves it fits the schema and conflict model.
- App Intents as the first-class Apple automation command layer.
- Local MCP server as the LLM/agent interface.
- TaskPaper, CSV, and Omni Automation JSON for one-time OmniFocus import.
- TaskPaper, CSV, JSON, and optional OPML/ICS export as good-citizen exits.

## Problem Statement

The reason to replace OmniFocus is not "we can build a task app." The reason is that Pith's product shape needs a task system with a typed, testable, agent-visible command surface. OmniFocus gives Pith a mature GTD database, but the integration boundary is Apple Events and Omni Automation scripts. That creates a product ceiling:

- Pith cannot own the write contract end to end.
- Pith cannot expose every user action as a typed agent action.
- Pith cannot make commit, audit, rollback, and staged-review semantics native to the task database.
- Pith's trust proof depends on scripting an external app and reading it back.
- Mac App Store sandboxing, Apple Events consent, and local-file access become core product blockers.

This plan is proportionate only if those boundaries are the problem. If the real problem is only flaky Apple Events, then a hardened OmniFocus adapter is cheaper and should win.

## Alternatives Considered

### Harden OmniFocus

Build a better OmniFocus adapter: use Omni Automation where possible, keep subprocess timeouts, improve live verification, and add a local agent API in front of OmniFocus.

Use this if:

- Pith only needs a more reliable write path.
- The task app itself is not a product goal.
- OmniFocus remains the user's daily trusted system.

Reject this if:

- Pith needs first-class typed commands, audit, staging, and rollback at the data layer.
- iPhone capture and cross-device Pith-native state matter.
- App Store/sandbox constraints keep shaping the product around OmniFocus.

### Native Task System

Build the task system and make Pith a client of it.

Use this if:

- Replacing OmniFocus as the user's trusted system is the goal.
- Agent-native command surfaces are part of the product identity.
- Pith should stop proving writes through Apple Events.

This is the active direction for this plan, based on the user's decision that the new app should replace OmniFocus entirely.

## Items to review

- [ ] Confirm the premise: replacing OmniFocus is worth more than hardening the current OmniFocus adapter.
- [ ] Approve GRDB/SQLite as the canonical local store, with SQLiteData evaluated as the preferred CloudKit bridge.
- [ ] Approve CloudKit private database as the sync layer instead of a custom server.
- [ ] Approve an OmniFocus-shaped UI over a cleaner item-graph data model.
- [ ] Approve day-one Mac plus iPhone scope, not Mac-only.
- [ ] Approve App Intents and a local MCP server as first-class automation surfaces.
- [ ] Approve one-time OmniFocus migration rather than ongoing bidirectional sync.
- [ ] Approve staged writes and audit logs as product primitives, not just Pith safety features.
- [ ] Decide Mac distribution: direct distribution first, Mac App Store later, or Mac App Store from day one.
- [ ] Decide migration rollback bar before importing the real database.

## Product bar

Day one must be a credible replacement for OmniFocus, not only a weekly-review backend. It must support daily capture, planning, review, and execution across Mac and iPhone.

Required surfaces:

- Inbox capture on Mac and iPhone.
- Projects, folders, action groups, single-action lists, and tasks.
- Hierarchical tags with more than one tag per task.
- Notes that can hold enough context to work from the task itself.
- Defer, due, planned, reminder, completion, drop, and review dates.
- Recurrence with "this occurrence", "future occurrences", and "whole series" edits.
- Forecast, Today, Available, Inbox, Projects, Tags, Review, Flagged, Search, and custom perspectives.
- Fast keyboard-first Mac UI.
- Fast iPhone capture and triage.
- Widgets, notifications, Shortcuts, Siri, Spotlight, and menu-bar capture.
- Pith voice review and inbox processing on top of the same command layer.
- Import from the real OmniFocus database through supported export/automation paths.
- Export that does not trap the user.

Measurable day-one acceptance:

- Imports the real OmniFocus database with a loss report.
- Handles at least 10,000 tasks, 1,000 projects, 500 tags, and 2,000 completed items without UI stalls over 100 ms for common navigation.
- Computes Available, Today, Forecast, Review, Inbox, Projects, Tags, and Search from the same query engine.
- Syncs create, edit, complete, delete, reorder, tag, date, and recurrence edits across Mac and iPhone under scripted conflict tests.
- Preserves a working rollback path to OmniFocus-compatible TaskPaper plus native JSON for the full dogfood period.
- Lets Pith load and stage against the native store before the real database migration.

Non-goals for day one:

- Team/shared task management.
- Web app.
- Custom hosted account system.
- Android or Windows clients.
- Direct parsing of `.ofocus` internals.
- Perfect clone of every OmniFocus quirk.

## Effort Envelope And Abort Gates

This is a multi-month solo build, even with agent help. Treat it as a product bet, not an integration cleanup.

Rough envelope:

- Phase 0 architecture spikes: 1 to 2 weeks.
- Phase 1 trusted core: 4 to 6 weeks.
- Phase 2 OmniFocus replacement and migration: 3 to 5 weeks.
- Phase 3 Pith native backend: 1 to 2 weeks.
- Phase 4 power features and polish: 3 to 6 weeks.

Expected total before serious daily replacement: 9 to 15 weeks. Expected total before it feels OmniFocus-class: 12 to 21 weeks.

Phase 0 abort gates:

- Abort to "harden OmniFocus" if the store/sync spike cannot pass named two-device conflict tests within 10 working days.
- Abort to "harden OmniFocus" if the CloudKit graph mapping cannot support a 10,000-task seeded initial sync in the test container within 10 working days.
- Abort to "harden OmniFocus" if Omni Automation JSON cannot preserve the real database's project tree, tags, dates, notes, recurrence source data, and stable external IDs.
- Abort to "harden OmniFocus" if Pith cannot load seeded native focus objects through an adapter without broad ReviewEngine rewrites.
- Re-scope before Phase 1 if the real database import loss report shows unsupported fields that matter to daily trust.

If any abort gate fires, the fallback plan is not "do nothing." It is a smaller OmniFocus-hardening project: Omni Automation importer/exporter, subprocess-bounded writes, better read-back verification, and a local Pith command API in front of OmniFocus.

## Architecture

Use a clean internal model with an OmniFocus-shaped UI.

The core object is `Item`. Every visible thing is an item or a capability attached to an item.

Core item types:

- `folder`
- `project`
- `singleActionList`
- `actionGroup`
- `task`
- `inboxCapture`

Core capabilities:

- `Schedule`: defer, due, planned, reminder, precision, time zone.
- `Review`: last reviewed, next review, review interval, review status.
- `Recurrence`: rule, anchor, end policy, completion policy.
- `OccurrenceOverride`: skip, move, edit one occurrence, edit future occurrences.
- `Tagging`: many-to-many item tags, hierarchical tag paths, tag roles.
- `Ordering`: stable sibling order, project order, perspective order.
- `Audit`: operation event, actor, source surface, safety class, result.
- `ImportMap`: external source IDs, original OmniFocus metadata, import confidence.

This avoids a brittle split where projects, tasks, groups, and single-action lists live in unrelated storage types. OmniFocus's single-action-list and project-task quirks become import/export mappings, not the native model.

## Availability Engine

The availability engine is the core of the task manager. It decides what can be worked on now.

Inputs:

- item status: active, completed, dropped, on hold
- project status and folder status
- parent/child relationships
- sequential vs parallel execution
- defer/start dates
- due dates
- planned dates
- recurrence materialization
- blocked-by predecessor state
- tag filters
- perspective query rules

Rules:

- A task is unavailable if it is completed, dropped, in a dropped/on-hold parent, or deferred into the future.
- A task in a sequential project or action group is unavailable if an earlier sibling remains active and available-blocking.
- A task in a parallel project or action group can be available alongside siblings.
- A project is stale for review if its review policy says `nextReview <= now`.
- A recurring task exposes only materialized occurrences inside the rolling window.
- A waiting-for tag is classification, not automatic blocking, unless the perspective asks for that behavior.

Acceptance tests:

- sequential project with first action complete
- parallel project with multiple available actions
- on-hold project hiding all children
- future defer date hiding an action from Available but not from Forecast
- due date surfacing in Forecast even when unavailable
- recurring task occurrence generation
- moved/skipped occurrence override
- imported OmniFocus single-action list
- custom perspective with project, tag, date, and availability clauses

## Store

Use SQLite as the data truth. The store should be explicit, inspectable, migratable, and fast under task-manager queries.

Recommended first choice:

- GRDB/SQLite for schema, migrations, queries, FTS, observations, and command transactions.
- Evaluate SQLiteData as a CloudKit bridge and SwiftUI observation layer. Point-Free describes SQLiteData as SQLite/GRDB-backed with CloudKit sync and sharing, and its examples include a Reminders-style app with sync and advanced queries.

Fallback:

- GRDB plus direct CKSyncEngine integration if SQLiteData constrains schema, conflict handling, migrations, or audit/outbox design.

Rejected as the core bet:

- SwiftData + CloudKit. It is attractive for a smaller Apple-only app, but an OmniFocus-class app needs deep queries, migrations, import/export, recurrence, audit, and debugging control.
- Core Data + NSPersistentCloudKitContainer. It is the safest mature Apple full-stack sync option, but Core Data adds object-graph complexity without enough upside if the product needs SQLite-grade query control.
- Pure event store. Keep an append-only event log, but do not make all UI queries rebuild projections on demand.
- Custom server. It adds account, backend, security, and ops work before the product needs it.
- CRDT as the main model. Use it only if collaboration becomes central.

Key tables:

- `items`
- `item_edges`
- `item_order`
- `tags`
- `item_tags`
- `date_specs`
- `recurrence_rules`
- `occurrence_overrides`
- `reminders`
- `notification_leases`
- `perspectives`
- `saved_queries`
- `events`
- `sync_outbox`
- `sync_state`
- `import_sources`
- `import_external_ids`

Use SQLite FTS5 for search over title, notes, project path, and tag paths. SQLite documents FTS5, JSON functions, partial indexes, WAL mode, and the sessions extension, all relevant to this store.

## Sync

Use CloudKit private database as the sync layer. The user wants Mac plus iPhone, not a server product. CloudKit gives iCloud account identity, offline local stores, Apple-native push/fetch behavior, and no server operations.

The sync design must still be owned by the app:

- Stable UUIDs for all domain records.
- Tombstones for deletes.
- Operation/event records for audit and conflict diagnosis.
- Explicit merge rules by field and command type.
- Device identity and source surface on every write.
- Sync debug log with CloudKit record IDs, zone IDs, operation IDs, and command IDs.
- Multi-device conflict tests from the first sync milestone.

Apple's CKSyncEngine guidance says to use NSPersistentCloudKitContainer when Core Data owns persistence, and CKSyncEngine when the app brings its own local store. Apple also stresses conflict simulation, event logging, and tests that model real multi-device flows.

Trust gates:

- Do not call the native app trusted until it survives at least two weeks of dogfood with sync diagnostics enabled.
- Do not migrate the real database until export back to OmniFocus-compatible TaskPaper and native JSON restore both pass.
- Do not enable automatic conflict resolution for destructive edits until the conflict policy has named tests.
- Do not rely on CloudKit success callbacks alone. Reconcile local command events, sync outbox state, CloudKit accepted records, and remote fetch results.

Transaction rule:

- A local command transaction must commit domain changes, audit events, sync outbox entries, and notification-lease intents together.
- CloudKit upload is async. If upload fails, the local store remains truth and the outbox keeps retry state.
- Remote changes apply through the same command/reducer pipeline where possible, so audit and derived views stay consistent.

Conflict policy defaults:

- Completion beats rename only for completion state, not title.
- Drop/delete creates a tombstone and requires explicit resurrection if another device edits the item later.
- Concurrent title/note edits keep both versions and surface a merge note when automatic merge is unsafe.
- Date edits use last-writer-wins per date field, recorded with device and event IDs.
- Reorder conflicts preserve both inserts with deterministic tie-breaking.
- Recurrence-series edits never silently override occurrence edits.

First sync spike:

- Build a two-device simulator test with two local stores and a CloudKit test container.
- Create, rename, complete, defer, and delete the same task from different devices.
- Prove merge policy, tombstones, outbox replay, and audit output.
- Repeat for a project tree and a recurring task.
- Run the same test with one device offline, then reconnect.

CloudKit graph mapping to prove:

- Use one private custom zone for the task database unless SQLiteData requires another zone strategy.
- Represent graph identity with stable UUID strings, not fragile local row IDs.
- Prefer UUID foreign-key fields over CloudKit references for core graph edges, so remote records can apply out of order and resolve once dependencies arrive.
- Represent item ordering with parent ID plus stable rank string, not array position.
- Store tombstones as records or retained delete events long enough for all devices to converge.
- Split large notes or attachments into assets only when the local store proves they cannot stay inline.

Candidate record types:

- `ItemRecord`
- `ItemEdgeRecord`
- `ItemOrderRecord`
- `TagRecord`
- `ItemTagRecord`
- `DateSpecRecord`
- `RecurrenceRecord`
- `OccurrenceOverrideRecord`
- `ReminderRecord`
- `PerspectiveRecord`
- `CommandEventRecord`
- `TombstoneRecord`

Scale exit tests:

- Seed 10,000 tasks, 1,000 projects, 500 tags, 2,000 completed items, and 500 recurrence rules.
- Upload from a clean Mac store to a CloudKit development container.
- Install on a clean iPhone simulator/device and complete initial sync.
- Measure initial sync duration, retry count, failed records, and local database rebuild time.
- Run concurrent edits during the first sync to verify conflict behavior under load.
- Repeat after deleting and reinstalling one device.
- Keep the raw sync log as a proof artifact.

## Recurrence, Dates, And Notifications

Treat recurrence as a domain subsystem, not a notification feature.

Rules:

- Store user intent, not only computed instants.
- Use RFC 5545 RRULE as date-based recurrence interchange, with `DTSTART`, `RRULE`, `RDATE`, `EXDATE`, `TZID`, and exceptions.
- Expose product concepts like daily, weekly, weekday, after completion, and every N weeks.
- Model completion-based recurrence natively. RRULE does not express "repeat after completion" by itself.
- Store date precision: `dateOnly`, `localDateTime`, or `instant`.
- Separate defer/start/available, due, planned, and reminder.
- Never store all-day work as midnight UTC.
- Materialize a rolling window of occurrences.
- Ask whether a recurrence edit applies to this occurrence, future occurrences, or the whole series.
- Treat platform notifications as leases. The database is the truth.

Completion-based recurrence model:

- `Recurrence.anchorKind`: scheduled date, due date, defer date, or completion date.
- `Recurrence.completionPolicy`: repeat from assigned date, repeat from completion date, or create next when completed.
- `Recurrence.interchangeRRULE`: optional date-rule export.
- `Recurrence.nativePolicy`: required JSON policy for semantics that RRULE cannot carry.
- TaskPaper/ICS export must mark unsupported recurrence semantics in the loss report instead of pretending to round-trip them.

Use `UNUserNotificationCenter` to schedule pending reminders from a rolling horizon. Reconcile leases after launch, sync, task edits, time-zone changes, and authorization changes.

Notification budget:

- iOS allows only a small finite number of pending local notifications per app. Treat 64 pending notifications as the design budget unless current OS testing proves otherwise.
- Schedule only the next N highest-priority reminders, where N leaves reserve capacity for urgent near-term edits.
- Rebuild leases after every sync or date edit.
- Show a warning surface when reminders exist outside the scheduled notification horizon.
- A reminder exists when the database says it exists, not when the OS has a pending request.

Use EventKit only at the edge for calendar/reminder interop. It should not own task truth.

## Command Layer

Make commands the central write API. The UI, Pith, App Intents, widgets, notification actions, Shortcuts, and MCP tools all call the same handlers.

Command handlers stay platform-neutral. App Intents wrap commands; they do not define the core model. This avoids binding the store to a specific OS year's automation API.

Example commands:

- `CaptureInboxItem`
- `CreateProject`
- `CreateTask`
- `MoveItem`
- `CompleteTask`
- `DropItem`
- `SetProjectStatus`
- `SetTags`
- `SetDateSpec`
- `SetRecurrence`
- `SetReviewPolicy`
- `MarkProjectReviewed`
- `CreatePerspective`
- `ImportOmniFocusArchive`
- `ExportTaskPaper`

Each command returns:

- affected item IDs
- human-readable summary
- exact diff
- audit event IDs
- sync outbox entries
- undo/retract metadata where possible

This is the key integration point for Pith. Pith's current `StagedOperation` and `CommitCoordinator` concepts should survive, but the sink changes from OmniFocus Apple Events to a native command handler.

Every command transaction must update:

- current-state tables
- append-only event log
- sync outbox
- search index inputs
- notification lease intents
- affected perspective invalidation keys

Command acceptance tests should run without SwiftUI, App Intents, widgets, MCP, or CloudKit.

## Apple App Surfaces

Build a native multiplatform Swift app, not Catalyst.

Shared packages:

- `TaskDomain`
- `TaskStore`
- `TaskCommands`
- `TaskSync`
- `TaskRecurrence`
- `TaskImportExport`
- `TaskAutomation`
- `PithTaskAdapter`

Mac app:

- SwiftUI main shell.
- AppKit where SwiftUI is weak: outline behavior, keyboard focus, menus, inspectors, drag/drop, and windowing.
- MenuBarExtra for capture, Today, and focus.
- Global shortcut for quick capture if distribution allows it.

iPhone app:

- Capture, inbox triage, Today/Available, project view, completion, defer, reminders, widgets, and Shortcuts.
- Power editing can be Mac-first, but iPhone must preserve trust.

Extensions:

- Widgets for Today, inbox count, next action, overdue pressure, and focus.
- App Intents for task/project/tag/perspective entities and commands.
- Notification actions for complete, snooze, defer, and start focus.
- Spotlight indexing for tasks, projects, tags, and perspectives.

Apple's recent App Intents direction makes typed app entities and actions the path into Siri, Shortcuts, Spotlight, widgets, and Apple Intelligence. That should shape the architecture from the first command handler.

Distribution decision:

- Direct distribution gives the most freedom for menu-bar capture, global shortcuts, local MCP, local files, and migration tooling.
- Mac App Store distribution improves trust and discoverability, but sandboxing and automation entitlements may constrain the product.
- The plan should assume direct distribution for the Mac dogfood build unless the Mac App Store path is explicitly approved as a constraint.
- iPhone remains App Store/TestFlight by default.

## Agent API

Expose a local MCP server for Pith and other LLM agents on Mac. On iPhone, expose App Intents, Shortcuts, widgets, and deep links first. Do not assume a long-running local MCP server is viable on iOS.

Resources:

- current inbox
- project tree
- available tasks
- review queue
- tags
- perspectives
- audit log
- command schema

Tools:

- read-only search and summarize tools
- stage command proposal
- retract staged proposal
- commit staged proposal
- export review packet

Safety rules:

- Bind to `127.0.0.1`.
- Require per-session tokens.
- Keep credentials in the host app.
- Never expose model-visible secrets.
- Show tool invocation and confirmation state.
- Do not allow silent destructive writes.
- Record transcript, model, prompt version, context hash, proposed command, approval event, write result, and error/retraction.

This makes Pith's current review-safety model part of the task app itself.

## OmniFocus Migration

Support one-time migration, not ongoing bidirectional sync.

Import paths:

1. Omni Automation JSON exporter
   - Highest fidelity for power users.
   - Runs inside OmniFocus Pro.
   - Traverses flattened tasks, projects, tags, notes, dates, links, and source IDs.
   - Emits the native canonical import JSON.
   - Default path for this user's real migration.

2. TaskPaper
   - Best structure-preserving text format.
   - OmniFocus exports metadata as TaskPaper parameters, including defer, due, done, estimate, flagged, parallel/sequential, repeat method/rule, and tags.
   - May miss newer OmniFocus fields such as planned date.

3. CSV / CSV UTF-16
   - Official and broad.
   - Good for spreadsheet inspection and simple migration.
   - Not the default trusted migration path because it is weak for hierarchy and rich metadata.

Do not parse `.ofocus` or `.ofocus-backup` internals as the main migration path. Treat them as archive files, not APIs.

Export paths:

- Full native JSON backup.
- TaskPaper for OmniFocus round-tripping.
- CSV in UTF-8 and UTF-16.
- OPML for outline interoperability.
- ICS only for calendar exposure and recurrence interoperability, not full task migration.

Import acceptance tests:

- Import a real OmniFocus export.
- Preserve project tree, single-action lists, inbox, tasks, notes, tags, defer/due dates, recurrence, review dates, completion/drop state, and ordering where available.
- Emit an import loss report.
- Store original external IDs and raw metadata for traceability.

Rollback plan:

- Before migration, freeze an OmniFocus archive plus TaskPaper export, CSV export, and Omni Automation JSON export.
- During dogfood, export every native-store change as native JSON and OmniFocus-compatible TaskPaper.
- Keep an OmniFocus "rollback import" file current enough to restore the active task system, even if some native-only metadata is lost.
- Do not declare migration complete until a full restore drill works on a disposable OmniFocus database.
- Keep OmniFocus read-only fallback for at least four weeks, not one week.
- Treat unrecoverable export loss as a launch blocker.

## Pith Integration

Pith should stop treating OmniFocus as the task truth.

Near-term integration path:

1. Add a new native task client that conforms to the same conceptual shape as `OmniFocusClient`.
2. Load focus objects from the native store.
3. Map current `OperationKind` values to native commands.
4. Identify operation kinds that should split or rename once OmniFocus is no longer the model.
5. Keep staged operations and commit gate behavior.
6. Convert staged operations to native task commands.
7. Write through `TaskCommands`, not Apple Events.
8. Re-record or adapt golden fixtures that assert OmniFocus-specific wording or operation details.
9. Keep Obsidian/reference writes outside the native store until that product boundary is reopened.

Pith should then use OmniFocus only for migration/export testing.

Pith acceptance:

- Existing replay fixtures still pass after operation mapping, or failures are explained by intentional vocabulary changes.
- New fixtures cover native commands, native IDs, and native audit results.
- Pith can complete a review dry run against a seeded native store before the real OmniFocus migration.
- Commit gate proof shows writes to the native task store and no hidden external writes.

## Implementation Phases

### Phase 0: Architecture Spikes

- GRDB schema spike for item graph, tags, dates, perspectives, and FTS.
- SQLiteData CloudKit spike against the same schema.
- Direct CKSyncEngine fallback spike if SQLiteData constrains command/audit semantics.
- Omni Automation JSON exporter spike.
- App Intents entity spike for task, project, tag, and perspective.
- Recurrence engine spike with RFC 5545 import/export and DST tests.
- Availability engine spike for sequential/parallel, defer, on-hold, recurring, and custom perspective cases.
- Notification lease spike with a 64-slot pending-notification budget.

Exit criteria:

- Pick store/sync path.
- Prove two-device sync conflict tests.
- Prove import of a nontrivial OmniFocus export.
- Prove Pith can load focus objects from the native store.
- Prove export/restore into a disposable OmniFocus database for core data.

### Phase 1: Trusted Core

- Implement schema, migrations, command handlers, event log, and FTS.
- Implement availability engine, perspective engine, recurrence engine, and notification lease engine.
- Implement Mac app for Inbox, Projects, Tags, Today/Available, Forecast, Review, Search, and basic custom perspectives.
- Implement iPhone app for capture, inbox, today, project view, completion, defer, due, and reminders.
- Implement CloudKit sync and sync diagnostics.
- Implement native JSON backup.
- Implement seeded-store Pith adapter and dry-run path.

Exit criteria:

- Use it for a real daily capture loop on both devices.
- No OmniFocus dependency for new captures.
- Pith can run against seeded native data.
- 10,000-task performance target passes on Mac and iPhone.

### Phase 2: OmniFocus Replacement

- Build Omni Automation JSON exporter and importer.
- Build TaskPaper/CSV import.
- Build import loss report.
- Build TaskPaper/CSV export.
- Import the real OmniFocus database into a test profile.
- Run restore drill into disposable OmniFocus database.
- Dogfood for four weeks with OmniFocus read-only as fallback.

Exit criteria:

- Real database imported.
- Daily task work happens in the native app.
- Export back to OmniFocus-compatible TaskPaper works for core data.
- Rollback drill succeeds.

### Phase 3: Pith Native Backend

- Replace OmniFocus-backed review data loading with native task store loading.
- Replace OmniFocus operations with native commands.
- Keep commit gate and audit output.
- Add MCP tool surface for Pith.
- Run Pith real-data dry run against the native store.

Exit criteria:

- Pith review loop works without OmniFocus Apple Events.
- Commit writes only to the native task store.
- Audit proves no hidden external writes.
- Hosted and fixture replay suites have native-store cases, not only OmniFocus-shaped cases.

### Phase 4: Power Features

- Custom perspectives DSL.
- Review queue and project health filters.
- Recurrence editor and occurrence override UX.
- Widgets, notification actions, Shortcuts, Siri, and Spotlight.
- Menu bar capture.
- Import/export refinements.
- Performance work on large databases.

Exit criteria:

- The app feels like a power task manager, not a Pith data panel.

## Risks

- The whole effort can be disproportionate if hardening OmniFocus would solve the real pain. Keep that alternative visible until Phase 0 exits.
- Sync can silently erode trust. Build multi-device tests and logs early.
- CloudKit correctness cannot be proved in two days. Treat the spike as a selection gate, not a trust gate.
- Recurrence can become a tar pit. Keep a narrow product grammar and use RFC 5545 only as interchange.
- Completion-based recurrence cannot be represented by RRULE alone. Preserve native recurrence policy in JSON and report export loss.
- Availability computation is the product core. Do not defer it behind UI work.
- iOS pending-notification limits can hide reminders if the lease engine is naive.
- SQLiteData may not fit the schema or audit model. Keep direct GRDB + CKSyncEngine as fallback.
- Import fidelity may disappoint. Emit explicit loss reports and preserve raw source metadata.
- One-way migration can trap the user. Keep export and rollback drills ahead of real migration.
- Distribution can invalidate features. Decide direct Mac distribution vs Mac App Store before locking global shortcuts, local MCP, file access, or automation.
- App Intents can drift by OS version. Availability-gate new APIs and keep command handlers platform-neutral.
- Widgets and notification actions can create out-of-process write races. Route every write through command handlers.
- A new task app can swallow Pith. Build the store and daily surfaces first, but keep Pith's adapter path visible.

## Research Notes

The requested last-30-days searches produced sparse community signal for this niche. Several sources errored or returned low-relevance results. The recommendations therefore weight current primary docs and active project docs more heavily than social chatter.

Useful research artifacts:

- `/Users/jamesheffernan/Documents/Last30Days/local-first-sync-cloudkit-crdt-swiftdata-ios-macos-app-archi-raw.md`
- `/Users/jamesheffernan/Documents/Last30Days/swiftdata-core-data-grdb-sqlite-local-first-ios-macos-app-20-raw.md`
- `/Users/jamesheffernan/Documents/Last30Days/omnifocus-export-taskpaper-omni-automation-database-import-m-raw.md`
- `/Users/jamesheffernan/Documents/Last30Days/swiftui-macos-ios-productivity-app-architecture-app-intents--raw.md`
- `/Users/jamesheffernan/Documents/Last30Days/task-app-recurrence-rules-reminders-due-dates-time-zones-loc-raw.md`
- `/Users/jamesheffernan/Documents/Last30Days/agent-native-task-app-automation-api-app-intents-mcp-shortcu-raw.md`

Claude review:

- Ran `claude -p` against the first draft.
- The critique blocked on missing problem statement, scope inversion, unresolved sync trust, one-way migration, completion-based recurrence, missing availability engine, notification budgeting, distribution ambiguity, and understated Pith operation migration.
- This revision adds explicit gates for those issues.

Primary sources:

- Apple: Core Data with CloudKit, SwiftData CloudKit sync, CKSyncEngine, App Intents, Shortcuts and Spotlight with App Intents, UserNotifications, EventKit.
- SQLite: FTS5, JSON functions, partial indexes, WAL, sessions extension.
- GRDB: SQLite toolkit for Swift app development.
- SQLiteData: GRDB-backed Swift persistence with CloudKit sync and sharing.
- Omni Group: OmniFocus TaskPaper reference and Omni Automation API.
- IETF: RFC 5545 recurrence rules.
- Swift Foundation: `Calendar.RecurrenceRule` proposal.

## Next Decision

The first decision is whether replacing OmniFocus is worth more than hardening the OmniFocus adapter. The user's current direction is yes.

If that remains true, the next hard choice is whether to bet on SQLiteData's CloudKit layer or build direct GRDB + CKSyncEngine. The recommendation is to run a two-day selection spike before committing:

- Day 1: model a realistic task graph in SQLiteData and sync it.
- Day 2: run conflict, recurrence, import, audit, and extension-read tests.

If it passes, use SQLiteData. If it constrains the model, use GRDB directly and build CKSyncEngine sync.

This spike does not prove trust. It only selects the sync implementation to harden during dogfood.
