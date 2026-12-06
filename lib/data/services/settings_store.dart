import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

/// Settings in Android SharedPreferences. Read by the UI and by the headless
/// listener isolate, so every load reloads from disk to pick up changes.
class SettingsStore {
  static const _stances = 'stances';
  static const _blocked = 'blocked_additions';
  static const _quietStart = 'quiet_start';
  static const _quietEnd = 'quiet_end';
  static const _followSystem = 'follow_system_theme';
  static const _removeFromTray = 'remove_from_tray';

  Future<AppSettings> load() async {
    final p = await SharedPreferences.getInstance();
    await p.reload();
    final start = p.getInt(_quietStart);
    final end = p.getInt(_quietEnd);
    return AppSettings(
      stances: {
        for (final e
            in (jsonDecode(p.getString(_stances) ?? '{}') as Map).entries)
          e.key as String: Stance.values.byName(e.value as String),
      },
      blockedAdditions: (p.getStringList(_blocked) ?? const []).toSet(),
      quietHours: start == null || end == null
          ? null
          : QuietHours(start: start, end: end),
      followSystemTheme: p.getBool(_followSystem) ?? false,
      removeFromTray: p.getBool(_removeFromTray) ?? true,
    );
  }

  Future<void> save(AppSettings s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _stances,
      jsonEncode(s.stances.map((k, v) => MapEntry(k, v.name))),
    );
    await p.setStringList(_blocked, s.blockedAdditions.toList());
    if (s.quietHours case final q?) {
      await p.setInt(_quietStart, q.start);
      await p.setInt(_quietEnd, q.end);
    } else {
      await p.remove(_quietStart);
      await p.remove(_quietEnd);
    }
    await p.setBool(_followSystem, s.followSystemTheme);
    await p.setBool(_removeFromTray, s.removeFromTray);
  }
}
