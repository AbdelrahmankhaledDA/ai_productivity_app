abstract final class AppConfig {
  static const String apiBaseUrl = '';
  static const String supabaseUrl = '';
  static const String supabaseAnonKey = '';
  static const Duration networkConnectTimeout = Duration(seconds: 30);
  static const Duration networkReceiveTimeout = Duration(seconds: 30);

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String openAiApiKey = String.fromEnvironment(
    'OPENAI_API_KEY',
    defaultValue: '',
  );

  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';

  static const String openAiBaseUrl = 'https://api.openai.com/v1';

  static const String geminiModel = 'gemini-2.5-flash-lite';
  static const String openAiModel = 'gpt-4o-mini';
}
