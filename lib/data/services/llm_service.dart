import 'openrouter.dart';

/// OpenRouter chat completions. Used only to write the persona.
class LlmService {
  LlmService(this._api);

  final OpenRouter _api;
  static const _model = String.fromEnvironment(
    'PERSONA_MODEL',
    defaultValue: 'stealth/tinsel-alpha',
  );

  bool get configured => _api.configured;

  Future<String> complete({
    required String system,
    required String user,
  }) async {
    final json = await _api.post('v1/chat/completions', {
      'model': _model,
      'temperature': 0.2,
      // Reasoning model: keep thinking short. No max_tokens: on this provider
      // any cap has returned finish_reason=length with empty content.
      'reasoning': {'effort': 'low'},
      'messages': [
        {'role': 'system', 'content': system},
        {'role': 'user', 'content': user},
      ],
    }, timeout: const Duration(seconds: 120));
    final content =
        (json['choices'] as List?)?.firstOrNull?['message']?['content'];
    if (content is! String || content.trim().isEmpty) {
      throw const FormatException('empty completion');
    }
    return content;
  }
}
