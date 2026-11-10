-- Keep the verified-email lookup outside the exposed public API schema.
-- The helper only returns the current caller's own email-confirmation state.
create or replace function private.has_verified_email()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users u
    where u.id = (select auth.uid())
      and u.email_confirmed_at is not null
  );
$$;

revoke all on function private.has_verified_email() from public, anon;
grant execute on function private.has_verified_email() to authenticated, service_role;

create or replace function public.enforce_verified_active_contributor()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status text;
begin
  if not private.has_verified_email() then
    raise exception 'Verify your email address before submitting content.';
  end if;

  select p.account_status into v_status
  from public.profiles p
  where p.id = (select auth.uid());

  if v_status is distinct from 'active' then
    raise exception 'This account is restricted from submitting content.';
  end if;

  if tg_table_name = 'posts' and tg_op = 'INSERT' and new.status <> 'pending' then
    raise exception 'New posts must be submitted for administrator review.';
  end if;

  return new;
end;
$$;

drop policy if exists "Users submit reports about other users" on public.user_reports;
drop policy if exists "Active users submit reports about other users" on public.user_reports;
create policy "Active users submit reports about other users"
on public.user_reports for insert to authenticated
with check (
  reporter_id = auth.uid()
  and reported_user_id <> auth.uid()
  and private.has_verified_email()
  and exists (
    select 1 from public.profiles pr
    where pr.id = auth.uid() and pr.account_status = 'active'
  )
);

drop policy if exists "Verified active users interact with approved posts" on public.interactions;
create policy "Verified active users interact with approved posts"
on public.interactions for insert to authenticated
with check (
  user_id = auth.uid()
  and private.has_verified_email()
  and exists (
    select 1 from public.profiles pr
    where pr.id = auth.uid() and pr.account_status = 'active'
  )
  and exists (
    select 1 from public.posts p
    where p.id = interactions.post_id and p.status = 'approved'
  )
  and not exists (
    select 1 from public.user_blocks b
    join public.posts p on p.user_id = b.blocked_id
    where b.blocker_id = auth.uid() and p.id = interactions.post_id
  )
);

drop policy if exists "Verified active users report posts" on public.reports;
create policy "Verified active users report posts"
on public.reports for insert to authenticated
with check (
  reporter_id = auth.uid()
  and private.has_verified_email()
  and exists (
    select 1 from public.profiles pr
    where pr.id = auth.uid() and pr.account_status = 'active'
  )
);

drop function if exists public.has_verified_email();
