// lib/features/news/data/datasources/news_remote_datasource.dart

import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/article_model.dart';

abstract class NewsRemoteDataSource {
  Future<List<ArticleModel>> getTopHeadlines({int page = 1, int pageSize = 10});
}

class NewsRemoteDataSourceImpl implements NewsRemoteDataSource {
  final Dio dio;

  NewsRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ArticleModel>> getTopHeadlines({
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final response = await dio.get(
        '/top-headlines',
        queryParameters: {
          'country': AppConstants.country,
          'token': AppConstants.apiKey,
          'max': pageSize,
          'page': page,
          'lang': 'en',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final articlesJson = data['articles'] as List<dynamic>?;

        if (articlesJson == null || articlesJson.isEmpty) {
          return [];
        }

        return articlesJson
            .map((json) => ArticleModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to fetch news: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Network error occurred');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }
}
