-- S4-07 admin app reads. Every read needs a staff role, a multi-factor
-- session (aal2) and a reason, like the admin writes that already exist.

-- Flags with descriptions and who changed them last (admin only).
create or replace function public.admin_list_flags(p_reason text default 'view flags')
returns table (key text, enabled boolean, description text, updated_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_admin(p_reason);
  return query
    select f.key, f.enabled, f.description, f.updated_at
      from public.feature_flags f
     order by f.key;
end;
$$;

-- Latest audit entries (admin only). Before/after values stay in the
-- database; the list shows what changed, by whom and why.
create or replace function public.admin_audit_log(p_limit integer default 50, p_reason text default 'view audit log')
returns table (id bigint, occurred_at timestamptz, actor_email text, actor_aal text,
               action text, entity_type text, entity_id text, reason text)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_admin(p_reason);
  return query
    select a.id, a.occurred_at, u.email::text, a.actor_aal, a.action, a.entity_type, a.entity_id, a.reason
      from private.audit_log a
      left join auth.users u on u.id = a.actor_id
     order by a.occurred_at desc, a.id desc
     limit least(greatest(coalesce(p_limit, 50), 1), 200);
end;
$$;

-- Species that are not approved yet, for curators (or admins).
create or replace function public.admin_species_queue(p_reason text default 'review species')
returns table (slug text, scientific_name text, common_name text, malayalam_name text,
               habitat text, review_state text, source text)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('curator', p_reason);
  return query
    select s.slug, s.scientific_name, en.common_name, ml.common_name, s.habitat, s.review_state, s.source
      from public.species s
      left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
      left join public.species_translations ml on ml.species_id = s.id and ml.locale = 'ml'
     where s.review_state <> 'approved'
     order by s.sort_order, s.slug;
end;
$$;

revoke all on function public.admin_list_flags(text) from public, anon;
revoke all on function public.admin_audit_log(integer, text) from public, anon;
revoke all on function public.admin_species_queue(text) from public, anon;
grant execute on function public.admin_list_flags(text) to authenticated;
grant execute on function public.admin_audit_log(integer, text) to authenticated;
grant execute on function public.admin_species_queue(text) to authenticated;
