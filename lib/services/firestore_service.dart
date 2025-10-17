import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Collections
  CollectionReference get users => _db.collection('users');
  CollectionReference get posts => _db.collection('posts');
  CollectionReference get comments => _db.collection('comments');

  // User Management
  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String displayName,
    String? photoURL,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      await users.doc(uid).set({
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'photoURL': photoURL ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'postCount': 0,
        'followersCount': 0,
        'followingCount': 0,
        ...?additionalData,
      });
    } catch (e) {
      throw Exception('Error creating user profile: ${e.toString()}');
    }
  }

  Future<DocumentSnapshot> getUserProfile(String uid) async {
    try {
      return await users.doc(uid).get();
    } catch (e) {
      throw Exception('Error getting user profile: ${e.toString()}');
    }
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await users.doc(uid).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error updating user profile: ${e.toString()}');
    }
  }

  // Post Management
  Future<String> createPost({
    required String content,
    required String authorName,
    String? authorPhotoURL,
    String? imageUrl,
    String? location,
    List<String>? tags,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('User must be logged in to create a post');
      }

      DocumentReference postRef = await posts.add({
        'uid': currentUserId,
        'authorName': authorName,
        'authorPhotoURL': authorPhotoURL ?? '',
        'content': content,
        'imageUrl': imageUrl ?? '',
        'location': location ?? '',
        'tags': tags ?? [],
        'likes': [],
        'likesCount': 0,
        'commentsCount': 0,
        'sharesCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        ...?additionalData,
      });

      // Update user's post count
      await users.doc(currentUserId).update({
        'postCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return postRef.id;
    } catch (e) {
      throw Exception('Error creating post: ${e.toString()}');
    }
  }

  Future<void> updatePost(String postId, Map<String, dynamic> data) async {
    try {
      await posts.doc(postId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error updating post: ${e.toString()}');
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      // Get post data to check ownership
      DocumentSnapshot postDoc = await posts.doc(postId).get();
      Map<String, dynamic> postData = postDoc.data() as Map<String, dynamic>;

      if (postData['uid'] != currentUserId) {
        throw Exception('You can only delete your own posts');
      }

      await posts.doc(postId).update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update user's post count
      await users.doc(currentUserId).update({
        'postCount': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error deleting post: ${e.toString()}');
    }
  }

  // Get posts with pagination
  Query getPostsQuery({
    int limit = 20,
    DocumentSnapshot? startAfter,
    String? userId,
  }) {
    Query query = posts
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (userId != null) {
      query = query.where('uid', isEqualTo: userId);
    }

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    return query;
  }

  // Stream of posts
  Stream<QuerySnapshot> getPostsStream({int limit = 20, String? userId}) {
    Query query = posts
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (userId != null) {
      query = query.where('uid', isEqualTo: userId);
    }

    return query.snapshots();
  }

  // Like/Unlike post
  Future<void> toggleLike(String postId) async {
    try {
      if (currentUserId == null) {
        throw Exception('User must be logged in to like posts');
      }

      DocumentReference postRef = posts.doc(postId);
      DocumentSnapshot postDoc = await postRef.get();

      if (!postDoc.exists) {
        throw Exception('Post not found');
      }

      Map<String, dynamic> postData = postDoc.data() as Map<String, dynamic>;
      List<dynamic> likes = postData['likes'] ?? [];

      if (likes.contains(currentUserId)) {
        // Unlike
        await postRef.update({
          'likes': FieldValue.arrayRemove([currentUserId]),
          'likesCount': FieldValue.increment(-1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Like
        await postRef.update({
          'likes': FieldValue.arrayUnion([currentUserId]),
          'likesCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('Error toggling like: ${e.toString()}');
    }
  }

  // Comment Management
  Future<String> addComment({
    required String postId,
    required String content,
    String? parentCommentId,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('User must be logged in to comment');
      }

      // Get user data
      DocumentSnapshot userDoc = await getUserProfile(currentUserId!);
      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;

      DocumentReference commentRef = await comments.add({
        'postId': postId,
        'uid': currentUserId,
        'authorName': userData['displayName'] ?? 'Unknown User',
        'authorPhotoURL': userData['photoURL'] ?? '',
        'content': content,
        'parentCommentId': parentCommentId,
        'likes': [],
        'likesCount': 0,
        'repliesCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      // Update post's comment count
      await posts.doc(postId).update({
        'commentsCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // If this is a reply, update parent comment's reply count
      if (parentCommentId != null) {
        await comments.doc(parentCommentId).update({
          'repliesCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      return commentRef.id;
    } catch (e) {
      throw Exception('Error adding comment: ${e.toString()}');
    }
  }

  // Get comments for a post
  Stream<QuerySnapshot> getCommentsStream(String postId) {
    return comments
        .where('postId', isEqualTo: postId)
        .where('isActive', isEqualTo: true)
        .where('parentCommentId', isNull: true) // Only top-level comments
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Get replies for a comment
  Stream<QuerySnapshot> getRepliesStream(String commentId) {
    return comments
        .where('parentCommentId', isEqualTo: commentId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Search posts
  Future<QuerySnapshot> searchPosts(String searchTerm) async {
    try {
      // Note: Firestore doesn't support full-text search natively
      // For better search functionality, consider using Algolia or similar services
      return await posts
          .where('isActive', isEqualTo: true)
          .where('tags', arrayContains: searchTerm.toLowerCase())
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();
    } catch (e) {
      throw Exception('Error searching posts: ${e.toString()}');
    }
  }

  // Get user's posts
  Stream<QuerySnapshot> getUserPostsStream(String userId) {
    return posts
        .where('uid', isEqualTo: userId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Analytics and reporting
  Future<Map<String, dynamic>> getUserStats(String userId) async {
    try {
      DocumentSnapshot userDoc = await getUserProfile(userId);
      if (!userDoc.exists) {
        throw Exception('User not found');
      }

      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;

      // Get total likes across all user's posts
      QuerySnapshot userPosts =
          await posts
              .where('uid', isEqualTo: userId)
              .where('isActive', isEqualTo: true)
              .get();

      int totalLikes = 0;
      int totalComments = 0;
      for (var doc in userPosts.docs) {
        Map<String, dynamic> postData = doc.data() as Map<String, dynamic>;
        totalLikes += (postData['likesCount'] ?? 0) as int;
        totalComments += (postData['commentsCount'] ?? 0) as int;
      }

      return {
        'postCount': userData['postCount'] ?? 0,
        'followersCount': userData['followersCount'] ?? 0,
        'followingCount': userData['followingCount'] ?? 0,
        'totalLikes': totalLikes,
        'totalComments': totalComments,
        'joinedAt': userData['createdAt'],
      };
    } catch (e) {
      throw Exception('Error getting user stats: ${e.toString()}');
    }
  }

  // Bookmark Management
  Future<void> toggleBookmark(String postId) async {
    try {
      if (currentUserId == null) {
        throw Exception('User must be logged in to bookmark posts');
      }

      DocumentReference userRef = users.doc(currentUserId);
      DocumentSnapshot userDoc = await userRef.get();
      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
      List<dynamic> bookmarks = userData['bookmarks'] ?? [];

      if (bookmarks.contains(postId)) {
        // Remove bookmark
        await userRef.update({
          'bookmarks': FieldValue.arrayRemove([postId]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Add bookmark
        await userRef.update({
          'bookmarks': FieldValue.arrayUnion([postId]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('Error toggling bookmark: ${e.toString()}');
    }
  }

  // Get bookmarked posts
  Stream<QuerySnapshot> getBookmarkedPosts(String userId) {
    return users
        .doc(userId)
        .snapshots()
        .asyncMap((userDoc) async {
          if (!userDoc.exists) {
            return _db
                .collection('posts')
                .where(FieldPath.documentId, isEqualTo: 'non_existent_id')
                .get();
          }

          Map<String, dynamic> userData =
              userDoc.data() as Map<String, dynamic>;
          List<dynamic> bookmarks = userData['bookmarks'] ?? [];

          if (bookmarks.isEmpty) {
            return _db
                .collection('posts')
                .where(FieldPath.documentId, isEqualTo: 'non_existent_id')
                .get();
          }

          return await posts
              .where(FieldPath.documentId, whereIn: bookmarks.take(10).toList())
              .where('isActive', isEqualTo: true)
              .get();
        })
        .asyncExpand((snapshot) => Stream.value(snapshot));
  }

  // Check if post is bookmarked
  Future<bool> isPostBookmarked(String postId) async {
    if (currentUserId == null) return false;

    DocumentSnapshot userDoc = await users.doc(currentUserId).get();
    if (!userDoc.exists) return false;

    Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
    List<dynamic> bookmarks = userData['bookmarks'] ?? [];
    return bookmarks.contains(postId);
  }

  // Get trending posts
  Stream<QuerySnapshot> getTrendingPosts(int days) {
    final DateTime cutoffDate = DateTime.now().subtract(Duration(days: days));

    return posts
        .where('isActive', isEqualTo: true)
        .where('createdAt', isGreaterThan: Timestamp.fromDate(cutoffDate))
        .orderBy('createdAt', descending: true)
        .orderBy('likesCount', descending: true)
        .limit(50)
        .snapshots();
  }

  // Get user posts
  Stream<QuerySnapshot> getUserPosts(String userId) {
    return posts
        .where('uid', isEqualTo: userId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Increment share count
  Future<void> incrementShareCount(String postId) async {
    try {
      await posts.doc(postId).update({
        'sharesCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Silently fail - sharing still works even if count doesn't update
      print('Error incrementing share count: ${e.toString()}');
    }
  }
}
