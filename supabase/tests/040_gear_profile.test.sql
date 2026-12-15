-- S12-01 Gear profile: owner-only gear, upkeep and line history; line
-- changes through log_line_change only; health and status worked out on
-- the server. Denial cases for another angler and anon.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(39);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a120-00000000000a', 'gear-a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a120-00000000000b', 'gear-b@example.test', 'authenticated', 'authenticated');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert on refs to authenticated, anon;

-- Angler A adds a reel and a rod; the owner column comes from the session.
select pg_temp.claims('00000000-0000-4000-a120-00000000000a');
set local role authenticated;
select throws_ok($$ insert into public.gear_items (name, category) values ('Direct', 'rod') $$,
  '42501', null, 'gear cannot be written directly');
insert into refs select 'reel', public.save_gear_item('  Stradic 4000 ', 'reel', null, 'Shimano', 'Stradic FL', '4000',
  '{"gear_ratio": "6.0:1", "bearings": 7, "nested": {"x": 1}, " ": "blank"}', '2021-01-10', 8500);
insert into refs select 'rod', public.save_gear_item('Crossfire 702M', 'rod', null, 'Daiwa');
select is((select user_id from public.gear_items where id = (select id from refs where name = 'reel')),
  '00000000-0000-4000-a120-00000000000a'::uuid, 'owner is the caller');
select is((select row(name, specs)::text from public.gear_items where id = (select id from refs where name = 'reel')),
  '("Stradic 4000","{""bearings"": ""7"", ""gear_ratio"": ""6.0:1""}")', 'name trimmed, specs kept as short text values');
select throws_ok($$ select public.save_gear_item('Mystery', 'dynamite') $$,
  '23514', null, 'unknown category rejected');
select throws_ok($$ select public.save_gear_item('Bad', 'rod', null, null, null, null, '[1]') $$,
  '22023', null, 'specs must be an object');
select throws_ok($$ select public.save_gear_item('Bad', 'rod', null, null, null, null, '{}', null, null, null, 'http://x.test/a.jpg') $$,
  '23514', null, 'photo links must be https');

-- Trips: two before the spool date, three after.
insert into public.trips (client_uuid, started_at) values
  (gen_random_uuid(), now() - interval '60 days'),
  (gen_random_uuid(), now() - interval '50 days'),
  (gen_random_uuid(), now() - interval '20 days'),
  (gen_random_uuid(), now() - interval '10 days'),
  (gen_random_uuid(), now() - interval '2 days');

-- Line: only through log_line_change, only on reels.
select throws_ok($$ insert into public.line_history (gear_item_id, line_type, spooled_at)
  values ((select id from refs where name = 'reel'), 'braid', current_date) $$,
  '42501', null, 'line rows cannot be written directly');
select throws_ok($$ select public.log_line_change((select id from refs where name = 'rod'), 'braid') $$,
  '22023', null, 'line is tracked on reels only');
select throws_ok($$ select public.log_line_change((select id from refs where name = 'reel'), 'rope') $$,
  '23514', null, 'unknown line type rejected');
insert into refs select 'line1', public.log_line_change((select id from refs where name = 'reel'), 'mono', 'Sufix',
  12, current_date - 40);
select is((select row(sessions_since, interval_sessions, interval_days, days_since)::text
             from public.my_gear_upkeep() where kind = 'line'),
  '(3,15,180,40)', 'mono line: trips since spooling, interval by type');
select is((select status from public.my_gear_upkeep() where kind = 'line'), 'ok', 'line health ok');
select throws_ok($$ select public.log_line_change((select id from refs where name = 'reel'), 'braid', null, 20,
  current_date - 45) $$, '22023', null, 'new line cannot predate the current line');
insert into refs select 'line2', public.log_line_change((select id from refs where name = 'reel'), 'braid', ' Daiwa J-Braid ',
  20, current_date - 15);
select is((select row(replaced_at = current_date - 15, session_count_at_replace)::text
             from public.line_history where id = (select id from refs where name = 'line1')),
  '(t,1)', 'old line closed on the new spool date with the sessions it lasted');
select is((select count(*)::int from public.line_history where replaced_at is null), 1, 'one open line per reel');
select is((select line ->> 'brand' from public.my_gear_summary() where category = 'reel'), 'Daiwa J-Braid',
  'summary shows the current line, trimmed');
select is((select (line ->> 'sessions_since')::int from public.my_gear_summary() where category = 'reel'), 2,
  'sessions since the new line');

