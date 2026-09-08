# Hidden City - Shared GitHub Base

**Your City like you've never seen it before**

This repository is the shared baseline for the six-member Hidden City team.

## Stack
- Flutter + Dart
- Supabase: PostgreSQL, Auth, Storage and RLS
- OpenStreetMap + flutter_map
- Git + GitHub

## Structure
```text
hidden-city/
├── database/
│   └── schema.sql
├── docs/
│   └── BRANCHING_STRATEGY.md
├── README.md
├── .env.example
└── .gitignore
```

## Database
Run `database/schema.sql` in the Supabase SQL Editor.

It creates:
- profiles
- categories
- posts
- post_images
- interactions
- reports
- indexes
- authentication profile trigger
- RLS policies
- post image storage bucket
- approved discovery view

Do not commit service-role keys, passwords or real `.env` secrets.

## Core moderation flow
```text
Create Post -> pending -> Admin Review -> approved/rejected
                         |
                         +-> approved -> Map + Discovery Feed
```

## Team workflow
```text
main -> pull -> create feature branch -> work -> commit -> push
     -> Pull Request -> review -> merge -> main
```

Never push directly to `main`.
