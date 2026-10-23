-- Hidden City post validation and upload security hardening.
-- Authenticated users may create their own pending posts only. Moderation
-- fields and publication status are controlled by administrators.

create or replace function public.guard_post_moderation_fields()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if not public.is_admin() then
    if tg_op = 'INSERT' then
      if new.status <> 'pending'
        or new.moderation_note is not null
        or new.moderated_by is not null
        or new.moderated_at is not null then
        raise exception 'Posts must be submitted as pending and cannot set moderation fields.';
      end if;
    else
      if new.status is distinct from old.status
        or new.moderation_note is distinct from old.moderation_note
        or new.moderated_by is distinct from old.moderated_by
        or new.moderated_at is distinct from old.moderated_at then
        raise exception 'Only administrators may change post moderation fields.';
      end if;
      if new.user_id is distinct from old.user_id then
        raise exception 'Post ownership cannot be changed.';
      end if;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists posts_guard_moderation_fields on public.posts;
create trigger posts_guard_moderation_fields
before insert or update on public.posts
for each row execute function public.guard_post_moderation_fields();

-- Tighten image metadata writes: image records must belong to the signed-in
-- user's own pending post and the storage path must be inside their UID folder.
drop policy if exists "Users add own post images" on public.post_images;
create policy "Users add own pending post images" on public.post_images
for insert to authenticated
with check (
  storage_path like (auth.uid()::text || '/%')
  and exists (
    select 1 from public.posts p
    where p.id = post_images.post_id
      and p.user_id = auth.uid()
      and p.status = 'pending'
  )
);

-- Uploads are restricted to a per-user folder; public read is retained for
-- compatibility with the existing public post-images bucket.
drop policy if exists "Authenticated upload post images" on storage.objects;
create policy "Users upload images to own folder" on storage.objects
for insert to authenticated
with check (
  bucket_id = 'post-images'
  and (storage.foldername(name))[1] = auth.uid()::text
  and lower(storage.extension(name)) in ('jpg', 'jpeg', 'png', 'webp')
);

drop policy if exists "Users delete own post images" on storage.objects;
create policy "Users delete images from own folder" on storage.objects
for delete to authenticated
using (
  bucket_id = 'post-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

-- Limit the upload bucket to a sensible image size and allowed MIME types.
update storage.buckets
set file_size_limit = 10485760,
    allowed_mime_types = array['image/jpeg','image/png','image/webp']
where id = 'post-images';

revoke execute on function public.guard_post_moderation_fields() from public, anon, authenticated;
