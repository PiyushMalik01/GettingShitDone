import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Future<User> signIn(String email, String password);
  Future<void> signOut();
  Future<bool> isAuthenticated();
  Stream<User?> get authStateChanges;
}
