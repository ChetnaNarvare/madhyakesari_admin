# खबर दर्पण: Hindi news website (Flutter Web)

The public news site. All content now comes from the **news-api** backend
(Spring Boot + PostgreSQL). There is no mock data any more.

## Run it

1. **Start the backend first.** In IntelliJ, run `NewsApiApplication` with Active profiles = `dev`,
   and wait for "Started NewsApiApplication".
2. **Run the website:**

```bash
cd khabar_darpan
flutter create . --platforms=web   # first time only: generates the web/ folder
flutter pub get
flutter run -d chrome
```

The site calls the backend at `http://localhost:8080`. If the backend isn't running,
each page shows "सर्वर से कनेक्ट नहीं हो पाया" with a retry button.

## Pointing at a different backend

```bash
flutter run -d chrome --dart-define=API_URL=http://192.168.1.10:8080
flutter build web --release --dart-define=API_URL=https://api.yoursite.com
```

The backend must allow the website's address in `CORS_ORIGINS`
(local `http://localhost:*` is allowed by default).

## Which page uses which endpoint

| Page | Route | Backend endpoint |
|---|---|---|
| Home | `/` | `GET /api/v1/home` (one call for every section) |
| Category | `/category/:slug` | `GET /api/v1/categories/:slug/articles` (20 at a time, "load more") |
| Article | `/article/:slug` | `GET /api/v1/articles/:slug` + `POST .../view` |
| Videos | `/videos`, `/video/:slug` | `GET /api/v1/videos`, `GET /api/v1/videos/:slug` |
| Shorts | `/shorts`, `/shorts/:id` | `GET /api/v1/shorts` |
| Search | search icon | `GET /api/v1/search?q=` |
| Nav menu, breaking ticker, sidebar | every page | `/categories`, `/breaking`, `/articles/latest`, `/articles/trending` |

## Project layout

```
lib/
  main.dart                 app entry; loads the nav categories
  core/config.dart          backend address (API_URL)
  data/api_client.dart      HTTP calls, Hindi-safe JSON decoding, error messages
  data/news_repository.dart one method per endpoint, 60-second cache
  data/models.dart          Article, VideoItem, ShortItem, HomeData, ...
  widgets/async_view.dart   spinner / error + retry / content, used by every page
  widgets/  screens/        UI, unchanged in design
```

## Known limits

- **Article body:** the backend sends HTML; the site shows it as plain paragraphs.
  For bold, links and images inside articles, add `flutter_html` later.
- **Videos** play with YouTube's embed player (`lib/widgets/youtube_player.dart`). A video needs its
  YouTube ID in the backend's `videos.youtube_id` column; without one, the page says the link isn't added yet.
  If a video has no thumbnail, YouTube's own thumbnail is used.
- **Shorts** with a `youtube_id` play as vertical YouTube Shorts; only the visible one plays. Over a playing
  Short, swipes go to YouTube, so the feed has up/down buttons.
- **Images:** demo articles use placeholder photos; real images come with the admin panel's upload feature.
- **SEO:** Flutter Web pages aren't readable by Google; see the plan doc before launch.

## हिंदी / English switch

The **हिं | EN** switch in the top-right corner changes menus, buttons, dates and messages.
News content (and messages that come from the backend) stays in the language it was written in.
The choice is saved in the browser.

- Every label is written as `tr('हिंदी', 'English')` (see `lib/core/i18n.dart`).
- To add a new label, write it the same way. To change a translation, edit its `tr(...)` call.
- On the news site, category names in English come from each category's English name (set in the admin panel).
