import 'package:flutter/material.dart';
import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'screens/web_shell_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ClearPathApp());
}

class ClearPathApp extends StatelessWidget {
  const ClearPathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(),
      home: const WebShellScreen(),
    );
  }
}
