# Design Decisions

## State management

**Provider** (`ChangeNotifier` + `ChangeNotifierProvider`), via `lib/providers/app_state.dart`.
A single `AppState` instance is created once at the root (`main.dart`) and
every screen reads from and writes to that same instance — nothing is
duplicated into local `setState`. This was chosen over `setState`-only
because the problem statement explicitly requires all five screens to stay
in sync, and over Riverpod/BLoC because, for a five-screen hackathon scope
with one shared state object and no async data sources, `ChangeNotifier`
gives the same correctness guarantees with far less ceremony and is fast to
reason about under time pressure.

## Tricky Part 1 — Gesture vs Tap Conflict

Solved in `lib/widgets/swipeable_card.dart`. The card's `GestureDetector`
registers **only** `onPanStart` / `onPanUpdate` / `onPanEnd` — it never
registers `onTap`. Because there is only one recognizer family in play,
there is no gesture arena race to resolve. Every pointer gesture starts as
a pan; we track total displacement from the pan's start position, and on
`onPanEnd` we check that displacement against `_tapSlop` (8 logical
pixels). Below the slop, we treat it as a tap and call `widget.onTap()`
ourselves; above it, we run the swipe/snap-back logic. This is the "drag
threshold before locking into swipe mode" approach the problem statement
calls out as acceptable, implemented with a single deterministic
recognizer rather than two competing ones.

## Tricky Part 2 — Card Stack Rendering Performance

Solved in `lib/screens/job_stack_screen.dart`. `AppState.stackJobs` returns
the *full* list of remaining job ids mapped to `Job` objects, but the
screen only ever calls `.take(3)` on that list before building widgets —
so at most 3 `SwipeableCard`/`JobCardVisual` widgets exist in the tree at
any time, never all 20. When a card is swiped, `AppState.applyJob` /
`skipJob` removes its id from the underlying list and calls
`notifyListeners()`; the screen rebuilds, `.take(3)` naturally slices in
the next job, and that becomes the new top card. The two background cards
are rendered with `IgnorePointer` and cheap `Transform.scale` /
`Transform.translate`, so they cost layout/paint but never gesture
handling.

## Tricky Part 3 — State Consistency Across Screens

Solved by construction: because Job Stack, Job Detail, My Activity, and
Match all read from the *same* `AppState` instance via `Provider`
(`context.watch` / `Consumer` / `context.read`), there is no local copy of
job status anywhere to fall out of sync. `AppState` holds one list of
"remaining stack ids", one list of `AppliedJob` entries, one set of
skipped ids, and one set of saved ids — each job's status is derived from
which of those it currently belongs to, never duplicated. Applying to
J003 in the Job Stack removes it from the stack list and adds it to the
applied list in the same atomic method call (`applyJob`), followed by a
single `notifyListeners()` — so by the time My Activity's `Consumer`
rebuilds, both views already agree. Withdrawing reverses the same
transition in one method (`withdrawApplication`), so navigating back to
the Job Stack immediately shows the job swipeable again.

## Tricky Part 4 — Animation Sequencing

Solved in `lib/widgets/swipeable_card.dart`. The fly-off-screen animation
runs on a single `AnimationController`. A status listener registered once
in `initState` only fires the `onSwipedRight` / `onSwipedLeft` callback
when `status == AnimationStatus.completed` **and** a swipe was actually
in-flight (tracked via `_pendingDirection`, which is left `null` for
snap-back animations so they never accidentally trigger a callback). The
Job Stack / Job Detail screens only call `AppState.applyJob` — and
therefore only push `MatchScreen` — from inside that completion callback,
never from `onPanEnd` directly. This guarantees the card has fully
animated off-screen before the Match overlay is pushed, with no
`Future.delayed` timing guess involved.

## Bonus Challenges

All four bonus challenges from the problem statement are implemented.

- **Bonus A — Save for Later.** `AppState.toggleSaved` / `isSaved` /
  `savedJobs` back a bookmark toggle in *two* places: the Job Detail
  screen's AppBar, and now directly on the swipeable card itself
  (`_CardBookmarkButton` in `job_stack_screen.dart`). The on-card version is
  deliberately built as a `Positioned` **sibling** of `SwipeableCard` inside
  the same `Stack`, added *after* it so it paints on top — not routed
  through `JobCardVisual`'s `showSaveButton` param, which would nest the
  button *inside* `SwipeableCard`'s pan `GestureDetector` subtree and reopen
  the exact gesture-arena risk described in Tricky Part 1. Because the
  bookmark's `IconButton` sits in a separate branch of the widget tree with
  its own opaque hit-test region, a tap on it never reaches the pan
  recognizer beneath it — the two never compete in the same gesture arena.
  Saving never touches `_stackOrder`, so it can't affect swipe/undo/apply
  logic either.
- **Bonus B — Smart Filter.** The filter icon in the Job Stack AppBar
  (badged when a filter is active) opens `SmartFilterSheet`, which lets the
  student pick Work Mode chips, a stipend `RangeSlider`, and skill chips
  (reusing `kAllSkills`). "Apply Filters" commits the selections to
  `AppState` (`_filterWorkModes`, `_filterSkills`, `_filterStipendRange`) —
  see the scoring writeup below for what happens next. Filters persist
  across navigation and swipes until "Clear Filters" is tapped (from the
  sheet, or from the "Filters active" chip that appears under the job
  counter on the stack screen itself). No job is ever removed by a filter —
  only reordered.
- **Bonus C — Undo Last Swipe.** Unchanged from the original submission:
  `AppState.canUndo` / `undoLastSwipe`, wired to the Undo icon in the Job
  Stack AppBar (see the original write-up further down this document).
