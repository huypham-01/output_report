import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class CheckAuthUseCase {
  final AuthRepository repository;

  CheckAuthUseCase(this.repository);

  Future<UserEntity?> call() async {
    final isAuthenticated = await repository.checkAuthStatus();
    if (isAuthenticated) {
      return await repository.getCurrentUser();
    }
    return null;
  }
}
