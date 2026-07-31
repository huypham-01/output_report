abstract class Failure {
  final String message;

  Failure(this.message);

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  ServerFailure([String message = 'Server Error']) : super(message);
}

class NetworkFailure extends Failure {
  NetworkFailure([String message = 'Network Error']) : super(message);
}

class UnauthorizedFailure extends Failure {
  UnauthorizedFailure([String message = 'Unauthorized']) : super(message);
}

class ValidationFailure extends Failure {
  ValidationFailure([String message = 'Validation Error']) : super(message);
}
