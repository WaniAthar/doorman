import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/models/decision.dart';
import '../../../data/models/service_health.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/stat_tile.dart';
import '../view_models/home_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final health = vm.health;
    final theme = Theme.of(context);
    final verdicts = theme.extension<VerdictColors>()!;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dayHeader(DateTime.now()), style: muted),
                    Text('Today', style: theme.textTheme.headlineLarge),
                  ],
                ),
              ),
              if (health != null) _HealthChip(health),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                children: [
                  Expanded(
                    child: StatTile(label: 'Received', value: vm.received),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'Shown',
                      value: vm.count(Verdict.showNow),
                      color: verdicts.show,
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'Digested',
                      value: vm.count(Verdict.digest),
                      color: verdicts.digest,
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'Dismissed',
                      value: vm.count(Verdict.dismiss),
                      color: verdicts.dismiss,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (health != null && !health.accessGranted)
            _InfoCard(
              title: 'Doorman needs notification access',
              body:
                  'It reads notifications to learn what is worth a ping. '
                  'Finance and OTP notifications are never logged.',
              action: (
                'Grant access',
                context.read<HomeViewModel>().openAccessSettings,
              ),
            )
          else if (vm.selectedApps == 0)
            _InfoCard(
              title: 'Choose which apps to watch',
              body:
                  'Doorman ignores every app until you pick it. '
                  'Pick the noisy ones in Settings.',
              action: (
                'Choose apps',
                () => context.read<ValueNotifier<int>>().value = 2,
              ),
            )
          else
            _InfoCard(
              title: 'Watching ${vm.selectedApps} apps',
              body: vm.removing
                  ? 'Held-back notifications leave your panel and wait in Digest.'
                  : 'Verdicts are logged only. Removal is off in Settings.',
            ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body, this.action});

  final String title;
  final String body;
  final (String, VoidCallback)? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (action case (final label, final onPressed)) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onPressed, child: Text(label)),
            ],
          ],
        ),
      ),
    );
  }
}

class _HealthChip extends StatelessWidget {
  const _HealthChip(this.health);

  final ServiceHealth health;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = health.healthy ? scheme.primary : scheme.error;
    final last = health.lastProcessedAt;
    return ActionChip(
      avatar: Icon(Icons.circle, size: 10, color: color),
      label: Text(
        health.healthy
            ? 'Listening${last == null ? '' : ' · ${timeAgo(last)}'}'
            : 'Check service',
      ),
      labelStyle: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: color),
      backgroundColor: color.withValues(alpha: 0.14),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      visualDensity: VisualDensity.compact,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        // Hand the VM to the sheet so it updates while open.
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<HomeViewModel>(),
          child: const _HealthSheet(),
        ),
      ),
    );
  }
}

class _HealthSheet extends StatelessWidget {
  const _HealthSheet();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final h = vm.health!;
    final last = h.lastProcessedAt;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CheckTile(
            ok: h.accessGranted,
            title: 'Notification access',
            action: h.accessGranted ? null : ('Grant', vm.openAccessSettings),
          ),
          _CheckTile(ok: h.listenerConnected, title: 'Listener running'),
          _CheckTile(
            ok: !h.batteryOptimized,
            title: 'Battery optimization off',
            subtitle: h.batteryOptimized
                ? 'Android may stop Doorman in the background'
                : null,
            action: h.batteryOptimized
                ? ('Fix', vm.requestBatteryExemption)
                : null,
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Last notification processed'),
            subtitle: Text(last == null ? 'Never' : timeAgo(last)),
          ),
        ],
      ),
    );
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile({
    required this.ok,
    required this.title,
    this.subtitle,
    this.action,
  });

  final bool ok;
  final String title;
  final String? subtitle;
  final (String, VoidCallback)? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(
        ok ? Icons.check_circle : Icons.error_outline,
        color: ok ? scheme.primary : scheme.error,
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: action == null
          ? null
          : TextButton(onPressed: action!.$2, child: Text(action!.$1)),
    );
  }
}
