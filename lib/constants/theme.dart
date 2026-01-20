import 'package:flutter/material.dart';

class AppColors {
  // Static color variables that change with theme
  static Color background = lightAppBackground;
  static Color header = lightAppHeader;
  static Color text = lightText;
  static Color description = lightDescription;
  static Color card = lightCard;
  static Color announcementCard = lightAnnouncementCard;
  static Color accent = lightAccent;
  static Color border = lightDescription;

  // Method to switch colors dynamically
  static void updateColors(Brightness brightness) {
    if (brightness == Brightness.dark) {
      background = const Color.fromARGB(255, 1, 2, 31);
      header = const Color.fromARGB(255, 0, 0, 0);
      text = darkText;
      description = darkDescription;
      card = const Color.fromARGB(255, 29, 25, 41);
      announcementCard = const Color.fromARGB(255, 0, 0, 0);
      accent = darkAccent;
      border = darkDescription;
    } else {
      background = lightAppBackground;
      header = lightAppHeader;
      text = lightText;
      description = lightDescription;
      card = lightCard;
      announcementCard = lightAnnouncementCard;
      accent = lightAccent;
      border = lightDescription;
    }
  }

  // Light Theme Colors
  static const Color lightAppBackground = Color.fromARGB(255, 194, 223, 247);
  static const Color lightAppHeader =
      Color.fromARGB(255, 108, 187, 252); // very light gray

// static const Color lightAppBackground = Color.fromARGB(255, 194, 223, 247);
  static const Color lightText =
      Color.fromARGB(255, 7, 12, 22); // dark navy (better than black)
  static const Color lightDescription =
      Color.fromARGB(255, 13, 22, 41); // soft gray-blue

  // static const Color lightText = Colors.black;
  // static const Color lightDescription =
  //     Colors.black54; // subtle gray for subtext
  static const Color lightCard = Color(0xFFF5F5F5); // light gray card
  static const Color lightAnnouncementCard = Color(0xFFFFF3E0);
  static const Color lightAccent =
      Color.fromARGB(255, 255, 0, 0); // orange highlight

  // Dark Theme Colors
  static const Color darkAppBackground = Colors.black;
  static const Color darkAppHeader = Colors.black;
  static const Color darkText = Colors.white;
  static const Color darkDescription = Colors.white70; // soft gray subtext
  static const Color darkCard =
      Color.fromARGB(255, 29, 28, 28); // dark gray card
  static const Color darkAnnouncementCard =
      Color.fromARGB(255, 57, 37, 12); // warm dark variant
  static const Color darkAccent =
      Color.fromARGB(255, 255, 102, 0); // orange highlight

  // Utility colors
  static const Color success = Colors.green;
  static const Color error = Colors.red;
  static const Color transparent = Color.fromARGB(0, 0, 0, 0);
  static const Color linkColor =
      Color.fromARGB(255, 1, 38, 249); // default link color

  // Priority Colors for Schedule Cards (same for both themes)
  static const Color priorityGreen = Color(0xFF16A34A); // > 10 days
  static const Color priorityYellow =
      Color.fromARGB(255, 254, 165, 1); // 6-10 days
  static const Color priorityOrange =
      Color.fromARGB(255, 237, 110, 31); // 2-5 days
  static const Color priorityRed = Color(0xFFEF4444); // < 2 days
}

class AppTextStyles {
  static TextStyle get heading => const TextStyle(
        fontFamily: AppFontFamilies.robotoBold,
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ).copyWith(color: AppColors.text);

  static TextStyle get subheading => const TextStyle(
        fontFamily: AppFontFamilies.robotoBold,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ).copyWith(color: AppColors.text);

  static TextStyle get body => const TextStyle(
        fontFamily: AppFontFamilies.robotoMedium,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ).copyWith(color: AppColors.description);

  static TextStyle get noText => const TextStyle(
        fontFamily: AppFontFamilies.robotoMedium,
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ).copyWith(color: AppColors.description);

  static TextStyle get button => const TextStyle(
        fontFamily: AppFontFamilies.robotoMedium,
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ).copyWith(color: AppColors.text);

  static TextStyle get bodySmall => const TextStyle(
        fontFamily: AppFontFamilies.robotoRegular,
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ).copyWith(color: AppColors.description);

  static TextStyle get caption => const TextStyle(
        fontFamily: AppFontFamilies.robotoRegular,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ).copyWith(color: AppColors.accent);

  static TextStyle get link => const TextStyle(
      fontFamily: AppFontFamilies.robotoItalic,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      decoration: TextDecoration.underline,
      color: AppColors.linkColor);
}

/// Font family names for easy usage throughout the app
class AppFontFamilies {
  static const String robotoRegular = 'Roboto-Regular';
  static const String robotoMedium = 'Roboto-Medium';
  static const String robotoBold = 'Roboto-Bold';
  static const String robotoItalic = 'Roboto-Italic';
}
