import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'app/smart_plate_app.dart' as integrated;
import 'logic/providers.dart';
import 'ui/home_screen.dart';
import 'ui/login_screen.dart';

Future<void> main() async {
  // Needed before calling any plugin code (like Firebase) in main().
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to our Firebase project (smartplate-1dfa5).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ProviderScope is required for Riverpod to work.
  runApp(
    ProviderScope(
      overrides: [
        // Foods missing from our database are looked up with AI + USDA.
        externalFoodSearchProvider.overrideWith(
          (ref) => ref.watch(foodLookupServiceProvider)?.search,
        ),
      ],
      child: const integrated.SmartPlateApp(),
    ),
  );
}

class SmartPlateApp extends StatelessWidget {
  const SmartPlateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartPlate',
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const AuthGate(),
    );
  }
}

/// Shows the login screen when signed out and the home screen when signed in.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return auth.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (user) => user == null ? const LoginScreen() : const HomeScreen(),
    );
  }
}
