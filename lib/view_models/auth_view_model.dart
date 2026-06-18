// lib/view_models/auth_view_model.dart
import 'package:flutter/material.dart';
import '../data/repositories/habit_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final HabitRepository _repository;
  bool isLoading = false;
  bool isLoginMode = true;

  AuthViewModel(this._repository);

  void toggleAuthMode() {
    isLoginMode = !isLoginMode;
    notifyListeners();
  }

  Future<bool> authenticate({
    required String mobileNumber,
    required String password,
    String? fullName,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      if (isLoginMode) {
        await _repository.signIn(mobileNumber: mobileNumber, password: password);
      } else {
        await _repository.signUp(
          mobileNumber: mobileNumber,
          password: password,
          fullName: fullName ?? 'Warrior',
        );
      }
      return true;
    } catch (e) {
      debugPrint("Authentication Error: $e");
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}