import 'package:material_ui/material_ui.dart';

/// Paleta oficial do projeto Elas por Elas, sincronizada com `css/style.css`.
class AppColors {
  const AppColors._();

  // Paleta principal da marca
  static const Color coral = Color(0xFFD8735C);
  static const Color coralDark = Color(0xFFB9553F);
  static const Color coralSoft = Color(0xFFFCEEEB);
  static const Color roxo = Color(0xFFA57BDB);
  static const Color roxoClaro = Color(0xFFD4BDF0);
  static const Color lilasClaro = Color(0xFFF1E8FC);
  static const Color roxoEscuro = Color(0xFF4A1D7E);
  static const Color marrom = Color(0xFF8A2B1A);

  // Neutros
  static const Color texto = Color(0xFF3B3B3B);
  static const Color textoSuave = Color(0xFF666666);
  static const Color cinzaLinha = Color(0xFFCFCFCF);
  static const Color superficieSuave = Color(0xFFFAF7FD);
  static const Color branco = Color(0xFFFFFFFF);

  // Semântica de feedback (ajustados para WCAG AA >= 4.5:1)
  static const Color sucesso = Color(0xFF246B4C);
  static const Color sucessoFundo = Color(0xFFEAF5F0);
  static const Color alerta = Color(0xFF8A5200);
  static const Color alertaFundo = Color(0xFFFFF6E5);
  static const Color erro = Color(0xFFB92B27);
  static const Color erroFundo = Color(0xFFFDECEC);

  // Categorias de postos de apoio e áreas de atuação (WCAG AA >= 4.5:1)
  static const Color catDelegacia = Color(0xFF9E422E);
  static const Color catCentroReferencia = Color(0xFF7B4FC4);
  static const Color catDefensoria = Color(0xFF2F6FB0);
  static const Color catSaude = Color(0xFFC2185B);
  static const Color catAssistencia = Color(0xFF246B4C);

  /// Retorna a cor semântica associada a uma categoria de unidade de apoio.
  static Color colorForUnitCategory(String? category) {
    return switch (category) {
      'DELEGACIA' => catDelegacia,
      'CENTRO_REFERENCIA' => catCentroReferencia,
      'DEFENSORIA' => catDefensoria,
      'SAUDE' => catSaude,
      'ASSISTENCIA' => catAssistencia,
      _ => catCentroReferencia,
    };
  }

  /// Retorna a cor semântica associada a uma área de profissional voluntária.
  static Color colorForVolunteerArea(String? area) {
    return switch (area) {
      'PSICOLOGIA' => catCentroReferencia,
      'DIREITO' => catDefensoria,
      'SERVICO_SOCIAL' => catAssistencia,
      'SAUDE' => catSaude,
      'CARREIRA' => catDelegacia,
      _ => roxoEscuro,
    };
  }
}
