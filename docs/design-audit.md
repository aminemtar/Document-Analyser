# DocuMind AI — Design audit (premium feel, hero, motion, usability)

Date: 2026-12-24 · Scope: the `main` and `ads-only` branches of aminemtar/Document-Analyser as of the latest commit.
Method: code review of all screens and widgets plus computed contrast ratios. Nothing was measured on a device, so items about speed or feel are judgements to confirm on a phone.

## Status (updated 2026-12-24)
Done: A1 to A4 (contrast tokens, 12 px minimum), A6, F1 (hero decoration is direction-aware), D2 (hero uses the gradient token), C1 (page fade-through), C4 (count-up numbers and animated review ring), C7 (press feedback on cards and tiles).
Done in sprint 3: B1 state-aware Home hero, E1 built-in sample document (no quota used), C2 staged analysis progress.
Deferred: B2 Hero transitions. Documents open by switching tabs, not by pushing a route, and Flutter's Hero only works between routes. It needs the analysis to become a pushed screen first (planned with sprint 3).
Still open: everything else in the list.

## Scorecard

| Area | Score | One-line verdict |
|---|---|---|
| Visual language (premium feel) | 7.5 / 10 | Strong palette, cards and bars. Held back by ad-hoc type and spacing and a few hardcoded colours. |
| Hero use (Home hero, Hero transitions) | 5 / 10 | One static gradient hero. No Hero widgets, no state-aware hero. |
| Motion and animation | 5.5 / 10 | Great theme reveal and nav bar. Almost everything else appears instantly. |
| Loading, empty and error states | 5 / 10 | Spinners only, no skeletons or staged progress. Empty states are now good. |
| Usability and flow | 7 / 10 | Clear structure, quick add, search. Missing sample document and a first-run demo. |
| Accessibility | 5 / 10 | Several text colours fail contrast. Tiny text. Mostly no screen-reader labels on custom cards. |
| RTL and localisation | 8 / 10 | Directional layout is mostly right. A few left/right leftovers. |
| Ad design | 7 / 10 | Native ad and banners are labelled and styled. Banner costs vertical space. |

## What is already strong (keep)
- A coherent blue palette with a true dark theme, semantic colour tokens and one card system (border, soft shadow, icon chips).
- Signature moments: the circular theme reveal from the app-bar icon, the floating bottom bar with a sliding pill, the premium appearance selector.
- Inter bundled in the app, so text never jumps while a font loads.
- Consistent rounded geometry (radius 18–26) and gradient icon chips.
- Haptics on the main controls (5 places), reduced-motion respected in the nav bar, theme selector and theme reveal.

## Findings, most important first

Severity: **High** = visible to most users or blocks someone, **Medium** = noticeable polish gap, **Low** = refinement.

### A. Accessibility (fix before the closed test)

