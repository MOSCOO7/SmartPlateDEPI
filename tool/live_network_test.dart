import 'package:flutter_test/flutter_test.dart';

import 'network_smoke_test.dart' as smoke;

import 'dart:io';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Live food API smoke test', () async {
    HttpOverridesReset();
    await smoke.main();
  });
}

void HttpOverridesReset() {
  HttpOverrides.global = null;
}
