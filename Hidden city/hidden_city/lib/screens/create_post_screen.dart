import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';
import '../repositories/category_repository.dart';
import '../services/post_location_validator.dart';
import 'post_location_picker_screen.dart';
import 'post_rules_screen.dart';
import '../widgets/hc_gradient_background.dart';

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
  List<PlaceCategory> _categories = [];
  int? _categoryId;
  bool _loadingCategories = true;
  String? _categoryError;
  int _categoryFieldVersion = 0;
  bool _submitting = false;
  bool _rulesAccepted = false;
  bool _validatingLocation = false;
  bool _pedestrianAccessDetected = false;
  bool _pedestrianAccessConfirmed = false;
  String? _detectedAddress;
  String? _accessSummary;
  final _locationValidator = PostLocationValidator();

  @override
  void initState() {
    super.initState();
    _loadCategories();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showRules());
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loadingCategories = true;
      _categoryError = null;
    });
    try {
      final categories = await CategoryRepository().fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        if (categories.isEmpty) {
          _categoryError = 'No place categories are available yet.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _categoryError = 'Could not load place categories. Please retry.',
      );
    } finally {
      if (mounted) setState(() => _loadingCategories = false);
    }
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

  Future<void> _chooseLocation() async {
    final selected = await Navigator.of(context).push<SelectedPostLocation>(
      MaterialPageRoute(builder: (_) => const PostLocationPickerScreen()),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _location.text = selected.name;
      _latitude.text = selected.latitude.toStringAsFixed(7);
      _longitude.text = selected.longitude.toStringAsFixed(7);
      _detectedAddress = selected.address;
      _accessSummary = null;
      _pedestrianAccessDetected = false;
      _pedestrianAccessConfirmed = false;
      _validatingLocation = true;
    });

    // Add the selected place/address to the description as a helpful starter.
    // Keep existing user text intact when they change the pin or search again.
    final descriptionText = _description.text.trim();
    final addressLine = 'Location: ${selected.address}';
    if (descriptionText.isEmpty) {
      _description.text = '$addressLine\n\n';
      _description.selection = TextSelection.collapsed(
        offset: _description.text.length,
      );
    } else if (!descriptionText.toLowerCase().contains(
      selected.address.toLowerCase(),
    )) {
      _description.text = '$descriptionText\n\n$addressLine';
      _description.selection = TextSelection.collapsed(
        offset: _description.text.length,
      );
    }
    try {
      final assessment = await _locationValidator.assessSelectedLocation(
        selected.latitude,
        selected.longitude,
        address: selected.address,
      );
      if (!mounted) return;
      setState(() {
        _detectedAddress = assessment.address;
        _pedestrianAccessDetected = assessment.pedestrianAccessDetected;
        _accessSummary = assessment.accessSummary;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _accessSummary = 'Location assessment could not complete. Please try selecting the place again.';
          _pedestrianAccessDetected = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not validate this location: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _validatingLocation = false);
    }
  }

  String? _validateDescription(String? value) {
    final description = value?.trim() ?? '';
    if (description.length < 30) {
      return 'Describe the place in at least 30 characters.';
    }
    // The selected address is inserted automatically; no need to make users
    // repeat it in their own prose.
    return null;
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
      return 'Select a valid location on the map';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_rulesAccepted) {
      await _showRules();
      if (!mounted || !_rulesAccepted) return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_detectedAddress == null || _detectedAddress!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Search for and select the place on the map first.'),
        ),
      );
      return;
    }
    if (_validatingLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait for the location assessment to finish.'),
        ),
      );
      return;
    }
    if (!_pedestrianAccessConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Confirm that you checked clear, safe pedestrian access at the real location.',
          ),
        ),
      );
      return;
    }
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
      final post = await client
          .from('posts')
          .insert({
            'user_id': user.id,
            'title': _title.text.trim(),
            'category_id': _categoryId,
            'description': _description.text.trim(),
            'location_name': _location.text.trim(),
            'detected_address': _detectedAddress,
            'pedestrian_access_detected': _pedestrianAccessDetected,
            'pedestrian_access_confirmed': _pedestrianAccessConfirmed,
            'location_validation_note': _accessSummary,
            'location_validated_at': DateTime.now().toUtc().toIso8601String(),
            'latitude': double.parse(_latitude.text.trim()),
            'longitude': double.parse(_longitude.text.trim()),
            'status': 'pending',
          })
          .select('id')
          .single();

      final postId = post['id'] as String;
      final extension = _image!.path.split('.').last.toLowerCase();
      final safeExtension =
          <String>{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)
          ? extension
          : 'jpg';
      final storagePath =
          '${user.id}/$postId-${DateTime.now().millisecondsSinceEpoch}.$safeExtension';

      await client.storage
          .from('post-images')
          .upload(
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
      setState(() {
        _image = null;
        _categoryId = null;
        _categoryFieldVersion++;
        _detectedAddress = null;
        _accessSummary = null;
        _pedestrianAccessDetected = false;
        _pedestrianAccessConfirmed = false;
      });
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
    _latitude.dispose();
    _longitude.dispose();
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
            DropdownButtonFormField<int>(
              key: ValueKey(_categoryFieldVersion),
              initialValue: _categoryId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Place category',
                helperText:
                    'Choose the category people will use to find this place.',
                helperMaxLines: 2,
              ),
              hint: Text(
                _loadingCategories
                    ? 'Loading categories...'
                    : 'Choose a category',
              ),
              items: _categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  )
                  .toList(),
              onChanged:
                  _submitting || _loadingCategories || _categoryError != null
                  ? null
                  : (value) => setState(() => _categoryId = value),
              validator: (value) =>
                  value == null ? 'Choose a place category.' : null,
            ),
            if (_categoryError != null) ...[
              Text(
                _categoryError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton(
                onPressed: _loadCategories,
                child: const Text('Retry categories'),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              maxLength: 5000,
              decoration: const InputDecoration(
                labelText: 'Tell us about this place and where it is located',
              ),
              validator: _validateDescription,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(
                labelText: 'Place name / location',
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: (_submitting || _validatingLocation)
                  ? null
                  : _chooseLocation,
              icon: _validatingLocation
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.map_outlined),
              label: Text(
                _validatingLocation
                    ? 'Assessing selected place…'
                    : 'Search and pin the place on a map',
              ),
            ),
            if (_detectedAddress != null) ...[
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selected address',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(_detectedAddress!),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            _pedestrianAccessDetected
                                ? Icons.directions_walk
                                : Icons.warning_amber_rounded,
                            color: _pedestrianAccessDetected
                                ? Colors.green
                                : Theme.of(context).colorScheme.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _accessSummary ??
                                  'Assessing pedestrian infrastructure…',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _pedestrianAccessConfirmed,
                        onChanged: _validatingLocation
                            ? null
                            : (value) => setState(
                                () =>
                                    _pedestrianAccessConfirmed = value ?? false,
                              ),
                        title: const Text(
                          'I checked the real-world route and entrance and confirm clear, safe pedestrian access.',
                        ),
                        subtitle: const Text(
                          'Map data cannot guarantee that a path is safe or open right now. Administrators must review this before publication.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _latitude,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Selected latitude'),
              validator: (v) => _coordinate(v, -90, 90),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _longitude,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Selected longitude',
              ),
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
              onPressed:
                  _submitting || _loadingCategories || _categoryError != null
                  ? null
                  : _submit,
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.publish),
              label: Text(_submitting ? 'Submitting…' : 'Submit for review'),
            ),
          ],
        ),
      ),
    ),
  );
}
