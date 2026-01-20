import 'dart:async';
import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../models/network_user.dart';
import '../models/network_filters.dart';
import '../services/network_service.dart';
import 'other_user_profile_screen.dart';

class NetworkTab extends StatefulWidget {
  const NetworkTab({super.key});

  @override
  State<NetworkTab> createState() => _NetworkTabState();
}

class _NetworkTabState extends State<NetworkTab>
    with AutomaticKeepAliveClientMixin {
  final NetworkService _networkService = NetworkService.instance;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<NetworkUser> _users = [];
  NetworkFilters? _filters;
  bool _isLoading =
      false; // Start with false, will be set to true in _loadUsers
  bool _isLoadingMore = false;
  bool _isSearching = false;
  int _currentPage = 1;
  bool _hasNextPage = true;
  String? _errorMessage;
  bool _hasInitialized = false;

  // Filter state
  String? _selectedCompany;
  String? _selectedExpertise;
  String _searchQuery = '';
  Timer? _debounceTimer;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (!_hasInitialized) {
      _loadUsers();
      _loadFilters();
      _hasInitialized = true;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent * 0.8 &&
        !_isLoadingMore &&
        _hasNextPage) {
      _loadMoreUsers();
    }
  }

  Future<void> _loadUsers() async {
    if (_isLoading) return;

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await _networkService.getNetworkUsers(
        page: 1,
        company: _selectedCompany,
        expertise: _selectedExpertise,
        // _loadUsers is used for loading all users without search
        search: null,
      );

      if (response.success) {
        if (mounted) {
          setState(() {
            _users = response.users;
            _currentPage = response.currentPage;
            _hasNextPage = response.hasNext;
            _isLoading = false;
          });
        }
      } else {
        throw Exception(response.message);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _users = [];
          _currentPage = 1;
          _hasNextPage = false;
          _isLoading = false;
          _errorMessage = 'Failed to load users. Please try again.';
        });
      }
    }
  }

  // Method specifically for loading all users without search
  Future<void> _loadAllUsers() async {
    if (_isLoading) return;

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await _networkService.getNetworkUsers(
        page: 1,
        company: _selectedCompany,
        expertise: _selectedExpertise,
        search: null, // Always null for loading all users
      );

      if (response.success) {
        if (mounted) {
          setState(() {
            _users = response.users;
            _currentPage = response.currentPage;
            _hasNextPage = response.hasNext;
            _isLoading = false;
          });
        }
      } else {
        throw Exception(response.message);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _users = [];
          _currentPage = 1;
          _hasNextPage = false;
          _isLoading = false;
          _errorMessage = 'Failed to load users. Please try again.';
        });
      }
    }
  }

  Future<void> _loadMoreUsers() async {
    if (_isLoadingMore || !_hasNextPage) return;

    if (mounted) {
      setState(() {
        _isLoadingMore = true;
      });
    }

    try {
      final response = await _networkService.getNetworkUsers(
        page: _currentPage + 1,
        company: _selectedCompany,
        expertise: _selectedExpertise,
        search: _searchQuery.isNotEmpty && _searchQuery.length >= 3
            ? _searchQuery
            : null, // Include search if 3+ chars
      );

      if (response.success) {
        if (mounted) {
          setState(() {
            _users.addAll(response.users);
            _currentPage = response.currentPage;
            _hasNextPage = response.hasNext;
            _isLoadingMore = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoadingMore = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.message)),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading more users: $error')),
        );
      }
    }
  }

  Future<void> _loadFilters() async {
    try {
      final response = await _networkService.getNetworkFilters();

      if (response.success) {
        setState(() {
          _filters = response.filters;
        });
      }
    } catch (error) {
      // Filter loading failed silently - not critical for user experience
    }
  }

  Future<void> _performSearch(String query) async {
    if (mounted) {
      setState(() {
        _searchQuery = query;
        _isSearching = true;
        _errorMessage = null;
      });
    }

    try {
      // Use the regular getNetworkUsers with search parameter
      final response = await _networkService.getNetworkUsers(
        page: 1,
        company: _selectedCompany,
        expertise: _selectedExpertise,
        search: query, // Pass search query as parameter
      );

      if (response.success) {
        if (mounted) {
          setState(() {
            _users = response.users;
            _currentPage = response.currentPage;
            _hasNextPage = response.hasNext;
            _isSearching = false;
          });
        }
      } else {
        throw Exception(response.message);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _users = [];
          _currentPage = 1;
          _hasNextPage = false;
          _isSearching = false;
          _errorMessage = 'Search failed. Please try again.';
        });
      }
    }
  }

  Future<void> _refreshUsers() async {
    _currentPage = 1;
    _hasNextPage = true;
    try {
      final response = await _networkService.getNetworkUsers(
        page: 1,
        company: _selectedCompany,
        expertise: _selectedExpertise,
        search: _searchQuery.isNotEmpty && _searchQuery.length >= 3
            ? _searchQuery
            : null,
        forceRefresh: true, // Force refresh on pull-to-refresh
      );

      if (response.success) {
        if (mounted) {
          setState(() {
            _users = response.users;
            _currentPage = response.currentPage;
            _hasNextPage = response.hasNext;
            _isLoading = false;
            _errorMessage = null;
          });
        }
      } else {
        throw Exception(response.message);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to refresh users. Please try again.';
        });
      }
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.5,
            maxChildSize: 0.7,
            minChildSize: 0.4,
            builder: (context, scrollController) {
              return Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.border.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      'Filter Network',
                      style: AppTextStyles.heading.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    SizedBox(height: 24),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        children: [
                          if (_filters?.companies.isNotEmpty == true) ...[
                            _buildFilterSection(
                              'Company',
                              _filters!.companies
                                  .map((e) => e.company)
                                  .toList(),
                              _selectedCompany,
                              (value) =>
                                  setModalState(() => _selectedCompany = value),
                            ),
                            SizedBox(height: 16),
                          ],
                          if (_filters?.expertises.isNotEmpty == true) ...[
                            _buildFilterSection(
                              'Expertise',
                              _filters!.expertises.map((e) => e.name).toList(),
                              _selectedExpertise,
                              (value) => setModalState(
                                  () => _selectedExpertise = value),
                            ),
                            SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              if (mounted) {
                                setState(() {
                                  _selectedCompany = null;
                                  _selectedExpertise = null;
                                });
                              }
                              Navigator.pop(context);
                              _refreshUsers();
                            },
                            style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: AppColors.text,
                                ),
                                foregroundColor: AppColors.text,
                                backgroundColor: AppColors.card,
                                shadowColor: AppColors.accent.withOpacity(0.4)),
                            child: Text('Clear All'),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _refreshUsers();
                            },
                            style: ElevatedButton.styleFrom(
                              side: BorderSide(
                                color: AppColors.accent,
                              ),
                              backgroundColor: AppColors.card,
                              foregroundColor: AppColors.accent,
                              shadowColor: AppColors.accent.withOpacity(0.4),
                            ),
                            child: Text('Apply Filters'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFilterSection(
    String label,
    List<String> options,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    return Builder(
      builder: (BuildContext context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.subheading.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.border.withOpacity(0.3),
                ),
              ),
              child: DropdownButtonFormField<String>(
                value: selectedValue,
                dropdownColor: AppColors.card,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w500,
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.text,
                ),
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(
                      'All ${label}s',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ...options.map((option) => DropdownMenuItem<String>(
                        value: option,
                        child: Text(
                          option,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.text,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )),
                ],
                onChanged: onChanged,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _refreshUsers,
        child: Column(
          children: [
            // Search and filter section
            Container(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search by name, company, expertise...',
                        hintStyle: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.text.withOpacity(0.6),
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.text.withOpacity(0.7),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.border,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.border,
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.text,
                            width: 2,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (value) {
                        // Clear previous timer if any
                        if (_debounceTimer?.isActive ?? false) {
                          _debounceTimer!.cancel();
                        }

                        // Debounce search after 500ms
                        _debounceTimer =
                            Timer(const Duration(milliseconds: 500), () {
                          if (value.trim().length >= 3) {
                            // Perform search for 3+ characters
                            setState(() {
                              _searchQuery = value.trim();
                            });
                            _performSearch(value.trim());
                          } else {
                            // Reset to all users when less than 3 characters
                            setState(() {
                              _searchQuery = '';
                            });
                            _loadAllUsers(); // Load all users without search
                          }
                        });
                      },
                      onSubmitted: (value) {
                        if (value.trim().length >= 3) {
                          setState(() {
                            _searchQuery = value.trim();
                          });
                          _performSearch(value.trim());
                        } else {
                          setState(() {
                            _searchQuery = '';
                          });
                          _loadAllUsers(); // Load all users without search
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 8),
                  IconButton(
                    onPressed: _showFilterSheet,
                    icon: Icon(
                      Icons.filter_list,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
            // Users list
            Expanded(
              child: _buildUsersList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersList() {
    if (_isLoading || _isSearching) {
      return Center(
          child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.text)));
    }

    if (_users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: AppColors.accent,
            ),
            SizedBox(height: 16),
            Text(
              _errorMessage ?? 'No users found',
              style: AppTextStyles.subheading,
            ),
            SizedBox(height: 8),
            Text(
              _errorMessage != null
                  ? 'Please check your connection and try again.'
                  : _searchQuery.isNotEmpty ||
                          _selectedCompany != null ||
                          _selectedExpertise != null
                      ? 'Please adjust the filter or search.'
                      : 'Ask your friends to join the network!',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(AppSpacing.cardToScreenPadding, 8,
          AppSpacing.cardToScreenPadding, AppSpacing.cardToScreenPadding),
      itemCount: _users.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _users.length) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.text),
              ),
            ),
          );
        }

        final user = _users[index];
        return Card(
          color: AppColors.card,
          elevation: AppSpacing.cardElevation,
          shadowColor: AppColors.text.withOpacity(0.3),
          margin: EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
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
                  builder: (context) => OtherUserProfileScreen(
                    user: {
                      'name': user.name,
                      'email': user.email,
                      'company': user.company,
                      'expertise': user.expertise,
                      'experience': user.experience,
                      'linkedin': user.linkedin,
                      'whatsapp': user.whatsapp,
                      'phone': user.phone,
                      'github_url': user.githubUrl,
                      'bio': user.bio,
                      'role': user.role,
                      'branch': user.branch,
                      'semester': user.semester,
                    },
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.cardInternalPadding),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.text.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.background,
                      backgroundImage: user.profilePicture != null
                          ? NetworkImage(user.profilePicture!)
                          : null,
                      child: user.profilePicture == null
                          ? Text(
                              user.name.isNotEmpty
                                  ? user.name[0].toUpperCase()
                                  : '?',
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.text,
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                              ),
                            )
                          : null,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: AppTextStyles.subheading.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 4),
                        if (user.company.isNotEmpty)
                          Text(
                            user.company,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        if (user.expertise.isNotEmpty) ...[
                          SizedBox(height: 4),
                          Text(
                            user.expertise,
                            style: AppTextStyles.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.accent,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
