# AI Usage Log

*(Edit this before submitting — it should describe what you actually did.
A starting draft is below so you're not writing it from scratch under
time pressure.)*

I used Claude (Anthropic) to scaffold the full app: the data models, the
`AppState` provider, all five screens, and the `SwipeableCard` drag-physics
widget, based on a detailed read of the problem statement's requirements
and its four "Tricky Parts." I used it across every screen, since the
biggest risk in a 4–5 hour build is running out of time before all five
are wired together and state-consistent — I prioritized getting a full,
correct skeleton first, then spent my own time on the parts that needed
device testing: verifying the swipe threshold and rotation felt physical
at 40% screen width, confirming taps vs. drags were correctly
disambiguated on a real device (not just the emulator), tuning the card
stack's scale/offset for the depth effect, and checking the Match screen
timing against the actual animation duration rather than trusting the
code in isolation. I also rewrote the empty-state and confirmation-copy
text by hand so it didn't read as generic AI filler.
