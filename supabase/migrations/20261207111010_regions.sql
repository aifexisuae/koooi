-- S2-04 Regions (FR-23, FR-01, D-31).
-- Country > state > district hierarchy with time zone, default locale,
-- enabled flag and localized names. Reference data: India, Kerala and its
-- 14 districts (public place names only). New regions are added as data.

create table public.regions (
  id              uuid primary key default gen_random_uuid(),
  parent_id       uuid references public.regions (id) on delete restrict,
  level           text not null check (level in ('country', 'state', 'district')),
  code            text not null unique check (code ~ '^[A-Z]{2}(-[A-Z0-9]{2,4}){0,2}$'),
  time_zone       text not null default 'Asia/Kolkata',
  default_locale  text not null default 'ml' check (default_locale in ('ml', 'en', 'hi', 'ar')),
  enabled         boolean not null default false,
  boundary        extensions.geometry(MultiPolygon, 4326),
  sort_order      integer not null default 0,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  check ((level = 'country') = (parent_id is null))
);

create index regions_parent on public.regions (parent_id);
create index regions_boundary on public.regions using gist (boundary);

create trigger regions_set_updated_at
  before update on public.regions
  for each row execute function private.set_updated_at();

create table public.region_translations (
  region_id  uuid not null references public.regions (id) on delete cascade,
  locale     text not null check (locale in ('ml', 'en', 'hi', 'ar')),
  name       text not null check (char_length(btrim(name)) between 1 and 80),
  primary key (region_id, locale)
);

alter table public.regions enable row level security;
alter table public.region_translations enable row level security;

grant select on public.regions to anon, authenticated;
grant select on public.region_translations to anon, authenticated;

create policy regions_read_enabled on public.regions
  for select to anon, authenticated
  using (enabled);

create policy region_translations_read_enabled on public.region_translations
  for select to anon, authenticated
  using (exists (select 1 from public.regions r where r.id = region_id and r.enabled));

-- Writes are server-only (curator tools come later).

-- Profiles point at a region ------------------------------------------------------
alter table public.profiles
  add constraint profiles_region_fk foreign key (region_id)
  references public.regions (id) on delete set null;

create index profiles_region on public.profiles (region_id);

-- Localized list for pickers. Falls back to English, then Malayalam.
create or replace function public.list_regions(p_locale text default 'ml')
returns table (id uuid, parent_id uuid, level text, code text, name text, time_zone text, sort_order integer)
language sql
stable
security invoker
set search_path = ''
as $$
  select r.id, r.parent_id, r.level, r.code,
         coalesce(t.name, en.name, ml.name, r.code) as name,
         r.time_zone, r.sort_order
    from public.regions r
    left join public.region_translations t  on t.region_id  = r.id and t.locale  = p_locale
    left join public.region_translations en on en.region_id = r.id and en.locale = 'en'
    left join public.region_translations ml on ml.region_id = r.id and ml.locale = 'ml'
   where r.enabled
   order by r.level, r.sort_order, r.code;
$$;

revoke all on function public.list_regions(text) from public;
grant execute on function public.list_regions(text) to anon, authenticated;

-- Reference data ---------------------------------------------------------------------
insert into public.regions (code, level, default_locale, enabled, sort_order) values
  ('IN', 'country', 'en', true, 0);

insert into public.regions (code, level, parent_id, default_locale, enabled, sort_order)
select 'IN-KL', 'state', id, 'ml', true, 0 from public.regions where code = 'IN';

insert into public.regions (code, level, parent_id, default_locale, enabled, sort_order)
select d.code, 'district', s.id, 'ml', true, d.ord
  from public.regions s
 cross join (values
   ('IN-KL-TVM', 1), ('IN-KL-KLM', 2), ('IN-KL-PTA', 3), ('IN-KL-ALP', 4),
   ('IN-KL-KTM', 5), ('IN-KL-IDK', 6), ('IN-KL-EKM', 7), ('IN-KL-TSR', 8),
   ('IN-KL-PKD', 9), ('IN-KL-MLP', 10), ('IN-KL-KKD', 11), ('IN-KL-WYD', 12),
   ('IN-KL-KNR', 13), ('IN-KL-KSD', 14)
 ) as d(code, ord)
 where s.code = 'IN-KL';

