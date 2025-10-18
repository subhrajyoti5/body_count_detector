import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:body_count_detector/models/encounter.dart';
import 'package:body_count_detector/services/storage_service.dart';
import 'package:body_count_detector/widgets/advanced_widgets.dart' as advanced;

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final StorageService _storageService = StorageService();
  List<Encounter> _encounters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEncounters();
  }

  Future<void> _loadEncounters() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final encounters = await _storageService.loadEncounters();
      // Sort by date, newest first
      encounters.sort((a, b) => b.date.compareTo(a.date));

      setState(() {
        _encounters = encounters;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading encounters: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showAddEncounterDialog() async {
    final newEncounter = await showDialog<Encounter>(
      context: context,
      builder: (context) => const _EncounterFormDialog(),
    );

    if (newEncounter != null) {
      try {
        await _storageService.saveEncounter(newEncounter);
        await _loadEncounters();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Encounter saved successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving encounter: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _showEditEncounterDialog(Encounter encounter) async {
    final updatedEncounter = await showDialog<Encounter>(
      context: context,
      builder: (context) => _EncounterFormDialog(encounter: encounter),
    );

    if (updatedEncounter != null) {
      try {
        await _storageService.updateEncounter(updatedEncounter);
        await _loadEncounters();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Encounter updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating encounter: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteEncounter(Encounter encounter) async {
    try {
      await _storageService.deleteEncounter(encounter);
      await _loadEncounters();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Encounter deleted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting encounter: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : advanced.CustomRefreshIndicator(
              onRefresh: _loadEncounters,
              child: _encounters.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.book_outlined,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No encounters yet!',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.grey,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Start logging your experiences',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _encounters.length,
                      itemBuilder: (context, index) {
                        final encounter = _encounters[index];
                        return advanced.AnimatedListCard(
                          index: index,
                          child: _EncounterCard(
                            encounter: encounter,
                            onEdit: () => _showEditEncounterDialog(encounter),
                            onDelete: () => _deleteEncounter(encounter),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEncounterDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EncounterCard extends StatelessWidget {
  final Encounter encounter;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EncounterCard({
    required this.encounter,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  encounter.partner,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${encounter.date.day}/${encounter.date.month}/${encounter.date.year}',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(encounter.notes),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Rating: '),
                ...List.generate(10, (index) {
                  return Icon(
                    index < encounter.rating ? Icons.star : Icons.star_border,
                    size: 16,
                    color: Colors.amber,
                  );
                }),
              ],
            ),
            // Display body count if available
            if (encounter.bodyCount != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Estimated Body Count: ${encounter.bodyCount}',
                  style: const TextStyle(
                    color: Colors.purple,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            if (encounter.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: encounter.tags
                    .map(
                      (tag) => Chip(
                        label: Text(tag),
                        backgroundColor: Colors.purple.withValues(alpha: 0.2),
                        labelStyle: const TextStyle(
                          color: Colors.purple,
                          fontSize: 12,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (encounter.photoPath != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(encounter.photoPath!),
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit',
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete),
                  tooltip: 'Delete',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EncounterFormDialog extends StatefulWidget {
  final Encounter? encounter;

  const _EncounterFormDialog({this.encounter});

  @override
  State<_EncounterFormDialog> createState() => _EncounterFormDialogState();
}

class _EncounterFormDialogState extends State<_EncounterFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _date;
  late String _partner;
  late String _notes;
  late int _rating;
  late List<String> _tags;
  String? _photoPath;
  int? _bodyCount;
  final TextEditingController _tagsController = TextEditingController();
  final TextEditingController _partnerController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _bodyCountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.encounter != null) {
      _date = widget.encounter!.date;
      _partner = widget.encounter!.partner;
      _notes = widget.encounter!.notes;
      _rating = widget.encounter!.rating;
      _tags = List.from(widget.encounter!.tags);
      _photoPath = widget.encounter!.photoPath;
      _bodyCount = widget.encounter!.bodyCount;
      _tagsController.text = _tags.join(', ');
      _partnerController.text = _partner;
      _notesController.text = _notes;
      _bodyCountController.text = _bodyCount?.toString() ?? '';
    } else {
      _date = DateTime.now();
      _partner = '';
      _notes = '';
      _rating = 5;
      _tags = [];
      _bodyCount = null;
    }
  }

  @override
  void dispose() {
    _tagsController.dispose();
    _partnerController.dispose();
    _notesController.dispose();
    _bodyCountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _date) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      // Show options to user
      final ImageSource? source = await showDialog<ImageSource>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Select Image Source'),
            content: const Text('Choose where to pick the image from'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(ImageSource.gallery),
                child: const Text('Gallery'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(ImageSource.camera),
                child: const Text('Camera'),
              ),
            ],
          );
        },
      );

      if (source != null) {
        final XFile? image = await ImagePicker().pickImage(
          source: source,
        );
        if (image != null) {
          setState(() {
            _photoPath = image.path;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _parseTags() {
    final text = _tagsController.text.trim();
    if (text.isEmpty) {
      _tags = [];
    } else {
      _tags = text.split(',').map((tag) => tag.trim()).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:
          Text(widget.encounter == null ? 'Add Encounter' : 'Edit Encounter'),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('Date'),
                  subtitle: Text('${_date.day}/${_date.month}/${_date.year}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _selectDate,
                ),
                advanced.ValidatedTextField(
                  label: 'Partner',
                  controller: _partnerController,
                  hint: 'Who was involved?',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a partner name';
                    }
                    if (value.length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                advanced.ValidatedTextField(
                  label: 'Notes',
                  controller: _notesController,
                  hint: 'Any details about the encounter...',
                  maxLines: 3,
                  validator: (value) => null,
                ),
                const SizedBox(height: 16),
                const Text('Rating'),
                Slider(
                  value: _rating.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: _rating.toString(),
                  onChanged: (value) {
                    setState(() {
                      _rating = value.toInt();
                    });
                  },
                ),
                // New Body Count Field
                advanced.ValidatedTextField(
                  label: 'Body Count Estimate',
                  controller: _bodyCountController,
                  hint: 'Enter estimated body count (optional)',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return null;
                    }
                    final parsed = int.tryParse(value);
                    if (parsed == null) {
                      return 'Must be a valid number';
                    }
                    if (parsed < 0) {
                      return 'Body count cannot be negative';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _tagsController,
                  decoration: const InputDecoration(
                    labelText: 'Tags',
                    hintText:
                        'Separate with commas (e.g., fun, romantic, casual)',
                  ),
                  onChanged: (_) => _parseTags(),
                ),
                const SizedBox(height: 16),
                if (_photoPath != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(_photoPath!),
                          height: 100,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              _photoPath = null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.add_a_photo),
                  label: const Text('Add Photo'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _partner = _partnerController.text.trim();
              _notes = _notesController.text.trim();
              _parseTags();

              if (_bodyCountController.text.isNotEmpty) {
                _bodyCount = int.tryParse(_bodyCountController.text);
              } else {
                _bodyCount = null;
              }

              final encounter = Encounter(
                date: _date,
                partner: _partner,
                notes: _notes,
                rating: _rating,
                tags: _tags,
                photoPath: _photoPath,
                bodyCount: _bodyCount,
              );
              Navigator.of(context).pop(encounter);
            }
          },
          child: Text(widget.encounter == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
