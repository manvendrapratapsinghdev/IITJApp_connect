import 'package:flutter/material.dart';
import 'package:student/services/Session/session_manager.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:async';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../constants/theme_provider.dart';
import '../services/user_service.dart';
import '../models/user.dart';
import 'settings_screen.dart';

// Widget for "Made from heart by Manvendra" text
class MadeWithHeartWidget extends StatelessWidget {
  const MadeWithHeartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: RichText(
        text: TextSpan(
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.text,
            fontStyle: FontStyle.italic,
          ),
          children: [
            TextSpan(text: 'Made from ❤️ by ', style: AppTextStyles.bodySmall),
            WidgetSpan(
              child: GestureDetector(
                onTap: () async {
                  final url = Uri.parse(
                      'https://www.linkedin.com/in/manvendrapratapsinghdev/');
                  try {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  } catch (e) {
                    print('Could not launch $url');
                  }
                },
                child: Text(
                  'Manvendra',
                  style: AppTextStyles.link.copyWith(
                    color: AppColors.linkColor,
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

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  void _onThemeChanged() {
    if (mounted) setState(() {});
  }

  late final ThemeProvider _themeProvider;
  final UserService _userService = UserService.instance;

  User? _currentUser;
  bool _isLoading = true; // Start with loading state
  String? _errorMessage;
  String _version = '';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();
    _themeProvider = ThemeProvider.instance;
    _themeProvider.addListener(_onThemeChanged);
    _loadCachedUserData();
    _loadVersionInfo();
  }

  @override
  void dispose() {
    _themeProvider.removeListener(_onThemeChanged);
    super.dispose();
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   _loadCachedUserData();
  // }

  // Load cached user data first (instant display)
  Future<void> _loadCachedUserData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // First try to get cached user data from UserService
      final userData = SessionManager.instance.userData;
      if (userData != null && mounted) {
        final user = User.fromJson(userData);
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });
        debugPrint(
            '✅ Profile loaded from SessionManager cache ${SessionManager.instance.authToken}');
      }

      // If no cached data in Session, try User data
      if (mounted && _currentUser == null) {
        final apiResponse = await _userService.getCurrentUserProfile();
        if (apiResponse.success && apiResponse.user != null) {
          final user = apiResponse.user;
          setState(() {
            _currentUser = user;
            _isLoading = false;
          });
          debugPrint('✅ Profile loaded from API');
        }
      }
    } catch (error) {
      debugPrint('❌ Error loading cached user data: $error');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading cached profile: $error';
      });
    }
  }

