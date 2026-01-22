import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SharedPreferences _prefs;
  final StreamController<User?> _authStateController = StreamController<User?>.broadcast();

  AuthRepositoryImpl(this._prefs);

  @override
  Future<User?> getCurrentUser() async {
    final userId = _prefs.getString('user_id');
    if (userId == null) return null;

    final name = _prefs.getString('user_name') ?? '';
    final email = _prefs.getString('user_email') ?? '';
    final roleStr = _prefs.getString('user_role') ?? 'staff';
    
    final role = roleStr == 'owner' ? UserRole.owner : UserRole.staff;

    return User(
      id: userId,
      name: name,
      email: email,
      role: role,
    );
  }

  @override
  Future<User> signIn(String email, String password) async {
    // Mock authentication - in a real app, this would call an API
    await Future.delayed(const Duration(seconds: 1));

    // For demo purposes: if email contains 'owner', make them an owner
    final role = email.toLowerCase().contains('owner') 
        ? UserRole.owner 
        : UserRole.staff;

    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: email.split('@').first,
      email: email,
      role: role,
    );

    await _prefs.setString('user_id', user.id);
    await _prefs.setString('user_name', user.name);
    await _prefs.setString('user_email', user.email);
    await _prefs.setString('user_role', user.role.name);

    _authStateController.add(user);

    return user;
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove('user_id');
    await _prefs.remove('user_name');
    await _prefs.remove('user_email');
    await _prefs.remove('user_role');

    _authStateController.add(null);
  }

  @override
  Future<bool> isAuthenticated() async {
    final user = await getCurrentUser();
    return user != null;
  }

  @override
  Stream<User?> get authStateChanges => _authStateController.stream;

  void dispose() {
    _authStateController.close();
  }
}
