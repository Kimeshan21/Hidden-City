-- Automated location screening and mandatory administrator moderation.
alter table public.posts
  add column if not exists detected_address text,
  add column if not exists pedestrian_access_detected boolean not null default false,
  add column if not exists pedestrian_access_confirmed boolean not null default false,
  add column if not exists location_validation_note text,
  add column if not exists location_validated_at timestamptz;

comment on column public.posts.pedestrian_access_detected is
  'Automated OpenStreetMap proximity signal; not a safety guarantee.';
comment on column public.posts.pedestrian_access_confirmed is
  'Submitter confirms they checked the real-world pedestrian entrance and route; admin must independently review.';

alter table public.posts drop constraint if exists posts_location_details_required;
alter table public.posts add constraint posts_location_details_required
  check (status <> 'pending' or (
    nullif(trim(location_name), '') is not null
    and nullif(trim(detected_address), '') is not null
    and char_length(trim(description)) >= 30
    and pedestrian_access_confirmed = true
  )) not valid;

create or replace view public.approved_discoveries
with (security_invoker = true) as
select p.id, p.title, p.description, p.latitude, p.longitude,
       p.location_name, coalesce(p.address, p.detected_address) as address,
       p.last_confirmed_at, p.created_at, p.user_id, p.category_id,
       c.name as category_name, pr.display_name as author_name,
       pr.avatar_url as author_avatar
from public.posts p
left join public.categories c on c.id = p.category_id
left join public.profiles pr on pr.id = p.user_id
where p.status = 'approved';
