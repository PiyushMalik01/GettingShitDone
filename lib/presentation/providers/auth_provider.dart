import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wolf/domain/entities/user.dart' as app_user;
import 'package:wolf/data/services/supabase_auth_service.dart';
import 'package:wolf/presentation/providers/supabase_providers.dart';
import 'package:wolf/presentation/providers/database_providers.dart';
import 'package:wolf/data/repositories/hybrid_trades_repository.dart';

/// Authentication state
class AuthState {
  final app_user.User? user;
  final bool isLoading;

  const AuthState({
    this.user,
    this.isLoading = false,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({app_user.User? user, bool? isLoading}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Authentication provider
class AuthNotifier extends StateNotifier<AuthState> {
  final SupabaseAuthService _authService;
  final Ref _ref;

  AuthNotifier(this._authService, this._ref) : super(const AuthState()) {
    _init();
  }

  Future<void> _init() async {
    // Check if user is already signed in
    if (_authService.isSignedIn) {
      await _loadUser();
      // Schedule sync for after initialization to avoid circular dependency
      Future.microtask(() => _syncTradesAfterSignIn());
    }

    // Listen to auth state changes
    _authService.authStateChanges.listen((authState) {
      if (authState.event == AuthChangeEvent.signedIn) {
        _loadUser();
        Future.microtask(() => _syncTradesAfterSignIn());
      } else if (authState.event == AuthChangeEvent.signedOut) {
        state = const AuthState();
      }
    });
  }

  Future<void> _loadUser() async {
    try {
      final user = await _authService.getUserProfile();
      if (user != null) {
        state = AuthState(user: user);
      }
    } catch (e) {
      print('Load user error: $e');
    }
  }

  /// Sync all local trades to cloud after sign in
  Future<void> _syncTradesAfterSignIn() async {
    try {
      print('Starting automatic trade sync...');
      final repository = _ref.read(tradeRepositoryProvider);
      
      if (repository is HybridTradesRepository) {
        await repository.syncAllTrades();
        print('Trade sync completed successfully');
      }
    } catch (e) {
      print('Trade sync error: $e');
      // Don't throw - let user continue even if sync fails
    }
  }

  Future<bool> signUp(String name, String email, String password) async {
    state = state.copyWith(isLoading: true);

    try {
      final response = await _authService.signUp(
        email: email,
        password: password,
        name: name,
      );

      if (response.user != null) {
        await _loadUser();
        return true;
      }

      state = state.copyWith(isLoading: false);
      return false;
    } catch (e) {
      print('Sign up error: $e');
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  Future<bool> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true);

    try {
      final response = await _authService.signIn(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _loadUser();
        return true;
      }

      state = state.copyWith(isLoading: false);
      return false;
    } catch (e) {
      print('Sign in error in provider: $e');
      if (e is AuthException) {
        print('Auth exception message: ${e.message}');
      }
      state = state.copyWith(isLoading: false);
      rethrow; // Re-throw to show actual error in UI
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      state = const AuthState();
    } catch (e) {
      print('Sign out error: $e');
    }
  }

  Future<void> updateProfile({String? name, String? tagline}) async {
    if (state.user == null) return;

    try {
      await _authService.updateUserProfile(
        name: name,
        tagline: tagline,
      );

      // Reload user to get updated data
      await _loadUser();
    } catch (e) {
      print('Update profile error: $e');
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
    } catch (e) {
      print('Reset password error: $e');
      rethrow;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(supabaseAuthServiceProvider);
  return AuthNotifier(authService, ref);
});
