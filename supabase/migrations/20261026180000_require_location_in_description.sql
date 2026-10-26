-- Ensure the description itself identifies the place, not just separate form fields.
create or replace function public.enforce_post_description_location()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
declare
  address_first_part text;
begin
  if new.status = 'pending' then
    address_first_part := nullif(trim(split_part(coalesce(new.detected_address, ''), ',', 1)), '');
    if position(lower(trim(coalesce(new.location_name, ''))) in lower(coalesce(new.description, ''))) = 0
       and (address_first_part is null
            or position(lower(address_first_part) in lower(coalesce(new.description, ''))) = 0) then
      raise exception 'The description must mention the place name or the first part of its detected street address.';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists posts_enforce_description_location on public.posts;
create trigger posts_enforce_description_location
before insert or update of description, location_name, detected_address, status
on public.posts
for each row execute function public.enforce_post_description_location();

revoke execute on function public.enforce_post_description_location()
  from public, anon, authenticated;
