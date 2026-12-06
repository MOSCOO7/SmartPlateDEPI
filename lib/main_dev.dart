import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/smart_plate_app.dart';
import 'logic/providers.dart';
import 'logic/repositories/fake_repositories.dart';

void main() {
  if (!kDebugMode) {
    throw StateError('Development entry point requires debug mode.');
  }

  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ProviderScope(
      overrides: [
        useFakeRepositoriesProvider.overrideWithValue(true),
        profileRepositoryProvider.overrideWith((ref) {
          final repository = FakeProfileRepository();
          ref.onDispose(repository.dispose);
          return repository;
        }),
      ],
      child: const SmartPlateApp(showSplashInitially: false),
    ),
  );
}
