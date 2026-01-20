import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../constants/spacing.dart';
import '../models/post.dart';
import '../models/comment.dart';
import '../services/likes_comments_service.dart';
import '../widgets/comment_card.dart';
import '../widgets/comment_modal.dart';

class AllCommentsScreen extends StatefulWidget {
  final Post post;
  final VoidCallback? onPostUpdated;

  const AllCommentsScreen({
    Key? key,
    required this.post,
    this.onPostUpdated,
  }) : super(key: key);

  @override
  State<AllCommentsScreen> createState() => _AllCommentsScreenState();
}

class _AllCommentsScreenState extends State<AllCommentsScreen> {
  final LikesCommentsService _commentsService = LikesCommentsService.instance;
  final ScrollController _scrollController = ScrollController();

  List<Comment> _comments = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  int _currentPage = 1;
  bool _hasNextPage = true;
  static const int _commentsPerPage = 20;

  @override
  void initState() {
    super.initState();
    _loadComments();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreComments();
    }
  }

  Future<void> _loadComments({bool refresh = false}) async {
    if (_isLoading || _isLoadingMore) return;

    setState(() {
      if (refresh) {
        _isLoading = true;
        _currentPage = 1;
        _hasNextPage = true;
        _comments.clear();
        _errorMessage = null;
      } else {
        _isLoading = true;
      }
    });

    try {
      final response = await _commentsService.getComments(
        postId: widget.post.id!,
        page: _currentPage,
        limit: _commentsPerPage,
      );

      if (response.success) {
        setState(() {
          if (refresh || _currentPage == 1) {
            _comments = response.comments;
          } else {
            _comments.addAll(response.comments);
          }
          _hasNextPage = response.pagination.hasNext;
          _currentPage = response.pagination.page;
          _isLoading = false;
          _errorMessage = null;
        });
      } else {
        setState(() {
          _errorMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (error) {
      setState(() {
        _errorMessage = 'Error loading comments: $error';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreComments() async {
    if (_isLoadingMore || !_hasNextPage || _isLoading) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await _commentsService.getComments(
        postId: widget.post.id!,
        page: _currentPage + 1,
        limit: _commentsPerPage,
      );

      if (response.success) {
        setState(() {
          _comments.addAll(response.comments);
          _hasNextPage = response.pagination.hasNext;
          _currentPage = response.pagination.page;
          _isLoadingMore = false;
        });
      } else {
        setState(() {
          _isLoadingMore = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (error) {
      setState(() {
        _isLoadingMore = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading more comments: $error'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _refreshComments() async {
    await _loadComments(refresh: true);
  }

  void _onCommentAdded(Comment comment) {
    setState(() {
      _comments.insert(0, comment);
    });
    widget.onPostUpdated?.call();
  }

  void _onCommentUpdated(Comment updatedComment) {
    setState(() {
      final index =
          _comments.indexWhere((c) => c.replyId == updatedComment.replyId);
      if (index != -1) {
        _comments[index] = updatedComment;
      }
    });
  }

  void _onCommentDeleted(int commentId) {
    setState(() {
      _comments.removeWhere((c) => c.replyId == commentId);
    });
  }

  void _showAddCommentModal() {
    showCommentModal(
      context: context,
      postId: widget.post.id!,
      onCommentAdded: _onCommentAdded,
    );
  }

  void _showEditCommentModal(Comment comment) {
    showCommentModal(
      context: context,
      postId: widget.post.id!,
      editingComment: comment,
      onCommentUpdated: _onCommentUpdated,
    );
  }

  Widget _buildErrorState() {
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: AppSpacing.smallCardPadding,
      ),
      itemCount: _comments.length + (_isLoadingMore ? 1 : 0),
      separatorBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.smallCardPadding - 4),
        child: Divider(
          color: AppColors.border.withOpacity(0.3),
          thickness: 1,
          height: 1,
        ),
      ),
      itemBuilder: (context, index) {
        if (index == _comments.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.lightAccent),
              ),
            ),
          );
        }
        final comment = _comments[index];
        return CommentCard(
          comment: comment,
          onCommentUpdated: _onCommentUpdated,
          onCommentDeleted: _onCommentDeleted,
          onEditPressed: () => _showEditCommentModal(comment),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No comments yet.',
        style:
            AppTextStyles.body.copyWith(color: AppColors.text.withOpacity(0.6)),
      ),
    );
  }

  Widget _buildCommentsList() {
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: AppSpacing.smallCardPadding,
      ),
      itemCount: _comments.length + (_isLoadingMore ? 1 : 0),
      separatorBuilder: (context, index) => Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.smallCardPadding - 4),
        child: Divider(
          color: AppColors.border.withOpacity(0.3),
          thickness: 1,
          height: 1,
        ),
      ),
      itemBuilder: (context, index) {
        if (index == _comments.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.lightAccent),
              ),
            ),
          );
        }
        final comment = _comments[index];
        return CommentCard(
          comment: comment,
          onCommentUpdated: _onCommentUpdated,
          onCommentDeleted: _onCommentDeleted,
          onEditPressed: () => _showEditCommentModal(comment),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        title: Text(
          _comments.isEmpty ? 'Comments' : 'Comments (${_comments.length})',
          style: AppTextStyles.subheading,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: const [],
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshComments,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.lightAccent),
                        ),
                      )
                    : _errorMessage != null
                        ? _buildErrorState()
                        : _comments.isEmpty
                            ? _buildEmptyState()
                            : _buildCommentsList(),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: AppSpacing.smallCardPadding,
                  right: AppSpacing.smallCardPadding,
                  bottom: 8,
                  top: 4),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _showAddCommentModal,
                  icon: const Icon(Icons.add_comment),
                  label: const Text('Add Comment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lightAccent,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: AppTextStyles.button,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
