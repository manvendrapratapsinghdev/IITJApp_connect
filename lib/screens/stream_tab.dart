import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../models/post.dart';
import '../services/post_service.dart';
import '../utils/utilities.dart';
import '../utils/avatar_utils.dart';
import '../services/likes_comments_service.dart';
import 'create_stream_screen.dart';
import 'stream_detail_screen.dart';
import 'all_comments_screen.dart';
import 'edit_post_screen.dart';

class StreamTab extends StatefulWidget {
  final String? userToken;
  final String? userRole;

  const StreamTab({super.key, this.userToken, this.userRole});

  @override
  State<StreamTab> createState() => _StreamTabState();
}

class _StreamTabState extends State<StreamTab>
    with AutomaticKeepAliveClientMixin {
  // Use the singleton instance of PostService
  final PostService _postService = PostService.instance;
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  List<Post> _posts = [];
  bool _isLoading =
      false; // Start with false, will be set to true in _loadPosts
  bool _isLoadingMore = false;
  int _currentPage = 1;
  bool _hasNextPage = true;
  String? _errorMessage;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    if (!_hasInitialized) {
      _loadPosts();
      _hasInitialized = true;
    }
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final currentPixels = _scrollController.position.pixels;
    final maxScrollExtent = _scrollController.position.maxScrollExtent;
    final threshold = maxScrollExtent - 200;

    // Debug: Scroll position tracking
    // pixels=$currentPixels, max=$maxScrollExtent, threshold=$threshold
    // isLoadingMore=$_isLoadingMore, hasNextPage=$_hasNextPage, currentPage=$_currentPage

    // Trigger pagination when user is near the bottom (within 200 pixels)
    if (currentPixels >= threshold) {
      // Reached threshold! Checking conditions...
      if (!_isLoadingMore && _hasNextPage) {
        // TRIGGERING PAGINATION: Loading next page
        _loadMorePosts();
      } else {
        // PAGINATION BLOCKED: conditions not met
      }
    }
  }

  Future<void> _loadPosts({bool forceRefresh = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _postService.getStreamPosts(
        page: 1,
        limit: 20,
        type: 'all',
        forceRefresh: forceRefresh, // Pass forceRefresh parameter
      );

      if (response.success) {
        setState(() {
          _posts = response.posts;
          _currentPage = response.currentPage;
          _hasNextPage = response.hasNextPage;
          _isLoading = false;
        });
      } else {
        throw Exception(response.message);
      }
    } catch (error) {
      setState(() {
        _posts = [];
        _currentPage = 1;
        _hasNextPage = false;
        _isLoading = false;
        _errorMessage = 'Failed to load posts. Please try again.';
      });
    }
  }

  Future<void> _loadMorePosts() async {
    if (_isLoadingMore || !_hasNextPage) {
      return;
    }

    final nextPage = _currentPage + 1;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await _postService.getStreamPosts(
        page: nextPage,
        limit: 20,
        type: 'all',
      );

      if (response.success) {
        setState(() {
          _posts.addAll(response.posts);
          _currentPage = response.currentPage;
          _hasNextPage = response.hasNextPage;
          _isLoadingMore = false;
        });
      } else {
        setState(() {
          _isLoadingMore = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message)),
        );
      }
    } catch (error) {
      setState(() {
        _isLoadingMore = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading more posts: $error')),
      );
    }
  }

  Future<void> _refreshPosts() async {
    _currentPage = 1;
    _hasNextPage = true;
    await _loadPosts(forceRefresh: true); // Reuse _loadPosts with forceRefresh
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
        _refreshPosts(); // Refresh the posts list
      }
    });
  }

  void _onPostUpdated(Post updatedPost) {
    setState(() {
      final index = _posts.indexWhere((p) => p.id == updatedPost.id);
      if (index != -1) {
        _posts[index] = updatedPost;
      }
    });
  }

  void _onCommentsPressed(Post post) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AllCommentsScreen(
          post: post,
          onPostUpdated: () {
            // Force refresh stream list when comments are modified
            _refreshPosts();
          },
        ),
      ),
    );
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

        final response = await _postService.deleteStreamPost(
          postId: post.id!,
        );

        // Close loading dialog
        Navigator.of(context).pop();

        if (response.success) {
          // Remove post from local list
          setState(() {
            _posts.removeWhere((p) => p.id == post.id);
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.success,
            ),
          );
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
    super.build(context); // Required by AutomaticKeepAliveClientMixin
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _refreshPosts,
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.text),
                ),
              )
            : _posts.isEmpty
                ? ListView(
                    // Ensure RefreshIndicator works even with no posts
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height -
                            MediaQuery.of(context).padding.top -
                            kToolbarHeight -
                            100, // Account for app bar and bottom padding
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.dynamic_feed_outlined,
                                size: 64,
                                color: AppColors.accent,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No Posts Available',
                                style: AppTextStyles.subheading,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _errorMessage ??
                                    'Be the first to create a post!',
                                style: AppTextStyles.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding:
                        const EdgeInsets.all(AppSpacing.cardToScreenPadding),
                    itemCount: _posts.length + (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _posts.length) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(AppColors.text),
                            ),
                          ),
                        );
                      }

                      final post = _posts[index];
                      return Card(
                        color: post.isAnnouncement
                            ? AppColors.announcementCard
                            : AppColors.card,
                        elevation: AppSpacing.cardElevation,
                        shadowColor: AppColors.text.withOpacity(0.3),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppSpacing.cardBorderRadius),
                          side: BorderSide(
                            color: AppColors.border.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => StreamDetailScreen(
                                  post: post,
                                  onPostUpdated: () {
                                    // Force refresh stream list when returning
                                    _refreshPosts();
                                  },
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(
                              AppSpacing.cardBorderRadius),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                                AppSpacing.cardInternalPadding,
                                AppSpacing.cardInternalPadding,
                                AppSpacing.cardInternalPadding,
                                8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Post Title
                                Text(
                                  post.title,
                                  style: AppTextStyles.subheading,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),

                                // Post Description
                                Text(
                                  post.description,
                                  style:
                                      AppTextStyles.body.copyWith(height: 1.5),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (post.link.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  GestureDetector(
                                    onTap: () =>
                                        Utilities.openUrl(context, post.link),
                                    child: Text('Open Link',
                                        style: AppTextStyles.link),
                                  ),
                                ],
                                // Divider after link (if present) or after description
                                const SizedBox(height: 12),
                                Divider(
                                  color: AppColors.border.withOpacity(0.2),
                                  thickness: 0.5,
                                  height: 1,
                                ),

                                // // Divider line
                                // Divider(
                                //   color: AppColors.border.withOpacity(0.3),
                                //   thickness: 1,
                                //   height: 4,
                                // ),
                                const SizedBox(height: 8),
                                // Poster info block (avatar + name + time stacked)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AvatarUtils.buildUserAvatar(
                                      profilePicture:
                                          null, // Post model doesn't have poster profile picture
                                      fullName: post.posterName,
                                      radius: 18,
                                      onTap: () {
                                        // TODO: Navigate to poster profile
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'Profile for: ${post.posterName}'),
                                            duration:
                                                const Duration(seconds: 2),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            post.posterName,
                                            style: AppTextStyles.body.copyWith(
                                                fontWeight: FontWeight.w600),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            Utilities.formatPostDate(
                                                post.createdAt, post.updatedAt),
                                            style: AppTextStyles.bodySmall
                                                .copyWith(
                                                    color: AppColors.text
                                                        .withOpacity(0.7)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                // Like, Comment, Share Bar with Menu in same line
                                Row(
                                  children: [
                                    // Like Icon & Count
                                    GestureDetector(
                                      onTap: () async {
                                        if (post.id == null) return;
                                        if (post.isLiked) {
                                          final response =
                                              await LikesCommentsService
                                                  .instance
                                                  .unlikePost(post.id!);
                                          if (response.success) {
                                            _onPostUpdated(post.copyWith(
                                              isLiked: response.isLiked,
                                              likesCount: response.likesCount,
                                            ));
                                          }
                                        } else {
                                          final response =
                                              await LikesCommentsService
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
                                                ? AppColors.priorityRed
                                                : AppColors.text
                                                    .withOpacity(0.6),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${post.likesCount > 0 ? post.likesCount : 0} like',
                                            style: AppTextStyles.bodySmall
                                                .copyWith(
                                              color: post.isLiked
                                                  ? AppColors.accent
                                                  : AppColors.text
                                                      .withOpacity(0.6),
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
                                      onTap: () => _onCommentsPressed(post),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.chat_bubble_outline,
                                            color:
                                                AppColors.text.withOpacity(0.6),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${post.commentsCount > 0 ? post.commentsCount : 0} comment',
                                            style: AppTextStyles.bodySmall
                                                .copyWith(
                                              color: AppColors.text
                                                  .withOpacity(0.6),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Show share button only if post has a link

                                    const SizedBox(width: 16),
                                    // Share Icon & Label
                                    GestureDetector(
                                      onTap: () async {
                                        await Utilities.sharePostWithAppLink(
                                          context: context,
                                          postTitle: post.title,
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12.0,
                                          horizontal: 8.0,
                                        ),
                                        child: Row(
                                          children: [
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.share,
                                              color: AppColors.text
                                                  .withOpacity(0.6),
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
                                          Utilities.canManagePost(
                                              post.posterUserId);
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
                                                    size: 20,
                                                    color: AppColors.accent),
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
                                                    size: 20,
                                                    color: AppColors.error),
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
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => CreateStreamScreen(
                userRole: widget.userRole,
              ),
            ),
          );

          // Refresh the stream if a post was created
          if (result == true) {
            _refreshPosts();
          }
        },
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.accent,
        elevation: 8,
        shape: CircleBorder(
          side: BorderSide(color: AppColors.accent, width: 3),
        ),
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }
}
