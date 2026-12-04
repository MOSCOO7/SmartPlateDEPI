import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_service.dart';
import 'repository_providers.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(FirebaseAuth.instance, ref.watch(firestoreProvider)),
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authServiceProvider).authStateChanges(),
);

final currentUserIdProvider = Provider<AsyncValue<String?>>((ref) {
  if (ref.watch(useFakeRepositoriesProvider)) {
    return const AsyncData('demo_user');
  }

  return ref.watch(authStateProvider).whenData((user) => user?.uid);
});
