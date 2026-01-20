import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'notification_manager.dart';

/// Service to handle Firebase Cloud Messaging events
/// Simplified approach: just navigate to LandingScreen with notification data
class FirebaseMessagingService {
  static final FirebaseMessagingService _instance =
      FirebaseMessagingService._internal();
  static FirebaseMessagingService get instance => _instance;
  FirebaseMessagingService._internal();

  // Store the latest notification data
  Map<String, dynamic>? _pendingNotificationData;

  // Getter for pending notification data
  Map<String, dynamic>? get pendingNotificationData => _pendingNotificationData;

  // Clear pending notification data after it's consumed
  void clearPendingNotificationData() {
    _pendingNotificationData = null;
  }

  /// Initialize Firebase messaging listeners
  Future<void> initialize() async {
    try {
      print('🔔 Initializing Firebase Messaging Service...');

      // Handle messages when app is in foreground
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle messages when app is opened from notification tap
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('🎯 onMessageOpenedApp triggered!');
        _pendingNotificationData = message.data;
      });

      // Check if app was opened from a notification (when app was terminated)
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        print('🚀 App opened from notification (terminated state)');
        print('📄 Initial message data: ${initialMessage.data}');
        _pendingNotificationData = initialMessage.data;
      }

      print('✅ Firebase Messaging Service initialized successfully');
    } catch (error) {
      print('❌ Error initializing Firebase Messaging Service: $error');
    }
  }

  /// Build context for showing in-app notifications
  BuildContext? _context;

  /// Set the build context for showing in-app notifications
  void setContext(BuildContext context) {
    _context = context;
  }

  /// Handle messages when app is in foreground
  void _handleForegroundMessage(RemoteMessage message) {
    print('📱 Received foreground message:');
    print('  Title: ${message.notification?.title}');
    print('  Body: ${message.notification?.body}');
    print('  Data: ${message.data}');

    // Store the notification data
    _pendingNotificationData = message.data;

    // Show in-app notification if context is available
    if (_context != null) {
      final notificationType = message.data['notification_type'] as String? ??
          message.data['type'] as String?;

      NotificationManager.instance.show(
        context: _context!,
        title: message.notification?.title ?? 'New Notification',
        message: message.notification?.body ?? '',
        type: notificationType,
        onTap: () {
          // Handle notification tap
          if (_pendingNotificationData != null) {
            print(
                '🔔 In-app notification tapped, handling data: $_pendingNotificationData');
            // The navigation logic will be handled by the existing listeners
          }
        },
      );
    } else {
      print('⚠️ Context not available for showing in-app notification');
    }
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🔄 Handling background message: ${message.messageId}');
  print('  Title: ${message.notification?.title}');
  print('  Body: ${message.notification?.body}');
  print('  Data: ${message.data}');
}
