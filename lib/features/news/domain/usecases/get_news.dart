// lib/features/news/domain/usecases/get_news.dart

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/article.dart';
import '../repositories/news_repository.dart';

class GetNews {
  final NewsRepository repository;

  GetNews(this.repository);

  Future<Either<Failure, List<Article>>> call({
    int page = 1,
    int pageSize = 10,
  }) {
    return repository.getTopHeadlines(page: page, pageSize: pageSize);
  }
}
