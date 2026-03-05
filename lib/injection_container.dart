// lib/injection_container.dart

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_info.dart';
import 'features/news/data/datasources/news_local_datasource.dart';
import 'features/news/data/datasources/news_remote_datasource.dart';
import 'features/news/data/repositories/news_repository_impl.dart';
import 'features/news/domain/repositories/news_repository.dart';
import 'features/news/domain/usecases/bookmark_article.dart';
import 'features/news/domain/usecases/get_cached_news.dart';
import 'features/news/domain/usecases/get_news.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // ─── Hive ────────────────────────────────────────────────────────────────────
  await Hive.initFlutter();

  final bookmarksBox = await Hive.openBox(AppConstants.bookmarksBox);
  final settingsBox = await Hive.openBox(AppConstants.settingsBox);
  final metadataBox = await Hive.openBox(AppConstants.metadataBox);

  sl.registerLazySingleton<Box>(() => bookmarksBox,
      instanceName: 'bookmarks');
  sl.registerLazySingleton<Box>(() => settingsBox,
      instanceName: 'settings');
  sl.registerLazySingleton<Box>(() => metadataBox,
      instanceName: 'metadata');

  // ─── External ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<DioClient>(() => DioClient());
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().dio);

  // ─── Core ────────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl<Connectivity>()),
  );

  // ─── Data Sources ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<NewsRemoteDataSource>(
    () => NewsRemoteDataSourceImpl(dio: sl<Dio>()),
  );

  sl.registerLazySingleton<NewsLocalDataSource>(
    () => NewsLocalDataSourceImpl(
      bookmarksBox: sl<Box>(instanceName: 'bookmarks'),
      settingsBox: sl<Box>(instanceName: 'settings'),
      metadataBox: sl<Box>(instanceName: 'metadata'),
    ),
  );

  // ─── Repositories ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<NewsRepository>(
    () => NewsRepositoryImpl(
      remoteDataSource: sl<NewsRemoteDataSource>(),
      localDataSource: sl<NewsLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  // ─── Use Cases ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetNews(sl<NewsRepository>()));
  sl.registerLazySingleton(() => GetCachedNews(sl<NewsRepository>()));
  sl.registerLazySingleton(() => BookmarkArticle(sl<NewsRepository>()));
  sl.registerLazySingleton(() => RemoveBookmark(sl<NewsRepository>()));
  sl.registerLazySingleton(() => GetBookmarkedArticles(sl<NewsRepository>()));
  sl.registerLazySingleton(() => SearchArticles(sl<NewsRepository>()));
}
