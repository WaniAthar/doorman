import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/installed_app.dart';
import '../services/notification_listener_service.dart';
import '../services/settings_store.dart';

class SettingsRepository {
  SettingsRepository(this._store, this._listener) {
    load(); // fills followSystemTheme for the app root
  }

  final SettingsStore _store;
  final NotificationListenerService _listener;

  /// The app root rebuilds its theme mode from this.
  final followSystemTheme = ValueNotifier(false);

  Future<AppSettings> load() async {
    final s = await _store.load();
    followSystemTheme.value = s.followSystemTheme;
    return s;
  }

  Future<void> save(AppSettings s) async {
    await _store.save(s);
    followSystemTheme.value = s.followSystemTheme;
  }

  List<InstalledApp> installedApps() => _listener.installedApps();
  String appLabel(String packageName) => _listener.appLabel(packageName);
}
