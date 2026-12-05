import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/pipeline/sensitive_check.dart';
import '../../core/widgets/app_avatar.dart';
import '../view_models/settings_view_model.dart';

class BlocklistScreen extends StatelessWidget {
  const BlocklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();
    final theme = Theme.of(context);
    final added = vm.settings.blockedAdditions.toList()..sort();
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Finance blocklist')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'Notifications from these apps are never logged, never sent to OpenRouter '
            'and never touched. OTP and transaction messages from any app are '
            'skipped too.',
            style: muted,
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('Built in'),
              subtitle: Text(
                '${defaultFinanceBlocklist.length} banking, UPI and investing apps',
              ),
              shape: const Border(),
              children: [
                for (final pkg in defaultFinanceBlocklist)
                  ListTile(
                    dense: true,
                    title: Text(vm.label(pkg)),
                    trailing: const Icon(Icons.lock, size: 18),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Added by you', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (added.isEmpty) Text('Nothing yet.', style: muted),
          for (final pkg in added)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: AppAvatar(
                appName: vm.label(pkg),
                size: 36,
                circle: true,
              ),
              title: Text(vm.label(pkg)),
              trailing: IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => vm.unblock(pkg),
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add an app'),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => ChangeNotifierProvider.value(
                value: vm,
                child: const _AppPicker(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppPicker extends StatefulWidget {
  const _AppPicker();

  @override
  State<_AppPicker> createState() => _AppPickerState();
}

class _AppPickerState extends State<_AppPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final vm = context.read<SettingsViewModel>();
    final blocked = {
      ...defaultFinanceBlocklist,
      ...vm.settings.blockedAdditions,
    };
    final apps = vm.apps
        .where((a) => !blocked.contains(a.packageName))
        .where((a) => a.label.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchBar(
              hintText: 'Search apps',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (q) => setState(() => _q = q),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: apps.length,
              itemBuilder: (context, i) => ListTile(
                leading: AppAvatar(
                  appName: apps[i].label,
                  size: 36,
                  circle: true,
                ),
                title: Text(apps[i].label),
                onTap: () {
                  vm.block(apps[i].packageName);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
