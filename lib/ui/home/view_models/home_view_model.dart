import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../data/models/decision.dart';
import '../../../data/models/service_health.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../data/repositories/settings_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repo, this._settings) {
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    // ponytail: the log is written from the listener isolate, so poll while open.
    // Swap for a change stream if 5s ever feels stale.
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => load());
    _onResume();
  }

  final NotificationRepository _repo;
  final SettingsRepository _settings;
  late final AppLifecycleListener _lifecycle;
  late final Timer _timer;

  ServiceHealth? health;
  Map<Verdict, int> counts = const {};
  int selectedApps = 0;
  bool removing = true;

  int get received => counts.values.fold(0, (a, b) => a + b);
  int count(Verdict v) => counts[v] ?? 0;

  void _onResume() {
    _repo.ensureBound();
    load();
  }

  Future<void> load() async {
    health = await _repo.health();
    counts = await _repo.todayCounts();
    final settings = await _settings.load();
    selectedApps = settings.stances.length;
    removing = settings.removeFromTray;
    notifyListeners();
  }

  void openAccessSettings() => _repo.openAccessSettings();
  void requestBatteryExemption() => _repo.requestBatteryExemption();

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }
}
