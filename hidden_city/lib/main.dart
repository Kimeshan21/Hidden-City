import 'package:flutter/material.dart';

import 'errors/error_handler.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ErrorHandler.initialize();
  await SupabaseService.initialize();

  runApp(const HiddenCityApp());
}

class HiddenCityApp extends StatelessWidget {
  const HiddenCityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hidden City',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
