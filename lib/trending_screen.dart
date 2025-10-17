import 'package:flutter/material.dart';
import 'services/firestore_service.dart';
import 'models/post_model.dart';
import 'widgets/posts_list.dart';

class TrendingScreen extends StatefulWidget {
  const TrendingScreen({super.key});

  @override
  State<TrendingScreen> createState() => _TrendingScreenState();
}

class _TrendingScreenState extends State<TrendingScreen> {
  final FirestoreService _firestore = FirestoreService();
  String _selectedPeriod = 'Today';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Trending'),
        backgroundColor: const Color(0xFF111111),
      ),
      body: Column(
        children: [
          // Period selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildPeriodChip('Today'),
                const SizedBox(width: 8),
                _buildPeriodChip('This Week'),
                const SizedBox(width: 8),
                _buildPeriodChip('All Time'),
              ],
            ),
          ),
          const Divider(color: Colors.grey, height: 1),
          // Trending posts
          Expanded(
            child: StreamBuilder(
              stream: _firestore.getTrendingPosts(_getPeriodDays()),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                final querySnapshot = snapshot.data;
                final posts =
                    querySnapshot != null
                        ? querySnapshot.docs
                            .map((doc) => PostModel.fromFirestore(doc))
                            .toList()
                        : [];

                if (posts.isEmpty) {
                  return const Center(
                    child: Text(
                      'No trending posts',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  );
                }

                // Sort by engagement (likes + comments)
                posts.sort((a, b) {
                  final aScore = a.likesCount + (a.commentsCount * 2);
                  final bScore = b.likesCount + (b.commentsCount * 2);
                  return bScore.compareTo(aScore);
                });

                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        if (index < 3)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.trending_up,
                                  color:
                                      index == 0
                                          ? Colors.amber
                                          : index == 1
                                          ? Colors.grey[400]
                                          : Colors.brown[300],
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '#${index + 1} Trending',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        PostCard(post: posts[index]),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String label) {
    final isSelected = _selectedPeriod == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPeriod = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color:
                isSelected ? const Color(0xFF3B82F6) : const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  int _getPeriodDays() {
    switch (_selectedPeriod) {
      case 'Today':
        return 1;
      case 'This Week':
        return 7;
      case 'All Time':
        return 365;
      default:
        return 1;
    }
  }
}
