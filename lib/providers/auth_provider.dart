// providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:workin/data/models/user_model.dart';
import 'package:workin/data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    _currentUser = await _authRepository.getCurrentUser();
    notifyListeners();
  }

  void _setState({bool loading = false, String? error}) {
    _isLoading = loading;
    _errorMessage = error;
    notifyListeners();
  }

  Future<bool> register(UserModel user) async {
    _setState(loading: true);
    try {
      _currentUser = await _authRepository.register(user);
      _setState(loading: false);
      return true;
    } catch (e) {
      _setState(
          loading: false,
          error: e.toString().replaceAll("Exception: ", ""));
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _setState(loading: true);
    try {
      _currentUser = await _authRepository.login(email, password);
      if (_currentUser == null) {
        throw Exception("Invalid email or password.");
      }
      _setState(loading: false);
      return true;
    } catch (e) {
      _setState(
          loading: false,
          error: e.toString().replaceAll("Exception: ", ""));
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _currentUser = null;
    notifyListeners();
  }
}
