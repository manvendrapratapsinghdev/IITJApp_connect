import 'package:flutter/material.dart';
import '../constants/theme.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
        title: Text(
          'Terms and Conditions',
          style: AppTextStyles.heading,
        ),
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
              'AIGyanConnect Terms and Conditions',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 24),

            // Agreement to Terms
            _buildSection(
              'Agreement to Terms',
              'By downloading, installing, or using AIGyanConnect ("the App"), you agree to be bound by these Terms and Conditions ("Terms"). This app is developed by Tacrotech(Student). If you do not agree to these Terms, please do not use the App.',
            ),

            // Acceptance and Eligibility
            _buildSection(
              'Acceptance and Eligibility',
              'These Terms constitute a legal agreement between you and the AIGyanConnect developers. By using the App, you represent that:',
              children: [
                _buildBulletPoint(
                    'Age Requirement', 'You are at least 18 years of age'),
                _buildBulletPoint('Professional Connection',
                    'You are a working professional enrolled in a course in Artificial Intelligence'),
                _buildBulletPoint('Legal Capacity',
                    'You have the legal capacity to enter into this agreement'),
                _buildBulletPoint('Accurate Information',
                    'All information you provide is accurate and truthful'),
              ],
            ),

            // Description of Service
            _buildSection(
              'Description of Service',
              'AIGyanConnect is a networking and communication platform developed by Tacrotech(Student). The motive of the app is to share knowledge between working professionals doing courses in Artificial Intelligence. The app is designed for:',
              children: [
                _buildBulletPoint('Professional Networking',
                    'Connecting working professionals enrolled in AI courses'),
                _buildBulletPoint('Knowledge Sharing',
                    'Sharing academic content, notes, and resources relevant to AI courses'),
                _buildBulletPoint('Communication',
                    'Facilitating communication within the professional AI community'),
                _buildBulletPoint('Career Development',
                    'Supporting professional growth and collaboration'),
              ],
            ),

            // User Account and Registration
            _buildSection(
              'User Account and Registration',
              'To use the App, you must create an account. You agree to:',
              children: [
                _buildBulletPoint('Accurate Information',
                    'Provide accurate, current, and complete information during registration'),
                _buildBulletPoint('Account Security',
                    'Keep your login credentials secure and not share them with others'),
                _buildBulletPoint('Account Responsibility',
                    'Take responsibility for all activities under your account'),
                _buildBulletPoint('Update Information',
                    'Keep your profile information current and accurate'),
                _buildBulletPoint(
                    'Single Account', 'Maintain only one account per person'),
              ],
            ),

            // Acceptable Use Policy
            _buildSection(
              'Acceptable Use Policy',
              'You agree to use the App only for lawful purposes and in accordance with these Terms. You will NOT:',
              children: [
                _buildProhibitedAction(
                    'Harassment', 'Harass, abuse, or harm other users'),
                _buildProhibitedAction('Inappropriate Content',
                    'Post offensive, inappropriate, or illegal content'),
                _buildProhibitedAction(
                    'Spam', 'Send spam or unsolicited communications'),
                _buildProhibitedAction('Impersonation',
                    'Impersonate others or provide false information'),
                _buildProhibitedAction('Unauthorized Access',
                    'Attempt to gain unauthorized access to the App or other users\' accounts'),
                _buildProhibitedAction('Commercial Use',
                    'Use the App for unauthorized commercial purposes'),
                _buildProhibitedAction('Intellectual Property',
                    'Violate intellectual property rights'),
                _buildProhibitedAction('System Interference',
                    'Interfere with or disrupt the App\'s functionality'),
              ],
            ),

            // Content and Intellectual Property
            _buildSection(
              'Content and Intellectual Property',
              'Your content and our rights regarding intellectual property:',
              children: [
                _buildSubSection('Your Content',
                    'You retain ownership of content you create and share. By posting content, you grant us a non-exclusive license to host, display, and distribute your content within the App.'),
                _buildSubSection('Our Content',
                    'The App, its features, and original content are owned by us and protected by copyright and other intellectual property laws.'),
                _buildSubSection('Respect Others\' Rights',
                    'You must respect the intellectual property rights of others and only share content you have the right to share.'),
              ],
            ),

            // Privacy and Data
            _buildSection(
              'Privacy and Data Protection',
              'Your privacy is important to us. User data is private and is not sold or used for personalized advertising. We only collect information necessary for account verification (such as phone number), and this is explained to users at the time of collection. Please review our Privacy Policy to understand how we collect, use, and protect your information. By using the App, you consent to the practices described in our Privacy Policy.',
            ),

            // Course Data Policy
            _buildSection(
              'Course Data Policy',
              'Course data is strictly the private property of the institute offering the course. Only enrolled users are authorized to access such data. Sharing course data outside the organization is strictly prohibited.',
            ),

            // Community Guidelines
            _buildSection(
              'Community Guidelines',
              'To maintain a positive and professional environment:',
              children: [
                _buildBulletPoint('Respectful Interaction',
                    'Treat all users with respect and courtesy'),
                _buildBulletPoint('Integrity',
                    'Maintain honesty and integrity in all interactions'),
                _buildBulletPoint('Constructive Communication',
                    'Engage in constructive and meaningful discussions'),
                _buildBulletPoint('Professional Conduct',
                    'Maintain professional standards in all interactions'),
                _buildBulletPoint('Report Issues',
                    'Report inappropriate behavior or content'),
              ],
            ),

            // Account Termination
            _buildSection(
              'Account Termination',
              'We reserve the right to terminate or suspend accounts that violate these Terms. You may also delete your account at any time through the App settings.',
              children: [
                _buildSubSection('Violation of Terms',
                    'Accounts may be terminated for violation of these Terms, community guidelines, or applicable laws.'),
                _buildSubSection('Data Retention',
                    'Upon account termination, your personal data will be deleted according to our Privacy Policy, though some content may remain if required by law.'),
              ],
            ),

            // Disclaimers
            _buildSection(
              'Disclaimers',
              'Important disclaimers about the App:',
              children: [
                _buildBulletPoint('No Warranty',
                    'The App is provided "as is" without warranties of any kind'),
                _buildBulletPoint('Academic Tool',
                    'The App is a professional networking tool and does not guarantee academic or professional outcomes'),
                _buildBulletPoint('Third-Party Content',
                    'We are not responsible for content posted by users'),
                _buildBulletPoint('Service Availability',
                    'We do not guarantee uninterrupted availability of the App'),
              ],
            ),

            // Limitation of Liability
            _buildSection(
              'Limitation of Liability',
              'To the fullest extent permitted by law, we shall not be liable for any indirect, incidental, special, consequential, or punitive damages arising from your use of the App.',
            ),

            // Changes to These Terms
            _buildSection(
              'Changes to These Terms',
              'We may update these Terms periodically. Significant changes will be communicated through the App. Your continued use after changes constitutes acceptance of the new Terms.',
            ),

            // Governing Law
            _buildSection(
              'Governing Law',
              'These Terms are governed by the laws of India. Any disputes will be resolved in the courts of Rajasthan, India.',
            ),

            // Contact Information
            _buildSection(
              'Contact Information',
              'If you have questions about these Terms, please contact us:',
              children: [
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.accent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AIGyanConnect Support',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Email: tacrotech@gmail.com',
                        style: TextStyle(color: AppColors.text),
                      ),
                      Text(
                        'Developed by: Tacrotech(Student)',
                        style: TextStyle(color: AppColors.text),
                      ),
                      Text(
                        'Location: Lucknow, India',
                        style: TextStyle(color: AppColors.text),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Acknowledgment
            _buildSection(
              'Acknowledgment',
              'By using AIGyanConnect, you acknowledge that you have read, understood, and agree to be bound by these Terms and Conditions.',
            ),

            const SizedBox(height: 24),
            Text(
              'Last updated: 9/9/2025',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.text,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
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

  Widget _buildProhibitedAction(String title, String description) {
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
              color: AppColors.error,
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
