# Vocal Review Feedback From Full Conversation Audit

Source review item: https://review.turfterrace.com/review/vocal-review-full-conversation-audit-2026-06-12-session-3ac42567-mqatuw20

Source audit file: `/Users/jamesheffernan/GitHub/Vocal Review/docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-full-conversation-audit.md`

Review decision: Rework

Captured from Turf Review at: 2026-06-12 11:37:24

## Main Feedback

> Okay, 1 note, it cut me off way too much.
>
> We also need to fix the UI of the right rail because it's unclear. Like, I basically, there's a lot of edits we want to make to that, but I don't think it looks very clear and it should flow in from top to bottom instead of adding everything new to the bottom where the user can't see it. Newest changes should be at the top.
>
> I think asking for confirmation is becoming a burden. So I'm not sure if we want to cut it out entirely, but we definitely want to ratchet it down. I'll try to highlight the ones that really annoyed me in the audit log.
>
> Another note is when we describe a new task, it should animate and update the task in the main panel instead of merely putting that change in the right rail.
>
> It's also time to build the real back end and the voice components. It's also detecting repeating actions and saying that they've been sitting when they've actually been completed over and over and over.
>
> It does not recognize 2-minute actions and suggest you do them in the moment, which it should.
>
> And it seems to fall down when it's asked to create a project and an action at the same time. That happened in this session as well.

## Product Themes

- Conversation turn-taking is still too aggressive. The app cut the user off repeatedly.
- The right rail is unclear. New staged changes should flow from top to bottom, with the newest changes visible at the top.
- Confirmation prompts are too frequent. Clear user requests should often get a lightweight acknowledgement instead of a confirmation question.
- Staged task edits should update the main panel with motion or visible state change, not only appear in the right rail.
- The product needs the real backend and voice components now.
- Recurring actions need better state handling. The app treated repeatedly completed recurring actions as stale sitting actions.
- The coach should recognize 2-minute actions and suggest doing them immediately.
- Compound requests that create a project and an action together need hardening.
- Transcription correction needs a user dictionary. The review specifically caught "Manhal" where the intended name was "Manon".
- Some pushback and waiting-on follow-up questions worked well and should be retained.

## Annotation Log

### Annotation 10

Quote:

> Uh yeah, it is... why. / Coach / Good, then...

Comment:

> Sort of a weird exchange.

### Annotation 11

Quote:

> What else should we decide here?

Comment:

> This got stale over time

### Annotation 12

Quote:

> Um I guess just that I'm thinking about Hopper as part of my normal flow and it's not just going to be a thing I spent $100 on and then

Comment:

> Example of it cutting. Me off

### Annotation 13

Quote:

> Is that still accurate, or should we update, complete, drop, or replace it?

Comment:

> This phrase also grows repetitive

### Annotation 14

Quote:

> Let's make it do one set of each of the exercises in

Comment:

> Another cut off

### Annotation 15

Quote:

> pack pills for the next 2 weeks" has been sitting for 48 weeks. Is that still accurate...

Comment:

> It's a recurring action I've completed many times

### Annotation 16

Quote:

> Um yeah, it's a good idea... let's make that due today. / Coach / Staged making that due today. What else should we decide here?

Comment:

> This is probably one to just say "got it" and move on

### Annotation 17

Quote: no quote captured.

Comment:

> So tiresome

### Annotation 18

Quote: no quote captured.

Comment:

> Cutoff again

### Annotation 19

Quote: no quote captured.

Comment:

> Again, just move
>
> On

### Annotation 20

Quote: no quote captured.

Comment:

> In cases like this, replace tog instead of supplementing it

### Annotation 21

Quote: no quote captured.

Comment:

> Did not like being asked to confirm given the clarity of my request

### Annotation 22

Quote: no quote captured.

Comment:

> Cut Off

### Annotation 23

Quote: no quote captured.

Comment:

> Great push back

### Annotation 24

Quote:

> Good, it's still waiting on the card. Do we just keep it waiting, or add any follow-up?

Comment:

> Good question
> Better than anything else?

### Annotation 25

Quote:

> "Book flights from London to New York for the August trip" to "Look up flights and send options to Manhal

Comment:

> We should build a air dictionary because
>
> This should be Manon

### Annotation 26

Quote:

> User
>
> Mark this project as complete.
>
> Coach
>
> Ready to mark this project complete. Should I stage that?

Comment:

> Again an infuriating ask to clarify

### Annotation 27

Quote: no quote captured.

Comment:

> Interestingly, the one time the answer to "anything else?" was actually yes

### Annotation 28

Quote:

> I'm staging a new OmniFocus project called Get class photo framed... Ready to review...

Comment:

> Too repetitive

## Work Items Implied By The Review

These are capture notes, not implemented changes.

- Rewrite the confirmation policy so high-confidence user instructions can be staged with a short acknowledgement.
- Add a conversation-pacing guard that prevents early interruption and handles trailing speech more patiently.
- Redesign the right rail so newest changes stay visible and the rail reads in a clear top-to-bottom order.
- Make staged changes animate into the main task panel, especially task creation and task edits.
- Build the real backend and voice pipeline instead of continuing to rely on the current temporary path.
- Fix recurring-action freshness so completed recurring tasks are not treated as old untouched tasks.
- Add a 2-minute-action path that suggests immediate execution rather than capture.
- Harden compound operations that create a project and action in the same user turn.
- Add a speech dictionary or correction mechanism for names such as Manon.
- Preserve the good pushback behavior and the better waiting-on follow-up pattern.
