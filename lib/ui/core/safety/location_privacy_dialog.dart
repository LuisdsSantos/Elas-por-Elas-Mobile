import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';

/// Resultado da escolha de privacidade de localização pela usuária.
enum LocationPrivacyChoice { useGps, pickManually }

/// Diálogo educativo exibido antes de solicitar a permissão de GPS do sistema.
///
/// Garante transparência (US-02.4) e reforça a alternativa "Marcar origem no mapa"
/// entregue em 08/12/2026 para usuárias que prefiram não ativar o GPS.
class LocationPrivacyDialog extends StatelessWidget {
  const LocationPrivacyDialog({super.key});

  static Future<LocationPrivacyChoice?> show(BuildContext context) {
    return showDialog<LocationPrivacyChoice>(
      context: context,
      builder: (BuildContext context) => const LocationPrivacyDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      icon: const Icon(
        Icons.shield_outlined,
        size: 36,
        color: AppColors.roxoEscuro,
      ),
      title: const Text(
        'Sua localização é privada',
        textAlign: TextAlign.center,
      ),
      content: const Text(
        'Sua localização não é salva no Elas por Elas. Ela é usada apenas '
        'neste momento para mostrar os postos mais perto de você e calcular a rota.\n\n'
        'Se preferir não usar o GPS, você pode marcar qualquer ponto de partida '
        'diretamente no mapa ou escolher seu município.',
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppDarkButton(
              label: 'Usar minha localização (GPS)',
              icon: Icons.my_location_rounded,
              fullWidth: true,
              onPressed: () =>
                  Navigator.of(context).pop(LocationPrivacyChoice.useGps),
            ),
            const SizedBox(height: 10),
            AppOutlineButton(
              label: 'Prefiro marcar origem no mapa',
              icon: Icons.pin_drop_outlined,
              fullWidth: true,
              onPressed: () =>
                  Navigator.of(context).pop(LocationPrivacyChoice.pickManually),
            ),
          ],
        ),
      ],
    );
  }
}
