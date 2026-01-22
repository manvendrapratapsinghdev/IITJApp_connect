import 'package:flutter/material.dart';

import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../models/faculty_models.dart';
import '../services/faculty_static_service.dart';
import 'faculty_profile_screen.dart';

class FacultyScreen extends StatefulWidget {
  const FacultyScreen({super.key});

  @override
  State<FacultyScreen> createState() => _FacultyScreenState();
}

class _FacultyScreenState extends State<FacultyScreen>
    with AutomaticKeepAliveClientMixin {
  FacultyData? _data;
  List<FlattenedFacultyEntry> _allEntries = [];
  List<FlattenedFacultyEntry> _visibleEntries = [];
  String? _selectedDepartmentId; // null = all
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String? _errorMessage;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await FacultyStaticService.instance.loadFacultyData();
      final flattened = <FlattenedFacultyEntry>[];
      // Add departments
      for (final dept in data.departments) {
        for (final member in dept.faculty) {
          flattened.add(FlattenedFacultyEntry(department: dept, member: member));
        }
      }
      // Add schools (treating them as departments)
      for (final school in data.schools) {
        for (final member in school.faculty) {
          flattened.add(FlattenedFacultyEntry(department: school, member: member));
        }
      }
      setState(() {
        _data = data;
        _allEntries = flattened;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to load faculty data';
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    List<FlattenedFacultyEntry> entries = List.of(_allEntries);

    if (_selectedDepartmentId != null && _selectedDepartmentId!.isNotEmpty) {
      entries = entries
          .where((e) => e.department.id == _selectedDepartmentId)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      entries = entries.where((e) {
        final m = e.member;
        final inName = m.name.toLowerCase().contains(q);
        final inDesignation = m.designation.toLowerCase().contains(q);
        final inExpertise = m.expertise
            .any((ex) => ex.toLowerCase().contains(q));
        return inName || inDesignation || inExpertise;
      }).toList();
    }

    _visibleEntries = entries;
  }

  void _onDepartmentChanged(String? value) {
    setState(() {
      _selectedDepartmentId = value?.isEmpty == true ? null : value;
      _applyFilters();
    });
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim();
      _applyFilters();
    });
  }

  void _showFilterSheet() {
    final data = _data;
    if (data == null) return;

    String? tempSelected = _selectedDepartmentId;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.border.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      'Filter by Department',
                      style: AppTextStyles.heading.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: data.departments.length + data.schools.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return RadioListTile<String?>(
                              title: const Text('All departments'),
                              value: null,
                              groupValue: tempSelected,
                              activeColor: AppColors.accent,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                              onChanged: (value) {
                                setModalState(() => tempSelected = value);
                              },
                            );
                          }
                          // Show departments first, then schools
                          final totalDepts = data.departments.length;
                          final adjustedIndex = index - 1;
                          
                          final dept = adjustedIndex < totalDepts
                              ? data.departments[adjustedIndex]
                              : data.schools[adjustedIndex - totalDepts];
                          
                          return RadioListTile<String?>(
                            title: Text(dept.name),
                            value: dept.id,
                            groupValue: tempSelected,
                            activeColor: AppColors.accent,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                            onChanged: (value) {
                              setModalState(() => tempSelected = value);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              setState(() {
                                _selectedDepartmentId = null;
                                _applyFilters();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.text),
                              foregroundColor: AppColors.text,
                              backgroundColor: AppColors.card,
                            ),
                            child: const Text('Clear'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              setState(() {
                                _selectedDepartmentId = tempSelected;
                                _applyFilters();
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.card,
                              foregroundColor: AppColors.accent,
                              side: BorderSide(color: AppColors.accent),
                            ),
                            child: const Text('Apply'),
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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Faculty', style: AppTextStyles.heading),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        elevation: AppSpacing.headerElevation,
      ),
      body: SafeArea(
        top: false, // Let AppBar handle top safe area
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            : _errorMessage != null
                ? _buildErrorState()
                : _buildContent(),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(AppSpacing.cardToScreenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Something went wrong',
              style: AppTextStyles.subheading,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final data = _data!;
    return Column(
      children: [        
        // Pinned search + filter row (not part of scroll view)
        Container
            (
          color: AppColors.background,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'Search by name, designation, expertise...',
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
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _showFilterSheet,
                iconSize: 28,
                icon: Icon(
                  Icons.filter_list,
                  color: _selectedDepartmentId != null
                      ? AppColors.accent
                      : AppColors.text,
                ),
              ),
            ],
          ),
        ),
        // Scrollable content below (header + faculty list)
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding:
                  const EdgeInsets.all(AppSpacing.cardToScreenPadding),
              children: [
                if (_visibleEntries.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Text(
                        'No faculty match the current filters.',
                        style: AppTextStyles.subheading,
                      ),
                    ),
                  )
                else
                  ..._visibleEntries.map(_buildFacultyCard),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFacultyCard(FlattenedFacultyEntry entry) {
    final member = entry.member;
    final dept = entry.department;

    return InkWell(
      borderRadius:
          BorderRadius.circular(AppSpacing.smallCardBorderRadius),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => FacultyProfileScreen(entry: entry),
          ),
        );
      },
      child: Card(
        color: AppColors.card,
        elevation: AppSpacing.smallCardElevation,
        margin: const EdgeInsets.only(
          bottom: AppSpacing.sectionSpacing,
        ),
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(AppSpacing.smallCardBorderRadius),
          side: BorderSide(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.smallCardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.person_outline,
                      size: 40, color: AppColors.accent),
                  const SizedBox(width: AppSpacing.sectionSpacing / 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: AppTextStyles.subheading,
                        ),
                        const SizedBox(
                            height: AppSpacing.relatedElementSpacing * 1.5),
                        Text(
                          member.designation,
                          style: AppTextStyles.body,
                        ),
                        const SizedBox(
                            height: AppSpacing.relatedElementSpacing * 1.5),
                        Text(
                          dept.name,
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (member.expertise.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.relatedElementSpacing * 3),
                Wrap(
                  spacing: AppSpacing.relatedElementSpacing * 2,
                  runSpacing: AppSpacing.relatedElementSpacing / 8,
                  children: member.expertise
                      .map(
                        (e) => Chip(
                          label: Text(e,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.text)),
                          backgroundColor:
                              AppColors.card.withOpacity(0.9),
                          side: BorderSide(
                            color: AppColors.border.withOpacity(0.3),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
