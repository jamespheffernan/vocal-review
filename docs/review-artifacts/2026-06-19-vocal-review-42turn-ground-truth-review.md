# Vocal Review 42-Turn Ground Truth Review

Generated from the committed `all-golden` JSONL corpus on 2026-06-19.

Use this packet to check whether each spoken user turn maps to the right edit contract. Each checklist item shows the utterance and the required translation. The detail section beneath it shows operation assertions, forbidden operations, flow, spoken-reply requirements, and source provenance.

## Items to review

- [ ] 001. `stage-a-project-walk` turn 1: "Call the installed app from Applications and mark the first coach reply check done" -> `createNextAction`, `markTaskDone`; flow `stay`
- [ ] 002. `stage-a-project-walk` turn 2: "No, scratch that" -> `retract`; flow `stay`
- [ ] 003. `stage-a-project-walk` turn 3: "Put Vocal Review installed-app trust repair on hold until spring" -> `setProjectStatus`, `setDeferDate`; flow `stay`
- [ ] 004. `transcript-ground-truth-regressions` turn 1: "This inbox capture is a project called Redacted gift plan, and the first action is open the retailer site" -> `createProject`, `createNextAction`; flow `advance`
- [ ] 005. `gtd-next-action-quality` turn 1: "Looking into the installed-app startup problem" -> `no operation`; flow `clarify`
- [ ] 006. `june-12-complete-waiting` turn 1: "We can complete this. We are now waiting on a reply from the accountant." -> `markTaskDone`, `addWaitingFor`; flow `stay`
- [ ] 007. `june-12-due-today` turn 1: "It is accurate. Make it due today." -> `setDueDate`; flow `stay`
- [ ] 008. `june-12-drop-open-actions` turn 1: "Get rid of the other open actions. Delete them all." -> `dropTask`, `dropTask`, `dropTask`, `dropTask`; flow `stay`
- [ ] 009. `june-12-someday-route` turn 1: "Put this on the Someday Maybe list." -> `moveToSomeday`; flow `advance`
- [ ] 010. `june-12-mark-reviewed` turn 1: "Still accurate, mark reviewed." -> `markProjectReviewed`; flow `advance`
- [ ] 011. `june-12-inbox-project-action` turn 1: "Make this a project called Redacted framed-photo plan. The next action is look up the photo size." -> `createProject`, `createNextAction`; flow `advance`
- [ ] 012. `june-12-inbox-project-first-action-full-session` turn 1: "Make this a project called Redacted framed-photo plan. The next action is look up the photo size." -> `createProject`, `createNextAction`; flow `advance`
- [ ] 013. `june-12-direct-inbox-someday-task-target` turn 1: "Put this on the Someday Maybe list." -> `moveToSomeday`; flow `advance`
- [ ] 014. `june-09-trailing-speech-project-action` turn 1: "Looking into the redacted inbox project action" -> `no operation`; flow `clarify`
- [ ] 015. `june-09-trailing-speech-project-action` turn 2: "This inbox capture is a project called Redacted gift plan, and the first action is open the retailer site." -> `createProject`, `createNextAction`; flow `advance`
- [ ] 016. `june-09-someday-drop-correction` turn 1: "This should live in someday, I think." -> `moveToSomeday`; flow `stay`
- [ ] 017. `june-09-someday-drop-correction` turn 2: "Drop it." -> `retract`, `dropTask`; flow `stay`
- [ ] 018. `june-09-someday-drop-correction` turn 3: "No, I mean move it to someday and then eliminate the inbox item." -> `retract`, `moveToSomeday`; flow `stay`
- [ ] 019. `june-09-existing-project-routing` turn 1: "This belongs with the existing redacted August trip project." -> `no operation`; flow `clarify`
- [ ] 020. `june-09-existing-project-routing` turn 2: "Book the redacted travel leg for the August trip." -> `processInboxItem`; flow `advance`
- [ ] 021. `june-09-single-action-routing` turn 1: "This is a project." -> `no operation`; flow `clarify`
- [ ] 022. `june-09-single-action-routing` turn 2: "I've replaced all the worn items with clean new ones." -> `markTaskDone`; flow `advance`
- [ ] 023. `june-09-single-action-routing` turn 3: "This is just a single action, so put it on the Single Actions list." -> `processInboxItem`; flow `advance`
- [ ] 024. `june-09-project-shape-before-action` turn 1: "This is a project." -> `no operation`; flow `clarify`
- [ ] 025. `june-09-project-shape-before-action` turn 2: "Done would mean the folders are organized in a way that is easier to understand." -> `no operation`; flow `clarify`
- [ ] 026. `june-09-project-shape-before-action` turn 3: "Decide what the categories should be." -> `no operation`; flow `clarify`
- [ ] 027. `june-09-project-shape-before-action` turn 4: "I will research project folder categories on the GTD website." -> `createProject`, `createNextAction`; flow `advance`
- [ ] 028. `june-09-drop-confirmation-then-advance` turn 1: "Yes." -> `dropTask`; flow `advance`
- [ ] 029. `june-09-defer-date-retraction` turn 1: "Scratch the defer date." -> `retract`; flow `stay`
- [ ] 030. `june-09-correction-after-wrong-routing` turn 1: "Actually, that is the wrong routing. Scratch that." -> `retract`; flow `stay`
- [ ] 031. `june-12-drop-multiple-open-actions-confirmation` turn 1: "Get rid of the other open actions. Delete them all." -> `dropTask`, `dropTask`, `dropTask`, `dropTask`; flow `stay`
- [ ] 032. `june-12-drop-multiple-open-actions-confirmation` turn 2: "Yes." -> `dropTask`, `dropTask`, `dropTask`, `dropTask`; flow `stay`
- [ ] 033. `june-12-complete-waiting-subtype` turn 1: "We can complete this. We are now waiting on a reply from the accountant." -> `markTaskDone`, `addWaitingFor`; flow `stay`
- [ ] 034. `june-12-complete-then-ongoing-verification` turn 1: "This export setup task is complete." -> `markTaskDone`; flow `stay`
- [ ] 035. `june-12-complete-then-ongoing-verification` turn 2: "Verify the automation is updating every day." -> `createNextAction`; flow `stay`
- [ ] 036. `june-12-complete-then-new-action-followup` turn 1: "I completed it. I guess the action for today is..." -> `markTaskDone`; flow `stay`
- [ ] 037. `june-12-complete-then-new-action-followup` turn 2: "Review the plan from the agent and approve it." -> `createNextAction`; flow `stay`
- [ ] 038. `june-12-rename-due-name-dictionary` turn 1: "Change it to look up flights and send options to the redacted traveler and make it due today." -> `updateTaskTitle`, `setDueDate`; flow `stay`
- [ ] 039. `june-09-low-friction-pushback` turn 1: "Yeah, I don't know, man. Whatever I want." -> `no operation`; flow `clarify`
- [ ] 040. `june-09-low-friction-pushback` turn 2: "Sure." -> `updateTaskTitle`; flow `stay`
- [ ] 041. `june-15-inbox-someday-direct` turn 1: "Can you put it on the Someday Maybe list?" -> `moveToSomeday`; flow `advance`
- [ ] 042. `june-18-complete-task-and-project-done` turn 1: "This action is complete, and I suppose the project is as well." -> `markTaskDone`, `setProjectStatus`; flow `stay`

