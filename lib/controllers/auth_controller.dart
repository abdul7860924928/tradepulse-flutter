import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/user_model.dart';
import '../services/auth_storage_service.dart';
import 'portfolio_controller.dart';
import 'watchlist_controller.dart';

/// Handles login, account creation, validation, and persistent session restore.
class AuthController extends GetxController {
  AuthController({AuthStorageService? authStorage})
    : _authStorage = authStorage ?? Get.find<AuthStorageService>();

  final AuthStorageService _authStorage;

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxBool isBusy = false.obs;
  final RxString errorMessage = ''.obs;

  bool get isLoggedIn => currentUser.value != null;
  String get currentEmail => currentUser.value?.email ?? '';

  /// Restores saved session if present and hydrates user-scoped data.
  Future<void> restoreSessionAndNavigate() async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final saved = _authStorage.readActiveSession();
    if (saved != null) {
      currentUser.value = saved;
      _hydrateUserData(saved.email);
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    errorMessage.value = '';
    final normalizedEmail = email.trim();

    if (!_isValidEmail(normalizedEmail)) {
      errorMessage.value = 'Please enter a valid email address.';
      return false;
    }
    if (password.isEmpty) {
      errorMessage.value = 'Please enter your password.';
      return false;
    }

    isBusy.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 280));
    final user = await _authStorage.authenticate(normalizedEmail, password);
    isBusy.value = false;

    if (user == null) {
      errorMessage.value =
          'Invalid email or password. Try the demo account below.';
      return false;
    }

    currentUser.value = user;
    _hydrateUserData(user.email);
    Get.offAllNamed(AppRoutes.home);
    return true;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    errorMessage.value = '';
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();

    if (trimmedName.length < 2) {
      errorMessage.value =
          'Please enter your full name (at least 2 characters).';
      return false;
    }
    if (!_isValidEmail(trimmedEmail)) {
      errorMessage.value = 'Please enter a valid email address.';
      return false;
    }
    if (password.length < 6) {
      errorMessage.value = 'Password must be at least 6 characters long.';
      return false;
    }
    if (password != confirmPassword) {
      errorMessage.value = 'Passwords do not match.';
      return false;
    }

    isBusy.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final result = await _authStorage.register(
      name: trimmedName,
      email: trimmedEmail,
      password: password,
    );
    isBusy.value = false;

    if (result.user == null) {
      errorMessage.value = result.error ?? 'Could not create account.';
      return false;
    }

    currentUser.value = result.user;
    _hydrateUserData(result.user!.email);
    Get.offAllNamed(AppRoutes.home);
    return true;
  }

  Future<void> logout() async {
    await _authStorage.clearSession();
    currentUser.value = null;
    errorMessage.value = '';
    Get.offAllNamed(AppRoutes.login);
  }

  void clearError() {
    if (errorMessage.value.isNotEmpty) {
      errorMessage.value = '';
    }
  }

  void _hydrateUserData(String email) {
    if (Get.isRegistered<WatchlistController>()) {
      Get.find<WatchlistController>().loadForUser(email);
    }
    if (Get.isRegistered<PortfolioController>()) {
      Get.find<PortfolioController>().loadForUser(email);
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }
}
