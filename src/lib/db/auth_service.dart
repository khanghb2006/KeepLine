import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Who is signed in, and how to sign in or out.
abstract interface class AuthService {
  String? get currentUserId;
  Stream<String?> get userIdChanges;

  /// Completes normally when the user cancels.
  Future<void> signInWithGoogle();
  Future<void> signOut();
}

/// The build lacks a value that sign-in needs.
class MissingConfigException implements Exception {}

/// Signs in to Supabase with a Google ID token.
class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._auth, {required this.webClientId});

  final GoTrueClient _auth;
  final String webClientId;

  // GoogleSignIn must be initialized exactly once.
  late final Future<void> _google = GoogleSignIn.instance.initialize(
    serverClientId: webClientId,
  );

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  Stream<String?> get userIdChanges => _auth.onAuthStateChange
      // A failed token refresh (offline) must not look like a sign-out.
      .handleError((Object error) => debugPrint('Auth: $error'))
      .map((state) => state.session?.user.id)
      .distinct();

  @override
  Future<void> signInWithGoogle() async {
    if (webClientId.isEmpty) throw MissingConfigException();
    await _google;
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled) rethrow;
      // A wrong SHA-1 is also reported as canceled, so leave a trace.
      debugPrint('Google sign-in canceled: ${error.description}');
      return;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthException('Google returned no ID token');
    }
    await _auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthException catch (error) {
      // The local session is already gone; only the server call failed.
      debugPrint('Sign-out: $error');
    }
    if (webClientId.isEmpty) return;
    // Lets the user pick another account next time.
    await _google;
    await GoogleSignIn.instance.signOut();
  }
}
