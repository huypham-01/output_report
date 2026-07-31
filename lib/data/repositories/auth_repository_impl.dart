import '../../core/errors/failures.dart';
import '../../core/storage/shared_prefs_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final SharedPrefsService sharedPrefsService;

  AuthRepositoryImpl(this.remoteDatasource, this.sharedPrefsService);

  @override
  Future<UserEntity> login(String username, String password, String otp) async {
    try {
      final responseDto = await remoteDatasource.login(username, password, otp);
      if (!responseDto.status) {
        throw ServerFailure(responseDto.message ?? 'Login failed: invalid credentials');
      }

      await sharedPrefsService.saveAuthToken(
        responseDto.accessToken,
        responseDto.expiresIn,
      );
      
      return responseDto.toEntity();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<bool> checkAuthStatus() async {
    return sharedPrefsService.isTokenValid();
  }

  @override
  Future<void> logout() async {
    await sharedPrefsService.clearAuth();
  }
}
