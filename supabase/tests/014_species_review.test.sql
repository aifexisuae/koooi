-- S5-03 species review: anglers suggest fish (own rows only, capped);
-- curators with MFA and a reason read names and suggestions (no author)
-- and resolve them with an audit entry; anglers and anon are refused.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(15);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-0000000000c0', 'curator@example.test', 'authenticated', 'authenticated');
insert into public.role_grants (user_id, role, reason) values
  ('00000000-0000-4000-a000-0000000000c0', 'curator', 'test curator grant');

create function pg_temp.claims(p_sub uuid, p_aal text default 'aal1') returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', p_aal)::text, true);
$$;

-- Anu suggests a fish.
select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select lives_ok($$ select public.suggest_species('Kallada', 'ml', 'Gerres filamentosus', 'Seen at Ashtamudi') $$, 'angler can suggest a fish');
select is((select count(*)::int from public.species_suggestions), 1, 'angler sees their suggestion');
select throws_ok($$ insert into public.species_suggestions (proposed_name, locale) values ('x y', 'en') $$, '42501', null,
  'suggestions cannot be written directly');
select throws_ok($$ select * from public.admin_species_suggestions() $$, '42501', null, 'anglers cannot read the suggestion queue');
select throws_ok($$ select * from public.admin_species_names('pearl-spot') $$, '42501', null, 'anglers cannot use curator reads');
select throws_ok($$ select public.resolve_species_suggestion((select id from public.species_suggestions), 'accepted', 'looks right') $$,
  '42501', null, 'anglers cannot resolve suggestions');
do $do$ begin for i in 1..9 loop perform public.suggest_species('Fish ' || i, 'en'); end loop; end $do$;
select throws_ok($$ select public.suggest_species('One too many', 'en') $$, '54000', null, 'open suggestions are capped at ten');
reset role;

-- Rahul sees none of Anu's suggestions.
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is((select count(*)::int from public.species_suggestions), 0, 'another angler sees no suggestions');
reset role;

-- Curator with MFA.
select pg_temp.claims('00000000-0000-4000-a000-0000000000c0', 'aal1');
set local role authenticated;
select throws_ok($$ select * from public.admin_species_suggestions() $$, '42501', null, 'curator without MFA is refused');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-0000000000c0', 'aal2');
set local role authenticated;
select is((select count(*)::int from public.admin_species_suggestions()), 10, 'curator sees open suggestions');
select ok(not exists (select 1 from information_schema.parameters
                       where specific_name like 'admin_species_suggestions%' and parameter_mode = 'OUT'
                         and parameter_name in ('owner_id', 'email')),
  'the queue carries no author identity');
select is((select array_agg(locale order by locale) from public.admin_species_names('pearl-spot')), array['ar', 'en', 'hi', 'ml'],
  'curator reads names in all four languages');
select lives_ok($$ select public.resolve_species_suggestion(
                     (select id from public.admin_species_suggestions() where proposed_name = 'Kallada'),
                     'accepted', 'matches catalogue entry', 'orange-chromide') $$, 'curator accepts a suggestion');
select throws_ok($$ select public.resolve_species_suggestion(
                     (select id from public.admin_species_suggestions() where proposed_name = 'Fish 1'), 'rejected', 'no') $$,
  '22023', null, 'a reason is required');
reset role;
select is((select count(*)::int from private.audit_log where action = 'species.suggestion'), 1, 'resolution is audited');

select * from finish();
rollback;
