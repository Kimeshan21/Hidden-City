-- Enforce location and pedestrian-access checks at the database boundary.
-- A client cannot bypass this by calling Supabase directly.
alter table public.posts
  add column if not exists admin_pedestrian_access_confirmed boolean not null default false;

create or replace function public.enforce_post_approval_requirements()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if new.status = 'approved' and old.status is distinct from 'approved' then
    if not public.is_admin() then
      raise exception 'Only administrators may approve posts.';
    end if;
    if char_length(trim(coalesce(new.description, ''))) < 30
       or nullif(trim(new.location_name), '') is null
       or nullif(trim(new.detected_address), '') is null then
      raise exception 'Post must have a specific location and a complete description before approval.';
    end if;
    if not new.pedestrian_access_confirmed
       or not new.admin_pedestrian_access_confirmed then
      raise exception 'Pedestrian access must be confirmed by the submitter and administrator before approval.';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists posts_enforce_approval_requirements on public.posts;
create trigger posts_enforce_approval_requirements
before update of status on public.posts
for each row execute function public.enforce_post_approval_requirements();

revoke execute on function public.enforce_post_approval_requirements()
  from public, anon, authenticated;
