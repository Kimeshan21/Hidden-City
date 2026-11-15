-- Owner edits use one atomic operation; direct updates cannot bypass the cap.
alter table public.posts add column if not exists edit_count integer not null default 0
  check (edit_count between 0 and 3);

create or replace function public.guard_owner_post_edits()
returns trigger language plpgsql set search_path = '' as $$
begin
  if current_user not in ('postgres', 'service_role') then
    if tg_op = 'INSERT' then
      if new.edit_count <> 0 then raise exception 'New posts must start with three edits left.'; end if;
    else
      if old.user_id = auth.uid() then
        raise exception 'Use edit_own_post to edit your post.';
      end if;
      if new.edit_count is distinct from old.edit_count then
        raise exception 'The edit count cannot be changed directly.';
      end if;
    end if;
  end if;
  return new;
end;
$$;
create trigger posts_guard_owner_edits before insert or update on public.posts
for each row execute function public.guard_owner_post_edits();
revoke all on function public.guard_owner_post_edits() from public, anon, authenticated;

-- Trusted database operations may reset review fields after an owner edit.
create or replace function public.guard_post_moderation_fields()
returns trigger language plpgsql security invoker set search_path = public as $$
begin
  if current_user not in ('postgres', 'service_role') and not private.is_admin() then
    if tg_op = 'INSERT' then
      if new.status <> 'pending' or new.moderation_note is not null
        or new.moderated_by is not null or new.moderated_at is not null then
        raise exception 'Posts must be submitted as pending and cannot set moderation fields.';
      end if;
    else
      if new.status is distinct from old.status
        or new.moderation_note is distinct from old.moderation_note
        or new.moderated_by is distinct from old.moderated_by
        or new.moderated_at is distinct from old.moderated_at then
        raise exception 'Only administrators may change post moderation fields.';
      end if;
      if new.user_id is distinct from old.user_id then raise exception 'Post ownership cannot be changed.'; end if;
    end if;
  end if;
  return new;
end;
$$;

create or replace function public.edit_own_post(
  p_post_id uuid, p_expected_edit_count integer, p_description text,
  p_category_id bigint, p_location_name text, p_latitude double precision,
  p_longitude double precision, p_detected_address text,
  p_pedestrian_access_detected boolean, p_pedestrian_access_confirmed boolean,
  p_location_validation_note text, p_location_validated_at timestamptz
) returns integer language plpgsql security definer set search_path = '' as $$
declare original public.posts%rowtype;
begin
  if auth.uid() is null then raise exception 'Sign in before editing.'; end if;
  select * into original from public.posts where id = p_post_id for update;
  if not found or original.user_id <> auth.uid() then raise exception 'You can only edit your own posts.'; end if;
  if original.edit_count >= 3 then raise exception 'No edits left for this post.'; end if;
  if p_expected_edit_count is distinct from original.edit_count then
    raise exception 'This post changed. Refresh it before editing again.';
  end if;
  if p_category_id is null or not exists (select 1 from public.categories where id = p_category_id) then
    raise exception 'Choose a valid category.';
  end if;
  if char_length(trim(p_description)) not between 30 and 5000
    or nullif(trim(p_location_name), '') is null
    or nullif(trim(p_detected_address), '') is null
    or p_pedestrian_access_confirmed is distinct from true then
    raise exception 'Provide a description, location and confirmed pedestrian access.';
  end if;
  if row(trim(p_description), p_category_id, trim(p_location_name), p_latitude, p_longitude, p_detected_address)
    is not distinct from row(original.description, original.category_id, original.location_name,
      original.latitude, original.longitude, original.detected_address) then
    raise exception 'Make a change before saving. No edit was used.';
  end if;
  update public.posts set description = trim(p_description), category_id = p_category_id,
    location_name = trim(p_location_name), latitude = p_latitude, longitude = p_longitude,
    detected_address = p_detected_address, address = p_detected_address,
    pedestrian_access_detected = coalesce(p_pedestrian_access_detected, false),
    pedestrian_access_confirmed = true, location_validation_note = p_location_validation_note,
    location_validated_at = p_location_validated_at,
    status = 'pending', moderated_by = null, moderated_at = null, moderation_note = null,
    admin_pedestrian_access_confirmed = false, edit_count = original.edit_count + 1
  where id = p_post_id;
  return 2 - original.edit_count;
end;
$$;
revoke all on function public.edit_own_post(uuid,integer,text,bigint,text,double precision,double precision,text,boolean,boolean,text,timestamptz) from public, anon;
grant execute on function public.edit_own_post(uuid,integer,text,bigint,text,double precision,double precision,text,boolean,boolean,text,timestamptz) to authenticated;
