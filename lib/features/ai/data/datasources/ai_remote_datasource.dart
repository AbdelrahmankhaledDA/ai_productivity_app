abstract class AiRemoteDataSource {
  Future<String> generateText(String prompt);

  Future<String> chat(List<Map<String, String>> history, String userMessage);
}
