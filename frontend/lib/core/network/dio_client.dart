import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../error/failures.dart';
import '../localization/app_strings.dart';
import '../storage/token_storage.dart';

/// عميل Dio الموحد مع معترضات المصادقة، تحديث الرمز، وإعادة المحاولة للشبكات غير المستقرة
class DioClient {
  late final Dio dio;
  final TokenStorage _tokenStorage;
  VoidCallback? onSessionExpired;

  bool _isRefreshing = false;
  final List<Completer<String?>> _refreshWaiters = [];

  DioClient({
    required TokenStorage tokenStorage,
    this.onSessionExpired,
  }) : _tokenStorage = tokenStorage {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: kIsWeb ? null : const Duration(seconds: 20),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      _AuthAndRefreshInterceptor(this, _tokenStorage),
      _RetryInterceptor(dio),
      if (kDebugMode)
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          logPrint: (obj) => debugPrint('[HTTP] $obj'),
        ),
    ]);
  }

  Future<String?> refreshAccessToken() async {
    if (_isRefreshing) {
      final completer = Completer<String?>();
      _refreshWaiters.add(completer);
      return completer.future;
    }

    _isRefreshing = true;
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        _completeWaiters(null);
        await _tokenStorage.clearTokens();
        onSessionExpired?.call();
        return null;
      }

      final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
      final res = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final data = res.data['data'] as Map<String, dynamic>;
      final newAccess = data['accessToken'] as String;
      final newRefresh = data['refreshToken'] as String;
      await _tokenStorage.saveTokens(
        accessToken: newAccess,
        refreshToken: newRefresh,
      );

      _completeWaiters(newAccess);
      return newAccess;
    } catch (_) {
      _completeWaiters(null);
      await _tokenStorage.clearTokens();
      onSessionExpired?.call();
      return null;
    } finally {
      _isRefreshing = false;
    }
  }

  void _completeWaiters(String? token) {
    for (final waiter in _refreshWaiters) {
      if (!waiter.isCompleted) {
        waiter.complete(token);
      }
    }
    _refreshWaiters.clear();
  }

  static Failure mapDioError(Object error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError) {
        return const NetworkFailure();
      }

      final response = error.response;
      if (response != null) {
        final statusCode = response.statusCode;
        final data = response.data;
        String? code;
        String message = AppStrings.errUnexpected;

        if (data is Map<String, dynamic>) {
          final err = data['error'];
          if (err is Map<String, dynamic>) {
            code = err['code'] as String?;
            message = (err['message'] as String?) ?? message;
            final details = err['details'];
            if (details is List && details.isNotEmpty) {
              final first = details.first;
              if (first is Map && first['message'] is String) {
                message = first['message'] as String;
              }
            }
          }
        }

        if (code == 'SUBSCRIPTION_EXPIRED') {
          return SubscriptionExpiredFailure(message);
        }
        if (statusCode == 401) {
          return UnauthorizedFailure(message);
        }
        return ServerFailure(message, code: code, statusCode: statusCode);
      }
    }
    return const ServerFailure(AppStrings.errUnexpected);
  }
}

class _AuthAndRefreshInterceptor extends Interceptor {
  final DioClient _client;
  final TokenStorage _tokenStorage;

  _AuthAndRefreshInterceptor(this._client, this._tokenStorage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final alreadyRetried = err.requestOptions.extra['_retriedAuth'] == true;

    if (statusCode == 401 &&
        !alreadyRetried &&
        !path.contains('/auth/login') &&
        !path.contains('/auth/register') &&
        !path.contains('/auth/refresh')) {
      final newToken = await _client.refreshAccessToken();
      if (newToken != null) {
        final opts = err.requestOptions;
        opts.extra['_retriedAuth'] = true;
        opts.headers['Authorization'] = 'Bearer $newToken';
        try {
          final clonedResponse = await _client.dio.fetch(opts);
          handler.resolve(clonedResponse);
          return;
        } catch (retryErr) {
          if (retryErr is DioException) {
            handler.next(retryErr);
            return;
          }
        }
      }
    }
    handler.next(err);
  }
}

class _RetryInterceptor extends Interceptor {
  final Dio _dio;
  static const int _maxRetries = 2;

  _RetryInterceptor(this._dio);

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isGet = err.requestOptions.method.toUpperCase() == 'GET';
    final isNetworkIssue =
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError;

    final retryCount = (err.requestOptions.extra['_retryCount'] as int?) ?? 0;

    if (isGet && isNetworkIssue && retryCount < _maxRetries) {
      err.requestOptions.extra['_retryCount'] = retryCount + 1;
      await Future.delayed(Duration(milliseconds: 500 * (retryCount + 1)));
      try {
        final response = await _dio.fetch(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (e) {
        if (e is DioException) {
          handler.next(e);
          return;
        }
      }
    }
    handler.next(err);
  }
}
