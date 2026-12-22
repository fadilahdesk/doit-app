# DŌIT — Multi-user starter

This package adapts the supplied DŌIT V4 HTML app for individual user accounts.

## Architecture

- **Frontend:** existing responsive DŌIT app (`index.html`)
- **Authentication:** Supabase Auth (email/password and Google OAuth)
- **Cloud data:** Supabase Postgres, one private JSONB row per authenticated user
- **Hosting:** Cloudflare Pages
- **Source control / deployment:** GitHub repository connected to Cloudflare Pages

Chrome/local browser storage is only used as a per-user device cache. Supabase is the primary cloud store, so users can sign in on another device and retrieve the same records.

## 1. Create Supabase project

1. Create a project at https://supabase.com.
2. Open **SQL Editor** and run `supabase-schema.sql`.
3. In **Project Settings → API**, copy the Project URL and the publishable key (or legacy anon key).
4. The supplied project URL and publishable key have already been inserted into `index.html`. If you create a different Supabase project later, replace those two values there.

The publishable/anon key is intended for browser use. Never put a `service_role` or secret key in this file, GitHub, or Cloudflare Pages environment variables for this static frontend.

## 2. Configure email authentication

In Supabase **Authentication → URL Configuration**:
- Set the Site URL to your Cloudflare Pages URL (for example `https://your-app.pages.dev`).
- Add the deployed URL and your local development URL to Redirect URLs.

In **Authentication → Providers → Email**, enable email/password sign-up. Configure email confirmation and SMTP according to your launch requirements. For production, use a reliable custom SMTP provider.

## 3. Configure Google sign-in

1. In Supabase **Authentication → Providers → Google**, enable Google.
2. Create a Google OAuth Client ID and Client Secret in Google Cloud Console.
3. Add the Supabase callback URL shown on the Google provider setup page to the Google OAuth authorized redirect URIs.
4. Paste the Google Client ID and Secret into the Supabase Google provider settings.
5. Add the app's Cloudflare Pages URL to Supabase's allowed Redirect URLs.

Google OAuth credentials belong in Supabase provider settings, not in `index.html`.

## 4. Publish with GitHub + Cloudflare Pages

1. Create a GitHub repository, for example `doit-app`.
2. Upload `index.html` and `supabase-schema.sql` (optionally this README).
3. In Cloudflare Dashboard → **Workers & Pages → Create → Pages → Connect to Git**.
4. Select the repository.
5. For a plain static HTML app, use:
   - Framework preset: **None**
   - Build command: leave blank
   - Build output directory: `/` (repository root)
6. Deploy. Add the resulting `https://...pages.dev` URL to Supabase Auth URL Configuration.

Every push to the connected GitHub branch will trigger a new Cloudflare Pages deployment.

## 5. Test before inviting users

- Create a test account with email/password.
- Confirm sign-up if email confirmation is enabled.
- Log in and add a test record.
- Log out, then log in again: the record should remain.
- Open the deployed app in another browser/device and log in: the same record should load.
- Create a second account and confirm it cannot see the first account's records.
- Test Google sign-in after provider setup.

## Data and privacy notes

- Each user has a separate `user_data` row keyed by their Supabase Auth user ID.
- Row Level Security (RLS) is enabled. The policies require `auth.uid() = user_id`; users cannot query another user's row through the browser client.
- The existing app's attachments are currently retained in the JSON payload as data URLs (the existing 2 MB per-file limit remains). This is suitable for a starter/small personal dataset, but a production release should move attachments to a private Supabase Storage bucket with per-user folder policies.
- The app uses HTTPS when deployed on Cloudflare Pages. Use strong passwords, enable email confirmation, configure SMTP, and consider MFA before a public launch.
- This is a deployment-ready starter, not a completed production security audit. Backups, retention, account deletion/export, rate limits, and privacy/legal documents should be added before a public commercial release.

## Local preview

You can open `index.html` in a browser after adding the Supabase URL and key. For OAuth redirect testing, use a local web server (for example VS Code Live Server) and add that exact local URL to Supabase Redirect URLs.
