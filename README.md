# Bayo Olatunji & Co. — Web (Flutter)

Flutter web app for the firm's public website and a separate admin back office. **One codebase, two builds:** the public site never contains admin code.

| Build | Entry point | Domain |
| --- | --- | --- |
| Public site | `lib/main_public.dart` | `bayoolatunjiandco.com` |
| Admin | `lib/main_admin.dart` | `admin.bayoolatunjiandco.com` |

It talks to the Fastify API (see the backend README).

**Stack:** Flutter (web) · `go_router` · `http` · `url_launcher` · `google_fonts`

---

## Quick start

You need the Flutter SDK and a running API (default `http://localhost:3000`).

```bash
flutter pub get

# Public site
flutter run -d chrome -t lib/main_public.dart

# Admin
flutter run -d chrome -t lib/main_admin.dart
```

`lib/main.dart` simply runs the public site, so a plain `flutter run -d chrome` also works.

### Configuration

Set at build or run time with `--dart-define`:

| Define | Default | Used for |
| --- | --- | --- |
| `API_BASE` | `http://localhost:3000` | API base URL |
| `SITE_URL` | `https://bayoolatunjiandco.com` | Admin's article "View" link to the public site |

```bash
flutter run -d chrome -t lib/main_admin.dart \
  --dart-define=API_BASE=http://localhost:3000
```

Read in `lib/services/api_config.dart`.

> The API must allow your dev origin. Locally, `CORS_ORIGIN=*` on the backend does it. Flutter picks a random port per run unless you pass `--web-port 5000`.

## Project layout

```
lib/
  main.dart / main_public.dart / main_admin.dart   Entry points
  app.dart                 App shell, takes a router
  public_router.dart       Routes: /  and  /insights/:slug
  admin_router.dart        Routes under /admin, with the auth guard
  core/                    Theme, responsive helpers, layout constants
  layout/                  Site app bar, drawer, footer
  pages/                   Home, article page, not-found
  sections/                Home page sections (hero, team, insights, contact, ...)
  widgets/                 Reusable UI (forms, cards, modals, phone field, AsyncView)
  models/                  Article, Member, Inquiry, ...
  data/                    Static copy + content_repository (cached API reads)
  services/                API client, auth, public and admin API wrappers
  admin/                   Admin screens (only imported by admin_router)
```

## How it works

### Data flow

- `services/api_client.dart` is the single HTTP layer. It unwraps the `{success, data}` envelope and throws `ApiException` (with `status`, `code`, `message`, field `details`, plus `isNetwork` / `isNotFound`). Requests time out after 20 seconds.
- `publicApi` is the unauthenticated client. `adminApi` (in `admin_api.dart`) is the authenticated one.
- `data/content_repository.dart` (`content`) caches team and article reads. **Failures are not cached**, so a retry actually retries.
- `widgets/async_view.dart` gives every API-backed section the same loading, error and retry states. Create the `Future` in `State`, not in `build`, otherwise it refires on every rebuild.

### Auth (admin only)

- `services/auth_service.dart` exposes a global `auth` (`ChangeNotifier`) with `login`, `restore`, `refresh`, `logout`.
- The access token (15 min) is held in memory and sent as a Bearer token. The refresh token is an **httpOnly cookie** the browser handles; the client uses `BrowserClient..withCredentials = true` (`http_client_web.dart`, chosen by conditional import).
- On a `401` the client refreshes once and retries. **Refreshes are single-flight**: the API treats refresh-token reuse as theft and revokes all sessions, so never trigger two at once.
- `admin_router.dart` redirects by `auth.status` (unknown shows a splash, signed out goes to login, signed in goes to the shell) and sends any non-`/admin` path to `/admin`.

### Routing

Hash URLs are used (`/#/...`), so no server rewrite rules are needed.

- Public: `/#/` and `/#/insights/:slug`
- Admin: `/#/admin` (inquiries, articles, article editor, team). On the admin domain, `/` redirects to `/admin`, so the bare domain just works.

### Admin screens (`lib/admin/`)

| Screen | Does |
| --- | --- |
| Login | Email and password sign-in |
| Inquiries | List, filter unread, mark read, delete, unread badge |
| Articles | List, publish/unpublish, delete, "View" opens the live article |
| Article editor | Create and edit articles and their sections |
| Team | Create, edit, hide, reorder (drag), delete members; optional photo URL |

## Adding things

**A new API-backed section**

1. Add or extend a model in `lib/models/`.
2. Add the call to `services/content_api.dart` and cache it in `content_repository.dart`.
3. Wrap the UI in `AsyncView<T>`.

**A new admin screen**

1. Put the page in `lib/admin/`.
2. Add the call to `admin_api.dart`.
3. Add the route inside the `ShellRoute` in `admin_router.dart` and a nav entry in `admin_shell.dart`.

**Keep the builds separate.** Public code must never import anything from `lib/admin/`, `admin_router.dart`, `auth_service.dart` or `admin_api.dart`. Check with:

```bash
grep -rlE "admin_router|admin/|auth_service|admin_api" lib --include=*.dart | grep -v "^lib/admin/"
```

The only expected hits are `lib/admin_router.dart`, `lib/main_admin.dart` and `lib/services/admin_api.dart`.

## Building and deploying

```bash
# Public site
flutter build web --release -t lib/main_public.dart \
  --dart-define=API_BASE=https://api.bayoolatunjiandco.com

# Admin
flutter build web --release -t lib/main_admin.dart \
  --dart-define=API_BASE=https://api.bayoolatunjiandco.com \
  --dart-define=SITE_URL=https://bayoolatunjiandco.com
```

Each build writes to `build/web/`. Deploy them as **two separate Vercel projects**:

```bash
rsync -a --delete --exclude .vercel build/web/ deploy/public/   # or deploy/admin/
cd deploy/public && vercel --prod
```

Keep `deploy/public` and `deploy/admin` as separate folders so each keeps its own `.vercel` link. Assign the domains in each Vercel project's settings.

DNS and backend must agree:

- `CORS_ORIGIN` on the API lists both site origins, exactly.
- The site, admin and API share the registrable domain `bayoolatunjiandco.com`, which is what lets the refresh cookie work across subdomains. Check the spelling of the API domain in `API_BASE`.

## Troubleshooting

| Symptom | Likely cause |
| --- | --- |
| Console: "blocked by CORS policy" | API `CORS_ORIGIN` does not match this origin, or the old API build is deployed |
| Admin login works, then signs out on reload | Cookie not being sent: API on a different registrable domain, or `API_BASE` not HTTPS in production |
| Signed out of everywhere at random | A refresh fired twice (reused token). Look for code bypassing the single-flight refresh |
| Content section stuck on error | API unreachable. Hit `API_BASE/health`, then use the retry button |
| Admin code appears in the public build | An import crossed over. Run the leak check above |
| Analyzer: `matchedLocation` undefined | `go_router` is older than v7. Upgrade it |
