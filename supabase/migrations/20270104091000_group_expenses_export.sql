-- G2-02 The data export includes my part of shared expenses. The groups part
-- of export_my_data moves to its own function; everything else is unchanged.
-- Rollback: restore export_my_data from 20270103092000_group_account_rules.

create or replace function private.export_my_groups(p_uid uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'group', g.name, 'my_name', m.name, 'role', m.role, 'state', m.state,
           'joined_at', m.joined_at, 'ended_at', m.ended_at,
           'trips', coalesce((select jsonb_agg(jsonb_build_object(
                                'name', t.name, 'starts_at', t.starts_at, 'ends_at', t.ends_at,
                                'state', t.state, 'organiser', t.organiser_id = m.id)
                                order by t.starts_at)
                                from public.group_trip_members x
                                join public.group_trips t on t.id = x.trip_id
                               where x.member_id = m.id), '[]'::jsonb),
           'expenses', coalesce((select jsonb_agg(jsonb_build_object(
                                   'trip', t.name, 'kind', e.kind, 'description', e.description,
                                   'category', e.category, 'spent_on', e.spent_on, 'currency', l.currency,
                                   'amount_minor', e.amount_minor, 'i_paid_minor', coalesce(p.amount_minor, 0),
                                   'my_share_minor', coalesce(s.amount_minor, 0), 'note', e.note,
                                   'added_by_me', e.created_by = m.id)
                                   order by e.spent_on, e.created_at)
                                   from public.group_expenses e
                                   join public.group_ledgers l on l.id = e.ledger_id
                                   left join public.group_trips t on t.id = l.trip_id
                                   left join public.group_expense_payers p on p.expense_id = e.id and p.member_id = m.id
                                   left join public.group_expense_splits s on s.expense_id = e.id and s.member_id = m.id
                                  where e.group_id = m.group_id and e.state = 'active'
                                    and (e.created_by = m.id or p.member_id is not null or s.member_id is not null)),
                                '[]'::jsonb))
           order by m.joined_at), '[]'::jsonb)
    from public.fishing_group_members m
    join public.fishing_groups g on g.id = m.group_id
   where m.user_id = p_uid;
$$;

revoke all on function private.export_my_groups(uuid) from public, anon, authenticated;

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
                                from public.identification_runs r where r.owner_id = v_uid), '[]'::jsonb),
    'gear', coalesce((select jsonb_agg((to_jsonb(g) - 'user_id')
                        || jsonb_build_object(
                             'maintenance', coalesce((select jsonb_agg(to_jsonb(m) - 'gear_item_id' order by m.created_at)
                                                        from public.gear_maintenance m where m.gear_item_id = g.id), '[]'::jsonb),
                             'line_history', coalesce((select jsonb_agg(to_jsonb(l) - 'gear_item_id' order by l.spooled_at)
                                                         from public.line_history l where l.gear_item_id = g.id), '[]'::jsonb))
                        order by g.created_at)
                        from public.gear_items g where g.user_id = v_uid), '[]'::jsonb),
    'fishing_groups', private.export_my_groups(v_uid)
  );
end;
$$;
