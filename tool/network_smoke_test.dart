import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/logic/network/services/usda_service.dart';
import 'package:smartplate/logic/network/services/open_food_facts_service.dart';

Future<bool> runCheck(String name, Future<void> Function() action) async {
  print('\n--- $name ---');

  final stopwatch = Stopwatch()..start();

  try {
    await action();

    print('PASS: $name');
    print('Duration: ${stopwatch.elapsedMilliseconds} ms');

    return true;
  } on ApiException catch (error) {
    print('FAIL: $name');
    print('Error type: ${error.type.name}');
    print('Status code: ${error.statusCode}');
    print('Message: ${error.message}');

    return false;
  } catch (_) {
    print('FAIL: $name');
    print('An unexpected error occurred.');

    return false;
  } finally {
    stopwatch.stop();
  }
}

Future<void> main() async {
  final client = ApiClient();

  const usdaKey = String.fromEnvironment(
    'USDA_API_KEY',
    defaultValue: 'DEMO_KEY',
  );

  final usda = UsdaService(apiClient: client, apiKey: usdaKey);

  final openFoodFacts = OpenFoodFactsService(apiClient: client);

  int passed = 0;

  print('====================================');
  print('SmartPlate - Live Network Smoke Test');
  print('====================================');

  try {
    if (await runCheck('USDA Food Search', () async {
      final results = await usda.searchFoods('Apple', pageSize: 3);

      if (results.isEmpty) {
        throw StateError('No food results returned');
      }

      print('Results received: ${results.length}');

      for (final food in results) {
        print('Food: ${food['description']}');
        print('FDC ID: ${food['fdcId']}');
      }
    })) {
      passed++;
    }

    if (await runCheck('Open Food Facts Search', () async {
      final results = await openFoodFacts.searchFoods(
        'Chocolate Milk',
        pageSize: 3,
      );

      if (results.isEmpty) {
        throw StateError('No product results returned');
      }

      print('Results received: ${results.length}');

      for (final product in results) {
        print('Product: ${product['product_name']}');
        print('Brand: ${product['brands']}');
      }
    })) {
      passed++;
    }
  } finally {
    client.close();
  }

  print('\n====================================');
  print('Live tests passed: $passed/2');
  print('====================================');
}
