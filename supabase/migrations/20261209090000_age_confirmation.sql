-- S9-04 (D-24): record the 18+ confirmation as a consent, and enforce it in
-- the backend. While onboarding.require_adult_confirmation is on, the terms
-- cannot be accepted until the person has confirmed they are 18 or older.
-- Rollback: restore the previous record_consent body and check constraint
-- (no data loss: age_18 rows can be deleted first).

alter table public.consents drop constraint consents_consent_type_check;
alter table public.consents add constraint consents_consent_type_check
  check (consent_type in ('terms', 'privacy', 'exact_location', 'marketing', 'ai_training', 'age_18'));

create or replace function public.record_consent(p_type text, p_version text)
returns public.consents
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.consents;
begin
  if v_uid is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  if p_type = 'terms'
     and coalesce((select (c.value #>> '{}')::boolean from public.app_config c
                    where c.key = 'onboarding.require_adult_confirmation'), false)
     and not exists (select 1 from public.consents
                      where user_id = v_uid and consent_type = 'age_18' and withdrawn_at is null) then
    raise exception 'confirm you are 18 or older first' using errcode = '22023';
  end if;

  select * into v_row
    from public.consents
   where user_id = v_uid and consent_type = p_type and withdrawn_at is null;

  if found and v_row.version = p_version then
    return v_row;  -- idempotent
  end if;

  update public.consents
     set withdrawn_at = now()
   where user_id = v_uid and consent_type = p_type and withdrawn_at is null;

  insert into public.consents (user_id, consent_type, version)
  values (v_uid, p_type, p_version)
  returning * into v_row;

  return v_row;
end;
$$;

revoke all on function public.record_consent(text, text) from public, anon, authenticated;
grant execute on function public.record_consent(text, text) to authenticated;
