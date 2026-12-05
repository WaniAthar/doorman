/// A notification as posted by another app, mapped out of StatusBarNotification.
class NotificationEvent {
  const NotificationEvent({
    required this.key,
    required this.packageName,
    required this.appName,
    required this.title,
    required this.body,
    required this.postedAt,
    this.category,
  });

  final String key;
  final String packageName;
  final String appName;
  final String title;
  final String body;

  /// Notification.category, e.g. `call`, `msg`, `promo`. Often null.
  final String? category;
  final DateTime postedAt;

  NotificationEvent copyWith({
    String? key,
    String? packageName,
    String? appName,
    String? title,
    String? body,
    String? category,
    DateTime? postedAt,
  }) => NotificationEvent(
    key: key ?? this.key,
    packageName: packageName ?? this.packageName,
    appName: appName ?? this.appName,
    title: title ?? this.title,
    body: body ?? this.body,
    category: category ?? this.category,
    postedAt: postedAt ?? this.postedAt,
  );
}
