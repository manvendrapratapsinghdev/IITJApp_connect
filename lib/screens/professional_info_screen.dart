import 'package:flutter/material.dart';
import 'package:student/constants/api_constants.dart';
import '../controllers/onboarding_controller.dart';
import '../controllers/selection_controller.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import 'landing_screen.dart';
import '../services/analytics_service.dart';

class ProfessionalInfoScreen extends StatefulWidget {
  final OnboardingController controller;

  const ProfessionalInfoScreen({
    super.key,
    required this.controller,
  });

  @override
  State<ProfessionalInfoScreen> createState() => _ProfessionalInfoScreenState();
}

class _ProfessionalInfoScreenState extends State<ProfessionalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final AnalyticsService _analyticsService = AnalyticsService();
  late final TextEditingController _companyController;
  late final TextEditingController _experienceController;
  late final TextEditingController _linkedinController;
  late final TextEditingController _githubController;

  @override
  void initState() {
    super.initState();
    try {
      // Initialize controllers with existing values from the userProfile
      _companyController =
          TextEditingController(text: widget.controller.userProfile.company);
      _experienceController =
          TextEditingController(text: widget.controller.userProfile.experience);
      _linkedinController = TextEditingController(
          text: widget.controller.userProfile.linkedinUrl);
      _githubController =
          TextEditingController(text: widget.controller.userProfile.githubUrl);

      // Add listeners for text changes
      _companyController.addListener(_onCompanyChanged);
      _experienceController.addListener(_onExperienceChanged);
      _linkedinController.addListener(_onLinkedinChanged);
      _githubController.addListener(_onGithubChanged);
    } catch (e) {
      // Error initializing controllers - silently handled
    }
  }

  void _onCompanyChanged() {
    if (mounted) {
      widget.controller.updateField('company', _companyController.text);
    }
  }

  void _onExperienceChanged() {
    if (mounted) {
      widget.controller.updateField('experience', _experienceController.text);
    }
  }

  void _onLinkedinChanged() {
    if (mounted) {
      widget.controller.updateField('linkedin_url', _linkedinController.text);
    }
  }

  void _onGithubChanged() {
    if (mounted) {
      widget.controller.updateField('github_url', _githubController.text);
    }
  }

  @override
  void dispose() {
    // Remove listeners before disposing
    _companyController.removeListener(_onCompanyChanged);
    _experienceController.removeListener(_onExperienceChanged);
    _linkedinController.removeListener(_onLinkedinChanged);
    _githubController.removeListener(_onGithubChanged);

    _companyController.dispose();
    _experienceController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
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
            'Professional Information',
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
              padding: const EdgeInsets.all(AppSpacing.cardInternalPadding),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sectionSpacing),
                  shrinkWrap: true,
                  children: [
                    TextFormField(
                      controller: _companyController,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Company Name *',
                        labelStyle: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        filled: false,
                        fillColor: AppColors.transparent,
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.border),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: AppColors.accent, width: 2),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.error),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Company name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.textFieldSpacing),
                    TextFormField(
                      controller: _experienceController,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Year of Experience *',
                        labelStyle: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        filled: false,
                        fillColor: AppColors.transparent,
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.border),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: AppColors.accent, width: 2),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.error),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        counterText:
                            '', // Hide the counter UI while keeping maxLength logic
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 2, // Keep the 2-digit validation logic
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Experience is required';
                        }
                        final numVal = int.tryParse(val);
                        if (numVal == null || numVal < 0 || numVal > 50) {
                          return 'Enter a value between 0 and 50';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.textFieldSpacing),
                    TextFormField(
                      controller: _linkedinController,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                      ),
                      decoration: InputDecoration(
                        labelText: 'LinkedIn Profile URL',
                        labelStyle: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        filled: false,
                        fillColor: AppColors.transparent,
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.border),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: AppColors.accent, width: 2),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.error),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                      ),
                      onChanged: (val) {
                        setState(() {
                          widget.controller.updateField('linkedinUrl', val);
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.textFieldSpacing),
                    TextFormField(
                      controller: _githubController,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                      ),
                      decoration: InputDecoration(
                        labelText: 'GitHub Profile URL',
                        labelStyle: AppTextStyles.body.copyWith(
                          color: AppColors.text,
                        ),
                        filled: false,
                        fillColor: AppColors.transparent,
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.border),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: AppColors.accent, width: 2),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.error),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                        ),
                      ),
                      onChanged: (val) {
                        setState(() {
                          widget.controller.updateField('githubUrl', val);
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.sectionSpacing * 1.5),
                    Text('Expertise *',
                        style: AppTextStyles.subheading.copyWith(
                          color: AppColors.text,
                          fontWeight: FontWeight.w500,
                          fontSize: 20,
                        )),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        await SelectionController.handleSelection(
                          context: context,
                          type: SelectionType.skills,
                          currentSelection:
                              widget.controller.userProfile.expertise,
                          onSelectionChanged: (newSelection) {
                            widget.controller
                                .updateField('expertise', newSelection);
                            setState(() {});
                          },
                          customTitle: 'Select Expertise',
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 12), // Increased padding
                        decoration: BoxDecoration(
                          border: Border.fromBorderSide(
                              BorderSide(color: AppColors.border)),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                          color: AppColors.background,
                        ),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8, // Added vertical spacing between lines
                          children: widget
                                  .controller.userProfile.expertise.isEmpty
                              ? [
                                  Text('Select or add expertise',
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 16,
                                        color: AppColors.text,
                                      ))
                                ]
                              : widget.controller.userProfile.expertise
                                  .split(',')
                                  .map((tag) => Chip(
                                        label: Text(tag.trim()),
                                        backgroundColor: AppColors.background,
                                        labelStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.text,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ))
                                  .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sectionSpacing),
                    Text('Interests',
                        style: AppTextStyles.subheading.copyWith(
                          color: AppColors.text,
                          fontWeight: FontWeight.w500,
                          fontSize: 20,
                        )),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        await SelectionController.handleSelection(
                          context: context,
                          type: SelectionType.interests,
                          currentSelection:
                              widget.controller.userProfile.interests,
                          onSelectionChanged: (newSelection) {
                            widget.controller
                                .updateField('interests', newSelection);
                            setState(() {});
                          },
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.fromBorderSide(
                              BorderSide(color: AppColors.border)),
                          borderRadius: const BorderRadius.all(Radius.circular(
                              AppSpacing.textFieldBorderRadius)),
                          color: AppColors.background,
                        ),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: widget
                                  .controller.userProfile.interests.isEmpty
                              ? [
                                  Text('Select or add interests',
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 16,
                                        color: AppColors.text,
                                      ))
                                ]
                              : widget.controller.userProfile.interests
                                  .split(',')
                                  .map((tag) => Chip(
                                        label: Text(tag.trim()),
                                        backgroundColor: AppColors.background,
                                        labelStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.text,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ))
                                  .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.formElementSpacing),
                    SizedBox(
                      width: double.infinity,
                      height: AppSpacing.buttonHeight,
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
                          shadowColor: AppColors.text.withOpacity(0.25),
                        ),
                        onPressed: () async {
                          _analyticsService.logClick('onboarding_signup');
                          // Custom validation for expertise
                          bool isValid = _formKey.currentState!.validate();

                          // Check if expertise is selected
                          if (widget.controller.userProfile.expertise
                              .trim()
                              .isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                    'Please select at least one expertise'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            isValid = false;
                          }

                          if (isValid) {
                            // Show loading indicator
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => Center(
                                child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.text)),
                              ),
                            );

                            try {
                              // Submitting profile...
                              final result =
                                  await widget.controller.submitProfile();
                              // API Response received

                              if (context.mounted) {
                                Navigator.of(context)
                                    .pop(); // Close loading dialog

                                if (result.success) {
                                  // Show success message briefly, then close the dialog
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: AppColors.card,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                            AppSpacing.cardBorderRadius),
                                      ),
                                      title: Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: AppColors.accent,
                                            size: 28,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Welcome Aboard!',
                                            style:
                                                AppTextStyles.heading.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.text,
                                            ),
                                          ),
                                        ],
                                      ),
                                      content: Text(
                                        'Your profile has been completed successfully. You\'re all set to explore the app!',
                                        style: AppTextStyles.body.copyWith(
                                          color:
                                              AppColors.text.withOpacity(0.8),
                                        ),
                                      ),
                                      actions: [
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.accent,
                                            foregroundColor: AppColors.card,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 24,
                                              vertical: 12,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppSpacing.buttonBorderRadius,
                                              ),
                                            ),
                                            elevation:
                                                AppSpacing.buttonElevation,
                                          ),
                                          onPressed: () async {
                                            Navigator.of(context).pop();
                                            Navigator.of(context)
                                                .pushAndRemoveUntil(
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const LandingScreen(),
                                              ),
                                              (route) => false,
                                            );
                                          },
                                          child: Text(
                                            'Get Started',
                                            style: AppTextStyles.body.copyWith(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.text,
                                            ),
                                          ),
                                        ),
                                      ],
                                      actionsPadding: const EdgeInsets.fromLTRB(
                                          24, 0, 24, 24),
                                    ),
                                  );
                                } else {
                                  // Show error message
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Onboarding Failed'),
                                      content: Text(result.message),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text('OK'),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              }
                            } catch (error) {
                              if (context.mounted) {
                                Navigator.of(context)
                                    .pop(); // Close loading dialog
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Error'),
                                    content:
                                        const Text(ApiConstants.errorMessage),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            }
                          }
                        },
                        child: Text(
                          'Sign Up',
                          style: AppTextStyles.button.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }
}
