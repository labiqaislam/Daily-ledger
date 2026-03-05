# Offline News Reader

A Flutter news reader app with offline caching, bookmarks, and background notifications.

> Flutter • Riverpod • Sqflite • Hive • Dio • Workmanager

---

## Screenshots

| Home Feed | Article Detail | Bookmarks | Notifications |
| ![home](assets/screenshots/home.png) | ![detail](assets/screenshots/detail.png) | ![bookmarks](assets/screenshots/bookmarks.png) | ![notifications](assets/screenshots/notifications.png) |

---

## Features

- World news feed via GNews API
- Offline reading — articles cached locally with Sqflite
- Bookmarks — saved with Hive, persist across restarts
- Full-text search through cached articles
- Background notifications when new articles arrive
- Dark mode via system theme
- Share URLs or open articles in browser
- Infinite scroll with paginated loading
- Shimmer skeleton loading states
- Offline banner indicator

---

## Architecture

Clean Architecture with strict layer separation:

```
lib/
├── core/
│   ├── constants/          # API keys, DB names, Hive box names
│   ├── errors/             # Failures & Exceptions
│   ├── network/            # Dio client, connectivity check
│   ├── notifications/      # NotificationService, BackgroundFetchWorker
│   ├── theme/              # Material 3 light/dark theme
│   └── utils/              # Date formatting
│
├── features/news/
│   ├── data/
│   │   ├── datasources/    # Remote (Dio) + Local (Sqflite + Hive)
│   │   ├── models/         # JSON-serializable models
│   │   └── repositories/   # Repository implementation
│   │
│   ├── domain/
│   │   ├── entities/       # Article, Source (pure Dart)
│   │   ├── repositories/   # Abstract repository contract
│   │   └── usecases/       # GetNews, Bookmark, Search, etc.
│   │
│   └── presentation/
│       ├── providers/      # Riverpod state notifiers
│       ├── pages/          # Home, Detail, Bookmarks, Search, Notifications
│       └── widgets/        # NewsCard, Shimmer, OfflineBanner, etc.
│
├── injection_container.dart
└── main.dart
```

### Data Flow

```
UI → Riverpod Provider → Use Case → Repository
                                        ↓
                              Online?  → Dio (GNews API) → cache to Sqflite
                              Offline? → read from Sqflite
                                        ↓
                              Bookmarks → Hive
```

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- Android Studio or VS Code
- GNews API key — [gnews.io](https://gnews.io)

### Setup

```bash
git clone https://github.com/labiqaislam/Daily-ledger.git
cd offline-news-reader
```

Open `lib/core/constants/app_constants.dart` and add your key:

```dart
static const String apiKey = 'YOUR_API_KEY_HERE';
```

```bash
flutter pub get
flutter run
```

### Release build

```bash
flutter build apk --release
```

### Using environment variables instead

```dart
static const String apiKey = String.fromEnvironment('GNEWS_API_KEY');
```


## Tech Stack

| Category | Package | Version |
|---|---|---|
| State Management | `flutter_riverpod` | ^2.5.1 |
| HTTP Client | `dio` | ^5.4.3 |
| Local DB | `sqflite` | ^2.3.3 |
| Key-Value Store | `hive_flutter` | ^1.1.0 |
| Dependency Injection | `get_it` | ^7.7.0 |
| Background Tasks | `workmanager` | ^0.5.2 |
| Notifications | `flutter_local_notifications` | ^17.2.2 |
| Image Caching | `cached_network_image` | ^3.3.1 |
| Connectivity | `connectivity_plus` | ^6.0.3 |
| Typography | `google_fonts` | ^6.2.1 |
| Animations | `flutter_staggered_animations` | ^1.1.1 |
| Sharing | `share_plus` | ^9.0.0 |
| Browser Launch | `url_launcher` | ^6.3.0 |
| Error Handling | `dartz` | ^0.10.1 |

---

## Database Schema

### Sqflite — `articles` table

| Column | Type | Description |
|---|---|---|
| `id` | TEXT PK | GNews article ID |
| `title` | TEXT | Headline |
| `description` | TEXT | Short summary |
| `content` | TEXT | Full content |
| `url` | TEXT | Original article URL |
| `image` | TEXT | Thumbnail URL |
| `publishedAt` | TEXT | ISO 8601 timestamp |
| `lang` | TEXT | Language code |
| `sourceName` | TEXT | Publisher name |
| `sourceUrl` | TEXT | Publisher website |
| `cachedAt` | INTEGER | When it was cached (ms) |

### Hive Boxes

| Box | Purpose |
|---|---|
| `bookmarks_box` | Saved articles (key = article ID) |
| `settings_box` | User preferences (notifications on/off, interval) |
| `metadata_box` | Last sync timestamp |

---

## Background Notifications

Uses `workmanager` to run a periodic background task:

1. Fetches latest articles from GNews API
2. Compares against cached articles in Sqflite
3. Inserts new ones into the cache
4. Fires a local notification if new articles are found

**Android notes:**
- Android 13+ — runtime notification permission is requested on first launch
- Android < 13 — permission granted by default
- Xiaomi / OPPO / Huawei — users need to enable "Autostart" manually for background tasks to survive app close
- The app requests battery optimization exemption when notifications are enabled

---

## Changing News Region

Edit `lib/core/constants/app_constants.dart`:

```dart
static const String country = '';   // world
static const String country = 'us'; // USA
static const String country = 'gb'; // UK
static const String country = 'pk'; // Pakistan
static const String country = 'in'; // India
```

---

## Contributing

1. Fork the repository
2. Create your branch: `git checkout -b feature/your-feature`
3. Commit: `git commit -m 'Add some feature'`
4. Push: `git push origin feature/your-feature`
5. Open a Pull Request

---

## License

MIT License — Copyright (c) 2026 Labiqa Islam

---

## Author

[@labiqaislam](https://github.com/labiqaislam)