import 'package:dio/dio.dart';
import '../errors/exceptions.dart';

/// Wrapper cho [Dio], là điểm duy nhất để gọi HTTP trong toàn bộ ứng dụng.
/// Cấu hình sẵn base URL, timeout, và xử lý lỗi tập trung.
class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  /// GET request. Ném [NetworkException] hoặc [ServerException] khi thất bại.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (e) {
      throw NetworkException('Lỗi không xác định: $e');
    }
  }

  /// POST request.
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (e) {
      throw NetworkException('Lỗi không xác định: $e');
    }
  }

  Map<String, dynamic> _handleResponse(Response response) {
    if (response.data is Map<String, dynamic>) {
      return response.data as Map<String, dynamic>;
    }
    if (response.data is List) {
      return {'data': response.data, 'success': true};
    }
    throw ServerException('Định dạng phản hồi không hợp lệ');
  }

  AppException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException('Không thể kết nối đến máy chủ');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          return const UnauthorizedException();
        }
        final message = e.response?.data?['message']?.toString() ?? 'Lỗi máy chủ ($statusCode)';
        return ServerException(message);
      default:
        return NetworkException('Lỗi mạng: ${e.message}');
    }
  }
}
