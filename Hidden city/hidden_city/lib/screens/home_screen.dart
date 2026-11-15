import 'package:flutter/material.dart';

import 'explore_map_screen.dart';

/// The Home tab intentionally opens on the interactive Durban map.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  Widget build(BuildContext context) => ExploreMapScreen(isActive: isActive);
}
