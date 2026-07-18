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

## Known trade-offs (given the time box)

- **Bonus A (Save for Later)** is implemented as a bookmark toggle on the
  **Job Detail** screen rather than directly on the swipeable card. Placing
  a tappable bookmark icon *inside* the same widget subtree as the pan
  `GestureDetector` reopens exactly the gesture-arena risk described in
  Tricky Part 1; rather than risk the core swipe mechanic (25 of the 100
  rubric marks) for partial bonus credit, saving is scoped to the screen
  where there's no competing gesture. The underlying `AppState.toggleSaved`
  API is already stack-safe (it never touches `_stackOrder`), so wiring a
  second entry point on the card itself later — via a `Positioned` sibling
  *outside* `SwipeableCard`'s `GestureDetector`, not nested inside it — is
  a small, isolated follow-up if time allows.
- **Bonus B (Smart Filter)** and **Bonus D (skill-based ordering)** were
  not attempted, to keep the mandatory five screens and both required
  tricky-part fixes solid inside the time box.
- The 3 "pre-seeded" Applied entries with Viewed/Shortlisted status
  (`J002`, `J009`, `J017`) exist purely to demonstrate the status-chip UI on
  first launch, as the rubric explicitly asks for. They're treated as
  applications from before this session, so they're excluded from the live
  stack from the start — this is called out here so it's clear it's a
  deliberate choice, not an accidental removal of 3 jobs from the 20.
