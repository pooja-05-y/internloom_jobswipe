# InternLoom JobSwipe

A Flutter prototype of **JobSwipe** — swipe right to apply, swipe left to skip.
Built for InternLoom Hackathon 2026, App Dev Track.

## Requirements

- Flutter **3.19+** (Dart **3.3+** — matches the `pubspec.yaml` SDK
  constraint). Check with `flutter --version`; if you're on an older
  version, run `flutter upgrade` first.
- An Android emulator (via Android Studio) or a physical Android device with
  USB debugging enabled.
- No backend, no API keys, no environment variables — everything is local,
  hardcoded mock data.

## Packages used

| Package | Version | Why |
|---|---|---|
| `provider` | ^6.1.2 | Global app state (profile, job stack, applied/skipped/saved) shared across all 5 screens |
| `intl` | ^0.19.0 | Date formatting on the Applied tab ("Applied Jul 18, 2026") |
| `cupertino_icons` | ^1.0.6 | Default Flutter template dependency (icon font) |

No other pub.dev packages. No network packages, no Firebase — matches the
"no backend, no network calls" constraint.

## How to run it

1. **Get the code onto your machine.** If you received this as a folder,
   just `cd` into it. If it's zipped, unzip first.

2. **⚠ Generate the Android platform files — do this before anything else.**
   This project currently only ships `lib/`, `pubspec.yaml`, and docs — no
   `android/` folder yet, because that folder is large, machine-specific
   boilerplate that Flutter itself generates. From inside the project
   folder (the one containing `pubspec.yaml`), run:
   ```bash
   flutter create .
   ```
   This scaffolds `android/` (and other platform folders) **in place**,
   without touching your existing `lib/`, `pubspec.yaml`, or docs — Flutter
   only fills in what's missing. You'll know it worked if an `android/`
   folder now exists next to `lib/`. Skipping this step is the single most
   likely reason `flutter run` would fail with "no android/ directory".

3. **Get Flutter working**, if it isn't already:
   ```bash
   flutter doctor
   ```
   Resolve anything marked with a red ✗ that's relevant to Android (Android
   toolchain, Android Studio, a connected device/emulator). You do **not**
   need the Chrome/web or desktop sections checked — this is Android-only.

4. **Get a device ready.**
   - Emulator: open Android Studio → Device Manager → start any Android
     device (API 26+), **or**
   - Physical device: enable Developer Options → USB debugging, plug in via
     USB, accept the RSA prompt on the phone.
   - Confirm Flutter sees it:
     ```bash
     flutter devices
     ```

5. **Install dependencies** from inside the project folder:
   ```bash
   flutter pub get
   ```

6. **Run it:**
   ```bash
   flutter run
   ```
   This installs a debug build on whatever device `flutter devices` shows
   (if more than one is connected, pass `-d <deviceId>`).

7. **Build a standalone debug APK** (for the submission / for judges to
   install without building from source):
   ```bash
   flutter build apk --debug
   ```
   The APK lands at `build/app/outputs/flutter-apk/app-debug.apk`. Copy that
   file into the submission folder / GitHub release.

## App flow to test

1. First launch → **Welcome screen** (just the app name + a Login button —
   this is a UI gate, not real authentication; there's no backend). Tap
   **Login**.
2. First time logging in → **Profile Setup**. Fill in every required field
   (Name, College, Branch, Year, CGPA 0–10, ≥1 skill). Name and College
   only accept letters. The **Start Swiping** button stays disabled until
   all required fields are valid.
3. **Job Stack** → drag the top card left/right, or use the ✕ / ✓ buttons.
   Tap (don't drag) the card to open **Job Detail**.
4. Swipe right on **J003**, **J006**, or **J011** → **Match** screen fires
   right after the card finishes flying off-screen.
5. Bottom nav → **My Activity** → Applied tab shows every job you swiped
   right on (plus 3 pre-seeded demo entries with Viewed/Shortlisted status).
   Withdraw one and confirm it's swipeable again on the Job Stack.
6. AppBar → person icon → **Edit Profile**, change your skills, save, and
   confirm you're dropped back where you were.
7. From **Edit Profile**, tap the logout icon → confirm → you're back on
   the Welcome screen. Logging in again drops you straight back into your
   existing Job Stack / My Activity (logout doesn't erase your data).

## Project structure

```
lib/
  main.dart                    # App entrypoint, ChangeNotifierProvider, AppRoot
  models/                      # Job, StudentProfile, AppliedJob + enums
  data/                        # kAllJobs (20 hardcoded listings), kAllSkills
  providers/app_state.dart     # Single source of truth — see Tricky Part 3
  widgets/
    swipeable_card.dart        # Drag physics + tap/swipe split — Tricky Parts 1 & 4
    job_card_visual.dart       # Shared card visual (top card + background cards)
    status_chip.dart           # Applied / Viewed / Shortlisted pill
  screens/
    welcome_screen.dart        # Login gate shown on every fresh launch
    profile_setup_screen.dart  # Screen 1 (+ Edit Profile + Logout)
    job_stack_screen.dart      # Screen 2 — Tricky Part 2 windowing lives here
    job_detail_screen.dart     # Screen 3
    my_activity_screen.dart    # Screen 4
    match_screen.dart          # Screen 5
    home_shell.dart            # Bottom nav shell (Job Stack + My Activity)
```

See `DESIGN_DECISIONS.md` for how each of the four "Tricky Parts" from the
problem statement was actually solved, and `AI_USAGE_LOG.md` for AI tool
usage disclosure.

APK:https://github.com/pooja-05-y/internloom_jobswipe/releases/download/v1.0/app-debug.apk
