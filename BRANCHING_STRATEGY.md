# Hidden City GitHub Branching Strategy

## Purpose
`main` is the stable shared baseline. Every member pulls from it and works on
their own feature branch.

## Branch naming
Use:
```text
feature/auth
feature/map
feature/posts
feature/discovery-feed
feature/admin
feature/interactions
feature/database
feature/ui
fix/login-validation
fix/map-markers
```

## Standard workflow

### Start work
```bash
git checkout main
git pull origin main
git checkout -b feature/your-feature
```

### Save work
```bash
git add .
git commit -m "Add clear description of change"
git push -u origin feature/your-feature
```

### Merge
Open a Pull Request on GitHub:
- Base: `main`
- Compare: your feature branch
- Explain what changed
- Ask another member to review
- Test before merging

After merge, delete the feature branch if it is no longer needed.

## If main changed while you worked
```bash
git checkout main
git pull origin main
git checkout feature/your-feature
git merge main
```
Resolve conflicts, test, then push.

## Suggested six-member starting branches
| Member | Area | Branch |
|---|---|---|
| 1 | QA / integration | `feature/testing` |
| 2 | Flutter UI/UX | `feature/ui` |
| 3 | Map / location | `feature/map` |
| 4 | Supabase / database / GitHub | `feature/database` |
| 5 | Auth / admin / security | `feature/auth` |
| 6 | Feed / interactions | `feature/discovery-feed` |

## Database rule
`database/schema.sql` is the shared database baseline.

If the schema changes:
1. Discuss it with the team.
2. Update `schema.sql`.
3. Test in Supabase.
4. Commit on a feature branch.
5. Open a Pull Request.
6. Merge after review.

Do not make undocumented structural changes only in the Supabase dashboard.

## Golden rule
**Pull -> Branch -> Work -> Commit -> Push -> Pull Request -> Review -> Merge**
