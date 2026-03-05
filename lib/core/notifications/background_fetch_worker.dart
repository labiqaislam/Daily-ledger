import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:workmanager/workmanager.dart';

import '../constants/app_constants.dart';

const String kFetchNewsTaskName = 'fetchNewsBackground';
const String kFetchNewsTaskTag = 'news.background.fetch';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    if (taskName == kFetchNewsTaskName) {
      await _runNewsFetch();
    }
    return true;
  });
}

// ── Core background fetch ──────────────────────────────────────────────────────

Future<void> _runNewsFetch() async {
  // 1. Init Hive in this isolate
  await Hive.initFlutter();
  final metadataBox = await Hive.openBox(AppConstants.metadataBox);

  // 2. Fetch from GNews (plain Dio — no DI)
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  late final List<dynamic> articles;
  try {
    final response = await dio.get(
      '/top-headlines',
      queryParameters: {
        'country': AppConstants.country,
        'token': AppConstants.apiKey,
        'max': 10,
        'lang': 'en',
      },
    );
    if (response.statusCode != 200) return;
    final data = response.data as Map<String, dynamic>;
    articles = data['articles'] as List<dynamic>? ?? [];
    if (articles.isEmpty) return;
  } catch (_) {
    return; // no internet or API error — silently skip
  }

  // 3. Compare with Sqflite cache
  final dbPath = await getDatabasesPath();
  final dbFile = p.join(dbPath, AppConstants.dbName);

  // If the DB doesn't exist yet (first launch before user opened app), bail
  final exists = await databaseExists(dbFile);
  if (!exists) return;

  final db = await openDatabase(dbFile);

  final existing = await db.query(
    AppConstants.articlesTable,
    columns: ['id'],
    limit: 100,
  );
  final existingIds = existing.map((r) => r['id'] as String).toSet();

  final newArticles =
      articles.where((a) {
        final id =
            a['id'] as String? ?? a['url'].toString().hashCode.abs().toString();
        return !existingIds.contains(id);
      }).toList();

  if (newArticles.isEmpty) {
    await db.close();
    return;
  }

  // 4. Insert new articles into Sqflite
  final batch = db.batch();
  final now = DateTime.now().millisecondsSinceEpoch;

  for (final article in newArticles) {
    final source = article['source'] as Map<String, dynamic>? ?? {};
    final id =
        article['id'] as String? ??
        article['url'].toString().hashCode.abs().toString();

    batch.insert(AppConstants.articlesTable, {
      'id': id,
      'title': article['title'] ?? '',
      'description': article['description'] ?? '',
      'content': article['content'] ?? '',
      'url': article['url'] ?? '',
      'image': article['image'],
      'publishedAt': article['publishedAt'] ?? '',
      'lang': article['lang'] ?? 'en',
      'sourceId': source['id'] ?? '',
      'sourceName': source['name'] ?? '',
      'sourceUrl': source['url'] ?? '',
      'cachedAt': now,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
  await batch.commit(noResult: true);
  await db.close();

  // 5. Update last sync timestamp
  await metadataBox.put(
    AppConstants.lastSyncKey,
    DateTime.now().toIso8601String(),
  );

  // 6. ★ Show notification using flutter_local_notifications
  //    Now works because DartPluginRegistrant.ensureInitialized() was called above
  await _showBackgroundNotification(
    newCount: newArticles.length,
    firstTitle:
        newArticles.first['title'] as String? ?? 'New articles available',
  );
}

// ── Notification helper (background isolate safe) ──────────────────────────────

Future<void> _showBackgroundNotification({
  required int newCount,
  required String firstTitle,
}) async {
  final plugin = FlutterLocalNotificationsPlugin();

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosInit = DarwinInitializationSettings();
  await plugin.initialize(
    const InitializationSettings(android: androidInit, iOS: iosInit),
  );

  final title = newCount == 1 ? '📰 New Article' : '📰 $newCount New Articles';

  final body =
      newCount == 1 ? firstTitle : '$newCount new articles are ready to read';

  final androidDetails = AndroidNotificationDetails(
    'news_updates',
    'News Updates',
    channelDescription: 'Notifications for new news articles',
    importance: Importance.high,
    priority: Priority.high,
    styleInformation: BigTextStyleInformation(
      body,
      contentTitle: title,
      summaryText: 'Tap to open',
    ),
    color: const Color(0xFF1A237E),
  );

  const iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  await plugin.show(
    1001,
    title,
    body,
    NotificationDetails(android: androidDetails, iOS: iosDetails),
    payload: 'new_articles',
  );
}

// ── Public API ─────────────────────────────────────────────────────────────────

class BackgroundFetchWorker {
  BackgroundFetchWorker._();

  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  static Future<void> registerPeriodicFetch({int hours = 1}) async {
    await Workmanager().cancelByUniqueName(kFetchNewsTaskName);

    final frequency =
        hours == 0 ? const Duration(minutes: 15) : Duration(hours: hours);

    await Workmanager().registerPeriodicTask(
      kFetchNewsTaskName,
      kFetchNewsTaskName,
      tag: kFetchNewsTaskTag,
      frequency: frequency,
      initialDelay: const Duration(minutes: 1),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
      existingWorkPolicy: ExistingWorkPolicy.replace,
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 15),
    );
  }

  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }
}
