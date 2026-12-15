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

## Safety, security and user verification

The proposed community rules and release checklist are in [`docs/COMMUNITY_SAFETY_AND_SECURITY_POLICY.md`](docs/COMMUNITY_SAFETY_AND_SECURITY_POLICY.md). The user-safety migrations add database-side verified-email enforcement for posting, account status protection, user reports and block records, and tighter interaction policies. Before launch, enable email confirmations in Supabase Auth, apply migrations in order, and test RLS with separate normal-user and administrator accounts. Email verification confirms control of an inbox only; it is not identity or age verification. The block table is currently a data/policy foundation: feed, search and any future messaging queries must explicitly enforce blocks before the user-facing blocking feature is considered complete.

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

## App screenshots
Screenshots of the current application are collected below.

### Local Feed


![Local Feed](docs/screenshots/feed.png)

### Discover / Map

![Map](docs/screenshots/map.png)
![Map Post](docs/screenshots/map-post.png)
![Discovery](docs/screenshots/discovery.png)
![Feed](docs/screenshots/feed.png)

### Create a post

![Create post](docs/screenshots/post%20creation.png)

### Discovery details

![Discovery details](docs/screenshots/post.png)
![Map Filters 1](docs/screenshots/discoverydetail1.png) ![Map filters 2](docs/screenshots/discoverydetail3.png)

### Profile / Authentication

![Login](docs/screenshots/login.png)
![Profile](docs/screenshots/profile.png)
![Posts](docs/screenshots/profile-post.png)

### Admin moderation (optional)

![Admin approval/rejection](docs/screenshots/admin-approval-rejection.png)

#### What still needs to be added in the future:
A forgot password feature
An admin dashboard
Improved quality-of-life features

