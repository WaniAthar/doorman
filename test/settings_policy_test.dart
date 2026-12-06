import 'package:doorman/data/models/app_settings.dart';
import 'package:doorman/data/models/decision.dart';
import 'package:doorman/data/models/notification_event.dart';
import 'package:doorman/data/pipeline/decision_policy.dart';
import 'package:flutter_test/flutter_test.dart';

NotificationEvent ev({String? category}) => NotificationEvent(
  key: 'k',
  packageName: 'p',
  appName: 'App',
  title: 't',
  body: 'b',
  category: category,
  postedAt: DateTime(2026, 12, 5, 23),
);

void main() {
  group('ruleVerdict', () {
    test('never touch always shows, even in quiet hours', () {
      expect(
        ruleVerdict(ev(), Stance.neverTouch, quiet: true),
        Verdict.showNow,
      );
    });

    test('digest all digests without the model', () {
      expect(
        ruleVerdict(ev(category: 'msg'), Stance.digestAll),
        Verdict.digest,
      );
    });

    test('filter: calls and messages show, even in quiet hours', () {
      expect(
        ruleVerdict(ev(category: 'call'), Stance.filter, quiet: true),
        Verdict.showNow,
      );
    });

    test('filter: quiet hours digest the rest', () {
      expect(ruleVerdict(ev(), Stance.filter, quiet: true), Verdict.digest);
    });

    test('filter: otherwise ask the model', () {
      expect(ruleVerdict(ev(), Stance.filter), isNull);
    });
  });

  group('QuietHours', () {
    DateTime at(int h, int m) => DateTime(2026, 12, 5, h, m);

    test('same-day window', () {
      const q = QuietHours(start: 13 * 60, end: 14 * 60);
      expect(q.contains(at(13, 0)), isTrue);
      expect(q.contains(at(13, 59)), isTrue);
      expect(q.contains(at(14, 0)), isFalse);
      expect(q.contains(at(12, 59)), isFalse);
    });

    test('window across midnight', () {
      const q = QuietHours(start: 22 * 60, end: 7 * 60);
      expect(q.contains(at(23, 30)), isTrue);
      expect(q.contains(at(3, 0)), isTrue);
      expect(q.contains(at(7, 0)), isFalse);
      expect(q.contains(at(21, 59)), isFalse);
    });
  });

  test('only digest and dismiss leave the tray, and only when enabled', () {
    expect(removesFromTray(Verdict.digest, enabled: true), isTrue);
    expect(removesFromTray(Verdict.dismiss, enabled: true), isTrue);
    expect(removesFromTray(Verdict.showNow, enabled: true), isFalse);
    expect(removesFromTray(Verdict.observed, enabled: true), isFalse);
    expect(removesFromTray(Verdict.dismiss, enabled: false), isFalse);
  });
}
