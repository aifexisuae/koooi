-- G1-03 Account, block and report rules for private groups.
-- * export_my_data also returns my groups and the trips I am on (my own
--   part only, never other people's names).
-- * Account deletion needs nothing here: the foreign key and trigger in
--   20270103090000 turn the person into a former member.
-- * Members can report a group; moderators see its name, description and
--   trip names once it is reported, and can remove or keep it. A removed
--   group is closed to its members, who are told on the group list.
-- * Members can block each other from inside a group. Blocking stops either
--   from joining a group through the other's code; shared groups stay as
--   they are, because leaving is each person's own choice.
-- Recreated with one addition each, otherwise unchanged: export_my_data,
-- set_moderation_state, admin_moderation_queue, on_moderation_notify.

alter table public.reports drop constraint reports_target_kind_check;
alter table public.reports add constraint reports_target_kind_check
  check (target_kind in ('post', 'comment', 'group'));
alter table public.moderation_actions drop constraint moderation_actions_target_kind_check;
alter table public.moderation_actions add constraint moderation_actions_target_kind_check
  check (target_kind in ('post', 'comment', 'group'));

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
    'fishing_groups', coalesce((select jsonb_agg(jsonb_build_object(
                                  'group', g.name, 'my_name', m.name, 'role', m.role, 'state', m.state,
                                  'joined_at', m.joined_at, 'ended_at', m.ended_at,
                                  'trips', coalesce((select jsonb_agg(jsonb_build_object(
                                                       'name', t.name, 'starts_at', t.starts_at, 'ends_at', t.ends_at,
                                                       'state', t.state, 'organiser', t.organiser_id = m.id)
                                                       order by t.starts_at)
                                                       from public.group_trip_members x
                                                       join public.group_trips t on t.id = x.trip_id
                                                      where x.member_id = m.id), '[]'::jsonb))
                                  order by m.joined_at)
                                  from public.fishing_group_members m
                                  join public.fishing_groups g on g.id = m.group_id
                                 where m.user_id = v_uid), '[]'::jsonb)
  );
end;
$$;

create or replace function private.set_moderation_state(p_kind text, p_id uuid, p_state text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_author uuid;
begin
  if p_kind = 'post' then
    update public.posts set moderation_state = p_state, updated_at = now()
     where id = p_id and deleted_at is null
    returning author_id into v_author;
  elsif p_kind = 'comment' then
    update public.post_comments set moderation_state = p_state
     where id = p_id and deleted_at is null
    returning author_id into v_author;
  elsif p_kind = 'group' then
    -- The creator may have deleted their account, so the author can be empty.
    update public.fishing_groups
       set moderation_state = case p_state when 'removed' then 'removed' else 'visible' end, updated_at = now()
     where id = p_id
    returning created_by into v_author;
    if not found then
      raise exception 'not found' using errcode = 'P0002';
    end if;
    return v_author;
  end if;
  if v_author is null then
    raise exception 'not found' using errcode = 'P0002';
  end if;
  return v_author;
end;
$$;

create or replace function public.admin_moderation_queue(p_reason text default 'moderation queue review')
returns table (
  target_kind text, target_id uuid, moderation_state text, body text,
  district_name text, post_id uuid, author_name text, open_reports integer,
  reasons text[], first_reported_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('moderator', p_reason);
  return query
  with open_r as (
    select r.target_kind, r.target_id, count(*)::int as n,
           array_agg(distinct r.reason order by r.reason) as reasons,
           min(r.created_at) as first_at
      from public.reports r
     where r.state = 'open'
     group by r.target_kind, r.target_id
  )
  select 'post'::text, p.id, p.moderation_state, p.body, coalesce(rt.name, rg.code), p.id,
         pr.display_name, coalesce(o.n, 0), coalesce(o.reasons, '{}'), coalesce(o.first_at, p.updated_at)
    from public.posts p
    join public.regions rg on rg.id = p.region_id
    left join public.region_translations rt on rt.region_id = rg.id and rt.locale = 'en'
    left join public.profiles pr on pr.id = p.author_id
    left join open_r o on o.target_kind = 'post' and o.target_id = p.id
   where p.deleted_at is null and (o.n is not null or p.moderation_state = 'hidden')
  union all
  select 'comment'::text, c.id, c.moderation_state, c.body, coalesce(rt.name, rg.code), c.post_id,
         pr.display_name, coalesce(o.n, 0), coalesce(o.reasons, '{}'), coalesce(o.first_at, c.created_at)
    from public.post_comments c
    join public.posts p on p.id = c.post_id
    join public.regions rg on rg.id = p.region_id
    left join public.region_translations rt on rt.region_id = rg.id and rt.locale = 'en'
    left join public.profiles pr on pr.id = c.author_id
    left join open_r o on o.target_kind = 'comment' and o.target_id = c.id
   where c.deleted_at is null and (o.n is not null or c.moderation_state = 'hidden')
  union all
  -- A reported private group: its name, description and trip names only.
  select 'group'::text, g.id, g.moderation_state,
         concat_ws(E'\n', g.name, g.about,
                   (select string_agg(t.name, E'\n' order by t.created_at desc)
                      from (select gt.name, gt.created_at from public.group_trips gt
                             where gt.group_id = g.id order by gt.created_at desc limit 20) t)),
         'Private group'::text, null::uuid, null::text, o.n, o.reasons, o.first_at
    from public.fishing_groups g
    join open_r o on o.target_kind = 'group' and o.target_id = g.id
   order by 10
   limit 200;
end;
$$;

-- Groups are not posts: their members see the removal on the group list.
create or replace function private.on_moderation_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.decision = 'remove' and new.target_kind <> 'group' then
    perform private.notify(new.author_id, null, 'moderation', 'removed',
      case new.target_kind when 'post' then new.target_id
        else (select c.post_id from public.post_comments c where c.id = new.target_id) end);
  end if;
  return null;
end;
$$;

create or replace function public.report_fishing_group(p_group uuid, p_reason text, p_note text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  perform private.require_group(p_group, 'member', false);
  if (select count(*) from public.reports r where r.reporter_id = v_uid and r.created_at > now() - interval '1 day') >= 30 then
    raise exception 'too many reports today' using errcode = '54000';
  end if;
  insert into public.reports (reporter_id, target_kind, target_id, reason, note)
  values (v_uid, 'group', p_group, p_reason, nullif(btrim(p_note), ''))
  on conflict (reporter_id, target_kind, target_id) do nothing;
end;
$$;

create or replace function public.block_group_member(p_group uuid, p_member uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_me public.fishing_group_members := private.require_group(p_group, 'member', false);
  v_other uuid;
begin
  select m.user_id into v_other from public.fishing_group_members m where m.group_id = p_group and m.id = p_member;
  if v_other is null then
    raise exception 'member not found' using errcode = 'P0002';
  end if;
  if v_other = v_me.user_id then
    raise exception 'cannot block yourself' using errcode = '22023';
  end if;
  insert into public.blocks (blocker_id, blocked_id) values (v_me.user_id, v_other) on conflict do nothing;
  delete from public.follows
   where (follower_id = v_me.user_id and followee_id = v_other) or (follower_id = v_other and followee_id = v_me.user_id);
end;
$$;

revoke all on function public.report_fishing_group(uuid, text, text) from public, anon;
revoke all on function public.block_group_member(uuid, uuid) from public, anon;
grant execute on function public.report_fishing_group(uuid, text, text) to authenticated;
grant execute on function public.block_group_member(uuid, uuid) to authenticated;
