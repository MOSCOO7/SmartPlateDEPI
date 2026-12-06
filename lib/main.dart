import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'app/smart_plate_app.dart';
import 'logic/providers.dart';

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
      child: const SmartPlateApp(),
    ),
  );
}
