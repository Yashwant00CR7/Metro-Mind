import 'dart:typed_data';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class LocalStorageService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // Store image locally using base64 encoding
  Future<String> uploadPostImage(Uint8List imageData) async {
    try {
      // Validate user authentication
      if (currentUserId == null) {
        throw Exception('User must be logged in to upload images');
      }

      // Validate image data
      if (imageData.isEmpty) {
        throw Exception('Image data is empty');
      }

      // Check file size (limit to 2MB for local storage)
      if (imageData.length > 2 * 1024 * 1024) {
        throw Exception(
          'Image size too large. Maximum 2MB allowed for local storage.',
        );
      }

      // Convert to base64
      String base64Image = base64Encode(imageData);

      // Create unique identifier
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String imageId = 'post_${currentUserId}_$timestamp';

      // Store in SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('image_$imageId', base64Image);

      // Store image metadata
      List<String> imageIds =
          prefs.getStringList('user_images_$currentUserId') ?? [];
      imageIds.add(imageId);
      await prefs.setStringList('user_images_$currentUserId', imageIds);

      print('Image stored locally: $imageId');

      // Return the image ID as the "URL"
      return 'local://$imageId';
    } catch (e) {
      print('Local storage error: $e');
      throw Exception('Failed to store image locally: ${e.toString()}');
    }
  }

  // Retrieve image from local storage
  Future<Uint8List?> getImageData(String imageUrl) async {
    try {
      if (!imageUrl.startsWith('local://')) {
        return null;
      }

      String imageId = imageUrl.replaceFirst('local://', '');
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? base64Image = prefs.getString('image_$imageId');

      if (base64Image == null) {
        return null;
      }

      return base64Decode(base64Image);
    } catch (e) {
      print('Error retrieving image: $e');
      return null;
    }
  }

  // Upload profile image
  Future<String> uploadProfileImage(Uint8List imageData) async {
    try {
      if (currentUserId == null) {
        throw Exception('User must be logged in to upload images');
      }

      if (imageData.isEmpty) {
        throw Exception('Image data is empty');
      }

      // Convert to base64
      String base64Image = base64Encode(imageData);

      // Use consistent ID for profile images (will overwrite previous)
      String imageId = 'profile_$currentUserId';

      // Store in SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('image_$imageId', base64Image);

      return 'local://$imageId';
    } catch (e) {
      throw Exception('Error storing profile image: ${e.toString()}');
    }
  }

  // Get all user images
  Future<List<String>> getUserImages() async {
    try {
      if (currentUserId == null) return [];

      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getStringList('user_images_$currentUserId') ?? [];
    } catch (e) {
      print('Error getting user images: $e');
      return [];
    }
  }

  // Delete image
  Future<bool> deleteImage(String imageUrl) async {
    try {
      if (!imageUrl.startsWith('local://')) return false;

      String imageId = imageUrl.replaceFirst('local://', '');
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Remove image data
      await prefs.remove('image_$imageId');

      // Remove from user's image list
      if (currentUserId != null) {
        List<String> imageIds =
            prefs.getStringList('user_images_$currentUserId') ?? [];
        imageIds.remove(imageId);
        await prefs.setStringList('user_images_$currentUserId', imageIds);
      }

      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Clear all stored images (for cleanup)
  Future<void> clearAllImages() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      Set<String> keys = prefs.getKeys();

      for (String key in keys) {
        if (key.startsWith('image_') || key.startsWith('user_images_')) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      print('Error clearing images: $e');
    }
  }

  // Test storage
  Future<bool> testStorage() async {
    try {
      // Create test data
      Uint8List testData = Uint8List.fromList([1, 2, 3, 4, 5]);

      // Try storing and retrieving
      String testUrl = await uploadPostImage(testData);
      Uint8List? retrieved = await getImageData(testUrl);

      // Clean up test data
      await deleteImage(testUrl);

      return retrieved != null && retrieved.length == testData.length;
    } catch (e) {
      print('Storage test failed: $e');
      return false;
    }
  }
}
