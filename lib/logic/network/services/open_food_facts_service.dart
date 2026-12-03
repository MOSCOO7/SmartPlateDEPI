import 'package:dio/dio.dart';

import '../api_client.dart';
import '../api_exceptions.dart';

class OpenFoodFactsService {
  OpenFoodFactsService({required ApiClient apiClient}) : _dio = apiClient.dio;

  final Dio _dio;

  static const _searchUrl = 'https://world.openfoodfacts.org/cgi/search.pl';

  Future<List<Map<String, dynamic>>> searchFoods(
    String query, {
    int pageSize = 10,
  }) async {
    final searchQuery = query.trim();

    if (searchQuery.isEmpty) return [];

    try {
      final response = await _dio.get(
        _searchUrl,
        queryParameters: {
          'search_terms': searchQuery,
          'search_simple': 1,
          'action': 'process',
          'json': 1,
          'page_size': pageSize.clamp(1, 50),
          'fields':
              'code,product_name,brands,nutriments,'
              'serving_size,image_url',
        },
        options: Options(headers: {'User-Agent': 'SmartPlateDEPI/1.0'}),
      );

      final data = response.data;

      if (data is! Map || data['products'] is! List) {
        throw const ApiException(
          'Open Food Facts returned an unexpected response.',
        );
      }

      final products = data['products'] as List;

      return products
          .whereType<Map>()
          .map((product) => Map<String, dynamic>.from(product))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
