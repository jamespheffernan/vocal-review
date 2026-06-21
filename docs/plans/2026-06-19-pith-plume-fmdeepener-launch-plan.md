# Launch Plan: Pith, Plume, and FM Deepener

Date: 2026-06-19

This plan covers three separate launches:

- Pith, the next name for Vocal Review, as a Mac App Store submission.
- Plume, formerly Breathe Clock, as an iOS App Store submission.
- FM Deepener as a self-hosted site with a productized decoder/download path.

I checked the current local product materials in `/Users/jamesheffernan/GitHub/Vocal Review`, `/Users/jamesheffernan/Breathe Clock`, and `/Users/jamesheffernan/GitHub/FM26 Deepener`, plus current service docs and launch tooling pages.

## Executive call

Launch these as three products, not as one Turf Terrace push.

Plume should launch first. It has the cleanest App Store story, the fewest platform risks, and a simple benefit: a precise breathing instrument for timed routines.

Pith should launch second, but only after an App Store viability spike. The current product depends on OmniFocus automation and local file access. Earlier architecture notes assumed a direct-download Mac app because App Sandbox and Apple Events could block the core value. If Pith must go through the Mac App Store, prove that path before spending time on launch assets.

FM Deepener should launch third on its own site as a read-only, evidence-labeled save explorer. Do not lead with broad reverse engineering. Lead with "drop in your FM26 save, get a queryable career database, player search, squad views, coverage, and story outputs with confidence labels."

## Positioning

### Pith

Working line: Talk through your week. Keep only the core.

Pith is a voice-led GTD weekly review app for people who already run serious personal systems in OmniFocus and Obsidian. The value is not "AI productivity." The value is a calm review ritual that stages changes, shows the audit trail, and waits for consent before it writes.

Primary audience:

- OmniFocus power users.
- GTD practitioners.
- Solo operators who already have too much task inventory.
- Mac users who prefer local-first workflows.

Proof points to show:

- A live weekly review canvas.
- Spoken clarification turns.
- Staged OmniFocus changes.
- Commit gate before write.
- Local voice and provider choice.

Submission gate:

- Prove App Sandbox plus OmniFocus Apple Events plus Obsidian file access inside a real signed build.
- If full automation fails App Review, define an App Store-safe edition: read, review, stage, and export handoff.
- Keep direct download as the contingency, but do not make the launch plan depend on it unless you choose to override the App Store constraint.

### Plume

Working line: A breathing instrument, not a wellness feed.

Plume is a precise breathwork timer with visual, haptic, and audio guidance. It should feel like a tool for changing state, not a content app. The library already spans coherent breathing, box breathing, 4-7-8, physiological sighs, humming, alternate nostril patterns, and more intense routines with safety notes.

Primary audience:

- People who already search for "box breathing", "breathing timer", "4-7-8", and "coherent breathing".
- Athletes, founders, and knowledge workers who want a fast reset.
- Breathwork users who prefer a clean timer over subscriptions and guided content.

Proof points to show:

- Routine library.
- Large legible session timer.
- Guidance mode selection.
- Haptic/audio cue settings.
- Safety-aware routine notes.

Submission line:

- Avoid medical claims.
- Say "breathing timer", "focus", "calm", and "wind down".
- Do not claim treatment for anxiety, asthma, insomnia, PTSD, or blood pressure.

### FM Deepener

Working line: Read your Football Manager save like a database.

FM Deepener is a read-only FM26 save explorer and storytelling layer. The current local evidence supports a product claim around confidence-tiered decode, not perfect full semantics. The launch should make that honesty a feature: every output should show source, confidence, and blockers.

Primary audience:

- Football Manager players with long saves.
- FM content creators.
- Tactics and recruitment obsessives.
- Technical users who want SQLite, CLI, exports, and dashboards.

Proof points to show:

