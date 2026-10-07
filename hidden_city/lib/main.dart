import 'package:flutter/material.dart';

import 'errors/error_handler.dart';
import 'screens/explore_map_screen.dart';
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
      theme: ThemeData.dark(useMaterial3: true),
      home: const ExploreMapScreen(),
    );
  }
}
