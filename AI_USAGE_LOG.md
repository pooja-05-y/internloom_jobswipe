# AI Usage Log

*(Edit this before submitting — it should describe what you actually did.
A starting draft is below so you're not writing it from scratch under
time pressure.)*

I used Claude (Anthropic) to scaffold the full app: the data models, the
`AppState` provider, all five screens, and the `SwipeableCard` drag-physics
widget, based on the problem statement's four "Tricky Parts." I also used
it for two features beyond the spec (a Welcome/Login gate and Logout), for
form validation on Profile Setup (letters-only Name/College, real-URL
checks on the link fields), and for all four bonus challenges (on-card
Save, Smart Filter, Undo, skill-based ordering), including the
match-scoring formula in DESIGN_DECISIONS.md. I tested every feature on my
own physical device, not just the emulator, and caught a real bug this
way: the card-stack depth effect initially showed only one card, because
the background cards' upward offset was smaller than the shrink caused by
scaling them down. I described the exact symptom and had it diagnosed and
fixed rather than accepting the first implementation as correct, verified
the debug APK installs and runs on a physical device before treating the
build as submission-ready, and rewrote empty-state and confirmation copy
by hand so it didn't read as generic AI filler.
