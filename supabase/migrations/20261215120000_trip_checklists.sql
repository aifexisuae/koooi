-- S14-02 Pre-trip checklist. An angler picks a template (a system default or
-- their own), ticks items off and taps "Head out". Templates hold their item
-- labels in every app language; a session keeps a snapshot of the items with
-- their ticked state, so later template edits never change a past checklist.
--
-- Reads (signed in only): system templates plus my own; my sessions (RLS). Writes go
-- through the functions below only (no insert, update or delete grants).
-- System templates are seeded by 20261215121000_trip_checklists_seed.sql.

create table public.checklist_templates (
  id            uuid primary key default gen_random_uuid(),
  -- Null for a system default, else the angler who owns it.
  user_id       uuid references auth.users (id) on delete cascade,
  -- English name; the other languages fall back to it when missing.
  name          text not null check (char_length(btrim(name)) between 2 and 60),
  name_ml       text check (name_ml is null or char_length(name_ml) <= 60),
  name_hi       text check (name_hi is null or char_length(name_hi) <= 60),
  name_ar       text check (name_ar is null or char_length(name_ar) <= 60),
  fishing_type  text not null default 'any'
                check (fishing_type in ('boat', 'shore', 'kayak', 'backwater', 'offshore', 'any')),
  -- Ordered [{ id, label_en, label_ml, label_hi, label_ar, default_checked }].
  items         jsonb not null
                check (jsonb_typeof(items) = 'array' and jsonb_array_length(items) between 1 and 40),
  sort_order    smallint not null default 100,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index checklist_templates_owner on public.checklist_templates (user_id);

create table public.checklist_sessions (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users (id) on delete cascade,
  template_id   uuid references public.checklist_templates (id) on delete set null,
  -- The template's name when the session started (kept if it is deleted).
  template_name text not null,
  trip_note     text check (trip_note is null or char_length(trip_note) <= 280),
  -- Snapshot: [{ id, label_en, label_ml, label_hi, label_ar, checked }].
  items         jsonb not null check (jsonb_typeof(items) = 'array'),
  created_at    timestamptz not null default now(),
  completed_at  timestamptz
);

create index checklist_sessions_owner on public.checklist_sessions (user_id, created_at desc);

alter table public.checklist_templates enable row level security;
alter table public.checklist_sessions enable row level security;

create policy checklist_templates_read on public.checklist_templates
  for select to authenticated
  using (user_id is null or user_id = (select auth.uid()));

create policy checklist_sessions_owner_read on public.checklist_sessions
  for select to authenticated
  using (user_id = (select auth.uid()));

grant select on public.checklist_templates to authenticated;
grant select on public.checklist_sessions to authenticated;

-- Starts a checklist from a template the caller can see. Items start ticked
-- when the template says so. Returns the new session id.
create or replace function public.start_checklist(p_template_id uuid, p_trip_note text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_tpl public.checklist_templates;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  select * into v_tpl from public.checklist_templates t
   where t.id = p_template_id and (t.user_id is null or t.user_id = v_uid);
  if v_tpl.id is null then
    raise exception 'template not found' using errcode = 'P0002';
  end if;
  if (select count(*) from public.checklist_sessions s
       where s.user_id = v_uid and s.created_at > now() - interval '1 day') >= 50 then
    raise exception 'too many checklists today' using errcode = '54000';
  end if;
  insert into public.checklist_sessions (user_id, template_id, template_name, trip_note, items)
  values (
    v_uid, v_tpl.id, v_tpl.name, nullif(btrim(p_trip_note), ''),
    (select coalesce(jsonb_agg(
              (i - 'default_checked') || jsonb_build_object('checked', coalesce((i ->> 'default_checked')::boolean, false))
              order by n), '[]'::jsonb)
       from jsonb_array_elements(v_tpl.items) with ordinality as e(i, n)))
  returning id into v_id;
  return v_id;
end;
$$;

-- Ticks or unticks one item of one of my open checklists. Returns the items.
create or replace function public.set_checklist_item(p_session_id uuid, p_item_id text, p_checked boolean)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_items jsonb;
  v_done timestamptz;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  select s.items, s.completed_at into v_items, v_done
    from public.checklist_sessions s
   where s.id = p_session_id and s.user_id = v_uid
   for update;
  if v_items is null then
    raise exception 'checklist not found' using errcode = 'P0002';
  end if;
  if v_done is not null then
    raise exception 'checklist already completed' using errcode = '55000';
  end if;
  if not exists (select 1 from jsonb_array_elements(v_items) i where i ->> 'id' = p_item_id) then
    raise exception 'item not found' using errcode = 'P0002';
  end if;
  select jsonb_agg(case when i ->> 'id' = p_item_id
                        then i || jsonb_build_object('checked', coalesce(p_checked, false))
                        else i end order by n)
    into v_items
    from jsonb_array_elements(v_items) with ordinality as e(i, n);
  update public.checklist_sessions set items = v_items where id = p_session_id;
  return v_items;
end;
$$;

-- "Head out": marks one of my checklists complete. Calling it again keeps
-- the first time. Returns when it was completed.
create or replace function public.complete_checklist(p_session_id uuid)
returns timestamptz
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_at timestamptz;
begin
  if v_uid is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  update public.checklist_sessions s
     set completed_at = coalesce(s.completed_at, now())
   where s.id = p_session_id and s.user_id = v_uid
  returning s.completed_at into v_at;
  if v_at is null then
    raise exception 'checklist not found' using errcode = 'P0002';
  end if;
  return v_at;
end;
$$;

-- Deletes one of my checklists.
create or replace function public.delete_checklist(p_session_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'sign in required' using errcode = '42501';
  end if;
  delete from public.checklist_sessions s where s.id = p_session_id and s.user_id = (select auth.uid());
  if not found then
    raise exception 'checklist not found' using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.start_checklist(uuid, text) from public, anon;
revoke all on function public.set_checklist_item(uuid, text, boolean) from public, anon;
revoke all on function public.complete_checklist(uuid) from public, anon;
revoke all on function public.delete_checklist(uuid) from public, anon;
grant execute on function public.start_checklist(uuid, text) to authenticated;
grant execute on function public.set_checklist_item(uuid, text, boolean) to authenticated;
grant execute on function public.complete_checklist(uuid) to authenticated;
grant execute on function public.delete_checklist(uuid) to authenticated;
