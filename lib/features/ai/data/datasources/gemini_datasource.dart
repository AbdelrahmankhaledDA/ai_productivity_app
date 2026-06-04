import 'package:dio/dio.dart';

import '../../../../core/constants/app_config.dart';
import '../../../../core/utils/custom_exceptions.dart';
import 'ai_remote_datasource.dart';

class GeminiDataSource implements AiRemoteDataSource {
  GeminiDataSource({Dio? dio}) : _dio = dio ?? _buildDio();

  final Dio _dio;

  static const String _generatePath =
      '/models/${AppConfig.geminiModel}:generateContent';

  static const String _chatPath =
      '/models/${AppConfig.geminiModel}:generateContent';

  static Dio _buildDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConfig.geminiBaseUrl,
        connectTimeout: AppConfig.networkConnectTimeout,
        receiveTimeout: AppConfig.networkReceiveTimeout,
        headers: const {
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  @override
  Future<String> generateText(String prompt) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _generatePath,
        queryParameters: {'key': AppConfig.geminiApiKey},
        data: {
          'contents': [
            {
              'parts': [
                {'text': prompt},
              ],
            },
          ],
        },
      );
      return _extractGeneratedText(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    } catch (error) {
      throw AiException(
        message: 'Unexpected error calling Gemini generateText',
        provider: 'gemini',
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
      final contents = <Map<String, dynamic>>[];
      for (final entry in history) {
        final role = entry['role'] ?? 'user';
        final text = entry['content'] ?? '';
        contents.add({
          'role': _toGeminiRole(role),
          'parts': [
            {'text': text},
          ],
        });
      }
      contents.add({
        'role': 'user',
        'parts': [
          {'text': userMessage},
        ],
      });

      final response = await _dio.post<Map<String, dynamic>>(
        _chatPath,
        queryParameters: {'key': AppConfig.geminiApiKey},
        data: {'contents': contents},
      );
      return _extractGeneratedText(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    } catch (error) {
      throw AiException(
        message: 'Unexpected error calling Gemini chat',
        provider: 'gemini',
        cause: error,
      );
    }
  }

  String _extractGeneratedText(Map<String, dynamic>? data) {
    try {
      final candidates = data?['candidates'] as List<dynamic>?;
      final content = candidates?.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      final text = parts?.first['text'] as String?;
      if (text == null || text.isEmpty) {
        throw const AiException(
          message: 'Gemini returned an empty response',
          provider: 'gemini',
        );
      }
      return text.trim();
    } catch (error) {
      if (error is AiException) rethrow;
      throw AiException(
        message: 'Failed to parse Gemini response',
        provider: 'gemini',
        cause: error,
      );
    }
  }

  String _toGeminiRole(String role) {
    return switch (role) {
      'assistant' => 'model',
      _ => 'user',
    };
  }

  AiException _mapError(DioException error) {
    final statusCode = error.response?.statusCode;
    final serverMessage = _extractErrorMessage(error.response?.data);
    final message = switch (error.type) {
      DioExceptionType.connectionTimeout =>
        'Connection to Gemini timed out',
      DioExceptionType.receiveTimeout =>
        'Gemini response timed out',
      DioExceptionType.connectionError =>
        'Unable to reach Gemini. Check your connection',
      DioExceptionType.badResponse =>
        serverMessage ?? 'Gemini returned an invalid response',
      _ => error.message ?? 'An unknown Gemini error occurred',
    };
    return AiException(
      message: message,
      provider: 'gemini',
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
