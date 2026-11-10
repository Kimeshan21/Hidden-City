-- Admin and verified-user foundations for Hidden City.
-- Apply in Supabase SQL Editor after the existing schema migrations.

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

alter table public.profiles
  add column if not exists is_verified boolean not null default false;

comment on column public.profiles.is_verified is
  'Verified community contributor badge. This is distinct from the admin role.';

-- Role and verification flags may only be changed by an administrator.
create or replace function public.guard_profile_privileged_fields()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if (new.role is distinct from old.role
      or new.is_verified is distinct from old.is_verified)
     and current_user not in ('postgres', 'service_role')
     and not private.is_admin() then
    raise exception 'Only administrators may change profile roles or verification status.';
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_guard_privileged_fields on public.profiles;
create trigger profiles_guard_privileged_fields
before update of role, is_verified on public.profiles
for each row execute function public.guard_profile_privileged_fields();

-- Ensure approval checks use the private admin helper (the public RPC is intentionally disabled).
create or replace function public.enforce_post_approval_requirements()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.status = 'approved' and old.status is distinct from 'approved' then
    if not private.is_admin() then
      raise exception 'Only administrators may approve posts.';
    end if;
    if char_length(trim(coalesce(new.description, ''))) < 30
       or nullif(trim(new.location_name), '') is null
       or nullif(trim(new.detected_address), '') is null then
      raise exception 'Post must have a specific location and a complete description before approval.';
    end if;
    if not new.pedestrian_access_confirmed
       or not new.admin_pedestrian_access_confirmed then
      raise exception 'Pedestrian access must be confirmed by submitter and administrator.';
    end if;
  end if;
  return new;
end;
$$;

revoke execute on function public.guard_profile_privileged_fields() from public, anon, authenticated;
revoke execute on function public.enforce_post_approval_requirements() from public, anon, authenticated;
