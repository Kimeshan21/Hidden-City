import 'package:flutter/material.dart';

import 'explore_map_screen.dart';

/// The Home tab intentionally opens on the interactive Durban map.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const ExploreMapScreen();
}
