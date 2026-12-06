import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Google Sign-In + Firebase Auth.
class AuthService {
  AuthService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  bool _googleReady = false;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> _initializeGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      // On Android the client ID is read from google-services.json.
      await google.initialize();
      _googleReady = true;
    }
  }

  Future<void> signInWithGoogle() async {
    await _initializeGoogle();
    // Shows the Google account picker.
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;

    // Trade the Google token for a Firebase login.
    final result = await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );

    await _saveProfileBasics(result.user!);
  }

  /// Creates/updates users/{uid} with the info Google gives us.
  /// merge: true keeps any fields the user already filled in.
  Future<void> _saveProfileBasics(User user) {
    final profile = _db.collection('users').doc(user.uid);
    return _db.runTransaction((transaction) async {
      final existing = await transaction.get(profile);
      transaction.set(profile, {
        if (existing.data()?['displayName'] == null)
          'displayName': user.displayName,
        'email': user.email,
        'photoUrl': user.photoURL,
        'updatedAt': FieldValue.serverTimestamp(),
        if (user.metadata.creationTime != null)
          'createdAt': Timestamp.fromDate(user.metadata.creationTime!),
      }, SetOptions(merge: true));
    });
  }

  Future<void> signOut() async {
    try {
      await _initializeGoogle();
      await GoogleSignIn.instance.signOut();
    } finally {
      await _auth.signOut();
    }
  }
}
