import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeResponseHandler = Future<ResponseBody> Function(
  RequestOptions options,
);

class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.onRequest);

  final FakeResponseHandler onRequest;

  final List<RequestOptions> requests = [];

  int get requestCount => requests.length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(
      options.copyWith(
        headers: Map<String, dynamic>.from(options.headers),
        extra: Map<String, dynamic>.from(options.extra),
        queryParameters: Map<String, dynamic>.from(options.queryParameters),
      ),
    );

    return onRequest(options);
  }

  static ResponseBody jsonResponse(Object? data, {int statusCode = 200}) {
    return ResponseBody.fromString(
      jsonEncode(data),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
