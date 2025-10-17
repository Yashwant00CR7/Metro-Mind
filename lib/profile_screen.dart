import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'providers/auth_provider.dart';
import 'services/firestore_service.dart';
import 'services/cloudinary_storage_service.dart';
import 'services/notification_service.dart';
import 'models/post_model.dart';
import 'widgets/posts_list.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;

  const ProfileScreen({super.key, this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirestoreService _firestore = FirestoreService();
  final CloudinaryStorageService _storage = CloudinaryStorageService();
  final ImagePicker _imagePicker = ImagePicker();
  final NotificationService _notificationService = NotificationService();
  bool _isLoading = false;

  String get _profileUserId =>
      widget.userId ??
      Provider.of<AuthProvider>(context, listen: false).user?.uid ??
      '';

  bool get _isOwnProfile =>
      _profileUserId ==
      Provider.of<AuthProvider>(context, listen: false).user?.uid;

  Future<void> _handleLogout(AuthProvider authProvider) async {
    // Show confirmation dialog with dynamic styling
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF2A2A2A),
            title: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              'Are you sure you want to sign out?',
              style: TextStyle(color: Colors.grey),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Sign Out'),
              ),
            ],
          ),
    );

    if (shouldLogout == true) {
      try {
        _notificationService.showLoading('Signing out...');
        await authProvider.signOut();

        if (mounted) {
          _notificationService.hideNotification();
          _notificationService.showSuccess('Signed out successfully');
          Navigator.of(context).pushReplacementNamed('/login');
        }
      } catch (e) {
        _notificationService.hideNotification();
        _notificationService.showError(
          'Failed to sign out: ${e.toString()}',
          actionLabel: 'Retry',
          onActionPressed: () => _handleLogout(authProvider),
        );
      }
    }
  }

  void _showProfileStats(List<PostModel> posts) {
    final totalLikes = posts.fold<int>(
      0,
      (total, post) => total + post.likesCount,
    );
    final totalComments = posts.fold<int>(
      0,
      (total, post) => total + post.commentsCount,
    );

    _notificationService.showInfo(
      'Profile Stats: ${posts.length} posts, $totalLikes likes, $totalComments comments',
      duration: const Duration(seconds: 4),
    );
  }

  Future<void> _updateProfilePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image == null) {
        _notificationService.showInfo('No image selected');
        return;
      }

      setState(() => _isLoading = true);
      _notificationService.showLoading('Uploading profile photo...');

      String? imageUrl;
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        imageUrl = await _storage.uploadProfileImageFromBytes(
          bytes,
          _profileUserId,
          image.name,
        );
      } else {
        imageUrl = await _storage.uploadProfileImage(
          File(image.path),
          _profileUserId,
        );
      }

      if (imageUrl == null) {
        throw Exception('Failed to upload image to cloud storage');
      }

      await _firestore.updateUserProfile(_profileUserId, {
        'photoURL': imageUrl,
      });

      if (mounted) {
        _notificationService.hideNotification();
        _notificationService.showSuccess(
          'Profile photo updated successfully!',
          actionLabel: 'View',
          onActionPressed: () {
            // Could navigate to full image view
            _notificationService.showInfo('Photo updated in your profile');
          },
        );
      }
    } catch (e) {
      if (mounted) {
        _notificationService.hideNotification();
        _notificationService.showError(
          'Failed to update profile photo: ${e.toString()}',
          duration: const Duration(seconds: 5),
          actionLabel: 'Retry',
          onActionPressed: () => _updateProfilePhoto(),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.userModel;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF111111),
        actions: [
          if (_isOwnProfile) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfileScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _handleLogout(authProvider),
            ),
          ],
        ],
      ),
      body: StreamBuilder(
        stream: _firestore.getUserPosts(_profileUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _notificationService.showError(
                'Failed to load profile data',
                actionLabel: 'Retry',
                onActionPressed: () => setState(() {}),
              );
            });
          }

          final querySnapshot = snapshot.data;
          final List<PostModel> posts =
              querySnapshot != null
                  ? querySnapshot.docs
                      .map((doc) => PostModel.fromFirestore(doc))
                      .toList()
                  : <PostModel>[];

          // Show welcome message for first-time profile view
          if (posts.isNotEmpty && _isOwnProfile) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _notificationService.showSuccess(
                  'Profile loaded with ${posts.length} posts',
                  duration: const Duration(seconds: 2),
                );
              }
            });
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Profile Header
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: const Color(0xFF3B82F6),
                            backgroundImage:
                                currentUser?.photoURL.isNotEmpty == true
                                    ? NetworkImage(currentUser!.photoURL)
                                    : null,
                            child:
                                currentUser?.photoURL.isEmpty == true
                                    ? Text(
                                      currentUser?.displayName.isNotEmpty ==
                                              true
                                          ? currentUser!.displayName[0]
                                              .toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        fontSize: 40,
                                        color: Colors.white,
                                      ),
                                    )
                                    : null,
                          ),
                          if (_isOwnProfile)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _isLoading ? null : _updateProfilePhoto,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF3B82F6),
                                    shape: BoxShape.circle,
                                  ),
                                  child:
                                      _isLoading
                                          ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                          : const Icon(
                                            Icons.camera_alt,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        currentUser?.displayName ?? 'User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentUser?.email ?? '',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      if (currentUser?.bio.isNotEmpty == true) ...[
                        const SizedBox(height: 12),
                        Text(
                          currentUser!.bio,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      if (currentUser?.location.isNotEmpty == true) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Color(0xFF3B82F6),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              currentUser!.location,
                              style: const TextStyle(
                                color: Color(0xFF3B82F6),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 24),
                      // Stats
                      GestureDetector(
                        onTap: () => _showProfileStats(posts),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStatItem('Posts', posts.length.toString()),
                            _buildStatItem(
                              'Likes',
                              posts
                                  .fold<int>(
                                    0,
                                    (total, post) =>
                                        (total + post.likesCount) as int,
                                  )
                                  .toString(),
                            ),
                            _buildStatItem(
                              'Comments',
                              posts
                                  .fold<int>(
                                    0,
                                    (total, post) =>
                                        (total + post.commentsCount) as int,
                                  )
                                  .toString(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.grey, height: 1),
                // User Posts
                if (posts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(Icons.post_add, size: 64, color: Colors.grey[600]),
                        const SizedBox(height: 16),
                        Text(
                          _isOwnProfile ? 'No posts yet' : 'No posts to show',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                        if (_isOwnProfile) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              _notificationService.showInfo(
                                'Create your first post to get started!',
                                actionLabel: 'Create',
                                onActionPressed: () {
                                  Navigator.of(context).pushNamed('/post');
                                },
                              );
                            },
                            child: const Text('Create your first post'),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: posts.length,
                    itemBuilder:
                        (context, index) => PostCard(post: posts[index]),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }
}
