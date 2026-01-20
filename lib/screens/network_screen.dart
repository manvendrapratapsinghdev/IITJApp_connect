import 'package:flutter/material.dart';
import '../models/network_user.dart';
import '../services/network_service.dart';
import '../constants/theme.dart';
import '../constants/spacing.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();

  // Network service and users list
  final NetworkService _networkService = NetworkService.instance;
  List<NetworkUser> _users = [];

  @override
  void initState() {
    super.initState();
    _loadNetworkUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Load users from the API
  Future<void> _loadNetworkUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      // Use single endpoint with search parameter
      final response = await _networkService.getNetworkUsers(
        search: _searchQuery.isNotEmpty && _searchQuery.length >= 3
            ? _searchQuery
            : null,
      );

      if (response.success) {
        setState(() {
          _users = response.users;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = response.message;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading users: $e';
      });
    }
  }

  // Helper method to build detail rows in the bottom sheet
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.text,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body.copyWith(
                fontSize: 14,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Show filter options
  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.cardBorderRadius)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(AppSpacing.cardInternalPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.filter_list, color: AppColors.text),
                SizedBox(width: AppSpacing.relatedElementSpacing * 3),
                Text(
                  'Filter Users',
                  style: AppTextStyles.subheading.copyWith(
                    color: AppColors.text,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: AppColors.text),
                ),
              ],
            ),
            Divider(color: AppColors.text),
            SizedBox(height: AppSpacing.sectionSpacing),
            _buildFilterOption('All Users', Icons.people, () {
              Navigator.pop(context);
              // Reset any filters and reload all users
              setState(() {
                _searchQuery = '';
              });
              _loadNetworkUsers();
            }),
            _buildFilterOption('Students', Icons.school, () {
              Navigator.pop(context);
              // Filter by students - you can implement this based on role
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Student filter - coming soon')),
              );
            }),
            _buildFilterOption('Alumni', Icons.work, () {
              Navigator.pop(context);
              // Filter by alumni - you can implement this based on role
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Alumni filter - coming soon')),
              );
            }),
            SizedBox(height: AppSpacing.formElementSpacing),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.text),
      title: Text(title, style: AppTextStyles.body),
      onTap: onTap,
      shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(AppSpacing.textFieldBorderRadius)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        title: Text(
          'My Network',
          style: AppTextStyles.heading,
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            margin: EdgeInsets.all(AppSpacing.smallCardPadding),
            child: TextField(
              controller: _searchController,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                labelText: 'Search users',
                labelStyle: AppTextStyles.body.copyWith(color: AppColors.text),
                hintText: 'Enter name, company, or expertise...',
                hintStyle: AppTextStyles.body
                    .copyWith(color: AppColors.text.withOpacity(0.7)),
                prefixIcon: Icon(Icons.search, color: AppColors.text),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: AppColors.text),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                          _loadNetworkUsers();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.smallCardBorderRadius),
                  borderSide:
                      BorderSide(color: AppColors.text.withOpacity(0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.smallCardBorderRadius),
                  borderSide:
                      BorderSide(color: AppColors.text.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.smallCardBorderRadius),
                  borderSide: BorderSide(color: AppColors.text, width: 2),
                ),
                filled: true,
                fillColor: AppColors.text,
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });

                // Only search if 3 or more characters
                if (val.trim().length >= 3) {
                  // Debounce search to avoid too many API calls
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (val == _searchQuery && val.trim().length >= 3) {
                      _loadNetworkUsers();
                    }
                  });
                } else {
                  // Reset to all users when going below 3 characters
                  setState(() {
                    _searchQuery = '';
                  });
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (val.trim().length < 3) {
                      _loadNetworkUsers(); // This will load all users without search
                    }
                  });
                }
              },
              onSubmitted: (val) {
                setState(() {
                  _searchQuery = val;
                });
                _loadNetworkUsers(); // Always load, the method will handle search logic
              },
            ),
          ),

          // Show loading indicator
          if (_isLoading)
            Expanded(
              child: Center(
                child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.text)),
              ),
            )
          // Show error message
          else if (_errorMessage != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _errorMessage!,
                      style:
                          AppTextStyles.body.copyWith(color: AppColors.error),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppSpacing.sectionSpacing),
                    ElevatedButton(
                      onPressed: _loadNetworkUsers,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          // Show empty state
          else if (_users.isEmpty)
            Expanded(
              child: Center(
                child: Text(
                  'No users found',
                  style: AppTextStyles.noText,
                ),
              ),
            )
          // Show user list
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadNetworkUsers,
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.smallCardPadding),
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return Container(
                      margin: EdgeInsets.only(
                          bottom: AppSpacing.relatedElementSpacing * 3),
                      child: Card(
                        elevation: AppSpacing.cardElevation,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppSpacing.cardBorderRadius),
                          side: BorderSide(
                            color: AppColors.text.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        color: AppColors.text,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                              AppSpacing.cardBorderRadius),
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(
                                        AppSpacing.cardBorderRadius)),
                              ),
                              builder: (_) => Container(
                                padding: EdgeInsets.all(
                                    AppSpacing.cardInternalPadding),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.text
                                                  .withOpacity(0.3),
                                              width: 2,
                                            ),
                                          ),
                                          child: CircleAvatar(
                                            radius: 30,
                                            backgroundColor: AppColors.text,
                                            backgroundImage:
                                                user.profilePicture != null
                                                    ? NetworkImage(
                                                        user.profilePicture!)
                                                    : null,
                                            child: user.profilePicture == null
                                                ? Icon(Icons.person,
                                                    color: AppColors.text,
                                                    size: 30)
                                                : null,
                                          ),
                                        ),
                                        SizedBox(
                                            width: AppSpacing
                                                    .relatedElementSpacing *
                                                3),
                                        Expanded(
                                          child: Text(
                                            user.name,
                                            style: AppTextStyles.subheading
                                                .copyWith(
                                              color: AppColors.text,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          icon: Icon(Icons.close,
                                              color: AppColors.text),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: AppSpacing.sectionSpacing),
                                    Divider(color: AppColors.text),
                                    SizedBox(height: AppSpacing.sectionSpacing),
                                    _buildDetailRow(
                                        'Expertise', user.expertise),
                                    _buildDetailRow('Company', user.company),
                                    if (user.linkedin != null)
                                      _buildDetailRow(
                                          'LinkedIn', user.linkedin!),
                                    if (user.branch != null)
                                      _buildDetailRow('Branch', user.branch!),
                                    if (user.semester != null)
                                      _buildDetailRow(
                                          'Semester', user.semester.toString()),
                                    if (user.bio != null &&
                                        user.bio!.isNotEmpty)
                                      _buildDetailRow('Bio', user.bio!),
                                    SizedBox(
                                        height: AppSpacing.cardInternalPadding),
                                  ],
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding:
                                EdgeInsets.all(AppSpacing.smallCardPadding),
                            child: Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.text.withOpacity(0.2),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 28,
                                    backgroundColor: AppColors.text,
                                    backgroundImage: user.profilePicture != null
                                        ? NetworkImage(user.profilePicture!)
                                        : null,
                                    child: user.profilePicture == null
                                        ? Icon(Icons.person,
                                            color: AppColors.text, size: 28)
                                        : null,
                                  ),
                                ),
                                SizedBox(width: AppSpacing.sectionSpacing),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.name,
                                        style: AppTextStyles.subheading,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(
                                          height:
                                              AppSpacing.relatedElementSpacing),
                                      Text(
                                        user.company,
                                        style: AppTextStyles.body.copyWith(
                                          color: AppColors.text,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(
                                          height:
                                              AppSpacing.relatedElementSpacing),
                                      Text(
                                        user.expertise,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.text,
                                          fontStyle: FontStyle.italic,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    if (user.role.toLowerCase() == 'admin')
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.text,
                                          borderRadius: BorderRadius.circular(
                                              AppSpacing.smallCardBorderRadius),
                                        ),
                                        child: Text(
                                          'ADMIN',
                                          style: TextStyle(
                                            color: AppColors.text,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    SizedBox(
                                        height:
                                            AppSpacing.textFieldSpacing / 2),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: AppColors.text,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
