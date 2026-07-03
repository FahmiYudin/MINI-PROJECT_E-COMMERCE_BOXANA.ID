import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';
import 'database_helper.dart';

// ============================================================
// AUTH REPOSITORY
// Handles all authentication-related database operations
// ============================================================

class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  final _db = DatabaseHelper.instance;

  /// Register a new user. Throws if email already exists.
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final existing = await _db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (existing.isNotEmpty) {
      throw Exception('Email sudah terdaftar. Silakan gunakan email lain.');
    }

    final user = UserModel(
      name: name,
      email: email,
      password: password,
      phone: phone,
      createdAt: DateTime.now(),
    );

    final id = await _db.insert('users', user.toMap());
    return user.copyWith(id: id);
  }

  /// Login with email and password.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final rows = await _db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (rows.isEmpty) {
      throw Exception('Email atau password salah.');
    }

    return UserModel.fromMap(rows.first);
  }

  /// Fetch user by ID.
  Future<UserModel?> getUserById(int id) async {
    final rows = await _db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  /// Update user profile.
  Future<void> updateProfile(UserModel user) async {
    await _db.update(
      'users',
      {
        'name': user.name,
        'phone': user.phone,
        'address': user.address,
        'photo_path': user.photoPath,
      },
      'id = ?',
      [user.id],
    );
  }

  /// Persist login state.
  Future<void> saveSession(UserModel user, {bool rememberMe = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsLoggedIn, true);
    await prefs.setInt(AppConstants.keyUserId, user.id!);
    await prefs.setString(AppConstants.keyUserName, user.name);
    await prefs.setString(AppConstants.keyUserEmail, user.email);
    await prefs.setBool(AppConstants.keyRememberMe, rememberMe);
  }

  /// Clear login state.
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyIsLoggedIn);
    await prefs.remove(AppConstants.keyUserId);
    await prefs.remove(AppConstants.keyUserName);
    await prefs.remove(AppConstants.keyUserEmail);
  }

  /// Check whether user is currently logged in.
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  /// Get the currently logged-in user's ID.
  Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(AppConstants.keyUserId);
  }

  /// Get the currently logged-in user model.
  Future<UserModel?> getCurrentUser() async {
    final id = await getCurrentUserId();
    if (id == null) return null;
    return getUserById(id);
  }

  /// Mark onboarding as completed.
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsFirstLaunch, false);
  }

  /// Check if this is the first launch.
  Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsFirstLaunch) ?? true;
  }
}
