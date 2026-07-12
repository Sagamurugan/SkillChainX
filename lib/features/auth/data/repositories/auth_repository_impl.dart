import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  final SharedPreferences _prefs;
  final StreamController<UserModel?> _controller = StreamController<UserModel?>.broadcast();
  
  static const String _currentUserKey = 'scx_current_user';
  static const String _usersKey = 'scx_registered_users';

  MockAuthRepository(this._prefs) {
    _init();
  }

  void _init() {
    final userJson = _prefs.getString(_currentUserKey);
    if (userJson != null) {
      try {
        final user = UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        _controller.add(user);
      } catch (_) {
        _controller.add(null);
      }
    } else {
      _controller.add(null);
    }
  }

  Map<String, UserModel> _loadUsers() {
    final usersJson = _prefs.getString(_usersKey);
    if (usersJson == null) {
      // Seed some default users for testing
      final seedUsers = {
        'student@skillchainx.com': UserModel(
          uid: 'std_01',
          email: 'student@skillchainx.com',
          name: 'Alex Rivera',
          role: UserRole.student,
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
        ),
        'admin@skillchainx.com': UserModel(
          uid: 'adm_01',
          email: 'admin@skillchainx.com',
          name: 'Dr. Sarah Jenkins',
          role: UserRole.institutionAdmin,
          institutionName: 'State Tech University',
          createdAt: DateTime.now().subtract(const Duration(days: 45)),
        ),
        'recruiter@skillchainx.com': UserModel(
          uid: 'rec_01',
          email: 'recruiter@skillchainx.com',
          name: 'Marcus Vance',
          role: UserRole.recruiter,
          companyName: 'Stripe',
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
        ),
        'super@skillchainx.com': UserModel(
          uid: 'sup_01',
          email: 'super@skillchainx.com',
          name: 'Super Admin',
          role: UserRole.superAdmin,
          createdAt: DateTime.now().subtract(const Duration(days: 90)),
        ),
      };
      _saveUsers(seedUsers);
      return seedUsers;
    }
    
    try {
      final decoded = jsonDecode(usersJson) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(
        key,
        UserModel.fromJson(value as Map<String, dynamic>),
      ));
    } catch (_) {
      return {};
    }
  }

  void _saveUsers(Map<String, UserModel> users) {
    final encoded = users.map((key, value) => MapEntry(key, value.toJson()));
    _prefs.setString(_usersKey, jsonEncode(encoded));
  }

  @override
  Stream<UserModel?> get authStateChanges => _controller.stream;

  @override
  Future<UserModel?> getCurrentUser() async {
    final userJson = _prefs.getString(_currentUserKey);
    if (userJson == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    // Add artificial network delay for premium loader experience
    await Future.delayed(const Duration(seconds: 1));

    final users = _loadUsers();
    final lowercaseEmail = email.trim().toLowerCase();
    
    if (users.containsKey(lowercaseEmail)) {
      // For mock authentication, any password of 6+ chars is accepted
      if (password.length >= 6) {
        final user = users[lowercaseEmail]!;
        await _prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
        _controller.add(user);
        return user;
      } else {
        throw Exception('Invalid password. Minimum 6 characters required.');
      }
    } else {
      throw Exception('User not found. Try one of the seeded emails (e.g. student@skillchainx.com).');
    }
  }

  @override
  Future<UserModel?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String? institutionName,
    String? companyName,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final users = _loadUsers();
    final lowercaseEmail = email.trim().toLowerCase();
    
    if (users.containsKey(lowercaseEmail)) {
      throw Exception('Email already in use.');
    }

    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }

    final newUser = UserModel(
      uid: 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: lowercaseEmail,
      name: name.trim(),
      role: role,
      createdAt: DateTime.now(),
      institutionName: role == UserRole.institutionAdmin ? institutionName : null,
      companyName: role == UserRole.recruiter ? companyName : null,
      isApproved: role == UserRole.student || role == UserRole.superAdmin, // admin/recruiter need approval
    );

    users[lowercaseEmail] = newUser;
    _saveUsers(users);

    // Auto log-in student/superAdmin, else keep them pending
    if (newUser.isApproved) {
      await _prefs.setString(_currentUserKey, jsonEncode(newUser.toJson()));
      _controller.add(newUser);
    }
    
    return newUser;
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_currentUserKey);
    _controller.add(null);
  }
}