- **Bonus D — Profile Edit & Skill-Based Card Ordering.** Already had
  profile editing (the AppBar's Edit Profile icon, reusing
  `ProfileSetupScreen` in edit mode). What's new is that the Job Stack now
  reorders itself around the student's skills whenever the profile changes.

### Scoring logic (Bonus B + Bonus D)

Both bonuses are powered by one function, `AppState._matchScore(Job job)`,
computed fresh **every time `stackJobs` is read** (i.e. at render time, not
cached or computed once) so it always reflects the current profile and
filters:

1. **Skill fit (Bonus D):** if the student has a profile with at least one
   skill, `score += (skills the student has in common with the job's
   requiredSkills) / (job's total requiredSkills count) × 10`. Dividing by
   the job's own required-skill count means fit matters more than raw
   overlap — a job needing 2 skills that the student has both of scores as
   well as a job needing 5 that the student has all 5 of, rather than the
   5-skill job automatically "winning" on count alone.
2. **Work-mode filter match (Bonus B):** if any Work Mode chips are
   selected and this job's mode is one of them, `score += 6`.
3. **Skill filter match (Bonus B):** for each filter-selected skill this
   job also requires, `score += 4`.
4. **Stipend filter match (Bonus B):** if a stipend range is active *and*
   this job has a non-null `stipendAmount` inside that range, `score += 6`.
   Jobs without a disclosed numeric stipend (all of J021–J033, the
   real-sourced full-time/contract listings) simply never earn this term —
   they're not penalised, the term just doesn't apply.

`stackJobs` sorts the remaining job ids by this score, descending, with
ties broken by each job's original position in the underlying
`_stackOrder` list (an explicit index tiebreak, since Dart's `List.sort` is
not guaranteed stable — without it, jobs that all score 0, e.g. before a
profile or filter exists, could visibly reshuffle on every rebuild for no
reason). Crucially, this sort only changes **display order**: it operates
on a copy and never mutates `_stackOrder` itself, so `applyJob` / `skipJob`
/ `undoLastSwipe` (which all operate by job id, not list position) are
completely unaffected by scoring or filtering.

## ⚠️ Experimental Live Job Feed screen — reads this before submitting

`lib/screens/live_scrape_screen.dart` adds a **Live Job Feed** screen,
reachable only via one clearly-labeled orange icon in the Job Stack
AppBar. It was built at explicit request, purely to demonstrate real,
live web scraping mechanics in Flutter (loading a page in a real
`WebViewController`, waiting for it to render, pulling the rendered HTML
back out, and parsing it with the `html` package) — see
`lib/services/live_scraper_service.dart` for the extraction logic and
comments on why it targets `himalayas.app/jobs` (its `robots.txt` allows
crawling: `Allow: /`, `Disallow: /apply` only) and why it matches on
anchor href structure rather than CSS class names.

**This screen makes a real, live network call every time it's opened —
it directly breaks the problem statement's "no network calls" requirement
the moment a user taps "Fetch Live Jobs Now."** It's structurally isolated
from the rest of the app (nothing else imports from it, its results never
touch `AppState`/`kAllJobs`, and it's not part of any of the 5 required
screens or the 4 bonus challenges), but the network call itself happens
regardless of whether a judge ever opens that specific screen — the
capability ships inside the APK. **If strict "zero network calls"
compliance matters for grading, don't demo this screen, and consider
removing its AppBar icon (and the `webview_flutter`/`html`/`url_launcher`
dependencies it needs) before final submission.** It's kept in this build
because it was explicitly asked for as a learning exercise, not because
it belongs in the graded scope.

## Known trade-offs (given the time box)

- The 3 "pre-seeded" Applied entries with Viewed/Shortlisted status
  (`J002`, `J009`, `J017`) exist purely to demonstrate the status-chip UI on
  first launch, as the rubric explicitly asks for. They're treated as
  applications from before this session, so they're excluded from the live
  stack from the start — this is called out here so it's clear it's a
  deliberate choice, not an accidental removal of 3 jobs from the 20.
- A **Welcome/Login screen** was added in front of the five required
  screens (`lib/screens/welcome_screen.dart`), plus a Logout action inside
  Edit Profile. This isn't part of the problem statement — it's an extra
  session gate, not real authentication (no backend, no accounts). It's
  controlled by a sixth boolean on `AppState` (`isLoggedIn`) alongside
  `hasProfile`; logging out doesn't clear the profile or swipe progress, it
  only re-locks the app behind the Welcome screen. Called out here so it's
  clear this is additive, not a replacement for any of the five required
  screens.

## Implementation note — depth effect math (Tricky Part 2 follow-up)

The first pass at the card-stack depth effect had a bug worth documenting:
cards 2 and 3 were scaled down via `Transform.scale` *and* nudged upward
via `Transform.translate`, but the translate distance was smaller than
half the height lost to scaling. Since `Transform.scale` shrinks a widget
symmetrically toward its own center — including its top edge moving
*down* — an insufficient translate meant the smaller background cards
never actually escaped the footprint of the full-size top card, which
covers the entire container. The result was only one card ever being
visible, which defeats the "not just one card at a time" judging signal.
The fix keeps the scale step modest (`1 - index * 0.04`) and makes the
upward translate (`-18.0 * index`) large enough to reliably outrun the
scale-shrink, so both background cards visibly peek out above the top
card; `clipBehavior: Clip.none` on the parent `Stack` lets that sliver
paint outside the nominal card bounds instead of being clipped away.
