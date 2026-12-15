-- S13-01 push notifications: device tokens are closed and owned by the last
-- member to sign in on the device; nothing is queued for push while the flag
-- is off; the outbox hands rows out once, retries failures three times and
-- forgets dead tokens; the new categories have switches; the tide, gear,
-- event and advisory reminders respect the switches and are written once.
-- Sender and job functions are for the service role only.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(45);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a130-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a130-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a130-00000000000c', 'meera@example.test', 'authenticated', 'authenticated');
update public.profiles set locale = 'en',
       region_id = (select id from public.regions where code = 'IN-KL-EKM')
 where id in ('00000000-0000-4000-a130-00000000000a', '00000000-0000-4000-a130-00000000000b');
update public.feature_flags set enabled = false where key = 'notifications.push';

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

create function pg_temp.state(p_kind text) returns text language sql as $$
  select push_state from public.notifications
   where user_id = '00000000-0000-4000-a130-00000000000a' and kind = p_kind
   order by created_at desc limit 1;
$$;

-- Tokens --------------------------------------------------------------------------------

select pg_temp.claims('00000000-0000-4000-a130-00000000000a');
set local role authenticated;
select throws_ok($$ select * from public.device_tokens $$, '42501', null, 'device tokens table is closed');
select throws_ok($$ select public.register_device_token('short', 'android') $$, '22023', null, 'too-short tokens are refused');
select throws_ok($$ select public.register_device_token(repeat('a', 40), 'blackberry') $$, '22023', null,
  'unknown platforms are refused');
select lives_ok($$ select public.register_device_token('anu-phone-' || repeat('a', 30), 'android') $$,
  'a member saves a device token');
select lives_ok($$ select public.register_device_token('shared-tablet-' || repeat('s', 30), 'ios') $$,
  'and a second device');
select throws_ok($$ select public.claim_push_batch(10) $$, '42501', null, 'members cannot claim pushes');
select throws_ok($$ select public.queue_gear_reminders() $$, '42501', null, 'members cannot run reminder jobs');
reset role;

select pg_temp.claims('00000000-0000-4000-a130-00000000000b');
set local role authenticated;
select lives_ok($$ select public.register_device_token('shared-tablet-' || repeat('s', 30), 'ios') $$,
  'another member signs in on the shared tablet');
select lives_ok($$ select public.unregister_device_token('anu-phone-' || repeat('a', 30)) $$,
  'removing someone else''s token is a no-op');
reset role;
select is((select user_id from public.device_tokens where token = 'shared-tablet-' || repeat('s', 30)),
  '00000000-0000-4000-a130-00000000000b'::uuid, 'the shared token moved to the member who signed in last');
select is((select count(*)::int from public.device_tokens where user_id = '00000000-0000-4000-a130-00000000000a'), 1,
  'the first member keeps only their own phone');

select set_config('request.jwt.claims', '', true);
set local role authenticated;
select throws_ok($$ select public.register_device_token('x' || repeat('y', 30), 'web') $$, '42501', null,
  'saving a token needs a signed-in member');
reset role;

-- Outbox --------------------------------------------------------------------------------

insert into public.notifications (user_id, category, kind) values
  ('00000000-0000-4000-a130-00000000000a', 'social', 'follow');
select is(pg_temp.state('follow'), 'none', 'nothing is queued for push while the flag is off');

set local role service_role;
select is_empty($$ select * from public.claim_push_batch(10) $$, 'the sender gets nothing while the flag is off');
reset role;

update public.feature_flags set enabled = true where key = 'notifications.push';
insert into public.notifications (user_id, category, kind, post_id) values
  ('00000000-0000-4000-a130-00000000000a', 'social', 'like', null);
insert into public.notifications (user_id, category, kind) values
  ('00000000-0000-4000-a130-00000000000c', 'social', 'follow');
select is(pg_temp.state('like'), 'pending', 'with the flag on a member with a device gets a push');
select is((select push_state from public.notifications where user_id = '00000000-0000-4000-a130-00000000000c'),
  'none', 'a member without a device does not');

