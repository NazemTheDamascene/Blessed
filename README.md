# Blessed

## Buddy Salah iPhone prototype

This repository now contains a **runnable Xcode iPhone app prototype** for **Buddy Salah**.

The prototype is designed for **local demo use only**:
- no Firebase required
- no Supabase required
- no login required
- no real backend required

It launches straight into a **Today** screen with mock prayer data, one mock group, and tappable prayer check circles.

## What was blocking the app before?
Previously, the repo only had scaffold Swift files and backend notes. It did **not** include the pieces needed to actually run in Xcode as an app:
- there was **no Xcode project**
- there was **no app entry point**
- the client still assumed a backend/API shape
- the widget files existed only as loose source files, not as a usable simulator-ready app setup

## What changed?
This milestone turns the repo into a local prototype that a non-technical person can run:
- added a real **`BuddySalah.xcodeproj`** project
- added **`BuddySalahApp.swift`** so the app launches correctly
- replaced backend-dependent behavior with a **mock local data store**
- kept the Buddy Salah concept: five prayers, prayer end times, marking complete, and buddy/group context
- kept English and Arabic localization files in place
- left backend docs/code in the repo for future work, but the app does **not** depend on them

## Exactly how to run it in Xcode

### 1) Open the correct file
Open this file in Xcode:

- **`BuddySalah.xcodeproj`**

### 2) Select the app target/scheme
At the top of Xcode, make sure the selected scheme is:

- **BuddySalah**

### 3) Choose the simulator
At the top of Xcode, choose this simulator if available:

- **iPhone 16**

If you do not see that exact option, choose any recent iPhone simulator such as:
- iPhone 15
- iPhone 15 Pro
- iPhone 16 Pro

### 4) Press the Run button
Press the **Run** button in Xcode.

That is the **triangle/play button** in the upper-left corner.

### 5) What you should see
The app should launch into a screen showing:
- a **group section** with mock buddy progress
- the **five prayers**: Fajr, Dhuhr, Asr, Maghrib, Isha
- mock **end times** for each prayer
- a **check circle** on each row

Tap a circle to mark a prayer complete.

## Demo behavior
The current prototype uses local mock/demo data:
- one sample group: **Family Circle**
- sample buddies: **You, Sara, Omar, Layla**
- prayer marks are stored locally using simple app storage
- tapping a prayer updates the UI immediately

## Widget status
Widget source files are still included in the repository for future work under `ios/BuddySalahWidget/`, but they are **not wired into the Xcode project for this prototype milestone**.

Why?
Because the priority for this milestone was a **clean, reliable app that runs locally in Simulator with no backend and no broken build references**. A proper widget target adds extra project wiring, entitlements, and extension configuration that is better added after the app prototype is confirmed working.

## Main project files
- `BuddySalah.xcodeproj` — open this in Xcode.
- `ios/BuddySalah/BuddySalahApp.swift` — app entry point.
- `ios/BuddySalah/TodayView.swift` — main Today screen.
- `ios/BuddySalah/MockDataStore.swift` — local mock storage.
- `ios/BuddySalah/AppState.swift` — observable app state.
- `ios/BuddySalah/Models.swift` — domain models.
- `ios/BuddySalah/PrayerTimeService.swift` — mock prayer times.

## Notes
- This is a **prototype**, not a production app.
- Backend and notification files remain in the repo as future implementation references.
- If you want, the next step can be wiring the widget into the Xcode project or polishing the UI.
