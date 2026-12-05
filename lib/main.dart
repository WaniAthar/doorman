import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/repositories/notification_repository.dart';
import 'data/repositories/persona_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/database_service.dart';
import 'data/services/decision_service.dart';
import 'data/services/llm_service.dart';
import 'data/services/notification_listener_service.dart';
import 'data/services/openrouter.dart';
import 'data/services/settings_store.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/onboarding/view_models/onboarding_view_model.dart';
import 'ui/onboarding/views/onboarding_screen.dart';
import 'ui/shell/app_shell.dart';

void main() {
  // Inter is bundled in assets/google_fonts: no runtime fetch, no late-loading layout jumps.
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(
    MultiProvider(
      providers: [
        Provider(
          create: (_) => DatabaseService(),
          dispose: (_, db) => db.close(),
        ),
        Provider(create: (_) => NotificationListenerService()),
        Provider(create: (_) => OpenRouter()),
        Provider(create: (_) => SettingsStore()),
        ProxyProvider2<
          SettingsStore,
          NotificationListenerService,
          SettingsRepository
        >(
          update: (_, store, listener, _) =>
              SettingsRepository(store, listener),
        ),
        ProxyProvider<OpenRouter, DecisionService>(
          update: (_, api, _) => DecisionService(api),
        ),
        ProxyProvider<OpenRouter, LlmService>(
          update: (_, api, _) => LlmService(api),
        ),
        ProxyProvider4<
          DatabaseService,
          NotificationListenerService,
          DecisionService,
          SettingsStore,
          NotificationRepository
        >(
          update: (_, db, listener, decider, settings, _) =>
              NotificationRepository(db, listener, decider, settings),
        ),
        ProxyProvider2<DatabaseService, LlmService, PersonaRepository>(
          update: (_, db, llm, _) => PersonaRepository(db, llm),
        ),
      ],
      child: const DoormanApp(),
    ),
  );
}

/// Started by DoormanListenerService in a headless FlutterEngine. Runs without the UI.
@pragma('vm:entry-point')
Future<void> listenerMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationRepository(
    DatabaseService(),
    NotificationListenerService(),
    DecisionService(OpenRouter()),
    SettingsStore(),
  ).runPipeline();
}

class DoormanApp extends StatefulWidget {
  const DoormanApp({super.key});

  @override
  State<DoormanApp> createState() => _DoormanAppState();
}

class _DoormanAppState extends State<DoormanApp> {
  // Created once: rebuilding for a theme change must not re-run the gate.
  late final _persona = context.read<PersonaRepository>().latest();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: context.read<SettingsRepository>().followSystemTheme,
    builder: (context, followSystem, _) => MaterialApp(
      title: 'Doorman',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: followSystem ? ThemeMode.system : ThemeMode.dark,
      home: FutureBuilder(
        future: _persona,
        builder: (context, snap) => switch (snap) {
          AsyncSnapshot(connectionState: ConnectionState.done, data: null) =>
            ChangeNotifierProvider(
              create: (c) => OnboardingViewModel(c.read()),
              child: const OnboardingScreen(),
            ),
          AsyncSnapshot(connectionState: ConnectionState.done) =>
            const AppShell(),
          _ => const Scaffold(),
        },
      ),
    ),
  );
}
