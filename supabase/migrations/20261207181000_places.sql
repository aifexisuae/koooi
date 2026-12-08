-- S4-02 Places: private spots and curated public places (FR-02, FR-03, SEC).
-- Private spots belong to one angler and are never readable by anyone else.
-- Their only public trace is a district (public locality) derived on the
-- server. Public places are curated, published points with names.

-- Approximate district centres, used to derive a public locality until
-- district boundaries are loaded (boundary wins when present).
alter table public.regions add column centroid extensions.geography(Point, 4326);

update public.regions r
   set centroid = extensions.st_setsrid(extensions.st_makepoint(v.lng, v.lat), 4326)::extensions.geography
  from (values
    ('IN-KL-TVM', 8.52, 76.94), ('IN-KL-KLM', 8.89, 76.61), ('IN-KL-PTA', 9.26, 76.79),
    ('IN-KL-ALP', 9.50, 76.34), ('IN-KL-KTM', 9.59, 76.52), ('IN-KL-IDK', 9.85, 76.97),
    ('IN-KL-EKM', 9.98, 76.30), ('IN-KL-TSR', 10.53, 76.21), ('IN-KL-PKD', 10.78, 76.65),
    ('IN-KL-MLP', 11.07, 76.07), ('IN-KL-KKD', 11.26, 75.78), ('IN-KL-WYD', 11.69, 76.08),
    ('IN-KL-KNR', 11.87, 75.37), ('IN-KL-KSD', 12.50, 74.99)
  ) as v(code, lat, lng)
 where r.code = v.code;

-- District for a point: containing boundary first, else the nearest district
-- centre within 80 km. Null when nothing is close (no guessing abroad).
create or replace function private.locality_for(p_point extensions.geography)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (select r.id from public.regions r
      where r.level = 'district' and r.enabled and r.boundary is not null
        and extensions.st_contains(r.boundary, p_point::extensions.geometry)
      limit 1),
    (select r.id from public.regions r
      where r.level = 'district' and r.enabled and r.centroid is not null
        and extensions.st_dwithin(r.centroid, p_point, 80000)
      order by extensions.st_distance(r.centroid, p_point)
      limit 1));
$$;

revoke all on function private.locality_for(extensions.geography) from public, anon, authenticated;

-- Private spots ---------------------------------------------------------------------
create table public.private_spots (
  id                  uuid primary key default gen_random_uuid(),
  owner_id            uuid not null default auth.uid() references auth.users (id) on delete cascade,
  client_uuid         uuid not null,
  label               text not null check (char_length(btrim(label)) between 1 and 80),
  notes               text check (notes is null or char_length(notes) <= 1000),
  water_type          text not null check (water_type in ('backwater', 'river', 'sea', 'reservoir', 'pond', 'lake', 'canal')),
  point               extensions.geography(Point, 4326) not null,
  public_locality_id  uuid references public.regions (id) on delete set null,
  version             integer not null default 1,
  deleted_at          timestamptz,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  unique (owner_id, client_uuid)
);

create index private_spots_owner on public.private_spots (owner_id, updated_at);
create index private_spots_point on public.private_spots using gist (point);

create or replace function private.private_spot_derive()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Owner and locality are always the server's, never the client's.
  if tg_op = 'INSERT' then
    new.owner_id := auth.uid();
  else
    new.owner_id := old.owner_id;
  end if;
  new.public_locality_id := private.locality_for(new.point);
  return new;
end;
$$;

revoke all on function private.private_spot_derive() from public, anon, authenticated;

create trigger private_spots_derive
  before insert or update on public.private_spots
  for each row execute function private.private_spot_derive();

create trigger private_spots_set_updated_at
  before update on public.private_spots
  for each row execute function private.set_updated_at();

create trigger private_spots_bump_version
  before update on public.private_spots
  for each row execute function private.bump_version();

alter table public.private_spots enable row level security;

grant select, insert, update on public.private_spots to authenticated;

create policy private_spots_owner_select on public.private_spots
  for select to authenticated
  using (owner_id = (select auth.uid()));

