-- S14-02 pre-trip checklists: system templates are public; an angler starts,
-- ticks and completes only their own checklists; nobody else can read or
-- change them; tables take no direct writes.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(21);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a140-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a140-00000000000b', 'babu@example.test', 'authenticated', 'authenticated');

-- Babu's own template, which only Babu may see.
insert into public.checklist_templates (id, user_id, name, items) values
  ('00000000-0000-4000-a140-0000000000f1', '00000000-0000-4000-a140-00000000000b', 'My night trip',
   '[{"id": "torch", "label_en": "Torch", "default_checked": true}]');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated')::text, true);
$$;

select is((select array_agg(fishing_type order by sort_order) from public.checklist_templates where user_id is null),
  array['shore', 'boat', 'kayak'], 'shore, boat and kayak defaults are seeded');
select ok((select bool_and(jsonb_array_length(items) between 10 and 15) from public.checklist_templates where user_id is null),
  'each default has 10 to 15 items');

-- Guests see nothing.
set local role anon;
select throws_ok($$ select * from public.checklist_templates $$, '42501', null, 'guests cannot read templates');
select throws_ok($$ select public.start_checklist('00000000-0000-4000-c140-000000000001') $$,
  '42501', null, 'guests cannot start a checklist');
select throws_ok($$ select * from public.checklist_sessions $$, '42501', null, 'guests cannot read checklists');
reset role;

-- Anu starts a shore checklist.
select pg_temp.claims('00000000-0000-4000-a140-00000000000a');
set local role authenticated;
select is((select count(*)::int from public.checklist_templates), 3, 'Anu cannot see Babu''s template');
select throws_ok($$ select public.start_checklist('00000000-0000-4000-a140-0000000000f1') $$,
  'P0002', null, 'Anu cannot start from Babu''s template');
select lives_ok($$ select public.start_checklist('00000000-0000-4000-c140-000000000001', '  Fort Kochi at dawn  ') $$,
  'Anu starts a shore checklist');
select is((select trip_note from public.checklist_sessions), 'Fort Kochi at dawn', 'the trip note is trimmed');
select set_config('test.sid', (select id::text from public.checklist_sessions), true);
select is((select jsonb_array_length(items) from public.checklist_sessions), 15, 'the items are a snapshot of the template');
select is((select public.set_checklist_item((select id from public.checklist_sessions), 'bait', true)
             @> '[{"id": "bait", "checked": true}]'), true, 'Anu ticks an item');
select throws_ok($$ select public.set_checklist_item((select id from public.checklist_sessions), 'nope', true) $$,
  'P0002', null, 'unknown items are refused');
select throws_ok($$ insert into public.checklist_sessions (user_id, template_name, items)
                    values ('00000000-0000-4000-a140-00000000000a', 'x', '[]') $$,
  '42501', null, 'no direct inserts');
select throws_ok($$ update public.checklist_templates set name = 'Hacked' $$, '42501', null, 'no direct template edits');
reset role;

-- Babu cannot see or change Anu's checklist.
select pg_temp.claims('00000000-0000-4000-a140-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.checklist_sessions), 0, 'Babu cannot read Anu''s checklist');
select throws_ok($$ select public.set_checklist_item(current_setting('test.sid')::uuid, 'bait', false) $$,
  'P0002', null, 'Babu cannot tick Anu''s checklist');
select throws_ok($$ select public.complete_checklist(current_setting('test.sid')::uuid) $$,
  'P0002', null, 'Babu cannot complete Anu''s checklist');
select is((select count(*)::int from public.checklist_templates), 4, 'Babu sees his own template too');
reset role;

-- Anu heads out; the checklist is then closed.
select pg_temp.claims('00000000-0000-4000-a140-00000000000a');
set local role authenticated;
select isnt((select public.complete_checklist((select id from public.checklist_sessions))), null, 'Head out completes it');
select throws_ok($$ select public.set_checklist_item((select id from public.checklist_sessions), 'water', true) $$,
  '55000', null, 'a completed checklist cannot change');
select lives_ok($$ select public.delete_checklist((select id from public.checklist_sessions)) $$, 'Anu deletes it');
reset role;

select * from finish();
rollback;
