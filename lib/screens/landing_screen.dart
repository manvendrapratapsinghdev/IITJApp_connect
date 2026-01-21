import 'package:flutter/material.dart';
import '../services/Session/session_manager.dart';
import '../services/Session/device_token_service.dart';
import '../constants/theme.dart';
import '../constants/navigation_constants.dart';
import 'stream_tab.dart';
import 'semester_tab.dart';
import 'faculty_screen.dart';
import 'network_tab.dart';
import 'profile_tab.dart';
import 'weekend_classes_screen.dart';
import 'notification_screen.dart';
import 'subject_detail_screen.dart';
import 'stream_detail_screen.dart';
import 'schedule_list_page.dart';
import '../services/firebase_messaging_service.dart';
import '../services/post_service.dart';

class LandingScreen extends StatefulWidget {
  final Map<String, dynamic>? notificationData;

  const LandingScreen({
    super.key,
    this.notificationData,
  });

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  Map<String, dynamic>? _refreshedUserData;

  @override
  void initState() {
    super.initState();
    // Add lifecycle observer
    WidgetsBinding.instance.addObserver(this);
    _checkNotifications();
    _initializeDeviceToken();

    // Set context for in-app notifications after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FirebaseMessagingService.instance.setContext(context);
    });
  }

  /// Update device token for logged-in users
  void _initializeDeviceToken() async {
    try {
      debugPrint('🔔 Updating device token for logged-in user...');
      // DeviceTokenService is already initialized in main.dart
      // Just update the token for the current user if needed
      final token = SessionManager.instance.authToken;
      if (token != null) {
        // Add delay to ensure session is fully saved after login
        await Future.delayed(const Duration(seconds: 7));
        
        await DeviceTokenService.instance.updateTokenForUser();
        debugPrint('✅ Device token updated for logged-in user');
      }
    } catch (error) {
      debugPrint('⚠️ Failed to update device token: $error');
    }
  }

  @override
  void dispose() {
    // Similar to viewDidDisappear (final)
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Similar to viewWillAppear/viewDidDisappear
    if (state == AppLifecycleState.resumed) {
      // App came to foreground - like viewWillAppear
      print('🔄 App resumed - checking for notifications');
      _checkNotifications();
    }
  }

  void _checkNotifications() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.notificationData != null) {
        _handleNotificationData(widget.notificationData!);
      }
      final pendingData =
          FirebaseMessagingService.instance.pendingNotificationData;
      if (pendingData != null) {
        _handleNotificationData(pendingData);
        FirebaseMessagingService.instance.clearPendingNotificationData();
      }
    });
  }

  /// Handle notification data and navigate to appropriate screen
  void _handleNotificationData(Map<String, dynamic> notificationData) {
    try {
      final notificationType =
          notificationData['notification_type'] as String? ??
              notificationData['type'] as String?;
      switch (notificationType) {
        case 'new_post':
          // For new posts, open stream detail screen
          final postId = notificationData['post_id'] as String?;
          if (postId != null && postId.isNotEmpty) {
            _openStreamDetail(postId);
          }
          break;
        case 'new_announcement':
          _openNotificationScreen();
          break;
        case 'new_notes':
          final subjectId = notificationData['subject_id'] as String?;
          if (subjectId != null && subjectId.isNotEmpty) {
            _openSubjectDetail(subjectId);
          }
          break;
        default:
          break;
      }
    } catch (error) {
      debugPrint('❌ Error handling notification data: $error');
    }
  }

  /// Open notification screen
  void _openNotificationScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => NotificationScreen(),
      ),
    );
  }

  /// Open subject detail screen
  void _openSubjectDetail(String subjectId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SubjectDetailScreen(
          subjectId: int.tryParse(subjectId) ?? 0,
        ),
      ),
    );
  }

  /// Open stream detail screen
  Future<void> _openStreamDetail(String postId) async {
    final parsedPostId = int.tryParse(postId) ?? 0;
    final post = await PostService.instance.getPost(
      postId: parsedPostId,
    );

    if (post != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => StreamDetailScreen(
            post: post,
          ),
        ),
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not load post details'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // Get current user data (refreshed if available, otherwise original)
  Map<String, dynamic>? get _currentUserData =>
      _refreshedUserData ?? SessionManager.instance.userData;

  List<Widget> get _tabs => <Widget>[
        StreamTab(),
        SemesterTab(),
        const FacultyScreen(),
        const WeekendClassesScreen(),
        ScheduleListPage(),
        NetworkTab(),
      ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  /// Centralized session expiration handler
  static void handleSessionExpired(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.person_outline,
            size: 28,
            color: AppColors.text,
          ),
          onPressed: () {
            // Navigate to profile screen as a new page
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => Scaffold(
                  backgroundColor: AppColors.background,
                  appBar: AppBar(
                    title: Text('Profile', style: AppTextStyles.heading),
                    backgroundColor: AppColors.header,
                    foregroundColor: AppColors.text,
                    centerTitle: true,
                  ),
                  body: const ProfileTab(),
                ),
              ),
            );
          },
        ),
        title: Text('AI-Gyan Connect',
            style: AppTextStyles.heading.copyWith(letterSpacing: 0.2)),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        centerTitle: true,
        actions: [
          // Announcement Icon
          IconButton(
            icon: Icon(
              Icons.campaign, // Loudspeaker icon - best for announcements
              size: 28,
              color: AppColors.text, // Same dark blue as selected tabs
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => NotificationScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8), // Add spacing after the icons
        ],
        elevation: 4,
        automaticallyImplyLeading: false,
      ),
      body: _tabs[_selectedIndex],
      bottomNavigationBar: Container(
        color: AppColors.header,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: MediaQuery.of(context).size.width,
            ),
            child: IntrinsicWidth(
              child: BottomNavigationBar(
                backgroundColor: AppColors.header,
                items: <BottomNavigationBarItem>[
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dynamic_feed, 
                        color: AppColors.text, 
                        size: NavigationConstants.iconSizeDefault),
                    activeIcon: Icon(Icons.dynamic_feed,
                        size: NavigationConstants.iconSizeActive, 
                        color: AppColors.accent),
                    label: 'Stream',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.school, 
                        color: AppColors.text, 
                        size: NavigationConstants.iconSizeDefault),
                    activeIcon: Icon(Icons.school,
                        size: NavigationConstants.iconSizeActive, 
                        color: AppColors.accent),
                    label: 'Trimester',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.badge_outlined, 
                        color: AppColors.text, 
                        size: NavigationConstants.iconSizeDefault),
                    activeIcon: Icon(Icons.badge,
                        size: NavigationConstants.iconSizeActive, 
                        color: AppColors.accent),
                    label: 'Faculty',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.schedule, 
                        color: AppColors.text, 
                        size: NavigationConstants.iconSizeDefault),
                    activeIcon: Icon(Icons.schedule,
                        size: NavigationConstants.iconSizeActive, 
                        color: AppColors.accent),
                    label: 'Classes',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.today_outlined, 
                        color: AppColors.text, 
                        size: NavigationConstants.iconSizeDefault),
                    activeIcon: Icon(Icons.today,
                        size: NavigationConstants.iconSizeActive, 
                        color: AppColors.accent),
                    label: 'Schedule',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.people_outline, 
                        color: AppColors.text, 
                        size: NavigationConstants.iconSizeDefault),
                    activeIcon: Icon(Icons.people,
                        size: NavigationConstants.iconSizeActive, 
                        color: AppColors.accent),
                    label: 'Network',
                  ),
                ],
                currentIndex: _selectedIndex,
                onTap: _onItemTapped,
                type: BottomNavigationBarType.fixed,
                selectedFontSize: NavigationConstants.fontSizeSelected,
                unselectedFontSize: NavigationConstants.fontSizeUnselected,
                selectedItemColor: AppColors.accent,
                unselectedItemColor: AppColors.text,
                showUnselectedLabels: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
