// lib/features/news/domain/usecases/bookmark_article.dart

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/article.dart';
import '../repositories/news_repository.dart';

class BookmarkArticle {
  final NewsRepository repository;

  BookmarkArticle(this.repository);

  Future<Either<Failure, bool>> call(Article article) {
    return repository.bookmarkArticle(article);
  }
}

class RemoveBookmark {
  final NewsRepository repository;

  RemoveBookmark(this.repository);

  Future<Either<Failure, bool>> call(String articleId) {
    return repository.removeBookmark(articleId);
  }
}

class GetBookmarkedArticles {
  final NewsRepository repository;

  GetBookmarkedArticles(this.repository);

  Future<Either<Failure, List<Article>>> call() {
    return repository.getBookmarkedArticles();
  }
}

class SearchArticles {
  final NewsRepository repository;

  SearchArticles(this.repository);

  Future<Either<Failure, List<Article>>> call(String query) {
    return repository.searchArticles(query);
  }
}
