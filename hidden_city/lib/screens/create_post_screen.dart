import 'dart:io';

import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';
import '../widgets/hc_gradient_background.dart';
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
  double? _latitude;
  double? _longitude;
  bool _locating = false;
  String? _locationError;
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
        content: const Text(
          'Share genuine local discoveries and only images you have permission to use. Do not post harassment, hate, private information, illegal or dangerous activity, spam, or misleading content. Posts are reviewed before appearing publicly.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PostRulesScreen()),
              );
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

  Future<void> _captureLocation() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Turn on location services or enter an address below.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception(
          'Allow location access in Settings or enter an address below.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 20),
      );
      var address = 'Current location';
      try {
        final places = await geo
            .placemarkFromCoordinates(position.latitude, position.longitude)
            .timeout(const Duration(seconds: 15));
        if (places.isNotEmpty) {
          final p = places.first;
          final parts = [
            p.street,
            p.subLocality,
            p.locality,
            p.administrativeArea,
            p.postalCode,
            p.country,
          ].whereType<String>().where((s) => s.trim().isNotEmpty).toSet();
          if (parts.isNotEmpty) address = parts.join(', ');
        }
      } catch (_) {
        // GPS coordinates remain usable if address lookup is unavailable.
      }
      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _location.text = address;
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _locationError = error.toString().startsWith('Exception: ')
              ? error.toString().substring(11)
              : 'Could not capture location. Enter an address below.',
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _submit() async {
    if (_submitting || _locating) return;
    if (!_rulesAccepted) {
      await _showRules();
      if (!_rulesAccepted) return;
    }
    if (!mounted || !_formKey.currentState!.validate()) return;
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
      if (_latitude == null || _longitude == null) {
        try {
          final matches = await geo
              .locationFromAddress(_location.text.trim())
              .timeout(const Duration(seconds: 15));
          if (matches.isEmpty) throw StateError('Address not found');
          _latitude = matches.first.latitude;
          _longitude = matches.first.longitude;
        } catch (_) {
          if (mounted) {
            setState(
              () => _locationError = 'Address not found. Include the street, city and country, or use your current location.',
            );
          }
          return;
        }
      }
      if (!mounted) return;
      final client = SupabaseService.client;
      final post = await client
          .from('posts')
          .insert({
            'user_id': user.id,
            'title': _title.text.trim(),
            'description': _description.text.trim(),
            'location_name': _location.text.trim(),
            'latitude': _latitude,
            'longitude': _longitude,
            'status': 'pending',
          })
          .select('id')
          .single();
      final postId = post['id'] as String;
      final ext = _image!.path.split('.').last.toLowerCase();
      final safeExt = <String>{'jpg', 'jpeg', 'png', 'webp'}.contains(ext)
          ? ext
          : 'jpg';
      final storagePath =
          '${user.id}/$postId-${DateTime.now().millisecondsSinceEpoch}.$safeExt';
      await client.storage
          .from('post-images')
          .upload(
            storagePath,
            _image!,
            fileOptions: FileOptions(
              contentType: safeExt == 'png'
                  ? 'image/png'
                  : safeExt == 'webp'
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
      _latitude = null;
      _longitude = null;
      setState(() => _image = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Post submitted for review. It will appear after approval.',
          ),
        ),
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
          const SnackBar(
            content: Text('Could not submit your post. Please try again.'),
          ),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(
      flexibleSpace: const HCBarBackground(),
      title: const Text('Create a Post'),
      actions: [
        IconButton(
          tooltip: 'Posting rules',
          icon: const Icon(Icons.policy_outlined),
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const PostRulesScreen())),
        ),
      ],
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Show the city something worth discovering.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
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
              decoration: const InputDecoration(labelText: 'Post title'),
              validator: (v) => (v?.trim().length ?? 0) < 3
                  ? 'Use at least 3 characters'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              maxLength: 5000,
              decoration: const InputDecoration(
                labelText: 'Tell us about this place',
              ),
              validator: (v) => (v?.trim().length ?? 0) < 3
                  ? 'Use at least 3 characters'
                  : null,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _submitting || _locating ? null : _captureLocation,
              icon: _locating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: Text(
                _locating ? 'Finding location...' : 'Use my current location',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'At this place? Capture your location, or enter its address below.',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _location,
              enabled: !_submitting && !_locating,
              keyboardType: TextInputType.streetAddress,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Address / post location',
                hintText: 'Street address, city, country',
                errorText: _locationError,
                helperText: _latitude != null
                    ? 'Location captured. Editing the address will update the location.'
                    : null,
              ),
              onChanged: (_) => setState(() {
                _latitude = null;
                _longitude = null;
                _locationError = null;
              }),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter an address or use your current location'
                  : null,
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
              onPressed: _submitting || _locating ? null : _submit,
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.publish),
              label: Text(_submitting ? 'Submittingâ€¦' : 'Submit for review'),
            ),
          ],
        ),
      ),
    ),
  );
}
