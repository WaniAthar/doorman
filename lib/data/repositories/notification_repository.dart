import 'package:flutter/foundation.dart';

import '../models/decision.dart';
import '../models/notification_event.dart';
import '../models/service_health.dart';
import '../pipeline/decision_constants.dart';
import '../pipeline/decision_policy.dart';
import '../pipeline/persona_builder.dart';
import '../pipeline/sensitive_check.dart';
import '../services/decision_service.dart';
import '../services/settings_store.dart';
import '../services/database_service.dart';
import '../services/notification_listener_service.dart';

class NotificationRepository {
  NotificationRepository(
    this._db,
    this._listener,
    this._decider,
    this._settings,
  );

  final DatabaseService _db;
  final NotificationListenerService _listener;
  final DecisionService _decider;
  final SettingsStore _settings;

  /// Runs forever in the headless listener isolate.
  Future<void> runPipeline() async {
    await for (final e in _listener.events()) {
      try {
        await process(e);
      } catch (err, st) {
        // Never log notification text here.
        debugPrint('pipeline error for ${e.packageName}: $err\n$st');
      }
    }
  }

  /// Pipeline, in spec order: selected apps only; sensitive dropped before any
  /// network call; stance, always-show and quiet-hours rules; then the model.
  /// Settings are re-read per notification so changes apply immediately.
  /// Digest and dismiss are removed from the shade unless turned off in Settings.
  Future<void> process(NotificationEvent e) async {
    final settings = await _settings.load();
    final stance = settings.stances[e.packageName];
    if (stance == null) return;
    final blocklist = {
      ...defaultFinanceBlocklist,
      ...settings.blockedAdditions,
    };
    if (isSensitive(e.packageName, e.title, e.body, blocklist: blocklist)) {
      return;
    }
    final quiet = settings.quietHours?.contains(e.postedAt) ?? false;
    final rule = ruleVerdict(e, stance, quiet: quiet);
    final decision = rule != null
        ? Decision(event: e, verdict: rule)
        : await _ask(e);
    // Log first, then remove: if removal fails the notification is still on
    // screen, and if logging fails it is never removed. Nothing is lost.
    await _db.insertDecision(decision);
    if (removesFromTray(decision.verdict, enabled: settings.removeFromTray)) {
      _listener.remove(e.key);
    }
  }

  Future<Decision> _ask(NotificationEvent e) async {
    if (!_decider.configured) {
      return Decision(event: e, verdict: Verdict.observed);
    }
    // Re-read every time so persona edits apply to the next notification.
    final persona = await _db.latestPersona();
    final examples = pickExamples(await _db.examples(), e);
    ModelAnswer? answer;
    try {
      answer = await _decider.decide(
        state: buildState(e, persona: persona?.text ?? '', examples: examples),
        question: decisionQuestion,
        choices: decisionChoices,
      );
    } catch (err) {
      debugPrint(
        'decision failed for ${e.packageName}: $err',
      ); // falls back to digest
    }
    return Decision(
      event: e,
      verdict: verdictFor(answer),
      confidence: answer?.confidence,
      probabilities: answer == null
          ? null
          : {
              for (final p in answer.probabilities.entries)
                if (verdictKeys.containsKey(p.key))
                  verdictKeys[p.key]!: p.value,
            },
      personaVersion: persona?.version,
    );
  }

  Future<Map<Verdict, int>> todayCounts() {
    final now = DateTime.now();
    return _db.countsSince(DateTime(now.year, now.month, now.day));
  }

  Future<List<Decision>> last24h() =>
      _db.decisionsSince(DateTime.now().subtract(const Duration(hours: 24)));

  Future<ServiceHealth> health() async => ServiceHealth(
    accessGranted: _listener.accessGranted,
    listenerConnected: _listener.listenerConnected,
    batteryOptimized: !_listener.ignoringBatteryOptimizations,
    lastProcessedAt: await _db.lastPostedAt(),
  );

  /// Access granted but not bound usually means the OEM killed us.
  void ensureBound() {
    if (_listener.accessGranted && !_listener.listenerConnected) {
      _listener.requestRebind();
    }
  }

  void openAccessSettings() => _listener.openAccessSettings();
  void requestBatteryExemption() => _listener.requestBatteryExemption();
}
