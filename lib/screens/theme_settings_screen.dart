import 'package:flutter/material.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../constants/theme_provider.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  final ThemeProvider _themeProvider = ThemeProvider.instance;
  String _selectedTheme = 'light';

  @override
  void initState() {
    super.initState();
    _selectedTheme = _themeProvider.themeMode;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Theme', style: AppTextStyles.heading),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.cardToScreenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Theme Options Section
            _buildSectionHeader('Choose Theme'),
            _buildThemeCard([
              _buildThemeOption(
                'auto',
                'Auto',
                'Follow system theme',
                Icons.brightness_auto,
              ),
              _buildDivider(),
              _buildThemeOption(
                'light',
                'Light',
                'Light theme always',
                Icons.brightness_7,
              ),
              _buildDivider(),
              _buildThemeOption(
                'dark',
                'Dark',
                'Dark theme always',
                Icons.brightness_2,
              ),
            ]),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: AppTextStyles.subheading.copyWith(
          fontSize: 18,
          color: AppColors.text,
        ),
      ),
    );
  }

  Widget _buildThemeCard(List<Widget> children) {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      shadowColor: AppColors.text.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildThemeOption(
    String value,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isSelected = _selectedTheme == value;

    return ListTile(
      leading: Icon(
        icon,
        color: AppColors.accent,
      ),
      title: Text(
        title,
        style: AppTextStyles.body.copyWith(
          fontWeight: FontWeight.w500,
          color: AppColors.text,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.description,
        ),
      ),
      trailing: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: 2,
          ),
          color: isSelected ? AppColors.accent : Colors.transparent,
        ),
        child: isSelected
            ? const Icon(
                Icons.check,
                size: 16,
                color: Colors.white,
              )
            : null,
      ),
      onTap: () => _selectTheme(value),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      color: AppColors.border.withOpacity(0.3),
      indent: 16,
      endIndent: 16,
    );
  }

  Future<void> _selectTheme(String theme) async {
    if (_selectedTheme != theme) {
      setState(() {
        _selectedTheme = theme;
      });
      _themeProvider.setThemeMode(theme);
    }
  }
}