- `fmdecode world any_career.fm`.
- Player lookup and player search.
- Club, squad, fixture, transfer, and competition tables.
- Coverage dashboard.
- Sample generated reports.
- Explicit confidence and provenance labels.

Legal and brand line:

- Use an unofficial-tool disclaimer on every FM Deepener page.
- Avoid using "Football Manager" as the product name. Use "FM26 save explorer" in descriptive copy.
- State that Sports Interactive, SEGA, and Football Manager trademarks belong to their owners.

## Launch architecture

### Owned

- Product pages on Turf Terrace for Pith and Plume.
- A standalone FM Deepener site.
- Segmented email list: `pith`, `plume`, `fm-deepener`.
- Changelog pages.
- Demo videos and screenshots.
- Docs for privacy, data access, and support.

### Rented

- App Store product pages for Pith and Plume.
- TestFlight for Pith and Plume betas.
- X launch threads.
- Reddit, with careful community-specific posts.
- Product Hunt only after each product has a polished video and working page.
- GitHub Releases or PyPI for FM Deepener if the beta is developer-facing.

### Borrowed

- Pith: GTD, OmniFocus, Mac productivity, and quantified-self creators.
- Plume: indie iOS, breathwork, focus, sport performance, and recovery creators.
- FM Deepener: FM YouTubers, tactics blogs, FM Scout-style communities, and technical FM Discords.

## Recommended services

| Need | Recommended service | Use for | Notes |
| --- | --- | --- | --- |
| App submission | App Store Connect and TestFlight | Pith and Plume | Required path for store pages, TestFlight, phased releases, product page tests, and custom product pages. |
| App screenshots and listing assets | AppLaunchFlow | Pith and Plume | Best default for store screenshots, promo videos, ASO copy, mockups, localization, and launch workspace in one tool. |
| Screenshot fallback | Launch Shots or AppScreens | Pith and Plume | Use if you want a simpler or cheaper screenshot generator before committing to a full launch workspace. |
| App preview video | Remotion or HyperFrames | Pith, Plume, FM Deepener clips | Use for repeatable motion templates from real UI captures. Use generated footage only for social ads, not App Store previews. |
| App analytics | TelemetryDeck | Pith and Plume | Good fit for privacy-focused Apple-platform analytics. Track product events, not personal content. |
| Crash reporting | Sentry Cocoa | Pith and Plume | Use Swift Package Manager. Track crashes and fatal workflow errors before launch. |
| Payments/IAP | RevenueCat | Pith and Plume | Use only if you ship subscriptions or cross-platform entitlements. Skip it for a simple paid-upfront v1. |
| ASO and review monitoring | Appfigures | Pith and Plume | Start here for keyword tracking, competitor checks, review monitoring, and App Store metrics. Upgrade to App Radar or AppTweak only after organic signal. |
| Email list | Buttondown | All products | Best lightweight default for a founder-led launch list and product updates. |
| Lifecycle email | Loops | All products | Use instead of Buttondown if you want onboarding sequences, waitlist tags, and transactional/product emails in one place. |
| Intake forms | Tally | Betas and creator outreach | Use for Pith beta screening, Plume routine requests, and FM Deepener save/tester intake. |
| FM Deepener site | Cloudflare Pages | FM Deepener | Good default for a fast static site, docs, demos, and downloads. |
| FM Deepener analytics | Plausible | FM Deepener | Privacy-friendly web analytics without cookie banners in many cases. |
| FM Deepener downloads | GitHub Releases, then PyPI | FM Deepener | Start with GitHub Releases for signed binaries and release notes. Add PyPI when the CLI packaging stabilizes. |
| FM Deepener payments | Lemon Squeezy | FM Deepener | Defer until there is beta demand and support load proof. Useful for merchant-of-record sales and license keys. |

## Services to defer

Do not buy a full ASO suite before the first release. Appfigures is enough for launch.

Do not add RevenueCat unless there is a real IAP/subscription plan. It adds moving parts you do not need for paid-upfront apps.

