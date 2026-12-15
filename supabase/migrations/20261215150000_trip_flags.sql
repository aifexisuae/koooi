-- Trip tracker (offline GPS trip with photos) and its 3D flyover video
-- recap each get a switch, off until the owner turns them on. Routes and
-- trip photos stay on the phone, so these flags add no tables.

insert into public.feature_flags (key, enabled, description) values
  ('trip.tracker', false,
   'Trip tracker in the mobile app: record a fishing trip offline with photos and a summary'),
  ('trip.video', false,
   'Trip video recap (3D flyover made on the phone; needs a map provider)')
on conflict (key) do nothing;
