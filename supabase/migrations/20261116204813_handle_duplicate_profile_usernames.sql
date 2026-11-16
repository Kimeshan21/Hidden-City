-- Keep Auth user creation from failing when a requested username is already taken.
-- A colliding username is left NULL so the user can complete registration and
-- choose another username later.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $function$
declare
  requested_username text;
  resolved_display_name text;
begin
  requested_username := nullif(trim(new.raw_user_meta_data ->> 'username'), '');
  resolved_display_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
    split_part(coalesce(new.email, 'Hidden City User'), '@', 1)
  );

  insert into public.profiles (id, username, display_name)
  values (new.id, requested_username, resolved_display_name)
  on conflict do nothing;

  if not found then
    insert into public.profiles (id, username, display_name)
    values (new.id, null, resolved_display_name)
    on conflict (id) do nothing;
  end if;

  return new;
end;
$function$;