create policy private_spots_owner_insert on public.private_spots
  for insert to authenticated
  with check (owner_id = (select auth.uid()));

create policy private_spots_owner_update on public.private_spots
  for update to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

-- Deletion is a soft delete through save/delete functions so other devices sync it.

-- Offline-friendly save: idempotent on (owner, client_uuid); rejects a stale
-- base version so two devices cannot silently overwrite each other.
create or replace function public.save_private_spot(
  p_client_uuid uuid, p_label text, p_lat double precision, p_lng double precision,
  p_water_type text, p_notes text default null, p_base_version integer default null)
returns table (id uuid, version integer, public_locality_id uuid)
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.private_spots;
begin
  if v_uid is null then
    raise exception 'sign-in required' using errcode = '42501';
  end if;
  if p_lat is null or p_lng is null or p_lat not between -90 and 90 or p_lng not between -180 and 180 then
    raise exception 'invalid coordinates' using errcode = '22023';
  end if;
  select * into v_row from public.private_spots s
   where s.owner_id = v_uid and s.client_uuid = p_client_uuid
   for update;
  if not found then
    insert into public.private_spots (client_uuid, label, notes, water_type, point)
    values (p_client_uuid, p_label, p_notes, p_water_type,
            extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography)
    returning * into v_row;
  else
    if p_base_version is not null and p_base_version <> v_row.version then
      raise exception 'version conflict' using errcode = '40001',
        detail = format('server version %s', v_row.version);
    end if;
    update public.private_spots s
       set label = p_label, notes = p_notes, water_type = p_water_type, deleted_at = null,
           point = extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography
     where s.id = v_row.id
    returning * into v_row;
  end if;
  return query select v_row.id, v_row.version, v_row.public_locality_id;
end;
$$;

create or replace function public.delete_private_spot(p_id uuid)
returns void
language sql
security invoker
set search_path = ''
as $$
  update public.private_spots set deleted_at = now() where id = p_id and deleted_at is null;
$$;

-- The owner's spots (with coordinates), including deletions since a time for sync.
create or replace function public.list_my_spots(p_since timestamptz default null)
returns table (
  id uuid, client_uuid uuid, label text, notes text, water_type text,
  lat double precision, lng double precision, public_locality_id uuid,
  version integer, deleted boolean, updated_at timestamptz)
language sql
stable
security invoker
set search_path = ''
as $$
  select s.id, s.client_uuid, s.label, s.notes, s.water_type,
         extensions.st_y(s.point::extensions.geometry), extensions.st_x(s.point::extensions.geometry),
         s.public_locality_id, s.version, s.deleted_at is not null, s.updated_at
    from public.private_spots s
   where s.owner_id = (select auth.uid())
     and (p_since is null or s.updated_at > p_since)
     and (p_since is not null or s.deleted_at is null)
   order by s.updated_at;
$$;

revoke all on function public.save_private_spot(uuid, text, double precision, double precision, text, text, integer) from public, anon;
revoke all on function public.delete_private_spot(uuid) from public, anon;
revoke all on function public.list_my_spots(timestamptz) from public, anon;
grant execute on function public.save_private_spot(uuid, text, double precision, double precision, text, text, integer) to authenticated;
grant execute on function public.delete_private_spot(uuid) to authenticated;
grant execute on function public.list_my_spots(timestamptz) to authenticated;

-- Public places (curated) ---------------------------------------------------------------
create table public.public_places (
  id                 uuid primary key default gen_random_uuid(),
  slug               text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  water_type         text not null check (water_type in ('backwater', 'river', 'sea', 'reservoir', 'pond', 'lake', 'canal')),
  point              extensions.geography(Point, 4326) not null,
  region_id          uuid references public.regions (id) on delete set null,
  access_status      text not null default 'open' check (access_status in ('open', 'permit', 'restricted', 'closed')),
  moderation_state   text not null default 'draft' check (moderation_state in ('draft', 'published', 'unpublished')),
  source             text not null default 'Koooi curation',
  verified_at        timestamptz,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);

create index public_places_point on public.public_places using gist (point);

create trigger public_places_set_updated_at
  before update on public.public_places
  for each row execute function private.set_updated_at();

