import 'package:dio/dio.dart';

import '../../../../core/constants/app_config.dart';
import '../../../../core/utils/custom_exceptions.dart';
import 'ai_remote_datasource.dart';

class OpenAiDataSource implements AiRemoteDataSource {
  OpenAiDataSource({Dio? dio}) : _dio = dio ?? _buildDio();

  final Dio _dio;

  static const String _completionsPath = '/chat/completions';

  static Dio _buildDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConfig.openAiBaseUrl,
        connectTimeout: AppConfig.networkConnectTimeout,
        receiveTimeout: AppConfig.networkReceiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConfig.openAiApiKey}',
        },
      ),
    );
  }

  @override
  Future<String> generateText(String prompt) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _completionsPath,
        data: {
          'model': AppConfig.openAiModel,
          'messages': [
            {'role': 'user', 'content': prompt},
          ],
        },
      );
      return _extractContent(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    } catch (error) {
      throw AiException(
        message: 'Unexpected error calling OpenAI generateText',
        provider: 'openai',
        cause: error,
      );
    }
  }

  @override
  Future<String> chat(
    List<Map<String, String>> history,
    String userMessage,
  ) async {
    try {
      final messages = <Map<String, String>>[];
      for (final entry in history) {
        final role = entry['role'];
        final content = entry['content'];
        if (role != null && content != null) {
          messages.add({'role': role, 'content': content});
        }
      }
      messages.add({'role': 'user', 'content': userMessage});

      final response = await _dio.post<Map<String, dynamic>>(
        _completionsPath,
        data: {
          'model': AppConfig.openAiModel,
          'messages': messages,
        },
      );
      return _extractContent(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    } catch (error) {
      throw AiException(
        message: 'Unexpected error calling OpenAI chat',
        provider: 'openai',
        cause: error,
      );
    }
  }

  String _extractContent(Map<String, dynamic>? data) {
    try {
      final choices = data?['choices'] as List<dynamic>?;
      final message = choices?.first['message'] as Map<String, dynamic>?;
      final content = message?['content'] as String?;
      if (content == null || content.isEmpty) {
        throw const AiException(
          message: 'OpenAI returned an empty response',
          provider: 'openai',
        );
      }
      return content.trim();
    } catch (error) {
      if (error is AiException) rethrow;
      throw AiException(
        message: 'Failed to parse OpenAI response',
        provider: 'openai',
        cause: error,
      );
    }
  }

  AiException _mapError(DioException error) {
    final statusCode = error.response?.statusCode;
    final serverMessage = _extractErrorMessage(error.response?.data);
    final message = switch (error.type) {
      DioExceptionType.connectionTimeout =>
        'Connection to OpenAI timed out',
      DioExceptionType.receiveTimeout =>
        'OpenAI response timed out',
      DioExceptionType.connectionError =>
        'Unable to reach OpenAI. Check your connection',
      DioExceptionType.badResponse =>
        serverMessage ?? 'OpenAI returned an invalid response',
      _ => error.message ?? 'An unknown OpenAI error occurred',
    };
    return AiException(
      message: message,
      provider: 'openai',
      statusCode: statusCode,
      cause: error,
    );
  }

  String? _extractErrorMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final error = data['error'];
      if (error is Map<String, dynamic>) {
        final msg = error['message'];
        if (msg is String && msg.isNotEmpty) return msg;
      }
    }
    return null;
  }
}
