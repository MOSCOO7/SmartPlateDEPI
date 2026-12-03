import 'package:dio/dio.dart';

import '../api_client.dart';
import '../api_exceptions.dart';

class UsdaService {
  UsdaService({required ApiClient apiClient, required this._apiKey})
    : _dio = apiClient.dio;

  final Dio _dio;
  final String _apiKey;

  static const _searchUrl = 'https://api.nal.usda.gov/fdc/v1/foods/search';

  Future<List<Map<String, dynamic>>> searchFoods(
    String query, {
    int pageSize = 10,
  }) async {
    final searchQuery = query.trim();

    if (searchQuery.isEmpty) return [];

    if (_apiKey.trim().isEmpty) {
      throw const ApiException(
        'The USDA API key has not been configured.',
        type: ApiErrorType.unauthorized,
      );
    }

    try {
      final response = await _dio.get(
        _searchUrl,
        queryParameters: {
          'query': searchQuery,
          'pageSize': pageSize.clamp(1, 50),
          'api_key': _apiKey,
        },
        options: Options(followRedirects: false),
      );

      final data = response.data;

      if (data is! Map || data['foods'] is! List) {
        throw const ApiException('USDA returned an unexpected response.');
      }

      final foods = data['foods'] as List;

      return foods
          .whereType<Map>()
          .map((food) => Map<String, dynamic>.from(food))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
