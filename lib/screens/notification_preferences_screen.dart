import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../models/notification_preferences.dart';
import '../services/notification_preferences_service.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({
    super.key,
  });

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  final NotificationPreferencesService _service =
      NotificationPreferencesService.instance;
  NotificationPreferences? _preferences;
  NotificationPreferences? _originalPreferences;
  bool _isLoading = true;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await _service.getPreferences();
      if (!mounted) return;

      setState(() {
        _preferences = prefs;
        _originalPreferences = NotificationPreferences.fromJson(prefs.toJson());
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Failed to load notification preferences: ${e.toString()}'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _savePreferences() async {
    if (_preferences == null) return;

    setState(() => _isLoading = true);
    try {
      await _service.updatePreferences(_preferences!);
      _originalPreferences =
          NotificationPreferences.fromJson(_preferences!.toJson());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Preferences saved successfully')),
        );
        setState(() {
          _hasChanges = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save preferences'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  bool _checkHasChanges() {
    if (_preferences == null || _originalPreferences == null) return false;

    final currentJson = _preferences!.toJson();
    final originalJson = _originalPreferences!.toJson();
    return currentJson.toString() != originalJson.toString();
  }

  Future<bool> _onWillPop() async {
    if (_hasChanges) {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Unsaved Changes'),
          content: Text(
              'You have unsaved changes. Do you want to save them before leaving?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Discard'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Save'),
            ),
          ],
        ),
      );

      if (result == true) {
        await _savePreferences();
      }
    }
    return true;
  }

  void _updatePreference(String key, bool value) {
    if (_preferences == null) return;

    setState(() {
      switch (key) {
        case 'master':
          _preferences = _preferences!.copyWith(masterNotifications: value);
          break;
        case 'post':
          _preferences = _preferences!.copyWith(postNotifications: value);
          break;
        case 'notes':
          _preferences = _preferences!.copyWith(notesNotifications: value);
          break;
        case 'announcement':
          _preferences =
              _preferences!.copyWith(announcementNotifications: value);
          break;
        case 'connection':
          _preferences = _preferences!.copyWith(connectionNotifications: value);
          break;
        case 'schedule':
          _preferences = _preferences!.copyWith(scheduleNotifications: value);
          break;
      }
      _hasChanges = _checkHasChanges();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        title: Text(
          'Notification Preferences',
          style: AppTextStyles.heading,
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildMasterSwitch(),
                SizedBox(height: 16),
                _buildNotificationOptionsCard(),
                SizedBox(height: 24),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.0, 0, 16.0,
                      20.0 + MediaQuery.of(context).padding.bottom),
                  child: SizedBox(
                    width: double.infinity,
                    height: AppSpacing.buttonHeight,
                    child: ElevatedButton(
                      onPressed: _hasChanges ? _savePreferences : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _hasChanges
                            ? AppColors.card
                            : AppColors.card.withOpacity(0.5),
                        foregroundColor: AppColors.text,
                        side: BorderSide(
                          color: _hasChanges
                              ? AppColors.accent
                              : AppColors.accent.withOpacity(0.5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppSpacing.buttonBorderRadius),
                        ),
                        elevation: AppSpacing.buttonElevation,
                      ),
                      child: Text(
                        'Update Preferences',
                        style: AppTextStyles.button.copyWith(
                          fontWeight: FontWeight.w600,
                          color: _hasChanges
                              ? AppColors.text
                              : AppColors.text.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMasterSwitch() {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      shadowColor: AppColors.text.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(
          'Enable All Notifications',
          style: AppTextStyles.subheading
              .copyWith(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Master control for all notifications',
          style: AppTextStyles.body,
        ),
        trailing: SizedBox(
          height: 20,
          width: 36,
          child: Switch(
            value: _preferences?.masterNotifications ?? false,
            onChanged: (value) => _updatePreference('master', value),
            activeThumbColor: AppColors.accent,
            activeTrackColor: AppColors.background,
            inactiveTrackColor: AppColors.card,
            inactiveThumbColor: AppColors.text,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationOptionsCard() {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      shadowColor: AppColors.text.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildNotificationSwitch(
            'Post Notifications',
            'Get notified about new posts',
            _preferences?.postNotifications ?? false,
            (value) => _updatePreference('post', value),
          ),
          Divider(
            height: 1,
            color: AppColors.border,
            indent: 16,
            endIndent: 16,
          ),
          _buildNotificationSwitch(
            'Notes Notifications',
            'Get notified about new notes',
            _preferences?.notesNotifications ?? false,
            (value) => _updatePreference('notes', value),
          ),
          Divider(
            height: 1,
            color: AppColors.border,
            indent: 16,
            endIndent: 16,
          ),
          _buildNotificationSwitch(
            'Announcement Notifications',
            'Get notified about new announcements',
            _preferences?.announcementNotifications ?? false,
            (value) => _updatePreference('announcement', value),
          ),
          // const Divider(
          // _buildNotificationSwitch(
          //   'Connection Notifications',
          //   'Get notified about new connections',
          //   _preferences.connectionNotifications,
          //   (value) => _updatePreference('connection', value),
          // ),
          Divider(
            height: 1,
            color: AppColors.border,
            indent: 16,
            endIndent: 16,
          ),
          _buildNotificationSwitch(
            'Schedule Notifications',
            'Get notified about schedule updates',
            _preferences?.scheduleNotifications ?? false,
            (value) => _updatePreference('schedule', value),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSwitch(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      title: Text(
        title,
        style: AppTextStyles.subheading
            .copyWith(fontSize: 18, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.body,
      ),
      trailing: SizedBox(
        height: 20,
        width: 36,
        child: Switch(
          value: value && (_preferences?.masterNotifications ?? false),
          onChanged:
              (_preferences?.masterNotifications ?? false) ? onChanged : null,
          activeThumbColor: AppColors.accent,
          activeTrackColor: AppColors.background,
          inactiveTrackColor: AppColors.card,
          inactiveThumbColor: AppColors.text,
        ),
      ),
    );
  }
}