  Future<void> _loadVersionInfo() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _version = packageInfo.version;
        _buildNumber = packageInfo.buildNumber;
      });
    } catch (e) {
      // If package info fails, use default values from pubspec.yaml
      setState(() {
        _version = '1.0.0';
        _buildNumber = '16';
      });
    }
  }

  // Refresh user data from cache (for immediate updates)
  Future<void> _refreshUserProfile() async {
    if (!mounted) return;
    try {
      final apiResponse = await _userService.getCurrentUserProfile();
      if (apiResponse.success && apiResponse.user != null) {
        final user = apiResponse.user;
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });
        debugPrint('✅ Profile loaded from API');
      }
    } catch (error) {
      debugPrint('❌ Error refreshing user profile: $error');
      if (mounted) {
        setState(() {
          _errorMessage = 'Error refreshing profile: $error';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.text)))
                : _errorMessage != null && _currentUser == null
                    ? _buildErrorState()
                    : _currentUser == null
                        ? _buildNoDataState()
                        : _buildProfileContent(),
          ),
          const SizedBox(height: 8), // 8px spacing above version label
          Container(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '$_version($_buildNumber)',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.text,
                fontFamily: 'Roboto',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.wifi_off,
            size: 64,
            color: AppColors.text,
          ),
          const SizedBox(height: 16),
          Text(
            'No profile data available',
            style: AppTextStyles.subheading.copyWith(
              color: AppColors.text,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Settings are still accessible below',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: AppSpacing.buttonHeight,
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SettingsScreen(),
                  ),
                );
                if (result == true && mounted) {
                  await _loadCachedUserData();
                }
              },
              icon: const Icon(Icons.settings),
              label: const Text('Settings'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.text,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.buttonBorderRadius),
                ),
                elevation: AppSpacing.buttonElevation,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showLogoutDialog(context),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.text,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _refreshUserProfile,
            child: const Text('Try to load profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'No user data available',
            style: AppTextStyles.body.copyWith(color: AppColors.text),
          ),
          const SizedBox(height: 8),
          Text(
            'Try accessing settings to logout or refresh',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppTextStyles.bodySmall.color,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: AppSpacing.buttonHeight,
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SettingsScreen(),
                  ),
                );
                if (result == true && mounted) {
                  await _loadCachedUserData();
                }
              },
              icon: const Icon(Icons.settings),
              label: const Text('Settings'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.text,
                foregroundColor: AppColors.text,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.buttonBorderRadius),
                ),
                elevation: AppSpacing.buttonElevation,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showLogoutDialog(context),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          // Combined Card with all profile components (centered)
          _buildCombinedProfileCard(),
          const SizedBox(height: 28), // Margin after the card

          // Made with love from Manvendra (only Manvendra is clickable)
          RichText(
            text: TextSpan(
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 16,
              ),
              children: [
                const TextSpan(text: 'Made with ❤️ from '),
                WidgetSpan(
                  child: GestureDetector(
                    onTap: () async {
                      final Uri url = Uri.parse(
                          'https://www.linkedin.com/in/manvendrapratapsinghdev/');
                      try {
                        // Use platformDefault which works better in emulators
                        bool launched = await launchUrl(
                          url,
                          mode: LaunchMode.platformDefault,
                        );
                        if (!launched) {
                          // If platform default fails, try external application
                          await launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      } catch (e) {
                        print('Could not launch LinkedIn URL: $e');
                        // Show a user-friendly message
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Unable to open LinkedIn profile'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    },
                    child: Text('Manvendra', style: AppTextStyles.link),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Combined Profile Card with all components in one card
  Widget _buildCombinedProfileCard() {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.border.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Photo and Info Section
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border.withOpacity(0.3),
                  width: 3,
                ),
              ),
              child: CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.card,
                backgroundImage: _currentUser!.profilePicture != null
                    ? NetworkImage(_currentUser!.profilePicture!)
                    : null,
                child: _currentUser!.profilePicture == null
                    ? Icon(Icons.person, size: 48, color: AppColors.accent)
                    : null,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _currentUser!.name.isNotEmpty ? _currentUser!.name : 'No Name',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading.copyWith(
                fontSize: 26,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _currentUser!.email.isNotEmpty ? _currentUser!.email : 'No Email',
              style: AppTextStyles.subheading,
            ),
            if (_currentUser!.whatsapp.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '${_currentUser!.whatsapp}',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.text,
                ),
              ),
            ],
            if (_currentUser!.company.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '${_currentUser!.company}',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            const SizedBox(height: 32),

            // Settings Button
            SizedBox(
              width: double.infinity,
              height: AppSpacing.buttonHeight,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SettingsScreen(),
                    ),
                  );

                  // If profile was updated, refresh the cached data
                  if (result == true && mounted) {
                    await _loadCachedUserData();
                  }
                },
                icon: const Icon(Icons.settings),
                label: const Text('Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.card,
                  foregroundColor: AppColors.text,
                  side: BorderSide(
                    color: AppColors.accent,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppSpacing.buttonBorderRadius),
                  ),
                  elevation: AppSpacing.buttonElevation,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Show logout confirmation dialog
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog

                // Show loading
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                );

                try {
                  await _userService.logout();
                } catch (error) {
                  debugPrint('Logout error: $error');
                } finally {
                  if (mounted) {
                    Navigator.of(context).pop(); // Close loading
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.text,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
