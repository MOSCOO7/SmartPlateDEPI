import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'network_smoke_test.dart' as smoke;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Live food API smoke test', () async {
    final previousOverrides = HttpOverrides.current;

    HttpOverrides.global = null;

    try {
      await smoke.main();
    } finally {
      HttpOverrides.global = previousOverrides;
    }
  });
}
