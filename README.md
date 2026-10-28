# Hidden City

**Your City like you've never seen it before**

Hidden City is a Flutter application for discovering local hidden gems and recent community-submitted places.

## Current stack
- Flutter and Dart
- Supabase: PostgreSQL, Auth, Storage and Row Level Security
- OpenStreetMap using `flutter_map`
- Geolocation using `geolocator`
- Git and GitHub

## Canonical Flutter project

The single maintained Flutter project is located at:

```text
Hidden city/hidden_city/
```

Open that folder in VS Code, or run commands from it:

```powershell
cd "Hidden city/hidden_city"
flutter pub get
flutter analyze
flutter test
```

To run with the Supabase project settings, provide the project URL and publishable key at launch:

```powershell
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Use only the public/publishable key in the client app. Never put a Supabase service-role key, database password, or other secret in Flutter code or Git.

## Database

The shared Supabase schema is maintained at [`schema.sql`](schema.sql). Versioned database migrations are in [`supabase/migrations/`](supabase/migrations/).

Apply new migrations in order and verify database policies in the Supabase project before releasing.

## Git workflow

See [`BRANCHING_STRATEGY.md`](BRANCHING_STRATEGY.md). Work on feature branches, open pull requests, and merge into `main` only after review and checks.

## Current app scope

- Email/password registration and login through Supabase Auth
- OpenStreetMap centred on Durban, KwaZulu-Natal, by default
- Current-location control
- Approved discovery retrieval from Supabase
- Discovery search and category filtering
- Application logging and global error handling

Features that are not implemented in the current code should be treated as planned work, not as available functionality.
