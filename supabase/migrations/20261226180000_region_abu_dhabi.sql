-- FR-23, FR-03: Abu Dhabi as a home district (owner request, 26 Dec 2026).
-- Data only: United Arab Emirates > Abu Dhabi emirate > Abu Dhabi, with the
-- UAE time zone and names in ml, en, hi and ar. The centre lets the server
-- label positions within 80 km as Abu Dhabi, as it does for Kerala districts.
-- No species, places or fishing rules are added for the UAE here.
insert into public.regions (code, level, time_zone, default_locale, enabled, sort_order) values
  ('AE', 'country', 'Asia/Dubai', 'en', true, 1);

insert into public.regions (code, level, parent_id, time_zone, default_locale, enabled, sort_order)
select 'AE-AZ', 'state', id, 'Asia/Dubai', 'en', true, 1 from public.regions where code = 'AE';

-- Sorted after the Kerala districts (1 to 14).
insert into public.regions (code, level, parent_id, time_zone, default_locale, enabled, sort_order, centroid)
select 'AE-AZ-AUH', 'district', id, 'Asia/Dubai', 'en', true, 101,
       extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
  from public.regions where code = 'AE-AZ';

insert into public.region_translations (region_id, locale, name)
select r.id, v.locale, v.name
  from (values
    ('AE',        'en', 'United Arab Emirates'), ('AE',        'ml', 'യുഎഇ'),
    ('AE',        'hi', 'संयुक्त अरब अमीरात'),      ('AE',        'ar', 'الإمارات العربية المتحدة'),
    ('AE-AZ',     'en', 'Abu Dhabi'),            ('AE-AZ',     'ml', 'അബുദാബി'),
    ('AE-AZ',     'hi', 'अबू धाबी'),              ('AE-AZ',     'ar', 'أبوظبي'),
    ('AE-AZ-AUH', 'en', 'Abu Dhabi'),            ('AE-AZ-AUH', 'ml', 'അബുദാബി'),
    ('AE-AZ-AUH', 'hi', 'अबू धाबी'),              ('AE-AZ-AUH', 'ar', 'أبوظبي')
  ) as v(code, locale, name)
  join public.regions r on r.code = v.code;
