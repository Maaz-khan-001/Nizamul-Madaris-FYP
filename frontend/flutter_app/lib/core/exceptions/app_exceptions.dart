import '../network/api_response.dart';

sealed class AppException implements Exception {
  const AppException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  final String message;
  final int? statusCode;

  @override
  String toString() => '$runtimeType[$code]: $message';

  static AppException from(ApiException e) {
    throw UnimplementedError();
  }
}

final class AuthException extends AppException {
  const AuthException({required super.code, required super.message})
    : super(statusCode: 401);

  bool get isInvalidCredentials => code == 'invalid_credentials';
  bool get isAccountAwaitingApproval => code == 'account_awaiting_approval';
  bool get isAccountNotVerified => code == 'email_not_verified';
  bool get isAccountSuspended => code == 'account_suspended';
  bool get isAccountFrozen => code == 'account_frozen';
}

final class PermissionException extends AppException {
  const PermissionException({required super.code, required super.message})
    : super(statusCode: 403);

  bool get isTenantSuspended => code == 'tenant_suspended';
  bool get isOAuthAccountLinked => code == 'oauth_account_linked';
}

final class NotFoundException extends AppException {
  const NotFoundException({required super.code, required super.message})
    : super(statusCode: 404);
}

final class ConflictException extends AppException {
  const ConflictException({required super.code, required super.message})
    : super(statusCode: 409);

  bool get isDuplicateEmail =>
      code == 'duplicate_email' || code == 'DUPLICATE_EMAIL';
}

final class RateLimitException extends AppException {
  const RateLimitException()
    : super(
        code: 'rate_limit_exceeded',
        message: 'Too many requests. Please try again later.',
        statusCode: 429,
      );
}

final class NetworkException extends AppException {
  const NetworkException({
    required super.code,
    required super.message,
    super.statusCode,
  });
}

final class ServerException extends AppException {
  const ServerException({
    required super.code,
    required super.message,
    super.statusCode,
  });
}

final class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    super.code = 'VALIDATION_ERROR',
    super.statusCode,
  });
}
