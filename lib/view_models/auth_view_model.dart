import 'package:flutter/material.dart';
import 'package:food_hygiene_app/data/models/user_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';

class AuthViewModel with ChangeNotifier {
  final AuthRepository _authRepository;

  AuthViewModel(this._authRepository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> register({
    required String fullName,
    required String email,
    required String username,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final user = UserModel(
        fullName: fullName,
        email: email,
        username: username,
        password: password,
        createdAt: DateTime.now(),
      );

      await _authRepository.register(user);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      return await _authRepository.login(email, password);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    notifyListeners();
  }

  Future<bool> isLoggedIn() async => await _authRepository.isLoggedIn();

  Future<UserModel?> getCurrentUser() async => await _authRepository.getCurrentUser();

  void clearError() {
    _error = null;
    notifyListeners();
  }
}