import 'package:material_ui/material_ui.dart';

import '../models/application_status.dart';
import '../models/interview_round.dart';

/// Semantic colors for pipeline statuses, round outcomes, and urgency levels.
class AppStatusPalette {
  const AppStatusPalette({
    required this.background,
    required this.foreground,
    required this.dot,
  });

  final Color background;
  final Color foreground;
  final Color dot;
}

/// Consistent status and urgency color tokens across light and dark themes.
class AppStatusColors {
  static AppStatusPalette forStatus(
    ApplicationStatus status,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
    switch (status) {
      case ApplicationStatus.wishlist:
        return AppStatusPalette(
          background: isDark ? const Color(0xFF222E27) : const Color(0xFFECEFF1),
          foreground: isDark ? const Color(0xFFB0BEC5) : const Color(0xFF455A64),
          dot: isDark ? const Color(0xFF90A4AE) : const Color(0xFF607D8B),
        );
      case ApplicationStatus.applied:
        return AppStatusPalette(
          background: isDark ? const Color(0xFF1C2930) : const Color(0xFFECEFF1),
          foreground: isDark ? const Color(0xFFB0C4CE) : const Color(0xFF546E7A),
          dot: const Color(0xFF546E7A),
        );
      case ApplicationStatus.assessment:
        return AppStatusPalette(
          background: isDark ? const Color(0xFF132D2B) : const Color(0xFFE0F2F1),
          foreground: isDark ? const Color(0xFF80CBC4) : const Color(0xFF00695C),
          dot: const Color(0xFF00897B),
        );
      case ApplicationStatus.interview:
        return AppStatusPalette(
          background: isDark ? const Color(0xFF34230D) : const Color(0xFFFFF3E0),
          foreground: isDark ? const Color(0xFFFFB74D) : const Color(0xFFE65100),
          dot: const Color(0xFFF59E0B),
        );
      case ApplicationStatus.offer:
        return AppStatusPalette(
          background: isDark ? const Color(0xFF152E18) : const Color(0xFFE8F5E9),
          foreground: isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
          dot: const Color(0xFF2E7D32),
        );
      case ApplicationStatus.rejected:
        return AppStatusPalette(
          background: isDark ? const Color(0xFF361618) : const Color(0xFFFFEBEE),
          foreground: isDark ? const Color(0xFFEF9A9A) : const Color(0xFFC62828),
          dot: const Color(0xFFC62828),
        );
      case ApplicationStatus.withdrawn:
        return AppStatusPalette(
          background: isDark ? const Color(0xFF252826) : const Color(0xFFEEEEEE),
          foreground: isDark ? const Color(0xFFBDBDBD) : const Color(0xFF616161),
          dot: const Color(0xFF757575),
        );
    }
  }

  static AppStatusPalette forOutcome(
    RoundOutcome outcome,
    Brightness brightness,
  ) {
    switch (outcome) {
      case RoundOutcome.scheduled:
        return forStatus(ApplicationStatus.interview, brightness);
      case RoundOutcome.completed:
        return forStatus(ApplicationStatus.applied, brightness);
      case RoundOutcome.cleared:
        return forStatus(ApplicationStatus.offer, brightness);
      case RoundOutcome.rejected:
        return forStatus(ApplicationStatus.rejected, brightness);
    }
  }

  static AppStatusPalette urgent(Brightness brightness) =>
      forStatus(ApplicationStatus.rejected, brightness);

  static AppStatusPalette soon(Brightness brightness) =>
      forStatus(ApplicationStatus.interview, brightness);

  static AppStatusPalette later(Brightness brightness) =>
      forStatus(ApplicationStatus.offer, brightness);
}

/// Material 3 light + dark themes, seeded from one brand colour.
class AppTheme {
  static const Color seed = Color(0xFF1B5E20);

  static ThemeData get light {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );
    final scheme = baseScheme.copyWith(
      primary: seed,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFC8E6C9),
      onPrimaryContainer: const Color(0xFF0A2E0D),
      secondary: const Color(0xFF4B6547),
      secondaryContainer: const Color(0xFFCAE8C2),
      onSecondaryContainer: const Color(0xFF153216),
      surface: const Color(0xFFF7FBF1),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF2F5EC),
      surfaceContainer: const Color(0xFFECEFE6),
      surfaceContainerHigh: const Color(0xFFE6E9E0),
      surfaceContainerHighest: const Color(0xFFE0E4DB),
      onSurface: const Color(0xFF191D17),
      onSurfaceVariant: const Color(0xFF41493E),
      outline: const Color(0xFF717A6D),
      outlineVariant: const Color(0xFFC0C9BB),
      error: const Color(0xFFC62828),
      errorContainer: const Color(0xFFFFEBEE),
      onErrorContainer: const Color(0xFF93000A),
    );
    return _buildTheme(scheme);
  }

  static ThemeData get dark {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );
    final scheme = baseScheme.copyWith(
      primary: const Color(0xFF91D78A),
      onPrimary: const Color(0xFF003909),
      primaryContainer: const Color(0xFF1B5E20),
      onPrimaryContainer: const Color(0xFFC8E6C9),
      secondary: const Color(0xFFB1CFAA),
      secondaryContainer: const Color(0xFF233A24),
      onSecondaryContainer: const Color(0xFFCAE8C2),
      surface: const Color(0xFF0E1710),
      surfaceContainerLowest: const Color(0xFF162418),
      surfaceContainerLow: const Color(0xFF1A2A1C),
      surfaceContainer: const Color(0xFF1E3021),
      surfaceContainerHigh: const Color(0xFF263B29),
      surfaceContainerHighest: const Color(0xFF2F4632),
      onSurface: const Color(0xFFE8EFE7),
      onSurfaceVariant: const Color(0xFFB8C4B6),
      outline: const Color(0xFF7A8879),
      outlineVariant: const Color(0xFF314834),
      error: const Color(0xFFEF9A9A),
      errorContainer: const Color(0xFF3E181B),
      onErrorContainer: const Color(0xFFFFDAD6),
    );
    return _buildTheme(scheme);
  }

  static ThemeData _buildTheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final borderColor = scheme.outlineVariant.withValues(alpha: isDark ? 0.55 : 0.65);

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLowest,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.4)),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? scheme.primaryContainer : seed,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.secondaryContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.45),
        thickness: 1,
        space: 1,
      ),
    );
  }
}
