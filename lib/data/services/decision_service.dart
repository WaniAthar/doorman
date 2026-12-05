import '../pipeline/decision_policy.dart';
import 'openrouter.dart';

/// OpenRouter Decisions API (POST /api/alpha/decisions), one `choice` question.
class DecisionService {
  DecisionService(this._api);

  final OpenRouter _api;
  static const _model = String.fromEnvironment(
    'DECISION_MODEL',
    defaultValue: 'antdigital/lingdt-decision-fast-1.0:free',
  );
  static const _questionKey = 'verdict';

  bool get configured => _api.configured;

  Future<ModelAnswer?> decide({
    required String state,
    required String question,
    required Map<String, String> choices,
  }) async => parseAnswer(
    await _api.post('alpha/decisions', {
      'model': _model,
      'state': state,
      'questions': {
        _questionKey: {
          'type': 'choice',
          'instructions': question,
          'criteria': choices,
        },
      },
    }),
    _questionKey,
  );
}

/// Null when the model refused or the key is missing ("not answered", never negative).
ModelAnswer? parseAnswer(Map<String, dynamic> json, String key) {
  final a = (json['answers'] as Map?)?[key] as Map?;
  if (a == null || a['type'] != 'choice') return null;
  return ModelAnswer(
    choice: a['choice'] as String?,
    confidence: (a['confidence'] as num?)?.toDouble(),
    probabilities: {
      for (final e in ((a['probabilities'] as Map?) ?? {}).entries)
        e.key as String: (e.value as num).toDouble(),
    },
  );
}
