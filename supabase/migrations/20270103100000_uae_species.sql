-- FR-04, FR-05, F01: the sea fish commonly caught and sold in the UAE (owner
-- request, 2 Jan 2027). 33 new fish, and 16 Kerala fish that also live there.
--
-- Chosen because a UAE source names them: the Cabinet resolution on exporting
-- aquatic life (2023), The State of Abu Dhabi Fisheries 2023 (Environment
-- Agency), the UAE list of the Saudi Food and Drug Authority, or, for a few
-- anglers' fish, UAE angling guides. Sharks and rays are left out.
-- Scientific names and IUCN status follow FishBase; 'unknown' means data
-- deficient, not evaluated, or not looked up. The UAE lists use older names
-- for some fish, kept as search words: Acanthopagrus latus (the Gulf fish is
-- A. arabicus), Carangoides bajad, Carangoides malabaricus and Crenimugil
-- seheli.
-- Arabic names are the local UAE ones. Hindi and Malayalam names are drafts:
-- a known market name where there is one, otherwise the English name spelled
-- out. They need a native check (curators can edit them in the admin app).
--
-- No fishing rules or size limits are added here.
-- Rollback: update public.species set review_state = 'retired'
--            where source like 'Koooi UAE list%';
--           delete from public.species_regions where region_id =
--             (select id from public.regions where code = 'AE');
-- Retiring keeps the catches that already use these fish.

create temp table uae_fish (
  slug text, scientific text, conservation text, en text, ar text, ml text, hi text, aliases text[], ord integer generated always as identity
);