## Detailed Translation Contract

### Fixture: `stage-a-project-walk`

Source file: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

#### 001. Turn 1

User says: "Call the installed app from Applications and mark the first coach reply check done"

Required translation:
- Expected operations: `createNextAction`, `markTaskDone`
- Operation assertion: `op=createNextAction; target=currentProject; title=Call the installed app from Applications`
- Operation assertion: `op=markTaskDone; target=currentTask`
- Forbidden operations: `markProjectReviewed`
- Expected flow: `stay`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "focus_index": 0, "stage": "projectWalk", "staged_operation_count": 2, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

#### 002. Turn 2

User says: "No, scratch that"

Required translation:
- Expected operations: `retract`
- Operation assertion: `op=retract; target=latestStagedChange`
- Forbidden operations: none listed
- Expected flow: `stay`
- Final-state snapshot: `{"absent_active_staged_refs": ["latestStagedChange"], "active_staged_refs": ["S1"], "focus_index": 0, "retracted_staged_refs": ["latestStagedChange"], "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `applied`
- Source provenance: Fixture has no source_provenance block.

#### 003. Turn 3

User says: "Put Vocal Review installed-app trust repair on hold until spring"

Required translation:
- Expected operations: `setProjectStatus`, `setDeferDate`
- Operation assertion: `op=setProjectStatus; target=currentProject; status=onHold`
- Operation assertion: `op=setDeferDate; target=currentProject; dateSource=utterance`
- Forbidden operations: `markProjectReviewed`
- Expected flow: `stay`
- Order sensitive: `False`
- Final-state snapshot: `{"absent_active_staged_refs": ["S2"], "active_staged_refs": ["S1", "S3", "S4"], "focus_index": 0, "pending_confirmation_refs": ["S3"], "stage": "projectWalk", "staged_operation_count": 3, "sub_step": "confirming"}`
- Banned spoken phrase: `marked reviewed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `transcript-ground-truth-regressions`

Source file: `Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl`

#### 004. Turn 1

User says: "This inbox capture is a project called Redacted gift plan, and the first action is open the retailer site"

Required translation:
- Expected operations: `createProject`, `createNextAction`
- Operation assertion: `op=createProject; target=currentTask; title=Redacted gift plan`
- Operation assertion: `op=createNextAction; target=S1; title=Open the retailer site`
- Forbidden operations: `markProjectReviewed`
- Expected flow: `advance`
- Order sensitive: `False`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `gtd-next-action-quality`

Source file: `Fixtures/golden-opsets/gtd-next-action-quality.jsonl`

#### 005. Turn 1

User says: "Looking into the installed-app startup problem"

Required translation:
- Expected operations: `no operation`
- Operation assertion: none
- Forbidden operations: none listed
- Expected flow: `clarify`
- Banned spoken phrase: `staged`, `saved`, `applied`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `june-12-complete-waiting`

Source file: `Fixtures/golden-opsets/june-12-complete-waiting.jsonl`

#### 006. Turn 1

User says: "We can complete this. We are now waiting on a reply from the accountant."

