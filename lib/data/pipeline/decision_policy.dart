import '../models/app_settings.dart';
import '../models/decision.dart';
import '../models/labeled_example.dart';
import '../models/notification_event.dart';
import 'decision_constants.dart';

/// What the decision model answered. Null fields mean it refused or failed.
class ModelAnswer {
  const ModelAnswer({
    this.choice,
    this.confidence,
    this.probabilities = const {},
  });

  final String? choice;
  final double? confidence;
  final Map<String, double> probabilities;
}

const verdictKeys = {
  'show_now': Verdict.showNow,
  'digest': Verdict.digest,
  'dismiss': Verdict.dismiss,
};

/// Calls, messages and the like skip the model and always show.
bool alwaysShows(NotificationEvent e) =>
    alwaysShowCategories.contains(e.category);

/// Verdicts decided without the model, in pipeline order. Null means ask the model.
/// Runs after the selected-app and sensitive-content checks.
Verdict? ruleVerdict(
  NotificationEvent e,
  Stance stance, {
  bool quiet = false,
}) => switch (stance) {
  Stance.neverTouch => Verdict.showNow,
  Stance.digestAll => Verdict.digest,
  Stance.filter when alwaysShows(e) => Verdict.showNow,
  Stance.filter when quiet => Verdict.digest,
  Stance.filter => null,
};

/// Digest and dismiss leave the shade; the in-app log keeps them, so nothing
/// is lost. `observed` (no model configured) and show_now are left alone.
bool removesFromTray(Verdict v, {required bool enabled}) =>
    enabled && (v == Verdict.digest || v == Verdict.dismiss);

/// Model answer -> verdict. Refusal, failure, unknown choice or low confidence
/// all fall back to digest; dismiss only ever comes from a confident answer.
Verdict verdictFor(ModelAnswer? a, {double threshold = confidenceThreshold}) {
  final v = verdictKeys[a?.choice];
  final c = a?.confidence;
  if (v == null || c == null || c < threshold) return Verdict.digest;
  return v;
}

/// The state string sent to the model: persona, relevant past answers, the notification.
String buildState(
  NotificationEvent e, {
  String persona = '',
  List<LabeledExample> examples = const [],
}) {
  final h = e.postedAt.hour;
  final timeOfDay = h < 5
      ? 'night'
      : h < 12
      ? 'morning'
      : h < 17
      ? 'afternoon'
      : h < 21
      ? 'evening'
      : 'night';
  return [
    if (persona.isNotEmpty) 'Preferences:\n$persona',
    if (examples.isNotEmpty)
      'Past answers:\n${examples.take(5).map((x) => '- ${x.appName}: "${x.text}" -> ${x.answer.rule}').join('\n')}',
    'Notification:\n'
        'App: ${e.appName}\n'
        'Title: ${e.title}\n'
        'Body: ${e.body}\n'
        'Category: ${e.category ?? 'none'}\n'
        'Time of day: $timeOfDay',
  ].join('\n\n');
}
