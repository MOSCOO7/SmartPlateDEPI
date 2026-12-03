import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class SafeLoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('[HTTP] --> ${options.method} ${options.uri.host}');

      if (options.headers.isNotEmpty) {
        debugPrint('[HTTP] Headers: ***MASKED***');
      }

      if (options.uri.hasQuery) {
        debugPrint('[HTTP] Query parameters: ***MASKED***');
      }
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[HTTP] <-- ${response.statusCode} '
        '${response.requestOptions.uri.host}',
      );
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('[HTTP] ERROR ${err.response?.statusCode ?? err.type}');
    }

    handler.next(err);
  }
}
