import '../models/decision.dart';
import '../models/notification_event.dart';

enum DigestFilter { all, deals, updates, dismissed }

final _deal = RegExp(
  r'₹|\brs\.?\s?\d|\d\s?%|\boff\b|offer|\bdeal|\bsale\b|discount|cashback|coupon|'
  r'free delivery|price drop|hurry|limited time',
  caseSensitive: false,
);

/// ponytail: keyword heuristic; most apps never set Notification.category.
bool isDeal(NotificationEvent e) =>
    e.category == 'promo' || _deal.hasMatch('${e.title}\n${e.body}');

bool matchesFilter(Decision d, DigestFilter f) => switch (f) {
  DigestFilter.all => true,
  DigestFilter.deals => isDeal(d.event),
  DigestFilter.updates => !isDeal(d.event),
  DigestFilter.dismissed => d.verdict == Verdict.dismiss,
};
