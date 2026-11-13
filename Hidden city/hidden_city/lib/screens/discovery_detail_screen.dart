import 'package:flutter/material.dart';

import '../models/discovery.dart';
import '../widgets/discovery_card.dart';
import '../widgets/hc_gradient_background.dart';

class DiscoveryDetailScreen extends StatelessWidget {
  const DiscoveryDetailScreen({super.key, required this.discovery});

  final Discovery discovery;

  static Future<void> open(BuildContext context, Discovery discovery) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DiscoveryDetailScreen(discovery: discovery),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HCSoftBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          flexibleSpace: const HCBarBackground(),
          title: const Text('Full review'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: DiscoveryCard(discovery: discovery, expanded: true),
          ),
        ),
      ),
    );
  }
}