Do not make AI-generated lifestyle videos the App Store preview. Apple expects app previews to show the app experience. Use real capture, then use Remotion or HyperFrames for polish and pacing.

Do not charge for FM Deepener before the install path, support burden, and trademark posture are stable. A free private beta plus optional paid early access is safer than a hard paid launch.

## Pith launch plan

### Gate 0: App Store viability

Goal: prove whether Pith can pass as a real Mac App Store app without losing its core value.

Tasks:

- Build a signed sandboxed Mac target.
- Test OmniFocus Apple Events from that signed app.
- Test Obsidian vault access and file bookmarks.
- Test microphone, speech, local STT, hosted model settings, and Keychain storage in the App Store-like build.
- Document the exact App Review story: what data Pith reads, what it writes, what requires user consent, and how the commit gate works.

Pass condition:

- The signed build can complete a real review loop and stage or commit OmniFocus changes with user consent.

Fallback condition:

- If App Sandbox blocks automation, define the App Store edition as a read/review/stage/export app and keep full automation for direct download.

### Prelaunch

- Create App Store Connect app record under `Pith`.
- Write short name, subtitle, keywords, privacy nutrition labels, support URL, marketing URL, and review notes.
- Prepare one 15-30 second macOS landscape app preview from real UI capture.
- Prepare screenshots:
  - Start weekly review.
  - Talk through a project.
  - See the core issue.
  - Review staged changes.
  - Commit with consent.
- Recruit 10-20 beta users from OmniFocus/GTD/Mac productivity circles.
- Create a Tally beta form with questions on OmniFocus use, GTD familiarity, and review frequency.

### Launch

- Launch first to the beta list, not the whole internet.
- Ask for one concrete artifact from each tester: a completed review, a point of confusion, and a trust concern.
- Submit to App Review only after the sandbox gate and beta trust loop pass.
- Use Product Hunt later, only after a public product page, app preview, and at least three user quotes.

### Metrics

- Review started.
- Review completed.
- Staged operations per review.
- Commit rate.
- Rejected or edited staged operations.
- Time to first useful clarification.
- Crash-free sessions.
- Support issues about trust, permissions, or unexpected writes.

## Plume launch plan

### Prelaunch

- Confirm the actual native iOS target. The repo I found is a React/Vite app at `/Users/jamesheffernan/Breathe Clock`; App Store submission needs the native target or wrapper path made explicit.
- Create App Store Connect app record under `Plume`.
- Choose the v1 routine set. Keep intense routines behind clear safety notes.
- Add onboarding that asks for cue preferences, not health data.
- Add TelemetryDeck and Sentry before TestFlight.
- Create a Tally beta form for 30-50 testers.

### Store assets

App preview:

- One 15-30 second portrait preview.
- Show routine choice, the breathing clock, cue settings, and session completion.
- Use real app UI only.

Screenshots:

- Routine library.
- Coherent breathing session.
- Box breathing session.
- Cue controls.
- Safety-aware routine notes.
- Completion or streak screen if it exists.

ASO seed terms:

- breathing timer
- box breathing
- breathwork
- coherent breathing
- 4-7-8 breathing
- calm breathing
- focus breathing
- sleep breathing

### Launch

- Submit Plume first.
- Use a soft App Store release to the waitlist and TestFlight users.
- Run App Store product page optimization after traffic exists. Test screenshots and subtitle, not the core name.
- Post one X thread that shows the timer and exact routines.
- Post in relevant communities only with a practical angle: "I built a precise breathing timer with haptics and no feed."

### Metrics

- Install to first session.
- Session completion rate.
- Repeat session rate.
- Routine distribution.
- D1 and D7 retention.
- Safety note views for intense routines.
- Crash-free sessions.

## FM Deepener launch plan

### Site

Use a standalone site. Recommended path:

- `fmdeepener.com` if available, or
- `deepener.turfterrace.com` if you want brand continuity without naming risk.

Site sections:

