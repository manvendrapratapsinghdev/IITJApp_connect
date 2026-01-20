import 'package:flutter/material.dart';
import '../constants/theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Privacy Policy',
          style: AppTextStyles.heading,
        ),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.text),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'AIGyanConnect Privacy Policy',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last updated: 9/9/2025',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.text,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 24),

            // Introduction
            _buildSection(
              'Introduction',
              'This Privacy Policy describes how AIGyanConnect ("we", "our", or "us") collects, uses, and protects your personal information when you use our mobile application. This app is developed by Tacrotech(Student). We are committed to protecting your privacy and ensuring the security of your personal data.',
            ),

            // Information We Collect
            _buildSection(
              'Information We Collect',
              'We collect only the minimum information necessary to provide and improve our services. User data is private, not sold, and not used for personalized advertising. Phone numbers and similar information are collected only for account verification and user-led features, and their use is explained at the time of collection.',
              children: [
                _buildSubSection(
                  '1. Account Information',
                  '• Email address (for authentication and communication)\n'
                      '• Full name (for profile identification)\n'
                      '• Google ID (when using Google Sign-In)\n'
                      '• Username (for app identification)',
                ),
                _buildSubSection(
                  '2. Contact Information',
                  '• Mobile phone number (for user-to-user communication and verification)\n'
                      '• WhatsApp number (for user-to-user communication)',
                ),
                _buildSubSection(
                  '3. Professional Information',
                  '• Company/Organization name\n'
                      '• Areas of expertise and interests\n'
                      '• Work experience details\n'
                      '• LinkedIn profile URL\n'
                      '• GitHub profile URL\n'
                      '• Professional bio',
                ),
                _buildSubSection(
                  '4. Device Information',
                  '• Device token (for push notifications only)\n'
                      '• App usage data and preferences',
                ),
                _buildSubSection(
                  '5. User-Generated Content',
                  '• Posts and comments you create\n'
                      '• Notes and academic content you share\n'
                      '• Profile information and photos',
                ),
              ],
            ),

            // How We Use Your Information
            _buildSection(
              'How We Use Your Information',
              'We use your personal information exclusively for the following purposes:',
              children: [
                _buildBulletPoint('Account Management',
                    'Creating and managing your user account, authentication, and profile'),
                _buildBulletPoint('Communication',
                    'Enabling communication between AIGyanConnect users and their professional colleagues'),
                _buildBulletPoint('Push Notifications',
                    'Sending relevant notifications about app activities (using device tokens only)'),
                _buildBulletPoint('Academic Collaboration',
                    'Facilitating academic discussions, note sharing, and professional networking'),
                _buildBulletPoint('App Functionality',
                    'Providing core features like user profiles, content sharing, and networking'),
                _buildBulletPoint('Security',
                    'Protecting against unauthorized access and ensuring app security'),
              ],
            ),

            // What We DON'T Do With Your Information
            _buildSection(
              'What We DON\'T Do With Your Information',
              'We want to be clear about what we do NOT do with your data:',
              children: [
                _buildBulletPoint('No Selling',
                    'We never sell, rent, or trade your personal information to third parties'),
                _buildBulletPoint('No Personalized Ads',
                    'We do not use your data for personalized advertising or marketing'),
                _buildBulletPoint('No Tracking',
                    'We don\'t track your activities outside of our app'),
                _buildBulletPoint('No Unnecessary Access',
                    'We only access the minimum information required for app functionality'),
              ],
            ),

            // Data Storage and Security
            _buildSection(
              'Data Storage and Security',
              'We implement appropriate security measures to protect your personal information:',
              children: [
                _buildBulletPoint('Secure Storage',
                    'Your data is stored on secure servers with industry-standard encryption'),
                _buildBulletPoint('Access Control',
                    'Only authorized personnel have access to user data, and only when necessary'),
                _buildBulletPoint('Firebase Security',
                    'We use Google Firebase services, which comply with industry security standards'),
                _buildBulletPoint('Regular Updates',
                    'We regularly update our security measures and software'),
              ],
            ),

            // Data Sharing
            _buildSection(
              'Data Sharing',
              'We share your information only in the following limited circumstances:',
              children: [
                _buildBulletPoint('Within the App',
                    'Profile information you choose to make visible to other users'),
                _buildBulletPoint('Service Providers',
                    'With trusted service providers (like Firebase) who help us operate the app'),
                _buildBulletPoint('Legal Requirements',
                    'When required by law or to protect our legal rights'),
                _buildBulletPoint('Safety',
                    'To protect the safety and security of our users'),
              ],
            ),

            // Your Rights
            _buildSection(
              'Your Privacy Rights',
              'You have the following rights regarding your personal data:',
              children: [
                _buildBulletPoint('Access',
                    'Request a copy of the personal data we hold about you'),
                _buildBulletPoint('Correction',
                    'Request correction of inaccurate or incomplete data'),
                _buildBulletPoint('Deletion',
                    'Request deletion of your account and associated data'),
                _buildBulletPoint('Portability',
                    'Request a copy of your data in a machine-readable format'),
                _buildBulletPoint('Withdrawal',
                    'Withdraw consent for data processing at any time'),
              ],
            ),

            // Data Retention
            _buildSection(
              'Data Retention',
              'We retain your personal information only as long as necessary:',
              children: [
                _buildBulletPoint('Active Accounts',
                    'While your account remains active and you continue using the app'),
                _buildBulletPoint('Account Deletion',
                    'When you delete your account, we remove your personal data within 30 days'),
                _buildBulletPoint('Legal Requirements',
                    'Some data may be retained longer if required by law'),
              ],
            ),

            // Third-Party Services
            _buildSection(
              'Third-Party Services',
              'Our app uses the following third-party services:',
              children: [
                _buildBulletPoint('Google Firebase',
                    'For authentication, database, and push notifications'),
                _buildBulletPoint(
                    'Google Sign-In', 'For simplified user authentication'),
              ],
            ),

            // Children's Privacy
            _buildSection(
              'Children\'s Privacy',
              'Our app is designed for working professionals. We do not knowingly collect personal information from children under 13. If we become aware that we have collected personal information from a child under 13, we will take steps to delete such information.',
            ),

            // Changes to This Policy
            _buildSection(
              'Changes to This Privacy Policy',
              'We may update this Privacy Policy from time to time. We will notify users of any material changes by posting the new Privacy Policy in the app and updating the "Last updated" date. Your continued use of the app after any changes indicates your acceptance of the updated policy.',
            ),

            // Contact Information
            _buildSection(
              'Contact Information',
              'If you have any questions about this Privacy Policy or our data practices, '
                  'please contact us at:\n\n'
                  'Email: tacrotech@gmail.com\n'
                  'Developed by: Tacrotech(Student)\n'
                  'Location: Lucknow, India',
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content, {List<Widget>? children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.text,
            height: 1.5,
          ),
        ),
        if (children != null) ...children,
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSubSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.text,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPoint(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6, right: 8),
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.text,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.text,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  TextSpan(text: description),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