**A1. High — muted text fails contrast.** `muted` (#8792A8) is used for subtitles at 11–13 px. Measured ratios: 3.13:1 on white and 2.89:1 on the page background. The standard asks for 4.5:1 for text this size.
Fix: change light `muted` to **#66718A** (4.89:1 on white, 4.52:1 on the page background). The dark value #8F9AB5 already passes (5.75:1).

**A2. High — status colours as text fail contrast.** Success green on its soft background is 3.4:1, warning amber on its soft background 3.05:1, danger red on white 4.02:1. These are the "Analyzed", "High risk" and "Today" pills.
Fix (light theme): success **#0F7A58** (4.84:1), warning **#8F5F0F** (5.07:1), danger **#C23B48** (5.23:1). Keep the current brighter values for icons and fills.

**A3. Medium — file-type colours as 10 px labels.** PDF red is 3.41:1 and teal 3.09:1 on white. The label under each file badge is 10 px.
Fix: darken only the label text (about 20% darker than the badge icon) and raise the label to 11 px.

**A4. Medium — text below 12 px.** Ten places use 10–11 px. Fix: set a 12 px minimum for anything the user must read. Keep 10–11 px only for decorative counters.

**A5. Medium — custom tappable cards lack screen-reader labels.** Cards built with InkWell around several texts read as separate fragments. Fix: wrap each card in `Semantics(button: true, label: "<title>, <status>, <date>")` and exclude the inner texts.

**A6. Low — hero subtitle on the gradient.** #DCE6FF on the mid-blue is 4.31:1. Use white at 90% opacity (about 5.0:1).

### B. Hero and "hero" transitions

**B1. High — the Home hero is the same for everyone.** It always shows "Make sense of every document" with an upload button, whether the user has zero documents or fifty. The best screen real estate does not react to the user.
Fix: a state-aware hero with three modes:
1. First run (no documents): "Try it with a sample" (loads a built-in sample contract and runs a pre-saved analysis, no ad and no quota used) plus "Upload yours".
2. Has a deadline coming up: "Rent renewal in 6 days" with the document name and an Open button (this is the product's strongest value and it is currently buried in a card lower down).
3. Otherwise: "Continue with <last document>" plus the Upload button.

**B2. High — no `Hero` transitions anywhere.** Opening a document from a list jumps to a new view with no visual link.
Fix: give the document badge in `DocumentTile` a `Hero(tag: 'doc-<path>')` and use the same badge in the analysis header. Cheap and very premium. Keep tags unique, since the list contains duplicates on Home and Library.

**B3. Medium — hero is static and uses raw colours.** The gradient is hardcoded in `home_page.dart` instead of `AppColors.heroGradient`, and the 150 px sparkle icon is fixed to the right (`Positioned(right: …)`), so in Arabic it stays on the wrong side.
Fix: use the token, use `PositionedDirectional`, and add a slow 12-second drift to the gradient or sparkle (stop when the page is off screen or reduce-motion is on).

**B4. Medium — page headers lack a hero moment.** Analysis, Library and Profile open with plain titles. Fix: the analysis result should open with a compact hero showing the document badge (Hero-linked), the review level ring and the top 2 facts (next date, amount).

### C. Motion and animation

Current inventory: nav-bar pill, theme reveal, toggle icon rotation, onboarding dots, analysis tab pill, theme selector. Everything else is instant.

**C1. High — tab and page changes are instant cuts.** Switching tabs swaps the page with no transition. Fix: a 180 ms fade-through (fade out 90 ms, fade in 90 ms, 8 px upward slide) wrapped around the page. Keep it GPU-cheap (opacity plus translate only).

**C2. High — the analysis wait is a spinner inside a button.** The longest wait in the app has the weakest feedback. Fix: staged progress, e.g. "Reading your document…" → "Finding key details…" → "Checking risks…" → "Finding dates…". Each stage fades in and the active one pulses. Even if the stages are cosmetic, the wait feels shorter and shows the product's value. Use real progress where the code has it (streaming).

**C3. Medium — no skeleton loading.** Seven spinners, zero skeletons. Fix: shimmer placeholder cards for the analysis tabs and the Assistant answer.

**C4. Medium — numbers and rings do not animate.** The review ring (a `CircularProgressIndicator`) and the stat counters appear fully drawn. Fix: `TweenAnimationBuilder` from 0 to the value over 700 ms (ease-out), count-up on stat cards when first shown. Run once per screen visit.

**C5. Medium — results appear all at once.** Fix: staggered entrance for the first 6 result cards (30 ms offset, 220 ms each, 12 px rise). Only on first display of an analysis, never on scroll.

**C6. Medium — Assistant has no typing or arrival motion.** A thin `LinearProgressIndicator` is the only signal. Fix: three-dot typing indicator in an assistant-styled bubble, and a 160 ms fade-and-rise for each new message. Streaming text already helps.

**C7. Medium — no button press feedback beyond ripple.** Fix: scale to 0.97 on press for primary buttons and cards (80 ms down, 160 ms back).

**C8. Low — no success moment.** After an analysis completes or a rewarded ad earns something, nothing celebrates. Fix: a light haptic plus a 600 ms check-mark draw on the result header; keep it small and never block input.

**C9. Low — list changes are abrupt.** Delete and add animate poorly. Fix: `AnimatedList` or `SliverAnimatedList` for the Library (insert slide-in, remove collapse), keeping the swipe-to-delete and undo.

Motion guidelines to adopt (add as tokens): durations 90 / 160 / 240 / 400 / 700 ms, curves `easeOutCubic` for entrances, `easeInCubic` for exits, `easeOutBack` only for small icons. Everything honours `MediaQuery.disableAnimations`.

### D. Premium visual polish

**D1. Medium — no type scale.** Font sizes in use: 10, 10.5, 11, 11.5, 12, 12.5, 13, 14, 14.5, 15, 16, 16.5, 17, 19, 21, 25, 26, 28, 30. Fix: define six styles (caption 12, body 14, bodyStrong 14/700, title 16/800, headline 22/800, display 28/800) as tokens and use them everywhere. This single change makes the app feel designed.

**D2. Medium — raw colours and ad-hoc spacing.** 23 raw `Color(0x…)` values outside the theme file and many odd spacings (9, 11, 13, 19, 23). Fix: move the colours into tokens and snap spacing to a 4 px grid (4, 8, 12, 16, 20, 24).

**D3. Medium — dark mode depth.** Cards are separated by borders only. Fix: keep the new top highlight, and add one more elevation step (surface raised) for sheets, dialogs and the bottom bar.

**D4. Low — iconography mix.** Outlined, rounded and sharp icons are mixed (`Icons.auto_awesome` next to `auto_awesome_rounded`). Fix: rounded set everywhere.

**D5. Low — illustration.** Onboarding uses the same gradient square with a different glyph on each slide. Fix: simple layered illustrations (document, calendar, shield) with a small parallax as the page swipes.

### E. Usability and flow

**E1. High — no instant value for new users.** A first-time user must find a file and wait for an analysis (and spend one of three free analyses) before seeing what the app does. Fix: the sample document in B1.

**E2. Medium — the Add flow.** The Add sheet is good. Add a recent-files shortcut (last 3 imported) and a clear "Scan with camera" tile at the top for paper documents.

**E3. Medium — notification priming.** Reminders are the strongest retention feature, but permission is requested without context. Fix: ask after the first analysis that has dates: "We found 2 dates. Remind me the day before?" with a button.

**E4. Medium — result actions.** Share exists, but the result header lacks a quick row: Share, Ask about this, Add dates to calendar. Fix: a sticky action row under the header.

**E5. Low — Library.** Add sort (recent, name, risk) and a filter chip row (All, Analyzed, High risk, Has dates). Search already exists.

**E6. Low — Profile.** Group rows into cards by section (Preferences, Data, About) with section headers, and add a Privacy Policy and Terms link row (required by the stores).

### F. RTL and localisation

**F1. Medium — left/right leftovers.** Home hero uses `Positioned(right:)`. Fix with `PositionedDirectional`. Search for `Alignment.centerLeft/Right`, `EdgeInsets.only(left/right)` and `Positioned(left/right)` and convert.

**F2. Low — numbers in Arabic.** Counters and dates use Western digits in Arabic. Decide on a policy (Western digits are common in North Africa) and apply it consistently.

**F3. Low — long French strings.** French is about 20% longer. The single-line tiles and pills truncate with ellipsis; check `Flexible` use on every pill and button on a 360 px screen.

### G. Ad design

**G1. Medium — the banner permanently costs about 50–60 px on Home and Library.** Fix: keep it, but add 8 px spacing above the nav bar and give the banner a rounded container so it does not look like a strip glued to the bar.
**G2. Medium — interstitial timing.** Already gentle (after the third analysis, 4 min apart, 3 a day). Add a one-line pre-roll ("Result ready · ad starts in 1 s")? Not recommended: it adds friction. Keep the current approach.
**G3. Low — rewarded offers.** Make the "No ads for 24 h" option visible from Profile too, with the remaining time as a live countdown chip.

## Roadmap

| Sprint | Work | Effort | Impact |
|---|---|---|---|
| 1 (2 days) | A1–A4 contrast and text-size fixes, F1, D2 token cleanup | 1–2 days | Accessibility pass, fewer reviews mentioning small text |
| 2 (3 days) | B2 Hero transitions, C1 page transition, C4 counters and ring, C7 press feedback | 3 days | Biggest "premium" jump per hour |
| 3 (4 days) | B1 state-aware hero with sample document, E1, C2 staged progress | 4 days | Better first impression and conversion |
| 4 (3 days) | C3 skeletons, C5 staggered results, C6 chat typing and arrival | 3 days | Perceived speed |
| 5 (3 days) | D1 type scale, A5 semantics, E3 notification priming, E4 result actions | 3 days | Consistency and retention |
| Later | C9 animated list, E5 library filters, D5 onboarding illustrations | 3–4 days | Polish |

## Guardrails while implementing
- Test every new animation with reduce-motion on, in dark mode, in Arabic and on a mid-range phone in profile mode.
- Keep the animation budget: no more than one full-screen animation at a time, and nothing that rebuilds the whole tree.
- Prefer transform and opacity animations. Avoid animating layout size, blur and shadows.

## Open questions for you
1. Should the sample document run offline from a saved analysis (instant, no AI call) or call the AI live? Offline is recommended.
2. Do you want Western or Eastern Arabic digits in the Arabic interface?
3. Which sprint should start first? Sprint 1 and 2 together are the best value.
