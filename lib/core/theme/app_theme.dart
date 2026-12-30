import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppColors {
  static const Color primary = Color(0xFF561096);
  static const Color primaryDark = Color(0xFF420A77);
  static const Color primaryLight = Color(0xFF7B2CBF);
  static const Color accentYellow = Color(0xFFF2C91E);

  // Official ABIZAR DEV Web Ecosystem Tokens (Splash, Onboarding, Priming)
  static const Color navyStart = Color(0xFF0B1224);
  static const Color navyMid = Color(0xFF13254B);
  static const Color navyEnd = Color(0xFF0F3A4A);
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color tealAccent = Color(0xFF0D9488);
  static const Color tealBright = Color(0xFF14B8A6);

  static const Color lightCanvas = Color(0xFFF4F7FB);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color darkCanvas = Color(0xFF090F1E);
  static const Color darkCard = Color(0xFF111A2E);
  static const Color darkBorder = Color(0xFF22304D);

  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color border = Color(0xFFEAECEF);

  // Rekap Presensi card colors (matching UI/UX screenshots)
  static const Color hariKerjaBg = Color(0xFFF1ECF8);
  static const Color hariKerjaFg = Color(0xFF561096);

  static const Color hadirBg = Color(0xFFECF6EE);
  static const Color hadirFg = Color(0xFF3E944B);

  static const Color izinBg = Color(0xFFECF3FC);
  static const Color izinFg = Color(0xFF2C72B8);

  static const Color sakitBg = Color(0xFFFBECEE);
  static const Color sakitFg = Color(0xFFC43E3E);

  static const Color dinasLuarBg = Color(0xFFEAF6F7);
  static const Color dinasLuarFg = Color(0xFF1C8A99);

  static const Color terlambatBg = Color(0xFFFDF2E9);
  static const Color terlambatFg = Color(0xFFD96B27);

  // Calendar colors
  static const Color calendarHadir = Color(0xFF4CAF50);
  static const Color calendarTodayBg = Color(0xFFE4D8F3);
  static const Color calendarTodayFg = Color(0xFF420A77);

  // Kanban colors
  static const Color kanbanColumnBg = Color(0xFFEEEEF3);
  static const Color priorityHighBg = Color(0xFFFCE4E6);
  static const Color priorityHighFg = Color(0xFFD94A56);
  static const Color priorityMediumBg = Color(0xFFFEF1D6);
  static const Color priorityMediumFg = Color(0xFFD98B1E);
  static const Color priorityLowBg = Color(0xFFE3F5E8);
  static const Color priorityLowFg = Color(0xFF2E944B);

  // Logout button
  static const Color dangerBg = Color(0xFFFEEFEF);
  static const Color dangerBorder = Color(0xFFE57373);
  static const Color dangerFg = Color(0xFFD33F3F);
}

class AppTheme {
  static ThemeData get lightTheme {
    final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.electricBlue,
        primary: AppColors.electricBlue,
        secondary: AppColors.tealAccent,
        surface: AppColors.darkCard,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.darkCanvas,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkCard,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
