import 'package:dio/dio.dart';
import '../models/login_response_dto.dart';

abstract class AuthRemoteDatasource {
  Future<LoginResponseDto> login(String username, String password, String otp);
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final Dio dio;

  AuthRemoteDatasourceImpl(this.dio);

  @override
  Future<LoginResponseDto> login(String username, String password, String otp) async {
    try {
      final response = await dio.post(
        '', // Use base URL configured in Dio
        queryParameters: {
          'c': 'Auth',
          'm': 'login',
        },
        data: {
          'username': username,
          'password': password,
          'otp': otp,
        },
      );
      
      return LoginResponseDto.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        if (e.response?.data is Map<String, dynamic>) {
          return LoginResponseDto.fromJson(e.response!.data);
        }
      }
      throw Exception('Failed to login: ${e.message}');
    } catch (e) {
      throw Exception('Failed to login: $e');
    }
  }
}
