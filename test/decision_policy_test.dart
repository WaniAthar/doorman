import 'package:doorman/data/models/decision.dart';
import 'package:doorman/data/models/labeled_example.dart';
import 'package:doorman/data/models/notification_event.dart';
import 'package:doorman/data/pipeline/decision_policy.dart';
import 'package:doorman/data/services/decision_service.dart';
import 'package:flutter_test/flutter_test.dart';

NotificationEvent ev({String? category, int hour = 20}) => NotificationEvent(
  key: 'k',
  packageName: 'in.swiggy.android',
  appName: 'Swiggy',
  title: 'Hurry! Offer ends soon',
  body: 'Biryani for ₹200, was ₹220',
  category: category,
  postedAt: DateTime(2026, 12, 5, hour),
);

void main() {
  group('verdictFor', () {
    test('confident answers pass through', () {
      expect(
        verdictFor(const ModelAnswer(choice: 'dismiss', confidence: 0.91)),
        Verdict.dismiss,
      );
      expect(
        verdictFor(const ModelAnswer(choice: 'show_now', confidence: 0.7)),
        Verdict.showNow,
      );
    });

    test('low confidence falls back to digest, never dismiss', () {
      expect(
        verdictFor(const ModelAnswer(choice: 'dismiss', confidence: 0.59)),
        Verdict.digest,
      );
      expect(
        verdictFor(const ModelAnswer(choice: 'show_now', confidence: 0.2)),
        Verdict.digest,
      );
    });

    test('refusal, failure and unknown choices fall back to digest', () {
      expect(verdictFor(null), Verdict.digest);
      expect(verdictFor(const ModelAnswer()), Verdict.digest);
      expect(
        verdictFor(const ModelAnswer(choice: 'spam', confidence: 0.99)),
        Verdict.digest,
      );
      expect(verdictFor(const ModelAnswer(choice: 'dismiss')), Verdict.digest);
    });

    test('threshold is configurable', () {
      const a = ModelAnswer(choice: 'dismiss', confidence: 0.7);
      expect(verdictFor(a, threshold: 0.8), Verdict.digest);
    });
  });

  test('calls and messages always show', () {
    expect(alwaysShows(ev(category: 'call')), isTrue);
    expect(alwaysShows(ev(category: 'msg')), isTrue);
    expect(alwaysShows(ev(category: 'promo')), isFalse);
    expect(alwaysShows(ev()), isFalse);
  });

  test('state holds app, text, category and time of day', () {
    final s = buildState(
      ev(category: 'promo'),
      persona: 'Only real discounts over 30%.',
    );
    expect(s, contains('Preferences:\nOnly real discounts over 30%.'));
    expect(s, contains('App: Swiggy'));
    expect(s, contains('Body: Biryani for ₹200, was ₹220'));
    expect(s, contains('Category: promo'));
    expect(s, contains('Time of day: evening'));
    expect(buildState(ev()), isNot(contains('Preferences')));
  });

  test('state caps examples at 5', () {
    final s = buildState(
      ev(),
      examples: [
        for (var i = 0; i < 8; i++)
          LabeledExample(
            appName: 'A',
            text: 'n$i',
            answer: SwipeAnswer.notWorth,
          ),
      ],
    );
    expect(s, contains('- A: "n4" -> Hold'));
    expect(s, isNot(contains('"n5"')));
  });

  group('parseAnswer', () {
    test('reads choice, confidence and probabilities', () {
      final a = parseAnswer({
        'answers': {
          'verdict': {
            'type': 'choice',
            'choice': 'dismiss',
            'probabilities': {
              'show_now': 0.02,
              'digest': 0.07,
              'dismiss': 0.91,
            },
            'confidence': 0.91,
          },
        },
      }, 'verdict')!;
      expect(a.choice, 'dismiss');
      expect(a.confidence, 0.91);
      expect(a.probabilities['digest'], 0.07);
    });

    test('refusal or missing key is not answered', () {
      expect(
        parseAnswer({
          'answers': {
            'verdict': {'type': 'refusal'},
          },
        }, 'verdict'),
        isNull,
      );
      expect(parseAnswer({'answers': {}}, 'verdict'), isNull);
    });
  });
}
