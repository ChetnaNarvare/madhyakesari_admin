# News API

Spring Boot 3 + PostgreSQL backend for the Hindi news website.
**Public read APIs** for the news site, plus **admin APIs** (login, roles, articles, categories,
videos, shorts, team, photo upload) for the admin panel.

## What you need installed

| Tool | Why | Get it |
|---|---|---|
| JDK 21 | Runs the app | Eclipse Temurin 21 (adoptium.net) |
| Maven 3.9+ | Builds the app | maven.apache.org, or just open the project in IntelliJ IDEA (Maven is built in) |
| Docker Desktop | Runs PostgreSQL locally, and the integration tests | docker.com |

## Run it locally

```bash
# 1. Start PostgreSQL (first time downloads the image)
docker compose up -d db

# 2. Start the API with demo content
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

On startup Flyway creates all tables, adds the categories, and (dev profile only) loads
50 demo articles, 8 videos and 10 shorts that match the Flutter app's mock data.

Then open:

- API docs (try every endpoint): http://localhost:8080/swagger-ui.html
- Home payload: http://localhost:8080/api/v1/home
- Health check: http://localhost:8080/actuator/health

In IntelliJ: open the folder, wait for Maven to import, then run `NewsApiApplication`
with *Active profiles* = `dev`.

## Run the tests

```bash
mvn test
```

The integration test starts its own PostgreSQL in Docker (Testcontainers), so Docker Desktop must be running.

## Public endpoints

| Method | Path | Returns |
|---|---|---|
| GET | `/api/v1/home` | Lead, latest, breaking, trending, shorts, videos and 5 stories per category |
| GET | `/api/v1/categories` | Nav categories with city sub-categories |
| GET | `/api/v1/categories/{slug}/articles?page=0&size=20` | Paged stories (a state includes its cities) |
| GET | `/api/v1/articles/{slug}` | Full article + author, tags, 3 related |
| GET | `/api/v1/articles/latest?size=10` | Latest stories |
| GET | `/api/v1/articles/trending?size=5` | Most read in the last 48 h |
| POST | `/api/v1/articles/{slug}/view` | Counts a page view (204) |
| GET | `/api/v1/breaking?size=6` | Breaking ticker |
| GET | `/api/v1/search?q=इंदौर` | Search titles + summaries |
| GET | `/api/v1/videos`, `/api/v1/videos/{slug}` | Videos |
| GET | `/api/v1/shorts` | Shorts feed |

Lists use one shape: `{ "items": [], "page": 0, "size": 20, "totalItems": 50, "totalPages": 3 }`.
Errors use one shape: `{ "status": 404, "code": "NOT_FOUND", "message": "...", "fields": {}, "timestamp": "..." }`.
Public GETs are cached for 60 seconds (in memory + `Cache-Control` header).

## Admin APIs (for the admin panel)

On first start, if there is no active admin, one is created:
**`admin@news.local` / `Admin@12345`** (set `ADMIN_EMAIL` / `ADMIN_PASSWORD` to change it).
Log in to the admin panel and change the password under **टीम**.

All `/api/admin/**` calls need `Authorization: Bearer <token>` from the login call.
In Swagger, call `/api/admin/auth/login`, copy the `token`, click **Authorize** and paste it.

| Method | Path | Who |
|---|---|---|
| POST | `/api/admin/auth/login` | anyone (5 wrong passwords = 15 min lock) |
| GET | `/api/admin/auth/me`, `/api/admin/dashboard` | logged in |
| GET, POST, PUT, DELETE | `/api/admin/articles[/{id}]` | logged in; reporters: own drafts only, can't publish or delete |
| POST | `/api/admin/media` (multipart `file`, `alt`, `credit`) | logged in |
| GET / POST, PUT / DELETE | `/api/admin/categories` | all / editors / admins |
| CRUD | `/api/admin/videos`, `/api/admin/shorts` | editors, admins |
| GET | `/api/admin/users/authors` | logged in |
| CRUD | `/api/admin/users` | admins |

Every admin save clears the public 60-second cache, so changes show on the site right away.
A published item with a future date is "scheduled": the public API hides it until then.

### Uploaded photos

Saved in the `uploads/` folder inside the project (setting `UPLOAD_DIR`) and served at
`http://localhost:8080/uploads/...`. JPG/PNG are resized to 1200 px and 300 px. For the live site,
add a Cloudflare R2 / S3 version of `StorageService`; the database stores only URLs, so nothing else changes.

## Project layout

```
src/main/java/com/khabardarpan/api/
  config/    CORS, OpenAPI, typed settings (news.*)
  common/    error handling, paging, cache headers, shared DTOs
  category/  article/  video/  shorts/  home/   one folder per feature: entity, repository, service, controller, DTOs
  user/  tag/  media/                           entities used by articles
src/main/resources/
  application.yml            shared settings
  application-dev.yml        adds demo data
  application-prod.yml       everything from environment variables
  db/migration/              V1 schema, V2 categories  (all environments)
  db/demo/                   V100 demo content         (dev only)
```

## Configuration

| Variable | Default (local) | Notes |
|---|---|---|
| `DB_URL` | `jdbc:postgresql://localhost:5432/news` | |
| `DB_USER` / `DB_PASSWORD` | `news` / `news` | |
| `CORS_ORIGINS` | `http://localhost:*` | Comma-separated; in prod your site + admin domains |
| `PORT` | `8080` | |
| `SPRING_PROFILES_ACTIVE` | none | `dev` locally, `prod` on servers |
| `JWT_SECRET` | a dev-only value | Signs login tokens; at least 32 characters, **must** be set in prod |
| `ADMIN_EMAIL` / `ADMIN_PASSWORD` | `admin@news.local` / `Admin@12345` | First admin account |
| `UPLOAD_DIR` | `uploads` | Where photos are saved |
| `PUBLIC_BASE_URL` | `http://localhost:8080` | Used to build photo URLs |

See `.env.example`. Never commit real passwords.

## Notes and known limits

- **Schema changes:** add a new file `V3__describe_change.sql` in `db/migration`. Never edit V1/V2 after they've run anywhere.
- **Images:** the `media` table stores URLs, so moving from demo picsum.photos images to local disk or
  Cloudflare R2 later needs no schema change.
- **Videos and Shorts:** set `youtube_id` (the 11-character ID) on `videos` or `shorts` rows to play YouTube videos.
  A short without `youtube_id` is shown as a picture + headline card.
- **Article bodies** are HTML; render them in Flutter with a package such as `flutter_html`.
- **Search** uses Postgres `simple` text search plus partial title matching, because Postgres has no Hindi stemmer.
- **View counting** isn't rate-limited yet; add per-IP limits before launch.
- **Login tokens** last 12 hours. A deactivated user's token keeps working until it expires.
- Reserved article slugs: `latest`, `trending` (they're endpoint names).

## Next

Cloud photo storage (Cloudflare R2), refresh tokens, password reset by email, rate-limited view counting,
comments/notifications if needed.
