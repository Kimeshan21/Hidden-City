import 'package:flutter/material.dart';

import '../models/discovery.dart';
import '../theme/hidden_city_theme.dart';
import '../repositories/discovery_repository.dart';
import '../services/supabase_service.dart';
import '../widgets/hc_gradient_background.dart';
import '../widgets/discovery_card.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final _searchController = TextEditingController();
  List<Discovery> _discoveries = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDiscoveries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDiscoveries() async {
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
        _discoveries = results;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Discoveries could not be loaded. Please try again.';
      });
    }
  }

  List<Discovery> get _filteredDiscoveries {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _discoveries;

    return _discoveries
        .where(
          (item) =>
              item.title.toLowerCase().contains(query) ||
              item.description.toLowerCase().contains(query) ||
              (item.categoryName ?? '').toLowerCase().contains(query) ||
              (item.locationName ?? '').toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredDiscoveries;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        flexibleSpace: const HCBarBackground(),
        title: const Text('Discover'),
        actions: [
          IconButton(
            tooltip: 'Refresh discoveries',
            onPressed: _loading ? null : _loadDiscoveries,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: TextField(
                controller: _searchController,
                style: HC.fieldText,
                cursorColor: HC.ocean,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search places, categories, or details',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? _MessageState(
                      icon: Icons.cloud_off_outlined,
                      title: 'Something went wrong',
                      message: _error!,
                      actionLabel: 'Try again',
                      onAction: _loadDiscoveries,
                    )
                  : results.isEmpty
                  ? _MessageState(
                      icon: Icons.travel_explore,
                      title: _discoveries.isEmpty
                          ? 'Your next favourite place is waiting'
                          : 'No matching places',
                      message: _discoveries.isEmpty
                          ? 'Approved community discoveries will appear here.'
                          : 'Try another search term.',
                      actionLabel: _discoveries.isEmpty ? 'Refresh' : null,
                      onAction: _discoveries.isEmpty ? _loadDiscoveries : null,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadDiscoveries,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            DiscoveryCard(discovery: results[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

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
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
