import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/my_support_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../domain/models/user_session.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/quick_exit_button.dart';
import '../../../core/widgets/status_banner.dart';
import '../auth_validators.dart';

/// Tela de Login unificado (US-07.1) com redirecionamento automático por role
/// (`USER` → Meu Apoio, `VOLUNTARIA` → Painel, `ADMIN` → Admin) ou `redirectTo`.
class LoginView extends StatefulWidget {
  const LoginView({
    super.key,
    this.redirectTo,
    this.passwordResetSuccess = false,
  });

  final String? redirectTo;
  final bool passwordResetSuccess;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final UserSession session = await context.read<AuthRepository>().login(
            email: _emailController.text,
            senha: _passwordController.text,
          );
      if (!mounted) return;
      // Carrega favoritos em segundo plano sem travar o redirecionamento
      context.read<MySupportRepository>().load().catchError((_) {});

      final String destination = AppRouter.resolvePostLoginDestination(
        role: session.user.role,
        redirectTo: widget.redirectTo,
      );
      context.go(destination);
    } on ApiException catch (e) {
      setState(() {
        _errorMessage =
            e.isUnauthorized ? 'E-mail ou senha incorretos.' : e.displayMessage;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Não foi possível entrar agora. Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final TextEditingController recoveryEmail = TextEditingController(
      text: _emailController.text.trim(),
    );
    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();
    bool sending = false;
    String? feedback;
    bool isError = false;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (BuildContext dialogContext, StateSetter setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Recuperar senha'),
            content: SingleChildScrollView(
              child: Form(
                key: dialogFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Text(
                      'Informe o e-mail da sua conta para solicitar as instruções de recuperação.',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('recovery_email_input'),
                      controller: recoveryEmail,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-mail cadastrado',
                        hintText: 'seu@email.com',
                      ),
                      validator: AuthValidators.email,
                    ),
                    if (feedback != null) ...<Widget>[
                      const SizedBox(height: 12),
                      StatusBanner(
                        type: isError
                            ? StatusBannerType.error
                            : StatusBannerType.success,
                        title: feedback!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: <Widget>[
              TextButton(
                key: const Key('recovery_go_reset_btn'),
                onPressed: sending
                    ? null
                    : () {
                        Navigator.of(dialogContext).pop();
                        context.push(AppRoutes.redefinirSenha);
                      },
                child: const Text('Já tenho o código'),
              ),
              TextButton(
                onPressed:
                    sending ? null : () => Navigator.of(dialogContext).pop(),
                child: const Text('Fechar'),
              ),
              ElevatedButton(
                key: const Key('recovery_submit_btn'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.coralDark,
                  foregroundColor: AppColors.branco,
                ),
                onPressed: sending
                    ? null
                    : () async {
                        if (!dialogFormKey.currentState!.validate()) return;
                        setDialogState(() {
                          sending = true;
                          feedback = null;
                          isError = false;
                        });
                        try {
                          final String msg = await context
                              .read<AuthRepository>()
                              .requestPasswordRecovery(
                                email: recoveryEmail.text,
                              );
                          setDialogState(() {
                            feedback = msg;
                            isError = false;
                          });
                        } on ApiException catch (e) {
                          setDialogState(() {
                            feedback = e.displayMessage;
                            isError = true;
                          });
                        } catch (_) {
                          setDialogState(() {
                            feedback =
                                'Não foi possível enviar a solicitação agora.';
                            isError = true;
                          });
                        } finally {
                          setDialogState(() => sending = false);
                        }
                      },
                child: sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.branco,
                        ),
                      )
                    : const Text('Enviar'),
              ),
            ],
          );
        },
      ),
    );
    recoveryEmail.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String querySuffix = widget.redirectTo != null
        ? '?redirectTo=${Uri.encodeQueryComponent(widget.redirectTo!)}'
        : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Entrar'),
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
                        'Entrar',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.roxoEscuro,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Acesse sua conta!', style: text.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Está buscando apoio? Você não precisa de conta, mas pode criar uma para guardar serviços e voluntárias em Meu apoio.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => context.go(AppRoutes.inicio),
                      child: const Text('Acessar direto sem conta →'),
                    ),
                    const SizedBox(height: 18),
                    if (widget.passwordResetSuccess) ...<Widget>[
                      const StatusBanner(
                        key: Key('login_reset_success_banner'),
                        type: StatusBannerType.success,
                        title:
                            'Senha redefinida com sucesso! Entre com sua nova senha.',
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      key: const Key('login_email_input'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const <String>[AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        hintText: 'seu@email.com',
                      ),
                      validator: AuthValidators.email,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('login_password_input'),
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      autofillHints: const <String>[AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        hintText: 'Sua senha',
                        suffixIcon: IconButton(
                          tooltip:
                              _obscurePassword ? 'Mostrar senha' : 'Ocultar senha',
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
                      validator: AuthValidators.loginPassword,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        key: const Key('login_forgot_password_btn'),
                        onPressed: _showForgotPasswordDialog,
                        child: const Text('Esqueceu a senha?'),
                      ),
                    ),
                    if (_errorMessage != null) ...<Widget>[
                      StatusBanner(
                        key: const Key('login_error_banner'),
                        type: StatusBannerType.error,
                        title: _errorMessage!,
                      ),
                      const SizedBox(height: 14),
                    ],
                    AppCoralButton(
                      key: const Key('login_submit_button'),
                      label: 'Continuar',
                      isLoading: _isSubmitting,
                      fullWidth: true,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 12),
                    AppOutlineButton(
                      key: const Key('login_go_register_user'),
                      label: 'Criar conta (Meu apoio)',
                      fullWidth: true,
                      onPressed: () =>
                          context.push('${AppRoutes.cadastroUsuaria}$querySuffix'),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: TextButton(
                        key: const Key('login_go_register_volunteer'),
                        onPressed: () =>
                            context.push(AppRoutes.cadastroVoluntaria),
                        child: const Text(
                          'É profissional e quer ajudar? Seja voluntária',
                        ),
                      ),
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
