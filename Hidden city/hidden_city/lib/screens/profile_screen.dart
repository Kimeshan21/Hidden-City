import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/hidden_city_theme.dart';
import '../widgets/hc_gradient_background.dart';
import 'post_rules_screen.dart';
import 'my_posts_screen.dart';
import 'admin_moderation_screen.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _signingOut = false;
  bool _loadingRole = true;
  String _role = 'user';
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _loadProfileFlags();
  }

  Future<void> _loadProfileFlags() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    try {
      final row = await Supabase.instance.client
          .from('profiles')
          .select('role,is_verified')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _role = row?['role'] as String? ?? 'user';
        _isVerified = row?['is_verified'] == true;
        _loadingRole = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingRole = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await AuthService.signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not sign out. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final metadata = user?.userMetadata ?? const <String, dynamic>{};
    final displayName = (metadata['display_name'] as String?)?.trim();
    final username = (metadata['username'] as String?)?.trim();
    final email = user?.email ?? 'No email available';
    final name = displayName == null || displayName.isEmpty
        ? (username == null || username.isEmpty
              ? 'Hidden City explorer'
              : username)
        : displayName;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        flexibleSpace: const HCBarBackground(),
        title: const Text('Your Profile'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 20),
            Center(
              child: CircleAvatar(
                radius: 46,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 46,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF073B45),
                    ),
                  ),
                ),
                if (_isVerified) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.verified, color: Colors.lightBlue, size: 22),
                ],
              ],
            ),
            if (username != null && username.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '@$username',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: HC.ocean,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              email,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2B4F58),
              ),
            ),
            const SizedBox(height: 28),
            Card(
              child: Column(
                children: [
                  const ListTile(
                    leading: Icon(Icons.explore_outlined),
                    title: Text('Discover your city'),
                    subtitle: Text('Find places shared by the community.'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.edit_note),
                    title: const Text('My posts'),
                    subtitle: const Text(
                      'Edit your places and see how many edits are left.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MyPostsScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(Icons.verified_user_outlined),
                    title: Text('Account'),
                    subtitle: Text(
                      'Signed in with Hidden City authentication.',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.policy_outlined),
                    title: const Text('Posting Rules & Regulations'),
                    subtitle: const Text(
                      'Review what you can and cannot post.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PostRulesScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!_loadingRole && _role == 'admin') ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: const Text('Administrator moderation'),
                  subtitle: const Text(
                    'Review, approve or reject submitted discoveries.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AdminModerationScreen(),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: _signingOut ? null : _signOut,
              icon: _signingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout),
              label: Text(_signingOut ? 'Signing out...' : 'Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
