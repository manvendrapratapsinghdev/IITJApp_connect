import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../models/comment.dart';
import '../services/likes_comments_service.dart';
import '../utils/utilities.dart';
import '../services/Session/session_manager.dart';
import 'hyperlink_text.dart';

class CommentCard extends StatefulWidget {
  final Comment comment;
  final int? userId;
  final Function(Comment updatedComment)? onCommentUpdated;
  final Function(int commentId)? onCommentDeleted;
  final VoidCallback? onEditPressed;

  const CommentCard({
    Key? key,
    required this.comment,
    this.userId,
    this.onCommentUpdated,
    this.onCommentDeleted,
    this.onEditPressed,
  }) : super(key: key);

  @override
  State<CommentCard> createState() => _CommentCardState();
}

class _CommentCardState extends State<CommentCard> {
  void _openUserProfile() {
    // TODO: Create or use a profile screen that accepts userId
    // For now, show a snackbar with the userId
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile for user ID: ${widget.comment.userId}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  final LikesCommentsService _commentsService = LikesCommentsService.instance;
  bool _isDeleting = false;

  Future<void> _deleteComment() async {
    if (_isDeleting) return;

    // Show confirmation dialog
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Comment', style: AppTextStyles.subheading),
        content: Text('Are you sure you want to delete this comment?',
            style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel',
                style: AppTextStyles.body
                    .copyWith(color: AppColors.text.withOpacity(0.6))),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Delete',
                style: AppTextStyles.body.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      final response =
          await _commentsService.deleteComment(widget.comment.replyId);

      if (response.success) {
        widget.onCommentDeleted?.call(widget.comment.replyId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        setState(() {
          _isDeleting = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (error) {
      setState(() {
        _isDeleting = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting comment: $error'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showCommentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.text.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.edit, color: AppColors.text),
              title: Text('Edit Comment', style: AppTextStyles.body),
              onTap: () {
                Navigator.of(context).pop();
                widget.onEditPressed?.call();
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: AppColors.error),
              title: Text('Delete Comment',
                  style: AppTextStyles.body.copyWith(color: AppColors.error)),
              onTap: () {
                Navigator.of(context).pop();
                _deleteComment();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar (tap to open profile)
          GestureDetector(
            onTap: _openUserProfile,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.lightAccent.withOpacity(0.2),
              backgroundImage: widget.comment.profilePicture != null
                  ? NetworkImage(widget.comment.profilePicture!)
                  : null,
              child: widget.comment.profilePicture == null
                  ? Text(
                      widget.comment.fullName.isNotEmpty
                          ? widget.comment.fullName[0].toUpperCase()
                          : 'U',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightAccent,
                      ),
                    )
                  : null,
            ),
          ),

          const SizedBox(width: 12),

          // Comment Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User info and timestamp
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _openUserProfile,
                        child: Text(
                          widget.comment.fullName,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    Text(
                      Utilities.formatDate(widget.comment.createdAt),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.text.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // Comment text with generic link/email/phone support
                HyperlinkText(
                  widget.comment.content,
                  style:
                      AppTextStyles.body.copyWith(fontWeight: FontWeight.w400),
                ),

                if (widget.comment.isEdited) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Edited',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.text.withOpacity(0.4),
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Options menu
          if (!_isDeleting && _canShowOptions()) ...[
            GestureDetector(
              onTap: _showCommentOptions,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.more_vert,
                  size: 16,
                  color: AppColors.text.withOpacity(0.5),
                ),
              ),
            ),
          ] else if (_isDeleting) ...[
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.lightAccent),
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _canShowOptions() {
    // Prefer backend flag, but fallback to userId check if needed
    if (widget.comment.isOwnComment == true) return true;
    if (widget.userId != null) {
      final currentUserId = int.tryParse(SessionManager.instance.userId ?? '');
      return currentUserId != null && currentUserId == widget.userId;
    }
    return false;
  }
}
