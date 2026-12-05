/// Swipe right / left / up.
enum SwipeAnswer {
  worth('worth a ping', 'Ping'),
  notWorth('not worth it', 'Hold'),
  never('never show this kind', 'Never');

  const SwipeAnswer(this.label, this.rule);

  /// What the user swiped, in their words. Used in the persona prompt.
  final String label;

  /// The persona rule verb it maps to. Used in the decision model's state so
  /// past answers, persona rules and choice descriptions share one vocabulary.
  final String rule;
}

/// A notification the user judged, from onboarding or later corrections.
class LabeledExample {
  const LabeledExample({
    required this.appName,
    required this.text,
    required this.answer,
    this.source = 'onboarding',
  });

  final String appName;

  /// "Title. Body"
  final String text;
  final SwipeAnswer answer;
  final String source;

  LabeledExample copyWith({
    String? appName,
    String? text,
    SwipeAnswer? answer,
    String? source,
  }) => LabeledExample(
    appName: appName ?? this.appName,
    text: text ?? this.text,
    answer: answer ?? this.answer,
    source: source ?? this.source,
  );
}
