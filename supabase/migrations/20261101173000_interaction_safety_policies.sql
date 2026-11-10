-- Tighten interaction/report authorization after user safety tables are created.
-- Interactions may only target approved posts and are restricted to active,
-- email-verified accounts. Blocking remains available to any signed-in user.

drop policy if exists "Users create own interactions" on public.interactions;
create policy "Verified active users interact with approved posts"
on public.interactions for insert to authenticated
with check (
  user_id = auth.uid()
  and public.has_verified_email()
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

drop policy if exists "Users read interactions" on public.interactions;
create policy "Read interactions on visible posts"
on public.interactions for select to authenticated
using (
  exists (
    select 1 from public.posts p
    where p.id = interactions.post_id
      and (p.status = 'approved' or p.user_id = auth.uid() or private.is_admin())
  )
);

drop policy if exists "Users create reports" on public.reports;
create policy "Verified active users report posts"
on public.reports for insert to authenticated
with check (
  reporter_id = auth.uid()
  and public.has_verified_email()
  and exists (
    select 1 from public.profiles pr
    where pr.id = auth.uid() and pr.account_status = 'active'
  )
);

drop policy if exists "Users submit reports about other users" on public.user_reports;
create policy "Active users submit reports about other users"
on public.user_reports for insert to authenticated
with check (
  reporter_id = auth.uid()
  and reported_user_id <> auth.uid()
  and public.has_verified_email()
  and exists (
    select 1 from public.profiles pr
    where pr.id = auth.uid() and pr.account_status = 'active'
  )
);

drop policy if exists "Users block other accounts" on public.user_blocks;
create policy "Signed-in users block other accounts"
on public.user_blocks for insert to authenticated
with check (blocker_id = auth.uid() and blocked_id <> auth.uid());

-- Explicit table privileges are required in addition to RLS policies.
-- Supabase no longer automatically exposes newly created public tables.
revoke all on table public.user_reports, public.user_blocks from anon;
grant select, insert, update on table public.user_reports to authenticated;
grant select, insert, delete on table public.user_blocks to authenticated;
