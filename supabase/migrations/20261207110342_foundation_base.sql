-- S2-02 Foundation base (SEC-01).
-- Schemas, extensions, default-deny privileges and shared helpers.
-- Every exposed object must be granted explicitly in its own migration.

-- Extensions ------------------------------------------------------------------
create extension if not exists postgis with schema extensions;
create extension if not exists pgcrypto with schema extensions;

-- Private schema: never exposed through the Data API ---------------------------
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to service_role;

-- Default privileges: objects created by the migration role grant nothing to
-- the API roles. service_role keeps access for server-side jobs.
alter default privileges for role postgres in schema public
  revoke all on tables from public, anon, authenticated;
alter default privileges for role postgres in schema public
  revoke all on sequences from public, anon, authenticated;
alter default privileges for role postgres in schema public
  revoke execute on functions from public, anon, authenticated;

-- PostgreSQL grants EXECUTE to PUBLIC on every new function unless the
-- role-wide default is revoked; schema-level revokes cannot remove it.
alter default privileges for role postgres
  revoke execute on functions from public;

alter default privileges for role postgres in schema private
  revoke all on tables from public, anon, authenticated;
alter default privileges for role postgres in schema private
  revoke all on sequences from public, anon, authenticated;
alter default privileges for role postgres in schema private
  revoke execute on functions from public, anon, authenticated;

-- Shared helpers ---------------------------------------------------------------
-- Keeps updated_at current on every row change.
create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- Increments the row version used by offline sync (doc 02, 5).
create or replace function private.bump_version()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.version := coalesce(old.version, 0) + 1;
  return new;
end;
$$;

revoke all on function private.set_updated_at() from public, anon, authenticated;
revoke all on function private.bump_version() from public, anon, authenticated;
