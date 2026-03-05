// lib/features/news/domain/usecases/get_cached_news.dart

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/article.dart';
import '../repositories/news_repository.dart';

class GetCachedNews {
  final NewsRepository repository;

  GetCachedNews(this.repository);

  Future<Either<Failure, List<Article>>> call() {
    return repository.getCachedArticles();
  }
}
