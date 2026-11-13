import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/discovery.dart';
import '../theme/hidden_city_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DiscoveryCard extends StatelessWidget {
  const DiscoveryCard({
    super.key,
    required this.discovery,
    this.showRecency = false,
  });

  final Discovery discovery;
  final bool showRecency;

  @override
  Widget build(BuildContext context) {
    final category = discovery.categoryName ?? 'Hidden gem';
    final location = discovery.locationName ?? discovery.address;
    final date = DateFormat('d MMM, h:mm a').format(discovery.lastConfirmedAt.toLocal());

    final accent = HC.accentFor(category);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (discovery.imagePath != null && discovery.imagePath!.trim().isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  Supabase.instance.client.storage
                      .from('post-images')
                      .getPublicUrl(discovery.imagePath!),
                  width: double.infinity,
                  height: 190,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 190,
                    width: double.infinity,
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image_outlined, size: 36),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_categoryIcon(category), color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(discovery.title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(category, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: accent, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                if (showRecency) const Icon(Icons.schedule, size: 17, color: HC.amber),
              ],
            ),
            if (discovery.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(discovery.description, maxLines: 3, overflow: TextOverflow.ellipsis),
            ],
            if (location != null && location.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 17, color: HC.orange),
                  const SizedBox(width: 5),
                  Expanded(child: Text(location, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall)),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.update, size: 16, color: HC.teal),
                const SizedBox(width: 6),
                Expanded(child: Text('Last confirmed $date', style: Theme.of(context).textTheme.bodySmall)),
                if (discovery.authorName != null && discovery.authorName!.trim().isNotEmpty)
                  Text('by ${discovery.authorName!}', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('food') || normalized.contains('drink')) return Icons.restaurant;
    if (normalized.contains('market')) return Icons.storefront;
    if (normalized.contains('park') || normalized.contains('nature')) return Icons.park;
    if (normalized.contains('animal') || normalized.contains('wildlife')) return Icons.pets;
    if (normalized.contains('activit')) return Icons.local_activity;
    return Icons.place;
  }
}
