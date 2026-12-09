import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Tema Material 3 da aplicação Elas por Elas.
class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.roxo,
      brightness: Brightness.light,
      primary: AppColors.roxoEscuro,
      onPrimary: AppColors.branco,
      primaryContainer: AppColors.lilasClaro,
      onPrimaryContainer: AppColors.roxoEscuro,
      secondary: AppColors.coral,
      onSecondary: AppColors.branco,
      secondaryContainer: AppColors.coralSoft,
      onSecondaryContainer: AppColors.marrom,
      surface: AppColors.branco,
      onSurface: AppColors.texto,
      error: AppColors.erro,
      onError: AppColors.branco,
      outline: AppColors.cinzaLinha,
    );

    final TextTheme textTheme = AppTypography.buildTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.branco,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.branco,
        foregroundColor: AppColors.roxoEscuro,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: AppColors.lilasClaro,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.branco,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.roxoClaro),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.superficieSuave,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cinzaLinha),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cinzaLinha),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.roxoEscuro, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.erro, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          foregroundColor: AppColors.roxoEscuro,
          side: const BorderSide(color: AppColors.roxo, width: 1.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.roxoEscuro,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.branco,
        indicatorColor: AppColors.lilasClaro,
        elevation: 3,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return textTheme.bodySmall?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? AppColors.roxoEscuro : AppColors.textoSuave,
            );
          },
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? AppColors.roxoEscuro : AppColors.textoSuave,
            );
          },
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lilasClaro,
        selectedColor: AppColors.roxoEscuro,
        checkmarkColor: AppColors.branco,
        labelStyle: WidgetStateTextStyle.resolveWith(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return textTheme.labelMedium!.copyWith(
              color: selected ? AppColors.branco : AppColors.texto,
            );
          },
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.branco,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
