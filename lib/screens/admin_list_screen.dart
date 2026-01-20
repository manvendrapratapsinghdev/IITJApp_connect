import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../services/admin_service.dart';
import '../models/admin_user.dart';
import '../services/Session/session_manager.dart';
import './other_user_profile_screen.dart';

class AdminListScreen extends StatefulWidget {
  const AdminListScreen({Key? key}) : super(key: key);

  @override
  State<AdminListScreen> createState() => _AdminListScreenState();
}

class _AdminListScreenState extends State<AdminListScreen> {
  final AdminService _adminService = AdminService.instance;
  List<AdminUser>? _admins;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAdmins();
  }

  Future<void> _loadAdmins() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _adminService.getAdminList();
      if (response.success && response.admins != null) {
        setState(() {
          _admins = response.admins;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.message ?? 'Failed to load admin list';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred while loading admin list';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: Text('Admin List', style: AppTextStyles.heading),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
      ),
      body: SafeArea(
        top: false, // AppBar already handles top safe area
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _errorMessage!,
                          style: AppTextStyles.body
                              .copyWith(color: AppColors.error),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadAdmins,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _admins == null || _admins!.isEmpty
                    ? Center(
                        child: Text('No admins found',
                            style: AppTextStyles.noText),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAdmins,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(
                              AppSpacing.cardToScreenPadding),
                          itemCount: _admins!.length,
                          itemBuilder: (context, index) {
                            final admin = _admins![index];
                            return Card(
                              color: admin.role.toLowerCase() == 'super_admin'
                                  ? AppColors.announcementCard
                                  : AppColors.card,
                              elevation: AppSpacing.cardElevation,
                              shadowColor: AppColors.text.withOpacity(0.3),
                              margin: const EdgeInsets.symmetric(vertical: 8),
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
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          OtherUserProfileScreen(
                                        user: admin.toProfileMap(),
                                      ),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(
                                    AppSpacing.cardBorderRadius),
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                      AppSpacing.cardInternalPadding),
                                  child: Row(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.border
                                                .withOpacity(0.3),
                                            width: 2,
                                          ),
                                        ),
                                        child: CircleAvatar(
                                          radius: 24,
                                          backgroundColor: AppColors.background,
                                          backgroundImage:
                                              admin.profilePicture != null
                                                  ? NetworkImage(
                                                      admin.profilePicture!)
                                                  : null,
                                          child: admin.profilePicture == null
                                              ? Text(
                                                  admin.name[0],
                                                  style: AppTextStyles
                                                      .subheading
                                                      .copyWith(
                                                    color: AppColors.text,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 18,
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              admin.name,
                                              style: AppTextStyles.subheading
                                                  .copyWith(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 18,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              admin.role,
                                              style:
                                                  AppTextStyles.body.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              admin.email,
                                              style: AppTextStyles.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.admin_panel_settings,
                                        color: admin.role.toLowerCase() ==
                                                'super_admin'
                                            ? AppColors.priorityYellow
                                            : AppColors.accent,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
      ),
    );
  }
}
