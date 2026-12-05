import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../digest/view_models/digest_view_model.dart';
import '../digest/views/digest_screen.dart';
import '../home/view_models/home_view_model.dart';
import '../home/views/home_screen.dart';
import '../settings/view_models/settings_view_model.dart';
import '../settings/views/settings_screen.dart';

/// Bottom navigation. The selected tab is a provided `ValueNotifier<int>` so
/// screens (e.g. Home's "Choose apps") can switch tabs.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ValueNotifier(0)),
      ChangeNotifierProvider(create: (c) => HomeViewModel(c.read(), c.read())),
      ChangeNotifierProvider(create: (c) => DigestViewModel(c.read())),
      ChangeNotifierProvider(
        create: (c) => SettingsViewModel(c.read(), c.read()),
      ),
    ],
    child: const _Tabs(),
  );
}

class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<ValueNotifier<int>>();
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: tab.value,
          children: const [HomeScreen(), DigestScreen(), SettingsScreen()],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerTheme.color!),
          ),
        ),
        child: NavigationBar(
          selectedIndex: tab.value,
          onDestinationSelected: (i) {
            tab.value = i;
            switch (i) {
              case 0:
                context.read<HomeViewModel>().load();
              case 1:
                context.read<DigestViewModel>().load();
              case 2:
                context.read<SettingsViewModel>().load();
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.inbox_outlined),
              label: 'Digest',
            ),
            NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
