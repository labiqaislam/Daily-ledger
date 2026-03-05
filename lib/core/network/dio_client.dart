// lib/core/network/dio_client.dart

import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      _buildLogInterceptor(),
      _buildErrorInterceptor(),
    ]);
  }

  Dio get dio => _dio;

  LogInterceptor _buildLogInterceptor() {
    return LogInterceptor(
      request: true,
      requestBody: true,
      requestHeader: false,
      responseBody: true,
      responseHeader: false,
      error: true,
    );
  }

  InterceptorsWrapper _buildErrorInterceptor() {
    return InterceptorsWrapper(
      onError: (DioException e, ErrorInterceptorHandler handler) {
        switch (e.type) {
          case DioExceptionType.connectionTimeout:
          case DioExceptionType.receiveTimeout:
          case DioExceptionType.sendTimeout:
            throw NetworkException(
              message: 'Connection timed out. Please check your internet.',
            );
          case DioExceptionType.connectionError:
            throw NetworkException(
              message: 'No internet connection available.',
            );
          case DioExceptionType.badResponse:
            final statusCode = e.response?.statusCode;
            final message = e.response?.data['message'] ?? 'Server error occurred';
            throw ServerException(
              message: 'Server error ($statusCode): $message',
            );
          default:
            throw ServerException(message: e.message ?? 'Unknown error occurred');
        }
      },
    );
  }
}
