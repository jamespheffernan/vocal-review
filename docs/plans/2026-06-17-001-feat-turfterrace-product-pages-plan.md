# Plan — turfterrace.com product pages (Vocal Review, Plume, Auto Improve Recorder)

**Goal:** Add three product pages to turfterrace.com + surface them on the home page (links + product mentions), in the existing pine-green studio design language.

## Decisions locked

- **All CTAs = waitlist via `mailto`.** No App Store, TestFlight, or download buttons (no Apple dev account yet). Button → `mailto:jimmy@turfterrace.com?subject=<Product>%20waitlist`. Zero backend; whole site stays static.
- **Status pills are all pre-launch** ("In development" / "Coming soon" / "Private beta").

## What exists now

- **Home page:** `~/GitHub/turfterrace-home/index.html` — single self-contained static file, inline CSS. Deployed to **Cloudflare Pages** via `wrangler pages deploy .`. **Not a git repo** (no `.git`).
- **Design language (reuse as-is):** Fraunces (display) + Hanken Grotesk (body); palette `--pitch #0b3d2e / --pitch-deep #06241b / --chalk #f4f1e6 / --line(gold) #d8b24a`; pitch-stripe + grain backdrop; `rise` load animation; square-ish 2px buttons (primary gold / ghost outline).
- **Current home content:** studio splash only (hero + "what we do" + contact). No products.

## The three products (locations confirmed)

| Product | Repo | Platform | Status pill | One-liner (draft — confirm in Phase 1) |
|---|---|---|---|---|
| **Vocal Review** | `~/GitHub/Vocal Review` | macOS (native SwiftUI) | In development | Voice-led GTD weekly review over OmniFocus + Obsidian |
| **Plume** | `~/GitHub/turfterrace-review/BreatheClock` (`PRODUCT_NAME=Plume`) | iOS 17+ (iPhone) | Coming soon | Haptic-guided breathwork / breathing clock |
| **Auto Improve Recorder** | `~/GitHub/auto-improve-recorder` | macOS menu bar + iOS | Private beta | Hotkey → record → transcribe → AI-clean → paste |

All three CTA: **Join the waitlist** → `mailto`.

---

## Phase 1 — Learn each product (before writing copy)

Per product, read in-repo sources of truth + capture visuals. Output: one-paragraph positioning + 3–4 feature bullets + 1 hero line per product.

- **Vocal Review:** `README.md`, `docs/plans/2026-06-04-feat-vocal-review-rebuild-ux-spec-plan.md`, `docs/design/`. Known: voice-led weekly review, swappable brain (OpenRouter/OpenAI), local Parakeet STT + Apple TTS.
- **Plume:** `docs/breathwork-expert-capsule.md`, `docs/content-revision-plan.md`, `docs/v-next-feedback.md`, `project.yml`, icon themes (Sage/Indigo/Plum/Ochre/Slate). Confirm tagline + what's distinct.
- **Auto Improve Recorder:** `README.md`, `BUILD_BRIEF.md`, `Design/`, `Docs/`. Known: global hotkey Hyper-R, multi-engine transcription (Whisper/Parakeet/Apple/OpenAI) + multi-provider cleanup.
- **Visuals:** recommend real screenshots — Plume + AIR-iOS via iOS Simulator (`xcrun simctl`), AIR-mac via built `.app` in `~/Downloads/AIR-macbook-20260611/`, Vocal Review via local build. Fast-follow fallback: tasteful CSS device mockups, swap real shots later.

---

## Phase 2 — Site architecture (recommended defaults)

- **URLs:** clean folders — `turfterrace.com/vocal-review/`, `/plume/`, `/auto-improve-recorder/` (each its own `index.html`).
- **Shared CSS:** extract design tokens + base styles into `/assets/site.css`; home + 3 product pages link it (kills 4× duplication).
- **Version control:** `git init` turfterrace-home so site changes are tracked.
- **Components:** hand-duplicated header/footer (static site, no build step) — keep it dumb.

---

## Phase 3 — Home page edits (`turfterrace-home/index.html`)

1. Add **`Products`** nav link (anchor to new section).
2. Insert a **Products section** between hero `main` and footer: section heading + 3 **product cards** (name in Fraunces, one-liner, platform + status pill, "View →"), each linking to its product page. Cards reuse `--line` accents + `rise` stagger.
3. Light hero/lede tweak so the splash names that we ship products (keep "ship quietly" voice).
4. Keep single-column 980px frame, grain backdrop, responsive collapse.

---

## Phase 4 — Product page template + per-product content

**Shared anatomy (all 3, same design language):**
1. Header — wordmark + nav (`← Turf Terrace`).
2. Hero — product name (Fraunces), tagline, **platform badge** (macOS / iOS / macOS + iOS), **status pill**, **"Join the waitlist"** primary CTA (mailto) + ghost CTA (`← back` / `What it does`).
3. Visual — screenshot / device mockup (Phase 1).
4. **What it does** — 3–4 feature cells.
5. **Under the hood** — short trust line (privacy, local-first, models) where true.
6. CTA band — repeat the waitlist mailto.
7. Footer (shared).

**Per-product content:**

- **Vocal Review** — badge `macOS`; pill `In development`; CTA `mailto:…?subject=Vocal Review waitlist`. Features: voice weekly review, OmniFocus + Obsidian grounding, swappable AI brain, local-first voice (Parakeet + Apple).
- **Plume** — badge `iOS`; pill `Coming soon`; CTA `…?subject=Plume waitlist`. Features: guided breathing patterns (down/up-regulation, coherence), haptic pacing (vibration optional), multiple icon themes, BOLT/CO2-style work. Use breathwork-capsule for credible copy.
- **Auto Improve Recorder** — badge `macOS · iOS`; pill `Private beta`; CTA `…?subject=Auto Improve Recorder waitlist`. Features: global hotkey capture, multi-engine transcription, multi-provider AI cleanup, paste-in-place, local/offline options.

---

## Phase 5 — Build, verify, deploy

1. Stage in `turfterrace-home/`: `assets/site.css`, `vocal-review/index.html`, `plume/index.html`, `auto-improve-recorder/index.html`, edited `index.html`.
2. Local preview; check links, mailto subjects, responsive, dark backdrop, animations.
3. Deploy: `cd ~/GitHub/turfterrace-home && wrangler pages deploy .` (confirm before deploying — outward-facing).
4. Verify live URLs + home links.

---

## Items to review

- [ ] URLs: clean folders `/vocal-review/` (recommended) vs flat `.html`
- [ ] Extract shared `/assets/site.css` (recommended) vs self-contained pages
- [ ] `git init` turfterrace-home for version control (recommended)
- [ ] Visuals: capture real screenshots now (recommended) vs CSS mockups now + real shots later
- [ ] Deploy: I run `wrangler pages deploy` (with confirm) vs just stage files for you
- [ ] Scope: build all three this pass vs Plume first as the template

## Resolved

- ~~Distribution/CTA per product~~ → **all waitlist via mailto**, no store/download.

## Open questions

1. **Plume public name** = "Plume" (matches `PRODUCT_NAME`), not "BreatheClock"? Confirm.
2. **Tone** — keep restrained studio voice, or more product-marketing punch on product pages?
