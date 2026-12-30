import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema global PijatKita.
class PkTheme {
  PkTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static ThemeData light() {
    final ThemeData base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: PkColors.bg,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: const ColorScheme.light(
        primary: PkColors.teal,
        onPrimary: Colors.white,
        secondary: PkColors.tealBright,
        onSecondary: Colors.white,
        surface: PkColors.surface,
        onSurface: PkColors.ink,
        error: PkColors.danger,
        onError: Colors.white,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: PkColors.ink,
        displayColor: PkColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PkColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: PkColors.ink,
        ),
        iconTheme: IconThemeData(color: PkColors.ink),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        isDense: true,
        border: InputBorder.none,
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          color: PkColors.faint,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: PkColors.teal,
        selectionColor: Color(0x33006C62),
        selectionHandleColor: PkColors.teal,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: const BorderSide(color: PkColors.faint, width: 1.6),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return PkColors.teal;
          }
          return Colors.transparent;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: PkColors.navy,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Gaya judul besar (H1) layar onboarding/auth.
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 27,
    fontWeight: FontWeight.w800,
    height: 1.22,
    letterSpacing: -0.4,
    color: PkColors.inkTitle,
  );

  /// Gaya paragraf pengantar.
  static const TextStyle lead = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: PkColors.inkSoft,
  );

  /// Label field (di atas input).
  static const TextStyle fieldLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: PkColors.ink,
  );
}