create table public.public_place_translations (
  place_id     uuid not null references public.public_places (id) on delete cascade,
  locale       text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  name         text not null check (char_length(btrim(name)) between 1 and 100),
  access_note  text check (access_note is null or char_length(access_note) <= 300),
  primary key (place_id, locale)
);

alter table public.public_places enable row level security;
alter table public.public_place_translations enable row level security;

grant select on public.public_places, public.public_place_translations to anon, authenticated;

create policy public_places_read_published on public.public_places
  for select to anon, authenticated
  using (moderation_state = 'published');

create policy public_place_translations_read_published on public.public_place_translations
  for select to anon, authenticated
  using (exists (select 1 from public.public_places p where p.id = place_id and p.moderation_state = 'published'));

create or replace function public.list_public_places(p_locale text default 'ml', p_water_type text default null)
returns table (
  id uuid, slug text, name text, access_note text, water_type text, access_status text,
  lat double precision, lng double precision, district_code text, district_name text)
language sql
stable
security invoker
set search_path = ''
as $$
  select p.id, p.slug,
         coalesce(t.name, en.name, ml.name), coalesce(t.access_note, en.access_note, ml.access_note),
         p.water_type, p.access_status,
         extensions.st_y(p.point::extensions.geometry), extensions.st_x(p.point::extensions.geometry),
         r.code, coalesce(rt.name, ren.name)
    from public.public_places p
    left join public.public_place_translations t  on t.place_id  = p.id and t.locale  = p_locale
    left join public.public_place_translations en on en.place_id = p.id and en.locale = 'en'
    left join public.public_place_translations ml on ml.place_id = p.id and ml.locale = 'ml'
    left join public.regions r on r.id = p.region_id
    left join public.region_translations rt  on rt.region_id  = r.id and rt.locale  = p_locale
    left join public.region_translations ren on ren.region_id = r.id and ren.locale = 'en'
   where p.moderation_state = 'published'
     and (p_water_type is null or p.water_type = p_water_type)
   order by r.code nulls last, p.slug;
$$;

revoke all on function public.list_public_places(text, text) from public;
grant execute on function public.list_public_places(text, text) to anon, authenticated;

