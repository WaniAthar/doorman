import '../models/labeled_example.dart';
import '../models/notification_event.dart';

const personaSystemPrompt = """You write the preference profile a notification filter uses to decide, for any app, whether a notification is worth interrupting this person.

You get sample notifications the person judged. They are evidence, not the rules. Work out what the person values: what makes something worth an interruption to them (for example urgency, something already underway that needs them soon, something they asked to track, a real person needing them) and what they treat as noise (for example broadcast marketing, engagement bait, content they can catch up on later). When the same app appears with different answers, that difference is the most useful signal.

Write 4 to 7 short rules, under 150 words in total:
- Describe kinds of notifications and the reason, so the rules apply to apps and messages the person has never seen.
- Never mention app, brand or company names. Describe the kind of notification instead ("food delivery offers", not a company name).
- Every rule must follow from at least one answer. Do not add preferences the answers give no evidence for.
- If the answers disagree within one kind, say what separates them; if you can't tell, leave that kind out.
Start each rule with "Ping", "Hold" (fine to see later in a digest) or "Never". Output only the rules, one per line, each starting with "- ".""";

/// The user message: answers grouped by verdict so patterns stand out.
/// Corrections are marked so the model weighs them as the more recent signal.
String personaUserPrompt(List<LabeledExample> examples) => [
  for (final a in SwipeAnswer.values)
    if (examples.where((e) => e.answer == a) case final group
        when group.isNotEmpty)
      [
        '${a.label[0].toUpperCase()}${a.label.substring(1)}:',
        for (final e in group)
          '- ${e.appName}: "${e.text}"'
              '${e.source == 'correction' ? ' (later correction)' : ''}',
      ].join('\n'),
].join('\n\n');

/// Drops code fences and surrounding whitespace models sometimes add.
String cleanPersona(String raw) =>
    raw.trim().replaceAll(RegExp(r'^```\w*\s*|\s*```$'), '').trim();

final _word = RegExp(r'[\p{L}\p{N}]{4,}', unicode: true);
Set<String> _words(String s) =>
    _word.allMatches(s.toLowerCase()).map((m) => m[0]!).toSet();

/// Up to [n] examples relevant to [e]: same app first, then shared words.
/// Examples sharing nothing with the notification are left out.
List<LabeledExample> pickExamples(
  List<LabeledExample> all,
  NotificationEvent e, {
  int n = 5,
}) {
  final target = _words('${e.title} ${e.body}');
  final scored = [
    for (final x in all)
      (
        x,
        (x.appName == e.appName ? 10 : 0) +
            _words(x.text).intersection(target).length,
      ),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  return [
    for (final (x, score) in scored.take(n))
      if (score > 0) x,
  ];
}
