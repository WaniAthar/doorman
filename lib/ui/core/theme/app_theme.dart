import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Colors for the three verdicts. Read with `Theme.of(context).extension<VerdictColors>()!`.
@immutable
class VerdictColors extends ThemeExtension<VerdictColors> {
  const VerdictColors({
    required this.show,
    required this.digest,
    required this.dismiss,
  });

  final Color show;
  final Color digest;
  final Color dismiss;

  static const dark = VerdictColors(
    show: Color(0xFF5EEAD4), // teal
    digest: Color(0xFFFBBF4C), // amber
    dismiss: Color(0xFFFF7A6B), // coral
  );
  static const light = VerdictColors(
    show: Color(0xFF0F9F8C),
    digest: Color(0xFFB7791F),
    dismiss: Color(0xFFD9534F),
  );

  @override
  VerdictColors copyWith({Color? show, Color? digest, Color? dismiss}) =>
      VerdictColors(
        show: show ?? this.show,
        digest: digest ?? this.digest,
        dismiss: dismiss ?? this.dismiss,
      );

  @override
  VerdictColors lerp(VerdictColors? other, double t) => other == null
      ? this
      : VerdictColors(
          show: Color.lerp(show, other.show, t)!,
          digest: Color.lerp(digest, other.digest, t)!,
          dismiss: Color.lerp(dismiss, other.dismiss, t)!,
        );
}

abstract final class AppTheme {
  /// Letter-avatar backgrounds, picked per app by hash.
  static const avatarPalette = [
    Color(0xFFF97316),
    Color(0xFF7DD3FC),
    Color(0xFFA78BFA),
    Color(0xFF86EFAC),
    Color(0xFFF9A8D4),
    Color(0xFFFDE047),
  ];

  static final ThemeData dark = _build(
    const ColorScheme.dark(
      primary: Color(0xFF5EEAD4),
      onPrimary: Color(0xFF0B1F1C),
      primaryContainer: Color(0xFF16332F),
      onPrimaryContainer: Color(0xFF5EEAD4),
      secondary: Color(0xFF5EEAD4),
      onSecondary: Color(0xFF0B1F1C),
      error: Color(0xFFFF7A6B),
      onError: Color(0xFF2A0B07),
      errorContainer: Color(0xFF3A1E1C),
      onErrorContainer: Color(0xFFFFB4AB),
      surface: Color(0xFF12141A),
      onSurface: Color(0xFFF4F5F7),
      onSurfaceVariant: Color(0xFF9CA3AF),
      surfaceContainerLow: Color(0xFF15171D),
      surfaceContainer: Color(0xFF1C1F27),
      surfaceContainerHigh: Color(0xFF252A34),
      surfaceContainerHighest: Color(0xFF2C313C),
      outline: Color(0xFF3A404C),
      outlineVariant: Color(0xFF262A33),
    ),
    VerdictColors.dark,
  );

  static final ThemeData light = _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFF5EEAD4)),
    VerdictColors.light,
  );

  static ThemeData _build(ColorScheme scheme, VerdictColors verdicts) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final inter = GoogleFonts.interTextTheme(base.textTheme).copyWith(
      headlineLarge: GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.w800,
      ),
      headlineSmall: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
      titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
      bodyMedium: GoogleFonts.inter(fontSize: 15),
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
    );
    // The design uses Inter's natural tracking, not M3's.
    const tight = TextStyle(letterSpacing: 0);
    final text = inter
        .merge(
          const TextTheme(
            displayLarge: tight,
            displayMedium: tight,
            displaySmall: tight,
            headlineLarge: tight,
            headlineMedium: tight,
            headlineSmall: tight,
            titleLarge: tight,
            titleMedium: tight,
            titleSmall: tight,
            bodyLarge: tight,
            bodyMedium: tight,
            bodySmall: tight,
            labelLarge: tight,
            labelMedium: tight,
            labelSmall: tight,
          ),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    const stadium = StadiumBorder();
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      extensions: [verdicts],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        shape: stadium,
        side: BorderSide.none,
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary,
        showCheckmark: false,
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelLarge?.copyWith(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: text.titleMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
        linearMinHeight: 8,
        borderRadius: BorderRadius.circular(4),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
