import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/services/external_launcher_service.dart';
import '../theme/app_colors.dart';

/// Cartão de emergência 100% offline com discagem direta em 1 toque para
/// `190` (Polícia Militar), `180` (Central da Mulher) e `188` (CVV).
class EmergencyBanner extends StatelessWidget {
  const EmergencyBanner({
    super.key,
    this.showCvv = true,
  });

  final bool showCvv;

  @override
  Widget build(BuildContext context) {
    final ExternalLauncherService launcher =
        context.read<ExternalLauncherService>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.roxoEscuro,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_rounded, color: AppColors.coral, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Canais oficiais de emergência',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.branco,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Esta plataforma não substitui os serviços oficiais. Os números abaixo funcionam 24h e sem internet.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.roxoClaro,
                ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _EmergencyCallChip(
                number: '190',
                label: 'Perigo agora',
                highlight: true,
                onTap: () => launcher.dialPhone('190'),
              ),
              _EmergencyCallChip(
                number: '180',
                label: 'Orientação 24h',
                onTap: () => launcher.dialPhone('180'),
              ),
              if (showCvv)
                _EmergencyCallChip(
                  number: '188',
                  label: 'CVV apoio emocional',
                  onTap: () => launcher.dialPhone('188'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmergencyCallChip extends StatelessWidget {
  const _EmergencyCallChip({
    required this.number,
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  final String number;
  final String label;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: 'Ligar para $number, $label',
      child: Material(
        color: highlight ? AppColors.erro : AppColors.branco.withAlpha(32),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('emergency_call_$number'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.call_rounded,
                    size: 18,
                    color: AppColors.branco,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          number,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.branco,
                                    fontWeight: FontWeight.w700,
                                    height: 1.1,
                                  ),
                        ),
                        Text(
                          label,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.branco,
                                    fontSize: 12,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
