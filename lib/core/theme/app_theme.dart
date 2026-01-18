import 'package:flutter/material.dart';

class AppTheme {
  // Primary Colors - من MOUSSA_ACC system بالضبط
  // HSL(187, 85%, 43%) = #0BA5C2
  static const Color primaryCyan = Color(0xFF0BA5C2); // اللون الأساسي من MOUSSA_ACC
  static const Color primaryCyanDark = Color(0xFF0D8AA3); // HSL(187, 85%, 35%)
  static const Color primaryCyanLight = Color(0xFF1BB8D0); // أفتح قليلاً
  
  // Accent Colors
  static const Color accentCyan = Color(0xFFD4F4F9); // HSL(187, 75%, 92%) - لون فاتح جداً
  static const Color accentRed = Color(0xFFF23E3E); // HSL(0, 84.2%, 60.2%) - من MOUSSA_ACC
  
  // Background Colors - من MOUSSA_ACC
  static const Color backgroundColor = Color(0xFFFAFAFA); // HSL(0, 0%, 98%)
  static const Color cardBackground = Color(0xFFFFFFFF); // أبيض
  
  // Text Colors - من MOUSSA_ACC
  static const Color textPrimary = Color(0xFF293845); // HSL(210, 15%, 20%)
  static const Color textSecondary = Color(0xFF6B7A8A); // HSL(210, 15%, 45%)
  static const Color textLight = Colors.white;
  
  // Message Bubble Colors
  static const Color messageBubbleSent = Color(0xFF0BA5C2); // نفس اللون الأساسي من MOUSSA_ACC
  static const Color messageBubbleText = Color(0xFFFFFFFF);
  
  // Status Colors - من MOUSSA_ACC
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color errorRed = Color(0xFFF23E3E); // HSL(0, 84.2%, 60.2%)
  static const Color warningOrange = Color(0xFFFF9800);
  
  // Note Status Colors
  static const Color statusLocal = Color(0xFF6B7A8A); // محلي فقط - muted من MOUSSA_ACC
  static const Color statusSent = Color(0xFF4CAF50); // تم الإرسال
  
  // Border & Input - من MOUSSA_ACC
  static const Color borderColor = Color(0xFFDEE5EB); // HSL(210, 20%, 88%)
  static const Color inputBackground = Color(0xFFF2F5F7); // HSL(210, 20%, 95%)
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryCyan,
        primary: primaryCyan,
        secondary: accentCyan,
        background: backgroundColor,
        surface: cardBackground,
        error: accentRed,
      ),
      
      // AppBar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryCyan,
        foregroundColor: textLight,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textLight,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryCyan,
          foregroundColor: textLight,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      
      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryCyan,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          side: const BorderSide(color: primaryCyan, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      
      // FloatingActionButton Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryCyan,
        foregroundColor: textLight,
        elevation: 4,
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryCyan, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: errorRed, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      
      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryCyan,
        circularTrackColor: Colors.grey,
      ),
      
      // Icon Theme
      iconTheme: const IconThemeData(
        color: primaryCyan,
        size: 24,
      ),
      
      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textSecondary,
        ),
      ),
    );
  }
}
