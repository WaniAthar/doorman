import 'package:doorman/data/models/decision.dart';
import 'package:doorman/data/models/notification_event.dart';
import 'package:doorman/data/pipeline/digest_filter.dart';
import 'package:flutter_test/flutter_test.dart';

Decision d(
  String title,
  String body, {
  Verdict v = Verdict.digest,
  String? category,
}) => Decision(
  verdict: v,
  event: NotificationEvent(
    key: 'k',
    packageName: 'p',
    appName: 'App',
    title: title,
    body: body,
    category: category,
    postedAt: DateTime(2026),
  ),
);

void main() {
  final deal = d('Hurry! Offer ends soon', 'Biryani for ₹200, was ₹220');
  final update = d('Your order is on the way', 'Arriving in 10 min');
  final promoCategory = d('New for you', 'Check this out', category: 'promo');
  final dismissed = d('Rahul liked your post', '', v: Verdict.dismiss);

  test('deals', () {
    expect(matchesFilter(deal, DigestFilter.deals), isTrue);
    expect(matchesFilter(promoCategory, DigestFilter.deals), isTrue);
    expect(matchesFilter(update, DigestFilter.deals), isFalse);
  });

  test('updates are the non-deals', () {
    expect(matchesFilter(update, DigestFilter.updates), isTrue);
    expect(matchesFilter(deal, DigestFilter.updates), isFalse);
  });

  test('dismissed and all', () {
    expect(matchesFilter(dismissed, DigestFilter.dismissed), isTrue);
    expect(matchesFilter(deal, DigestFilter.dismissed), isFalse);
    expect(matchesFilter(deal, DigestFilter.all), isTrue);
  });
}