insert into uae_fish (slug, scientific, conservation, en, ar, ml, hi, aliases) values
  ('orange-spotted-grouper', 'Epinephelus coioides', 'least_concern', 'Orange-spotted grouper', 'هامور', 'ഹമൂർ (കലവ)', 'हमूर (ग्रूपर)', '{hamour,hammour}'),
  ('areolate-grouper', 'Epinephelus areolatus', 'least_concern', 'Areolate grouper', 'قطو', 'അരിയോലേറ്റ് കലവ', 'एरियोलेट ग्रूपर', '{qatoo,سمان}'),
  ('spangled-emperor', 'Lethrinus nebulosus', 'least_concern', 'Spangled emperor', 'شعري', 'വിളമീൻ', 'स्पैंगल्ड एम्परर', '{shaari,sheri}'),
  ('pink-ear-emperor', 'Lethrinus lentjan', 'least_concern', 'Pink ear emperor', 'شخيلي', 'പിങ്ക് ഇയർ വിളമീൻ', 'पिंक ईयर एम्परर', '{shaari eshkheli,redspot emperor}'),
  ('smalltooth-emperor', 'Lethrinus microdon', 'least_concern', 'Smalltooth emperor', 'سولي', 'സ്മോൾടൂത്ത് വിളമീൻ', 'स्मॉलटूथ एम्परर', '{souli,صولي}'),
  ('king-soldierbream', 'Argyrops spinifer', 'least_concern', 'King soldierbream', 'كوفر', 'കിങ് സോൾജിയർ ബ്രീം', 'किंग सोल्जर ब्रीम', '{kofar,kofer}'),
  ('twobar-seabream', 'Acanthopagrus bifasciatus', 'least_concern', 'Twobar seabream', 'فسكر', 'ടൂബാർ സീബ്രീം', 'टूबार सी ब्रीम', '{faskar}'),
  ('arabian-yellowfin-seabream', 'Acanthopagrus arabicus', 'least_concern', 'Arabian yellowfin seabream', 'شعم', 'അറേബ്യൻ യെല്ലോഫിൻ സീബ്രീം', 'अरेबियन येलोफ़िन सी ब्रीम', '{shaam,أبو ريالة صفراء,Acanthopagrus latus}'),
  ('goldlined-seabream', 'Rhabdosargus sarba', 'unknown', 'Goldlined seabream', 'قابط', 'ഗോൾഡ്‌ലൈൻഡ് സീബ്രീം', 'गोल्डलाइंड सी ब्रीम', '{qabit}'),
  ('sobaity-seabream', 'Sparidentex hasta', 'least_concern', 'Sobaity seabream', 'صبيطي', 'സൊബൈറ്റി സീബ്രീം', 'सोबैती सी ब्रीम', '{sobaity}'),
  ('golden-trevally', 'Gnathanodon speciosus', 'least_concern', 'Golden trevally', 'زريدي', 'ഗോൾഡൻ ട്രെവലി', 'गोल्डन ट्रेवली', '{zuraidi,gufdar}'),
  ('orangespotted-trevally', 'Flavocaranx bajad', 'least_concern', 'Orangespotted trevally', 'جش نعيمي', 'ഓറഞ്ച് സ്പോട്ടഡ് ട്രെവലി', 'ऑरेंज स्पॉटेड ट्रेवली', '{jesh naeemi,jesh um al hala,Carangoides bajad}'),
  ('malabar-trevally', 'Platycaranx malabaricus', 'least_concern', 'Malabar trevally', 'جش صال', 'വേളാപ്പാര', 'मालाबार ट्रेवली', '{jesh sal,Carangoides malabaricus}'),
  ('talang-queenfish', 'Scomberoides commersonnianus', 'least_concern', 'Talang queenfish', 'ضلع', 'പലമീൻ', 'तलांग क्वीनफ़िश', '{dhila,bassar,queenfish}'),
  ('needlescaled-queenfish', 'Scomberoides tol', 'unknown', 'Needlescaled queenfish', 'بسار', 'നീഡിൽസ്കെയിൽഡ് ക്വീൻഫിഷ്', 'नीडलस्केल्ड क्वीनफ़िश', '{}'),
  ('yellowtail-scad', 'Atule mate', 'least_concern', 'Yellowtail scad', 'دردمان', 'യെല്ലോടെയിൽ സ്കാഡ്', 'येलोटेल स्कैड', '{durduman}'),
  ('greater-amberjack', 'Seriola dumerili', 'least_concern', 'Greater amberjack', 'حمام البحر', 'പൊന്നാരമീൻ', 'ग्रेटर एम्बरजैक', '{hammam,صريخة}'),
  ('white-spotted-rabbitfish', 'Siganus canaliculatus', 'least_concern', 'White-spotted rabbitfish', 'صافي', 'വൈറ്റ് സ്പോട്ടഡ് റാബിറ്റ്ഫിഷ്', 'व्हाइट स्पॉटेड रैबिटफ़िश', '{safi,safi arabi,spinefoot}'),
  ('longtail-silver-biddy', 'Gerres longirostris', 'unknown', 'Longtail silver biddy', 'بدح', 'പുരച്ചി', 'लॉन्गटेल सिल्वर बिडी', '{badah}'),
  ('silver-grunt', 'Pomadasys argenteus', 'least_concern', 'Silver grunt', 'نقرور', 'സിൽവർ ഗ്രണ്ട്', 'सिल्वर ग्रंट', '{naqroor,سنكسر}'),
  ('painted-sweetlips', 'Diagramma pictum', 'unknown', 'Painted sweetlips', 'فرش', 'പെയിന്റഡ് സ്വീറ്റ്‌ലിപ്സ്', 'पेंटेड स्वीटलिप्स', '{farsh}'),
  ('sordid-rubberlip', 'Plectorhinchus sordidus', 'least_concern', 'Sordid rubberlip', 'ينم', 'സോർഡിഡ് റബ്ബർലിപ്', 'सॉर्डिड रबरलिप', '{yanam}'),
  ('blackspot-snapper', 'Lutjanus ehrenbergii', 'least_concern', 'Blackspot snapper', 'نيسر', 'മുറുമീൻ', 'ब्लैकस्पॉट स्नैपर', '{naiser}'),
  ('dory-snapper', 'Lutjanus fulviflamma', 'least_concern', 'Dory snapper', 'نيسرة', 'ഡോറി സ്നാപ്പർ', 'डोरी स्नैपर', '{aqalah}'),
  ('malabar-blood-snapper', 'Lutjanus malabaricus', 'least_concern', 'Malabar blood snapper', 'حمرا', 'മലബാർ ബ്ലഡ് സ്നാപ്പർ', 'मालाबार ब्लड स्नैपर', '{hamra}'),
  ('hound-needlefish', 'Tylosurus crocodilus', 'least_concern', 'Hound needlefish', 'حقول', 'പല്ലൻകോലി', 'हाउंड नीडलफ़िश', '{haqool,دوالمي}'),
  ('bluespot-mullet', 'Moolgarda seheli', 'least_concern', 'Bluespot mullet', 'بياح', 'കണമ്പ്', 'ब्लूस्पॉट मुलेट', '{beyah,beyah arabi,kanambu,Crenimugil seheli}'),
  ('mahi-mahi', 'Coryphaena hippurus', 'least_concern', 'Mahi-mahi', 'دوراده', 'പുള്ളിമോത', 'माही-माही', '{dorado,dolphinfish,pulli motha}'),
  ('longtail-tuna', 'Thunnus tonggol', 'unknown', 'Longtail tuna', 'قباب', 'ലോങ്ടെയിൽ ചൂര', 'लॉन्गटेल टूना', '{qabab}'),
  ('frigate-tuna', 'Auxis thazard', 'unknown', 'Frigate tuna', 'طبان صغير', 'അയല ചൂര', 'फ्रिगेट टूना', '{kudutha}'),
  ('great-barracuda', 'Sphyraena barracuda', 'least_concern', 'Great barracuda', 'الجد الكبير', 'ഗ്രേറ്റ് ബാരക്കുഡ', 'ग्रेट बाराकुडा', '{}'),
  ('gulf-parrotfish', 'Scarus persicus', 'unknown', 'Gulf parrotfish', 'القين', 'തത്തമീൻ', 'गल्फ़ पैरटफ़िश', '{gain}'),
  ('pearly-goatfish', 'Parupeneus margaritatus', 'least_concern', 'Pearly goatfish', 'سلطان إبراهيم', 'സുൽത്താൻ ഇബ്രാഹിം', 'सुल्तान इब्राहिम', '{sultan ibrahim}');

