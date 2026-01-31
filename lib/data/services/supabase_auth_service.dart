import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wolf/domain/entities/user.dart' as app_user;

/// Supabase Authentication Service
/// Handles all authentication operations with Supabase backend
class SupabaseAuthService {
  final SupabaseClient _client;

  SupabaseAuthService(this._client);

  /// Get current authenticated user
  User? get currentUser => _client.auth.currentUser;

  /// Get current session
  Session? get currentSession => _client.auth.currentSession;

  /// Check if user is signed in
  bool get isSignedIn => currentUser != null;

  /// Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'name': name}, // This will be used in the trigger
      );

      if (response.user != null) {
        // User profile is automatically created by database trigger
        print('User signed up successfully: ${response.user!.id}');
      }

      return response;
    } catch (e) {
      print('Sign up error: $e');
      rethrow;
    }
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('Attempting sign in for: $email');
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      print('Sign in successful: ${response.user?.email}');
      return response;
    } catch (e) {
      print('Sign in error details: $e');
      if (e is AuthException) {
        print('Auth error message: ${e.message}');
        print('Auth error status: ${e.statusCode}');
      }
      rethrow;
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    try {
      final response = await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'com.wolf.tradetracker://login-callback',
      );

      return response;
    } catch (e) {
      print('Google sign in error: $e');
      rethrow;
    }
  }

  /// Sign in with Apple
  Future<bool> signInWithApple() async {
    try {
      final response = await _client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: 'com.wolf.tradetracker://login-callback',
      );

      return response;
    } catch (e) {
      print('Apple sign in error: $e');
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      print('Sign out error: $e');
      rethrow;
    }
  }

  /// Send password reset email
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'com.wolf.tradetracker://reset-password',
      );
    } catch (e) {
      print('Password reset error: $e');
      rethrow;
    }
  }

  /// Update user password
  Future<UserResponse> updatePassword(String newPassword) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      return response;
    } catch (e) {
      print('Update password error: $e');
      rethrow;
    }
  }

  /// Get user profile from database
  Future<app_user.User?> getUserProfile() async {
    try {
      if (currentUser == null) return null;

      final response = await _client
          .from('users')
          .select()
          .eq('id', currentUser!.id)
          .single();

      return app_user.User(
        id: response['id'],
        name: response['name'] ?? 'Trader',
        email: response['email'],
        tagline: response['tagline'],
        joinDate: DateTime.parse(response['created_at']),
        avatarUrl: response['avatar_url'],
      );
    } catch (e) {
      print('Get user profile error: $e');
      return null;
    }
  }

  /// Update user profile
  Future<void> updateUserProfile({
    String? name,
    String? tagline,
    String? avatarUrl,
  }) async {
    try {
      if (currentUser == null) throw Exception('No user signed in');

      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (name != null) updates['name'] = name;
      if (tagline != null) updates['tagline'] = tagline;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      await _client
          .from('users')
          .update(updates)
          .eq('id', currentUser!.id);
    } catch (e) {
      print('Update user profile error: $e');
      rethrow;
    }
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Verify email OTP
  Future<AuthResponse> verifyOTP({
    required String email,
    required String token,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.email,
      );

      return response;
    } catch (e) {
      print('OTP verification error: $e');
      rethrow;
    }
  }

  /// Resend verification email
  Future<void> resendVerificationEmail() async {
    try {
      if (currentUser == null || currentUser!.email == null) {
        throw Exception('No user email available');
      }

      await _client.auth.resend(
        type: OtpType.signup,
        email: currentUser!.email!,
      );
    } catch (e) {
      print('Resend verification error: $e');
      rethrow;
    }
  }
}
