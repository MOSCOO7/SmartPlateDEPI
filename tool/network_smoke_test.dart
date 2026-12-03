import 'dart:io';

import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/logic/network/services/usda_service.dart';
import 'package:smartplate/logic/network/services/open_food_facts_service.dart';

Future<bool> runCheck(String name, Future<void> Function() action) async {
  stdout.writeln('\n--- $name ---');

  final stopwatch = Stopwatch()..start();

  try {
    await action();

    stdout.writeln('PASS: $name');
    stdout.writeln('Duration: ${stopwatch.elapsedMilliseconds} ms');

    return true;
  } on ApiException catch (error) {
    stdout.writeln('FAIL: $name');
    stdout.writeln('Error type: ${error.type.name}');
    stdout.writeln('Status code: ${error.statusCode}');
    stdout.writeln('Message: ${error.message}');

    return false;
  } catch (_) {
    stdout.writeln('FAIL: $name');
    stdout.writeln('An unexpected error occurred.');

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

  const totalChecks = 2;
  int passed = 0;

  stdout.writeln('====================================');
  stdout.writeln('SmartPlate - Live Network Smoke Test');
  stdout.writeln('====================================');

  try {
    if (await runCheck('USDA Food Search', () async {
      final results = await usda.searchFoods('Apple', pageSize: 3);

      if (results.isEmpty) {
        throw StateError('No food results returned');
      }

      stdout.writeln('Results received: ${results.length}');

      for (final food in results) {
        stdout.writeln('Food: ${food['description']}');
        stdout.writeln('FDC ID: ${food['fdcId']}');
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

      stdout.writeln('Results received: ${results.length}');

      for (final product in results) {
        stdout.writeln('Product: ${product['product_name']}');
        stdout.writeln('Brand: ${product['brands']}');
      }
    })) {
      passed++;
    }
  } finally {
    client.close();
  }

  stdout.writeln('\n====================================');
  stdout.writeln('Live tests passed: $passed/$totalChecks');
  stdout.writeln('====================================');

  if (passed != totalChecks) {
    throw StateError(
      'Live network smoke test failed: '
      '$passed/$totalChecks checks passed.',
    );
  }
}
