import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';
import 'post_rules_screen.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  File? _image;
  bool _submitting = false;
  bool _rulesAccepted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showRules());
  }

  Future<void> _showRules() async {
    if (!mounted) return;
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Before you post'),
        content: const Text('Share genuine local discoveries and only images you have permission to use. Do not post harassment, hate, private information, illegal or dangerous activity, spam, or misleading content. Posts are reviewed before appearing publicly.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PostRulesScreen()));
            },
            child: const Text('Read all rules'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('I understand'),
          ),
        ],
      ),
    );
    if (mounted && accepted == true) setState(() => _rulesAccepted = true);
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2000,
    );
    if (picked != null && mounted) setState(() => _image = File(picked.path));
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  String? _coordinate(String? value, double min, double max) {
    final parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < min || parsed > max) {
      return 'Enter a valid value between $min and $max';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_rulesAccepted) {
      await _showRules();
      if (!_rulesAccepted) return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose an image for your post.')),
      );
      return;
    }
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in before posting.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final client = SupabaseService.client;
      final post = await client.from('posts').insert({
        'user_id': user.id,
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'location_name': _location.text.trim(),
        'latitude': double.parse(_latitude.text.trim()),
        'longitude': double.parse(_longitude.text.trim()),
        'status': 'pending',
      }).select('id').single();

      final postId = post['id'] as String;
      final extension = _image!.path.split('.').last.toLowerCase();
      final safeExtension = <String>{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)
          ? extension
          : 'jpg';
      final storagePath = '${user.id}/$postId-${DateTime.now().millisecondsSinceEpoch}.$safeExtension';

      await client.storage.from('post-images').upload(
        storagePath,
        _image!,
        fileOptions: FileOptions(
          contentType: safeExtension == 'png'
              ? 'image/png'
              : safeExtension == 'webp'
                  ? 'image/webp'
                  : 'image/jpeg',
          upsert: false,
        ),
      );
      await client.from('post_images').insert({
        'post_id': postId,
        'storage_path': storagePath,
        'display_order': 0,
      });

      if (!mounted) return;
      _title.clear();
      _description.clear();
      _location.clear();
      _latitude.clear();
      _longitude.clear();
      setState(() => _image = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post submitted for review. It will appear after approval.')),
      );
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit post: ${error.message}')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not submit your post. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Create a Post'),
      actions: [IconButton(
        tooltip: 'Posting rules',
        icon: const Icon(Icons.policy_outlined),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PostRulesScreen()),
        ),
      )],
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Show the city something worth discovering.',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _submitting ? null : _pickImage,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_image == null ? 'Choose an image' : 'Change image'),
            ),
            if (_image != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_image!, height: 220, fit: BoxFit.cover),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Post title', border: OutlineInputBorder()),
              validator: (v) => (v?.trim().length ?? 0) < 3 ? 'Use at least 3 characters' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              maxLength: 5000,
              decoration: const InputDecoration(labelText: 'Tell us about this place', border: OutlineInputBorder()),
              validator: (v) => (v?.trim().length ?? 0) < 3 ? 'Use at least 3 characters' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Place name / location', border: OutlineInputBorder()),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _latitude,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Latitude', hintText: '-90 to 90', border: OutlineInputBorder()),
              validator: (v) => _coordinate(v, -90, 90),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _longitude,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Longitude', hintText: '-180 to 180', border: OutlineInputBorder()),
              validator: (v) => _coordinate(v, -180, 180),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PostRulesScreen()),
              ),
              icon: const Icon(Icons.policy_outlined),
              label: const Text('Read posting rules and regulations'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.publish),
              label: Text(_submitting ? 'Submitting…' : 'Submit for review'),
            ),
          ],
        ),
      ),
    ),
  );
}
