import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class OtherUserProfileScreen extends StatelessWidget {
  final Map<String, dynamic> user;
  const OtherUserProfileScreen({Key? key, required this.user})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Profile', style: AppTextStyles.heading),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.cardToScreenPadding),
        child: Card(
          color: AppColors.card,
          elevation: AppSpacing.cardElevation,
          shadowColor: AppColors.text.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
            side: BorderSide(
              color: AppColors.border,
              width: 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.cardInternalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Name & Profile Photo
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accent,
                          width: 1,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 48,
                        backgroundImage: user['profilePic'] != null
                            ? NetworkImage(user['profilePic'])
                            : null,
                        backgroundColor: AppColors.background,
                        child: user['profilePic'] == null
                            ? Icon(
                                Icons.person,
                                size: 48,
                                color: AppColors.text,
                              )
                            : null,
                      ),
                    ),
                    SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user['name'] ?? 'Unknown User',
                            style: AppTextStyles.subheading.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 24,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            user['role'] ?? 'User',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.accent,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                Divider(color: AppColors.border),
                SizedBox(height: 16),

                // 2. Company Name
                if (user['company'] != null &&
                    user['company'].toString().isNotEmpty)
                  _buildInfoSection(
                    context,
                    'Company',
                    user['company'].toString(),
                    Icons.business,
                  ),
                if (user['company'] != null &&
                    user['company'].toString().isNotEmpty)
                  SizedBox(height: 16),

                // 3. Years of Experience
                if (user['experience'] != null &&
                    user['experience'].toString().isNotEmpty)
                  _buildInfoSection(
                    context,
                    'Years of Experience',
                    user['experience'].toString(),
                    Icons.work_history,
                  ),
                if (user['experience'] != null &&
                    user['experience'].toString().isNotEmpty)
                  SizedBox(height: 16),

                // 4. WhatsApp Number (with deep link)
                if (user['whatsapp'] != null &&
                    user['whatsapp'].toString().isNotEmpty)
                  _buildClickableInfoSection(
                    context,
                    'WhatsApp',
                    user['whatsapp'].toString(),
                    Icons.message,
                    AppColors.success,
                    () => _launchWhatsApp(user['whatsapp'].toString()),
                  ),
                if (user['whatsapp'] != null &&
                    user['whatsapp'].toString().isNotEmpty)
                  SizedBox(height: 16),

                // Phone Number (with deep link)
                if (user['phone'] != null &&
                    user['phone'].toString().isNotEmpty)
                  _buildClickableInfoSection(
                    context,
                    'Phone',
                    user['phone'].toString(),
                    Icons.phone,
                    AppColors.linkColor,
                    () => _makePhoneCall(user['phone'].toString()),
                  ),
                if (user['phone'] != null &&
                    user['phone'].toString().isNotEmpty)
                  SizedBox(height: 16),

                // Alternative: Mobile field if phone is not available
                if ((user['phone'] == null ||
                        user['phone'].toString().isEmpty) &&
                    user['mobile'] != null &&
                    user['mobile'].toString().isNotEmpty)
                  _buildClickableInfoSection(
                    context,
                    'Mobile',
                    user['mobile'].toString(),
                    Icons.phone,
                    AppColors.text,
                    () => _makePhoneCall(user['mobile'].toString()),
                  ),
                if ((user['phone'] == null ||
                        user['phone'].toString().isEmpty) &&
                    user['mobile'] != null &&
                    user['mobile'].toString().isNotEmpty)
                  SizedBox(height: 16),

                // 5. Expertise
                if (user['expertise'] != null &&
                    user['expertise'].toString().isNotEmpty)
                  _buildExpertiseSection(context, user['expertise'].toString()),
                if (user['expertise'] != null &&
                    user['expertise'].toString().isNotEmpty)
                  SizedBox(height: 16),

                // 6. LinkedIn Profile (with deep link)
                if (user['linkedin'] != null &&
                    user['linkedin'].toString().isNotEmpty)
                  _buildClickableInfoSection(
                    context,
                    'LinkedIn',
                    user['linkedin'].toString(),
                    Icons.link,
                    AppColors.text,
                    () => _launchLinkedIn(user['linkedin'].toString()),
                  ),
                if (user['linkedin'] != null &&
                    user['linkedin'].toString().isNotEmpty)
                  const SizedBox(height: 16),

                // 7. GitHub Profile (with deep link)
                if (user['github_url'] != null &&
                    user['github_url'].toString().isNotEmpty)
                  _buildClickableInfoSection(
                    context,
                    'GitHub',
                    user['github_url'].toString(),
                    Icons.code,
                    AppColors.text,
                    () => _launchGitHub(user['github_url'].toString()),
                  ),
                if (user['github_url'] != null &&
                    user['github_url'].toString().isNotEmpty)
                  const SizedBox(height: 16),

                // Additional fields
                if (user['bio'] != null && user['bio'].toString().isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About',
                        style: AppTextStyles.subheading.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          user['bio'].toString(),
                          style: AppTextStyles.body.copyWith(
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.accent,
            size: 24,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method for clickable info sections (WhatsApp, Phone, LinkedIn)
  Widget _buildClickableInfoSection(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    value,
                    style: AppTextStyles.body.copyWith(
                      color: iconColor,
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.open_in_new,
              color: iconColor.withOpacity(0.7),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // Helper method for expertise section with tags
  Widget _buildExpertiseSection(BuildContext context, String expertise) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.star,
                color: AppColors.accent,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Expertise',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: expertise
                .split(',')
                .map((exp) => Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        exp.trim(),
                        style: AppTextStyles.body.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // Deep linking methods
  String _cleanWhatsAppNumber(String phoneNumber) {
    // Remove any non-digit characters
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');

    // Ensure number starts with country code
    if (!cleanNumber.startsWith('91') && cleanNumber.length == 10) {
      cleanNumber = '91$cleanNumber';
    }

    // print('Original number: $phoneNumber');
    // print('Cleaned number: $cleanNumber');
    return cleanNumber;
  }

  Future<void> _launchWhatsApp(String phoneNumber) async {
    String cleanNumber = _cleanWhatsAppNumber(phoneNumber);
    // print('Attempting to launch WhatsApp for number: $cleanNumber');

    // First try WhatsApp deep link with universal link
    final whatsappUri = Uri.parse('whatsapp://wa.me/$cleanNumber');
    // print('Trying deep link: $whatsappUri');

    try {
      final canLaunch = await canLaunchUrl(whatsappUri);
      // print('Can launch WhatsApp deep link: $canLaunch');

      if (canLaunch) {
        final launched = await launchUrl(
          whatsappUri,
          mode: LaunchMode.externalApplication,
        );
        // print('Deep link launch result: $launched');
        if (launched) return;
      }
    } catch (e) {
      // print('WhatsApp deep link failed: $e');
    }

    // Try direct message deep link as fallback
    final directUri = Uri.parse('whatsapp://send?phone=$cleanNumber');
    // print('Trying direct URI: $directUri');

    try {
      final canLaunch = await canLaunchUrl(directUri);
      // print('Can launch direct URI: $canLaunch');

      if (canLaunch) {
        final launched = await launchUrl(
          directUri,
          mode: LaunchMode.externalApplication,
        );
        // print('Direct URI launch result: $launched');
        if (launched) return;
      }
    } catch (e) {
      // print('Direct WhatsApp launch failed: $e');
    }

    // Final fallback to web
    final webUri =
        Uri.parse('https://api.whatsapp.com/send?phone=$cleanNumber');
    // print('Trying web URL: $webUri');

    try {
      final canLaunch = await canLaunchUrl(webUri);
      // print('Can launch web URL: $canLaunch');

      if (canLaunch) {
        final launched = await launchUrl(
          webUri,
          mode: LaunchMode.externalApplication,
        );
        // print('Web launch result: $launched');
        if (launched) return;
      }
    } catch (e) {
      // print('WhatsApp web launch failed: $e');
    }

    print('All WhatsApp launch attempts failed for number: $cleanNumber');
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final url = 'tel:$phoneNumber';

    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        print('Cannot make phone call to: $phoneNumber');
      }
    } catch (e) {
      print('Error making phone call: $e');
    }
  }

  Future<void> _launchLinkedIn(String linkedinUrl) async {
    String url = linkedinUrl;

    // Ensure URL has proper protocol
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    // Validate URL format
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAbsolutePath) {
      print('Invalid LinkedIn URL: $linkedinUrl');
      return;
    }

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        print('Cannot launch LinkedIn URL: $url');
      }
    } catch (e) {
      print('Error launching LinkedIn: $e');
    }
  }

  Future<void> _launchGitHub(String githubUrl) async {
    String url = githubUrl;

    // Ensure URL has proper protocol
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    // Validate URL format
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAbsolutePath) {
      print('Invalid GitHub URL: $githubUrl');
      return;
    }

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        print('Cannot launch GitHub URL: $url');
      }
    } catch (e) {
      print('Error launching GitHub: $e');
    }
  }
}
