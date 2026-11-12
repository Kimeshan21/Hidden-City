import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Database RLS and public.is_admin() enforce authorization; this screen is
/// not an authorization boundary by itself.
class AdminModerationScreen extends StatefulWidget {
  const AdminModerationScreen({super.key});
  @override
  State<AdminModerationScreen> createState() => _AdminModerationScreenState();
}

class _AdminModerationScreenState extends State<AdminModerationScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _posts = [];
  SupabaseClient get _client => Supabase.instance.client;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final rows = await _client.from('posts').select(
        'id,user_id,title,description,location_name,detected_address,latitude,longitude,'
        'pedestrian_access_detected,pedestrian_access_confirmed,created_at',
      ).eq('status', 'pending').order('created_at');
      if (!mounted) return;
      setState(() {
        _posts = (rows as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'Could not load the moderation queue. Confirm your administrator role and database migration.'; });
    }
  }

  Future<void> _moderate(Map<String, dynamic> post, bool approve) async {
    final controller = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(approve ? 'Approve post?' : 'Reject post?'),
        content: TextField(controller: controller, minLines: 2, maxLines: 4,
          decoration: InputDecoration(
            labelText: approve ? 'Review note (optional)' : 'Reason for rejection (required)',
            border: const OutlineInputBorder(),
          )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final value = controller.text.trim();
            if (!approve && value.length < 5) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Provide a rejection reason of at least 5 characters.')));
              return;
            }
            Navigator.pop(dialogContext, value);
          }, child: Text(approve ? 'Approve' : 'Reject')),
        ],
      ),
    );
    controller.dispose();
    if (note == null) return;
    var adminAccessConfirmed = false;
    if (approve) {
      adminAccessConfirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Confirm pedestrian access'),
          content: const Text('Have you independently checked that a person can reach the actual place using a clear, lawful pedestrian route, and that the entrance is not private, restricted, or hazardous? Map data alone cannot establish current safety.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Not confirmed')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Yes, verified')),
          ],
        ),
      ) ?? false;
      if (!adminAccessConfirmed) return;
    }
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('Sign in again to moderate posts.');
      final updated = await _client.from('posts').update({
        'status': approve ? 'approved' : 'rejected',
        'moderation_note': note.isEmpty ? null : note,
        'moderated_by': userId,
        'moderated_at': DateTime.now().toUtc().toIso8601String(),
        if (approve) 'admin_pedestrian_access_confirmed': adminAccessConfirmed,
      }).eq('id', post['id'] as String).eq('status', 'pending').select('id').maybeSingle();

      // Do not report success if the post was already moderated or RLS blocked it.
      if (updated == null) {
        throw Exception('This post is no longer pending, or your administrator permissions do not allow this action. Refresh the queue.');
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(approve ? 'Post approved and published.' : 'Post rejected.')));
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Moderation failed: $error')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Post moderation'), actions: [
      IconButton(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh), tooltip: 'Refresh queue'),
    ]),
    body: _loading ? const Center(child: CircularProgressIndicator())
      : _error != null ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)))
      : _posts.isEmpty ? const Center(child: Text('No posts are waiting for review.'))
      : ListView.builder(
        padding: const EdgeInsets.all(12), itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          final isOwnPost = post['user_id'] == _client.auth.currentUser?.id;
          final detected = post['pedestrian_access_detected'] == true;
          final confirmed = post['pedestrian_access_confirmed'] == true;
          return Card(margin: const EdgeInsets.only(bottom: 12), child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${post['title'] ?? 'Untitled'}', style: Theme.of(context).textTheme.titleLarge),
              if (isOwnPost) ...[
                const SizedBox(height: 6),
                const Text('Your own submission • another administrator must review this post.', style: TextStyle(color: Colors.orange)),
              ],
              const SizedBox(height: 6),
              Text('${post['location_name'] ?? 'Location missing'}'),
              Text('${post['detected_address'] ?? 'Address not detected'}'),
              const SizedBox(height: 8), Text('${post['description'] ?? ''}'),
              const SizedBox(height: 8),
              Text('Coordinates: ${post['latitude']}, ${post['longitude']}'),
              Text('Pedestrian infrastructure detected: ${detected ? 'yes' : 'no'}'),
              Text('Submitter checked real-world access: ${confirmed ? 'yes' : 'no'}'),
              const SizedBox(height: 12),
              if (!isOwnPost) Wrap(spacing: 8, children: [
                FilledButton.icon(onPressed: () => _moderate(post, true), icon: const Icon(Icons.check_circle_outline), label: const Text('Approve')),
                OutlinedButton.icon(onPressed: () => _moderate(post, false), icon: const Icon(Icons.block_outlined), label: const Text('Reject')),
              ]),
            ]),
          ));
        },
      ),
  );
}
}
