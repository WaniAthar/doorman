import 'package:material_ui/material_ui.dart';

import '../../../data/models/decision.dart';
import '../../../data/pipeline/digest_filter.dart';
import '../../../data/repositories/notification_repository.dart';

class DigestViewModel extends ChangeNotifier {
  DigestViewModel(this._repo) {
    _lifecycle = AppLifecycleListener(onResume: load);
    load();
  }

  final NotificationRepository _repo;
  late final AppLifecycleListener _lifecycle;

  List<Decision> _all = const [];
  DigestFilter filter = DigestFilter.all;

  int get total => _all.length;

  /// App name -> its items; apps ordered by their newest item.
  Map<String, List<Decision>> get groups {
    final out = <String, List<Decision>>{};
    for (final d in _all.where((d) => matchesFilter(d, filter))) {
      out.putIfAbsent(d.event.appName, () => []).add(d);
    }
    return out;
  }

  Future<void> load() async {
    _all = await _repo.last24h();
    notifyListeners();
  }

  void setFilter(DigestFilter f) {
    filter = f;
    notifyListeners();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }
}
