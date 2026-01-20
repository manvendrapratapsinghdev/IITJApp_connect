import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../services/notification_service.dart';
import '../models/notification.dart' as model;
import '../models/post.dart';
import '../utils/utilities.dart';
import '../utils/avatar_utils.dart';
import '../screens/stream_detail_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationService _notificationService = NotificationService.instance;
  final ScrollController _scrollController = ScrollController();

  List<model.Notification> _notifications = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasNextPage = true;
  String? _errorMessage;
  String _currentFilter = 'all'; // all, read, unread
  int _unreadCount = 0;
  bool _isMarkingAllRead = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadNotifications();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent * 0.8 &&
        !_isLoadingMore &&
        _hasNextPage) {
      _loadMoreNotifications();
    }
  }

  Future<void> _loadNotifications() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _notificationService.getNotifications(
        page: 1,
        limit: 20,
      );

      if (response.success) {
        setState(() {
          _notifications = response.notifications;
          _currentPage = response.currentPage;
          _hasNextPage = response.hasNextPage;
          _unreadCount = response.unreadCount;
          _isLoading = false;
        });
      } else {
        throw Exception(response.message);
      }
    } catch (error) {
      // Error loading notifications - silently handled
      if (mounted) {
        setState(() {
          _notifications = [];
          _currentPage = 1;
          _hasNextPage = false;
          _isLoading = false;
          _errorMessage = 'Failed to load notifications. Please try again.';
        });
      }
    }
  }

  Future<void> _loadMoreNotifications() async {
    if (_isLoadingMore || !_hasNextPage) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await _notificationService.getNotifications(
        page: _currentPage + 1,
        limit: 20,
      );

      if (response.success) {
        setState(() {
          _notifications.addAll(response.notifications);
          _currentPage = response.currentPage;
          _hasNextPage = response.hasNextPage;
          _isLoadingMore = false;
        });
      } else {
        setState(() {
          _isLoadingMore = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.message)),
          );
        }
      }
    } catch (error) {
      setState(() {
        _isLoadingMore = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading more notifications: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Announcements',
          style: AppTextStyles.heading,
        ),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.text)),
      );
    }

    if (_notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: AppColors.accent,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'No announcements yet',
              style: AppTextStyles.noText,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: Column(
        children: [
          if (_errorMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.error),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: AppColors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style:
                          AppTextStyles.body.copyWith(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
              itemCount: _notifications.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _notifications.length) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.text)),
                    ),
                  );
                }

                final notification = _notifications[index];
                return _buildNotificationCard(notification);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(model.Notification notification) {
    final bool isUnread = !notification.isRead;
    final Map<String, dynamic>? poster = notification.data?['poster'];
    final String posterName = poster?['name'] ?? 'System';
    final String posterRole = poster?['role'] ?? '';
    final String link = notification.data?['link'] ?? '';

    return Card(
      color: AppColors.announcementCard,
      elevation: AppSpacing.cardElevation,
      shadowColor: AppColors.text.withOpacity(0.3),
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.border.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          final post = Post(
            id: notification.id,
            title: notification.title,
            description: notification.message,
            link: link,
            posterName: posterName,
            posterRole: posterRole,
            date: notification.createdAt,
            createdAt: notification.createdAt,
            updatedAt: notification.updatedAt,
            isAnnouncement: true,
            type: notification.type,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StreamDetailScreen(post: post),
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.title,
                style: AppTextStyles.subheading.copyWith(
                  fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                  color: AppColors.text,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                notification.message,
                style: AppTextStyles.body.copyWith(height: 1.5),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (link.isNotEmpty) ...[
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => Utilities.openUrl(context, link),
                  child: Text(
                    'Open Link',
                    style: AppTextStyles.link,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  AvatarUtils.buildUserAvatar(
                    profilePicture:
                        null, // Notification doesn't have poster profile picture
                    fullName: posterName,
                    radius: 16,
                    onTap: () {
                      // TODO: Navigate to poster profile
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Profile for: $posterName'),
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
                          'By: $posterName',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Text(
                          Utilities.formatPostDate(
                              notification.createdAt, notification.updatedAt),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'quiz':
      case 'academic':
        return Icons.quiz;
      case 'assignment':
        return Icons.assignment;
      case 'material':
        return Icons.description;
      case 'schedule':
        return Icons.schedule;
      case 'social':
        return Icons.people;
      case 'admin':
        return Icons.admin_panel_settings;
      case 'system':
        return Icons.settings;
      default:
        return Icons.notifications;
    }
  }
}
