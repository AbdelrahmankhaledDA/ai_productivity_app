import 'package:dio/dio.dart';

import '../constants/app_config.dart';
import '../utils/custom_exceptions.dart';
import 'auth_interceptor.dart';

class ApiClient {
  ApiClient({
    String baseUrl = AppConfig.apiBaseUrl,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    bool enableLogging = true,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout ?? AppConfig.networkConnectTimeout,
        receiveTimeout: receiveTimeout ?? AppConfig.networkReceiveTimeout,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      AuthInterceptor(() => _authToken),
    );

    if (enableLogging) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: false,
          responseHeader: false,
        ),
      );
    }
  }

  late final Dio _dio;
  String? _authToken;

  Dio get dio => _dio;

  void updateBaseUrl(String baseUrl) {
    _dio.options.baseUrl = baseUrl;
  }

  void setAuthToken(String? token) {
    final normalized = token?.trim();
    _authToken =
        normalized == null || normalized.isEmpty ? null : normalized;
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } catch (error) {
      throw NetworkException(
        message: 'Unexpected error during GET request',
        path: path,
        cause: error,
      );
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } catch (error) {
      throw NetworkException(
        message: 'Unexpected error during POST request',
        path: path,
        cause: error,
      );
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } catch (error) {
      throw NetworkException(
        message: 'Unexpected error during PUT request',
        path: path,
        cause: error,
      );
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } catch (error) {
      throw NetworkException(
        message: 'Unexpected error during PATCH request',
        path: path,
        cause: error,
      );
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } catch (error) {
      throw NetworkException(
        message: 'Unexpected error during DELETE request',
        path: path,
        cause: error,
      );
    }
  }

  NetworkException _mapDioException(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final path = error.requestOptions.path;
    final serverMessage = _extractServerMessage(response?.data);

    final message = switch (error.type) {
      DioExceptionType.connectionTimeout =>
        'Connection timed out while reaching the server',
      DioExceptionType.sendTimeout => 'Request timed out while sending data',
      DioExceptionType.receiveTimeout =>
        'Response timed out while receiving data',
      DioExceptionType.connectionError =>
        'Unable to reach the server. Check your connection',
      DioExceptionType.badCertificate => 'Secure connection could not be verified',
      DioExceptionType.cancel => 'Request was cancelled',
      DioExceptionType.badResponse =>
        serverMessage ?? 'Server returned an invalid response',
      DioExceptionType.unknown =>
        error.message ?? 'An unknown network error occurred',
    };

    if (statusCode == 401 || statusCode == 403) {
      throw AuthException(
        message: serverMessage ?? message,
        code: statusCode?.toString(),
        cause: error,
      );
    }

    return NetworkException(
      message: message,
      statusCode: statusCode,
      path: path,
      cause: error,
    );
  }

  String? _extractServerMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['error'] ?? data['detail'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    if (data is String && data.isNotEmpty) {
      return data;
    }
    return null;
  }
}
