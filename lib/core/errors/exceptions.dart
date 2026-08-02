/// Exceptions được ném ra tại tầng Data (Datasource).
/// Các exception này sẽ được bắt tại Repository và chuyển thành [Failure].
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Lỗi từ phía server (HTTP 4xx, 5xx hoặc API trả về success: false).
class ServerException extends AppException {
  const ServerException([String message = 'Lỗi máy chủ']) : super(message);
}

/// Lỗi kết nối mạng (timeout, không có internet...).
class NetworkException extends AppException {
  const NetworkException([String message = 'Lỗi kết nối mạng']) : super(message);
}

/// Lỗi xác thực (token hết hạn, 401 Unauthorized).
class UnauthorizedException extends AppException {
  const UnauthorizedException([String message = 'Phiên đăng nhập đã hết hạn']) : super(message);
}
