// lib/features/news/data/datasources/news_local_datasource.dart

import 'package:hive/hive.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/article_model.dart';
import '../models/source_model.dart';

abstract class NewsLocalDataSource {
  Future<void> cacheArticles(List<ArticleModel> articles);
  Future<List<ArticleModel>> getCachedArticles();
  Future<List<ArticleModel>> searchCachedArticles(String query);
  Future<void> bookmarkArticle(ArticleModel article);
  Future<void> removeBookmark(String articleId);
  Future<List<ArticleModel>> getBookmarkedArticles();
  Future<bool> isBookmarked(String articleId);
  Future<void> saveLastSyncTimestamp(DateTime timestamp);
  Future<DateTime?> getLastSyncTimestamp();
}

class NewsLocalDataSourceImpl implements NewsLocalDataSource {
  Database? _db;
  final Box bookmarksBox;
  final Box settingsBox;
  final Box metadataBox;

  NewsLocalDataSourceImpl({
    required this.bookmarksBox,
    required this.settingsBox,
    required this.metadataBox,
  });

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _createDb,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.articlesTable} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        content TEXT,
        url TEXT NOT NULL,
        image TEXT,
        publishedAt TEXT NOT NULL,
        lang TEXT DEFAULT 'en',
        sourceId TEXT,
        sourceName TEXT,
        sourceUrl TEXT,
        cachedAt INTEGER NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_articles_publishedAt ON ${AppConstants.articlesTable} (publishedAt DESC)',
    );

    await db.execute(
      'CREATE INDEX idx_articles_title ON ${AppConstants.articlesTable} (title)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // handle future migrations
  }

  @override
  Future<void> cacheArticles(List<ArticleModel> articles) async {
    try {
      final db = await database;
      final batch = db.batch();
      final now = DateTime.now().millisecondsSinceEpoch;

      for (final article in articles) {
        batch.insert(
          AppConstants.articlesTable,
          {...article.toMap(), 'cachedAt': now},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
    } catch (e) {
      throw CacheException(message: 'Failed to cache articles: $e');
    }
  }

  @override
  Future<List<ArticleModel>> getCachedArticles() async {
    try {
      final db = await database;
      final maps = await db.query(
        AppConstants.articlesTable,
        orderBy: 'publishedAt DESC',
        limit: 50,
      );

      final bookmarkedIds = _getBookmarkedIds();
      return maps.map((map) {
        final a = ArticleModel.fromMap(map);
        return ArticleModel(
          id: a.id,
          title: a.title,
          description: a.description,
          content: a.content,
          url: a.url,
          image: a.image,
          publishedAt: a.publishedAt,
          lang: a.lang,
          source: a.source as SourceModel,
          isBookmarked: bookmarkedIds.contains(a.id),
        );
      }).toList();
    } catch (e) {
      throw CacheException(message: 'Failed to get cached articles: $e');
    }
  }

  @override
  Future<List<ArticleModel>> searchCachedArticles(String query) async {
    try {
      final db = await database;
      final maps = await db.query(
        AppConstants.articlesTable,
        where: 'title LIKE ? OR description LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'publishedAt DESC',
        limit: 30,
      );

      final bookmarkedIds = _getBookmarkedIds();
      return maps.map((map) {
        final a = ArticleModel.fromMap(map);
        return ArticleModel(
          id: a.id,
          title: a.title,
          description: a.description,
          content: a.content,
          url: a.url,
          image: a.image,
          publishedAt: a.publishedAt,
          lang: a.lang,
          source: a.source as SourceModel,
          isBookmarked: bookmarkedIds.contains(a.id),
        );
      }).toList();
    } catch (e) {
      throw CacheException(message: 'Failed to search articles: $e');
    }
  }

  @override
  Future<void> bookmarkArticle(ArticleModel article) async {
    try {
      final articleMap = article.toMap();
      await bookmarksBox.put(article.id, articleMap);
    } catch (e) {
      throw CacheException(message: 'Failed to bookmark article: $e');
    }
  }

  @override
  Future<void> removeBookmark(String articleId) async {
    try {
      await bookmarksBox.delete(articleId);
    } catch (e) {
      throw CacheException(message: 'Failed to remove bookmark: $e');
    }
  }

  @override
  Future<List<ArticleModel>> getBookmarkedArticles() async {
    try {
      final articles = <ArticleModel>[];
      for (final key in bookmarksBox.keys) {
        final data = bookmarksBox.get(key);
        if (data != null) {
          final map = Map<String, dynamic>.from(data as Map);
          // Re-construct as ArticleModel directly, never cast copyWith result
          final base = ArticleModel.fromMap(map);
          articles.add(ArticleModel(
            id: base.id,
            title: base.title,
            description: base.description,
            content: base.content,
            url: base.url,
            image: base.image,
            publishedAt: base.publishedAt,
            lang: base.lang,
            source: base.source as SourceModel,
            isBookmarked: true,
          ));
        }
      }
      articles.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      return articles;
    } catch (e) {
      throw CacheException(message: 'Failed to get bookmarks: $e');
    }
  }

  @override
  Future<bool> isBookmarked(String articleId) async {
    return bookmarksBox.containsKey(articleId);
  }

  @override
  Future<void> saveLastSyncTimestamp(DateTime timestamp) async {
    await metadataBox.put(
      AppConstants.lastSyncKey,
      timestamp.toIso8601String(),
    );
  }

  @override
  Future<DateTime?> getLastSyncTimestamp() async {
    final value = metadataBox.get(AppConstants.lastSyncKey);
    if (value != null) {
      return DateTime.tryParse(value as String);
    }
    return null;
  }

  Set<String> _getBookmarkedIds() {
    return bookmarksBox.keys.map((k) => k.toString()).toSet();
  }
}
