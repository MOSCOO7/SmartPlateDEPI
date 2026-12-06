import 'package:integration_test/integration_test.dart';

import '../test/features/integrated_screens_test.dart' as scenarios;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  scenarios.registerDevelopmentFlow();
}
