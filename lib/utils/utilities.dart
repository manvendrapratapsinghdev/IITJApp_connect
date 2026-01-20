import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:student/services/Session/device_token_service.dart';
import 'package:student/services/Session/session_manager.dart';
import 'package:student/services/network_service/cache.dart';
import 'package:url_launcher/url_launcher.dart';

/// Utility class for general helper methods
class Utilities {
  /// Returns true if the role is admin or super_admin
  static bool isAdminRole() {
    final currentUserRole = SessionManager.instance.role;
    return currentUserRole == 'admin' || currentUserRole == 'super_admin';
  }

  /// Returns true if the current user is the owner of the post
  static bool isOwner(String? currentUserId, String? posterUserId) {
    debugPrint(
        '🔍 Checking ownership: currentUserId=$currentUserId, posterUserId=$posterUserId');
    return currentUserId != null &&
        posterUserId != null &&
        currentUserId == posterUserId;
  }

  // Check if current user can edit/delete a post (owner or admin)
  static bool canManagePost(String? posterUserId) {
    final currentUserId = SessionManager.instance.userId;

    return Utilities.isAdminRole() ||
        Utilities.isOwner(currentUserId, posterUserId);
  }

  static Future<void> openMail(BuildContext context, String email) async {
    final mailUrl = 'mailto:$email';
    await openUrl(context, mailUrl);
  }

