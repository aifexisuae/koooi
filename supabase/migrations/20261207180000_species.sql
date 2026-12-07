-- S4-01 Species catalogue (FR-04, FR-05, D-31).
-- Reference catalogue used by fish ID candidates, the catch diary and public
-- species pages. Names live in a translation table (ml, en, hi, ar) plus
-- free-form local aliases for search. Only approved species are public;
-- curators (MFA session) change review state and names through audited
-- functions. Seed names are machine-drafted and need native and curator review.

create table public.species (
  id               uuid primary key default gen_random_uuid(),
  slug             text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  scientific_name  text not null unique check (char_length(btrim(scientific_name)) between 3 and 120),
  habitat          text not null check (habitat in ('freshwater', 'brackish', 'marine')),
  origin           text not null default 'native' check (origin in ('native', 'introduced', 'invasive')),
  conservation     text not null default 'unknown'
                   check (conservation in ('unknown', 'least_concern', 'near_threatened', 'vulnerable', 'endangered', 'critically_endangered')),
  -- Shown as "please release" guidance; legal protection is curated separately.
  release_advised  boolean not null default false,
  review_state     text not null default 'draft' check (review_state in ('draft', 'approved', 'retired')),
  source           text not null default 'Koooi draft catalogue (needs curator review)',
  sort_order       integer not null default 0,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create trigger species_set_updated_at
  before update on public.species
  for each row execute function private.set_updated_at();

create table public.species_translations (
  species_id   uuid not null references public.species (id) on delete cascade,
  locale       text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  common_name  text not null check (char_length(btrim(common_name)) between 1 and 80),
  description  text check (description is null or char_length(description) <= 2000),
  primary key (species_id, locale)
);

-- Local and trade names in any script, for search only.
create table public.species_aliases (
  species_id  uuid not null references public.species (id) on delete cascade,
  alias       text not null check (char_length(btrim(alias)) between 1 and 60),
  primary key (species_id, alias)
);

create table public.species_regions (
  species_id  uuid not null references public.species (id) on delete cascade,
  region_id   uuid not null references public.regions (id) on delete cascade,
  primary key (species_id, region_id)
);

create index species_regions_region on public.species_regions (region_id);

alter table public.species enable row level security;
alter table public.species_translations enable row level security;
alter table public.species_aliases enable row level security;
alter table public.species_regions enable row level security;

grant select on public.species, public.species_translations, public.species_aliases, public.species_regions
  to anon, authenticated;

create policy species_read_approved on public.species
  for select to anon, authenticated
  using (review_state = 'approved');

create policy species_translations_read_approved on public.species_translations
  for select to anon, authenticated
  using (exists (select 1 from public.species s where s.id = species_id and s.review_state = 'approved'));

create policy species_aliases_read_approved on public.species_aliases
  for select to anon, authenticated
  using (exists (select 1 from public.species s where s.id = species_id and s.review_state = 'approved'));

create policy species_regions_read_approved on public.species_regions
  for select to anon, authenticated
  using (exists (select 1 from public.species s where s.id = species_id and s.review_state = 'approved'));

-- Staff guard: role (or admin), MFA session, reason. Returns the caller.
create or replace function private.require_staff(p_role text, p_reason text)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null
     or not (private.user_has_role(v_uid, p_role) or private.user_has_role(v_uid, 'admin')) then
    raise exception '% role required', p_role using errcode = '42501';
  end if;
  if coalesce(auth.jwt() ->> 'aal', '') <> 'aal2' then
    raise exception 'multi-factor session (aal2) required' using errcode = '42501';
  end if;
  if p_reason is null or char_length(btrim(p_reason)) < 5 then
    raise exception 'a reason of at least 5 characters is required' using errcode = '22023';
  end if;
  return v_uid;
end;
$$;

revoke all on function private.require_staff(text, text) from public, anon, authenticated;

-- Localized list with search over names in every language, aliases and the
-- scientific name. Falls back to English, then Malayalam.
create or replace function public.list_species(
  p_locale text default 'ml', p_query text default null, p_habitat text default null, p_region_code text default null)
returns table (
  id uuid, slug text, scientific_name text, common_name text, malayalam_name text,
  habitat text, origin text, conservation text, release_advised boolean)
language sql
stable
security invoker
set search_path = ''
as $$
  select s.id, s.slug, s.scientific_name,
         coalesce(t.common_name, en.common_name, ml.common_name) as common_name,
         ml.common_name as malayalam_name,
         s.habitat, s.origin, s.conservation, s.release_advised
    from public.species s
    left join public.species_translations t  on t.species_id  = s.id and t.locale  = p_locale
    left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
    left join public.species_translations ml on ml.species_id = s.id and ml.locale = 'ml'
   where s.review_state = 'approved'
     and (p_habitat is null or s.habitat = p_habitat)
     and (p_region_code is null
          or not exists (select 1 from public.species_regions sr where sr.species_id = s.id)
          or exists (
            select 1
              from public.species_regions sr
              join public.regions r on r.id = sr.region_id
              left join public.regions child on child.parent_id = r.id
             where sr.species_id = s.id
               and (r.code = p_region_code or child.code = p_region_code)))
     and (nullif(btrim(p_query), '') is null
          or s.scientific_name ilike '%' || btrim(p_query) || '%'
          or exists (select 1 from public.species_translations x
                      where x.species_id = s.id and x.common_name ilike '%' || btrim(p_query) || '%')
          or exists (select 1 from public.species_aliases a
                      where a.species_id = s.id and a.alias ilike '%' || btrim(p_query) || '%'))
   order by s.sort_order, s.slug
   limit 200;
$$;

revoke all on function public.list_species(text, text, text, text) from public;
grant execute on function public.list_species(text, text, text, text) to anon, authenticated;

-- One approved species with its names in all four languages.
create or replace function public.get_species(p_slug text, p_locale text default 'ml')
returns table (
  id uuid, slug text, scientific_name text, common_name text, description text,
  habitat text, origin text, conservation text, release_advised boolean,
  names jsonb, aliases text[])
language sql
stable
security invoker
set search_path = ''
as $$
  select s.id, s.slug, s.scientific_name,
         coalesce(t.common_name, en.common_name, ml.common_name),
         coalesce(t.description, en.description),
         s.habitat, s.origin, s.conservation, s.release_advised,
         (select jsonb_object_agg(x.locale, x.common_name) from public.species_translations x where x.species_id = s.id),
         coalesce((select array_agg(a.alias order by a.alias) from public.species_aliases a where a.species_id = s.id), '{}')
    from public.species s
    left join public.species_translations t  on t.species_id  = s.id and t.locale  = p_locale
    left join public.species_translations en on en.species_id = s.id and en.locale = 'en'
    left join public.species_translations ml on ml.species_id = s.id and ml.locale = 'ml'
   where s.slug = p_slug and s.review_state = 'approved';
$$;

revoke all on function public.get_species(text, text) from public;
grant execute on function public.get_species(text, text) to anon, authenticated;

-- Curation (curator or admin, MFA, reason; audited) ----------------------------------
create or replace function public.set_species_review_state(p_slug text, p_state text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before text;
begin
  perform private.require_staff('curator', p_reason);
  if p_state not in ('draft', 'approved', 'retired') then
    raise exception 'unknown review state' using errcode = '22023';
  end if;
  select review_state into v_before from public.species where slug = p_slug for update;
  if not found then
    raise exception 'species not found' using errcode = 'P0002';
  end if;
  update public.species set review_state = p_state where slug = p_slug;
  perform private.write_audit('species.review_state', 'species', p_slug, p_reason,
    jsonb_build_object('review_state', v_before), jsonb_build_object('review_state', p_state));
end;
$$;

create or replace function public.set_species_name(
  p_slug text, p_locale text, p_common_name text, p_reason text, p_description text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
  v_before jsonb;
begin
  perform private.require_staff('curator', p_reason);
  select id into v_id from public.species where slug = p_slug;
  if v_id is null then
    raise exception 'species not found' using errcode = 'P0002';
  end if;
  select to_jsonb(t) into v_before from public.species_translations t
   where t.species_id = v_id and t.locale = p_locale;
  insert into public.species_translations (species_id, locale, common_name, description)
  values (v_id, p_locale, btrim(p_common_name), p_description)
  on conflict (species_id, locale) do update
    set common_name = excluded.common_name, description = excluded.description;
  perform private.write_audit('species.name', 'species', p_slug || ':' || p_locale, p_reason,
    v_before, jsonb_build_object('common_name', btrim(p_common_name), 'description', p_description));
end;
$$;

revoke all on function public.set_species_review_state(text, text, text) from public, anon;
revoke all on function public.set_species_name(text, text, text, text, text) from public, anon;
grant execute on function public.set_species_review_state(text, text, text) to authenticated;
grant execute on function public.set_species_name(text, text, text, text, text) to authenticated;

-- Reference data (approved; Kerala). Names need native and curator review. -----------
insert into public.species (slug, scientific_name, habitat, origin, conservation, release_advised, sort_order) values
  ('pearl-spot', 'Etroplus suratensis', 'brackish', 'native', 'least_concern', false, 1),
  ('asian-seabass', 'Lates calcarifer', 'brackish', 'native', 'least_concern', false, 2),
  ('striped-snakehead', 'Channa striata', 'freshwater', 'native', 'least_concern', false, 3),
  ('great-snakehead', 'Channa marulius', 'freshwater', 'native', 'least_concern', false, 4),
  ('mangrove-red-snapper', 'Lutjanus argentimaculatus', 'brackish', 'native', 'least_concern', false, 5),
  ('milkfish', 'Chanos chanos', 'brackish', 'native', 'least_concern', false, 6),
  ('flathead-mullet', 'Mugil cephalus', 'brackish', 'native', 'least_concern', false, 7),
  ('orange-chromide', 'Etroplus maculatus', 'brackish', 'native', 'least_concern', false, 8),
  ('climbing-perch', 'Anabas testudineus', 'freshwater', 'native', 'least_concern', false, 9),
  ('stinging-catfish', 'Heteropneustes fossilis', 'freshwater', 'native', 'least_concern', false, 10),
  ('walking-catfish', 'Clarias dussumieri', 'freshwater', 'native', 'near_threatened', false, 11),
  ('african-catfish', 'Clarias gariepinus', 'freshwater', 'invasive', 'least_concern', false, 12),
  ('wallago', 'Wallago attu', 'freshwater', 'native', 'vulnerable', false, 13),
  ('long-whiskers-catfish', 'Mystus gulio', 'brackish', 'native', 'least_concern', false, 14),
  ('yellow-catfish', 'Horabagrus brachysoma', 'freshwater', 'native', 'vulnerable', true, 15),
  ('deccan-mahseer', 'Tor khudree', 'freshwater', 'native', 'endangered', true, 16),
  ('denison-barb', 'Sahyadria denisonii', 'freshwater', 'native', 'endangered', true, 17),
  ('rohu', 'Labeo rohita', 'freshwater', 'introduced', 'least_concern', false, 18),
  ('catla', 'Catla catla', 'freshwater', 'introduced', 'least_concern', false, 19),
  ('mrigal', 'Cirrhinus mrigala', 'freshwater', 'introduced', 'least_concern', false, 20),
  ('common-carp', 'Cyprinus carpio', 'freshwater', 'introduced', 'least_concern', false, 21),
  ('mozambique-tilapia', 'Oreochromis mossambicus', 'freshwater', 'introduced', 'least_concern', false, 22),
  ('giant-trevally', 'Caranx ignobilis', 'marine', 'native', 'least_concern', false, 23),
  ('indian-mackerel', 'Rastrelliger kanagurta', 'marine', 'native', 'least_concern', false, 24),
  ('oil-sardine', 'Sardinella longiceps', 'marine', 'native', 'least_concern', false, 25),
  ('seer-fish', 'Scomberomorus commerson', 'marine', 'native', 'near_threatened', false, 26),
  ('little-tuna', 'Euthynnus affinis', 'marine', 'native', 'least_concern', false, 27),
  ('yellowfin-tuna', 'Thunnus albacares', 'marine', 'native', 'least_concern', false, 28),
  ('barracuda', 'Sphyraena jello', 'marine', 'native', 'least_concern', false, 29),
  ('malabar-grouper', 'Epinephelus malabaricus', 'marine', 'native', 'least_concern', false, 30),
  ('silver-pomfret', 'Pampus argenteus', 'marine', 'native', 'vulnerable', false, 31),
  ('black-pomfret', 'Parastromateus niger', 'marine', 'native', 'least_concern', false, 32),
  ('cobia', 'Rachycentron canadum', 'marine', 'native', 'least_concern', false, 33),
  ('sailfish', 'Istiophorus platypterus', 'marine', 'native', 'least_concern', true, 34),
  ('threadfin-bream', 'Nemipterus japonicus', 'marine', 'native', 'least_concern', false, 35),
  ('false-trevally', 'Lactarius lactarius', 'marine', 'native', 'least_concern', false, 36),
  ('giant-sea-catfish', 'Netuma thalassina', 'marine', 'native', 'least_concern', false, 37),
  ('ribbonfish', 'Trichiurus lepturus', 'marine', 'native', 'least_concern', false, 38);

insert into public.species_translations (species_id, locale, common_name)
select s.id, v.locale, v.name
  from (values
  ('pearl-spot', 'en', 'Pearl spot'),
  ('pearl-spot', 'ml', 'കരിമീൻ'),
  ('pearl-spot', 'hi', 'करीमीन (पर्ल स्पॉट)'),
  ('pearl-spot', 'ar', 'سمكة البقعة اللؤلؤية'),
  ('asian-seabass', 'en', 'Asian seabass'),
  ('asian-seabass', 'ml', 'കാളാഞ്ചി'),
  ('asian-seabass', 'hi', 'भेटकी'),
  ('asian-seabass', 'ar', 'القاروص الآسيوي'),
  ('striped-snakehead', 'en', 'Striped snakehead'),
  ('striped-snakehead', 'ml', 'വരാൽ'),
  ('striped-snakehead', 'hi', 'सौल'),
  ('striped-snakehead', 'ar', 'رأس الأفعى المخطط'),
  ('great-snakehead', 'en', 'Great snakehead'),
  ('great-snakehead', 'ml', 'ചേറുമീൻ'),
  ('great-snakehead', 'hi', 'बड़ी सौल'),
  ('great-snakehead', 'ar', 'رأس الأفعى الكبير'),
  ('mangrove-red-snapper', 'en', 'Mangrove red snapper'),
  ('mangrove-red-snapper', 'ml', 'ചെമ്പല്ലി'),
  ('mangrove-red-snapper', 'hi', 'लाल स्नैपर'),
  ('mangrove-red-snapper', 'ar', 'النهاش الأحمر'),
  ('milkfish', 'en', 'Milkfish'),
  ('milkfish', 'ml', 'പൂമീൻ'),
  ('milkfish', 'hi', 'मिल्कफ़िश'),
  ('milkfish', 'ar', 'سمك الحليب'),
  ('flathead-mullet', 'en', 'Flathead grey mullet'),
  ('flathead-mullet', 'ml', 'തിരുത'),
  ('flathead-mullet', 'hi', 'मुलेट'),
  ('flathead-mullet', 'ar', 'البوري'),
  ('orange-chromide', 'en', 'Orange chromide'),
  ('orange-chromide', 'ml', 'പള്ളത്തി'),
  ('orange-chromide', 'hi', 'ऑरेंज क्रोमाइड'),
  ('orange-chromide', 'ar', 'الكروميد البرتقالي'),
  ('climbing-perch', 'en', 'Climbing perch'),
  ('climbing-perch', 'ml', 'കരിപ്പിടി'),
  ('climbing-perch', 'hi', 'कवई'),
  ('climbing-perch', 'ar', 'الفرخ المتسلق'),
  ('stinging-catfish', 'en', 'Stinging catfish'),
  ('stinging-catfish', 'ml', 'കാരി'),
  ('stinging-catfish', 'hi', 'सिंघी'),
  ('stinging-catfish', 'ar', 'السلور اللاسع'),
  ('walking-catfish', 'en', 'Valenciennes clariid'),
  ('walking-catfish', 'ml', 'മുഷി'),
  ('walking-catfish', 'hi', 'मागुर'),
  ('walking-catfish', 'ar', 'السلور الماشي'),
  ('african-catfish', 'en', 'African sharptooth catfish'),
  ('african-catfish', 'ml', 'ആഫ്രിക്കൻ മുഷി'),
  ('african-catfish', 'hi', 'अफ़्रीकी मागुर'),
  ('african-catfish', 'ar', 'القرموط الأفريقي'),
  ('wallago', 'en', 'Wallago catfish'),
  ('wallago', 'ml', 'ആറ്റുവാള'),
  ('wallago', 'hi', 'बोआरी'),
  ('wallago', 'ar', 'سلور والاغو'),
  ('long-whiskers-catfish', 'en', 'Long whiskers catfish'),
  ('long-whiskers-catfish', 'ml', 'കൂരി'),
  ('long-whiskers-catfish', 'hi', 'टेंगरा'),
  ('long-whiskers-catfish', 'ar', 'سلور ميستس'),
  ('yellow-catfish', 'en', 'Yellow catfish'),
  ('yellow-catfish', 'ml', 'മഞ്ഞക്കൂരി'),
  ('yellow-catfish', 'hi', 'पीली कैटफ़िश'),
  ('yellow-catfish', 'ar', 'السلور الأصفر'),
  ('deccan-mahseer', 'en', 'Deccan mahseer'),
  ('deccan-mahseer', 'ml', 'കുയിൽ'),
  ('deccan-mahseer', 'hi', 'महाशीर'),
  ('deccan-mahseer', 'ar', 'المهسير'),
  ('denison-barb', 'en', 'Denison barb'),
  ('denison-barb', 'ml', 'ചോരക്കണിയാൻ'),
  ('denison-barb', 'hi', 'डेनिसन बार्ब'),
  ('denison-barb', 'ar', 'باربوس دينيسون'),
  ('rohu', 'en', 'Rohu'),
  ('rohu', 'ml', 'രോഹു'),
  ('rohu', 'hi', 'रोहू'),
  ('rohu', 'ar', 'الروهو'),
  ('catla', 'en', 'Catla'),
  ('catla', 'ml', 'കട്ല'),
  ('catla', 'hi', 'कतला'),
  ('catla', 'ar', 'الكاتلا'),
  ('mrigal', 'en', 'Mrigal carp'),
  ('mrigal', 'ml', 'മൃഗാൽ'),
  ('mrigal', 'hi', 'मृगल'),
  ('mrigal', 'ar', 'المريغال'),
  ('common-carp', 'en', 'Common carp'),
  ('common-carp', 'ml', 'കോമൺ കാർപ്പ്'),
  ('common-carp', 'hi', 'कॉमन कार्प'),
  ('common-carp', 'ar', 'الشبوط الشائع'),
  ('mozambique-tilapia', 'en', 'Mozambique tilapia'),
  ('mozambique-tilapia', 'ml', 'പിലോപ്പി'),
  ('mozambique-tilapia', 'hi', 'तिलापिया'),
  ('mozambique-tilapia', 'ar', 'البلطي الموزمبيقي'),
  ('giant-trevally', 'en', 'Giant trevally'),
  ('giant-trevally', 'ml', 'വറ്റ'),
  ('giant-trevally', 'hi', 'जायंट ट्रेवली'),
  ('giant-trevally', 'ar', 'الجش العملاق'),
  ('indian-mackerel', 'en', 'Indian mackerel'),
  ('indian-mackerel', 'ml', 'അയല'),
  ('indian-mackerel', 'hi', 'बांगड़ा'),
  ('indian-mackerel', 'ar', 'الماكريل الهندي'),
  ('oil-sardine', 'en', 'Indian oil sardine'),
  ('oil-sardine', 'ml', 'മത്തി'),
  ('oil-sardine', 'hi', 'सार्डीन'),
  ('oil-sardine', 'ar', 'السردين الزيتي الهندي'),
  ('seer-fish', 'en', 'Narrow-barred Spanish mackerel'),
  ('seer-fish', 'ml', 'നെയ്മീൻ'),
  ('seer-fish', 'hi', 'सुरमई'),
  ('seer-fish', 'ar', 'الكنعد'),
  ('little-tuna', 'en', 'Kawakawa (little tuna)'),
  ('little-tuna', 'ml', 'ചൂര'),
  ('little-tuna', 'hi', 'छोटी टूना'),
  ('little-tuna', 'ar', 'التونة الصغيرة'),
  ('yellowfin-tuna', 'en', 'Yellowfin tuna'),
  ('yellowfin-tuna', 'ml', 'കേര'),
  ('yellowfin-tuna', 'hi', 'येलोफ़िन टूना'),
  ('yellowfin-tuna', 'ar', 'التونة صفراء الزعانف'),
  ('barracuda', 'en', 'Pickhandle barracuda'),
  ('barracuda', 'ml', 'ശീലാവ്'),
  ('barracuda', 'hi', 'बाराकुडा'),
  ('barracuda', 'ar', 'الباراكودا'),
  ('malabar-grouper', 'en', 'Malabar grouper'),
  ('malabar-grouper', 'ml', 'കലവ'),
  ('malabar-grouper', 'hi', 'मालाबार ग्रूपर'),
  ('malabar-grouper', 'ar', 'هامور مالابار'),
  ('silver-pomfret', 'en', 'Silver pomfret'),
  ('silver-pomfret', 'ml', 'ആവോലി'),
  ('silver-pomfret', 'hi', 'सफ़ेद पापलेट'),
  ('silver-pomfret', 'ar', 'الزبيدي الفضي'),
  ('black-pomfret', 'en', 'Black pomfret'),
  ('black-pomfret', 'ml', 'കറുത്ത ആവോലി'),
  ('black-pomfret', 'hi', 'हलवा'),
  ('black-pomfret', 'ar', 'الزبيدي الأسود'),
  ('cobia', 'en', 'Cobia'),
  ('cobia', 'ml', 'മോത'),
  ('cobia', 'hi', 'कोबिया'),
  ('cobia', 'ar', 'الكوبيا'),
  ('sailfish', 'en', 'Indo-Pacific sailfish'),
  ('sailfish', 'ml', 'ഓലമീൻ'),
  ('sailfish', 'hi', 'सेलफ़िश'),
  ('sailfish', 'ar', 'سمكة الشراع'),
  ('threadfin-bream', 'en', 'Japanese threadfin bream'),
  ('threadfin-bream', 'ml', 'കിളിമീൻ'),
  ('threadfin-bream', 'hi', 'थ्रेडफ़िन ब्रीम'),
  ('threadfin-bream', 'ar', 'أبو خيط الياباني'),
  ('false-trevally', 'en', 'False trevally'),
  ('false-trevally', 'ml', 'പരവ'),
  ('false-trevally', 'hi', 'फ़ॉल्स ट्रेवली'),
  ('false-trevally', 'ar', 'الجش الكاذب'),
  ('giant-sea-catfish', 'en', 'Giant sea catfish'),
  ('giant-sea-catfish', 'ml', 'ഏട്ട'),
  ('giant-sea-catfish', 'hi', 'समुद्री कैटफ़िश'),
  ('giant-sea-catfish', 'ar', 'السلور البحري العملاق'),
  ('ribbonfish', 'en', 'Largehead hairtail'),
  ('ribbonfish', 'ml', 'വാള'),
  ('ribbonfish', 'hi', 'रिबन फ़िश'),
  ('ribbonfish', 'ar', 'سمك الحزام')
  ) as v(slug, locale, name)
  join public.species s on s.slug = v.slug;

insert into public.species_aliases (species_id, alias)
select s.id, v.alias
  from (values
  ('pearl-spot', 'karimeen'),
  ('asian-seabass', 'kalanji'),
  ('asian-seabass', 'barramundi'),
  ('striped-snakehead', 'varaal'),
  ('striped-snakehead', 'murrel'),
  ('great-snakehead', 'cherumeen'),
  ('mangrove-red-snapper', 'chempalli'),
  ('milkfish', 'poomeen'),
  ('flathead-mullet', 'thirutha'),
  ('orange-chromide', 'pallathi'),
  ('climbing-perch', 'karippidi'),
  ('stinging-catfish', 'kaari'),
  ('walking-catfish', 'mushi'),
  ('african-catfish', 'african mushi'),
  ('wallago', 'attuvaala'),
  ('long-whiskers-catfish', 'koori'),
  ('yellow-catfish', 'manjakoori'),
  ('deccan-mahseer', 'kuyil'),
  ('deccan-mahseer', 'mahseer'),
  ('denison-barb', 'chorakaniyan'),
  ('denison-barb', 'miss kerala'),
  ('mozambique-tilapia', 'pilopi'),
  ('mozambique-tilapia', 'tilapia'),
  ('giant-trevally', 'vatta'),
  ('giant-trevally', 'GT'),
  ('indian-mackerel', 'ayala'),
  ('oil-sardine', 'mathi'),
  ('oil-sardine', 'chaala'),
  ('seer-fish', 'neymeen'),
  ('seer-fish', 'seer fish'),
  ('seer-fish', 'king fish'),
  ('little-tuna', 'choora'),
  ('yellowfin-tuna', 'kera'),
  ('barracuda', 'sheelavu'),
  ('malabar-grouper', 'kalava'),
  ('silver-pomfret', 'avoli'),
  ('black-pomfret', 'karutha avoli'),
  ('cobia', 'motha'),
  ('sailfish', 'olameen'),
  ('threadfin-bream', 'kilimeen'),
  ('false-trevally', 'parava'),
  ('giant-sea-catfish', 'etta'),
  ('ribbonfish', 'vaala'),
  ('ribbonfish', 'ribbonfish')
  ) as v(slug, alias)
  join public.species s on s.slug = v.slug;

update public.species set review_state = 'approved';

insert into public.species_regions (species_id, region_id)
select s.id, r.id from public.species s cross join public.regions r where r.code = 'IN-KL';
