# Blessed

## Buddy Salah starter pack

This repository now contains a structured starter implementation for **Buddy Salah**, an iOS-first prayer accountability app with private groups, interactive widgets, and backend scheduling scaffolding.

### Contents
- `docs/buddy-salah-spec.md` — consolidated product + technical specification.
- `ios/BuddySalah/` — SwiftUI app skeleton, shared models, API client, app state, and background sync helpers.
- `ios/BuddySalahWidget/` — WidgetKit and AppIntents starter code.
- `backend/firebase/` — Firestore security rules and Cloud Functions starter.
- `backend/supabase/` — PostgreSQL schema starter.

### Notes
- The iOS code is intentionally scaffold-level and designed to be moved into real Xcode targets.
- The backend code focuses on scheduling and notification flow shape rather than production-ready deployment details.
- Localization resources include English and Arabic starter strings.
