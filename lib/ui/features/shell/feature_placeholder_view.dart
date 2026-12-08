import 'package:material_ui/material_ui.dart';

import '../../core/widgets/emergency_banner.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/quick_exit_button.dart';

/// Tela provisória para módulos planejados para as Sprints 2 a 5,
/// mantendo Saída Rápida e atalhos de emergência sempre acessíveis.
class FeaturePlaceholderView extends StatelessWidget {
  const FeaturePlaceholderView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.standalone = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final Widget body = ListView(
      padding: const EdgeInsets.all(20),
      children: [
        EmptyStateView(
          title: title,
          message: subtitle,
          icon: icon,
        ),
        const SizedBox(height: 24),
        const EmergencyBanner(),
      ],
    );

    if (!standalone) return body;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: QuickExitButton(compact: true),
          ),
        ],
      ),
      body: body,
    );
  }
}
