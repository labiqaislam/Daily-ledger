# 📰 Offline News Reader

A production-ready Flutter news reader app built with Clean Architecture, offline-first design, local caching, bookmarks, and background notifications.

> Built with Flutter • Riverpod • Sqflite • Hive • Dio • Workmanager

---

## 📱 Screenshots

<!-- Add your screenshots here after running the app -->
| Home Feed | Article Detail | Bookmarks | Notifications |
| ![home](assets/screenshots/home.png) | ![detail](assets/screenshots/detail.png) | ![bookmarks](assets/screenshots/bookmarks.png) | ![notifications](assets/screenshots/notifications.png) |

---

## ✨ Features

- 🌍 **World News Feed** — Top headlines from GNews API
- 📦 **Offline Reading** — Articles cached locally via Sqflite
- 🔖 **Bookmarks** — Save articles with Hive (persists across restarts)
- 🔍 **Search** — Full-text search through cached articles
- 🔔 **Background Notifications** — Notified when new articles arrive, even when app is closed
- 🌙 **Dark Mode** — Automatic system theme support
- 🔗 **Share & Open** — Share URLs or open full articles in browser
- ♾️ **Infinite Scroll** — Paginated news loading
- 💀 **Shimmer Loading** — Skeleton loading states
- 📡 **Offline Banner** — Visual indicator when offline

---

## 🏗 Architecture

This project follows **Clean Architecture** with strict layer separation:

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
├── injection_container.dart  # GetIt dependency injection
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

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0` — [Install Flutter](https://docs.flutter.dev/get-started/install)
- Dart SDK `>=3.0.0`
- Android Studio or VS Code
- A **GNews API key** — [Get one free at gnews.io](https://gnews.io)

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/offline-news-reader.git
cd offline-news-reader
```

### 2. Add your API key

Open `lib/core/constants/app_constants.dart` and replace the placeholder:

```dart
static const String apiKey = 'YOUR_API_KEY_HERE'; // ← paste your GNews key here
```

> ⚠️ Never commit your real API key. See the [Security](#-security--api-key) section below.

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the app

```bash
flutter run
```

### 5. Build release APK

```bash
flutter build apk --release
```

---

## 🔑 Security & API Key

**Do not commit your API key to GitHub.** Follow these steps:

### Option A — `.env` file (simple)

1. Create a `.env` file in the project root:
```
GNEWS_API_KEY=your_actual_key_here
```

2. Add `.env` to `.gitignore`:
```
.env
```

3. Use `flutter_dotenv` package to read it at runtime.

### Option B — `--dart-define` (recommended)

Run with the key injected at build time — never stored in code:

```bash
# Debug
flutter run --dart-define=GNEWS_API_KEY=your_key_here

# Release APK
flutter build apk --dart-define=GNEWS_API_KEY=your_key_here
```

Then read it in `app_constants.dart`:

```dart
static const String apiKey = String.fromEnvironment('GNEWS_API_KEY');
```

### Option C — Git secret scanning

If you accidentally commit a key, rotate it immediately on [gnews.io](https://gnews.io) and then remove it from git history:

```bash
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch lib/core/constants/app_constants.dart" \
  --prune-empty --tag-name-filter cat -- --all
```

---

## 📦 Tech Stack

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

## 🗄 Database Schema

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

## 🔔 Background Notifications

The app uses `workmanager` to run a background task periodically:

1. Fetches latest articles from GNews API
2. Compares with cached articles in Sqflite
3. Inserts new ones into the cache
4. Fires a local notification if new articles are found

### Important notes for Android

- **Android 13+** — runtime notification permission is requested automatically
- **Android < 13** — permission is granted by default, no prompt needed
- **Xiaomi / OPPO / Huawei** — users must manually enable "Autostart" in device settings for background tasks to survive app close
- **Battery optimization** — the app requests exemption from battery optimization when notifications are enabled

---

## 🌍 Changing News Region

To filter news by country, edit `lib/core/constants/app_constants.dart`:

```dart
// World news (default)
static const String country = '';

// Specific country
static const String country = 'us'; // USA
static const String country = 'gb'; // UK
static const String country = 'pk'; // Pakistan
static const String country = 'in'; // India
```

---

## 🤝 Contributing

Contributions are welcome!

1. Fork the repository
2. Create your branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m 'Add some feature'`
4. Push to the branch: `git push origin feature/your-feature`
5. Open a Pull Request

---

## 📄 License

```
MIT License

Copyright (c) 2026 YOUR_NAME

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
```

---

## 👤 Author

**Your Name**
- GitHub: [@YOUR_USERNAME](https://github.com/YOUR_USERNAME)

---

*If this project helped you, please consider giving it a ⭐ on GitHub!*
