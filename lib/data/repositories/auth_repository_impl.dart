import 'dart:convert';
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

      int expiresAtMs = DateTime.now().add(Duration(seconds: responseDto.expiresIn)).millisecondsSinceEpoch;
      try {
        final parts = responseDto.accessToken.split('.');
        if (parts.length == 3) {
          final payload = parts[1];
          final normalized = base64Url.normalize(payload);
          final resp = utf8.decode(base64Url.decode(normalized));
          final payloadMap = jsonDecode(resp);
          if (payloadMap['exp'] != null) {
            expiresAtMs = int.parse(payloadMap['exp'].toString()) * 1000;
          }
        }
      } catch (e) {
        print('Error parsing JWT for exp: $e');
      }

      // Fallback if expiresIn is 0 and exp is not found or parsing failed
      if (expiresAtMs <= DateTime.now().millisecondsSinceEpoch) {
        expiresAtMs = DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch;
      }

      await sharedPrefsService.saveAuthToken(
        responseDto.accessToken,
        expiresAtMs,
      );
      
      return responseDto.toEntity();
    } catch (e) {
      if (e is Failure) rethrow;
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

  @override
  Future<UserEntity?> getCurrentUser() async {
    final token = sharedPrefsService.getToken();
    if (token == null) return null;
    
    try {
      final parts = token.split('.');
      if (parts.length == 3) {
        final payload = parts[1];
        final normalized = base64Url.normalize(payload);
        final resp = utf8.decode(base64Url.decode(normalized));
        final payloadMap = jsonDecode(resp);
        final name = payloadMap['fullname'] ?? payloadMap['username'] ?? 'Unknown User';
        final username = payloadMap['username'] ?? '';
        final id = payloadMap['employee_id'] ?? payloadMap['sub'] ?? '';
        return UserEntity(
          id: id,
          name: name,
          username: username,
          token: token,
        );
      }
    } catch (e) {
      print('Error parsing JWT for user: $e');
    }
    // Return fallback user instead of null if token exists
    return UserEntity(
      id: 'Unknown',
      name: 'Unknown User',
      username: '',
      token: token,
    );
  }
}
