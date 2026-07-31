import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(String username, String password, String otp);
  Future<bool> checkAuthStatus();
  Future<UserEntity?> getCurrentUser();
  Future<void> logout();
}
