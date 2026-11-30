# World Memories 🌍

A shared 3D globe where a small invited group pins the places they've been.
See [SPEC.md](SPEC.md) for the full specification and milestones.

## Development

```sh
npm install
npm run dev       # http://localhost:5173/
npm run build     # type-check + production build into dist/
npm run preview   # serve dist/ at http://localhost:4173/
npm run lint
```

Copy `.env.example` to `.env` and fill in the Supabase project URL and publishable key
(Supabase dashboard → Project Settings → API Keys).

## Supabase setup (one time)

1. **Schema:** SQL Editor → New query → paste `supabase/migrations/0001_init.sql` → Run.
   Then do the same with `0002_keep_alive.sql`.
2. **Disable sign-ups:** Authentication → Sign In / Providers → turn off
   *Allow new users to sign up*. Keep the *Email* provider enabled.
3. **Redirect URLs:** Authentication → URL Configuration
   - Site URL: `https://<your-domain>/`
   - Redirect URLs: `https://<your-domain>/**`, `http://localhost:5173/**`, `http://localhost:4173/**`
4. **Invite members:** Authentication → Users → Add user → *Send invitation*.
   The invitation link logs them in and asks them to choose a display name.
   Afterwards they log in from the site with a magic link.

Supabase's built-in email sender allows only a few emails per hour, which is enough for a
small group.

## Deployment (GitHub Pages on a custom domain)

1. Create a GitHub repository and push to `main`. On a free GitHub plan the repository must
   be public for Pages to work.
2. Repository **Settings → Pages → Build and deployment → Source: GitHub Actions**.
3. Add the repository **Variables** `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`
   (Settings → Secrets and variables → Actions → Variables).
4. Run the workflow (push, or Actions → Deploy to GitHub Pages → Run workflow).
5. **Cloudflare DNS** for the domain:
   - Subdomain (e.g. `memories.example.com`): `CNAME memories → <github-user>.github.io`.
   - Apex (`example.com`): `A @ → 185.199.108.153`, `185.199.109.153`, `185.199.110.153`,
     `185.199.111.153` (and optionally the `AAAA` records `2606:50c0:8000::153` … `8003::153`).
   - Proxy status **DNS only** (grey cloud), so GitHub can issue the HTTPS certificate.
6. Recommended: verify the domain on your GitHub account (Settings → Pages → Add a domain)
   with the TXT record GitHub gives you; this stops anyone else from claiming it.
7. Repository **Settings → Pages → Custom domain**: enter the domain, wait for the DNS check,
   then tick **Enforce HTTPS** once it is offered (can take up to an hour).

Every push to `main` builds and deploys through `.github/workflows/deploy.yml`.

### Keep-alive

A free Supabase project pauses after about a week without activity, and the site then
cannot load pins until it is resumed from the dashboard. `.github/workflows/keep-alive.yml`
prevents this: every Monday and Thursday it calls the `keep_alive()` database function
(`0002_keep_alive.sql`), which returns `1` and reads no data. It uses the same repository
variables as the deployment. Run it once by hand (Actions → Keep Supabase awake → Run
workflow) to check it. A failed run means GitHub emails you; a paused project can be
resumed from the Supabase dashboard.

## Notes

- Map tiles and style: [OpenFreeMap](https://openfreemap.org) (`liberty` style), no API key.
- MapLibre GL v6 is used directly (no React wrapper). Its web worker is shipped as a Vite
  asset and registered with `setWorkerUrl` in `src/globe/Globe.tsx`; without that, the
  bundled app fails with "Worker failed to load".
