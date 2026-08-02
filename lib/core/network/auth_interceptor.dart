import 'package:dio/dio.dart';
import '../storage/shared_prefs_service.dart';

/// Interceptor tự động gắn Bearer token vào header Authorization
/// cho mọi request thực hiện qua [ApiClient].
/// Token được đọc từ [SharedPrefsService] trước mỗi request.
class AuthInterceptor extends Interceptor {
  final SharedPrefsService _sharedPrefsService;

  AuthInterceptor(this._sharedPrefsService);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final token = _sharedPrefsService.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }
}