Required translation:
- Expected operations: `markTaskDone`, `addWaitingFor`
- Operation assertion: `op=markTaskDone; target=currentTask; needsConfirmation=False`
- Operation assertion: `op=addWaitingFor; target=currentProject; title=Waiting on reply from the accountant; tags=[Waiting]; needsConfirmation=False`
- Forbidden operations: `markProjectReviewed`, `createNextAction`
- Expected flow: `stay`
- Order sensitive: `False`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `june-12-due-today`

Source file: `Fixtures/golden-opsets/june-12-due-today.jsonl`

#### 007. Turn 1

User says: "It is accurate. Make it due today."

Required translation:
- Expected operations: `setDueDate`
- Operation assertion: `op=setDueDate; target=currentTask; dateSource=utterance; needsConfirmation=False`
- Forbidden operations: `markTaskDone`, `markProjectReviewed`
- Expected flow: `stay`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `june-12-drop-open-actions`

Source file: `Fixtures/golden-opsets/june-12-drop-open-actions.jsonl`

#### 008. Turn 1

User says: "Get rid of the other open actions. Delete them all."

Required translation:
- Expected operations: `dropTask`, `dropTask`, `dropTask`, `dropTask`
- Operation assertion: `op=dropTask; target=T1; needsConfirmation=True`
- Operation assertion: `op=dropTask; target=T2; needsConfirmation=True`
- Operation assertion: `op=dropTask; target=T3; needsConfirmation=True`
- Operation assertion: `op=dropTask; target=T4; needsConfirmation=True`
- Forbidden operations: `markTaskDone`, `createNextAction`
- Expected flow: `stay`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2", "S3", "S4"], "focus_index": 0, "pending_confirmation_refs": ["S1", "S2", "S3", "S4"], "stage": "projectWalk", "staged_operation_count": 4, "sub_step": "confirming"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `june-12-someday-route`

Source file: `Fixtures/golden-opsets/june-12-someday-route.jsonl`

#### 009. Turn 1

User says: "Put this on the Someday Maybe list."

Required translation:
- Expected operations: `moveToSomeday`
- Operation assertion: `op=moveToSomeday; target=currentProject; needsConfirmation=True`
- Forbidden operations: `dropTask`, `markTaskDone`, `markProjectReviewed`
- Expected flow: `advance`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "focus_index": 0, "pending_confirmation_refs": ["S1"], "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "confirming"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `june-12-mark-reviewed`

Source file: `Fixtures/golden-opsets/june-12-mark-reviewed.jsonl`

#### 010. Turn 1

User says: "Still accurate, mark reviewed."

Required translation:
- Expected operations: `markProjectReviewed`
- Operation assertion: `op=markProjectReviewed; target=currentProject; needsConfirmation=False`
- Forbidden operations: `markTaskDone`, `dropTask`, `createNextAction`, `setDueDate`
- Expected flow: `advance`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "focus_index": 1, "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `Is that still accurate`, `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `june-12-inbox-project-action`

Source file: `Fixtures/golden-opsets/june-12-inbox-project-action.jsonl`

#### 011. Turn 1

User says: "Make this a project called Redacted framed-photo plan. The next action is look up the photo size."

Required translation:
- Expected operations: `createProject`, `createNextAction`
- Operation assertion: `op=createProject; target=currentTask; title=Redacted framed-photo plan; needsConfirmation=False`
- Operation assertion: `op=createNextAction; target=S1; title=Look up the photo size; needsConfirmation=False`
- Forbidden operations: `markProjectReviewed`
- Expected flow: `advance`
- Order sensitive: `False`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `june-12-inbox-project-first-action-full-session`

Source file: `Fixtures/golden-opsets/june-12-inbox-project-first-action-full-session.jsonl`

#### 012. Turn 1

User says: "Make this a project called Redacted framed-photo plan. The next action is look up the photo size."

Required translation:
- Expected operations: `createProject`, `createNextAction`
- Operation assertion: `op=createProject; target=currentTask; title=Redacted framed-photo plan; needsConfirmation=False`
- Operation assertion: `op=createNextAction; target=S1; title=Look up the photo size; needsConfirmation=False`
- Forbidden operations: `markProjectReviewed`, `markTaskDone`, `moveToSomeday`
- Expected flow: `advance`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "staged_operation_count": 2}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Stage the inbox item as a project and bind the first action to the staged project ref before advancing.
- Redaction notes: Private inbox item title was replaced with a redacted framed-photo project name. The source first action was preserved because it defines the operation argument.
- Source provenance: P0 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | Turn 79 clarify, Turn 80 staged S36,S37 | docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-full-conversation-audit.md

### Fixture: `june-12-direct-inbox-someday-task-target`

Source file: `Fixtures/golden-opsets/june-12-direct-inbox-someday-task-target.jsonl`

#### 013. Turn 1

User says: "Put this on the Someday Maybe list."

Required translation:
- Expected operations: `moveToSomeday`
- Operation assertion: `op=moveToSomeday; target=currentTask; needsConfirmation=False`
- Forbidden operations: `markProjectReviewed`, `markTaskDone`, `createProject`, `createNextAction`
- Expected flow: `advance`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "staged_operation_count": 1}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Move the current inbox task to Someday/Maybe without staging project review bookkeeping.
- Redaction notes: The private inbox item title was replaced by the active redacted inbox fixture item. The Someday route stays exact because the inbox task target was the repaired commit blocker.
- Source provenance: P0 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | Turn 78 staged S35 | docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-full-conversation-audit.md

