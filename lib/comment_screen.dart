import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/comment_model.dart';
import 'models/post_model.dart';
import 'providers/auth_provider.dart';
import 'services/firestore_service.dart';

class CommentScreen extends StatefulWidget {
  final PostModel post;

  const CommentScreen({super.key, required this.post});

  @override
  State<CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends State<CommentScreen> {
  final FirestoreService _firestore = FirestoreService();
  final TextEditingController _controller = TextEditingController();
  bool _isSending = false;

  Future<void> _sendComment({String? parentCommentId}) async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isSending = true;
    });

    final messenger = ScaffoldMessenger.of(context);
    final focusScope = FocusScope.of(context);

    try {
      await _firestore.addComment(
        postId: widget.post.id,
        content: text,
        parentCommentId: parentCommentId,
      );

      _controller.clear();
      focusScope.unfocus();

      if (mounted) {
        messenger.showSnackBar(const SnackBar(content: Text('Comment posted')));
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Error posting comment: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _showReplySheet(CommentModel comment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final TextEditingController replyController = TextEditingController();
        bool sending = false;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: replyController,
                      decoration: InputDecoration(
                        hintText: 'Reply to ${comment.authorName}',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      minLines: 1,
                      maxLines: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final text = replyController.text.trim();
                      if (text.isEmpty) return;
                      if (sending) return;
                      sending = true;

                      final navigator = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);

                      try {
                        await _firestore.addComment(
                          postId: widget.post.id,
                          content: text,
                          parentCommentId: comment.id,
                        );
                        navigator.pop();
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Reply posted')),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(content: Text('Error: ${e.toString()}')),
                        );
                      } finally {
                        sending = false;
                      }
                    },
                    child: const Text('Send'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.user?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments'),
        backgroundColor: const Color(0xFF111111),
      ),
      backgroundColor: const Color(0xFF121212),
      body: Column(
        children: [
          // Post header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage:
                      widget.post.authorPhotoURL.isNotEmpty
                          ? NetworkImage(widget.post.authorPhotoURL)
                          : null,
                  child:
                      widget.post.authorPhotoURL.isEmpty
                          ? Text(
                            widget.post.authorName.isNotEmpty
                                ? widget.post.authorName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(color: Colors.white),
                          )
                          : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.post.authorName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.post.content,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Colors.grey),

          // Comments list
          Expanded(
            child: StreamBuilder(
              stream: _firestore.getCommentsStream(widget.post.id),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No comments yet. Be the first to comment!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                final comments =
                    docs.map((d) => CommentModel.fromFirestore(d)).toList();

                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: comments.length,
                  separatorBuilder:
                      (_, __) => const Divider(color: Colors.grey),
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundImage:
                            comment.authorPhotoURL.isNotEmpty
                                ? NetworkImage(comment.authorPhotoURL)
                                : null,
                        child:
                            comment.authorPhotoURL.isEmpty
                                ? Text(
                                  comment.authorName.isNotEmpty
                                      ? comment.authorName[0].toUpperCase()
                                      : 'U',
                                  style: const TextStyle(color: Colors.white),
                                )
                                : null,
                      ),
                      title: Text(
                        comment.authorName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            comment.content,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                comment.formattedDate,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () => _showReplySheet(comment),
                                child: const Text(
                                  'Reply',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (comment.repliesCount > 0)
                                StreamBuilder(
                                  stream: _firestore.getRepliesStream(
                                    comment.id,
                                  ),
                                  builder: (context, snapReplies) {
                                    if (!snapReplies.hasData) {
                                      return const SizedBox.shrink();
                                    }
                                    final repliesDocs = snapReplies.data!.docs;
                                    if (repliesDocs.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    final replies =
                                        repliesDocs
                                            .map(
                                              (d) =>
                                                  CommentModel.fromFirestore(d),
                                            )
                                            .toList();
                                    return Padding(
                                      padding: const EdgeInsets.only(left: 4.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children:
                                            replies.map((r) {
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 8.0,
                                                  left: 8.0,
                                                ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 12,
                                                      backgroundImage:
                                                          r
                                                                  .authorPhotoURL
                                                                  .isNotEmpty
                                                              ? NetworkImage(
                                                                r.authorPhotoURL,
                                                              )
                                                              : null,
                                                      child:
                                                          r
                                                                  .authorPhotoURL
                                                                  .isEmpty
                                                              ? Text(
                                                                r
                                                                        .authorName
                                                                        .isNotEmpty
                                                                    ? r.authorName[0]
                                                                        .toUpperCase()
                                                                    : 'U',
                                                                style: const TextStyle(
                                                                  color:
                                                                      Colors
                                                                          .white,
                                                                  fontSize: 12,
                                                                ),
                                                              )
                                                              : null,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            r.authorName,
                                                            style:
                                                                const TextStyle(
                                                                  color:
                                                                      Colors
                                                                          .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  fontSize: 13,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            height: 2,
                                                          ),
                                                          Text(
                                                            r.content,
                                                            style:
                                                                const TextStyle(
                                                                  color:
                                                                      Colors
                                                                          .white,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Input box
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      minLines: 1,
                      maxLines: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed:
                        _isSending || userId == null
                            ? null
                            : () => _sendComment(),
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                    ),
                    child:
                        _isSending
                            ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : const Text('Send'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
