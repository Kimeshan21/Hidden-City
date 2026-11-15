import 'dart:async';

import 'package:flutter/material.dart';

import '../services/logger_service.dart';
import '../services/supabase_service.dart';
import 'edit_post_screen.dart';

class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key, this.loadPosts});

  final Future<List<Map<String, dynamic>>> Function()? loadPosts;

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  List<Map<String, dynamic>> _posts = [];
  bool _loading = true;
  String? _error;
  bool _fetching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_fetching) return;
    _fetching = true;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await (widget.loadPosts ?? _fetchPosts)().timeout(
        const Duration(seconds: 15),
      );
      if (mounted) setState(() => _posts = rows);
    } on TimeoutException {
      if (mounted) {
        setState(
          () => _error =
              'Loading took too long. Check your connection and retry.',
        );
      }
    } catch (error, stackTrace) {
      AppLogger.error('Could not load own posts', error, stackTrace);
      if (mounted) {
        setState(() => _error = 'Could not load your posts. Please retry.');
      }
    } finally {
      _fetching = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<List<Map<String, dynamic>>> _fetchPosts() async {
    final client = SupabaseService.client;
    final user = client.auth.currentUser;
    if (user == null) throw StateError('Sign in to view your posts.');
    return await client
        .from('posts')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My posts'),
      actions: [
        IconButton(
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh posts',
        ),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!, textAlign: TextAlign.center),
                  TextButton(onPressed: _load, child: const Text('Retry')),
                ],
              ),
            ),
          )
        : _posts.isEmpty
        ? const Center(child: Text('You have not posted any places yet.'))
        : ListView.builder(
            itemCount: _posts.length,
            itemBuilder: (context, index) {
              final post = _posts[index];
              final count = post['edit_count'];
              final validCount = count is int && count >= 0 && count <= 3;
              final left = validCount ? 3 - count : null;
              return Card(
                child: ListTile(
                  title: Text(post['title'] as String? ?? 'Untitled post'),
                  subtitle: Text(
                    left == null
                        ? '${post['status']} · Editing is unavailable until the post editing update is enabled.'
                        : '${post['status']} · $left ${left == 1 ? 'edit' : 'edits'} left',
                  ),
                  trailing: TextButton.icon(
                    onPressed: left == null || left == 0
                        ? null
                        : () async {
                            final saved = await Navigator.of(context)
                                .push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) => EditPostScreen(post: post),
                                  ),
                                );
                            if (saved == true && mounted) await _load();
                          },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
              );
            },
          ),
  );
}
