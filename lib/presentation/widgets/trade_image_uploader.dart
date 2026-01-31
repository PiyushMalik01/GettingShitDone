import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/presentation/providers/supabase_providers.dart';

/// Model for trade image with note
class TradeImage {
  final String? url; // URL after upload
  final File? file; // Local file before upload
  final String note;

  TradeImage({
    this.url,
    this.file,
    this.note = '',
  });

  TradeImage copyWith({
    String? url,
    File? file,
    String? note,
  }) {
    return TradeImage(
      url: url ?? this.url,
      file: file ?? this.file,
      note: note ?? this.note,
    );
  }
}

/// Widget for uploading trade images with notes
class TradeImageUploader extends ConsumerStatefulWidget {
  final List<TradeImage> images;
  final Function(List<TradeImage>) onImagesChanged;

  const TradeImageUploader({
    super.key,
    required this.images,
    required this.onImagesChanged,
  });

  @override
  ConsumerState<TradeImageUploader> createState() => _TradeImageUploaderState();
}

class _TradeImageUploaderState extends ConsumerState<TradeImageUploader> {
  bool _isPickingImage = false;

  Future<bool> _requestPermission(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        // Check if permission is already granted
        final status = await Permission.camera.status;
        if (status.isGranted) return true;
        
        // Request permission
        final result = await Permission.camera.request();
        return result.isGranted;
      } else {
        // For gallery on Android 13+ (SDK 33+), we need photos permission
        if (Platform.isAndroid) {
          final androidInfo = await DeviceInfoPlugin().androidInfo;
          if (androidInfo.version.sdkInt >= 33) {
            final status = await Permission.photos.status;
            if (status.isGranted) return true;
            
            final result = await Permission.photos.request();
            return result.isGranted;
          } else {
            final status = await Permission.storage.status;
            if (status.isGranted) return true;
            
            final result = await Permission.storage.request();
            return result.isGranted;
          }
        }
        return true;
      }
    } catch (e) {
      print('Permission error: $e');
      return false;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return;

    setState(() => _isPickingImage = true);
    HapticFeedback.mediumImpact();

    try {
      print('Starting image picker process...');
      
      // Request permission
      print('Requesting permission...');
      final hasPermission = await _requestPermission(source);
      if (!hasPermission) {
        print('Permission denied');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Permission denied. Please enable ${source == ImageSource.camera ? 'camera' : 'storage'} access in settings.'),
              backgroundColor: AppColors.error,
              action: SnackBarAction(
                label: 'Settings',
                textColor: Colors.white,
                onPressed: () => openAppSettings(),
              ),
            ),
          );
        }
        setState(() => _isPickingImage = false);
        return;
      }

      print('Permission granted, getting image service...');
      final imageService = ref.read(imageUploadServiceProvider);

      // Pick, crop, and save to permanent folder
      print('Calling pickCropAndSaveLocally...');
      final savedPath = await imageService.pickCropAndSaveLocally(source: source);
      
      print('Result: $savedPath');
      
      if (savedPath == null) {
        print('No image saved');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image not saved. Please try again.'),
            ),
          );
        }
        setState(() => _isPickingImage = false);
        return;
      }

      print('Adding image to list...');
      // Add to list with permanent path
      final newImages = List<TradeImage>.from(widget.images)
        ..add(TradeImage(file: File(savedPath)));

      widget.onImagesChanged(newImages);
      print('Image added successfully!');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image added successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('Error in _pickImage: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add Chart Screenshot',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              _buildSourceOption(
                icon: Icons.photo_library_outlined,
                label: 'Choose from Gallery',
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 12),
              _buildSourceOption(
                icon: Icons.camera_alt_outlined,
                label: 'Take Photo',
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editNote(int index) {
    final controller = TextEditingController(text: widget.images[index].note);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Note'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Describe what you see in this chart...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final updatedImages = List<TradeImage>.from(widget.images);
              updatedImages[index] = updatedImages[index].copyWith(
                note: controller.text,
              );
              widget.onImagesChanged(updatedImages);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _removeImage(int index) {
    HapticFeedback.mediumImpact();
    final updatedImages = List<TradeImage>.from(widget.images)..removeAt(index);
    widget.onImagesChanged(updatedImages);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Existing images
        if (widget.images.isNotEmpty) ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              final image = widget.images[index];
              return _buildImageCard(image, index, isDark);
            },
          ),
          const SizedBox(height: 16),
        ],

        // Add image button
        OutlinedButton.icon(
          onPressed: _isPickingImage ? null : _showImageSourceDialog,
          icon: _isPickingImage
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_photo_alternate_outlined),
          label: Text(_isPickingImage ? 'Processing...' : 'Add Chart Screenshot'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(TradeImage image, int index, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image preview
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: image.file != null
                ? Image.file(
                    image.file!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : image.url != null
                    ? Image.network(
                        image.url!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Center(
                          child: Icon(Icons.image, size: 48, color: Colors.grey),
                        ),
                      ),
          ),

          // Note and actions
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (image.note.isNotEmpty)
                  Text(
                    image.note,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[300] : Colors.grey[800],
                    ),
                  )
                else
                  Text(
                    'No note added',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => _editNote(index),
                      icon: const Icon(Icons.edit_note, size: 18),
                      label: const Text('Edit Note'),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _removeImage(index),
                      icon: const Icon(Icons.delete_outline),
                      color: AppColors.error,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
