class ServiceHealth {
  const ServiceHealth({
    required this.accessGranted,
    required this.listenerConnected,
    required this.batteryOptimized,
    this.lastProcessedAt,
  });

  final bool accessGranted;
  final bool listenerConnected;

  /// True when Android may kill the listener in the background.
  final bool batteryOptimized;
  final DateTime? lastProcessedAt;

  bool get healthy => accessGranted && listenerConnected && !batteryOptimized;

  ServiceHealth copyWith({
    bool? accessGranted,
    bool? listenerConnected,
    bool? batteryOptimized,
    DateTime? lastProcessedAt,
  }) => ServiceHealth(
    accessGranted: accessGranted ?? this.accessGranted,
    listenerConnected: listenerConnected ?? this.listenerConnected,
    batteryOptimized: batteryOptimized ?? this.batteryOptimized,
    lastProcessedAt: lastProcessedAt ?? this.lastProcessedAt,
  );
}
