import 'package:flutter/material.dart';
import 'package:food_hygiene_app/data/models/user_model.dart';
import 'package:food_hygiene_app/data/repositories/auth_repository.dart';

class ProfileViewModel with ChangeNotifier {
  final AuthRepository _repository;

  ProfileViewModel(this._repository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  String? _successMessage;
  String? get successMessage => _successMessage;

  Future<UserModel?> getCurrentUser() async {
    return await _repository.getCurrentUser();
  }

  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String username,
    String? newPassword,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      _successMessage = null;
      notifyListeners();

      final currentUser = await _repository.getCurrentUser();
      if (currentUser == null) {
        throw Exception('User not found');
      }

      if (email != currentUser.email) {
        final emailExists = await _repository.isEmailExists(email);
        if (emailExists) {
          throw Exception('Email already in use');
        }
      }

      if (username != currentUser.username) {
        final usernameExists = await _repository.isUsernameExists(username);
        if (usernameExists) {
          throw Exception('Username already in use');
        }
      }

      final updatedUser = currentUser.copyWith(
        fullName: fullName,
        email: email,
        username: username,
        password: newPassword ?? currentUser.password,
      );

      await _repository.updateUser(updatedUser);
      
      _successMessage = 'Profile updated successfully';
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteAccount() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.deleteCurrentUser();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}