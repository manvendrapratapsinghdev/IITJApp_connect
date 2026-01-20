import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../services/subject_service.dart';

class CreateNoteScreen extends StatefulWidget {
  final int subjectId;

  const CreateNoteScreen({super.key, required this.subjectId});

  @override
  State<CreateNoteScreen> createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final SubjectService _subjectService = SubjectService();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _createNote() async {
    print('Create note button pressed'); // Debug print

    if (!_formKey.currentState!.validate()) {
      print('Form validation failed'); // Debug print
      return;
    }

    print('Form validation passed, creating note...'); // Debug print

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _subjectService.addNote(
        widget.subjectId,
        _titleController.text.trim(),
        _linkController.text.trim(),
      );

      print('Note created successfully: $result'); // Debug print

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
        // Navigate back to refresh the notes
        Navigator.pop(context, true); // Pass true to indicate note was created
      }
    } catch (error) {
      print('Error creating note: $error'); // Debug print

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Enhanced error handling with more details
        String errorMessage = 'Error creating note';
        if (error.toString().contains('Exception:')) {
          errorMessage = error.toString().replaceFirst('Exception: ', '');
        } else {
          errorMessage = 'Error creating note: $error';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _createNote,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        title: Text(
          'Create Note',
          style: AppTextStyles.heading,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(AppSpacing.cardToScreenPadding),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Title *', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: AppSpacing.sectionSpacing),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Enter note title',
                    border: OutlineInputBorder(),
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
                SizedBox(height: AppSpacing.textFieldSpacing),
                Text('Link *', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: AppSpacing.sectionSpacing),
                TextFormField(
                  controller: _linkController,
                  decoration: InputDecoration(
                    hintText: 'Enter link URL',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Link is required';
                    }
                    // Basic URL validation
                    if (!value.trim().startsWith('http://') &&
                        !value.trim().startsWith('https://')) {
                      return 'Please enter a valid URL starting with http:// or https://';
                    }
                    return null;
                  },
                ),
                // Add bottom padding for keyboard space
                SizedBox(
                    height: MediaQuery.of(context).viewInsets.bottom + 100),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(AppSpacing.formElementSpacing,
            AppSpacing.textFieldSpacing, AppSpacing.formElementSpacing, 32.0),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _createNote,
            icon: _isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.text)),
                  )
                : Icon(Icons.add),
            label: Text(_isLoading ? 'Adding...' : 'Add Note'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size.fromHeight(AppSpacing.buttonHeight),
              backgroundColor: AppColors.card,
              foregroundColor: AppColors.accent,
              elevation: 2,
              shadowColor: AppColors.accent.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.accent, width: 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
