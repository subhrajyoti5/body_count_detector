import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:body_count_detector/models/encounter.dart';
import 'package:body_count_detector/services/storage_service.dart';
import 'package:body_count_detector/services/image_analysis_service.dart';

class BodyCountDetectorScreen extends StatefulWidget {
  const BodyCountDetectorScreen({super.key});

  @override
  State<BodyCountDetectorScreen> createState() =>
      _BodyCountDetectorScreenState();
}

class _BodyCountDetectorScreenState extends State<BodyCountDetectorScreen> {
  File? _selectedImage;
  int? _detectedBodyCount;
  bool _isProcessing = false;
  final StorageService _storageService = StorageService();
  final ImageAnalysisService _imageAnalysisService = ImageAnalysisService();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await ImagePicker().pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _detectedBodyCount = null;
        });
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

  Future<void> _selectImageSource() async {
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
      await _pickImage(source);
    }
  }

  // Enhanced body count detection with advanced image analysis
  Future<void> _detectBodyCount() async {
    if (_selectedImage == null) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // Perform advanced image analysis to estimate body count
      final int estimatedCount =
          await _imageAnalysisService.estimateBodyCount(_selectedImage!);

      setState(() {
        _detectedBodyCount = estimatedCount;
        _isProcessing = false;
      });

      if (mounted) {
        // Show dialog for user to confirm or edit the estimated count
        final int? finalCount = await _showEditEstimateDialog(estimatedCount);

        if (finalCount != null) {
          setState(() {
            _detectedBodyCount = finalCount;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Body count estimated: $finalCount'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error detecting body count: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Show dialog for user to confirm or edit the estimated body count
  Future<int?> _showEditEstimateDialog(int estimatedCount) async {
    int count = estimatedCount;
    final TextEditingController controller =
        TextEditingController(text: estimatedCount.toString());

    return showDialog<int?>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Body Count'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  'The app has estimated the body count based on image analysis. You can confirm or edit this value:'),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Body Count',
                  hintText: 'Enter a number between 0 and 100',
                ),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    final parsed = int.tryParse(value);
                    if (parsed != null && parsed >= 0 && parsed <= 100) {
                      count = parsed;
                    }
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(count);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveEncounter() async {
    if (_selectedImage == null || _detectedBodyCount == null) return;

    try {
      final encounter = Encounter(
        date: DateTime.now(),
        partner: 'Detected Person',
        notes: 'Body count detected from image analysis',
        rating: 5, // Default rating
        tags: ['detected', 'image'],
        photoPath: _selectedImage!.path,
        bodyCount: _detectedBodyCount,
      );

      await _storageService.saveEncounter(encounter);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Encounter saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Clear the image and result
        setState(() {
          _selectedImage = null;
          _detectedBodyCount = null;
        });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Body Count Detector'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Image-Based Body Count Detection',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Capture or upload a person\'s image to estimate their body count using advanced image analysis.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _selectImageSource,
              icon: const Icon(Icons.add_a_photo),
              label: const Text('Select Image'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            const SizedBox(height: 32),
            if (_selectedImage != null) ...[
              LayoutBuilder(
                builder: (context, constraints) {
                  final maxHeight = constraints.maxWidth > 0
                      ? (constraints.maxWidth * 0.7).clamp(150.0, 300.0)
                      : 200.0;

                  return Container(
                    height: maxHeight,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : _detectBodyCount,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_fix_high),
                label:
                    Text(_isProcessing ? 'Processing...' : 'Detect Body Count'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: _isProcessing ? Colors.grey : Colors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
            if (_detectedBodyCount != null) ...[
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purple),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Detection Result',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Estimated Body Count: $_detectedBodyCount',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _saveEncounter,
                      icon: const Icon(Icons.save),
                      label: const Text('Save to Journal'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
