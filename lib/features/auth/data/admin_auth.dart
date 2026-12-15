import 'package:firebase_auth/firebase_auth.dart';

/// Whether an ID token's claims mark the account as an admin.
///
/// The claim is `admin: true`, set with the Firebase Admin SDK. See
/// `tool/set_admin_claim.js` and the setup steps in the PR description.
bool isAdminClaim(Map<String, dynamic>? claims) => claims?['admin'] == true;

/// Sign-in and the admin claim, in one place.
///
/// The app used to read and write Firestore with no account at all, which stops
/// working the moment the security rules ask for one. Everything that touches
/// provider data now sits behind [isAdmin].
class AdminAuth {
  AdminAuth({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  /// True when the signed-in account carries the admin claim.
  ///
  /// [forceRefresh] asks Firebase for a new token instead of the cached one, so
  /// a claim set a minute ago is seen without waiting for the token to expire.
  Future<bool> isAdmin({bool forceRefresh = false}) async {
    final User? user = _auth.currentUser;
    if (user == null) return false;
    final IdTokenResult token = await user.getIdTokenResult(forceRefresh);
    return isAdminClaim(token.claims);
  }
}
