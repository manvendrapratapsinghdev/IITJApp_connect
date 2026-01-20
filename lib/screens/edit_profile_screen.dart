import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:student/services/Session/session_manager.dart';
import '../services/user_service.dart';
import '../controllers/selection_controller.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final UserService _userService = UserService.instance;
  Map<String, dynamic> user = {};
  bool _isLoading = false;
  bool _sameAsWhatsapp = false; // When true, use different calling number
  final TextEditingController _callingNumberController =
      TextEditingController();

  // Controllers for all onboarding fields
  late TextEditingController nameController;
  late TextEditingController whatsappController;
  late TextEditingController mobileController;
  late TextEditingController companyController;
  late TextEditingController experienceController;
  late TextEditingController linkedinController;
  late TextEditingController githubController;
  late TextEditingController bioController;
  // Other fields
  List<String> selectedExpertise = [];
  List<String> selectedInterests = [];
  String? selectedDateOfBirth;
  bool adminRequest = false;
  String adminRequestStatus = ''; // API-provided status for UI visibility
  bool isAdmin = false;

  // Helper method to format date for display
  String _formatDisplayDate(String dateString) {
    if (dateString.length != 10) return dateString;

    try {
      // Parse YYYY-MM-DD format
      String year = dateString.substring(0, 4);
      String month = dateString.substring(5, 7);
      String day = dateString.substring(8);

      // Convert month number to month name
      List<String> months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ];
      String monthName = months[int.parse(month) - 1];

      return '$day $monthName, $year';
    } catch (e) {
      return dateString;
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeUserFields();
  }

  void _initializeUserFields() {
    user = SessionManager.instance.userData ?? {};
    // Initialize controllers with user data
    nameController = TextEditingController(text: user['name'] ?? '');
    whatsappController = TextEditingController(text: user['whatsapp'] ?? '');
    mobileController = TextEditingController(text: user['phone'] ?? '');
    _callingNumberController.text = mobileController.text;
    companyController = TextEditingController(text: user['company'] ?? '');
    experienceController =
        TextEditingController(text: user['experience']?.toString() ?? '');
    linkedinController =
        TextEditingController(text: user['linkedin_url'] ?? '');
    githubController = TextEditingController(text: user['github_url'] ?? '');
    bioController = TextEditingController(text: user['bio'] ?? '');
    selectedDateOfBirth = user['age'] ?? '';

    // Initialize interests
    if (user['interests'] != null) {
      if (user['interests'] is String) {
        selectedInterests = (user['interests'] as String)
            .split(',')
            .map((e) => e.trim())
            .toList();
      } else if (user['interests'] is List) {
        selectedInterests = List<String>.from(user['interests']);
      }
    }

    // Initialize expertise
    if (user['expertise'] != null) {
      if (user['expertise'] is String) {
        selectedExpertise = (user['expertise'] as String)
            .split(',')
            .map((e) => e.trim())
            .toList();
      } else if (user['expertise'] is List) {
        selectedExpertise = List<String>.from(user['expertise']);
      }
    }

    // Initialize admin status
    isAdmin = user['role'] == 'admin' || user['role'] == 'super_admin';
    if (!isAdmin) {
      adminRequest = user['admin_request'] == true;
      adminRequestStatus = user['admin_status'] ?? '';
    }

    // Initialize different number state - true if mobile is different from whatsapp
    _sameAsWhatsapp = mobileController.text != whatsappController.text;
  }

  @override
  void dispose() {
    nameController.dispose();
    whatsappController.dispose();
    mobileController.dispose();
    companyController.dispose();
    experienceController.dispose();
    linkedinController.dispose();
    githubController.dispose();
    bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        title: Text(
          'Edit Profile',
          style: AppTextStyles.heading.copyWith(
            fontSize: AppSpacing.headerTitleFontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevation: AppSpacing.headerElevation,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(AppSpacing.headerDividerHeight),
          child: Container(
            height: AppSpacing.headerDividerHeight,
            color: AppColors.border.withOpacity(0.3),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Full background color (already set by Scaffold, but for clarity)
          Container(color: AppColors.background),
          // Main content inside SafeArea
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
              child: Card(
                color: AppColors.card,
                elevation: AppSpacing.cardElevation,
                shadowColor: AppColors.text.withOpacity(0.6),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.cardBorderRadius),
                  side: BorderSide(
                    color: AppColors.accent.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
                  child: ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      // Basic Information Section
                      Text(
                        'Basic Information',
                        style: AppTextStyles.subheading.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // Email (readonly)
                      _buildReadOnlyField(
                        'Email ID',
                        user['email'] ?? '',
                        Icons.email,
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // Name
                      _buildTextField(
                        'Name *',
                        nameController,
                        TextInputType.name,
                        Icons.person,
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // WhatsApp Number
                      TextFormField(
                        controller: whatsappController,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'WhatsApp Number *',
                          counterText: '', // Hides the counter
                          labelStyle: AppTextStyles.body,
                          filled: false,
                          fillColor: AppColors.text,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: AppColors.accent, width: 2),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                          prefixIcon: Icon(
                            Icons.message_outlined,
                            color: AppColors.text,
                            size: 22,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          errorStyle: AppTextStyles.body.copyWith(
                            color: AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'WhatsApp number is required';
                          }
                          // Remove any non-digit characters
                          String cleanNumber =
                              value.replaceAll(RegExp(r'[^0-9+]'), '');

                          // Remove leading '+' if present
                          if (cleanNumber.startsWith('+')) {
                            cleanNumber = cleanNumber.substring(1);
                          }

                          // Remove country code '91' if present
                          if (cleanNumber.startsWith('91') &&
                              cleanNumber.length > 10) {
                            cleanNumber = cleanNumber.substring(2);
                          }

                          // Check if remaining number is exactly 10 digits
                          if (cleanNumber.length != 10) {
                            return 'Please enter a valid 10-digit mobile number';
                          }

                          // Check if all remaining characters are digits
                          if (!RegExp(r'^[0-9]+$').hasMatch(cleanNumber)) {
                            return 'Please enter only numeric digits';
                          }

                          // Validate first digit (should be 6-9 for Indian mobile numbers)
                          if (!RegExp(r'^[6-9]').hasMatch(cleanNumber)) {
                            return 'Invalid mobile number format';
                          }

                          return null;
                        },
                        onChanged: (val) {
                          // Always update mobile number and phone with WhatsApp if checkbox is unchecked
                          if (!_sameAsWhatsapp) {
                            _callingNumberController.text = val;
                            mobileController.text = val;
                          }
                        },
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        cursorColor: AppColors.accent,
                      ),
                      const SizedBox(height: AppSpacing.relatedElementSpacing),

                      // Different calling number checkbox
                      Card(
                        color: AppColors.card.withOpacity(0.3),
                        elevation: 0,
                        margin: const EdgeInsets.only(top: 4, bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppSpacing.textFieldBorderRadius),
                          side: BorderSide(
                            color: AppColors.border.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: CheckboxListTile(
                          title: Text('different calling number',
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w500,
                              )),
                          value: _sameAsWhatsapp,
                          activeColor: AppColors.accent,
                          checkColor: AppColors.card,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          controlAffinity: ListTileControlAffinity.leading,
                          fillColor: MaterialStateProperty.resolveWith<Color>(
                            (Set<MaterialState> states) {
                              if (states.contains(MaterialState.selected)) {
                                return AppColors.accent;
                              }
                              return AppColors.transparent;
                            },
                          ),
                          side: MaterialStateBorderSide.resolveWith(
                            (Set<MaterialState> states) {
                              if (states.contains(MaterialState.selected)) {
                                return BorderSide(
                                  color: AppColors.accent,
                                  width: 2.0,
                                );
                              }
                              return BorderSide(
                                color: AppColors.accent,
                                width: 2.0,
                              );
                            },
                          ),
                          onChanged: (val) {
                            setState(() {
                              _sameAsWhatsapp = val ?? false;
                              // When unchecking (don't use different number)
                              if (!_sameAsWhatsapp) {
                                _callingNumberController.text =
                                    whatsappController.text;
                                mobileController.text = whatsappController.text;
                              } else {
                                // When checking (use different number)
                                _callingNumberController.text = '';
                                mobileController.text = '';
                              }
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.relatedElementSpacing),

                      // Calling Number
                      TextFormField(
                        controller: _callingNumberController,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Calling Number *',
                          counterText: '', // Hides the counter
                          labelStyle: AppTextStyles.body,
                          filled: false,
                          fillColor: AppColors.transparent,
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: AppColors.accent, width: 2),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: AppColors.border.withOpacity(0.6)),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            color: _sameAsWhatsapp
                                ? AppColors.text
                                : AppColors.text.withOpacity(0.5),
                            size: 20,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          errorStyle: AppTextStyles.body.copyWith(
                            color: AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        keyboardType: TextInputType.phone,
                        enabled:
                            _sameAsWhatsapp, // Enable when checkbox is checked
                        validator: (value) {
                          if (!_sameAsWhatsapp) {
                            // When disabled, it should have WhatsApp number automatically
                            return null;
                          }
                          if (value == null || value.trim().isEmpty) {
                            return 'Calling number is required';
                          }

                          // Remove any non-digit characters
                          String cleanNumber =
                              value.replaceAll(RegExp(r'[^0-9+]'), '');

                          // Remove leading '+' if present
                          if (cleanNumber.startsWith('+')) {
                            cleanNumber = cleanNumber.substring(1);
                          }

                          // Remove country code '91' if present
                          if (cleanNumber.startsWith('91') &&
                              cleanNumber.length > 10) {
                            cleanNumber = cleanNumber.substring(2);
                          }

                          // Check if remaining number is exactly 10 digits
                          if (cleanNumber.length != 10) {
                            return 'Please enter a valid 10-digit mobile number';
                          }

                          // Check if all remaining characters are digits
                          if (!RegExp(r'^[0-9]+$').hasMatch(cleanNumber)) {
                            return 'Please enter only numeric digits';
                          }

                          // Validate first digit (should be 6-9 for Indian mobile numbers)
                          if (!RegExp(r'^[6-9]').hasMatch(cleanNumber)) {
                            return 'Invalid mobile number format';
                          }

                          return null;
                        },
                        onChanged: (val) {
                          mobileController.text = val;
                        },
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        cursorColor: AppColors.accent,
                      ),
                      const SizedBox(height: AppSpacing.sectionSpacing),

                      // Date of Birth (replacing Age)
                      GestureDetector(
                        onTap: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDateOfBirth != null
                                ? DateTime.tryParse(selectedDateOfBirth!) ??
                                    DateTime(2000)
                                : DateTime(2000),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                            // Enhanced calendar styling with proper theme integration
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData(
                                  colorScheme: ColorScheme.light(
                                    primary: AppColors
                                        .accent, // Header and selected date
                                    onPrimary:
                                        AppColors.card, // Header text color
                                    surface:
                                        AppColors.card, // Calendar background
                                    onSurface:
                                        AppColors.text, // Calendar text color
                                    secondary:
                                        AppColors.accent, // Accent elements
                                    onSecondary:
                                        AppColors.card, // Accent text color
                                    background:
                                        AppColors.card, // Dialog background
                                    onBackground:
                                        AppColors.text, // Background text color
                                  ),
                                  dialogBackgroundColor: AppColors
                                      .background, // Clean dialog background
                                  dialogTheme: DialogThemeData(
                                    backgroundColor: AppColors.background,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          AppSpacing.cardBorderRadius),
                                    ),
                                    elevation: 8,
                                  ),
                                  textButtonTheme: TextButtonThemeData(
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.accent,
                                      textStyle: AppTextStyles.body.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  datePickerTheme: DatePickerThemeData(
                                    backgroundColor: AppColors
                                        .card, // Calendar main background
                                    headerBackgroundColor:
                                        AppColors.accent, // Header background
                                    headerForegroundColor:
                                        AppColors.card, // Header text
                                    dayForegroundColor: MaterialStateProperty
                                        .resolveWith<Color>((states) {
                                      if (states
                                          .contains(MaterialState.selected)) {
                                        return AppColors
                                            .card; // Selected date text
                                      }
                                      return AppColors
                                          .text; // Regular date text
                                    }),
                                    dayBackgroundColor: MaterialStateProperty
                                        .resolveWith<Color>((states) {
                                      if (states
                                          .contains(MaterialState.selected)) {
                                        return AppColors
                                            .accent; // Selected date background
                                      }
                                      return AppColors
                                          .transparent; // Regular date background
                                    }),
                                    todayForegroundColor:
                                        MaterialStateProperty.all(
                                            AppColors.text),
                                    todayBackgroundColor:
                                        MaterialStateProperty.all(
                                            AppColors.transparent),
                                    yearForegroundColor: MaterialStateProperty
                                        .resolveWith<Color>((states) {
                                      if (states
                                          .contains(MaterialState.selected)) {
                                        return AppColors.card;
                                      }
                                      return AppColors.text;
                                    }),
                                    yearBackgroundColor: MaterialStateProperty
                                        .resolveWith<Color>((states) {
                                      if (states
                                          .contains(MaterialState.selected)) {
                                        return AppColors.accent;
                                      }
                                      return AppColors.transparent;
                                    }),
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            // Format date as YYYY-MM-DD
                            String formattedDate =
                                '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                            setState(() {
                              selectedDateOfBirth = formattedDate;
                            });
                          }
                        },
                        child: AbsorbPointer(
                          child: TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Date of Birth (optional)',
                              hintText: selectedDateOfBirth != null
                                  ? _formatDisplayDate(selectedDateOfBirth!)
                                  : 'Select your date of birth',
                              hintStyle: AppTextStyles.body.copyWith(
                                color: AppColors.text,
                              ),
                              labelStyle: AppTextStyles.body,
                              filled: false,
                              fillColor: AppColors.transparent,
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: AppColors.border),
                                borderRadius: BorderRadius.circular(
                                    AppSpacing.textFieldBorderRadius),
                              ),
                              suffixIcon: Icon(
                                Icons.calendar_today,
                                color: AppColors.accent,
                                size: 20,
                              ),
                            ),
                            // Show the calculated age value
                            controller: TextEditingController(
                              text: selectedDateOfBirth != null
                                  ? _formatDisplayDate(selectedDateOfBirth!)
                                  : '',
                            ),
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.text,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionSpacing),

                      // Bio (moved to basic information section)
                      TextFormField(
                        controller: bioController,
                        decoration: InputDecoration(
                          labelText: 'Bio',
                          labelStyle: AppTextStyles.body,
                          hintText: 'Write a short bio about yourself',
                          filled: false,
                          fillColor: AppColors.text,
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.accent,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                          ),
                        ),
                        maxLines: 3,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        cursorColor: AppColors.accent,
                      ),
                      const SizedBox(height: AppSpacing.sectionSpacing),

                      // Professional Information Section
                      Text(
                        'Professional Information',
                        style: AppTextStyles.subheading.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // Company Name
                      _buildTextField(
                        'Company Name *',
                        companyController,
                        TextInputType.text,
                        Icons.business,
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // Year of Experience
                      _buildTextField(
                        'Year of Experience *',
                        experienceController,
                        TextInputType.number,
                        Icons.work,
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // Expertise section with dialog
                      Text('Expertise *',
                          style: AppTextStyles.subheading.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 20,
                            color: AppColors.text,
                          )),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          await SelectionController.handleSelection(
                            context: context,
                            type: SelectionType.skills,
                            currentSelection:
                                SelectionController.getSelectionString(
                                    selectedExpertise),
                            onSelectionChanged: (newSelection) {
                              setState(() {
                                selectedExpertise =
                                    SelectionController.getSelectedList(
                                        newSelection);
                              });
                            },
                            customTitle: 'Select Expertise',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                            color: AppColors.card,
                          ),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: selectedExpertise.isEmpty
                                ? [
                                    Text('Select or add expertise',
                                        style: AppTextStyles.body.copyWith(
                                          fontSize: 16,
                                          color: AppColors.text,
                                        ))
                                  ]
                                : selectedExpertise
                                    .map((tag) => Chip(
                                          label: Text(tag.trim()),
                                          backgroundColor: AppColors.background,
                                          labelStyle:
                                              AppTextStyles.body.copyWith(
                                            color: AppColors.text,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ))
                                    .toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // LinkedIn Profile
                      _buildTextField(
                        'LinkedIn Profile URL',
                        linkedinController,
                        TextInputType.url,
                        Icons.link,
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // GitHub Profile
                      _buildTextField(
                        'GitHub Profile URL',
                        githubController,
                        TextInputType.url,
                        Icons.code,
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      // Interests
                      Text('Interests',
                          style: AppTextStyles.subheading.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: 20,
                            color: AppColors.text,
                          )),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          await SelectionController.handleSelection(
                            context: context,
                            type: SelectionType.interests,
                            currentSelection:
                                SelectionController.getSelectionString(
                                    selectedInterests),
                            onSelectionChanged: (newSelection) {
                              setState(() {
                                selectedInterests =
                                    SelectionController.getSelectedList(
                                        newSelection);
                              });
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(
                                AppSpacing.textFieldBorderRadius),
                            color: AppColors.card,
                          ),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: selectedInterests.isEmpty
                                ? [
                                    Text('Select or add interests',
                                        style: AppTextStyles.body.copyWith(
                                          fontSize: 16,
                                          color: AppColors.text,
                                        ))
                                  ]
                                : selectedInterests
                                    .where((tag) => tag
                                        .trim()
                                        .isNotEmpty) // Filter out empty tags
                                    .map((tag) => Chip(
                                          label: Text(tag.trim()),
                                          backgroundColor: AppColors.background,
                                          labelStyle:
                                              AppTextStyles.body.copyWith(
                                            color: AppColors.text,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ))
                                    .toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.textFieldSpacing),

                      if (isAdmin)
                        _buildReadOnlyField(
                          'Admin Status',
                          'You are an Admin',
                          Icons.admin_panel_settings,
                        )
                      else if (adminRequestStatus == 'pending')
                        _buildReadOnlyField(
                          'Admin Request Status',
                          'Your admin registration request is pending approval',
                          Icons.hourglass_top,
                        )
                      else if (!isAdmin && adminRequestStatus != 'pending')
                        Card(
                          color: AppColors.accent.withOpacity(0.1),
                          elevation: AppSpacing.smallCardElevation,
                          shadowColor: AppColors.text.withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                AppSpacing.smallCardBorderRadius),
                            side: BorderSide(
                              color: AppColors.border.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(
                                AppSpacing.smallCardPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Checkbox(
                                      value: adminRequest,
                                      activeColor: AppColors.accent,
                                      checkColor: AppColors.text,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      fillColor: MaterialStateProperty
                                          .resolveWith<Color>(
                                        (Set<MaterialState> states) {
                                          if (states.contains(
                                              MaterialState.selected)) {
                                            return AppColors.accent;
                                          }
                                          return AppColors.transparent;
                                        },
                                      ),
                                      side: MaterialStateBorderSide.resolveWith(
                                        (Set<MaterialState> states) {
                                          if (states.contains(
                                              MaterialState.selected)) {
                                            return BorderSide(
                                              color: AppColors.accent,
                                              width: 2.0,
                                            );
                                          }
                                          return BorderSide(
                                            color: AppColors.text,
                                            width: 2.0,
                                          );
                                        },
                                      ),
                                      onChanged: (val) => setState(() {
                                        adminRequest = val ?? false;
                                      }),
                                    ),
                                    // const SizedBox(width: 8),
                                    // const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Register as Admin',
                                        style: AppTextStyles.body.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: adminRequest
                                              ? AppColors.text
                                              : AppColors.text,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sectionSpacing),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: AppSpacing.buttonHeight,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.background,
                            foregroundColor: AppColors.text,
                            disabledBackgroundColor:
                                AppColors.background.withOpacity(0.6),
                            disabledForegroundColor:
                                AppColors.text.withOpacity(0.8),
                            elevation: AppSpacing.buttonElevation,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.buttonBorderRadius),
                              side: BorderSide(
                                color: AppColors.accent,
                                width: 2,
                              ),
                            ),
                          ),
                          icon: _isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          AppColors.text)),
                                )
                              : Icon(Icons.save, color: AppColors.text),
                          label: Text(
                            _isLoading ? 'Saving...' : 'Save Changes',
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value, IconData icon) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.body.copyWith(
          color: AppColors.text,
        ),
        prefixIcon: Icon(icon, color: AppColors.text),
        filled: false,
        fillColor: AppColors.transparent.withOpacity(0.5),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.textFieldBorderRadius),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.textFieldBorderRadius),
        ),
      ),
      style: AppTextStyles.body.copyWith(
        color: AppColors.text,
      ),
      controller: TextEditingController(text: value),
      enabled: false,
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    TextInputType keyboardType,
    IconData icon, {
    bool obscureText = false,
    bool enabled = true,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      enabled: enabled,
      maxLines: maxLines,
      style: AppTextStyles.body.copyWith(
        color: AppColors.text,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.body.copyWith(
          color: enabled ? AppColors.text : AppColors.text.withOpacity(0.5),
        ),
        prefixIcon: Icon(
          icon,
          color: enabled ? AppColors.text : AppColors.text.withOpacity(0.5),
        ),
        filled: false,
        fillColor: enabled ? AppColors.text : AppColors.text.withOpacity(0.5),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.textFieldBorderRadius),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.accent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.textFieldBorderRadius),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(AppSpacing.textFieldBorderRadius),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    // Validate mandatory fields
    if (!_validateMandatoryFields()) {
      return;
    }
    setState(() {
      _isLoading = true;
    });

    try {
      // Base profile data
      final Map<String, dynamic> profileData = {
        'name': nameController.text.trim(),
        'phone': mobileController.text.trim(),
        'whatsapp': whatsappController.text.trim(),
        'company': companyController.text.trim(),
        'expertise':
            selectedExpertise.where((e) => e.trim().isNotEmpty).toList(),
        'experience': experienceController.text.trim(),
        'linkedin_url': linkedinController.text.trim(),
        'github_url': githubController.text.trim(),
        'bio': bioController.text.trim(),
        'interests':
            selectedInterests.where((e) => e.trim().isNotEmpty).toList(),
        'dateOfBirth': selectedDateOfBirth,
        ...(!isAdmin
            ? {
                'admin_request': adminRequest,
              }
            : {}),
      };

      final response = await _userService.updateUserProfile(
        profileData: profileData,
      );

      if (response.success) {
        _showSuccessMessage('Profile updated successfully!');
        Navigator.pop(context, true); // Return true to indicate success
      } else {
        _showErrorMessage(response.message);
      }
    } catch (error) {
      _showErrorMessage('Failed to update profile: $error');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: AppTextStyles.body.copyWith(color: AppColors.text)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _validateMandatoryFields() {
    final mandatoryFields = {
      'Name': nameController.text.trim(),
      'WhatsApp Number': whatsappController.text.trim(),
      'Company': companyController.text.trim(),
      'Experience': experienceController.text.trim(),
    };

    // Check mandatory fields
    for (var entry in mandatoryFields.entries) {
      if (entry.value.isEmpty) {
        _showErrorMessage('${entry.key} is required');
        return false;
      }
    }

    // Check expertise
    if (selectedExpertise.isEmpty) {
      _showErrorMessage('Please select at least one expertise');
      return false;
    }

    // Check calling number when different number is selected
    if (_sameAsWhatsapp && _callingNumberController.text.trim().isEmpty) {
      _showErrorMessage(
          'Calling number is required when using different number');
      return false;
    }

    return true;
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: AppTextStyles.body.copyWith(color: AppColors.text)),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
