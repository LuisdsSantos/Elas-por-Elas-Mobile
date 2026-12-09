import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum StatusBannerType { info, success, warning, error }

/// Banner de status/aviso reutilizável com contraste adequado e acessibilidade.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.title,
    this.message,
    this.type = StatusBannerType.info,
    this.action,
  });

  final String title;
  final String? message;
  final StatusBannerType type;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon) = switch (type) {
      StatusBannerType.info => (
          AppColors.lilasClaro,
          AppColors.roxoEscuro,
          Icons.info_outline_rounded,
        ),
      StatusBannerType.success => (
          AppColors.sucessoFundo,
          AppColors.sucesso,
          Icons.check_circle_outline_rounded,
        ),
      StatusBannerType.warning => (
          AppColors.alertaFundo,
          AppColors.alerta,
          Icons.schedule_rounded,
        ),
      StatusBannerType.error => (
          AppColors.erroFundo,
          AppColors.erro,
          Icons.error_outline_rounded,
        ),
    };

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: fg.withAlpha(64)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: fg,
                        ),
                  ),
                  if (message != null && message!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      message!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.texto,
                          ),
                    ),
                  ],
                  if (action != null) ...[
                    const SizedBox(height: 10),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
