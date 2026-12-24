import 'package:material_ui/material_ui.dart';

/// Tokens for the approved "Tierra y mar" direction. Color never carries
/// meaning on its own: pair confirmation, progress and errors with text.
abstract final class KaddiaColors {
  static const pine = Color(0xFF174638);
  static const petroleum = Color(0xFF204B60);
  static const terracotta = Color(0xFFA6553E);
  static const sand = Color(0xFFD9BE91);
  static const gold = Color(0xFFE6AE55);
  static const cream = Color(0xFFFAF7EF);
  static const line = Color(0xFFC9C1AE);
  static const sage = Color(0xFF6E8963);
}

ThemeData kaddiaTheme() {
  final colors = ColorScheme.fromSeed(seedColor: KaddiaColors.pine).copyWith(
    primary: KaddiaColors.pine,
    onPrimary: KaddiaColors.cream,
    secondary: KaddiaColors.petroleum,
    onSecondary: KaddiaColors.cream,
    surface: KaddiaColors.cream,
    onSurface: KaddiaColors.pine,
    outline: KaddiaColors.line,
  );
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: KaddiaColors.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: KaddiaColors.cream,
      foregroundColor: KaddiaColors.pine,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 56),
        backgroundColor: KaddiaColors.pine,
        foregroundColor: KaddiaColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: KaddiaColors.pine,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: KaddiaColors.pine),
      ),
    ),
  );
}

TextStyle editorial(BuildContext context, double size, {Color? color}) =>
    (Theme.of(context).textTheme.headlineLarge ?? const TextStyle()).copyWith(
      fontFamily: 'serif',
      fontWeight: FontWeight.w700,
      fontSize: size,
      height: 1.04,
      color: color ?? KaddiaColors.pine,
    );
