import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../shell/app_shell.dart';
import '../view_models/persona_view_model.dart';

class PersonaScreen extends StatelessWidget {
  const PersonaScreen({super.key, this.firstRun = false});

  /// After onboarding: saving opens the app instead of going back.
  final bool firstRun;

  /// Generates a fresh persona from the stored answers.
  static Widget generate({bool firstRun = false}) => ChangeNotifierProvider(
    create: (c) => PersonaViewModel(c.read())..generate(),
    child: PersonaScreen(firstRun: firstRun),
  );

  /// Edits the saved persona; "Rewrite" regenerates it from all answers.
  static Widget edit() => ChangeNotifierProvider(
    create: (c) => PersonaViewModel(c.read())..loadLatest(),
    child: const PersonaScreen(),
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PersonaViewModel>();
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: firstRun
          ? null
          : AppBar(
              actions: [
                TextButton.icon(
                  onPressed: vm.generating ? null : vm.generate,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Rewrite'),
                ),
              ],
            ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text('Your persona', style: theme.textTheme.headlineLarge),
              Text(
                'Doorman judges notifications with these rules. Edit anything that is off.',
                style: muted,
              ),
              if (vm.error != null)
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: ListTile(
                    textColor: theme.colorScheme.onErrorContainer,
                    title: Text(vm.error!),
                    trailing: TextButton(
                      onPressed: vm.generate,
                      child: const Text('Try again'),
                    ),
                  ),
                ),
              Expanded(
                child: vm.generating
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 16,
                        children: [
                          const CircularProgressIndicator(),
                          Text('Writing your persona…', style: muted),
                        ],
                      )
                    : TextField(
                        controller: vm.text,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: const InputDecoration(
                          hintText: '- Only show deals over 30% off\n- Always show deliveries',
                        ),
                      ),
              ),
              FilledButton(
                onPressed: vm.canSave
                    ? () async {
                        await vm.save();
                        if (!context.mounted) return;
                        if (firstRun) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute<void>(
                              builder: (_) => const AppShell(),
                            ),
                            (_) => false,
                          );
                        } else {
                          Navigator.of(context).pop();
                        }
                      }
                    : null,
                child: Text(firstRun ? 'Save and continue' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
