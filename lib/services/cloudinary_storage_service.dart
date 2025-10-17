import 'dart:io';
import 'dart:typed_data';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../config/cloudinary_config.dart';

class CloudinaryStorageService {
  late CloudinaryPublic _cloudinary;

  CloudinaryStorageService() {
    try {
      print('Initializing Cloudinary with:');
      print('Cloud Name: ${CloudinaryConfig.cloudName}');
      print('Upload Preset: ${CloudinaryConfig.unsignedUploadPreset}');

      _cloudinary = CloudinaryPublic(
        CloudinaryConfig.cloudName,
        CloudinaryConfig.unsignedUploadPreset,
        cache: false,
      );
    } catch (e) {
      print('Error initializing Cloudinary: $e');
      rethrow;
    }
  }

  // Upload image for a post
  Future<String?> uploadPostImage(File imageFile, String postId) async {
    try {
      print('Uploading post image to Cloudinary...');

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Upload to Cloudinary
      final CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: CloudinaryConfig.postsFolder,
        ),
      );

      print('Post image uploaded successfully: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('Error uploading post image: $e');
      return null;
    }
  }

  // Upload image from bytes (useful for web)
  Future<String?> uploadPostImageFromBytes(
    Uint8List imageBytes,
    String postId,
    String fileName,
  ) async {
    try {
      print('Uploading post image from bytes to Cloudinary...');
      print('Configuration check:');
      print('- Cloud Name: ${CloudinaryConfig.cloudName}');
      print('- Upload Preset: ${CloudinaryConfig.unsignedUploadPreset}');
      print('- Image size: ${imageBytes.length} bytes');

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Create a unique filename
      final uniqueFileName =
          'post_${postId}_${DateTime.now().millisecondsSinceEpoch}_$fileName';
      print('- Unique filename: $uniqueFileName');

      // Upload to Cloudinary
      final CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(
          imageBytes,
          identifier: uniqueFileName,
          folder: CloudinaryConfig.postsFolder,
        ),
      );

      print(
        'Post image uploaded successfully from bytes: ${response.secureUrl}',
      );
      return response.secureUrl;
    } catch (e) {
      print('Error uploading post image from bytes: $e');
      print('Error type: ${e.runtimeType}');

      // More specific error messages
      if (e.toString().contains('401')) {
        print('❌ Authentication failed. Possible causes:');
        print('1. Cloud name "${CloudinaryConfig.cloudName}" is incorrect');
        print(
          '2. Upload preset "${CloudinaryConfig.unsignedUploadPreset}" does not exist',
        );
        print('3. Upload preset is not set to "unsigned" mode');
        print('4. Upload preset does not allow this file type');
      } else if (e.toString().contains('400')) {
        print('❌ Bad request. Check file format and size');
      }

      return null;
    }
  }

  // Upload profile image
  Future<String?> uploadProfileImage(File imageFile, String userId) async {
    try {
      print('Uploading profile image to Cloudinary...');

      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.uid != userId) {
        throw Exception('User not authenticated or unauthorized');
      }

      // Upload to Cloudinary
      final CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: CloudinaryConfig.profilesFolder,
        ),
      );

      print('Profile image uploaded successfully: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('Error uploading profile image: $e');
      return null;
    }
  }

  // Upload profile image from bytes (useful for web)
  Future<String?> uploadProfileImageFromBytes(
    Uint8List imageBytes,
    String userId,
    String fileName,
  ) async {
    try {
      print('Uploading profile image from bytes to Cloudinary...');

      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.uid != userId) {
        throw Exception('User not authenticated or unauthorized');
      }

      // Create a unique filename
      final uniqueFileName =
          'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}_$fileName';

      // Upload to Cloudinary
      final CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(
          imageBytes,
          identifier: uniqueFileName,
          folder: CloudinaryConfig.profilesFolder,
        ),
      );

      print(
        'Profile image uploaded successfully from bytes: ${response.secureUrl}',
      );
      return response.secureUrl;
    } catch (e) {
      print('Error uploading profile image from bytes: $e');
      return null;
    }
  }

  // Upload comment image
  Future<String?> uploadCommentImage(File imageFile, String commentId) async {
    try {
      print('Uploading comment image to Cloudinary...');

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Upload to Cloudinary
      final CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: CloudinaryConfig.commentsFolder,
        ),
      );

      print('Comment image uploaded successfully: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('Error uploading comment image: $e');
      return null;
    }
  }

  // Delete image by public ID
  Future<bool> deleteImage(String publicId) async {
    try {
      print('Deleting image from Cloudinary: $publicId');

      // Note: Deletion requires signed requests, which need API secret
      // For security, deletion should be handled on your backend
      // This is a placeholder for the delete functionality

      print('Image deletion requires backend implementation for security');
      return false; // Return false since we can't delete from client side
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Get optimized image URL with transformations
  String getOptimizedImageUrl(
    String originalUrl, {
    int? width,
    int? height,
    String quality = 'auto',
    String format = 'auto',
  }) {
    try {
      // Extract public ID from URL
      final uri = Uri.parse(originalUrl);
      final pathSegments = uri.pathSegments;

      if (pathSegments.length < 2) return originalUrl;

      // Build transformation string
      List<String> transformations = [];

      if (width != null) transformations.add('w_$width');
      if (height != null) transformations.add('h_$height');
      transformations.add('q_$quality');
      transformations.add('f_$format');
      transformations.add('c_fill'); // Crop to fill dimensions

      final transformationString = transformations.join(',');

      // Reconstruct URL with transformations
      final baseUrl =
          'https://res.cloudinary.com/${CloudinaryConfig.cloudName}/image/upload';
      final publicId = pathSegments
          .skip(4)
          .join('/'); // Skip version and format

      return '$baseUrl/$transformationString/$publicId';
    } catch (e) {
      print('Error creating optimized URL: $e');
      return originalUrl; // Return original URL if transformation fails
    }
  }

  // Get thumbnail URL
  String getThumbnailUrl(String originalUrl, {int size = 150}) {
    return getOptimizedImageUrl(
      originalUrl,
      width: size,
      height: size,
      quality: 'auto',
      format: 'auto',
    );
  }

  // Get compressed URL for mobile
  String getCompressedUrl(String originalUrl, {int maxWidth = 800}) {
    return getOptimizedImageUrl(
      originalUrl,
      width: maxWidth,
      quality: '80',
      format: 'auto',
    );
  }
}
