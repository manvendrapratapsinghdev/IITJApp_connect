import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../models/comment.dart';
import '../services/likes_comments_service.dart';

class CommentModal extends StatefulWidget {
  final int postId;
  final Comment? editingComment; // null for add, comment object for edit
  final Function(Comment comment)? onCommentAdded;
  final Function(Comment comment)? onCommentUpdated;

  const CommentModal({
    Key? key,
    required this.postId,
    this.editingComment,
    this.onCommentAdded,
    this.onCommentUpdated,
  }) : super(key: key);

  @override
  State<CommentModal> createState() => _CommentModalState();
}

class _CommentModalState extends State<CommentModal> {
  final TextEditingController _commentController = TextEditingController();
  final LikesCommentsService _commentsService = LikesCommentsService.instance;

  bool _isLoading = false;
  int _characterCount = 0;
  static const int _maxCharacters = 1000;

  bool get _isEditing => widget.editingComment != null;

  @override
  void initState() {
    super.initState();

    // Pre-fill text if editing
    if (_isEditing) {
      _commentController.text = widget.editingComment!.content;
      _characterCount = widget.editingComment!.content.length;
    }

    _commentController.addListener(() {
      setState(() {
        _characterCount = _commentController.text.length;
      });
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _commentController.text.trim().isNotEmpty &&
      _characterCount <= _maxCharacters &&
      !_isLoading;

  Future<void> _submitComment() async {
    if (!_canSubmit) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final content = _commentController.text.trim();
      final response = _isEditing
          ? await _commentsService.editComment(
              commentId: widget.editingComment!.replyId,
              content: content,
            )
          : await _commentsService.addComment(
              postId: widget.postId,
              content: content,
            );

      if (response.success && response.comment != null) {
        if (_isEditing) {
          widget.onCommentUpdated?.call(response.comment!);
        } else {
          widget.onCommentAdded?.call(response.comment!);
        }

        Navigator.of(context).pop();

        // Show success message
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
          _isLoading = false;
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
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting comment: $error'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? 'Edit Comment' : 'Add Comment',
                    style: AppTextStyles.subheading,
                  ),
                  TextButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancel',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text.withOpacity(0.6),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Text Input
              Container(
                constraints: const BoxConstraints(
                  minHeight: 120,
                  maxHeight: 200,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.border,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _commentController,
                  maxLines: null,
                  maxLength: _maxCharacters,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Write your comment...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(12),
                    counterText: '', // Hide default counter
                  ),
                  style: AppTextStyles.body,
                ),
              ),

              const SizedBox(height: 8),

              // Character Counter
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '$_characterCount/$_maxCharacters',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: _characterCount > _maxCharacters
                          ? AppColors.error
                          : AppColors.text.withOpacity(0.6),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Submit Button
              Container(
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _canSubmit
                        ? AppColors.lightAccent
                        : AppColors.text.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: ElevatedButton(
                  onPressed: _canSubmit ? _submitComment : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _canSubmit
                        ? AppColors.lightAccent
                        : AppColors.text.withOpacity(0.3),
                    foregroundColor: AppColors.background,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          _isEditing ? 'Update Comment' : 'Post Comment',
                          style: AppTextStyles.button,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper function to show the modal
void showCommentModal({
  required BuildContext context,
  required int postId,
  Comment? editingComment,
  Function(Comment comment)? onCommentAdded,
  Function(Comment comment)? onCommentUpdated,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => CommentModal(
      postId: postId,
      editingComment: editingComment,
      onCommentAdded: onCommentAdded,
      onCommentUpdated: onCommentUpdated,
    ),
  );
}
