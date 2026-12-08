-- S5-03 Species review (FR-04, admin): curators edit names in all four
-- languages and review fish that anglers suggest. Suggestions are private
-- to their author until a curator reads them; curators see the text only,
-- never the author's identity or any location.

create table public.species_suggestions (
  id             uuid primary key default gen_random_uuid(),
  owner_id       uuid not null default auth.uid() references auth.users (id) on delete cascade,
  proposed_name  text not null check (char_length(btrim(proposed_name)) between 2 and 80),
  scientific     text check (scientific is null or char_length(btrim(scientific)) between 3 and 120),
  locale         text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  note           text check (note is null or char_length(note) <= 500),
  state          text not null default 'open' check (state in ('open', 'accepted', 'rejected')),
  species_id     uuid references public.species (id) on delete set null,
  reviewed_at    timestamptz,
  created_at     timestamptz not null default now()
);

create index species_suggestions_open on public.species_suggestions (created_at) where state = 'open';
create index species_suggestions_owner on public.species_suggestions (owner_id);

alter table public.species_suggestions enable row level security;
grant select on public.species_suggestions to authenticated;
create policy species_suggestions_owner_read on public.species_suggestions for select to authenticated
  using (owner_id = (select auth.uid()));
-- No write grants: suggest_species and resolve_species_suggestion only.

-- An angler suggests a fish that is not in the catalogue. At most 10 open
-- suggestions per person keeps the queue usable.
create or replace function public.suggest_species(
  p_name text, p_locale text, p_scientific text default null, p_note text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  if (select count(*) from public.species_suggestions s where s.owner_id = v_uid and s.state = 'open') >= 10 then
    raise exception 'too many open suggestions' using errcode = '54000';
  end if;
  insert into public.species_suggestions (owner_id, proposed_name, scientific, locale, note)
  values (v_uid, btrim(p_name), nullif(btrim(p_scientific), ''), p_locale, nullif(btrim(p_note), ''))
  returning id into v_id;
  return v_id;
end;
$$;

-- Curator view of one species: names and descriptions in every language.
create or replace function public.admin_species_names(p_slug text, p_reason text default 'review species names')
returns table (locale text, common_name text, description text)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('curator', p_reason);
  return query
    select l.locale, t.common_name, t.description
      from unnest(array['ml', 'en', 'hi', 'ar']) with ordinality as l(locale, n)
      left join public.species s on s.slug = p_slug
      left join public.species_translations t on t.species_id = s.id and t.locale = l.locale
     where exists (select 1 from public.species x where x.slug = p_slug)
     order by l.n;
end;
$$;

-- Open suggestions for curators: text only, no author or location.
create or replace function public.admin_species_suggestions(p_reason text default 'review species suggestions')
returns table (id uuid, proposed_name text, scientific text, locale text, note text, created_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_staff('curator', p_reason);
  return query
    select s.id, s.proposed_name, s.scientific, s.locale, s.note, s.created_at
      from public.species_suggestions s
     where s.state = 'open'
     order by s.created_at
     limit 200;
end;
$$;

-- Accept (optionally linking an existing species) or reject a suggestion.
create or replace function public.resolve_species_suggestion(
  p_id uuid, p_state text, p_reason text, p_species_slug text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_species uuid;
begin
  perform private.require_staff('curator', p_reason);
  if p_state not in ('accepted', 'rejected') then
    raise exception 'state must be accepted or rejected' using errcode = '22023';
  end if;
  if p_species_slug is not null then
    select id into v_species from public.species where slug = p_species_slug;
    if v_species is null then
      raise exception 'species not found' using errcode = 'P0002';
    end if;
  end if;
  update public.species_suggestions
     set state = p_state, species_id = v_species, reviewed_at = now()
   where id = p_id and state = 'open';
  if not found then
    raise exception 'open suggestion not found' using errcode = 'P0002';
  end if;
  perform private.write_audit('species.suggestion', 'species_suggestion', p_id::text, p_reason,
    jsonb_build_object('state', 'open'), jsonb_build_object('state', p_state, 'species', p_species_slug));
end;
$$;

revoke all on function public.suggest_species(text, text, text, text) from public, anon;
revoke all on function public.admin_species_names(text, text) from public, anon;
revoke all on function public.admin_species_suggestions(text) from public, anon;
revoke all on function public.resolve_species_suggestion(uuid, text, text, text) from public, anon;
grant execute on function public.suggest_species(text, text, text, text) to authenticated;
grant execute on function public.admin_species_names(text, text) to authenticated;
grant execute on function public.admin_species_suggestions(text) to authenticated;
grant execute on function public.resolve_species_suggestion(uuid, text, text, text) to authenticated;
