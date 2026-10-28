# Hidden City Flutter App

**Your City like you've never seen it before**

This is the canonical Flutter project for Hidden City. It provides a map-first way to discover local places and community-submitted hidden gems.

## Implemented foundation

- Email/password registration and login through Supabase Auth
- Supabase PostgreSQL integration for approved discoveries
- OpenStreetMap map powered by `flutter_map`
- Default map viewport centred on Durban, KwaZulu-Natal, South Africa
- Current-location lookup and a control to move the map to the user's location
- Search and category filtering for loaded discoveries
- Global error handling and development logging with sensitive-value redaction

The current code is an MVP foundation. Posting discoveries, image uploads, interactions, moderation screens, and other planned functionality must not be assumed to be implemented unless present in the source code.

## Requirements

- Flutter SDK compatible with the Dart constraint in `pubspec.yaml`
- A Supabase project with the repository's schema and migrations applied
- Android Studio/Android SDK or another supported Flutter target

## Install dependencies

Run commands from this directory:

```bash
flutter pub get
flutter analyze
flutter test
```

## Configure Supabase

Pass the project URL and publishable key at runtime:

```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

If these values are omitted, Supabase-backed functionality will not be available. Use only a public/publishable key in the app. Never include a service-role key, database password, or other secret in the repository.

## Location permissions

The app requests location access to find the device's current position. The map's initial view remains centred on Durban; users can move the map to their current location with the location control. If permission is denied, the map can still be explored manually.

## Project structure

- `lib/main.dart`: application entry point
- `lib/screens/`: authentication and map screens
- `lib/models/`: data models
- `lib/repositories/`: discovery data access
- `lib/services/`: Supabase, authentication, and logging services
- `lib/errors/`: global error handling
- `test/`: widget and service-level tests

## Database and security

The shared schema is at the repository root in `schema.sql`; versioned migrations are under `supabase/migrations/`. Confirm the deployed schema, Row Level Security policies, and Storage policies before testing with real accounts.

## Git workflow

Use feature branches and pull requests as described in the repository's `BRANCHING_STRATEGY.md`. Do not commit local secrets or generated build outputs.
