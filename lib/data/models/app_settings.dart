/// How Doorman treats a selected app. Apps without a stance are ignored.
enum Stance {
  filter('Filter', 'Ask the decision model'),
  digestAll('Digest all', 'Send everything to the digest'),
  neverTouch('Never touch', 'Always show, never filter');

  const Stance(this.label, this.description);
  final String label;
  final String description;
}

/// A daily window, in minutes since midnight. May wrap past midnight.
class QuietHours {
  const QuietHours({required this.start, required this.end});

  final int start;
  final int end;

  bool contains(DateTime t) {
    final m = t.hour * 60 + t.minute;
    return start <= end ? m >= start && m < end : m >= start || m < end;
  }

  QuietHours copyWith({int? start, int? end}) =>
      QuietHours(start: start ?? this.start, end: end ?? this.end);
}

class AppSettings {
  const AppSettings({
    this.stances = const {},
    this.blockedAdditions = const {},
    this.quietHours,
    this.followSystemTheme = false,
    this.removeFromTray = true,
  });

  /// Package name -> stance. The keys are the selected apps.
  final Map<String, Stance> stances;

  /// User additions to the finance blocklist (package names).
  final Set<String> blockedAdditions;
  final QuietHours? quietHours;
  final bool followSystemTheme;

  /// Remove digest/dismiss verdicts from the notification shade.
  final bool removeFromTray;

  AppSettings copyWith({
    Map<String, Stance>? stances,
    Set<String>? blockedAdditions,
    QuietHours? Function()? quietHours,
    bool? followSystemTheme,
    bool? removeFromTray,
  }) => AppSettings(
    stances: stances ?? this.stances,
    blockedAdditions: blockedAdditions ?? this.blockedAdditions,
    quietHours: quietHours == null ? this.quietHours : quietHours(),
    followSystemTheme: followSystemTheme ?? this.followSystemTheme,
    removeFromTray: removeFromTray ?? this.removeFromTray,
  );
}