  static Future<void> openUrl(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      bool launched = await launchUrl(
        url,
        mode: LaunchMode.platformDefault,
      );
      if (!launched) {
        await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open link'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// Open a phone number using tel: scheme (legacy method for backward compatibility)
  static Future<void> openPhone(BuildContext context, String phone) async {
    final cleaned = phone.trim();
    final telUrl = cleaned.startsWith('tel:') ? cleaned : 'tel:$cleaned';
    await openUrl(context, telUrl);
  }

  /// Dial a phone number directly using native dialer (enhanced method for hyperlinks)
  static Future<void> dialPhone(BuildContext context, String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '').trim();
    final Uri uri = Uri(scheme: 'tel', path: cleaned);
    try {
      if (await canLaunchUrl(uri)) {
        final launched =
            await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!launched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Unable to start dialer')));
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Dialer not available')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Phone launch failed')));
      }
    }
  }

  /// Dynamically detects content type (email, phone, URL) and opens accordingly.
  /// Returns true if a launch attempt was made.
  static Future<bool> openDynamicLink(BuildContext context, String raw) async {
    final value = raw.trim();
    if (value.isEmpty) return false;

    // Email detection
    if (RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      await openMail(context, value);
      return true;
    }

    // Phone detection (basic numeric + optional plus)
    final phoneClean = value.replaceAll(RegExp(r'[^0-9+]'), '');
    if (RegExp(r'^\+?[0-9]{7,}$').hasMatch(phoneClean)) {
      await openPhone(context, phoneClean);
      return true;
    }

    // Prepend https if looks like domain
    String urlCandidate = value;
    if (!urlCandidate.startsWith('http://') &&
        !urlCandidate.startsWith('https://') &&
        RegExp(r'^[A-Za-z0-9.-]+\.[A-Za-z]{2,}').hasMatch(urlCandidate)) {
      urlCandidate = 'https://$urlCandidate';
    }

    // Generic URL attempt if valid URI
    final uri = Uri.tryParse(urlCandidate);
    if (uri != null && uri.scheme.isNotEmpty) {
      await openUrl(context, urlCandidate);
      return true;
    }
    return false;
  }

  /// Share post title with app download link
  /// Works on both iOS and Android
  static Future<void> sharePostWithAppLink({
    required BuildContext context,
    required String postTitle,
  }) async {
    final androidAppLink =
        'https://play.google.com/store/apps/details?id=com.tacrotech.aigyanconnect';
    final iosAppLink = '';

    final shareText = '$postTitle\n\nDownload AIGyanConnect:\n'
        '$androidAppLink';
    try {
      await Share.share(shareText);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sharing: $e')),
        );
      }
    }
  }

  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes < 1) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return formatDateMMM(date);
    }
  }

  /// Returns appropriate date display text based on created_at and updated_at
  /// If both dates are the same, returns "Posted [time]"
  /// If different, returns "Updated [time]"
  static String formatPostDate(DateTime createdAt, DateTime updatedAt) {
    // Compare dates by ignoring seconds for practical purposes
    final createdAtTruncated = DateTime(
      createdAt.year,
      createdAt.month,
      createdAt.day,
      createdAt.hour,
      createdAt.minute,
    );
    final updatedAtTruncated = DateTime(
      updatedAt.year,
      updatedAt.month,
      updatedAt.day,
      updatedAt.hour,
      updatedAt.minute,
    );

    final bool isSameTime =
        createdAtTruncated.isAtSameMomentAs(updatedAtTruncated);

    if (isSameTime) {
      return 'Posted: ${formatDate(createdAt)}';
    } else {
      return 'Updated: ${formatDate(updatedAt)}';
    }
  }

  /// Converts a DateTime to a string in the format '21 Mar 25'
  static String formatDateMMM(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _monthAbbr(date.month);
    final year = date.year % 100;
    return '$day $month, $year';
  }

  static String _monthAbbr(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  static int calculateDaysRemaining(DateTime? targetDate) {
    return targetDate?.difference(DateTime.now()).inDays ?? 0;
  }

  static int calculateHoursRemaining(DateTime? targetDate) {
    return targetDate?.difference(DateTime.now()).inHours ?? 0;
  }

  static int calculateMinutesRemaining(DateTime? targetDate) {
    return targetDate?.difference(DateTime.now()).inMinutes ?? 0;
  }

  /// Clears all stored data, session, API cache, and device tokens
  static Future<void> clearAllUserData() async {
    try {
      debugPrint('🧹 Starting comprehensive user data cleanup...');

      // 1. Clear SessionManager data
      debugPrint('🗑️ Clearing session data...');
      await SessionManager.instance.clearSession();

      // 2. Clear API cache
      debugPrint('🗑️ Clearing API cache...');
      await ApiCacheConfigs.clearAllCache();

      // 3. Clear device token and Firebase messaging data
      debugPrint('🗑️ Clearing device token...');
      await DeviceTokenService.instance.clearToken();

      debugPrint('✅ User data cleanup completed successfully');
    } catch (error) {
      debugPrint('❌ Error during user data cleanup: $error');
      // Even if some cleanup fails, continue with the rest
    }
  }

  /// Gets the day name from DateTime (e.g., Monday, Tuesday, etc.)
  static String getDayName(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return days[date.weekday - 1];
  }
}

/// Extension on String for date parsing utilities
extension DateStringExtension on String {
  /// Parse UTC date string (without 'Z') and convert to local DateTime
  /// Backend sends dates like "2025-09-23 14:30:00" which are UTC but without 'Z'
  /// This method handles the parsing and conversion to local time
  DateTime? parseUtcToLocal() {
    if (isEmpty) return null;
    try {
      // Backend sends UTC dates without 'Z' suffix (e.g., "2025-09-23 14:30:00")
      // We need to treat them as UTC, then convert to local time
      DateTime utcDate;
      if (!endsWith('Z') && !contains('+') && !contains('T')) {
        // Add 'Z' to indicate UTC timezone
        utcDate = DateTime.parse('${this}Z');
      } else {
        utcDate = DateTime.parse(this);
      }
      // Convert UTC to local time
      return utcDate.toLocal();
    } catch (e) {
      return null;
    }
  }

  DateTime? parseDate() {
    if (isEmpty) return null;
    try {
      return DateTime.parse(this);
    } catch (e) {
      return null;
    }
  }
}
