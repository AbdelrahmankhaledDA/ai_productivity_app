enum AiProvider {
  gemini,
  openai;

  String get displayName {
    return switch (this) {
      AiProvider.gemini => 'Google Gemini',
      AiProvider.openai => 'OpenAI GPT',
    };
  }
}
