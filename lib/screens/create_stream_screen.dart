import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../services/post_service.dart';
import '../utils/utilities.dart';

class CreateStreamScreen extends StatefulWidget {
  final String? userToken;
  final String? userRole;

  const CreateStreamScreen({super.key, this.userToken, this.userRole});

  @override
  State<CreateStreamScreen> createState() => _CreateStreamScreenState();
}

class _CreateStreamScreenState extends State<CreateStreamScreen> {
  final _formKey = GlobalKey<FormState>();
  final PostService _postService =
      PostService.instance; // Use singleton instance

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isAnnouncement = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _linkController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createPost() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _postService.createStreamPost(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        isAnnouncement: Utilities.isAdminRole()
            ? _isAnnouncement
            : false, // Only allow admins to mark as announcement
        link: _linkController.text.trim().isNotEmpty
            ? _linkController.text.trim()
            : null,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        if (response.success) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.success,
            ),
          );
          // Navigate back to refresh the stream
          Navigator.pop(
              context, true); // Pass true to indicate post was created
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating post: $error'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Row(
          children: [
            Text('Create Stream', style: AppTextStyles.heading),
            if (Utilities.isAdminRole()) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accent, width: 1),
                ),
                child: Text(
                  'ADMIN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ],
        ),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Title *',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.sectionSpacing),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Enter stream title',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.accent, width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  if (value.trim().length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.textFieldSpacing),
              const Text('Link (optional)',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.sectionSpacing),
              TextFormField(
                controller: _linkController,
                decoration: InputDecoration(
                  hintText: 'Enter link (if any)',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.accent, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.textFieldSpacing),
              const Text('Description *',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.sectionSpacing),
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 10,
                decoration: InputDecoration(
                  hintText: 'Enter stream description',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.accent, width: 2),
                  ),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description is required';
                  }
                  if (value.trim().length < 10) {
                    return 'Description must be at least 10 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.textFieldSpacing),
              // Show announcement checkbox only for admin users
              if (Utilities.isAdminRole()) ...{
                CheckboxListTile(
                  title: const Text('Mark as Announcement'),
                  subtitle:
                      const Text('Important announcements for all students'),
                  value: _isAnnouncement,
                  activeColor: AppColors.accent,
                  checkColor: AppColors.card,
                  onChanged: (value) {
                    setState(() {
                      _isAnnouncement = value ?? false;
                    });
                  },
                ),
              },
              // Add bottom padding for keyboard space
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.formElementSpacing,
            AppSpacing.textFieldSpacing, AppSpacing.formElementSpacing, 32.0),
        child: ElevatedButton.icon(
          onPressed: _isLoading ? null : _createPost,
          icon: _isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.text)),
                )
              : const Icon(Icons.send),
          label: Text(_isLoading ? 'Creating...' : 'Create Stream'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
            backgroundColor: AppColors.card,
            foregroundColor: AppColors.text,
            elevation: 6,
            shadowColor: AppColors.text.withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(AppSpacing.buttonBorderRadius),
              side: BorderSide(color: AppColors.accent, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}
