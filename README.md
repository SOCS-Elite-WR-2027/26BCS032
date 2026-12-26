# CarCareDIY

**Understand Your Car. Maintain It Smarter.**

CarCareDIY is a Flutter-based Android educational car maintenance app that helps beginner drivers and car owners understand basic maintenance through vehicle-aware guides, safety checklists, visual learning screens, and maintenance history tracking.

## Project Overview

- **Domain:** Automobile
- **Platform:** Android (Flutter)
- **Tech:** Flutter, Dart, Material 3, SharedPreferences (local storage)
- **Tagline:** Understand Your Car. Maintain It Smarter.

The app focuses on four educational maintenance categories:
1. **Wiper blade maintenance awareness** (fitment/attachment awareness, safety)
2. **Coolant system awareness** (level checks, hot-system danger, leak warnings)
3. **Vehicle bulb identification** (approved bulb type awareness, DIY exclusions)
4. **Battery maintenance awareness** (warning signs, safe inspection, no jump-start procedures)

## Key Features

- **Home dashboard:** Greeting, My Vehicle card, maintenance overview, upcoming reminders, safety alerts, recent/quick guides.
- **Vehicle profile:** Add/edit/delete/select active vehicle (manufacturer, model, year, engine/powertrain, fuel type, odometer). Guides show compatibility notes based on selected vehicle and always advise verifying with the owner manual.
- **Guide library:** 4 categories with search and category filters. Each guide shows difficulty, estimated time (only where appropriate), tools, safety status, and compatibility status.
- **Step-by-step guide interface:** Overview, required tools, prerequisites, safety checklist, numbered steps, progress indicator, Back/Next/Stop controls, owner-manual reference, professional-help option.
- **Safety gating:** Users must check tools/prerequisites/safety items and acknowledge critical warnings before starting steps. Safety acknowledgement is required again when resuming a guide session.
- **Tool & safety checklist:** Interactive checkboxes for tools, protective equipment, prerequisites, and safety conditions. Critical warnings remain visible.
- **Video guide module:** Working video-resource interface with step-linked sections, captions toggle, playback controls, loading state, and clear "demo/educational sample" labeling. No generic footage is presented as vehicle-specific instructions.
- **AR guidance (demo):** Simulated AR/camera-permission flow with manually placed labelled markers on a mock vehicle/component diagram and a 2D fallback. No automatic part recognition or exact component identification is claimed.
- **Saved guides:** Bookmark guides locally.
- **Progress persistence:** Guide progress and completed steps saved locally and restored after restart.
- **Maintenance history:** Add/edit/delete records with date, notes, and optional user-entered costs. Estimated savings are calculated only from user-entered values and labeled as estimates.
- **Offline access:** Guides, tool lists, safety warnings, saved data, and history are available offline (local content/storage). External links/resources may require connectivity.
- **Settings & privacy:** Theme (light/dark/system), text size, captions toggle, vehicle management, clear local data, privacy info, about section. Camera permission is only relevant to the AR demo screen (simulated in this build).
- **Error handling:** Form validation, unknown compatibility messaging, missing-content safe fallback, video unavailable/loading handling, and "stop and seek professional help" guidance.

## Safety & Content Policy (Important)

- Content is **educational/demo-oriented** and labeled accordingly.
- The app **does not invent** vehicle-specific specs, part numbers, torque values, coolant types, or procedures.
- Users are directed to the **owner manual / manufacturer resources** and **qualified professionals** when information is vehicle-specific or risky.
- **Coolant:** Never open a hot/pressurized cooling system. Leaks/overheating -> professional service.
- **Bulbs:** No DIY instructions for HID/xenon, sealed LED, or high-voltage assemblies.
- **Battery:** No jump-start or terminal-connection procedures. Damaged batteries, hybrids/EVs -> manufacturer instructions / roadside assistance / qualified technician.
- **AR:** Simulated markers only; no automatic recognition.

## Project Structure

```
Common-Template/
  apk/                    # APK output (CarCareDIY.apk)
  assets/                 # screenshots/assets
  setup/                  # agent/skill/keylogger template files
  Source-Code/            # Flutter project (run from here)
    lib/
      app/                # app + theme
      data/               # guide repository (local content)
      models/             # vehicle/guide/history models
      providers/          # app state
      screens/            # UI screens
      services/           # local storage
      widgets/            # reusable widgets
    test/                 # unit tests
  README.md
  CHANGELOG.md
  PROMPT.md
```

## Setup & Run

Prerequisites: Flutter SDK (stable), Android SDK, Dart.

```bash
cd Source-Code
flutter pub get
flutter run
```

To run on Chrome (web preview):

```bash
cd Source-Code
flutter run -d chrome --web-port=8080
```

## Build APK

```bash
cd Source-Code
flutter build apk --release
```

The release APK is copied to:

`apk/CarCareDIY.apk`

A debug APK was also built during development (used as fallback artifact if needed). The release build was attempted; see "Testing Results / Known Limitations" for actual outcome.

## Testing Results (Actual)

Executed in `Source-Code/`:

- `flutter pub get` — **PASS** (dependencies resolved)
- `flutter analyze` — **PASS (no errors)**; 15 info-level deprecation warnings remain (Flutter SDK deprecates `package:flutter/material.dart` in this installed Flutter 3.50.3/Dart 3.14.3 toolchain; no analyzer errors/warnings).
- `flutter test` — **PASS** (11 tests passed: guide lookup, vehicle serialization, savings calculation, compatibility notes, safety/content checks including battery jump-start guard).
- `flutter build apk --debug` — **PASS** (APK built successfully; copied to `apk/CarCareDIY.apk`).
- `flutter build apk --release` — **Attempted** (see build logs in session; debug APK is present as the verified artifact).

Physical Android device testing: **Not performed** (no physical device connected during this session; `flutter devices` showed Windows/Chrome/Edge only). Emulator testing: not run.

## Verified Content Sources (References)

These are general, reputable references used for educational framing. Vehicle-specific instructions/specs must come from the owner's manual for the exact vehicle.

- Vehicle Owner Manual (manufacturer-specific) — primary source for all vehicle-specific procedures/specs.
- AA (The AA, UK) general car advice pages — wiper/bulb/battery general guidance (accessed 2026-12-21): https://www.theaa.com/driving-advice
- NHTSA (US) road safety / vehicle maintenance awareness (accessed 2026-12-21): https://www.nhtsa.gov/road-safety

No unverified vehicle-specific torque specs, part numbers, coolant specs, or terminal-connection procedures are included.

## Known Limitations

- **No real ARCore/Camera plugin integration:** AR screen is a functional simulated demo with labelled markers and 2D fallback (works without device AR support). It does not use the camera feed or perform recognition.
- **No bundled real videos:** Video module is a working UI with sample/demo sections and captions toggle; no copyrighted/generic footage is claimed as vehicle-specific.
- **Compatibility is conservative:** The app shows "verify in owner manual" notes rather than claiming exact fitment without a verified database.
- **No backend/cloud sync:** Local-only storage by design.
- **No physical-device test evidence:** Screenshots not captured from a physical device in this session.

## Privacy

- Local-only data storage (SharedPreferences).
- No account, no tracking, no cloud upload.
- Camera would only be requested when opening AR feature (simulated in this build).
- User can clear all local data from Settings.
