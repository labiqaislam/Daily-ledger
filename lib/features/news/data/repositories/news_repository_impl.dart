// lib/features/news/data/repositories/news_repository_impl.dart

import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/article.dart';
import '../../domain/repositories/news_repository.dart';
import '../datasources/news_local_datasource.dart';
import '../datasources/news_remote_datasource.dart';
import '../models/article_model.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource remoteDataSource;
  final NewsLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  NewsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Article>>> getTopHeadlines({
    int page = 1,
    int pageSize = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteArticles = await remoteDataSource.getTopHeadlines(
          page: page,
          pageSize: pageSize,
        );

        // Cache only the first page
        if (page == 1) {
          await localDataSource.cacheArticles(remoteArticles);
          await localDataSource.saveLastSyncTimestamp(DateTime.now());
        }

        // Merge bookmark status
        final bookmarkedArticles = await localDataSource.getBookmarkedArticles();
        final bookmarkedIds = bookmarkedArticles.map((a) => a.id).toSet();

        return Right(
          remoteArticles.map((article) {
            return ArticleModel.fromEntity(
              article.copyWith(isBookmarked: bookmarkedIds.contains(article.id)),
            );
          }).toList(),
        );
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnexpectedFailure(message: e.toString()));
      }
    } else {
      try {
        final cachedArticles = await localDataSource.getCachedArticles();
        return Right(cachedArticles);
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      } catch (e) {
        return Left(UnexpectedFailure(message: e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, List<Article>>> getCachedArticles() async {
    try {
      final articles = await localDataSource.getCachedArticles();
      return Right(articles);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Article>>> searchArticles(String query) async {
    try {
      final articles = await localDataSource.searchCachedArticles(query);
      return Right(articles);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> bookmarkArticle(Article article) async {
    try {
      await localDataSource.bookmarkArticle(ArticleModel.fromEntity(article));
      return const Right(true);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> removeBookmark(String articleId) async {
    try {
      await localDataSource.removeBookmark(articleId);
      return const Right(true);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Article>>> getBookmarkedArticles() async {
    try {
      final articles = await localDataSource.getBookmarkedArticles();
      return Right(articles);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isBookmarked(String articleId) async {
    try {
      final result = await localDataSource.isBookmarked(articleId);
      return Right(result);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
