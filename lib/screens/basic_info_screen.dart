import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:student/constants/api_constants.dart';
import '../controllers/onboarding_controller.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import 'professional_info_screen.dart';
import '../services/analytics_service.dart';

class BasicInfoScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const BasicInfoScreen({super.key, this.userData});

  @override
  State<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends State<BasicInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final OnboardingController controller;
  final AnalyticsService _analyticsService = AnalyticsService();
  bool _sameAsWhatsapp = false; // Default unchecked - different calling number
  final TextEditingController _callingNumberController =
      TextEditingController();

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
    controller = OnboardingController();
    final userData = widget.userData ?? {};
    // Set token for API calls
    if (userData.isNotEmpty) {
      debugPrint('Setting token in OnboardingController');
      controller.setToken(userData[ApiConstants.authTokenKey] ?? '');
      controller.updateField('email', userData[ApiConstants.emailKey] ?? '');
      controller.updateField('name', userData[ApiConstants.nameKey] ?? '');
    }
  }

  @override
  void dispose() {
    _callingNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(AppSpacing.headerHeight),
        child: AppBar(
          backgroundColor: AppColors.header,
          foregroundColor: AppColors.text,
          centerTitle: true,
          title: Text(
            'Basic Information',
            style: AppTextStyles.heading,
          ),
          iconTheme: IconThemeData(color: AppColors.text),
          elevation: AppSpacing.headerElevation,
          bottom: PreferredSize(
            preferredSize:
                const Size.fromHeight(AppSpacing.headerDividerHeight),
            child: Container(
              height: AppSpacing.headerDividerHeight,
              color: AppColors.border.withOpacity(0.3),
            ),
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
          child: Card(
            color: AppColors.card,
            elevation: AppSpacing.cardElevation,
            shadowColor: AppColors.text.withOpacity(0.6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
              side: BorderSide(
                color: AppColors.accent.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing
                  .cardInternalPadding), // Increased from 24.0 to 32.0
              child: Form(
                key: _formKey,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Email ID',
                        labelStyle: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        filled: false,
                        fillColor: AppColors.transparent.withOpacity(0.5),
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
                        disabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                              color: AppColors.border.withOpacity(0.6)),
                          borderRadius: BorderRadius.circular(
                              AppSpacing.textFieldBorderRadius),
                        ),
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: AppColors.text,
                          size: 20,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                      ),
                      initialValue: controller.userProfile.email,
                      enabled: false,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 18), // Spacing between text fields
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Name *',
                        labelStyle: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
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
                        prefixIcon: Icon(
                          Icons.person_outline,
                          color: AppColors.text,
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
                      initialValue: controller.userProfile.name,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Name is required';
                        }
                        return null;
                      },
                      onChanged: (val) => controller.updateField('name', val),
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                      ),
                      cursorColor: AppColors.text,
                    ),
                    const SizedBox(
                        height: AppSpacing
                            .textFieldSpacing), // Spacing between text fields
                    TextFormField(
                      maxLength: 10,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      ],
                      decoration: InputDecoration(
                        labelText: 'WhatsApp Number *',
                        counterText: '', // Hides the counter
                        labelStyle: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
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
                      initialValue: controller.userProfile.whatsapp,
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
                        controller.updateField('whatsapp', val);
                        // Always update mobile number and phone with WhatsApp if checkbox is unchecked
                        if (!_sameAsWhatsapp) {
                          controller.updateField('phone', val);
                          // Update the calling number field display
                          _callingNumberController.text = val;
                        }
                      },
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                      ),
                      cursorColor: AppColors.text,
                    ),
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
                        title: Text('Use different calling number',
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppColors.text,
                            )),
                        subtitle: Text(
                          'Check this if your WhatsApp number is different from your calling number',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.text,
                          ),
                        ),
                        value: _sameAsWhatsapp,
                        activeColor: AppColors.accent,
                        checkColor: AppColors.card,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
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
                            // If checkbox is unchecked, copy WhatsApp number to calling number and phone
                            if (!_sameAsWhatsapp) {
                              controller.updateField(
                                  'phone', controller.userProfile.whatsapp);
                              // Update the calling number field to show WhatsApp number
                              _callingNumberController.text =
                                  controller.userProfile.whatsapp;
                            } else {
                              // If checkbox is checked (different calling number), clear the mobile field
                              controller.updateField('phone', '');
                              // Clear the calling number field for user input
                              _callingNumberController.clear();
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(
                        height: AppSpacing
                            .relatedElementSpacing), // Small spacing for related elements
                    if (_sameAsWhatsapp)
                      TextFormField(
                        controller: _callingNumberController,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Calling Number *',
                          counterText: '', // Hides the counter
                          labelStyle: AppTextStyles.body.copyWith(
                            color: AppColors.text,
                          ),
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
                            color: AppColors.text,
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
                        validator: (value) {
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
                          controller.updateField('phone', val);
                        },
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        cursorColor: AppColors.text,
                      ),
                    const SizedBox(
                        height: AppSpacing.sectionSpacing), // Section spacing
                    GestureDetector(
                      onTap: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime(2000),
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
                                  dayForegroundColor:
                                      MaterialStateProperty.resolveWith<Color>(
                                          (states) {
                                    if (states
                                        .contains(MaterialState.selected)) {
                                      return AppColors
                                          .card; // Selected date text
                                    }
                                    return AppColors.text; // Regular date text
                                  }),
                                  dayBackgroundColor:
                                      MaterialStateProperty.resolveWith<Color>(
                                          (states) {
                                    if (states
                                        .contains(MaterialState.selected)) {
                                      return AppColors
                                          .accent; // Selected date background
                                    }
                                    return AppColors
                                        .transparent; // Regular date background
                                  }),
                                  todayForegroundColor:
                                      MaterialStateProperty.all(AppColors.text),
                                  todayBackgroundColor:
                                      MaterialStateProperty.all(
                                          AppColors.transparent),
                                  yearForegroundColor:
                                      MaterialStateProperty.resolveWith<Color>(
                                          (states) {
                                    if (states
                                        .contains(MaterialState.selected)) {
                                      return AppColors.card;
                                    }
                                    return AppColors.text;
                                  }),
                                  yearBackgroundColor:
                                      MaterialStateProperty.resolveWith<Color>(
                                          (states) {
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
                          controller.updateField('age', formattedDate);
                          setState(() {});
                        }
                      },
                      child: AbsorbPointer(
                        child: TextFormField(
                          decoration: InputDecoration(
                            labelText: 'Date of Birth (optional)',
                            hintText: controller.userProfile.age != null
                                ? _formatDisplayDate(
                                    controller.userProfile.age!)
                                : 'Select your date of birth',
                            hintStyle: AppTextStyles.body.copyWith(
                              color: AppColors.text,
                            ),
                            labelStyle: AppTextStyles.body.copyWith(
                              color: AppColors.text,
                            ),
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
                            text: controller.userProfile.age != null
                                ? _formatDisplayDate(
                                    controller.userProfile.age!)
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
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Bio',
                        labelStyle: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        hintText: 'Write a short bio about yourself',
                        filled: false,
                        fillColor: AppColors.transparent,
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
                      initialValue: controller.userProfile.bio,
                      onChanged: (val) => controller.updateField('bio', val),
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                      ),
                      cursorColor: AppColors.text,
                    ),
                    const SizedBox(height: AppSpacing.sectionSpacing),
                    // Admin Registration Section Card
                    Card(
                      color: AppColors.background,
                      elevation: AppSpacing.smallCardElevation,
                      shadowColor: AppColors.text.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            AppSpacing.smallCardBorderRadius),
                        side: BorderSide(
                          color: controller.userProfile.registerAsAdmin
                              ? AppColors.accent
                              : AppColors.border,
                          width: controller.userProfile.registerAsAdmin ? 2 : 1,
                        ),
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(AppSpacing.smallCardPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Main checkbox row with icon and improved layout
                            Row(
                              children: [
                                Checkbox(
                                  value: controller.userProfile.registerAsAdmin,
                                  activeColor: AppColors.accent,
                                  checkColor: AppColors.card,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  fillColor:
                                      MaterialStateProperty.resolveWith<Color>(
                                    (Set<MaterialState> states) {
                                      if (states
                                          .contains(MaterialState.selected)) {
                                        return AppColors.accent;
                                      }
                                      return AppColors.transparent;
                                    },
                                  ),
                                  side: MaterialStateBorderSide.resolveWith(
                                    (Set<MaterialState> states) {
                                      if (states
                                          .contains(MaterialState.selected)) {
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
                                  onChanged: (val) => setState(() =>
                                      controller.updateField(
                                          'registerAsAdmin', val ?? false)),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.admin_panel_settings_outlined,
                                  color: controller.userProfile.registerAsAdmin
                                      ? AppColors.accent
                                      : AppColors.text,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Register as Admin',
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color:
                                          controller.userProfile.registerAsAdmin
                                              ? AppColors.text
                                              : AppColors.text,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.only(left: 48.0),
                              child: Text(
                                'Request admin privileges for managing content and approving user submissions',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.text,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                        height: AppSpacing
                            .formElementSpacing), // Increased spacing proportionally (20 -> 24)
                    SizedBox(
                      width: double.infinity,
                      height:
                          AppSpacing.buttonHeight, // Increased button height
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.background,
                          foregroundColor: AppColors.text,
                          padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.buttonVerticalPadding),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                AppSpacing.buttonBorderRadius),
                            side: BorderSide(
                              color: AppColors.accent,
                              width: 2,
                            ),
                          ),
                          elevation: AppSpacing.buttonElevation,
                          shadowColor: AppColors.text.withOpacity(0.4),
                        ),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _analyticsService.logClick('onboarding_next');
                            // Navigate to Professional Info Screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfessionalInfoScreen(
                                  controller: controller,
                                ),
                              ),
                            );
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Next',
                              style: AppTextStyles.button.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
