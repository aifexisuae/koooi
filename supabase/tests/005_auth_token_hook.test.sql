-- S2-06 access token hook: roles in the token, and nobody else can call it.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(7);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'b@example.test', 'authenticated', 'authenticated');

insert into public.role_grants (user_id, role, reason, created_at, expires_at, revoked_at, revoke_reason) values
  ('00000000-0000-4000-a000-00000000000a', 'moderator', 'active grant', now(), null, null, null),
  ('00000000-0000-4000-a000-00000000000a', 'admin',     'active grant', now(), now() + interval '1 day', null, null),
  ('00000000-0000-4000-a000-00000000000a', 'curator',   'expired grant', now() - interval '2 days', now() - interval '1 day', null, null),
  ('00000000-0000-4000-a000-00000000000a', 'finance',   'revoked grant', now(), null, now(), 'removed');

create function pg_temp.hook(p_user uuid) returns jsonb language sql as $$
  select private.custom_access_token_hook(jsonb_build_object(
    'user_id', p_user,
    'claims', jsonb_build_object('sub', p_user, 'role', 'authenticated', 'aal', 'aal1')));
$$;

select is(pg_temp.hook('00000000-0000-4000-a000-00000000000a') -> 'claims' -> 'app_roles',
  '["admin", "moderator"]'::jsonb, 'token lists only active, unexpired, unrevoked roles');
select is(pg_temp.hook('00000000-0000-4000-a000-00000000000b') -> 'claims' -> 'app_roles',
  '[]'::jsonb, 'user without roles gets an empty list');
select is(pg_temp.hook('00000000-0000-4000-a000-00000000000b') -> 'claims' ->> 'aal',
  'aal1', 'existing claims are kept');

select ok(has_function_privilege('supabase_auth_admin', 'private.custom_access_token_hook(jsonb)', 'EXECUTE'),
  'auth service can run the hook');
select ok(not has_function_privilege('authenticated', 'private.custom_access_token_hook(jsonb)', 'EXECUTE'),
  'signed-in users cannot run the hook');
select ok(not has_function_privilege('anon', 'private.custom_access_token_hook(jsonb)', 'EXECUTE'),
  'guests cannot run the hook');
select ok(not has_table_privilege('supabase_auth_admin', 'public.role_grants', 'SELECT,INSERT,UPDATE,DELETE'),
  'auth service has no direct access to role grants');

select * from finish();
rollback;
