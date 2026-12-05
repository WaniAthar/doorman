import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/models/app_settings.dart';
import '../../core/widgets/app_avatar.dart';
import '../view_models/settings_view_model.dart';

class AppsScreen extends StatelessWidget {
  const AppsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();
    final theme = Theme.of(context);
    final apps = vm.filteredApps;
    return Scaffold(
      appBar: AppBar(title: const Text('Choose apps')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchBar(
              hintText: 'Search apps',
              leading: const Icon(Icons.search),
              onChanged: vm.search,
              elevation: const WidgetStatePropertyAll(0),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: apps.length,
              itemBuilder: (context, i) {
                final app = apps[i];
                final stance = vm.settings.stances[app.packageName];
                return ListTile(
                  leading: AppAvatar(
                    appName: app.label,
                    size: 36,
                    circle: true,
                  ),
                  title: Text(app.label),
                  subtitle: Text(
                    stance?.description ?? 'Ignored',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: DropdownButton<Stance?>(
                    value: stance,
                    underline: const SizedBox(),
                    borderRadius: BorderRadius.circular(16),
                    onChanged: (s) => vm.setStance(app.packageName, s),
                    items: [
                      const DropdownMenuItem(child: Text('Off')),
                      for (final s in Stance.values)
                        DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
