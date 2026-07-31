import 'package:flutter/material.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/login_usecase.dart';
import '../../../domain/usecases/check_auth_usecase.dart';

class LoginProvider extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final CheckAuthUseCase checkAuthUseCase;

  LoginProvider(this.loginUseCase, this.checkAuthUseCase);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserEntity? _user;
  UserEntity? get user => _user;

  Future<bool> checkAuthStatus() async {
    _user = await checkAuthUseCase();
    notifyListeners();
    return _user != null;
  }

  Future<bool> submitLogin(String username, String password, String otp) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await loginUseCase(username, password, otp);
      _isLoading = false;
      notifyListeners();
      return true; // Login success
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false; // Login failed
    }
  }
}
