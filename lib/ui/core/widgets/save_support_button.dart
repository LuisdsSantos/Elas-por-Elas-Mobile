import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/my_support_repository.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../data/services/api_exception.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';

/// Botão sincronizado "Salvar em Meu apoio" / "Salvo em Meu apoio" (US-07.4).
///
/// Se a usuária ainda não estiver autenticada, redireciona para `/login`
/// preservando a rota atual via `redirectTo`.
class SaveSupportButton extends StatelessWidget {
  const SaveSupportButton({
    super.key,
    required this.targetId,
    required this.isUnit,
    this.redirectPath,
  });

  final String targetId;
  final bool isUnit;
  final String? redirectPath;

  Future<void> _onTap(BuildContext context) async {
    final SessionRepository session = context.read<SessionRepository>();
    if (!session.isAuthenticated) {
      final String target =
          redirectPath ?? GoRouterState.of(context).uri.path;
      final String encoded = Uri.encodeQueryComponent(target);
      context.push('${AppRoutes.login}?redirectTo=$encoded');
      return;
    }

    final MySupportRepository repo = context.read<MySupportRepository>();
    try {
      await repo.toggleSave(targetId: targetId, isUnit: isUnit);
    } on ApiException catch (e) {
      if (!context.mounted || e.isUnauthorized) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.displayMessage.isNotEmpty
                ? e.displayMessage
                : 'Não foi possível salvar. Tente de novo.',
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar. Tente de novo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final MySupportRepository repo = context.watch<MySupportRepository>();
    final bool saved = repo.isSaved(targetId);
    final bool busy = repo.isBusy(targetId);

    return OutlinedButton.icon(
      key: Key('save_support_$targetId'),
      onPressed: busy ? null : () => _onTap(context),
      style: OutlinedButton.styleFrom(
        backgroundColor: saved ? AppColors.coralSoft : Colors.transparent,
        foregroundColor: saved ? AppColors.marrom : AppColors.roxoEscuro,
        side: BorderSide(
          color: saved ? AppColors.coralDark : AppColors.roxo,
          width: 1.5,
        ),
      ),
      icon: busy
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 18,
            ),
      label: Text(saved ? 'Salvo em Meu apoio' : 'Salvar em Meu apoio'),
    );
  }
}
