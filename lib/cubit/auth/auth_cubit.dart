import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/user_model.dart';
import '../../services/auth_repository.dart';

// ============================================================
// AUTH CUBIT
// Manages authentication state: login, register, logout
// ============================================================

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final _repo = AuthRepository.instance;

  /// Check stored session on app start
  Future<void> checkSession() async {
    emit(AuthLoading());
    try {
      final isLoggedIn = await _repo.isLoggedIn();
      if (isLoggedIn) {
        final user = await _repo.getCurrentUser();
        if (user != null) {
          emit(AuthAuthenticated(user));
          return;
        }
      }
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  /// Login with email + password
  Future<void> login(String email, String password,
      {bool rememberMe = false}) async {
    emit(AuthLoading());
    try {
      final user = await _repo.login(email: email, password: password);
      await _repo.saveSession(user, rememberMe: rememberMe);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// Register new account
  Future<void> register(String name, String email, String password,
      {String? phone}) async {
    emit(AuthLoading());
    try {
      final user = await _repo.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      await _repo.saveSession(user);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// Logout
  Future<void> logout() async {
    await _repo.clearSession();
    emit(AuthUnauthenticated());
  }

  /// Update profile data
  Future<void> updateProfile(UserModel updated) async {
    try {
      await _repo.updateProfile(updated);
      emit(AuthAuthenticated(updated));
    } catch (e) {
      emit(AuthError('Gagal memperbarui profil.'));
    }
  }

  /// Reset error to previous auth state
  void clearError() {
    if (state is AuthError) emit(AuthUnauthenticated());
  }
}