set local role service_role;
create temp table claimed on commit drop as select * from public.claim_push_batch(10);
select is((select count(*)::int from claimed), 1, 'the sender gets the one pending push');
select is((select locale from claimed), 'en', 'with the member''s language');
select is((select jsonb_array_length(tokens) from claimed), 1, 'and their device');
select ok(not exists (select 1 from information_schema.parameters
   where specific_name like 'claim_push_batch%' and parameter_mode = 'OUT'
     and parameter_name in ('user_id', 'actor_id', 'author_id')), 'the push batch carries no member ids');
select is_empty($$ select * from public.claim_push_batch(10) $$, 'a claimed push is not handed out twice');

select lives_ok($$ select public.finish_push(null, array[(select id from claimed)], null) $$, 'report a failure');
reset role;
select is(pg_temp.state('like'), 'pending', 'a failed push goes back to the outbox');
update public.notifications set push_attempts = 3, push_state = 'sending'
 where id = (select id from claimed);
set local role service_role;
select lives_ok($$ select public.finish_push(null, array[(select id from claimed)], array['anu-phone-' || repeat('a', 30)]) $$,
  'report a third failure and a dead token');
reset role;
select is(pg_temp.state('like'), 'failed', 'after the third attempt the push is given up');
select is((select count(*)::int from public.device_tokens where user_id = '00000000-0000-4000-a130-00000000000a'), 0,
  'the dead token is forgotten');

-- Switches ------------------------------------------------------------------------------

select pg_temp.claims('00000000-0000-4000-a130-00000000000a');
set local role authenticated;
select lives_ok($$ select public.register_device_token('anu-new-phone-' || repeat('n', 30), 'android') $$,
  'the member signs in again');
select is((select array_agg(category) from public.my_notification_prefs()),
  array['social', 'moderation', 'tides', 'gear', 'clubs', 'advisories'], 'six switches, all on by default');
select throws_ok($$ select public.set_notification_pref('support', false) $$, '22023', null,
  'support answers cannot be switched off');
reset role;

-- Tide alerts ---------------------------------------------------------------------------

create temp table ekm on commit drop as select id from public.regions where code = 'IN-KL-EKM';
grant select on ekm to service_role;
update public.regions
   set boundary = 'SRID=4326;MULTIPOLYGON(((76.2 9.9,76.4 9.9,76.4 10.1,76.2 10.1,76.2 9.9)))'
 where code = 'IN-KL-EKM';
set local role service_role;
select is((select array_agg(code) from public.tide_alert_regions()), array['IN-KL-EKM'],
  'districts with members who have a device are listed');
select throws_ok($$ select public.queue_tide_alerts((select id from ekm),
  current_date + 1, '6:00', '08:00') $$, '22023', null, 'malformed window times are refused');
select is(public.queue_tide_alerts((select id from ekm), current_date + 1, '06:00', '08:00'),
  2, 'both district members with a device get the tide alert');
select is(public.queue_tide_alerts((select id from ekm), current_date + 1, '06:00', '08:00'),
  0, 'the alert is written once per day');
reset role;
select is(pg_temp.state('tide_window'), 'pending', 'the tide alert is queued for push');

-- Gear reminders ------------------------------------------------------------------------

insert into public.gear_items (id, user_id, name, category) values
  ('00000000-0000-4000-a130-0000000006a1', '00000000-0000-4000-a130-00000000000a', 'Stradic 4000', 'reel'),
  ('00000000-0000-4000-a130-0000000006b1', '00000000-0000-4000-a130-00000000000b', 'Crossfire', 'rod');
insert into public.gear_maintenance (gear_item_id, task, interval_days, last_done_at) values
  ('00000000-0000-4000-a130-0000000006a1', 'Reel cleaning', 30, now() - interval '45 days'),
  ('00000000-0000-4000-a130-0000000006b1', 'Guide check', 90, now() - interval '5 days');
insert into public.notification_prefs (user_id, category, enabled) values
  ('00000000-0000-4000-a130-00000000000c', 'gear', false);
