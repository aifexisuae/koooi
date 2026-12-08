-- S5-05 My data (privacy rights, doc 07 outline): anglers download
-- everything Koooi holds about them, and delete their account.
--
-- export_my_data returns the caller's own rows only, including exact spot
-- and catch coordinates (it is their own data). Account deletion runs in the
-- delete-account Edge Function: prepare_account_deletion (as the user)
-- checks the request, turns off share links, audits the request and lists
-- the photo files to remove; the function then removes those files and
-- deletes the auth user with the service role. Every user-owned table
-- cascades from auth.users, so rows go with the account.

create or replace function public.export_my_data()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'format', 'koooi-export-1',
    'exported_at', now(),
    'account', (select jsonb_build_object('id', u.id, 'email', u.email, 'created_at', u.created_at)
                  from auth.users u where u.id = v_uid),
    'profile', (select to_jsonb(p) - 'version' from public.profiles p where p.id = v_uid),
    'consents', coalesce((select jsonb_agg(to_jsonb(c) - 'user_id' order by c.granted_at)
                            from public.consents c where c.user_id = v_uid), '[]'::jsonb),
    'spots', coalesce((select jsonb_agg(jsonb_build_object(
                         'id', s.id, 'label', s.label, 'notes', s.notes, 'water_type', s.water_type,
                         'lat', extensions.st_y(s.point::extensions.geometry),
                         'lng', extensions.st_x(s.point::extensions.geometry),
                         'created_at', s.created_at, 'updated_at', s.updated_at, 'deleted_at', s.deleted_at)
                         order by s.created_at)
                         from public.private_spots s where s.owner_id = v_uid), '[]'::jsonb),
    'trips', coalesce((select jsonb_agg(to_jsonb(t) - 'owner_id' - 'version' order by t.started_at)
                         from public.trips t where t.owner_id = v_uid), '[]'::jsonb),
    'catches', coalesce((select jsonb_agg((to_jsonb(c) - 'owner_id' - 'version' - 'private_point')
                           || jsonb_build_object(
                                'species_slug', sp.slug,
                                'lat', extensions.st_y(c.private_point::extensions.geometry),
                                'lng', extensions.st_x(c.private_point::extensions.geometry))
                           order by c.caught_at)
                           from public.catches c left join public.species sp on sp.id = c.species_id
                          where c.owner_id = v_uid), '[]'::jsonb),
    'photos', coalesce((select jsonb_agg(jsonb_build_object(
                          'catch_id', m.catch_id, 'object_path', m.object_path, 'mime_type', m.mime_type,
                          'byte_size', m.byte_size, 'upload_state', m.upload_state, 'created_at', m.created_at)
                          order by m.created_at)
                          from public.catch_media m where m.owner_id = v_uid), '[]'::jsonb),
    'share_links', coalesce((select jsonb_agg(jsonb_build_object(
                               'catch_id', s.catch_id, 'created_at', s.created_at, 'revoked_at', s.revoked_at)
                               order by s.created_at)
                               from public.catch_shares s where s.owner_id = v_uid), '[]'::jsonb),
    'species_suggestions', coalesce((select jsonb_agg(to_jsonb(g) - 'owner_id' order by g.created_at)
                                       from public.species_suggestions g where g.owner_id = v_uid), '[]'::jsonb),
    'fish_id_runs', coalesce((select jsonb_agg(jsonb_build_object(
                                'id', r.id, 'catch_id', r.catch_id, 'status', r.status,
                                'candidates', r.candidates, 'created_at', r.created_at)
                                order by r.created_at)
                                from public.identification_runs r where r.owner_id = v_uid), '[]'::jsonb)
  );
end;
$$;

-- Step 1 of account deletion, called as the user by the delete-account Edge
-- Function. Staff must have their roles removed by an admin first.
create or replace function public.prepare_account_deletion(p_confirm text)
returns text[]
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_paths text[];
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if p_confirm is distinct from 'DELETE' then
    raise exception 'type DELETE to confirm' using errcode = '22023';
  end if;
  if exists (select 1 from public.role_grants g where g.user_id = v_uid and g.revoked_at is null) then
    raise exception 'staff roles must be removed by an admin first' using errcode = '55000';
  end if;
  update public.catch_shares set revoked_at = now() where owner_id = v_uid and revoked_at is null;
  select coalesce(array_agg(m.object_path), '{}') into v_paths
    from public.catch_media m where m.owner_id = v_uid;
  perform private.write_audit('account.delete', 'user', v_uid::text, 'deleted by the account holder',
    null, jsonb_build_object('photos', cardinality(v_paths)));
  return v_paths;
end;
$$;

revoke all on function public.export_my_data() from public, anon;
revoke all on function public.prepare_account_deletion(text) from public, anon;
grant execute on function public.export_my_data() to authenticated;
grant execute on function public.prepare_account_deletion(text) to authenticated;
