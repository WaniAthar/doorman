import 'dart:async';

import 'package:jni/jni.dart';

import '../models/installed_app.dart';
import '../models/notification_event.dart';
import 'generated/android.g.dart' as android;

/// Wraps the jnigen bindings. The only file that touches generated code.
class NotificationListenerService {
  android.Context get _ctx => android.DoormanBridge.context!;

  late final _component = android.ComponentName.new$1(
    _ctx,
    'com.example.doorman.DoormanListenerService'.toJString(),
  );
  final _labels = <String, String>{};

  /// Posted notifications. Listen only from the headless listener entrypoint:
  /// listening registers this isolate as the one native sink.
  Stream<NotificationEvent> events() {
    late final StreamController<NotificationEvent> controller;
    controller = StreamController(
      onListen: () =>
          android.DoormanBridge.sink = android.NotificationSink.implement(
            android.$NotificationSink(
              onPosted: (sbn) {
                final e = _toEvent(sbn);
                if (e != null) controller.add(e);
              },
              onPosted$async: true,
            ),
          ),
      onCancel: () => android.DoormanBridge.sink = null,
    );
    return controller.stream;
  }

  /// Null for things that are not real notifications: ongoing (media, downloads),
  /// group summaries, our own.
  NotificationEvent? _toEvent(android.StatusBarNotification sbn) {
    final n = sbn.notification;
    final pkg = sbn.packageName?.toDartString();
    if (n == null || pkg == null || sbn.isOngoing) return null;
    if (n.flags & android.Notification.FLAG_GROUP_SUMMARY != 0) return null;
    if (pkg == _ctx.packageName?.toDartString()) return null;

    String text(JString? extra) =>
        n.extras?.getCharSequence(extra)?.toString() ?? '';
    final title = text(android.Notification.EXTRA_TITLE);
    final bigText = text(android.Notification.EXTRA_BIG_TEXT);
    final body = bigText.isNotEmpty
        ? bigText
        : text(android.Notification.EXTRA_TEXT);
    if (title.isEmpty && body.isEmpty) return null;

    return NotificationEvent(
      key: sbn.key?.toDartString() ?? '$pkg:${sbn.id}',
      packageName: pkg,
      appName: appLabel(pkg),
      title: title,
      body: body,
      category: n.category?.toDartString(),
      postedAt: DateTime.fromMillisecondsSinceEpoch(sbn.postTime),
    );
  }

  String appLabel(String pkg) => _labels.putIfAbsent(pkg, () {
    try {
      final pm = _ctx.packageManager!;
      return pm
          .getApplicationLabel(pm.getApplicationInfo$1(pkg.toJString(), 0))
          .toString();
    } on JThrowable {
      return pkg; // uninstalled or hidden
    }
  });

  /// Removes a notification from the shade. False if the listener isn't bound.
  bool remove(String key) {
    final service = android.DoormanBridge.service;
    if (service == null) return false;
    service.cancelNotification(key.toJString());
    return true;
  }

  /// Apps with a launcher entry (what a person thinks of as "their apps"), by label.
  List<InstalledApp> installedApps() {
    final pm = _ctx.packageManager!;
    final own = _ctx.packageName?.toDartString();
    final apps = <InstalledApp>[];
    for (final info in pm.getInstalledApplications$1(0)!.asDart()) {
      final pkg = info?.packageName?.toDartString();
      if (pkg == null || pkg == own) continue;
      if (pm.getLaunchIntentForPackage(pkg.toJString()) == null) continue;
      apps.add(InstalledApp(packageName: pkg, label: appLabel(pkg)));
    }
    return apps
      ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
  }

  bool get accessGranted => _ctx
      .getSystemService$1(android.Context.NOTIFICATION_SERVICE)!
      .as(android.NotificationManager.type)
      .isNotificationListenerAccessGranted(_component);

  bool get listenerConnected => android.DoormanBridge.connected;

  bool get ignoringBatteryOptimizations => _ctx
      .getSystemService$1(android.Context.POWER_SERVICE)!
      .as(android.PowerManager.type)
      .isIgnoringBatteryOptimizations(_ctx.packageName);

  /// Asks the system to bind the listener again (after an OEM kill or app update).
  void requestRebind() =>
      android.NotificationListenerService.requestRebind(_component);

  void openAccessSettings() => _start(
    android.Intent.new$3(
      android.Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS,
    ),
  );

  void requestBatteryExemption() => _start(
    android.Intent.new$4(
      android.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
      android.Uri.parse(
        'package:${_ctx.packageName!.toDartString()}'.toJString(),
      ),
    ),
  );

  void _start(android.Intent intent) {
    intent.addFlags(android.Intent.FLAG_ACTIVITY_NEW_TASK);
    _ctx.startActivity(intent);
  }
}
