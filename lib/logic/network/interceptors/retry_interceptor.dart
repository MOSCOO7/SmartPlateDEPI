import 'dart:async';

import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this._dio,
    this.maxRetries = 3,
    this.initialDelay = const Duration(milliseconds: 500),
  });

  final Dio _dio;
  final int maxRetries;
  final Duration initialDelay;

  static const retryCountKey = 'retry_count';
  static const allowRetryKey = 'allow_retry';

  bool _isSafeRequest(RequestOptions options) {
    final method = options.method.toUpperCase();

    return method == 'GET' ||
        method == 'HEAD' ||
        options.extra[allowRetryKey] == true;
  }

  bool _isRetryable(DioException error) {
    if (error.type == DioExceptionType.cancel) {
      return false;
    }

    if (!_isSafeRequest(error.requestOptions)) {
      return false;
    }

    final statusCode = error.response?.statusCode;

    if (statusCode != null) {
      return statusCode >= 500 && statusCode <= 599;
    }

    return {
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    }.contains(error.type);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;

    final retryCount = request.extra[retryCountKey] as int? ?? 0;

    if (!_isRetryable(err) || retryCount >= maxRetries) {
      return handler.next(err);
    }

    final cancelToken = request.cancelToken;

    if (cancelToken?.isCancelled == true) {
      return handler.next(cancelToken!.cancelError!);
    }

    final nextRetry = retryCount + 1;

    final delay = Duration(
      milliseconds: initialDelay.inMilliseconds * (1 << (nextRetry - 1)),
    );

    request.extra[retryCountKey] = nextRetry;

    if (cancelToken != null) {
      await Future.any<void>([
        Future<void>.delayed(delay),
        cancelToken.whenCancel.then<void>((_) {}),
      ]);
    } else {
      await Future<void>.delayed(delay);
    }

    if (cancelToken?.isCancelled == true) {
      return handler.next(cancelToken!.cancelError!);
    }

    try {
      final response = await _dio.fetch<dynamic>(request);

      handler.resolve(response);
    } on DioException catch (error) {
      handler.next(error);
    }
  }
}
