import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wolf/core/config/supabase_config.dart';
import 'package:intl/intl.dart';

/// Service for handling image uploads to Supabase Storage
class ImageUploadService {
  final SupabaseClient _client;
  final ImagePicker _picker = ImagePicker();

  ImageUploadService(this._client);

  /// Pick image from gallery or camera
  Future<File?> pickImage({required ImageSource source}) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      return File(pickedFile.path);
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  /// Crop image with custom UI
  Future<File?> cropImage(File imageFile) async {
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Chart Screenshot',
            toolbarColor: const Color(0xFF1A1A1A), // Dark toolbar
            toolbarWidgetColor: Colors.white, // White icons for contrast
            statusBarColor: const Color(0xFF000000), // Black status bar
            backgroundColor: const Color(0xFF121212), // Dark background
            activeControlsWidgetColor: const Color(0xFF00BFA5), // Teal accent for active controls
            cropFrameColor: Colors.white,
            cropGridColor: Colors.white24,
            dimmedLayerColor: Colors.black.withOpacity(0.8),
            lockAspectRatio: false,
            hideBottomControls: false,
            showCropGrid: true,
            cropFrameStrokeWidth: 2,
            cropGridStrokeWidth: 1,
          ),
          IOSUiSettings(
            title: 'Crop Chart',
            minimumAspectRatio: 1.0,
            rectX: 1,
            rectY: 1,
            rectWidth: 1,
            rectHeight: 1,
          ),
        ],
      );

      if (croppedFile == null) return null;

      return File(croppedFile.path);
    } catch (e) {
      print('Error cropping image: $e');
      return null;
    }
  }

  /// Upload image to Supabase Storage
  Future<String?> uploadTradeImage({
    required File imageFile,
    required String tradeId,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final fileExt = imageFile.path.split('.').last;
      final fileName = '$userId/$tradeId-${DateTime.now().millisecondsSinceEpoch}.$fileExt';

      // Upload to Supabase Storage
      await _client.storage
          .from(SupabaseConfig.tradeImagesBucket)
          .upload(
            fileName,
            imageFile,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      // Get public URL
      final publicUrl = _client.storage
          .from(SupabaseConfig.tradeImagesBucket)
          .getPublicUrl(fileName);

      print('Image uploaded successfully: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  /// Delete image from Supabase Storage
  Future<bool> deleteTradeImage(String imageUrl) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      final fileName = pathSegments.sublist(pathSegments.indexOf(SupabaseConfig.tradeImagesBucket) + 1).join('/');

      await _client.storage
          .from(SupabaseConfig.tradeImagesBucket)
          .remove([fileName]);

      print('Image deleted successfully');
      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  /// Pick, crop, and upload image in one flow
  Future<String?> pickCropAndUpload({
    required ImageSource source,
    required String tradeId,
  }) async {
    // Step 1: Pick image
    final pickedImage = await pickImage(source: source);
    if (pickedImage == null) return null;

    // Step 2: Crop image
    final croppedImage = await cropImage(pickedImage);
    if (croppedImage == null) return null;

    // Step 3: Upload to Supabase
    final imageUrl = await uploadTradeImage(
      imageFile: croppedImage,
      tradeId: tradeId,
    );

    return imageUrl;
  }

  /// Save image to permanent app folder with date-time name
  Future<String?> saveImageToAppFolder(File imageFile) async {
    try {
      // Get app's document directory
      final appDir = await getApplicationDocumentsDirectory();
      
      // Create Trading_Tracker folder
      final tradingTrackerDir = Directory('${appDir.path}/Trading_Tracker');
      if (!await tradingTrackerDir.exists()) {
        await tradingTrackerDir.create(recursive: true);
      }

      // Generate filename with date and time
      final dateTime = DateTime.now();
      final fileName = DateFormat('yyyyMMdd_HHmmss').format(dateTime);
      final fileExt = path.extension(imageFile.path);
      
      // Copy file to permanent location
      final permanentPath = '${tradingTrackerDir.path}/$fileName$fileExt';
      final savedFile = await imageFile.copy(permanentPath);

      print('Image saved to: $permanentPath');
      return savedFile.path;
    } catch (e) {
      print('Error saving image to app folder: $e');
      return null;
    }
  }

  /// Pick, crop, and save locally with date-time name
  Future<String?> pickCropAndSaveLocally({
    required ImageSource source,
  }) async {
    try {
      print('Starting image pick...');
      // Step 1: Pick image
      final pickedImage = await pickImage(source: source);
      if (pickedImage == null) {
        print('No image picked');
        return null;
      }

      print('Image picked: ${pickedImage.path}');

      // Step 2: Crop image
      print('Starting crop...');
      final croppedImage = await cropImage(pickedImage);
      if (croppedImage == null) {
        print('Crop cancelled, saving original image');
        // If crop is cancelled, save the original image
        final savedPath = await saveImageToAppFolder(pickedImage);
        return savedPath;
      }

      print('Image cropped: ${croppedImage.path}');

      // Step 3: Save to permanent app folder
      print('Saving image to app folder...');
      final savedPath = await saveImageToAppFolder(croppedImage);
      
      if (savedPath == null) {
        print('Failed to save image');
        return null;
      }

      print('Image saved successfully: $savedPath');
      return savedPath;
    } catch (e, stackTrace) {
      print('Error in pickCropAndSaveLocally: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }
}
