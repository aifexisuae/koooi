# Google sign-in setup

The website is closed to users (owner, 2 Jan 2027), so only the mobile steps matter now. The mobile app returns to itself after Google, not to the website. The buttons are built on web and mobile but stay hidden until their flags are on. The steps below change hosted services, so each needs the owner's approval. The client secret is entered by the owner in the Supabase dashboard only: never in the repository, chat or an app build.

## 1. Google Cloud (owner)
1. In the Google Auth Platform, set up the consent screen for Koooi with only the `openid`, `email` and `profile` scopes.
2. Create an OAuth client of type **Web application**. Web and mobile both use it, because the mobile app signs in through the browser.
3. Authorized redirect URI: `https://qkxclzxiudjbnkxcpkqx.supabase.co/auth/v1/callback`

While the consent screen is in testing mode, only the listed test users can sign in.

## 2. Supabase Auth (hosted)
1. Providers > Google: enable it and enter the client ID and secret.
2. URL configuration > Redirect URLs, add:
   - `com.aifexis.koooi://login-callback` (mobile)
   - `https://koooi-one.vercel.app/api/auth/callback**` (web)

## 3. Switch it on
1. Apply the migration that adds `auth.google_mobile`.
2. Web also needs `NEXT_PUBLIC_AUTH_ENABLED=true` and the Supabase settings in Vercel; production shows no sign-in today.
3. Turn on `auth.google_mobile` and `auth.google_web` separately, each after a real sign-in test.

Rollback: turn the flag off. Email codes keep working either way.

## Before an App Store release
App Review Guideline 4.8 asks apps with a third-party login to offer an equivalent privacy-focused option, usually Sign in with Apple. Check the current wording and decide before submitting the iOS app with Google sign-in on.
