-- Google sign-in flags (D-20): off until the owner turns them on, readable
-- before sign-in, and not writable by clients.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(4);

set local role anon;
select is((select enabled from public.get_flags() where key = 'auth.google_mobile'), false, 'mobile Google sign-in is off by default and visible to guests');
select is((select enabled from public.get_flags() where key = 'auth.google_web'), false, 'web Google sign-in is still off');
select throws_ok($$ update public.feature_flags set enabled = true where key = 'auth.google_mobile' $$, '42501', null, 'guests cannot turn it on');
reset role;

set local role authenticated;
select throws_ok($$ update public.feature_flags set enabled = true where key = 'auth.google_mobile' $$, '42501', null, 'signed-in users cannot turn it on');
reset role;

select * from finish();
rollback;
