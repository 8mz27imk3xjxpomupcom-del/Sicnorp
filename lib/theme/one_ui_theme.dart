import 'package:flutter/material.dart';

class OneUiColors {
  // Тёмная тема (OLED как на скриншотах One UI)
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkCard = Color(0xFF171719);
  static const Color darkPopup = Color(0xFF2B2B2E);
  static const Color darkDivider = Color(0xFF2A2A2D);
  static const Color darkNavPill = Color(0xEB262629);
  static const Color darkNavActive = Color(0xFF4C4C51);

  // Светлая тема One UI
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPopup = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE5E5EA);
  static const Color lightNavPill = Color(0xEEFFFFFF);
  static const Color lightNavActive = Color(0xFFE3E3E8);

  // Акценты звонков
  static const Color callGreen = Color(0xFF14B95E);
  static const Color outgoingBlue = Color(0xFF5BA2FA);
  static const Color incomingBlue = Color(0xFF69B7FF);
  static const Color missedOrangeRed = Color(0xFFE95E45);
  static const Color notificationDot = Color(0xFFFF6D2E);
  static const Color switchActive = Color(0xFF3E91FF);
}

class OneUiTheme {
  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: OneUiColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: OneUiColors.switchActive,
        secondary: OneUiColors.callGreen,
        surface: OneUiColors.darkCard,
        onSurface: Colors.white,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: OneUiColors.darkPopup,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: OneUiColors.darkPopup,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      dividerColor: OneUiColors.darkDivider,
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontSize: 32, fontWeight: FontWeight.w500, letterSpacing: -0.4),
        titleLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400),
        bodySmall: TextStyle(fontSize: 12.5, color: Color(0xFF9C9CA4)),
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: OneUiColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: OneUiColors.switchActive,
        secondary: OneUiColors.callGreen,
        surface: OneUiColors.lightCard,
        onSurface: Color(0xFF121214),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: OneUiColors.lightPopup,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: OneUiColors.lightPopup,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      dividerColor: OneUiColors.lightDivider,
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontSize: 32, fontWeight: FontWeight.w500, letterSpacing: -0.4, color: Color(0xFF121214)),
        titleLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.w600, color: Color(0xFF121214)),
        titleMedium: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w500, color: Color(0xFF121214)),
        bodyMedium: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w400, color: Color(0xFF1C1C1E)),
        bodySmall: TextStyle(fontSize: 12.5, color: Color(0xFF6C6C75)),
      ),
    );
  }
}