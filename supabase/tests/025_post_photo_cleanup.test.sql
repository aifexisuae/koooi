-- Account deletion cleanup: my_post_photo_paths lists only the caller's
-- community photo files, and guests cannot call it.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(3);

insert into auth.users (id, email, aud, role) values
  ('00000000-0000-4000-a000-00000000000a', 'anu@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-4000-a000-00000000000b', 'rahul@example.test', 'authenticated', 'authenticated');
insert into public.posts (id, author_id, kind, region_id, body, locale)
values ('00000000-0000-4000-c000-000000000001', '00000000-0000-4000-a000-00000000000a', 'story',
        (select id from public.regions where code = 'IN-KL-EKM'), 'Calm water at the jetty', 'en');
insert into public.post_photos (post_id, object_path)
values ('00000000-0000-4000-c000-000000000001', '00000000-0000-4000-c000-000000000001/a.jpg');

create function pg_temp.claims(p_sub uuid) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', p_sub, 'role', 'authenticated', 'aal', 'aal1')::text, true);
$$;

select pg_temp.claims('00000000-0000-4000-a000-00000000000a');
set local role authenticated;
select is(public.my_post_photo_paths(), array['00000000-0000-4000-c000-000000000001/a.jpg'], 'the author gets their photo paths');
reset role;
select pg_temp.claims('00000000-0000-4000-a000-00000000000b');
set local role authenticated;
select is(public.my_post_photo_paths(), '{}'::text[], 'others get none');
reset role;
set local role anon;
select throws_ok($$ select public.my_post_photo_paths() $$, '42501', null, 'guests cannot call it');
reset role;

select * from finish();
rollback;
