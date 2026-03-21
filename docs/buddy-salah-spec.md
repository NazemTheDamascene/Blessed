# Buddy Salah Specification

## Product summary
Buddy Salah is an iOS-first, privacy-centric app that helps trusted friends or small groups gently keep each other accountable for Salah. Users can mark prayers in-app or from interactive widgets. If a user remains unmarked near the prayer window end, their buddies receive a respectful reminder.

## MVP highlights
- Accurate prayer times with configurable method, madhhab, and high-latitude rules.
- Private groups with a per-user limit of 5 groups.
- Prayer marking for Fajr, Dhuhr, Asr, Maghrib, and Isha.
- Buddy alerts at `E - Δ`, with `Δ` configurable between 15 and 45 minutes.
- Resolved notifications when a user marks after an alert but before the prayer window closes.
- WidgetKit interactive widgets using AppIntents.
- English and Arabic localization with RTL support.

## Architecture
### Client
- Swift + SwiftUI on iOS 17+.
- MVVM-style state management.
- WidgetKit + AppIntents.
- BackgroundTasks and remote notifications.
- App Group storage for widget cache sharing.

### Backend options
#### Firebase
- Authentication via Sign in with Apple.
- Firestore for users, groups, statuses, tokens, and jobs.
- Cloud Functions for alert scheduling and fan-out pushes.

#### Supabase
- Apple OAuth for authentication.
- Postgres for relational data.
- Edge Functions or cron-based job processing.

## Data design summary
### Core entities
- `users`
- `groups`
- `group_members`
- `day_statuses`
- `device_tokens`
- `support_alert_jobs`

### Dedupe rule
Alert pushes should be deduplicated by `(userId, date, prayer, buddyId)` even if members overlap across multiple groups.

## iOS implementation notes
- The app computes or fetches daily prayer windows.
- The app caches widget data into an App Group JSON store.
- Widgets reload after background refresh or silent push updates.
- Interactive widget buttons call `MarkPrayerIntent`.

## Backend implementation notes
- The server should remain the scheduling source of truth due to iOS background limits.
- Daily alert jobs are created per user per prayer.
- When a prayer is marked after the alert threshold and before the end time, the server emits a resolved push.

## Acceptance targets
- Widget tap updates status within 2 seconds under normal connectivity.
- Buddy alerts fire within ±2 minutes of `E - Δ`.
- Arabic RTL rendering works across the app and widgets.
- Users cannot exceed 5 groups.
