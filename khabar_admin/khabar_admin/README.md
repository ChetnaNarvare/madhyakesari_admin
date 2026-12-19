# खबर दर्पण: Admin panel (Flutter Web)

The newsroom's admin website: log in, write and publish news with photos, and manage
categories, YouTube videos, Shorts and the team. It talks to the **news-api** backend.

## Run it

1. Start the backend in IntelliJ (▶ Run) and wait for "Started NewsApiApplication".
2. In a terminal inside this folder:

```bash
flutter create . --platforms=web   # first time only: creates the web/ folder
flutter pub get
flutter run -d chrome
```

3. Log in with the first admin account:
   - Email: `admin@news.local`
   - Password: `Admin@12345`

   Then open **टीम**, edit Admin, and set your own email and password.

## Who can do what

| | Reporter | Editor | Admin |
|---|---|---|---|
| Write stories, send for review | ✓ | ✓ | ✓ |
| Publish / schedule / unpublish, Breaking, LIVE, pin to home | | ✓ | ✓ |
| Edit anyone's story, delete stories | | ✓ | ✓ |
| Categories, videos, shorts | | ✓ | ✓ |
| Delete categories, manage team | | | ✓ |

## Writing a story

- **Headline** at the top. The **slug** (web address) fills in automatically for English headlines;
  for Hindi headlines type a short English slug like `mp-paddy-procurement`, or leave it empty.
- **Body:** paste or type. Every line becomes a paragraph. Toolbar: `## ` subheading, `**bold**`,
  `- ` list item, `> ` quote.
- **Photo:** click "फ़ोटो चुनें", add alt text and credit, and it uploads (JPG/PNG up to 10 MB).
- **Publish time:** leave empty to publish now; pick a future date to schedule.
- **Reporters** see "समीक्षा के लिए भेजें"; an editor then publishes it.

## Pointing at another backend

```bash
flutter build web --release --dart-define=API_URL=https://api.yoursite.com
```

The backend's `CORS_ORIGINS` must include the admin site's address.

## Project layout

```
lib/
  main.dart                    starts the app; shows login or the panel
  core/                        theme, config (API_URL), date/slug helpers, body text <-> HTML
  data/api.dart                HTTP calls with the login token
  data/session.dart            login state, kept across page refreshes
  data/models.dart             data shapes from /api/admin
  widgets/common.dart          badges, cards, dialogs, date picker, photo upload
  screens/                     login, shell (sidebar), dashboard, articles, editor,
                               categories, videos, shorts, team
```

## Not included yet

Comments, notifications, subscriptions and static pages (About, Privacy) from the reference
panel; a media library to reuse old photos; password reset by email.

## हिंदी / English switch

The **हिं | EN** switch in the top-right corner changes menus, buttons, dates and messages.
News content (and messages that come from the backend) stays in the language it was written in.
The choice is saved in the browser.

- Every label is written as `tr('हिंदी', 'English')` (see `lib/core/i18n.dart`).
- To add a new label, write it the same way. To change a translation, edit its `tr(...)` call.
