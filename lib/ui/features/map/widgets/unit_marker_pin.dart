import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Ícone semântico associado a cada categoria de unidade pública no mapa.
IconData iconForUnitCategory(String category) {
  return switch (category) {
    'DELEGACIA' => Icons.shield_outlined,
    'CENTRO_REFERENCIA' => Icons.favorite_outline_rounded,
    'DEFENSORIA' => Icons.balance_rounded,
    'SAUDE' => Icons.local_hospital_outlined,
    'ASSISTENCIA' => Icons.groups_outlined,
    _ => Icons.location_on_outlined,
  };
}

/// Marcador customizado no mapa com cor da categoria e estado de seleção.
class UnitMarkerPin extends StatelessWidget {
  const UnitMarkerPin({
    super.key,
    required this.category,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final String category;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = AppColors.colorForUnitCategory(category);
    final double size = selected ? 44 : 36;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.branco,
                    width: selected ? 3.2 : 2.2,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withAlpha(selected ? 95 : 65),
                      blurRadius: selected ? 10 : 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  iconForUnitCategory(category),
                  color: AppColors.branco,
                  size: selected ? 22 : 18,
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.branco, width: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marcador azul indicando o ponto de partida da usuária (GPS ou manual).
class OriginMarkerPin extends StatelessWidget {
  const OriginMarkerPin({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Center(
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFF1A73E8),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.branco, width: 3.5),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF1A73E8).withAlpha(110),
                blurRadius: 10,
                spreadRadius: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