- Hero: "Read your FM26 save like a database."
- Demo: upload-free walkthrough using a sample save output.
- Product: CLI, SQLite, save explorer, player search, reports.
- Confidence: how source, confidence, and blockers work.
- Docs: install, decode, query, export, troubleshoot.
- Legal: unofficial fan/developer tool disclaimer.
- Waitlist/beta: email plus optional save-tester intake.

### Beta package

Ship a read-only beta first.

Minimum beta:

- `fmdecode world`.
- Player lookup.
- Player search.
- Club/squad explorer.
- Coverage dashboard.
- Export to SQLite or `.fmdb`.
- Sample reports.
- Provenance labels.
- Clear unsupported-state messages.

Out of scope for public beta:

- Write-back.
- Live memory attach.
- Claims of perfect semantic coverage.
- Anything that asks users to disable protections or attach to the running game.

### Launch

- Start with a private beta from FM-heavy users and creators.
- Publish a sample save report and a short install video.
- Launch the site and GitHub release together.
- Post to X with screenshots of a real save explorer.
- Approach creators with one concrete hook: "send me one old save; I will return a club dossier and player-search dashboard."
- Post to Reddit only after the tool has docs, a disclaimer, and a support path.

### Metrics

- Site visit to email signup.
- Download to successful decode.
- Decode time and failure modes.
- First query run.
- Coverage dashboard views.
- Support issues per active tester.
- Creator replies and published demos.

## Eight-week launch sequence

### Week 0: Foundation

- Decide email stack: Buttondown for simple lists, Loops for lifecycle email.
- Create segmented waitlists for Pith, Plume, and FM Deepener.
- Set up TelemetryDeck and Sentry for Pith and Plume.
- Set up Cloudflare Pages and Plausible for FM Deepener.
- Start Pith App Store viability spike.
- Confirm Plume native submission path.

### Week 1: Assets and beta gates

- Record raw UI captures for Plume.
- Draft Plume App Store metadata.
- Create Pith App Store metadata only if the viability spike looks promising.
- Build FM Deepener landing page skeleton and docs outline.
- Create AppLaunchFlow workspace for Pith and Plume.

### Week 2: Plume TestFlight, Pith decision, FM demo

- Open Plume TestFlight to 30-50 testers.
- Decide Pith path: full App Store, App Store-safe edition, or direct-download fallback.
- Create FM Deepener sample output and screenshots.
- Start creator shortlists.

### Week 3: Plume submission, Pith beta, FM private beta

- Submit Plume to App Review.
- If Pith passes the gate, open a small TestFlight/private Mac beta.
- If Pith fails the gate, rewrite the launch around the chosen edition.
- Open FM Deepener private beta to 5-10 technical users.

### Week 4: Plume public launch

- Release Plume.
- Send waitlist email.
- Post launch thread with app preview and screenshots.
- Ask beta users for App Store reviews after successful sessions.
- Start product page optimization only after there is traffic.

### Weeks 5-6: Pith focused launch

- Launch Pith to the GTD/OmniFocus beta list first.
- Publish the trust story: staged changes, commit gate, local voice, provider choice.
- Submit to App Review once the real beta loop proves permission and trust.
- Prepare Product Hunt only if public user proof exists.

### Weeks 7-8: FM Deepener site launch

- Publish the FM Deepener site.
- Publish GitHub release or beta installer.
- Send creator outreach.
- Publish one technical post on confidence-tiered save decoding.
- Run Reddit/community launch after docs and support are live.

## Channel tactics

### Pith

- X: short videos of the review loop and staged changes.
- Reddit: GTD and OmniFocus communities, only after App Store path is settled.
- Creator outreach: productivity operators who can show one real weekly review.
- Product Hunt: later, with proof and a polished app preview.

### Plume

- X and short-form video: show the breathing clock, not abstract wellness copy.
- App Store search: optimize for breathing timer keywords.
- Reddit: practical use cases such as box breathing or wind-down timers.
- Creator outreach: indie iOS, focus, recovery, and breathwork creators.

