import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors (Premium Navy & Amber/Gold)
  static const Color primary = Color(0xFF0B192C);      // Deep Midnight Navy
  static const Color primaryDark = Color(0xFF050C16);  // Ultra Dark Navy for backgrounds
  static const Color secondary = Color(0xFF1E293B);    // Slate Dark (for card backgrounds)
  static const Color accent = Color(0xFFF59E0B);       // Golden Amber for primary actions & highlights
  static const Color accentDark = Color(0xFFD97706);   // Darker Amber for active states
  
  // Backgrounds & Surface Colors
  static const Color background = Color(0xFF0F172A);   // Rich dark slate background
  static const Color surface = Color(0xFF1E293B);      // Slate surface for lists & panels
  static const Color surfaceLight = Color(0xFF334155); // Lighter slate for input & borders
  
  // Typography Colors
  static const Color textPrimary = Color(0xFFF8FAFC);  // Crisp white for main headings
  static const Color textSecondary = Color(0xFF94A3B8); // Slate gray for captions & labels
  static const Color textMuted = Color(0xFF64748B);     // Dark gray for placeholders & inactive elements
  
  // Status Colors (Soft and vibrant)
  static const Color success = Color(0xFF10B981);      // Emerald for completed/paid
  static const Color successBg = Color(0x1510B981);    // Soft translucent background
  static const Color warning = Color(0xFFF59E0B);      // Amber for pending
  static const Color warningBg = Color(0x15F59E0B);    // Soft translucent background
  static const Color error = Color(0xFFEF4444);        // Crimson Red for cancelled/failed
  static const Color errorBg = Color(0x15EF4444);      // Soft translucent background
  static const Color info = Color(0xFF3B82F6);         // Bright Blue for active rentals
  static const Color infoBg = Color(0x153B82F6);       // Soft translucent background
  
  // Gradients
  static const Gradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF1E293B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient accentGradient = LinearGradient(
    colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient darkGradient = LinearGradient(
    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const Gradient glassGradient = LinearGradient(
    colors: [Color(0x22FFFFFF), Color(0x05FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows & Borders
  static List<BoxShadow> premiumShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.3),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.15),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static Border premiumBorder = Border.all(
    color: const Color(0x1EFFFFFF),
    width: 1,
  );
}
