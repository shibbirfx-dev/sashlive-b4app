import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors (SashLive - vibrant pink/orange gradient)
  static const Color primary = Color(0xFFFF4D8D);
  static const Color primaryLight = Color(0xFFFF7BAD);
  static const Color primaryDark = Color(0xFFD6006B);
  static const Color secondary = Color(0xFFFF8C42);
  static const Color accent = Color(0xFFFFD700);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient liveGradient = LinearGradient(
    colors: [Color(0xFFFF0844), Color(0xFFFFB199)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pkGradient = LinearGradient(
    colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Backgrounds
  static const Color background = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color card = Color(0xFF1E1E1E);
  static const Color navBar = Color(0xFF111111);
  static const Color inputFill = Color(0xFF252525);

  // Text
  static const Color white = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  // #808080 on #0D0D0D achieves ≥ 4.5:1 contrast ratio (WCAG AA compliant)
  static const Color hintText = Color(0xFF808080);
  static const Color grey = Color(0xFF888888);

  // Borders & Dividers
  static const Color border = Color(0xFF2A2A2A);
  static const Color divider = Color(0xFF222222);

  // Status
  static const Color online = Color(0xFF4CAF50);
  static const Color offline = Color(0xFF9E9E9E);
  static const Color error = Color(0xFFFF4444);
  static const Color warning = Color(0xFFFFAA00);
  static const Color success = Color(0xFF00C853);
  static const Color info = Color(0xFF2196F3);

  // Live
  static const Color liveRed = Color(0xFFFF0000);
  static const Color pkBlue = Color(0xFF2575FC);
  static const Color pkPurple = Color(0xFF6A11CB);

  // Coins & Gifts
  static const Color coinGold = Color(0xFFFFD700);
  static const Color diamondBlue = Color(0xFF00BFFF);
  static const Color giftPink = Color(0xFFFF69B4);

  // Rank colors
  static const Color rankGold = Color(0xFFFFD700);
  static const Color rankSilver = Color(0xFFC0C0C0);
  static const Color rankBronze = Color(0xFFCD7F32);
  static const Color rankPlatinum = Color(0xFFE5E4E2);

  // VIP colors
  static const Color vipGold = Color(0xFFFFD700);
  static const Color vipSilver = Color(0xFFC0C0C0);
  static const Color vipBronze = Color(0xFFCD7F32);

  // Card backgrounds
  static const Color cardDark = Color(0xFF1E1E1E);

  // Transparent
  static const Color transparent = Colors.transparent;
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);

  // Additional gradients
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF9C27B0), Color(0xFFE91E63)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF2575FC), Color(0xFF6A11CB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFF7971E), Color(0xFFFFD200)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF0D0D0D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Live stream overlay colors
  static const Color liveOverlay = Color(0xCC000000);
  static const Color commentBg = Color(0x99000000);
  static const Color giftBg = Color(0xBB000000);

  // Nobility / Title colors
  static const Color nobilityGold = Color(0xFFFFD700);
  static const Color nobilityPurple = Color(0xFF9C27B0);
  static const Color nobilityRed = Color(0xFFFF0844);

  // Specific feature colors
  static const Color pkRed = Color(0xFFFF0844);
  static const Color pkBlueLight = Color(0xFF2196F3);
  static const Color audioRoomBg = Color(0xFF0A0A1A);
  static const Color seatEmpty = Color(0xFF2A2A2A);
  static const Color seatOccupied = Color(0xFF1E1E3A);

  // Shimmer colors
  static const Color shimmerBase = Color(0xFF1E1E1E);
  static const Color shimmerHighlight = Color(0xFF2A2A2A);

  // ── Light Theme Colors ──────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF666666);
  static const Color borderLight = Color(0xFFE0E0E0);
  static const Color inputFillLight = Color(0xFFF0F0F0);
  static const Color navBarLight = Color(0xFFFFFFFF);
  static const Color dividerLight = Color(0xFFE0E0E0);
  static const Color greyLight = Color(0xFF999999);
  static const Color hintTextLight = Color(0xFFAAAAAA);
}
