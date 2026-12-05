import 'package:flutter/material.dart';
import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'screens/shell_screen.dart';
import 'services/local_data_repository.dart';
import 'services/local_storage_service.dart';
import 'state/app_state.dart';
import 'widgets/clearpath_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final repository = LocalDataRepository();
  final appState = AppState(repository: repository, storage: storage);
  await appState.bootstrap();

  runApp(ClearPathApp(appState: appState));
}

class ClearPathApp extends StatelessWidget {
  const ClearPathApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: appState,
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.buildTheme(),
        home: appState.initialized
            ? const ShellScreen()
            : const _SplashPlaceholder(),
      ),
    );
  }
}

class _SplashPlaceholder extends StatelessWidget {
  const _SplashPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      body: Center(
        child: ClearPathLogo(
          badgeSize: 52,
          fontSize: 24,
          subtitle: AppConfig.appSubtitle,
        ),
      ),
    );
  }
}
