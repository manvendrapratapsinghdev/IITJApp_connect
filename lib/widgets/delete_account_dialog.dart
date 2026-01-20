import 'package:flutter/material.dart';
import 'package:student/utils/navigation.dart';
import '../constants/theme.dart';
import '../screens/login_screen.dart';
import '../services/user_service.dart';

class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({Key? key}) : super(key: key);

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final TextEditingController _deleteController = TextEditingController();
  final UserService _userService = UserService.instance;
  bool _isDeleteEnabled = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _deleteController.addListener(_validateDeleteText);
  }

  void _validateDeleteText() {
    setState(() {
      _isDeleteEnabled = _deleteController.text.trim() == 'DELETE';
    });
  }

  Future<void> _handleDeleteAccount() async {
    if (!_isDeleteEnabled) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final _ = await _userService.deleteAccount();

      if (mounted) {
        // Clear all navigation stack and go to login
        NavigationUtil.clearStackAndPush(context, LoginScreen());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete account. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _deleteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 28),
          SizedBox(width: 8),
          Text('Delete Account'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Warning: This action cannot be undone!',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Deleting your account will:\n'
            '• Permanently remove all your data\n'
            '• Delete all your posts and comments\n'
            '• Remove your profile information\n'
            '• Cancel all your subscriptions\n'
            '• Log you out from all devices',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 24),
          const Text(
            'Type DELETE to confirm:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _deleteController,
            decoration: const InputDecoration(
              hintText: 'Type DELETE in capitals',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            style: const TextStyle(letterSpacing: 1.5),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed:
              _isDeleteEnabled && !_isLoading ? _handleDeleteAccount : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.text,
          ),
          child: _isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.text),
                  ),
                )
              : const Text('DELETE ACCOUNT'),
        ),
      ],
    );
  }
}
