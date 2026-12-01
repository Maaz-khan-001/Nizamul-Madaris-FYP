class ApiResponse<T> {
  const ApiResponse._({
    required this.success,
    this.data,
    this.error,
    this.message,
    this.meta,
    required this.timestamp,
  });

  final bool success;
  final T? data;
  final ApiError? error;
  final String? message;
  final PaginationMeta? meta;
  final String timestamp;

  factory ApiResponse.localSuccess(T data, {String? message}) => ApiResponse._(
    success: true,
    data: data,
    message: message,
    timestamp: DateTime.now().toUtc().toIso8601String(),
  );

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object?)? fromData,
  ) {
    final success = json['success'] as bool? ?? false;
    final rawData = json['data'];
    final rawError = json['error'];

    return ApiResponse._(
      success: success,
      data: (success && rawData != null && fromData != null)
          ? fromData(rawData)
          : null,
      error: rawError != null
          ? ApiError.fromJson(rawError as Map<String, dynamic>)
          : null,
      message: json['message'] as String?,
      meta: json['meta'] != null
          ? PaginationMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
      timestamp: json['timestamp'] as String? ?? '',
    );
  }
}

class ApiError {
  const ApiError({required this.code, required this.message});

  final String code;
  final String message;

  factory ApiError.fromJson(Map<String, dynamic> json) => ApiError(
    code: json['code'] as String? ?? 'UNKNOWN',
    message: json['message'] as String? ?? 'An error occurred',
  );
}

class PaginationMeta {
  const PaginationMeta({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int perPage;
  final int total;
  final int totalPages;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) => PaginationMeta(
    page: json['page'] as int? ?? 1,
    perPage: json['per_page'] as int? ?? 20,
    total: json['total'] as int? ?? 0,
    totalPages: json['total_pages'] as int? ?? 0,
  );
}

class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;
  bool get isRateLimited => statusCode == 429;
  bool get isForbidden => statusCode == 403;

  bool get isTransportFailure {
    return false;
  }

  bool get isServiceUnavailable {
    final status = statusCode;
    return status == 408 || (status != null && status >= 500 && status <= 599);
  }

  @override
  String toString() => 'ApiException[$code]: $message';
}
