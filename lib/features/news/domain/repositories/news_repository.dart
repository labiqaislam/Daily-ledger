// lib/features/news/domain/repositories/news_repository.dart

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/article.dart';

abstract class NewsRepository {
  Future<Either<Failure, List<Article>>> getTopHeadlines({
    int page = 1,
    int pageSize = 10,
  });

  Future<Either<Failure, List<Article>>> getCachedArticles();

  Future<Either<Failure, List<Article>>> searchArticles(String query);

  Future<Either<Failure, bool>> bookmarkArticle(Article article);

  Future<Either<Failure, bool>> removeBookmark(String articleId);

  Future<Either<Failure, List<Article>>> getBookmarkedArticles();

  Future<Either<Failure, bool>> isBookmarked(String articleId);
}
