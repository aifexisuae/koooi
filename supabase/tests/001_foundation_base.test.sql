-- S2-02 foundation base: schemas, extensions, default-deny privileges.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = extensions, public;

select plan(12);

select has_schema('private', 'private schema exists');
select has_extension('postgis', 'postgis installed');
select has_extension('pgcrypto', 'pgcrypto installed');

select ok(not has_schema_privilege('anon', 'private', 'USAGE'), 'anon cannot use private schema');
select ok(not has_schema_privilege('authenticated', 'private', 'USAGE'), 'authenticated cannot use private schema');

-- New objects created by the migration role must not be reachable by API roles.
create table public.zz_default_probe (id int);
create function public.zz_default_probe_fn() returns int language sql as 'select 1';

select ok(not has_table_privilege('anon', 'public.zz_default_probe', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER'),
  'new public table grants nothing to anon');
select ok(not has_table_privilege('authenticated', 'public.zz_default_probe', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER'),
  'new public table grants nothing to authenticated');
select ok(not has_function_privilege('anon', 'public.zz_default_probe_fn()', 'EXECUTE'),
  'new public function not executable by anon');
select ok(not has_function_privilege('authenticated', 'public.zz_default_probe_fn()', 'EXECUTE'),
  'new public function not executable by authenticated');

select ok(not has_function_privilege('authenticated', 'private.set_updated_at()', 'EXECUTE'),
  'helper set_updated_at not executable by authenticated');

-- Helpers behave as expected.
create table public.zz_helper_probe (id int primary key, version int not null default 1, updated_at timestamptz not null default '2000-01-01');
create trigger t_upd before update on public.zz_helper_probe for each row execute function private.set_updated_at();
create trigger t_ver before update on public.zz_helper_probe for each row execute function private.bump_version();
insert into public.zz_helper_probe (id) values (1);
update public.zz_helper_probe set id = 1;
select is((select version from public.zz_helper_probe), 2, 'bump_version increments version');
select ok((select updated_at > '2000-01-01' from public.zz_helper_probe), 'set_updated_at refreshes updated_at');

select * from finish();
rollback;
