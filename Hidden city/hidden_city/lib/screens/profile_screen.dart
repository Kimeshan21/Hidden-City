import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
  String? _avatarUrl;
  bool _uploadingAvatar = false;
  final ImagePicker _imagePicker = ImagePicker();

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
          .select('role,is_verified,avatar_url')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _role = row?['role'] as String? ?? 'user';
        _isVerified = row?['is_verified'] == true;
        _avatarUrl = row?['avatar_url'] as String?;
        _loadingRole = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingRole = false);
    }
  }


  String? _avatarStoragePath(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) return null;
    final uri = Uri.tryParse(avatarUrl);
    if (uri == null) return null;
    final segments = uri.pathSegments;
    final bucketIndex = segments.indexOf('avatars');
    if (bucketIndex < 0 || bucketIndex == segments.length - 1) return null;
    return segments.skip(bucketIndex + 1).join('/');
  }

  Future<void> _changeAvatar() async {
    final user = AuthService.currentUser;
    if (user == null || _uploadingAvatar) return;

    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (image == null || !mounted) return;

      final extension = image.name.split('.').last.toLowerCase();
      const mimeTypes = {
        'jpg': 'image/jpeg',
        'jpeg': 'image/jpeg',
        'png': 'image/png',
        'webp': 'image/webp',
      };
      final contentType = mimeTypes[extension];
      if (contentType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please choose a JPG, PNG or WebP image.')),
        );
        return;
      }

      final bytes = await image.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photos must be 5 MB or smaller.')),
        );
        return;
      }

      final shouldUpload = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Use this profile photo?'),
          content: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              bytes,
              height: 220,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Choose another'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save photo'),
            ),
          ],
        ),
      );
      if (shouldUpload != true || !mounted) return;

      setState(() => _uploadingAvatar = true);
      final oldAvatarUrl = _avatarUrl;
      final path = '${user.id}/avatar_${DateTime.now().microsecondsSinceEpoch}.$extension';

      try {
        await Supabase.instance.client.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            cacheControl: '3600',
            contentType: contentType,
            upsert: false,
          ),
        );

        final publicUrl = Supabase.instance.client.storage
            .from('avatars')
            .getPublicUrl(path);

        await Supabase.instance.client
            .from('profiles')
            .update({
              'avatar_url': publicUrl,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('id', user.id);

        final oldPath = _avatarStoragePath(oldAvatarUrl);
        if (oldPath != null && oldPath != path) {
          try {
            await Supabase.instance.client.storage.from('avatars').remove([oldPath]);
          } catch (_) {
            // The profile now points to the new photo; an old file can be
            // cleaned up later without interrupting the successful update.
          }
        }

        if (!mounted) return;
        setState(() => _avatarUrl = publicUrl);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo updated.')),
        );
      } catch (_) {
        // Avoid leaving an uploaded but unreferenced file if the profile
        // update failed.
        try {
          await Supabase.instance.client.storage.from('avatars').remove([path]);
        } catch (_) {}
        rethrow;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update your profile photo. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  Future<void> _removeAvatar() async {
    final user = AuthService.currentUser;
    if (user == null || _avatarUrl == null || _uploadingAvatar) return;

    setState(() => _uploadingAvatar = true);
    try {
      final oldPath = _avatarStoragePath(_avatarUrl);
      await Supabase.instance.client
          .from('profiles')
          .update({
            'avatar_url': null,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', user.id);

      if (oldPath != null) {
        try {
          await Supabase.instance.client.storage.from('avatars').remove([oldPath]);
        } catch (_) {
          // Removing the database reference is the important part. A stale
          // storage object does not affect the user's profile.
        }
      }

      if (!mounted) return;
      setState(() => _avatarUrl = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo removed.')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not remove your profile photo. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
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
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        backgroundImage: _avatarUrl == null
                            ? null
                            : NetworkImage(_avatarUrl!),
                        onBackgroundImageError: _avatarUrl == null
                            ? null
                            : (_, _) {
                                if (mounted) setState(() => _avatarUrl = null);
                              },
                        child: _avatarUrl == null
                            ? Icon(
                                Icons.person,
                                size: 52,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              )
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Material(
                          color: HC.teal,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _uploadingAvatar ? null : _changeAvatar,
                            child: Padding(
                              padding: const EdgeInsets.all(9),
                              child: _uploadingAvatar
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _uploadingAvatar ? null : _changeAvatar,
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(_avatarUrl == null ? 'Add profile photo' : 'Change photo'),
                  ),
                  if (_avatarUrl != null)
                    TextButton(
                      onPressed: _uploadingAvatar ? null : _removeAvatar,
                      child: const Text('Remove photo'),
                    ),
                ],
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