insert into public.region_translations (region_id, locale, name)
select r.id, v.locale, v.name
  from (values
    ('IN',        'en', 'India'),              ('IN',        'ml', 'ഇന്ത്യ'),          ('IN',        'hi', 'भारत'),          ('IN',        'ar', 'الهند'),
    ('IN-KL',     'en', 'Kerala'),             ('IN-KL',     'ml', 'കേരളം'),           ('IN-KL',     'hi', 'केरल'),          ('IN-KL',     'ar', 'كيرالا'),
    ('IN-KL-TVM', 'en', 'Thiruvananthapuram'), ('IN-KL-TVM', 'ml', 'തിരുവനന്തപുരം'),  ('IN-KL-TVM', 'hi', 'तिरुवनंतपुरम'),   ('IN-KL-TVM', 'ar', 'ثيروفانانثابورام'),
    ('IN-KL-KLM', 'en', 'Kollam'),             ('IN-KL-KLM', 'ml', 'കൊല്ലം'),           ('IN-KL-KLM', 'hi', 'कोल्लम'),         ('IN-KL-KLM', 'ar', 'كولام'),
    ('IN-KL-PTA', 'en', 'Pathanamthitta'),     ('IN-KL-PTA', 'ml', 'പത്തനംതിട്ട'),      ('IN-KL-PTA', 'hi', 'पतनमतिट्टा'),      ('IN-KL-PTA', 'ar', 'باثانامثيتا'),
    ('IN-KL-ALP', 'en', 'Alappuzha'),          ('IN-KL-ALP', 'ml', 'ആലപ്പുഴ'),          ('IN-KL-ALP', 'hi', 'आलप्पुझा'),       ('IN-KL-ALP', 'ar', 'ألابوزا'),
    ('IN-KL-KTM', 'en', 'Kottayam'),           ('IN-KL-KTM', 'ml', 'കോട്ടയം'),          ('IN-KL-KTM', 'hi', 'कोट्टयम'),        ('IN-KL-KTM', 'ar', 'كوتايام'),
    ('IN-KL-IDK', 'en', 'Idukki'),             ('IN-KL-IDK', 'ml', 'ഇടുക്കി'),           ('IN-KL-IDK', 'hi', 'इडुक्की'),         ('IN-KL-IDK', 'ar', 'إيدوكي'),
    ('IN-KL-EKM', 'en', 'Ernakulam'),          ('IN-KL-EKM', 'ml', 'എറണാകുളം'),        ('IN-KL-EKM', 'hi', 'एर्णाकुलम'),       ('IN-KL-EKM', 'ar', 'إرناكولام'),
    ('IN-KL-TSR', 'en', 'Thrissur'),           ('IN-KL-TSR', 'ml', 'തൃശ്ശൂർ'),           ('IN-KL-TSR', 'hi', 'त्रिशूर'),          ('IN-KL-TSR', 'ar', 'ثريسور'),
    ('IN-KL-PKD', 'en', 'Palakkad'),           ('IN-KL-PKD', 'ml', 'പാലക്കാട്'),         ('IN-KL-PKD', 'hi', 'पालक्काड'),        ('IN-KL-PKD', 'ar', 'بالاكاد'),
    ('IN-KL-MLP', 'en', 'Malappuram'),         ('IN-KL-MLP', 'ml', 'മലപ്പുറം'),          ('IN-KL-MLP', 'hi', 'मलप्पुरम'),        ('IN-KL-MLP', 'ar', 'مالابورام'),
    ('IN-KL-KKD', 'en', 'Kozhikode'),          ('IN-KL-KKD', 'ml', 'കോഴിക്കോട്'),        ('IN-KL-KKD', 'hi', 'कोझिकोड'),        ('IN-KL-KKD', 'ar', 'كوزيكود'),
    ('IN-KL-WYD', 'en', 'Wayanad'),            ('IN-KL-WYD', 'ml', 'വയനാട്'),           ('IN-KL-WYD', 'hi', 'वायनाड'),          ('IN-KL-WYD', 'ar', 'وايناد'),
    ('IN-KL-KNR', 'en', 'Kannur'),             ('IN-KL-KNR', 'ml', 'കണ്ണൂർ'),            ('IN-KL-KNR', 'hi', 'कण्णूर'),          ('IN-KL-KNR', 'ar', 'كانور'),
    ('IN-KL-KSD', 'en', 'Kasaragod'),          ('IN-KL-KSD', 'ml', 'കാസർഗോഡ്'),         ('IN-KL-KSD', 'hi', 'कासरगोड'),         ('IN-KL-KSD', 'ar', 'كاساراغود')
  ) as v(code, locale, name)
  join public.regions r on r.code = v.code;
