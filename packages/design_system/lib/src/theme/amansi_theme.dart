import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../tokens/amansi_colors.dart';

class AmansiTheme {
  const AmansiTheme._();

  static const _body = 14.0;
  static const _title = 15.0;
  static const _appBarTitle = 16.0;
  static const _button = 14.0;
  static const _buttonHeight = 44.0;

  static ThemeData material() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AmansiColors.primary,
        primary: AmansiColors.primary,
        surface: AmansiColors.surface,
        surfaceDim: AmansiColors.surface,
        surfaceBright: AmansiColors.surface,
        surfaceContainerLowest: AmansiColors.surface,
        surfaceContainerLow: AmansiColors.surface,
        surfaceContainer: AmansiColors.surface,
        surfaceContainerHigh: AmansiColors.surface,
        surfaceContainerHighest: AmansiColors.surface,
        surfaceTint: Colors.transparent,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: AmansiColors.surface,
      canvasColor: AmansiColors.surface,
      cardColor: AmansiColors.surface,
      cupertinoOverrideTheme: cupertino(),
    );
    final text = base.textTheme.copyWith(
      displayLarge: base.textTheme.displayLarge?.copyWith(fontSize: 34),
      displayMedium: base.textTheme.displayMedium?.copyWith(fontSize: 30),
      displaySmall: base.textTheme.displaySmall?.copyWith(fontSize: 26),
      headlineLarge: base.textTheme.headlineLarge?.copyWith(fontSize: 24),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(fontSize: 20),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(fontSize: 17),
      titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: _appBarTitle),
      titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: _title),
      titleSmall: base.textTheme.titleSmall?.copyWith(fontSize: _body),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 14),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: _body),
      bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 12),
      labelLarge: base.textTheme.labelLarge?.copyWith(fontSize: _button),
      labelMedium: base.textTheme.labelMedium?.copyWith(fontSize: 12),
      labelSmall: base.textTheme.labelSmall?.copyWith(fontSize: 11),
    );
    const buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12)));
    const buttonText = TextStyle(fontSize: _button, fontWeight: FontWeight.w600);
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 48,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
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
        titleTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
        subtitleTextStyle: TextStyle(fontSize: 13, color: AmansiColors.textMuted),
        minVerticalPadding: 4,
      ),
      inputDecorationTheme: const InputDecorationTheme(isDense: true, hintStyle: TextStyle(fontSize: _body)),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AmansiColors.surface,
        contentTextStyle: const TextStyle(fontSize: 13, color: AmansiColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AmansiColors.shimmerBase),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AmansiColors.surface,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: const PopupMenuThemeData(color: AmansiColors.surface, surfaceTintColor: Colors.transparent),
      cardTheme: const CardThemeData(color: AmansiColors.surface, surfaceTintColor: Colors.transparent),
      dialogTheme: const DialogThemeData(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(fontSize: _appBarTitle, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
        contentTextStyle: TextStyle(fontSize: _body, color: AmansiColors.textPrimary),
      ),
    );
  }

  static NoDefaultCupertinoThemeData cupertino() => const NoDefaultCupertinoThemeData(
    primaryColor: AmansiColors.primary,
    textTheme: CupertinoTextThemeData(
      textStyle: TextStyle(fontSize: 14, color: AmansiColors.textPrimary, letterSpacing: -0.2),
      actionTextStyle: TextStyle(fontSize: 14, color: AmansiColors.primary, letterSpacing: -0.2),
      navTitleTextStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
      navLargeTitleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
      navActionTextStyle: TextStyle(fontSize: 14, color: AmansiColors.primary),
      tabLabelTextStyle: TextStyle(fontSize: 10),
      pickerTextStyle: TextStyle(fontSize: 16),
    ),
  );
}