set local role service_role;
select lives_ok($$ select public.queue_gear_reminders() $$, 'run the gear job');
select lives_ok($$ select public.queue_gear_reminders() $$, 'and again the same day');
reset role;
select is((select array_agg(user_id) from public.notifications where kind = 'gear_due'
            and user_id::text like '00000000-0000-4000-a130-%'),
  array['00000000-0000-4000-a130-00000000000a'::uuid], 'only the member with overdue upkeep is reminded, once');
select is((select payload from public.notifications
            where user_id = '00000000-0000-4000-a130-00000000000a' and kind = 'gear_due'),
  '{"count": 1, "items": [{"gear": "Stradic 4000", "task": "Reel cleaning"}]}'::jsonb,
  'the reminder names the overdue task');

-- Event reminders -----------------------------------------------------------------------

insert into public.clubs (id, slug, name, region_id, state) values
  ('00000000-0000-4000-a130-0000000008c1', 'vypin-anglers', 'Vypin Anglers',
   (select id from public.regions where code = 'IN-KL-EKM'), 'verified');
insert into public.club_members (club_id, user_id, role) values
  ('00000000-0000-4000-a130-0000000008c1', '00000000-0000-4000-a130-00000000000a', 'member');
insert into public.events (id, club_id, state, region_id, starts_at, ends_at) values
  ('00000000-0000-4000-a130-0000000008e1', '00000000-0000-4000-a130-0000000008c1', 'published',
   (select id from public.regions where code = 'IN-KL-EKM'),
   ((now() at time zone 'Asia/Kolkata')::date + 1 + time '06:30') at time zone 'Asia/Kolkata',
   ((now() at time zone 'Asia/Kolkata')::date + 1 + time '12:00') at time zone 'Asia/Kolkata');
insert into public.event_registrations (event_id, user_id) values
  ('00000000-0000-4000-a130-0000000008e1', '00000000-0000-4000-a130-00000000000a'),
  ('00000000-0000-4000-a130-0000000008e1', '00000000-0000-4000-a130-00000000000b');
insert into public.notification_prefs (user_id, category, enabled) values
  ('00000000-0000-4000-a130-00000000000b', 'clubs', false);
set local role service_role;
select lives_ok($$ select public.queue_event_reminders() $$, 'run the event job');
select lives_ok($$ select public.queue_event_reminders() $$, 'and again');
reset role;
select is((select array_agg(user_id) from public.notifications where kind = 'event_tomorrow'
            and user_id::text like '00000000-0000-4000-a130-%'),
  array['00000000-0000-4000-a130-00000000000a'::uuid],
  'the member gets one reminder; a member who switched clubs off gets none');

-- Advisories ----------------------------------------------------------------------------

insert into public.advisories (id, region_id, severity, ends_at) values
  ('00000000-0000-4000-a130-0000000009a1', (select id from public.regions where code = 'IN-KL'), 'danger',
   now() + interval '1 day'),
  ('00000000-0000-4000-a130-0000000009a2', (select id from public.regions where code = 'IN-KL'), 'info',
   now() + interval '1 day');
insert into public.advisory_translations (advisory_id, locale, title) values
  ('00000000-0000-4000-a130-0000000009a1', 'en', 'Rough sea, stay ashore'),
  ('00000000-0000-4000-a130-0000000009a1', 'ml', 'കടൽ പ്രക്ഷുബ്ധം');
select is((select count(*)::int from public.notifications where kind = 'advisory'
            and user_id::text like '00000000-0000-4000-a130-%'), 2,
  'a Kerala-wide danger notice reaches members in its districts; info notices do not');

select pg_temp.claims('00000000-0000-4000-a130-00000000000a');
set local role authenticated;
select is((select subject from public.my_notifications() where kind = 'event_tomorrow'), 'Vypin Anglers',
  'the inbox names the club');
select is((select payload ->> 'time' from public.my_notifications() where kind = 'event_tomorrow'), '06:30',
  'with the local start time');
select is((select subject from public.my_notifications() where kind = 'advisory'), 'Rough sea, stay ashore',
  'and the advisory title in the member''s language');
reset role;

select * from finish();
rollback;
