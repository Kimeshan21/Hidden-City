import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/category_repository.dart';
import '../services/post_location_validator.dart';
import '../services/supabase_service.dart';
import 'post_location_picker_screen.dart';

class EditPostScreen extends StatefulWidget {
  const EditPostScreen({super.key, required this.post});
  final Map<String, dynamic> post;

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _description;
  late final TextEditingController _location;
  late Map<String, dynamic> _draft;
  List<PlaceCategory> _categories = [];
  int? _categoryId;
  bool _loading = true;
  bool _saving = false;
  bool _assessing = false;
  late bool _accessConfirmed;
  String? _error;
  int get _editsLeft => 3 - (widget.post['edit_count'] as num).toInt();

  @override
  void initState() {
    super.initState();
    _draft = Map.of(widget.post);
    _description = TextEditingController(
      text: _draft['description'] as String? ?? '',
    );
    _location = TextEditingController(
      text: _draft['location_name'] as String? ?? '',
    );
    _categoryId = (_draft['category_id'] as num?)?.toInt();
    _accessConfirmed = _draft['pedestrian_access_confirmed'] == true;
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final categories = await CategoryRepository().fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        if (!categories.any((category) => category.id == _categoryId)) {
          _categoryId = null;
        }
        if (categories.isEmpty) {
          _error = 'No categories available. Please retry.';
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not load categories. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _chooseLocation() async {
    final selected = await Navigator.of(context).push<SelectedPostLocation>(
      MaterialPageRoute(builder: (_) => const PostLocationPickerScreen()),
    );
    if (!mounted || selected == null) return;
    setState(() => _assessing = true);
    try {
      final assessment = await PostLocationValidator().assessSelectedLocation(
        selected.latitude,
        selected.longitude,
        address: selected.address,
      );
      if (!mounted) return;
      setState(() {
        _location.text = selected.name;
        _draft.addAll({
          'latitude': selected.latitude,
          'longitude': selected.longitude,
          'detected_address': assessment.address,
          'pedestrian_access_detected': assessment.pedestrianAccessDetected,
          'location_validation_note': assessment.accessSummary,
          'location_validated_at': DateTime.now().toUtc().toIso8601String(),
        });
        _accessConfirmed = false;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not assess this location. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _assessing = false);
    }
  }

  Future<void> _save() async {
    if (_saving || _assessing || !_form.currentState!.validate()) return;
    if (!_accessConfirmed ||
        (_draft['detected_address'] as String? ?? '').trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select a location and confirm pedestrian access.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final remaining = await SupabaseService.client.rpc(
        'edit_own_post',
        params: {
          'p_post_id': widget.post['id'],
          'p_expected_edit_count': widget.post['edit_count'],
          'p_description': _description.text.trim(),
          'p_category_id': _categoryId,
          'p_location_name': _location.text.trim(),
          'p_latitude': _draft['latitude'],
          'p_longitude': _draft['longitude'],
          'p_detected_address': _draft['detected_address'],
          'p_pedestrian_access_detected':
              _draft['pedestrian_access_detected'] == true,
          'p_pedestrian_access_confirmed': _accessConfirmed,
          'p_location_validation_note': _draft['location_validation_note'],
          'p_location_validated_at': _draft['location_validated_at'],
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Changes submitted for review. $remaining edits left.'),
        ),
      );
      Navigator.of(context).pop(true);
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save. Return to My posts and refresh before trying again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit post')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error!),
                TextButton(
                  onPressed: _loadCategories,
                  child: const Text('Retry'),
                ),
              ],
            ),
          )
        : Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  widget.post['title'] as String,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  '$_editsLeft ${_editsLeft == 1 ? 'edit' : 'edits'} left out of 3. Saving uses one edit and returns this post to review.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  enabled: !_saving,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 5000,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (value) => (value?.trim().length ?? 0) < 30
                      ? 'Use at least 30 characters.'
                      : null,
                ),
                DropdownButtonFormField<int>(
                  initialValue: _categoryId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Place category',
                  ),
                  items: _categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _categoryId = value),
                  validator: (value) =>
                      value == null ? 'Choose a category.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _location,
                  enabled: !_saving,
                  decoration: const InputDecoration(
                    labelText: 'Place name / location',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter the place name.'
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  _draft['detected_address'] as String? ??
                      'Choose the place on the map',
                ),
                OutlinedButton.icon(
                  onPressed: _saving || _assessing ? null : _chooseLocation,
                  icon: const Icon(Icons.map_outlined),
                  label: Text(
                    _assessing
                        ? 'Assessing location...'
                        : 'Change location on map',
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _accessConfirmed,
                  onChanged: _saving || _assessing
                      ? null
                      : (value) =>
                            setState(() => _accessConfirmed = value ?? false),
                  title: const Text(
                    'I checked clear, safe pedestrian access at this location.',
                  ),
                ),
                FilledButton(
                  onPressed: _saving || _assessing || _editsLeft == 0
                      ? null
                      : _save,
                  child: Text(
                    _saving ? 'Saving...' : 'Save changes (uses 1 edit)',
                  ),
                ),
              ],
            ),
          ),
  );
}
