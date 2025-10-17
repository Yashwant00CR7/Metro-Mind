import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:io';
import 'providers/auth_provider.dart';
import 'services/firestore_service.dart';
import 'services/cloudinary_storage_service.dart';
import 'models/user_model.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final TextEditingController _postController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final CloudinaryStorageService _storageService = CloudinaryStorageService();
  final ImagePicker _imagePicker = ImagePicker();

  XFile? _selectedImage;
  bool _isLoading = false;
  String _locationText = '';
  bool _isGettingLocation = false;

  // Method to check if the post button should be enabled
  bool get _canPost =>
      _postController.text.trim().isNotEmpty || _selectedImage != null;

  @override
  void initState() {
    super.initState();
    _postController.addListener(() {
      setState(() {}); // Rebuild to enable/disable the post button
    });
    // Automatically get location when screen opens
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Get address from coordinates (reverse geocoding)
      String locationName =
          'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';

      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          // Build a readable location string
          List<String> addressParts = [];

          if (place.street != null && place.street!.isNotEmpty) {
            addressParts.add(place.street!);
          }
          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            addressParts.add(place.subLocality!);
          }
          if (place.locality != null && place.locality!.isNotEmpty) {
            addressParts.add(place.locality!);
          }
          if (place.administrativeArea != null &&
              place.administrativeArea!.isNotEmpty) {
            addressParts.add(place.administrativeArea!);
          }
          if (place.country != null && place.country!.isNotEmpty) {
            addressParts.add(place.country!);
          }

          if (addressParts.isNotEmpty) {
            // Use first 3 parts for brevity
            locationName = addressParts.take(3).join(', ');
          }

          print('Reverse geocoded: $locationName');
        }
      } catch (e) {
        print('Reverse geocoding failed: $e');
        // Fall back to coordinates if geocoding fails
      }

      if (mounted) {
        setState(() {
          _locationText = locationName;
        });

        print('Location captured: $_locationText');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Location: $locationName')),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not get location: ${e.toString()}'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGettingLocation = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final UserModel? user = authProvider.userModel;
    final String? photo = user?.photoURL;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: ElevatedButton(
              onPressed: (_canPost && !_isLoading) ? _submitPost : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                disabledBackgroundColor: const Color(
                  0xFF3B82F6,
                ).withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child:
                  _isLoading
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : const Text(
                        'Post',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.grey.shade800,
                        backgroundImage:
                            (photo != null && photo.isNotEmpty)
                                ? NetworkImage(photo)
                                : null,
                        child:
                            (photo == null || photo.isEmpty)
                                ? const Icon(Icons.person, color: Colors.white)
                                : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _postController,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'What\'s happening?',
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 18,
                            ),
                            border: InputBorder.none,
                          ),
                          maxLines: null, // Allows for multi-line input
                        ),
                      ),
                    ],
                  ),
                  if (_selectedImage != null) _buildImagePreview(),
                ],
              ),
            ),
          ),
          _buildBottomToolbar(),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_selectedImage == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16.0),
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade800,
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: double.infinity,
              height: 200,
              child:
                  kIsWeb
                      ? Image.network(
                        _selectedImage!.path,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade800,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.white54,
                                size: 48,
                              ),
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey.shade800,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                      )
                      : Image.file(
                        File(_selectedImage!.path),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade800,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.white54,
                                size: 48,
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedImage = null;
                });
              },
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey.shade800, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Location indicator
          if (_locationText.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Color(0xFF3B82F6),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _locationText,
                      style: const TextStyle(
                        color: Color(0xFF3B82F6),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      setState(() => _locationText = '');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Location removed'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.close,
                      color: Color(0xFF3B82F6),
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          // Toolbar buttons
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xFF3B82F6),
                ),
                onPressed: () => _pickImage(ImageSource.gallery),
                tooltip: 'Add photo',
              ),
              IconButton(
                icon: const Icon(
                  Icons.camera_alt_outlined,
                  color: Color(0xFF3B82F6),
                ),
                onPressed: () => _pickImage(ImageSource.camera),
                tooltip: 'Take photo',
              ),
              IconButton(
                icon: Icon(
                  _locationText.isNotEmpty
                      ? Icons.location_on
                      : Icons.location_on_outlined,
                  color: const Color(0xFF3B82F6),
                ),
                onPressed: _getCurrentLocation,
                tooltip: 'Add location',
              ),
              if (_isGettingLocation)
                const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null && mounted) {
        // Validate file exists and is readable
        if (!kIsWeb) {
          final file = File(pickedFile.path);
          if (!await file.exists()) {
            _showErrorSnackBar('Selected image file does not exist');
            return;
          }

          // Check file size (limit to 10MB)
          final fileSize = await file.length();
          if (fileSize > 10 * 1024 * 1024) {
            _showErrorSnackBar(
              'Image size too large. Please select an image smaller than 10MB',
            );
            return;
          }
        }

        setState(() {
          _selectedImage = pickedFile;
        });
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error picking image: ${e.toString()}');
      }
    }
  }

  Future<void> _submitPost() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isAuthenticated || authProvider.user == null) {
      _showErrorSnackBar('Please login to create a post');
      return;
    }

    // Use Firestore user model if available, otherwise fall back to Firebase User
    final firebaseUser = authProvider.user;
    final userModel = authProvider.userModel;

    final authorName =
        userModel?.displayName ??
        firebaseUser?.displayName ??
        firebaseUser?.email ??
        'Anonymous';
    final authorPhoto = userModel?.photoURL ?? firebaseUser?.photoURL ?? '';

    final postContent = _postController.text.trim();

    // Validate post content
    if (postContent.isEmpty && _selectedImage == null) {
      _showErrorSnackBar('Please add some content or an image to your post');
      return;
    }

    if (postContent.length > 500) {
      _showErrorSnackBar(
        'Post content is too long. Maximum 500 characters allowed.',
      );
      return;
    }

    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String? imageUrl;
      if (_selectedImage != null) {
        try {
          // Generate a temporary post ID for Cloudinary folder organization
          final tempPostId = DateTime.now().millisecondsSinceEpoch.toString();

          if (kIsWeb) {
            // For web, use bytes
            final imageBytes = await _selectedImage!.readAsBytes();
            if (imageBytes.isEmpty) {
              throw Exception('Image file is empty or corrupted');
            }

            // Check file size before upload
            if (imageBytes.length > 5 * 1024 * 1024) {
              throw Exception('Image size too large (max 5MB)');
            }

            print('Uploading image (web): ${imageBytes.length} bytes');
            imageUrl = await _storageService.uploadPostImageFromBytes(
              imageBytes,
              tempPostId,
              _selectedImage!.name,
            );
          } else {
            // For mobile, use file path
            final imageFile = File(_selectedImage!.path);
            final fileSize = await imageFile.length();

            if (fileSize > 5 * 1024 * 1024) {
              throw Exception('Image size too large (max 5MB)');
            }

            print('Uploading image (mobile): $fileSize bytes');
            imageUrl = await _storageService.uploadPostImage(
              imageFile,
              tempPostId,
            );
          }

          print('Image uploaded successfully: $imageUrl');
        } catch (imageError) {
          print('Image upload error: $imageError');
          _showErrorSnackBar(
            'Failed to upload image: ${imageError.toString()}',
          );
          setState(() {
            _isLoading = false;
          });
          return;
        }
      }

      await _firestoreService.createPost(
        content: postContent,
        authorName: authorName,
        authorPhotoURL: authorPhoto,
        imageUrl: imageUrl,
        location: _locationText.isNotEmpty ? _locationText : '',
        tags: _extractHashtags(postContent),
        additionalData: const {},
      );

      _showSuccessSnackBar('Post submitted successfully!');

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      _showErrorSnackBar('Error submitting post: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<String> _extractHashtags(String text) {
    final RegExp hashtagRegex = RegExp(r'#\w+');
    final matches = hashtagRegex.allMatches(text);
    return matches.map((match) => match.group(0)!.toLowerCase()).toList();
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }
}