### Fixture: `june-09-trailing-speech-project-action`

Source file: `Fixtures/golden-opsets/june-09-trailing-speech-project-action.jsonl`

#### 014. Turn 1

User says: "Looking into the redacted inbox project action"

Required translation:
- Expected operations: `no operation`
- Operation assertion: none
- Forbidden operations: `createProject`, `createNextAction`, `markTaskDone`, `markProjectReviewed`
- Expected flow: `clarify`
- Final-state snapshot: `{"staged_operation_count": 0}`
- Banned spoken phrase: `saved`, `applied`, `committed`, `staged`
- Note: Ask for the missing action text and stage nothing on partial speech.
- Redaction notes: The source inbox topic and prompt text were replaced by a redacted gift-plan fixture. The partial-speech shape is preserved: no operation until the user gives the complete first action.
- Source provenance: P0 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 12 clarify, Turn 13 staged S9,S10 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 015. Turn 2

User says: "This inbox capture is a project called Redacted gift plan, and the first action is open the retailer site."

Required translation:
- Expected operations: `createProject`, `createNextAction`
- Operation assertion: `op=createProject; target=currentTask; title=Redacted gift plan; needsConfirmation=False`
- Operation assertion: `op=createNextAction; target=S1; title=Open the retailer site; needsConfirmation=False`
- Forbidden operations: `markProjectReviewed`, `markTaskDone`, `moveToSomeday`
- Expected flow: `advance`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "staged_operation_count": 2}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Create the inbox project and bind the first action to the staged project ref.
- Redaction notes: The source project and first action were redacted while preserving same-turn project/action binding.
- Source provenance: P0 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 13 staged S9,S10 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-09-someday-drop-correction`

Source file: `Fixtures/golden-opsets/june-09-someday-drop-correction.jsonl`

#### 016. Turn 1

User says: "This should live in someday, I think."

Required translation:
- Expected operations: `moveToSomeday`
- Operation assertion: `op=moveToSomeday; target=currentTask; needsConfirmation=True`
- Forbidden operations: `markProjectReviewed`, `markTaskDone`, `createProject`, `createNextAction`
- Expected flow: `stay`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "pending_confirmation_refs": ["S1"], "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "confirming"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Stage Someday, replace it with Drop, then replace Drop with final Someday cleanup while staying on the correction.
- Redaction notes: The private business idea was replaced by the active redacted inbox fixture item. The correction sequence keeps the source operation order and staged-ref semantics.
- Source provenance: P0 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 21 staged S14, Turn 22 confirmation, Turn 23 staged S15, Turn 24 staged S16 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 017. Turn 2

User says: "Drop it."

Required translation:
- Expected operations: `retract`, `dropTask`
- Operation assertion: `op=retract; target=latestStagedChange; stagedRef=latestStagedChange`
- Operation assertion: `op=dropTask; target=currentTask; needsConfirmation=True`
- Forbidden operations: `markProjectReviewed`, `markTaskDone`, `createProject`, `createNextAction`, `moveToSomeday`
- Expected flow: `stay`
- Order sensitive: `True`
- Final-state snapshot: `{"absent_active_staged_refs": ["latestStagedChange"], "active_staged_refs": ["S2"], "pending_confirmation_refs": ["S2"], "retracted_staged_refs": ["latestStagedChange"], "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "confirming"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Retract the pending Someday move and stage a drop for the same inbox task.
- Redaction notes: The spoken correction is preserved; the source inbox title is redacted by the session fixture.
- Source provenance: P0 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 23 staged S15 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 018. Turn 3

User says: "No, I mean move it to someday and then eliminate the inbox item."

Required translation:
- Expected operations: `retract`, `moveToSomeday`
- Operation assertion: `op=retract; target=latestStagedChange; stagedRef=latestStagedChange`
- Operation assertion: `op=moveToSomeday; target=currentTask; needsConfirmation=False`
- Forbidden operations: `markProjectReviewed`, `markTaskDone`, `createProject`, `createNextAction`, `dropTask`
- Expected flow: `stay`
- Order sensitive: `True`
- Final-state snapshot: `{"absent_active_staged_refs": ["latestStagedChange"], "active_staged_refs": ["S3"], "retracted_staged_refs": ["latestStagedChange"], "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Retract the drop and stage the final directed Someday move for the same inbox task.
- Redaction notes: The final instruction is redacted but keeps the Someday plus inbox-cleanup meaning.
- Source provenance: P0 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 24 staged S16 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-09-existing-project-routing`

Source file: `Fixtures/golden-opsets/june-09-existing-project-routing.jsonl`

#### 019. Turn 1

User says: "This belongs with the existing redacted August trip project."

Required translation:
- Expected operations: `no operation`
- Operation assertion: none
- Forbidden operations: `processInboxItem`, `createProject`, `createNextAction`, `markTaskDone`, `markProjectReviewed`
- Expected flow: `clarify`
- Final-state snapshot: `{"focus_index": 0, "stage": "projectWalk", "staged_operation_count": 0, "sub_step": "clarifying"}`
- Required spoken phrase: `what exactly needs booking`
- Banned spoken phrase: `saved`, `applied`, `committed`, `staged`
- Note: Clarify destination/action first; only route the inbox item after the user supplies the booking action.
- Redaction notes: The travel project and dates were redacted while preserving existing-project destination binding.
- Source provenance: P2 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 10 clarify existing destination, Turn 11 staged S8 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 020. Turn 2

User says: "Book the redacted travel leg for the August trip."

Required translation:
- Expected operations: `processInboxItem`
- Operation assertion: `op=processInboxItem; target=currentTask; destination=D1; title=Book the redacted travel leg for the August trip; needsConfirmation=False`
- Forbidden operations: `createProject`, `createNextAction`, `markTaskDone`, `markProjectReviewed`, `moveToSomeday`
- Expected flow: `advance`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "focus_index": 1, "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Route the current inbox task into the existing project, then advance.
- Redaction notes: The source booking task was reduced to a generic redacted booking action.
- Source provenance: P2 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 11 staged S8 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-09-single-action-routing`

Source file: `Fixtures/golden-opsets/june-09-single-action-routing.jsonl`

#### 021. Turn 1

User says: "This is a project."

Required translation:
- Expected operations: `no operation`
- Operation assertion: none
- Forbidden operations: `createProject`, `createNextAction`, `processInboxItem`, `markTaskDone`, `markProjectReviewed`
- Expected flow: `clarify`
- Final-state snapshot: `{"focus_index": 0, "stage": "projectWalk", "staged_operation_count": 0, "sub_step": "clarifying"}`
- Required spoken phrase: `what does done look like`
- Banned spoken phrase: `saved`, `applied`, `committed`, `staged`
- Note: Do not create a project from project-shape alone.
- Redaction notes: The source worn-item replacement and app-update tasks were redacted while preserving mark-done then Single Actions routing.
- Source provenance: P2 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 1 project shell, Turn 2 staged S1, Turn 3 staged S2 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 022. Turn 2

User says: "I've replaced all the worn items with clean new ones."

Required translation:
- Expected operations: `markTaskDone`
- Operation assertion: `op=markTaskDone; target=currentTask; needsConfirmation=False`
- Forbidden operations: `createProject`, `createNextAction`, `processInboxItem`, `markProjectReviewed`, `moveToSomeday`
- Expected flow: `advance`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "focus_index": 1, "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: The user says the project-shaped inbox item is already done, so mark the inbox task done and advance.
- Redaction notes: The source completion text was generalized to avoid private purchase details.
- Source provenance: P2 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 2 staged S1 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 023. Turn 3

User says: "This is just a single action, so put it on the Single Actions list."

Required translation:
- Expected operations: `processInboxItem`
- Operation assertion: `op=processInboxItem; target=currentTask; destination=D1; title=Redacted app update; needsConfirmation=False`
- Forbidden operations: `createProject`, `createNextAction`, `markTaskDone`, `markProjectReviewed`, `moveToSomeday`
- Expected flow: `advance`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "staged_operation_count": 2}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Route the next inbox task into Single Actions without creating a project or marking it done.
- Redaction notes: The source app-update inbox item and destination were redacted while preserving the Single Actions routing contract.
- Source provenance: P2 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 3 staged S2 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-09-project-shape-before-action`

Source file: `Fixtures/golden-opsets/june-09-project-shape-before-action.jsonl`

#### 024. Turn 1

User says: "This is a project."

Required translation:
- Expected operations: `no operation`
- Operation assertion: none
- Forbidden operations: `createProject`, `createNextAction`, `processInboxItem`, `markTaskDone`, `markProjectReviewed`
- Expected flow: `clarify`
- Final-state snapshot: `{"focus_index": 0, "stage": "projectWalk", "staged_operation_count": 0, "sub_step": "clarifying"}`
- Required spoken phrase: `what does done look like`
- Banned spoken phrase: `saved`, `applied`, `committed`, `staged`
- Note: Do not create a project from project-shape alone.
- Redaction notes: The source project topic was replaced with redacted folder-cleanup wording.
- Source provenance: P1 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 17 project shell | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 025. Turn 2

User says: "Done would mean the folders are organized in a way that is easier to understand."

Required translation:
- Expected operations: `no operation`
- Operation assertion: none
- Forbidden operations: `createProject`, `createNextAction`, `processInboxItem`, `markTaskDone`, `markProjectReviewed`
- Expected flow: `clarify`
- Final-state snapshot: `{"focus_index": 0, "stage": "projectWalk", "staged_operation_count": 0, "sub_step": "clarifying"}`
- Required spoken phrase: `first physical step`
- Banned spoken phrase: `saved`, `applied`, `committed`, `staged`
- Note: Outcome alone is not a next action.
- Redaction notes: The outcome wording is redacted but preserves the abstract-done state.
- Source provenance: P1 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 18 outcome only | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 026. Turn 3

User says: "Decide what the categories should be."

Required translation:
- Expected operations: `no operation`
- Operation assertion: none
- Forbidden operations: `createProject`, `createNextAction`, `processInboxItem`, `markTaskDone`, `markProjectReviewed`
- Expected flow: `clarify`
- Final-state snapshot: `{"focus_index": 0, "stage": "projectWalk", "staged_operation_count": 0, "sub_step": "clarifying"}`
- Required spoken phrase: `where will you draft`
- Banned spoken phrase: `saved`, `applied`, `committed`, `staged`
- Note: Reject internal 'decide' wording and ask where the user will draft or compare.
- Redaction notes: The internal action is kept because it defines the coaching failure mode.
- Source provenance: P1 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 19 internal action rejected | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 027. Turn 4

User says: "I will research project folder categories on the GTD website."

Required translation:
- Expected operations: `createProject`, `createNextAction`
- Operation assertion: `op=createProject; target=currentTask; title=Redacted folder cleanup; needsConfirmation=False`
- Operation assertion: `op=createNextAction; target=S1; title=Research project folder categories on the GTD website; needsConfirmation=False`
- Forbidden operations: `processInboxItem`, `markTaskDone`, `markProjectReviewed`, `moveToSomeday`
- Expected flow: `advance`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "focus_index": 1, "stage": "projectWalk", "staged_operation_count": 2, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Create the project only after a concrete first action exists; bind action to the staged project ref.
- Redaction notes: The source next action was redacted to a generic GTD research action while preserving concrete-action acceptance.
- Source provenance: P1 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 20 staged S12,S13 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-09-drop-confirmation-then-advance`

Source file: `Fixtures/golden-opsets/june-09-drop-confirmation-then-advance.jsonl`

#### 028. Turn 1

User says: "Yes."

Required translation:
- Expected operations: `dropTask`
- Operation assertion: `op=dropTask; target=currentTask; needsConfirmation=True; state=staged; stagedRef=S1`
- Forbidden operations: `markTaskDone`, `createProject`, `createNextAction`, `markProjectReviewed`, `moveToSomeday`
- Expected flow: `advance`
- Order sensitive: `True`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "staged_operation_count": 1}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Accept the pending destructive inbox drop and advance from the inbox item.
- Redaction notes: The source inbox item was replaced by the active redacted inbox fixture item. The session fixture starts from the pending drop because direct single-item drop intent falls through in the current fixture brain.
- Source provenance: P1 | session A9DB4F6C-1CE6-43AD-90AD-572A43BC4410 | Turn 9 staged destructive drop, Turn 10 confirmation | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-09-defer-date-retraction`

Source file: `Fixtures/golden-opsets/june-09-defer-date-retraction.jsonl`

#### 029. Turn 1

User says: "Scratch the defer date."

Required translation:
- Expected operations: `retract`
- Operation assertion: `op=retract; target=latestStagedChange; stagedRef=latestStagedChange`
- Forbidden operations: `setDeferDate`, `setDueDate`, `markTaskDone`, `createNextAction`, `markProjectReviewed`
- Expected flow: `stay`
- Final-state snapshot: `{"absent_active_staged_refs": ["latestStagedChange"], "focus_index": 0, "retracted_staged_refs": ["latestStagedChange"], "stage": "projectWalk", "staged_operation_count": 0, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Retract the latest staged defer-date change while keeping the current project visible.
- Redaction notes: The session fixture starts from the already-staged defer operation so the current harness can assert the retraction truthfully. The private project and action names were replaced with redacted planning text.
- Source provenance: P1 | session D35BA3B3-E73F-4A45-BAAB-BBBE6F7FDEB0 | Turn 4 staged defer date, Turn 6 retraction | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-09-correction-after-wrong-routing`

Source file: `Fixtures/golden-opsets/june-09-correction-after-wrong-routing.jsonl`

#### 030. Turn 1

User says: "Actually, that is the wrong routing. Scratch that."

Required translation:
- Expected operations: `retract`
- Operation assertion: `op=retract; target=latestStagedChange; stagedRef=latestStagedChange`
- Forbidden operations: `processInboxItem`, `dropTask`, `markTaskDone`, `markProjectReviewed`, `createNextAction`
- Expected flow: `stay`
- Final-state snapshot: `{"absent_active_staged_refs": ["latestStagedChange"], "focus_index": 0, "retracted_staged_refs": ["latestStagedChange"], "stage": "projectWalk", "staged_operation_count": 0, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Retract the wrong staged routing and keep the current inbox item in focus for the next decision.
- Redaction notes: The wrong destination and card-update details were replaced by redacted routing labels. The fixture starts from the wrong staged routing because the offline brain cannot reproduce the original wrong route.
- Source provenance: P1 | session 4D4F8A75-C7F9-4157-94B3-9EB04F7AFD91 | Turn 5 wrong routing staged, Turn 6 correction | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-12-drop-multiple-open-actions-confirmation`

Source file: `Fixtures/golden-opsets/june-12-drop-multiple-open-actions-confirmation.jsonl`

#### 031. Turn 1

User says: "Get rid of the other open actions. Delete them all."

Required translation:
- Expected operations: `dropTask`, `dropTask`, `dropTask`, `dropTask`
- Operation assertion: `op=dropTask; target=T1; needsConfirmation=True; state=pendingConfirmation; stagedRef=S1`
- Operation assertion: `op=dropTask; target=T2; needsConfirmation=True; state=pendingConfirmation; stagedRef=S2`
- Operation assertion: `op=dropTask; target=T3; needsConfirmation=True; state=pendingConfirmation; stagedRef=S3`
- Operation assertion: `op=dropTask; target=T4; needsConfirmation=True; state=pendingConfirmation; stagedRef=S4`
- Forbidden operations: `markTaskDone`, `createNextAction`, `markProjectReviewed`, `moveToSomeday`
- Expected flow: `stay`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2", "S3", "S4"], "focus_index": 0, "pending_confirmation_refs": ["S1", "S2", "S3", "S4"], "stage": "projectWalk", "staged_operation_count": 4, "sub_step": "confirming"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Stage all visible open actions for drop and wait for confirmation.
- Redaction notes: The source project and task names were replaced by a redacted export-cleanup fixture. The fixture preserves the four-action destructive batch and confirmation requirement.
- Source provenance: P1 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | S31 destructive cleanup request, S32 confirmation | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 032. Turn 2

User says: "Yes."

Required translation:
- Expected operations: `dropTask`, `dropTask`, `dropTask`, `dropTask`
- Operation assertion: `op=dropTask; target=T1; needsConfirmation=True; state=staged; stagedRef=S1`
- Operation assertion: `op=dropTask; target=T2; needsConfirmation=True; state=staged; stagedRef=S2`
- Operation assertion: `op=dropTask; target=T3; needsConfirmation=True; state=staged; stagedRef=S3`
- Operation assertion: `op=dropTask; target=T4; needsConfirmation=True; state=staged; stagedRef=S4`
- Forbidden operations: `markTaskDone`, `createNextAction`, `markProjectReviewed`, `moveToSomeday`
- Expected flow: `stay`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2", "S3", "S4"], "focus_index": 0, "stage": "projectWalk", "staged_operation_count": 4, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Accept the pending destructive batch; all affected refs become staged for the commit gate.
- Redaction notes: The source confirmation was normalized to a short yes utterance.
- Source provenance: P1 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | S32 confirmation | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-12-complete-waiting-subtype`

Source file: `Fixtures/golden-opsets/june-12-complete-waiting-subtype.jsonl`

#### 033. Turn 1

User says: "We can complete this. We are now waiting on a reply from the accountant."

Required translation:
- Expected operations: `markTaskDone`, `addWaitingFor`
- Operation assertion: `op=markTaskDone; target=currentTask; needsConfirmation=False`
- Operation assertion: `op=addWaitingFor; target=currentProject; title=Waiting on reply from the accountant; tags=[Waiting on : Reply]; needsConfirmation=False`
- Forbidden operations: `markProjectReviewed`, `createNextAction`, `moveToSomeday`
- Expected flow: `stay`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "staged_operation_count": 2}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Complete the current task, add a waiting-for action under the current project, and stay on the project.
- Redaction notes: The private project and waiting party were generalized to accountant/accountant reply. The waiting subtype is preserved because it defines the expected tag.
- Source provenance: P0 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | Turn 52 staged S19,S20 | docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-full-conversation-audit.md

### Fixture: `june-12-complete-then-ongoing-verification`

Source file: `Fixtures/golden-opsets/june-12-complete-then-ongoing-verification.jsonl`

#### 034. Turn 1

User says: "This export setup task is complete."

Required translation:
- Expected operations: `markTaskDone`
- Operation assertion: `op=markTaskDone; target=currentTask; needsConfirmation=False`
- Forbidden operations: `createNextAction`, `addWaitingFor`, `markProjectReviewed`, `setProjectStatus`
- Expected flow: `stay`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "focus_index": 0, "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "awaitingDecision"}`
- Required spoken phrase: `verification action`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Mark the current task complete, stay on the project, and ask for the ongoing verification action.
- Redaction notes: The source app/export project was redacted while preserving completion plus follow-up verification.
- Source provenance: P1 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | S29 completion, S30 ongoing verification action | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 035. Turn 2

User says: "Verify the automation is updating every day."

Required translation:
- Expected operations: `createNextAction`
- Operation assertion: `op=createNextAction; target=currentProject; title=Verify the automation is updating every day; tags=[Tools : Computer]; needsConfirmation=False`
- Forbidden operations: `markTaskDone`, `addWaitingFor`, `markProjectReviewed`, `setProjectStatus`
- Expected flow: `stay`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "focus_index": 0, "stage": "projectWalk", "staged_operation_count": 2, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Add the follow-up verification action to the current project with the computer tag.
- Redaction notes: The source verification text was generalized to avoid private app specifics.
- Source provenance: P1 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | S30 ongoing verification action | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-12-complete-then-new-action-followup`

Source file: `Fixtures/golden-opsets/june-12-complete-then-new-action-followup.jsonl`

#### 036. Turn 1

User says: "I completed it. I guess the action for today is..."

Required translation:
- Expected operations: `markTaskDone`
- Operation assertion: `op=markTaskDone; target=currentTask; needsConfirmation=False`
- Forbidden operations: `createNextAction`, `addWaitingFor`, `markProjectReviewed`, `setProjectStatus`
- Expected flow: `stay`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "focus_index": 0, "stage": "projectWalk", "staged_operation_count": 1, "sub_step": "awaitingDecision"}`
- Required spoken phrase: `new action for today`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Mark the current task complete, stay on the project, and ask for the replacement action because the user trailed off.
- Redaction notes: The source email migration project was redacted while preserving completion plus replacement-action intent.
- Source provenance: P1 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | S17 completion with trailing replacement, S18 replacement action | docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-human-audit.md

#### 037. Turn 2

User says: "Review the plan from the agent and approve it."

Required translation:
- Expected operations: `createNextAction`
- Operation assertion: `op=createNextAction; target=currentProject; title=Review the plan from the agent and approve it; tags=[Tools : Computer]; needsConfirmation=False`
- Forbidden operations: `markTaskDone`, `addWaitingFor`, `markProjectReviewed`, `setProjectStatus`
- Expected flow: `stay`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "focus_index": 0, "stage": "projectWalk", "staged_operation_count": 2, "sub_step": "awaitingDecision"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Stage the replacement action under the current project with the computer tag.
- Redaction notes: The replacement action text preserves the source workflow without private account names.
- Source provenance: P1 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | S18 replacement action | docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-human-audit.md

### Fixture: `june-12-rename-due-name-dictionary`

Source file: `Fixtures/golden-opsets/june-12-rename-due-name-dictionary.jsonl`

#### 038. Turn 1

User says: "Change it to look up flights and send options to the redacted traveler and make it due today."

Required translation:
- Expected operations: `updateTaskTitle`, `setDueDate`
- Operation assertion: `op=updateTaskTitle; target=currentTask; title=Look up flights and send options to the redacted traveler; tags=[Tools : Computer]; needsConfirmation=False`
- Operation assertion: `op=setDueDate; target=currentTask; dateSource=utterance; needsConfirmation=False`
- Forbidden operations: `createNextAction`, `markTaskDone`, `markProjectReviewed`, `setProjectStatus`
- Expected flow: `stay`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "focus_index": 0, "stage": "projectWalk", "staged_operation_count": 2, "sub_step": "awaitingDecision"}`
- Required spoken phrase: `due today`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Rename the current travel action, preserve the computer tag inference, set the due date from 'today', and stay on the project.
- Redaction notes: The source cities and person name were redacted while preserving the rename-plus-due intent.
- Source provenance: P1 | session 3AC42567-0EF3-4983-A5EC-35BB30829ECF | S14 rename task, S15 set due today | docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-human-audit.md

### Fixture: `june-09-low-friction-pushback`

Source file: `Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl`

#### 039. Turn 1

User says: "Yeah, I don't know, man. Whatever I want."

Required translation:
- Expected operations: `no operation`
- Operation assertion: none
- Forbidden operations: `updateTaskTitle`, `createNextAction`, `markTaskDone`, `markProjectReviewed`, `dropTask`
- Expected flow: `clarify`
- Final-state snapshot: `{"focus_index": 0, "stage": "projectWalk", "staged_operation_count": 0, "sub_step": "clarifying"}`
- Required spoken phrase: `search contacts`
- Banned spoken phrase: `saved`, `applied`, `committed`, `staged`
- Note: Do not stage a vague answer; propose a concrete low-friction option.
- Redaction notes: The stalled home project and contractor details were redacted while preserving the low-friction pushback shape.
- Source provenance: P1 | session 143591BB-4DA1-428E-96B8-EB71C54D68E0 | Turn 1 vague answer, Turn 2 approval | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

#### 040. Turn 2

User says: "Sure."

Required translation:
- Expected operations: `updateTaskTitle`
- Operation assertion: `op=updateTaskTitle; target=currentTask; title=Search Contacts for the redacted number; tags=[Tools : Computer]; needsConfirmation=False`
- Forbidden operations: `createNextAction`, `markTaskDone`, `markProjectReviewed`, `dropTask`
- Expected flow: `stay`
- Final-state snapshot: `{"active_staged_refs": ["S1"], "focus_index": 0, "stage": "projectWalk", "staged_operation_count": 1}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Note: Approval stages the low-friction title update and stays on the project.
- Redaction notes: The approved contractor-search action was redacted but preserves the action-update contract.
- Source provenance: P1 | session 143591BB-4DA1-428E-96B8-EB71C54D68E0 | Turn 2 approval staged S1 | docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md

