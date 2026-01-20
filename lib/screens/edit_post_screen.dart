import 'package:flutter/material.dart';
import 'package:student/utils/utilities.dart';
import '../models/post.dart';
import '../services/post_service.dart';
import '../constants/theme.dart'; // For AppColors
import '../constants/spacing.dart';

class EditPostScreen extends StatefulWidget {
  final Post post;
  final Function(Post) onPostUpdated;

  const EditPostScreen({
    super.key,
    required this.post,
    required this.onPostUpdated,
  });

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _linkController = TextEditingController();

  final PostService _postService =
      PostService.instance; // Use singleton instance

  bool _isLoading = false;
  bool _isAnnouncement = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill form with existing post data
    _titleController.text = widget.post.title;
    _descriptionController.text = widget.post.description;
    _linkController.text = widget.post.link;
    _isAnnouncement = widget.post.isAnnouncement;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _updatePost() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _postService.updateStreamPost(
        postId: widget.post.id!,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        link: _linkController.text.trim().isEmpty
            ? null
            : _linkController.text.trim(),
        isAnnouncement: _isAnnouncement,
      );

      if (response.success && response.post != null) {
        // Call the callback with updated post
        widget.onPostUpdated(response.post!);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.of(context).pop();
        }
      } else {
        _showError(response.message);
      }
    } catch (error) {
      _showError('Network error: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
        ),
      );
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
            Text('Edit Post', style: AppTextStyles.heading),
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
              // Post Type Toggle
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
                const SizedBox(height: AppSpacing.textFieldSpacing),
              },
              // Title Field
              Text('Title *',
                  style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold, color: AppColors.text)),
              const SizedBox(height: AppSpacing.sectionSpacing),
              TextFormField(
                controller: _titleController,
                style: AppTextStyles.body.copyWith(color: AppColors.text),
                decoration: InputDecoration(
                  hintText: 'Enter post title',
                  hintStyle: AppTextStyles.body
                      .copyWith(color: AppColors.text.withOpacity(0.6)),
                  border: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.border)),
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

              // Description Field
              Text('Description *',
                  style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold, color: AppColors.text)),
              const SizedBox(height: AppSpacing.sectionSpacing),
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 10,
                style: AppTextStyles.body.copyWith(color: AppColors.text),
                decoration: InputDecoration(
                  hintText: 'Enter post description',
                  hintStyle: AppTextStyles.body
                      .copyWith(color: AppColors.text.withOpacity(0.6)),
                  border: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.border)),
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

              // Link Field (Optional)
              Text('Link (optional)',
                  style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold, color: AppColors.text)),
              const SizedBox(height: AppSpacing.sectionSpacing),
              TextFormField(
                controller: _linkController,
                style: AppTextStyles.body.copyWith(color: AppColors.text),
                decoration: InputDecoration(
                  hintText: 'Enter relevant link',
                  hintStyle: AppTextStyles.body
                      .copyWith(color: AppColors.text.withOpacity(0.6)),
                  border: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.accent, width: 2),
                  ),
                ),
                keyboardType: TextInputType.url,
              ),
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
          onPressed: _isLoading ? null : _updatePost,
          icon: _isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.text),
                  ),
                )
              : const Icon(Icons.update),
          label: Text(_isLoading ? 'Updating...' : 'Update Post'),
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
