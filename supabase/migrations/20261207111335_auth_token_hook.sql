-- S2-06 Access token hook (SEC-03).
-- Adds the user's active platform roles to the access token as `app_roles`,
-- so web, mobile and admin can show or hide staff features. The database
-- still checks roles itself for every privileged action.

create or replace function private.custom_access_token_hook(event jsonb)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_claims jsonb := coalesce(event -> 'claims', '{}'::jsonb);
  v_roles  jsonb;
begin
  select coalesce(jsonb_agg(r.role order by r.role), '[]'::jsonb)
    into v_roles
    from (
      select distinct g.role
        from public.role_grants g
       where g.user_id = (event ->> 'user_id')::uuid
         and g.revoked_at is null
         and (g.expires_at is null or g.expires_at > now())
    ) r;

  v_claims := jsonb_set(v_claims, '{app_roles}', v_roles, true);
  return jsonb_set(event, '{claims}', v_claims, true);
end;
$$;

revoke all on function private.custom_access_token_hook(jsonb) from public, anon, authenticated;
grant usage on schema private to supabase_auth_admin;
grant execute on function private.custom_access_token_hook(jsonb) to supabase_auth_admin;
