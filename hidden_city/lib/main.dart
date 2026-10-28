import 'package:flutter/material.dart';

import 'errors/error_handler.dart';
import 'screens/auth_gate.dart';
import 'services/supabase_service.dart';
import 'theme/hidden_city_theme.dart';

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
      theme: buildHiddenCityTheme(),
      home: const AuthGate(),
    );
  }
}
