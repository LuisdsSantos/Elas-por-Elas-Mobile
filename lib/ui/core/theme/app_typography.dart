import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tipografia oficial Elas por Elas:
/// - Títulos / Marca: `Ubuntu`
/// - Destaques / Botões: `Poppins`
/// - Corpo de texto: `Quicksand`
class AppTypography {
  const AppTypography._();

  static TextStyle brandLogo({double fontSize = 22}) {
    return GoogleFonts.ubuntu(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: AppColors.coral,
      letterSpacing: -0.3,
    );
  }

  static TextTheme buildTextTheme() {
    final TextTheme base = GoogleFonts.quicksandTextTheme().apply(
      bodyColor: AppColors.texto,
      displayColor: AppColors.roxoEscuro,
    );

    return base.copyWith(
      displayLarge: GoogleFonts.ubuntu(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.roxoEscuro,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.ubuntu(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.roxoEscuro,
        height: 1.25,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.roxoEscuro,
        height: 1.3,
      ),
      titleMedium: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.texto,
        height: 1.35,
      ),
      titleSmall: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.texto,
      ),
      bodyLarge: GoogleFonts.quicksand(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.texto,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.quicksand(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.texto,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.quicksand(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textoSuave,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.branco,
      ),
      labelMedium: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.texto,
      ),
    );
  }
}
