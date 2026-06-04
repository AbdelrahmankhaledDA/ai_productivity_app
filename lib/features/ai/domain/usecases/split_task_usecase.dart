import 'dart:convert';

import '../../../../core/utils/custom_exceptions.dart';
import '../../data/models/sub_task_model.dart';
import '../entities/ai_provider_enum.dart';
import '../entities/sub_task_entity.dart';
import '../repositories/ai_repository.dart';

class SplitTaskUseCase {
  const SplitTaskUseCase(this._repository);

  final AiRepository _repository;

  Future<List<SubTaskEntity>> call({
    required String taskTitle,
    required String taskDescription,
    AiProvider provider = AiProvider.gemini,
  }) async {
    final prompt = _buildPrompt(taskTitle, taskDescription);

    final raw = await _repository.generateText(prompt, provider: provider);

    final sanitised = _sanitise(raw);

    return _parse(sanitised);
  }

  String _buildPrompt(String title, String description) {
    return '''
You are a productivity assistant that breaks down tasks into smaller, executable steps.

Given the primary task below, decompose it into an ordered list of sub-tasks.

STRICT OUTPUT RULES:
- Return ONLY a raw JSON object. No prose, no explanation, no markdown.
- Do NOT wrap the output in triple backticks or a code block of any kind.
- The root object MUST contain a single key "subTasks" whose value is an array.
- Each item in the array MUST have exactly three keys:
    "title"            — a concise, actionable string describing the step
    "estimatedMinutes" — a positive integer representing estimated completion time
    "sequenceOrder"    — a positive integer starting at 1, incrementing by 1

Example of the ONLY acceptable output format:
{"subTasks":[{"title":"Research topic","estimatedMinutes":20,"sequenceOrder":1},{"title":"Create outline","estimatedMinutes":15,"sequenceOrder":2}]}

PRIMARY TASK:
Title: $title
Description: ${description.isEmpty ? '(no description provided)' : description}
''';
  }

  String _sanitise(String raw) {
    var cleaned = raw.trim();

    cleaned = cleaned.replaceAll(RegExp(r'^```json\s*', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'^```\s*', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'\s*```$', multiLine: true), '');

    cleaned = cleaned.trim();

    return cleaned;
  }

  List<SubTaskEntity> _parse(String sanitised) {
    late Object? decoded;

    try {
      decoded = jsonDecode(sanitised);
    } on FormatException catch (error) {
      throw AiException(
        message:
            'AI returned malformed JSON that could not be decoded. Raw response may have unexpected structure.',
        provider: 'parse',
        cause: error,
      );
    } catch (error) {
      throw AiException(
        message: 'Unexpected error while decoding AI JSON response.',
        provider: 'parse',
        cause: error,
      );
    }

    final Map<String, dynamic> root;

    if (decoded is Map<String, dynamic>) {
      root = decoded;
    } else if (decoded is List) {
      root = {'subTasks': decoded};
    } else {
      throw AiException(
        message:
            'AI response JSON root must be an object or array, got ${decoded.runtimeType}.',
        provider: 'parse',
      );
    }

    final rawList = root['subTasks'];

    if (rawList == null) {
      throw const AiException(
        message:
            'AI response JSON is missing the required "subTasks" key.',
        provider: 'parse',
      );
    }

    if (rawList is! List) {
      throw AiException(
        message:
            '"subTasks" must be a JSON array, got ${rawList.runtimeType}.',
        provider: 'parse',
      );
    }

    if (rawList.isEmpty) {
      throw const AiException(
        message: 'AI returned an empty "subTasks" array.',
        provider: 'parse',
      );
    }

    final results = <SubTaskEntity>[];

    for (var i = 0; i < rawList.length; i++) {
      final item = rawList[i];

      if (item is! Map<String, dynamic>) {
        throw AiException(
          message:
              'subTasks[$i] must be a JSON object, got ${item.runtimeType}.',
          provider: 'parse',
        );
      }

      try {
        results.add(SubTaskModel.fromJson(item));
      } on FormatException catch (error) {
        throw AiException(
          message: 'subTasks[$i] failed validation: ${error.message}',
          provider: 'parse',
          cause: error,
        );
      }
    }

    results.sort((a, b) => a.sequenceOrder.compareTo(b.sequenceOrder));

    return List.unmodifiable(results);
  }
}
