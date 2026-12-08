-- S6-07 support: members open tickets and follow only their own; support
-- staff need the role, MFA and a reason; an answer notifies the member;
-- replies reopen; staff names and member emails are not exposed.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(16);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000f1', 'support@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000f1', 'support', 'test support agent');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

create temp table refs (name text primary key, id uuid) on commit drop;
grant select, insert, update on refs to authenticated, anon;

-- Anu opens a ticket.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
insert into refs values ('t', public.open_ticket('app_problem', 'Photos will not upload', 'The upload spins forever on my phone.'));
select is((select state from public.my_tickets()), 'open', 'the member sees the open ticket');
select is((select count(*)::int from public.my_ticket_messages((select id from refs where name = 't'))), 1, 'the first message is saved');
select throws_ok($$ select public.open_ticket('billing', 'Hello there', 'Some message text') $$, '23514', null, 'unknown categories are refused');
select throws_ok($$ select * from public.tickets $$, '42501', null, 'tickets table is closed');
select throws_ok($$ select * from public.ticket_messages $$, '42501', null, 'ticket messages table is closed');
reset role;

-- Rahul cannot see or reply to it; anonymous users cannot open tickets.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b', 'aal2');
set local role authenticated;
select is((select count(*)::int from public.my_ticket_messages((select id from refs where name = 't'))), 0, 'others cannot read the thread');
select throws_ok($$ select public.reply_ticket((select id from refs where name = 't'), 'me too') $$, 'P0002', null, 'others cannot reply');
select throws_ok($$ select * from public.admin_ticket_queue() $$, '42501', null, 'members cannot open the support queue');
reset role;
set local role anon;
select throws_ok($$ select public.open_ticket('other', 'Hello there', 'Some message text') $$, '42501', null, 'guests cannot open tickets');
reset role;

-- Support needs MFA; then answers.
select pg_temp.claims('00000000-0000-4000-a000-0000000000f1', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_ticket_queue() $$, '42501', null, 'support needs MFA');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000f1', 'aal2');
set local role authenticated;
select is((select subject from public.admin_ticket_queue()), 'Photos will not upload', 'support sees the ticket');
select ok(not exists (
  select 1 from information_schema.parameters
   where specific_name like 'admin_ticket_queue%' and parameter_mode = 'OUT' and parameter_name in ('email', 'user_id')),
  'the queue exposes no email or user id');
select lives_ok($$ select public.admin_answer_ticket((select id from refs where name = 't'),
  'Please update the app and try again.', false, 'answering ticket') $$, 'support answers');
reset role;

-- Anu gets an inbox entry, sees the answer, and her reply reopens the ticket.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is((select ticket_id from public.my_notifications() where kind = 'ticket_reply'), (select id from refs where name = 't'),
  'the answer reaches the inbox');
select is((select count(*)::int from public.my_ticket_messages((select id from refs where name = 't')) where from_staff),
  1, 'the answer is marked as from support');
do $do$ begin perform public.reply_ticket((select id from refs where name = 't'), 'Still failing after the update.'); end $do$;
select is((select state from public.my_tickets()), 'open', 'a member reply reopens the ticket');
reset role;

select * from finish();
rollback;
