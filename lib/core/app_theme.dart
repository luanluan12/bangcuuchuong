import 'package:flutter/material.dart';

/// Shared visual language for learning screens, games and dialogs.
abstract final class SprintTheme {
  static const canvas = Color(0xfff2f7f6);
  static const ink = Color(0xff193442);
  static const muted = Color(0xff536f7b);
  static const teal = Color(0xff087e94);
  static const line = Color(0xffd5e6e1);
  static const mint = Color(0xffe4f4ef);

  static ThemeData forLocale(Locale locale) {
    final fallbacks = switch (locale.languageCode) {
      'ja' => const ['Noto Sans CJK JP', 'Noto Sans'],
      'zh' => const ['Noto Sans CJK SC', 'Noto Sans'],
      _ => const ['Noto Sans'],
    };
    final base = light;
    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamilyFallback: fallbacks),
    );
  }

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Nunito',
      colorScheme: ColorScheme.fromSeed(
        seedColor: teal,
        surface: Colors.white,
        onSurface: ink,
      ),
      scaffoldBackgroundColor: canvas,
    );
    TextStyle? regular(TextStyle? style) => style?.copyWith(
          fontWeight: FontWeight.normal,
          color: ink,
          fontFamilyFallback: const ['Noto Sans'],
        );
    final t = base.textTheme;
    return base.copyWith(
      textTheme: t.copyWith(
        displayLarge: regular(t.displayLarge),
        displayMedium: regular(t.displayMedium),
        displaySmall: regular(t.displaySmall),
        headlineLarge: regular(t.headlineLarge),
        headlineMedium: regular(t.headlineMedium),
        headlineSmall: regular(t.headlineSmall),
        titleLarge: regular(t.titleLarge),
        titleMedium: regular(t.titleMedium),
        titleSmall: regular(t.titleSmall),
        bodyLarge: regular(t.bodyLarge),
        bodyMedium: regular(t.bodyMedium),
        bodySmall: regular(t.bodySmall),
        labelLarge: regular(t.labelLarge),
        labelMedium: regular(t.labelMedium),
        labelSmall: regular(t.labelSmall),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: line),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xfffbfefd),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: teal,
          foregroundColor: Colors.white,
          textStyle:
              const TextStyle(fontWeight: FontWeight.normal, fontSize: 15),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          minimumSize: const Size(48, 46),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: teal,
          side: const BorderSide(color: line),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: teal,
          textStyle: const TextStyle(fontWeight: FontWeight.normal),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfff1f8f5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: teal, width: 1.5),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: teal,
        textColor: ink,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: teal,
        linearTrackColor: Color(0xffd6e9e5),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}
