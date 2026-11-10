-- Hidden City user verification and safety controls.
-- Use the non-exposed admin helper rather than exposing a callable
-- private.is_admin() RPC to clients.
create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated, service_role;

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  );
$$;
revoke all on function private.is_admin() from public, anon;
grant execute on function private.is_admin() to authenticated, service_role;

-- Apply after the existing post-validation migrations.
-- Enable email confirmations in Supabase Auth settings as well.
-- Email confirmation means inbox control, not verified real-world identity.

create or replace function public.has_verified_email()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from auth.users u
    where u.id = (select auth.uid())
      and u.email_confirmed_at is not null
  );
$$;

revoke all on function public.has_verified_email() from public, anon;
grant execute on function public.has_verified_email() to authenticated;

alter table public.profiles
  add column if not exists account_status text not null default 'active',
  add column if not exists status_reason text,
  add column if not exists status_updated_at timestamptz not null default now();

alter table public.profiles drop constraint if exists profiles_account_status_valid;
alter table public.profiles add constraint profiles_account_status_valid
  check (account_status in ('active', 'restricted', 'suspended'));

create or replace function public.guard_profile_security_fields()
returns trigger language plpgsql security invoker set search_path = public as $$
begin
  if current_user not in ('postgres', 'service_role') and not private.is_admin() then
    if new.role is distinct from old.role then
      raise exception 'Only administrators can change profile roles.';
    end if;
    if new.account_status is distinct from old.account_status
      or new.status_reason is distinct from old.status_reason
      or new.status_updated_at is distinct from old.status_updated_at then
      raise exception 'Only administrators can change account status.';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_guard_security_fields on public.profiles;
create trigger profiles_guard_security_fields before update on public.profiles
for each row execute function public.guard_profile_security_fields();

create or replace function public.enforce_verified_active_contributor()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_status text;
begin
  if not public.has_verified_email() then
    raise exception 'Verify your email address before submitting content.';
  end if;
  select p.account_status into v_status from public.profiles p where p.id = auth.uid();
  if v_status is distinct from 'active' then
    raise exception 'This account is restricted from submitting content.';
  end if;
  if tg_table_name = 'posts' and tg_op = 'INSERT' and new.status <> 'pending' then
    raise exception 'New posts must be submitted for administrator review.';
  end if;
  return new;
end;
$$;

drop trigger if exists posts_require_verified_active_user on public.posts;
create trigger posts_require_verified_active_user before insert on public.posts
for each row execute function public.enforce_verified_active_contributor();

create table if not exists public.user_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  reported_user_id uuid not null references public.profiles(id) on delete cascade,
  category text not null check (category in ('harassment','impersonation','privacy','unsafe_content','spam','threat','other')),
  description text not null check (char_length(trim(description)) between 5 and 1500),
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  moderator_id uuid references public.profiles(id) on delete set null,
  moderator_note text,
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  constraint user_reports_no_self_report check (reporter_id <> reported_user_id)
);
create index if not exists user_reports_status_created_idx on public.user_reports(status, created_at desc);
create index if not exists user_reports_reported_user_idx on public.user_reports(reported_user_id, created_at desc);
alter table public.user_reports enable row level security;

drop policy if exists "Users submit reports about other users" on public.user_reports;
create policy "Users submit reports about other users" on public.user_reports
for insert to authenticated with check (reporter_id = auth.uid() and reported_user_id <> auth.uid() and public.has_verified_email());

drop policy if exists "Reporters and admins read user reports" on public.user_reports;
create policy "Reporters and admins read user reports" on public.user_reports
for select to authenticated using (reporter_id = auth.uid() or private.is_admin());

drop policy if exists "Admins manage user reports" on public.user_reports;
create policy "Admins manage user reports" on public.user_reports
for update to authenticated using (private.is_admin()) with check (private.is_admin());

create table if not exists public.user_blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  constraint user_blocks_no_self_block check (blocker_id <> blocked_id)
);
create index if not exists user_blocks_blocked_id_idx on public.user_blocks(blocked_id);
alter table public.user_blocks enable row level security;

drop policy if exists "Users view their own blocks" on public.user_blocks;
create policy "Users view their own blocks" on public.user_blocks
for select to authenticated using (blocker_id = auth.uid());

drop policy if exists "Users block other accounts" on public.user_blocks;
create policy "Users block other accounts" on public.user_blocks
for insert to authenticated with check (blocker_id = auth.uid() and blocked_id <> auth.uid() and public.has_verified_email());

drop policy if exists "Users unblock accounts they blocked" on public.user_blocks;
create policy "Users unblock accounts they blocked" on public.user_blocks
for delete to authenticated using (blocker_id = auth.uid());

revoke execute on function public.guard_profile_security_fields() from public, anon, authenticated;
revoke execute on function public.enforce_verified_active_contributor() from public, anon, authenticated;
