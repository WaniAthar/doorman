import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/models/app_settings.dart';
import '../../onboarding/view_models/onboarding_view_model.dart';
import '../../onboarding/views/onboarding_screen.dart';
import '../../persona/views/persona_screen.dart';
import '../view_models/settings_view_model.dart';
import 'apps_screen.dart';
import 'blocklist_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Pushes [page] with this tab's view model, so changes show up here too.
  static void open(BuildContext context, Widget page) {
    final vm = context.read<SettingsViewModel>();
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) =>
                ChangeNotifierProvider.value(value: vm, child: page),
          ),
        )
        .then((_) => vm.load());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();
    final s = vm.settings;
    final theme = Theme.of(context);
    final q = s.quietHours;
    String time(int m) =>
        MaterialLocalizations.of(context)
            .formatTimeOfDay(_tod(m))
            .toLowerCase();
    final counts = {
      for (final st in Stance.values)
        st: s.stances.values.where((v) => v == st).length,
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Text('Settings', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 20),
        const _Header('Apps'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.apps),
                title: const Text('Choose apps'),
                subtitle: Text(
                  s.stances.isEmpty
                      ? 'None yet. Doorman ignores apps you don\'t pick.'
                      : '${counts[Stance.filter]} filtered · '
                            '${counts[Stance.digestAll]} digest all · '
                            '${counts[Stance.neverTouch]} never touched',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(context, const AppsScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Finance blocklist'),
                subtitle: Text(
                  'Never read or sent anywhere · '
                  '${s.blockedAdditions.length} added by you',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(context, const BlocklistScreen()),
              ),
            ],
          ),
        ),
        const _Header('Filtering'),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.notifications_off_outlined),
            title: const Text('Remove from notification panel'),
            subtitle: const Text(
              'Digested and dismissed notifications leave the panel. '
              'They stay in Digest.',
            ),
            value: s.removeFromTray,
            onChanged: vm.setRemoveFromTray,
          ),
        ),
        const _Header('Your taste'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(
                  vm.persona == null
                      ? 'Persona'
                      : 'Persona · v${vm.persona!.version}',
                ),
                subtitle: Text(
                  vm.persona?.text ?? 'Not written yet',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(context, PersonaScreen.edit()),
              ),
              ListTile(
                leading: const Icon(Icons.style_outlined),
                title: const Text('Re-run calibration'),
                subtitle: const Text(
                  'Swipe the sample cards again and rewrite the persona',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(
                  context,
                  ChangeNotifierProvider(
                    create: (c) => OnboardingViewModel(c.read())..acceptIntro(),
                    child: const OnboardingScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const _Header('Schedule'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.bedtime_outlined),
                title: const Text('Quiet hours'),
                subtitle: const Text(
                  'Everything goes to digest, except calls and messages',
                ),
                value: q != null,
                onChanged: vm.setQuietHoursEnabled,
              ),
              if (q != null) ...[
                ListTile(
                  leading: const SizedBox(),
                  title: const Text('Starts'),
                  trailing: Text(
                    time(q.start),
                    style: theme.textTheme.labelLarge,
                  ),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: _tod(q.start),
                    );
                    if (t != null) vm.setQuietStart(t);
                  },
                ),
                ListTile(
                  leading: const SizedBox(),
                  title: const Text('Ends'),
                  trailing: Text(
                    time(q.end),
                    style: theme.textTheme.labelLarge,
                  ),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: _tod(q.end),
                    );
                    if (t != null) vm.setQuietEnd(t);
                  },
                ),
              ],
            ],
          ),
        ),
        const _Header('Appearance'),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Follow system theme'),
            subtitle: const Text('Off keeps Doorman dark'),
            value: s.followSystemTheme,
            onChanged: vm.setFollowSystemTheme,
          ),
        ),
      ],
    );
  }

  static TimeOfDay _tod(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
