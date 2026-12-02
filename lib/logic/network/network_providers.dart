import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/api_key_store.dart';
import 'api_client.dart';
import 'services/open_food_facts_service.dart';
import 'services/usda_service.dart';

final networkKeyStoreProvider = Provider<ApiKeyStore>((ref) => ApiKeyStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  final keyStore = ref.watch(networkKeyStoreProvider);

  final client = ApiClient(keyStore: keyStore);

  ref.onDispose(client.close);

  return client;
});

final openFoodFactsServiceProvider = Provider<OpenFoodFactsService>((ref) {
  return OpenFoodFactsService(apiClient: ref.watch(apiClientProvider));
});

final usdaApiKeyProvider = Provider<String>((ref) {
  return const String.fromEnvironment('USDA_API_KEY', defaultValue: 'DEMO_KEY');
});

final usdaServiceProvider = Provider<UsdaService>((ref) {
  return UsdaService(
    apiClient: ref.watch(apiClientProvider),
    apiKey: ref.watch(usdaApiKeyProvider),
  );
});
