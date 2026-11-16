-- Usernames are unique regardless of letter casing.
-- NULL usernames remain allowed for accounts that need to choose one later.

create unique index if not exists profiles_username_lower_unique
  on public.profiles (lower(username))
  where username is not null;
