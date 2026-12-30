import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/env_config.dart';
import '../enums/track_type.dart';
import '../storage/secure_storage.dart';
import 'api_response.dart';

Map<String, String> clientBaseHeaders() => {
  'Content-Type': 'application/json',
  if (!kIsWeb) 'User-Agent': 'NizamUlMadaris (${defaultTargetPlatform.name})',
};

class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.storage,
    this.onAuthCleared,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: clientBaseHeaders(),
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(
        storage: storage,
        dio: _dio,
        baseUrl: baseUrl,
        onAuthCleared: onAuthCleared,
      ),
      if (EnvConfig.enableLogging)
        LogInterceptor(
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          logPrint: (obj) => debugPrint(obj.toString()),
        ),
    ]);
  }

  final String baseUrl;
  final AppSecureStorage storage;
  final VoidCallback? onAuthCleared;
  late final Dio _dio;

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Object?)? fromData,
    TrackType? trackType,
    bool requireTrackType = false,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    Object? data,
    T Function(Object?)? fromData,
    TrackType? trackType,
    bool requireTrackType = false,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<T>> patch<T>(
    String path, {
    Object? data,
    T Function(Object?)? fromData,
    Map<String, String>? headers,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    Object? data,
    T Function(Object?)? fromData,
    Map<String, String>? headers,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    T Function(Object?)? fromData,
    Map<String, String>? headers,
  }) async {
    throw UnimplementedError();
  }

  Future<ApiResponse<T>> postMultipart<T>(
    String path, {
    required FormData data,
    ProgressCallback? onSendProgress,
    T Function(Object?)? fromData,
  }) async {
    throw UnimplementedError();
  }

  Future<List<int>> downloadBytes(String path) async {
    return [];
  }
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor({
    required this.storage,
    required this.dio,
    required this.baseUrl,
    this.onAuthCleared,
  });

  final AppSecureStorage storage;
  final Dio dio;
  final String baseUrl;
  final VoidCallback? onAuthCleared;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {}

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {}
}
