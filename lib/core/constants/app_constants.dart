class AppConstants {
  AppConstants._();
  static const String baseUrl = 'https://gnews.io/api/v4';
  static const String apiKey = '5c195b66ea5388439fe9550d901a2913';
  static const String country = 'pk';
  static const int pageSize = 10;

  static const String dbName = 'offline_news.db';
  static const int dbVersion = 1;
  static const String articlesTable = 'articles';

  static const String bookmarksBox = 'bookmarks_box';
  static const String settingsBox = 'settings_box';
  static const String metadataBox = 'metadata_box';

  static const String lastSyncKey = 'last_sync_timestamp';
  static const String darkModeKey = 'dark_mode';
  static const String bookmarkedIdsKey = 'bookmarked_ids';

  static const Duration cacheDuration = Duration(hours: 1);
}
