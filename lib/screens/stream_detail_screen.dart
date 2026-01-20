import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart'; // For AppColors
import '../models/post.dart';
import '../models/comment.dart';
import '../utils/utilities.dart';
import '../utils/avatar_utils.dart';
import '../widgets/hyperlink_text.dart';

import '../widgets/comment_card.dart';
import '../widgets/comment_modal.dart';
import 'all_comments_screen.dart';
import 'edit_post_screen.dart';
import '../services/likes_comments_service.dart';
import '../services/post_service.dart';

class StreamDetailScreen extends StatefulWidget {
  final Post post;
  final VoidCallback? onPostUpdated; // Callback to refresh stream list
  const StreamDetailScreen({
    super.key,
    required this.post,
    this.onPostUpdated,
  });

  @override
  State<StreamDetailScreen> createState() => _StreamDetailScreenState();
}

class _StreamDetailScreenState extends State<StreamDetailScreen> {
  late Post _post;
  List<Comment> _topComments = [];
  bool _isLoadingComments = true;
  // Removed error display from Top Comments section; no longer needed.
  // (If future error surfacing is desired, reintroduce this.)
  // String? _errorMessage; // removed as unused

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    _fetchTopComments();
  }

  Future<void> _fetchTopComments() async {
    setState(() {
      _isLoadingComments = true;
    });
    try {
      final response = await LikesCommentsService.instance.getComments(
        postId: _post.id!,
        page: 1,
        limit: 5,
      );

      if (response.success) {
        setState(() {
          _topComments = response.comments;
          _isLoadingComments = false;
          // Update post comment count with the actual total from API
          _post = _post.copyWith(commentsCount: response.pagination.total);
        });
        print('🔍 Top comments updated, count: ${_topComments.length}');
        print('🔍 Total comments from API: ${response.pagination.total}');
      } else {
        print('🔍 Response not successful: ${response.message}');
        setState(() {
          _isLoadingComments = false;
        });
      }
    } catch (e) {
      print('🔍 Error fetching comments: $e');
      setState(() {
        _isLoadingComments = false;
      });
    }
  }

  void _onPostUpdated(Post updatedPost) {
    setState(() {
      _post = updatedPost;
    });
  }

  void _onCommentsPressed() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => AllCommentsScreen(
              post: _post,
              onPostUpdated: widget.onPostUpdated, // Pass callback through
            ),
          ),
        )
        .then((_) => _fetchTopComments());
  }

  void _showAddCommentModal() {
    showCommentModal(
      context: context,
      postId: _post.id!,
      onCommentAdded: (comment) {
        setState(() {
          _topComments.insert(0, comment);
          _post = _post.copyWith(commentsCount: _post.commentsCount + 1);
        });
        // Trigger callback to refresh stream list
        widget.onPostUpdated?.call();
      },
    );
  }

  // Edit post method
  void _editPost(Post post) {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => EditPostScreen(
          post: post,
          onPostUpdated: _onPostUpdated,
        ),
      ),
    )
        .then((result) {
      if (result == true) {
        // Trigger callback to refresh stream list
        widget.onPostUpdated?.call();
      }
    });
  }

  // Delete post method
  Future<void> _deletePost(Post post) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text(
            'Are you sure you want to delete this post? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        final response = await PostService.instance.deleteStreamPost(
          postId: post.id!,
        );

        // Close loading dialog
        Navigator.of(context).pop();

        if (response.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.success,
            ),
          );

          // Trigger callback to refresh stream list and go back
          widget.onPostUpdated?.call();
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (error) {
        // Close loading dialog if still open
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting post: $error'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        title: Text(
          post.isAnnouncement ? 'Announcement' : 'Post',
        ),
        titleTextStyle: AppTextStyles.heading,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
        child: Column(
          children: [
            // Main Post Card
            Card(
              color: AppColors.card,
              elevation: AppSpacing.cardElevation,
              shadowColor: AppColors.text.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(AppSpacing.cardBorderRadius),
                side: BorderSide(
                  color: AppColors.border.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Post Title
                    Text(
                      post.title,
                      style: AppTextStyles.subheading,
                    ),
                    const SizedBox(height: 8),

                    // Notification Badge
                    // if (post.isAnnouncement) ...[
                    //   Container(
                    //     padding:
                    //         const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    //     decoration: BoxDecoration(
                    //       color: AppColors.accent.withOpacity(0.1),
                    //       borderRadius: BorderRadius.circular(20),
                    //       border:
                    //           Border.all(color: AppColors.accent.withOpacity(0.3)),
                    //     ),
                    //     child: Row(
                    //       mainAxisSize: MainAxisSize.min,
                    //       children: [
                    //         Icon(Icons.notifications,
                    //             color: AppColors.accent, size: 18),
                    //         const SizedBox(width: 6),
                    //         Text('Announcement', style: AppTextStyles.caption),
                    //       ],
                    //     ),
                    //   ),
                    //   const SizedBox(height: 12),
                    // ],

                    // Post Description with hyperlink support
                    HyperlinkText(
                      post.description,
                      style: AppTextStyles.body.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      color: AppColors.border.withOpacity(0.3),
                      thickness: 0.5,
                      height: 1,
                    ),

                    // Simple Link Display
                    if (post.link.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => Utilities.openUrl(context, post.link),
                        child: Text(
                          post.link,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.text,
                            decoration: TextDecoration.none,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Poster info block (avatar + name + time stacked)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AvatarUtils.buildUserAvatar(
                          profilePicture:
                              null, // Post model doesn't have poster profile picture
                          fullName: post.posterName,
                          radius: 20,
                          onTap: () {
                            // TODO: Navigate to poster profile
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('Profile for: ${post.posterName}'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.posterName,
                                style: AppTextStyles.body
                                    .copyWith(fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                Utilities.formatPostDate(
                                    post.createdAt, post.updatedAt),
                                style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.text.withOpacity(0.7)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Like, Comment, Share Bar
                    Row(
                      children: [
                        // Like Icon & Count
                        GestureDetector(
                          onTap: () async {
                            if (post.id == null) return;
                            if (post.isLiked) {
                              final response = await LikesCommentsService
                                  .instance
                                  .unlikePost(post.id!);
                              if (response.success) {
                                _onPostUpdated(post.copyWith(
                                  isLiked: response.isLiked,
                                  likesCount: response.likesCount,
                                ));
                              }
                            } else {
                              final response = await LikesCommentsService
                                  .instance
                                  .likePost(post.id!);
                              if (response.success) {
                                _onPostUpdated(post.copyWith(
                                  isLiked: response.isLiked,
                                  likesCount: response.likesCount,
                                ));
                              }
                            }
                          },
                          child: Row(
                            children: [
                              Icon(
                                post.isLiked
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: post.isLiked
                                    ? AppColors.error
                                    : AppColors.text.withOpacity(0.6),
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${post.likesCount > 0 ? post.likesCount : 0} like',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: post.isLiked
                                      ? AppColors.error
                                      : AppColors.text.withOpacity(0.6),
                                  fontWeight: post.isLiked
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Comment Icon & Count
                        GestureDetector(
                          onTap: _onCommentsPressed,
                          child: Row(
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                color: AppColors.text.withOpacity(0.6),
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${post.commentsCount > 0 ? post.commentsCount : 0} comment',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.text.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Share Icon & Label
                        GestureDetector(
                          onTap: () {
                            Utilities.sharePostWithAppLink(
                              context: context,
                              postTitle: post.title,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 4.0,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.share,
                                  color: AppColors.text.withOpacity(0.6),
                                  size: 20,
                                ),
                                const SizedBox(width: 4),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        // Three Dots Menu
                        (() {
                          final canManagePost =
                              Utilities.canManagePost(post.posterUserId);
                          if (!canManagePost) {
                            return const SizedBox.shrink();
                          }
                          return PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _editPost(post);
                              } else if (value == 'delete') {
                                _deletePost(post);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit,
                                        size: 20, color: AppColors.accent),
                                    SizedBox(width: 8),
                                    Text('Edit Post'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete,
                                        size: 20, color: AppColors.error),
                                    SizedBox(width: 8),
                                    Text('Delete Post'),
                                  ],
                                ),
                              ),
                            ],
                            icon: Icon(
                              Icons.more_vert,
                              color: AppColors.text,
                              size: 24,
                            ),
                            offset: const Offset(0, 40),
                          );
                        })(),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Add Comment Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showAddCommentModal,
                        icon: const Icon(Icons.add_comment),
                        label: const Text('Add Comment'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.lightAccent,
                          foregroundColor: AppColors.background,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Top Comments Card (separate from main post)
            Builder(
              builder: (context) {
                // Show only AFTER loading completes and there is at least one loaded top comment.
                final apiFinished = !_isLoadingComments;
                final hasLoadedComments = _topComments.isNotEmpty;
                if (!(apiFinished && hasLoadedComments)) {
                  return const SizedBox.shrink();
                }

                return Column(
                  children: [
                    const SizedBox(height: AppSpacing.cardToScreenPadding),
                    Card(
                      color: AppColors.card,
                      elevation: AppSpacing.cardElevation,
                      shadowColor: AppColors.text.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardBorderRadius),
                        side: BorderSide(
                          color: AppColors.border.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.cardInternalPadding,
                          horizontal: 14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Comments Header
                            Text(
                              'Top Comments',
                              style: AppTextStyles.subheading.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Divider(
                              color: AppColors.border.withOpacity(0.4),
                              thickness: 0.5,
                              height: 1,
                            ),
                            const SizedBox(height: 12),

                            // Comments List
                            ..._topComments.asMap().entries.map((entry) {
                              final index = entry.key;
                              final comment = entry.value;
                              return Column(
                                children: [
                                  CommentCard(
                                    comment: comment,
                                    onCommentUpdated: (updated) {
                                      setState(() {
                                        final idx = _topComments.indexWhere(
                                            (c) =>
                                                c.replyId == updated.replyId);
                                        if (idx != -1)
                                          _topComments[idx] = updated;
                                      });
                                    },
                                    onCommentDeleted: (id) {
                                      setState(() {
                                        _topComments.removeWhere(
                                            (c) => c.replyId == id);
                                        _post = _post.copyWith(
                                            commentsCount:
                                                _post.commentsCount - 1);
                                      });
                                    },
                                    onEditPressed: () => showCommentModal(
                                      context: context,
                                      postId: post.id!,
                                      editingComment: comment,
                                      onCommentUpdated: (updated) {
                                        setState(() {
                                          final idx = _topComments.indexWhere(
                                              (c) =>
                                                  c.replyId == updated.replyId);
                                          if (idx != -1)
                                            _topComments[idx] = updated;
                                        });
                                      },
                                    ),
                                  ),
                                  if (index < _topComments.length - 1) ...[
                                    Divider(
                                      color: AppColors.border.withOpacity(0.3),
                                      thickness: 0.4,
                                      height: 1,
                                    ),
                                    const SizedBox(height: 1),
                                  ],
                                ],
                              );
                            }).toList(),

                            // Show More Comments Button
                            if (_topComments.length >= 5) ...[
                              const SizedBox(height: 1),
                              Divider(
                                color: AppColors.border.withOpacity(0.3),
                                thickness: 0.5,
                                height: 1,
                              ),
                              const SizedBox(height: 2),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: _onCommentsPressed,
                                  child: Text('Show More Comments',
                                      style: AppTextStyles.link),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
