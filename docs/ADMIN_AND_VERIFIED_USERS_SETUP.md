# Admin and verified-user setup

## 1. Apply the migration
In Supabase Dashboard → SQL Editor, run:
`supabase/migrations/20261103120000_admin_verified_users.sql`
(or apply it using your normal Supabase migration workflow).

This adds the `profiles.is_verified` flag and protects role/verification changes. The admin helper is `private.is_admin()`; do not expose or call an admin RPC from Flutter.

## 2. Create the dedicated administrator login
1. Choose a dedicated project/admin email address (not a shared password or hardcoded app credential).
2. Register that email through Hidden City or Supabase Authentication.
3. Confirm the email if email confirmation is enabled.
4. In Supabase SQL Editor, promote that exact account (replace the email):
```sql
update public.profiles p
set role = 'admin'
from auth.users u
where p.id = u.id
  and lower(u.email) = lower('ADMIN_EMAIL_HERE');
```
5. Verify:
```sql
select u.email, p.role, p.is_verified
from auth.users u join public.profiles p on p.id = u.id
where lower(u.email) = lower('ADMIN_EMAIL_HERE');
```
Never put the administrator password or Supabase service-role key in the Flutter app or Git repository.

## 3. Verify moderation
Sign in using the dedicated admin account. Open Profile → Administrator moderation. Pending posts should appear with approve/reject actions. Approval requires the administrator's separate pedestrian-access confirmation; database trigger and RLS remain the authorization boundary.

## 4. Mark a verified community member
Only an administrator should run this in Supabase SQL Editor (replace the email):
```sql
update public.profiles p
set is_verified = true
from auth.users u
where p.id = u.id
  and lower(u.email) = lower('MEMBER_EMAIL_HERE');
```
The verified badge is separate from admin privileges. Verified users are not automatically administrators.

## Notes
- The app does not create a privileged account automatically. Admin identity is provisioned out-of-band by a trusted project owner.
- Keep the admin email and password out of commits, screenshots, and shared documentation.
- Test with one ordinary account and one admin account. Ordinary users must not see the moderation entry or be able to approve posts.
