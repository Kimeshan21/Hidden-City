-- Prevent an administrator from approving or rejecting their own submission.
-- Enforced in PostgreSQL so the rule cannot be bypassed by a modified client.

create or replace function public.prevent_self_moderation()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if old.status = 'pending'
     and new.status in ('approved', 'rejected') then
    if auth.uid() is null or not private.is_admin() then
      raise exception 'Only administrators may moderate pending posts.';
    end if;

    if new.user_id = auth.uid() then
      raise exception 'Administrators cannot moderate their own posts. Another administrator must review this submission.';
    end if;

    if new.moderated_by is distinct from auth.uid() then
      raise exception 'moderated_by must identify the signed-in administrator.';
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists posts_prevent_self_moderation on public.posts;
create trigger posts_prevent_self_moderation
before update of status on public.posts
for each row execute function public.prevent_self_moderation();

revoke execute on function public.prevent_self_moderation() from public, anon, authenticated;
