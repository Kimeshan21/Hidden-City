import 'package:flutter/material.dart';

import '../models/discovery.dart';
import '../repositories/discovery_repository.dart';
import '../services/supabase_service.dart';
import '../widgets/hc_gradient_background.dart';
import '../widgets/discovery_card.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  List<Discovery> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    if (!SupabaseService.isInitialized) {
      setState(() {
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await DiscoveryRepository().fetchApprovedDiscoveries();
      if (!mounted) return;
      setState(() {
        _items = results;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'The feed could not be refreshed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        flexibleSpace: const HCBarBackground(),
        title: const Text('Local Feed'),
        actions: [
          IconButton(tooltip: 'Refresh feed', onPressed: _loading ? null : _loadFeed, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? _FeedMessage(icon: Icons.cloud_off_outlined, title: 'Feed unavailable', message: _error!, onRetry: _loadFeed)
                : _items.isEmpty
                    ? const _FeedMessage(
                        icon: Icons.dynamic_feed_outlined,
                        title: 'The city is quiet for now',
                        message: 'Newly approved discoveries will appear here as the community shares them.',
                      )
                    : RefreshIndicator(
                        onRefresh: _loadFeed,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          children: [
                            Text('Fresh finds from around the city', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 14),
                            for (final item in _items) ...[
                              DiscoveryCard(discovery: item, showRecency: true),
                              const SizedBox(height: 12),
                            ],
                          ],
                        ),
                      ),
      ),
    );
  }
}

class _FeedMessage extends StatelessWidget {
  const _FeedMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}
