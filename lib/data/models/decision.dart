import 'notification_event.dart';

/// `observed` = learning mode, logged without any filtering.
enum Verdict { observed, showNow, digest, dismiss }

/// One row of the decision log.
class Decision {
  const Decision({
    required this.event,
    required this.verdict,
    this.id,
    this.confidence,
    this.probabilities,
    this.personaVersion,
  });

  final int? id;
  final NotificationEvent event;
  final Verdict verdict;
  final double? confidence;
  final Map<Verdict, double>? probabilities;
  final int? personaVersion;

  Decision copyWith({
    int? id,
    NotificationEvent? event,
    Verdict? verdict,
    double? confidence,
    Map<Verdict, double>? probabilities,
    int? personaVersion,
  }) => Decision(
    id: id ?? this.id,
    event: event ?? this.event,
    verdict: verdict ?? this.verdict,
    confidence: confidence ?? this.confidence,
    probabilities: probabilities ?? this.probabilities,
    personaVersion: personaVersion ?? this.personaVersion,
  );
}
