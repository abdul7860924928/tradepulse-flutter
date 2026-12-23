import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand emerald spectrum
  static const Color forestDark = Color(0xFF064E3B);
  static const Color emeraldDeep = Color(0xFF047857);
  static const Color emeraldPrimary = Color(0xFF059669);
  static const Color emeraldBright = Color(0xFF10B981);
  static const Color mintAccent = Color(0xFF34D399);
  static const Color mintSoft = Color(0xFFD1FAE5);
  static const Color mintTint = Color(0xFFECFDF5);

  // Neutral surfaces (cool sage tint so crisp white cards pop)
  static const Color background = Color(0xFFF3F7F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF8FBFA);
  static const Color border = Color(0xFFDCE7E2);
  static const Color borderStrong = Color(0xFFC2D4CC);

  // Typography
  static const Color textPrimary = Color(0xFF0F1F1A);
  static const Color textSecondary = Color(0xFF4F675E);
  static const Color textMuted = Color(0xFF7D928A);

  // Semantic market movement
  static const Color gain = Color(0xFF059669);
  static const Color gainDark = Color(0xFF047857);
  static const Color gainSurface = Color(0xFFDCFCE7);
  static const Color gainFlash = Color(0xFFBBF7D0);

  static const Color loss = Color(0xFFDC2626);
  static const Color lossDark = Color(0xFFB91C1C);
  static const Color lossSurface = Color(0xFFFEE2E2);
  static const Color lossFlash = Color(0xFFFECACA);

  static const Color warning = Color(0xFFD97706);
  static const Color warningSurface = Color(0xFFFEF3C7);

  // Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF10B981)],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF047857), Color(0xFF10B981)],
  );

  static const LinearGradient sellGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFB91C1C), Color(0xFFEF4444)],
  );

  static const LinearGradient cardAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF065F46), Color(0xFF059669)],
  );

  static const LinearGradient authBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF053F31),
      Color(0xFF047857),
      Color(0xFF0D9468),
      Color(0xFF34D399),
    ],
  );

  static const LinearGradient softMintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFECFDF5), Color(0xFFFFFFFF)],
  );
}
