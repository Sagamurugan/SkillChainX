import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

// SharedPreferences provider (overridden in main.dart)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main.dart');
});

// AuthRepository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return MockAuthRepository(prefs);
});

// Auth state stream provider
final authStateProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// Auth controller to trigger login, register, logout actions
class AuthController extends AutoDisposeAsyncNotifier<UserModel?> {
  @override
  FutureOr<UserModel?> build() async {
    // Check local storage for active session on load
    final repo = ref.read(authRepositoryProvider);
    return repo.getCurrentUser();
  }

  Future<bool> login(String email, String password) async {
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);
    
    final result = await AsyncValue.guard(() => repo.signInWithEmailAndPassword(
      email: email,
      password: password,
    ));
    
    state = result;
    return !result.hasError;
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String? institutionName,
    String? companyName,
  }) async {
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);
    
    final result = await AsyncValue.guard(() => repo.signUpWithEmailAndPassword(
      email: email,
      password: password,
      name: name,
      role: role,
      institutionName: institutionName,
      companyName: companyName,
    ));
    
    state = result;
    return !result.hasError;
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);
    await AsyncValue.guard(() => repo.signOut());
    state = const AsyncValue.data(null);
  }
}

final authControllerProvider = AsyncNotifierProvider.autoDispose<AuthController, UserModel?>(() {
  return AuthController();
});
