import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../tokens/amansi_colors.dart';

class AmansiTheme {
  const AmansiTheme._();

  static const _body = 14.0;
  static const _title = 16.0;
  static const _appBarTitle = 17.0;
  static const _button = 14.0;
  static const _buttonHeight = 44.0;

  static ThemeData material() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AmansiColors.primary, primary: AmansiColors.primary),
      useMaterial3: true,
      scaffoldBackgroundColor: AmansiColors.surface,
      cupertinoOverrideTheme: cupertino(),
    );
    final text = base.textTheme.copyWith(
      displayLarge: base.textTheme.displayLarge?.copyWith(fontSize: 40),
      displayMedium: base.textTheme.displayMedium?.copyWith(fontSize: 34),
      displaySmall: base.textTheme.displaySmall?.copyWith(fontSize: 28),
      headlineLarge: base.textTheme.headlineLarge?.copyWith(fontSize: 26),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(fontSize: 22),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(fontSize: 19),
      titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: _appBarTitle),
      titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: _title),
      titleSmall: base.textTheme.titleSmall?.copyWith(fontSize: _body),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 15),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: _body),
      bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 12),
      labelLarge: base.textTheme.labelLarge?.copyWith(fontSize: _button),
      labelMedium: base.textTheme.labelMedium?.copyWith(fontSize: 12),
      labelSmall: base.textTheme.labelSmall?.copyWith(fontSize: 11),
    );
    const buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12)));
    const buttonText = TextStyle(fontSize: _button, fontWeight: FontWeight.w700);
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        toolbarHeight: 48,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, _buttonHeight),
          textStyle: buttonText,
          shape: buttonShape,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, _buttonHeight),
          textStyle: buttonText,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(textStyle: buttonText)),
      listTileTheme: const ListTileThemeData(
        titleTextStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
        subtitleTextStyle: TextStyle(fontSize: 13, color: AmansiColors.textMuted),
        minVerticalPadding: 4,
      ),
      inputDecorationTheme: const InputDecorationTheme(isDense: true, hintStyle: TextStyle(fontSize: _body)),
      snackBarTheme: const SnackBarThemeData(contentTextStyle: TextStyle(fontSize: _body, color: AmansiColors.surface)),
      dialogTheme: const DialogThemeData(
        titleTextStyle: TextStyle(fontSize: _appBarTitle, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
        contentTextStyle: TextStyle(fontSize: _body, color: AmansiColors.textPrimary),
      ),
    );
  }

  static NoDefaultCupertinoThemeData cupertino() => const NoDefaultCupertinoThemeData(
    primaryColor: AmansiColors.primary,
    textTheme: CupertinoTextThemeData(
      textStyle: TextStyle(fontSize: 15, color: AmansiColors.textPrimary, letterSpacing: -0.2),
      actionTextStyle: TextStyle(fontSize: 15, color: AmansiColors.primary, letterSpacing: -0.2),
      navTitleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
      navLargeTitleTextStyle: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
      navActionTextStyle: TextStyle(fontSize: 15, color: AmansiColors.primary),
      tabLabelTextStyle: TextStyle(fontSize: 10),
      pickerTextStyle: TextStyle(fontSize: 18),
    ),
  );
}
