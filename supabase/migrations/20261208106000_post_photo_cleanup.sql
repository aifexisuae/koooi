-- Account deletion also erases community photo copies. Post rows cascade
-- from auth.users, but files in the post-photos bucket do not, so the
-- delete-account Edge Function asks for them (as the user, before the
-- account goes) and removes them with the service role.

create or replace function public.my_post_photo_paths()
returns text[]
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(array_agg(ph.object_path), '{}')
    from public.post_photos ph
    join public.posts p on p.id = ph.post_id
   where p.author_id = (select auth.uid());
$$;

revoke all on function public.my_post_photo_paths() from public, anon;
grant execute on function public.my_post_photo_paths() to authenticated;
