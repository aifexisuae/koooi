-- Google sign-in on mobile (D-20) gets its own switch, next to
-- auth.google_web, so each surface can be turned on when it is ready.

insert into public.feature_flags (key, enabled, description) values
  ('auth.google_mobile', false,
   'Sign in with Google in the mobile app (needs a Google OAuth client)')
on conflict (key) do nothing;
