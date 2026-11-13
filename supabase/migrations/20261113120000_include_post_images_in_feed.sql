-- Include the first uploaded image for each approved post in feed/map discovery data.
-- The view remains security-invoker so underlying posts and post_images RLS apply.
create or replace view public.approved_discoveries
with (security_invoker = true)
as
select
  p.id,
  p.title,
  p.description,
  p.latitude,
  p.longitude,
  p.location_name,
  p.detected_address as address,
  p.last_confirmed_at,
  p.created_at,
  p.user_id,
  p.category_id,
  c.name as category_name,
  pr.display_name as author_name,
  pr.avatar_url as author_avatar,
  image.storage_path as image_path
from public.posts p
left join public.categories c on c.id = p.category_id
left join public.profiles pr on pr.id = p.user_id
left join lateral (
  select pi.storage_path
  from public.post_images pi
  where pi.post_id = p.id
  order by pi.display_order asc, pi.created_at asc
  limit 1
) image on true
where p.status = 'approved';

grant select on public.approved_discoveries to authenticated;