-- Upkeep: one task overdue by days, one due soon by sessions, one fine.
insert into refs select 'grease', public.save_gear_maintenance((select id from refs where name = 'reel'), 'Clean and grease', null, 30);
select lives_ok($$ select public.mark_gear_maintenance_done((select id from refs where name = 'grease'), now() - interval '45 days') $$,
  'task marked done in the past');
insert into refs select 'guides', public.save_gear_maintenance((select id from refs where name = 'rod'), 'Check guides', null, null, 5);
select public.mark_gear_maintenance_done((select id from refs where name = 'guides'), now() - interval '25 days');
select public.mark_gear_maintenance_done(public.save_gear_maintenance((select id from refs where name = 'rod'), 'Wash handle', null, 90),
  now() - interval '5 days');
select throws_ok($$ select public.save_gear_maintenance((select id from refs where name = 'rod'), 'Never') $$,
  '23514', null, 'a task needs an interval');
select throws_ok($$ select public.save_gear_item('Stradic 4000', 'rod', (select id from refs where name = 'reel')) $$,
  '22023', null, 'a reel with line history stays a reel');
select is((select array_agg(coalesce(task, 'line') || ':' || status order by ord) from
             (select task, status, row_number() over () as ord from public.my_gear_upkeep()) u),
  array['Clean and grease:overdue', 'Check guides:soon', 'Wash handle:ok', 'line:ok'],
  'upkeep sorted overdue, due soon, then the rest');
select is((select row(status, overdue_count, maintenance_count)::text from public.my_gear_summary() where category = 'reel'),
  '(overdue,1,1)', 'item status is its worst upkeep');
select is((select next_due_at from public.my_gear_summary() where category = 'reel'),
  (now() - interval '45 days')::date + 30, 'next due date is the earliest');
select lives_ok($$ select public.mark_gear_maintenance_done((select id from refs where name = 'grease')) $$, 'task marked done');
select is((select row(u.status, m.last_done_session_count)::text from public.my_gear_upkeep() u
             join public.gear_maintenance m on m.id = u.id
            where u.id = (select id from refs where name = 'grease')), '(ok,5)', 'done task is ok again, session count kept');
select ok((select (public.export_my_data() -> 'gear' -> 0 -> 'line_history') is not null), 'gear is in my data export');
reset role;

-- Angler B sees and changes none of it.
select pg_temp.claims('00000000-0000-4000-a120-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.gear_items), 0, 'another angler reads none of my gear');
select is((select count(*)::int from public.gear_maintenance) + (select count(*)::int from public.line_history), 0,
  'another angler reads none of my upkeep or line history');
select is((select count(*)::int from public.my_gear_summary()) + (select count(*)::int from public.my_gear_upkeep()), 0,
  'summaries show another angler nothing of mine');
select throws_ok($$ select public.save_gear_item('Taken', 'reel', (select id from refs where name = 'reel')) $$,
  'P0002', null, 'another angler cannot edit my gear');
select throws_ok($$ select public.delete_gear_item((select id from refs where name = 'rod')) $$,
  'P0002', null, 'another angler cannot delete my gear');
select throws_ok($$ select public.save_gear_maintenance((select id from refs where name = 'reel'), 'Sneaky', null, 10) $$,
  'P0002', null, 'another angler cannot add upkeep to my gear');
select throws_ok($$ select public.delete_gear_maintenance((select id from refs where name = 'grease')) $$,
  'P0002', null, 'another angler cannot delete my upkeep');
select throws_ok($$ select public.log_line_change((select id from refs where name = 'reel'), 'braid') $$,
  'P0002', null, 'another angler cannot change my line');
select throws_ok($$ select public.mark_gear_maintenance_done((select id from refs where name = 'grease')) $$,
  'P0002', null, 'another angler cannot mark my upkeep done');
reset role;
select is((select string_agg(name, ',' order by name) from public.gear_items
            where user_id = '00000000-0000-4000-a120-00000000000a'),
  'Crossfire 702M,Stradic 4000', 'my gear unchanged after another angler tried');

-- The owner deletes the rod; its upkeep goes with it.
select pg_temp.claims('00000000-0000-4000-a120-00000000000a');
set local role authenticated;
select lives_ok($$ select public.delete_gear_item((select id from refs where name = 'rod')) $$, 'owner deletes gear');
select is((select count(*)::int from public.gear_maintenance), 1, 'its upkeep is deleted with it');
reset role;

-- Guests get nothing.
set local role anon;
select throws_ok($$ select count(*) from public.gear_items $$, '42501', null, 'anon cannot read gear');
select throws_ok($$ select * from public.my_gear_summary() $$, '42501', null, 'anon cannot call the summary');
reset role;

select * from finish();
rollback;
