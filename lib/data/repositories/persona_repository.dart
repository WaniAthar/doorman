import '../models/labeled_example.dart';
import '../models/persona.dart';
import '../pipeline/persona_builder.dart';
import '../services/database_service.dart';
import '../services/llm_service.dart';

class PersonaRepository {
  PersonaRepository(this._db, this._llm);

  final DatabaseService _db;
  final LlmService _llm;

  bool get canGenerate => _llm.configured;

  Future<Persona?> latest() => _db.latestPersona();

  Future<void> saveOnboardingAnswers(List<LabeledExample> answers) =>
      _db.replaceOnboardingExamples(answers);

  /// One LLM call over onboarding answers plus any later corrections.
  Future<String> generate() async {
    final examples = await _db.examples();
    return cleanPersona(
      await _llm.complete(
        system: personaSystemPrompt,
        user: personaUserPrompt(examples),
      ),
    );
  }

  /// Every save is a new version; decisions log the version they used.
  Future<Persona> save(String text) => _db.insertPersona(text.trim());
}
