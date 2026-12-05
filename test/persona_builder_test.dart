import 'package:doorman/data/models/labeled_example.dart';
import 'package:doorman/data/models/notification_event.dart';
import 'package:doorman/data/pipeline/persona_builder.dart';
import 'package:flutter_test/flutter_test.dart';

const swiggyDeal = LabeledExample(
  appName: 'Swiggy',
  text: 'Hurry! Offer ends soon. Biryani for ₹200, was ₹220',
  answer: SwipeAnswer.notWorth,
);
const delivered = LabeledExample(
  appName: 'Amazon',
  text: 'Your package was delivered. Left at the front door',
  answer: SwipeAnswer.worth,
);
const linkedIn = LabeledExample(
  appName: 'LinkedIn',
  text: 'You appeared in 12 searches this week',
  answer: SwipeAnswer.never,
  source: 'correction',
);

NotificationEvent ev(String app, String title, String body) =>
    NotificationEvent(
      key: 'k',
      packageName: 'p',
      appName: app,
      title: title,
      body: body,
      postedAt: DateTime(2026),
    );

void main() {
  test('user prompt groups answers by verdict, marking corrections', () {
    final p = personaUserPrompt([swiggyDeal, delivered, linkedIn]);
    expect(
      p,
      'Worth a ping:\n'
      '- Amazon: "Your package was delivered. Left at the front door"\n\n'
      'Not worth it:\n'
      '- Swiggy: "Hurry! Offer ends soon. Biryani for ₹200, was ₹220"\n\n'
      'Never show this kind:\n'
      '- LinkedIn: "You appeared in 12 searches this week" (later correction)',
    );
    expect(personaUserPrompt([delivered]), isNot(contains('Not worth it')));
  });

  test('system prompt asks for reasons over app names, without inventing', () {
    expect(personaSystemPrompt, contains('under 150 words'));
    expect(
      personaSystemPrompt,
      contains('Never mention app, brand or company names'),
    );
    expect(personaSystemPrompt, contains('Do not add preferences'));
  });

  test('cleanPersona strips fences and whitespace', () {
    expect(cleanPersona('```markdown\n- Rule one\n```\n'), '- Rule one');
    expect(cleanPersona('  - Rule  '), '- Rule');
  });

  group('pickExamples', () {
    final all = [swiggyDeal, delivered, linkedIn];

    test('same app ranks first', () {
      final picked = pickExamples(
        all,
        ev('Swiggy', 'Pizza night', 'Flat 40% off'),
      );
      expect(picked.first, swiggyDeal);
    });

    test('shared words count when the app differs', () {
      final picked = pickExamples(
        all,
        ev('Flipkart', 'Package delivered', 'At your door'),
      );
      expect(picked, [delivered]);
    });

    test('irrelevant examples are left out, and n caps the result', () {
      expect(pickExamples(all, ev('Uber', 'Ride', 'Now')), isEmpty);
      final many = List.filled(9, swiggyDeal);
      expect(pickExamples(many, ev('Swiggy', 'x', 'y')).length, 5);
    });
  });
}
