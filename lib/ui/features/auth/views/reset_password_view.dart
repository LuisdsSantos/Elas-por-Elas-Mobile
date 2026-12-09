import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/quick_exit_button.dart';
import '../../../core/widgets/status_banner.dart';
import '../auth_validators.dart';

/// Tela de redefinição de senha via token de uso único (`POST /auth/redefinir-senha`).
class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({
    super.key,
    this.initialToken,
  });

  final String? initialToken;

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _tokenController;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tokenController = TextEditingController(
      text: widget.initialToken?.trim() ?? '',
    );
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await context.read<AuthRepository>().resetPassword(
            token: _tokenController.text,
            novaSenha: _newPasswordController.text,
          );
      if (!mounted) return;
      context.go('${AppRoutes.login}?redefinida=1');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.displayMessage);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Não foi possível redefinir a senha agora. Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Redefinir senha'),
        actions: const <Widget>[
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: QuickExitButton(compact: true),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.superficieSuave,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.roxoClaro),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lilasClaro,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Nova senha',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.roxoEscuro,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Defina sua nova senha', style: text.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Informe o código recebido no e-mail de recuperação e crie uma nova senha. Cada código funciona apenas uma vez.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      key: const Key('reset_pw_token_input'),
                      controller: _tokenController,
                      decoration: const InputDecoration(
                        labelText: 'Código de redefinição *',
                        hintText: 'Cole o código recebido por e-mail',
                      ),
                      validator: (String? value) {
                        final String v = (value ?? '').trim();
                        if (v.isEmpty) return 'Informe o código recebido por e-mail.';
                        if (v.length < 16) {
                          return 'Código incompleto. Copie o código inteiro do e-mail.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reset_pw_new_input'),
                      controller: _newPasswordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Nova senha *',
                        helperText: 'Mínimo 8 caracteres, com letras e números.',
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Mostrar nova senha'
                              : 'Ocultar nova senha',
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: AuthValidators.newPassword,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reset_pw_confirm_input'),
                      controller: _confirmPasswordController,
                      obscureText: _obscurePassword,
                      decoration: const InputDecoration(
                        labelText: 'Confirmar nova senha *',
                      ),
                      validator: (String? value) =>
                          AuthValidators.confirmPassword(
                        value,
                        _newPasswordController.text,
                      ),
                    ),
                    if (_errorMessage != null) ...<Widget>[
                      const SizedBox(height: 14),
                      Semantics(
                        liveRegion: true,
                        child: StatusBanner(
                          key: const Key('reset_pw_error_banner'),
                          type: StatusBannerType.error,
                          title: _errorMessage!,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    AppCoralButton(
                      key: const Key('reset_pw_submit_btn'),
                      label: 'Salvar nova senha',
                      isLoading: _isSubmitting,
                      fullWidth: true,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 10),
                    AppOutlineButton(
                      label: 'Voltar para o login',
                      fullWidth: true,
                      onPressed: () => context.go(AppRoutes.login),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
