/// Sealed class đại diện cho kết quả của một tác vụ.
/// Thay thế cho việc dùng try/catch ở mọi nơi.
/// - [Success]: tác vụ thành công, mang dữ liệu [T].
/// - [Failure]: tác vụ thất bại, mang thông báo lỗi.
sealed class Result<T> {
  const Result();
}

/// Kết quả thành công, mang dữ liệu kiểu [T].
final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

/// Kết quả thất bại, mang thông báo lỗi.
final class Failure<T> extends Result<T> {
  final String message;
  const Failure(this.message);
}

/// Extension tiện ích cho [Result].
extension ResultExtension<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T get data => (this as Success<T>).data;
  String get errorMessage => (this as Failure<T>).message;

  /// Thực thi [onSuccess] nếu thành công, [onFailure] nếu thất bại.
  R when<R>({
    required R Function(T data) onSuccess,
    required R Function(String message) onFailure,
  }) {
    return switch (this) {
      Success<T> s => onSuccess(s.data),
      Failure<T> f => onFailure(f.message),
    };
  }
}