insert into public.species (slug, scientific_name, habitat, conservation, review_state, source, sort_order)
select slug, scientific, 'marine', conservation, 'approved',
       'Koooi UAE list, 2 Jan 2027 (Hindi and Malayalam names need a native check)', 100 + ord
  from uae_fish;

insert into public.species_translations (species_id, locale, common_name)
select s.id, n.locale, n.name
  from uae_fish f
  join public.species s on s.slug = f.slug
 cross join lateral (values ('en', f.en), ('ar', f.ar), ('ml', f.ml), ('hi', f.hi)) as n(locale, name);

insert into public.species_aliases (species_id, alias)
select s.id, a.alias
  from uae_fish f
  join public.species s on s.slug = f.slug
 cross join lateral unnest(f.aliases) as a(alias);

-- Fish already in the app that are common in the UAE too: local search words.
create temp table uae_known (slug text, aliases text[]);
insert into uae_known (slug, aliases) values
  ('seer-fish', '{kanaad,kingfish,كنعد}'),
  ('cobia', '{sikkil,سكل,سرغة}'),
  ('barracuda', '{jedd,جد}'),
  ('giant-trevally', '{jesh al farou,جش الفرو}'),
  ('mangrove-red-snapper', '{umm dhrais,أم ضريس}'),
  ('milkfish', '{aifah,عيفة}'),
  ('giant-sea-catfish', '{khan}'),
  ('threadfin-bream', '{basij,باسج}'),
  ('little-tuna', '{طبان}'),
  ('yellowfin-tuna', '{جيذر}'),
  ('sailfish', '{faras,فرس}'),
  ('indian-mackerel', '{قرفا}'),
  ('oil-sardine', '{ooma,عوم}'),
  ('silver-pomfret', '{zubaidi,زبيدي}'),
  ('black-pomfret', '{حلوايوه}'),
  ('ribbonfish', '{}');

insert into public.species_aliases (species_id, alias)
select s.id, a.alias
  from uae_known k
  join public.species s on s.slug = k.slug
 cross join lateral unnest(k.aliases) as a(alias)
on conflict do nothing;

-- One list for the whole country, as Kerala has one for the whole state.
insert into public.species_regions (species_id, region_id)
select s.id, r.id
  from public.species s
 cross join public.regions r
 where r.code = 'AE'
   and s.slug in (select slug from uae_fish union all select slug from uae_known);

drop table uae_fish, uae_known;

-- A region's list now includes fish linked to any region above it. Until now
-- only the direct parent counted, so Dubai the district would have missed a
-- list kept for the country.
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
  with recursive above as (
    select r.id, r.parent_id from public.regions r where r.code = p_region_code
    union all
    select r.id, r.parent_id from public.regions r join above a on r.id = a.parent_id
  )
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
          or exists (select 1 from public.species_regions sr
                      where sr.species_id = s.id and sr.region_id in (select a.id from above a)))
     and (nullif(btrim(p_query), '') is null
          or s.scientific_name ilike '%' || btrim(p_query) || '%'
          or exists (select 1 from public.species_translations x
                      where x.species_id = s.id and x.common_name ilike '%' || btrim(p_query) || '%')
          or exists (select 1 from public.species_aliases a
                      where a.species_id = s.id and a.alias ilike '%' || btrim(p_query) || '%'))
   order by s.sort_order, s.slug
   limit 200;
$$;