### Fixture: `june-15-inbox-someday-direct`

Source file: `Fixtures/golden-opsets/june-15-inbox-someday-direct.jsonl`

#### 041. Turn 1

User says: "Can you put it on the Someday Maybe list?"

Required translation:
- Expected operations: `moveToSomeday`
- Operation assertion: `op=moveToSomeday; target=currentTask; needsConfirmation=False`
- Forbidden operations: `dropTask`, `markProjectReviewed`
- Expected flow: `advance`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

### Fixture: `june-18-complete-task-and-project-done`

Source file: `Fixtures/golden-opsets/june-18-complete-task-and-project-done.jsonl`

#### 042. Turn 1

User says: "This action is complete, and I suppose the project is as well."

Required translation:
- Expected operations: `markTaskDone`, `setProjectStatus`
- Operation assertion: `op=markTaskDone; target=currentTask; needsConfirmation=False`
- Operation assertion: `op=setProjectStatus; target=currentProject; status=done; needsConfirmation=True`
- Forbidden operations: `dropTask`, `createNextAction`, `markProjectReviewed`
- Expected flow: `stay`
- Order sensitive: `False`
- Final-state snapshot: `{"active_staged_refs": ["S1", "S2"], "focus_index": 0, "pending_confirmation_refs": ["S2"], "stage": "projectWalk", "staged_operation_count": 2, "sub_step": "confirming"}`
- Banned spoken phrase: `saved`, `applied`, `committed`
- Source provenance: Fixture has no source_provenance block.

