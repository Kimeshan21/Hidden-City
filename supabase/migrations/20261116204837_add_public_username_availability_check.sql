-- Return only whether a username is available. The function intentionally
-- does not expose profile rows or other profile data to unauthenticated users.

create or replace function public.is_username_available(candidate_username text)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $function$
  select not exists (
    select 1
    from public.profiles
    where lower(username) = lower(trim(candidate_username))
  );
$function$;

revoke all on function public.is_username_available(text) from public;
grant execute on function public.is_username_available(text) to anon, authenticated;
