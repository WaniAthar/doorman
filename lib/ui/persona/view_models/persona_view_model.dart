import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/persona_repository.dart';

class PersonaViewModel extends ChangeNotifier {
  PersonaViewModel(this._repo) {
    text.addListener(notifyListeners); // Save enables as you type
  }

  final PersonaRepository _repo;
  final text = TextEditingController();

  bool generating = false;
  String? error;

  /// Edit mode: start from the saved persona.
  Future<void> loadLatest() async {
    text.text = (await _repo.latest())?.text ?? '';
  }

  Future<void> generate() async {
    if (!_repo.canGenerate) {
      error =
          'No OpenRouter key in .env, so the persona can\'t be written for you. '
          'Write a few rules yourself, or add the key and rebuild.';
      notifyListeners();
      return;
    }
    generating = true;
    error = null;
    notifyListeners();
    try {
      text.text = await _repo.generate();
    } catch (e) {
      debugPrint('persona generation failed: $e');
      error =
          'Couldn\'t write the persona (${_reason(e)}). '
          'Try again, or write it yourself.';
    }
    generating = false;
    notifyListeners();
  }

  static String _reason(Object e) => switch (e) {
    HttpException(:final message) => message,
    SocketException() => 'no connection to OpenRouter',
    TimeoutException() => 'OpenRouter took too long',
    FormatException() => 'the model sent an empty reply',
    _ => e.runtimeType.toString(),
  };

  bool get canSave => !generating && text.text.trim().isNotEmpty;

  Future<void> save() => _repo.save(text.text);

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }
}
