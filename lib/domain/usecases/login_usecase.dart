import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<UserEntity> call(String username, String password, String otp) async {
    if (username.isEmpty || password.isEmpty || otp.isEmpty) {
      throw Exception('Validation Error: Username, password, and OTP are required');
    }
    return await repository.login(username, password, otp);
  }
}
