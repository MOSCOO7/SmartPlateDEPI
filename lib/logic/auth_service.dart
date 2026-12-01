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

  Future<void> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      // On Android the client ID is read from google-services.json.
      await google.initialize();
      _googleReady = true;
    }

    // Shows the Google account picker.
    final account = await google.authenticate();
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
    return _db.collection('users').doc(user.uid).set({
      'displayName': user.displayName,
      'email': user.email,
      'photoUrl': user.photoURL,
      'updatedAt': FieldValue.serverTimestamp(),
      if (user.metadata.creationTime != null)
        'createdAt': Timestamp.fromDate(user.metadata.creationTime!),
    }, SetOptions(merge: true));
  }

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }
}
