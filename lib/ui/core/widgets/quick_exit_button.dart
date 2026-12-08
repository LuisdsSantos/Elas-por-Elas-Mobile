import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../safety/safety_controller.dart';
import '../theme/app_colors.dart';

/// Botão discreto de Saída Rápida (`.quick-exit`), acessível em 1 toque
/// em todas as telas sensíveis do aplicativo.
class QuickExitButton extends StatelessWidget {
  const QuickExitButton({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Saída rápida: esconder o aplicativo e limpar sessão agora',
      child: Tooltip(
        message: 'Saída rápida',
        child: Material(
          color: AppColors.coralSoft,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: const Key('quick_exit_button'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.read<SafetyController>().triggerQuickExit(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 40),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.exit_to_app_rounded,
                      size: 18,
                      color: AppColors.marrom,
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 6),
                      Text(
                        'Saída rápida',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.marrom,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
