import 'package:material_ui/material_ui.dart';

import '../../../data/models/labeled_example.dart';
import '../../../data/pipeline/onboarding_samples.dart';
import '../../../data/repositories/persona_repository.dart';

class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel(this._repo);

  final PersonaRepository _repo;
  final _answers = <int, SwipeAnswer>{};

  bool introAccepted = false;
  int get total => onboardingSamples.length;
  int get answered => _answers.length;

  void acceptIntro() {
    introAccepted = true;
    notifyListeners();
  }

  void answer(int index, SwipeAnswer a) {
    _answers[index] = a;
    notifyListeners();
  }

  void undo(int index) {
    _answers.remove(index);
    notifyListeners();
  }

  /// Stores the answers as labeled examples. Call after the last card.
  Future<void> finish() => _repo.saveOnboardingAnswers([
    for (final MapEntry(key: i, value: a) in _answers.entries)
      LabeledExample(
        appName: onboardingSamples[i].$1,
        text: [
          onboardingSamples[i].$2,
          onboardingSamples[i].$3,
        ].where((s) => s.isNotEmpty).join('. '),
        answer: a,
      ),
  ]);
}