### FM Deepener

- X: screenshots of player search, squad views, and save reports.
- GitHub: release notes, issues, install docs.
- FM creators: bespoke save reports.
- FM forums and Reddit: wait until the disclaimer, docs, and support route are ready.

## Pricing hypotheses

### Pith

Best starting point: paid upfront or subscription with a generous trial.

Reason: Pith has a high-value professional workflow and likely a smaller market. A free app would attract the wrong support load. If subscription, use RevenueCat. If paid upfront, keep the stack simpler.

### Plume

Best starting point: free download with a paid unlock, or low paid upfront.

Reason: breathing timers sit in a crowded category. Free download lowers friction. Keep v1 simple: core routines free, advanced routines and customization paid.

### FM Deepener

Best starting point: free private beta, then paid early access if support load is manageable.

Reason: users need to trust the decoder before paying. Lemon Squeezy becomes useful once license keys and paid support make sense.

## Asset checklist

### Pith

- App icon and mark from the Pith identity direction.
- Mac App Store screenshots.
- 15-30 second app preview.
- Privacy page.
- Support page.
- App Review notes explaining OmniFocus, Obsidian, microphone, speech, model provider, and commit gate.
- Beta onboarding email.

### Plume

- App icon.
- iPhone screenshots.
- 15-30 second app preview.
- Safety language for intense routines.
- Privacy page.
- Support page.
- ASO keyword set.
- Beta onboarding email.

### FM Deepener

- Site hero and docs.
- Sample save output.
- Install video.
- Demo GIFs.
- GitHub release notes.
- Unofficial-tool disclaimer.
- Privacy/support page.
- Creator outreach packet.

## Source links checked

- [Apple App Store product page guidance](https://developer.apple.com/app-store/product-page/)
- [Apple app preview specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/app-preview-specifications/)
- [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Apple Product Page Optimization](https://developer.apple.com/app-store/product-page-optimization/)
- [Apple Custom Product Pages](https://developer.apple.com/app-store/custom-product-pages/)
- [AppLaunchFlow](https://www.applaunchflow.com/)
- [Launch Shots](https://www.launchshots.com/)
- [AppScreens](https://appscreens.com/)
- [Remotion](https://www.remotion.dev/)
- [HyperFrames](https://github.com/heygen-com/hyperframes)
- [TelemetryDeck Swift analytics](https://telemetrydeck.com/platforms/swift/)
- [Sentry Cocoa](https://github.com/getsentry/sentry-cocoa)
- [RevenueCat](https://www.revenuecat.com/)
- [Appfigures](https://appfigures.com/)
- [Cloudflare Pages](https://pages.cloudflare.com/)
- [Plausible](https://plausible.io/)
- [Lemon Squeezy](https://www.lemonsqueezy.com/)
- [Product Hunt launch guide](https://www.producthunt.com/launch)
- [BetaList criteria](https://betalist.com/criteria)
- [Sports Interactive brand notice](https://www.sports-interactive.com/brand)

## Items to review

- [ ] Launch Plume before Pith and FM Deepener.
- [ ] Treat Pith App Store viability as a hard gate before spending on full launch assets.
- [ ] If Pith cannot pass as a full automation app, ship an App Store-safe edition and keep full automation outside the store.
- [ ] Use AppLaunchFlow as the primary App Store asset workspace.
- [ ] Use Buttondown for the first segmented waitlists unless lifecycle email becomes important enough to choose Loops.
- [ ] Use TelemetryDeck and Sentry for Pith and Plume before TestFlight.
- [ ] Start FM Deepener as a free private beta before paid early access.
- [ ] Put FM Deepener on a standalone domain if a clean domain is available.
- [ ] Keep FM Deepener read-only for public beta.
- [ ] Defer Product Hunt until each product has a real public page, video, and proof from users or testers.
