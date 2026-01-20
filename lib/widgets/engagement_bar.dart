import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../models/post.dart';
import '../services/likes_comments_service.dart';

class EngagementBar extends StatefulWidget {
  final Post post;
  final Function(Post updatedPost)? onPostUpdated;
  final VoidCallback? onCommentsPressed;
  final bool showCounts;

  const EngagementBar({
    Key? key,
    required this.post,
    this.onPostUpdated,
    this.onCommentsPressed,
    this.showCounts = true,
  }) : super(key: key);

  @override
  State<EngagementBar> createState() => _EngagementBarState();
}

class _EngagementBarState extends State<EngagementBar>
    with TickerProviderStateMixin {
  final LikesCommentsService _likesService = LikesCommentsService.instance;

  late AnimationController _likeAnimationController;
  late Animation<double> _likeScaleAnimation;

  bool _isLiking = false;
  late bool _isLiked;
  late int _likesCount;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
    _likesCount = widget.post.likesCount;

    // Setup like animation
    _likeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _likeScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _likeAnimationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _likeAnimationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(EngagementBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.isLiked != widget.post.isLiked ||
        oldWidget.post.likesCount != widget.post.likesCount) {
      setState(() {
        _isLiked = widget.post.isLiked;
        _likesCount = widget.post.likesCount;
      });
    }
  }

  Future<void> _toggleLike() async {
    if (_isLiking || widget.post.id == null) return;

    // Optimistic update
    final originalLiked = _isLiked;
    final originalCount = _likesCount;

    setState(() {
      _isLiking = true;
      _isLiked = !_isLiked;
      _likesCount = _isLiked ? _likesCount + 1 : _likesCount - 1;
    });

    // Trigger animation
    if (_isLiked) {
      _likeAnimationController.forward().then((_) {
        _likeAnimationController.reverse();
      });
    }

    try {
      final response = _isLiked
          ? await _likesService.likePost(widget.post.id!)
          : await _likesService.unlikePost(widget.post.id!);

      if (response.success) {
        // Update with actual server data
        setState(() {
          _isLiked = response.isLiked;
          _likesCount = response.likesCount;
          _isLiking = false;
        });

        // Notify parent of updated post
        if (widget.onPostUpdated != null) {
          final updatedPost = widget.post.copyWith(
            isLiked: response.isLiked,
            likesCount: response.likesCount,
          );
          widget.onPostUpdated!(updatedPost);
        }
      } else {
        // Revert optimistic update on failure
        setState(() {
          _isLiked = originalLiked;
          _likesCount = originalCount;
          _isLiking = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (error) {
      // Revert optimistic update on error
      setState(() {
        _isLiked = originalLiked;
        _likesCount = originalCount;
        _isLiking = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating like: $error'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44, // Minimum touch target
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Like Button
          Expanded(
            child: GestureDetector(
              onTap: _toggleLike,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _likeScaleAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _isLiked ? _likeScaleAnimation.value : 1.0,
                        child: Icon(
                          _isLiked ? Icons.favorite : Icons.favorite_border,
                          color: _isLiked
                              ? AppColors.error
                              : AppColors.text.withOpacity(0.6),
                          size: 20,
                        ),
                      );
                    },
                  ),
                  if (widget.showCounts && _likesCount > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '$_likesCount',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: _isLiked
                            ? AppColors.error
                            : AppColors.text.withOpacity(0.6),
                        fontWeight:
                            _isLiked ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                  if (_isLiking) ...[
                    const SizedBox(width: 6),
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.lightAccent),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Comments Button
          Expanded(
            child: GestureDetector(
              onTap: widget.onCommentsPressed,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    color: AppColors.text.withOpacity(0.6),
                    size: 20,
                  ),
                  if (widget.showCounts && widget.post.commentsCount > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '${widget.post.commentsCount}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.text.withOpacity(0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
