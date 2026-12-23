import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class AuthStorageService extends GetxService {
  late final SharedPreferences _prefs;

  static const String _keyUsers = 'tp_auth_users_v1';
  static const String _keySessionEmail = 'tp_auth_session_email_v1';

  static const String demoEmail = 'demo@tradepulse.app';
  static const String demoPassword = 'Trade@123';

  Future<AuthStorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _ensureDemoAccount();
    return this;
  }

  Future<void> _ensureDemoAccount() async {
    final users = _readAllUsers();
    final hasDemo = users.any((u) => u.email.toLowerCase() == demoEmail);
    if (!hasDemo) {
      users.add(
        UserModel(
          name: 'Aarav Mehta',
          email: demoEmail,
          password: demoPassword,
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      await _writeAllUsers(users);
    }
  }

  List<UserModel> _readAllUsers() {
    final raw = _prefs.getString(_keyUsers);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(UserModel.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeAllUsers(List<UserModel> users) async {
    await _prefs.setString(
      _keyUsers,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
  }

  UserModel? readActiveSession() {
    final email = _prefs.getString(_keySessionEmail);
    if (email == null || email.isEmpty) return null;
    final normalized = email.trim().toLowerCase();
    for (final user in _readAllUsers()) {
      if (user.email.toLowerCase() == normalized) return user;
    }
    return null;
  }

  Future<UserModel?> authenticate(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    for (final user in _readAllUsers()) {
      if (user.email.toLowerCase() == normalized && user.password == password) {
        await _prefs.setString(_keySessionEmail, user.email.toLowerCase());
        return user;
      }
    }
    return null;
  }

  Future<({UserModel? user, String? error})> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = _readAllUsers();
    if (users.any((u) => u.email.toLowerCase() == normalized)) {
      return (user: null, error: 'An account with this email already exists.');
    }

    final newUser = UserModel(
      name: name.trim(),
      email: normalized,
      password: password,
      createdAt: DateTime.now(),
    );
    users.add(newUser);
    await _writeAllUsers(users);
    await _prefs.setString(_keySessionEmail, newUser.email);
    return (user: newUser, error: null);
  }

  Future<void> clearSession() async {
    await _prefs.remove(_keySessionEmail);
  }
}