create or replace function public.set_place_state(p_slug text, p_state text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before text;
begin
  perform private.require_staff('curator', p_reason);
  if p_state not in ('draft', 'published', 'unpublished') then
    raise exception 'unknown state' using errcode = '22023';
  end if;
  select moderation_state into v_before from public.public_places where slug = p_slug for update;
  if not found then
    raise exception 'place not found' using errcode = 'P0002';
  end if;
  update public.public_places
     set moderation_state = p_state, verified_at = case when p_state = 'published' then now() else verified_at end
   where slug = p_slug;
  perform private.write_audit('place.state', 'public_place', p_slug, p_reason,
    jsonb_build_object('state', v_before), jsonb_build_object('state', p_state));
end;
$$;

revoke all on function public.set_place_state(text, text, text) from public, anon;
grant execute on function public.set_place_state(text, text, text) to authenticated;

-- Reference data: well-known public fishing places (public landmarks).
insert into public.public_places (slug, water_type, point, access_status, moderation_state, verified_at)
select v.slug, v.water, extensions.st_setsrid(extensions.st_makepoint(v.lng, v.lat), 4326)::extensions.geography,
       v.access, 'published', now()
  from (values
    ('kumarakom',    'backwater', 9.61, 76.43, 'open'),
    ('thottappally', 'backwater', 9.31, 76.38, 'open'),
    ('fort-kochi',   'sea',       9.97, 76.24, 'open'),
    ('chettuva',     'backwater', 10.53, 76.05, 'open'),
    ('beypore',      'sea',       11.17, 75.80, 'open'),
    ('ashtamudi',    'backwater', 8.95, 76.60, 'open'),
    ('neyyar',       'reservoir', 8.53, 77.15, 'permit')
  ) as v(slug, water, lat, lng, access);

update public.public_places p set region_id = private.locality_for(p.point);

insert into public.public_place_translations (place_id, locale, name, access_note)
select p.id, v.locale, v.name, v.note
  from (values
    ('kumarakom', 'en', 'Vembanad shore, Kumarakom', 'Public jetty, walk-in'),
    ('kumarakom', 'ml', 'വേമ്പനാട് തീരം, കുമരകം', 'പൊതു ജെട്ടി, നടന്നെത്താം'),
    ('kumarakom', 'hi', 'वेम्बनाड तट, कुमरकम', 'सार्वजनिक जेट्टी, पैदल पहुँच'),
    ('kumarakom', 'ar', 'شاطئ فيمباناد، كوماراكوم', 'رصيف عام، يمكن الوصول سيرًا'),
    ('thottappally', 'en', 'Thottappally spillway', 'Roadside, parking nearby'),
    ('thottappally', 'ml', 'തോട്ടപ്പള്ളി സ്പിൽവേ', 'റോഡരികിൽ, പാർക്കിംഗ് ഉണ്ട്'),
    ('thottappally', 'hi', 'तोट्टप्पल्ली स्पिलवे', 'सड़क किनारे, पास में पार्किंग'),
    ('thottappally', 'ar', 'مفيض توتابالي', 'على جانب الطريق، موقف قريب'),
    ('fort-kochi', 'en', 'Fort Kochi breakwater', 'Public, busy at weekends'),
    ('fort-kochi', 'ml', 'ഫോർട്ട് കൊച്ചി പുലിമുട്ട്', 'പൊതു സ്ഥലം, വാരാന്ത്യങ്ങളിൽ തിരക്ക്'),
    ('fort-kochi', 'hi', 'फोर्ट कोच्चि ब्रेकवाटर', 'सार्वजनिक, सप्ताहांत पर भीड़'),
    ('fort-kochi', 'ar', 'حاجز الأمواج في فورت كوتشي', 'عام، مزدحم في عطلات نهاية الأسبوع'),
    ('chettuva', 'en', 'Chettuva estuary', 'Boat or bank, check tide'),
    ('chettuva', 'ml', 'ചേറ്റുവ അഴിമുഖം', 'വള്ളം അല്ലെങ്കിൽ കര, വേലിയേറ്റം നോക്കുക'),
    ('chettuva', 'hi', 'चेट्टुवा मुहाना', 'नाव या किनारा, ज्वार देखें'),
    ('chettuva', 'ar', 'مصب تشيتوفا', 'بالقارب أو من الضفة، راجع المد'),
    ('beypore', 'en', 'Beypore pulimuttu', 'Public, evening crowd'),
    ('beypore', 'ml', 'ബേപ്പൂർ പുലിമുട്ട്', 'പൊതു സ്ഥലം, വൈകുന്നേരം തിരക്ക്'),
    ('beypore', 'hi', 'बेपोर पुलिमुट्टु', 'सार्वजनिक, शाम को भीड़'),
    ('beypore', 'ar', 'حاجز بيبور', 'عام، مزدحم في المساء'),
    ('ashtamudi', 'en', 'Ashtamudi lake edge', 'Village path, ask locally'),
    ('ashtamudi', 'ml', 'അഷ്ടമുടി കായലോരം', 'ഗ്രാമവഴി, നാട്ടുകാരോട് ചോദിക്കുക'),
    ('ashtamudi', 'hi', 'अष्टमुडी झील का किनारा', 'गाँव का रास्ता, स्थानीय लोगों से पूछें'),
    ('ashtamudi', 'ar', 'ضفة بحيرة أشتامودي', 'طريق القرية، اسأل السكان'),
    ('neyyar', 'en', 'Neyyar reservoir', 'Permit may be needed'),
    ('neyyar', 'ml', 'നെയ്യാർ ജലസംഭരണി', 'അനുമതി വേണ്ടിവന്നേക്കാം'),
    ('neyyar', 'hi', 'नेय्यार जलाशय', 'अनुमति की ज़रूरत हो सकती है'),
    ('neyyar', 'ar', 'خزان نييار', 'قد يلزم تصريح')
  ) as v(slug, locale, name, note)
  join public.public_places p on p.slug = v.slug;
