import 'package:material_ui/material_ui.dart';

import '../../../data/models/app_settings.dart';
import '../../../data/models/installed_app.dart';
import '../../../data/models/persona.dart';
import '../../../data/repositories/persona_repository.dart';
import '../../../data/repositories/settings_repository.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._settingsRepo, this._personaRepo) {
    load();
  }

  final SettingsRepository _settingsRepo;
  final PersonaRepository _personaRepo;

  AppSettings settings = const AppSettings();
  Persona? persona;
  List<InstalledApp>? _apps;
  String query = '';

  /// Installed apps, loaded on first use (a few hundred JNI calls).
  List<InstalledApp> get apps => _apps ??= _settingsRepo.installedApps();

  /// Selected apps first, then the rest; both alphabetical. Filtered by [query].
  List<InstalledApp> get filteredApps {
    final q = query.toLowerCase();
    final matching = apps.where((a) => a.label.toLowerCase().contains(q));
    return [
      ...matching.where((a) => settings.stances.containsKey(a.packageName)),
      ...matching.where((a) => !settings.stances.containsKey(a.packageName)),
    ];
  }

  String label(String packageName) => _settingsRepo.appLabel(packageName);

  Future<void> load() async {
    settings = await _settingsRepo.load();
    persona = await _personaRepo.latest();
    notifyListeners();
  }

  Future<void> _update(AppSettings s) async {
    settings = s;
    notifyListeners();
    await _settingsRepo.save(s);
  }

  void search(String q) {
    query = q;
    notifyListeners();
  }

  Future<void> setStance(String packageName, Stance? stance) => _update(
    settings.copyWith(
      stances: {...settings.stances}
        ..remove(packageName)
        ..addAll({packageName: ?stance}),
    ),
  );

  Future<void> block(String packageName) => _update(
    settings.copyWith(
      blockedAdditions: {...settings.blockedAdditions, packageName},
    ),
  );

  Future<void> unblock(String packageName) => _update(
    settings.copyWith(
      blockedAdditions: {...settings.blockedAdditions}..remove(packageName),
    ),
  );

  /// Default window 22:00 to 07:00 when first switched on.
  Future<void> setQuietHoursEnabled(bool on) => _update(
    settings.copyWith(
      quietHours: () =>
          on ? const QuietHours(start: 22 * 60, end: 7 * 60) : null,
    ),
  );

  Future<void> setQuietStart(TimeOfDay t) => _update(
    settings.copyWith(
      quietHours: () =>
          settings.quietHours!.copyWith(start: t.hour * 60 + t.minute),
    ),
  );

  Future<void> setQuietEnd(TimeOfDay t) => _update(
    settings.copyWith(
      quietHours: () =>
          settings.quietHours!.copyWith(end: t.hour * 60 + t.minute),
    ),
  );

  Future<void> setRemoveFromTray(bool on) =>
      _update(settings.copyWith(removeFromTray: on));

  Future<void> setFollowSystemTheme(bool on) =>
      _update(settings.copyWith(followSystemTheme: on));
}
