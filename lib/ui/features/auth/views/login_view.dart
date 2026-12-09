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
  });

  final String? redirectTo;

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

  void _showForgotPasswordInfo() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Recuperação de senha'),
        content: const Text(
          'A recuperação automática de senha por e-mail ainda está sendo '
          'preparada no servidor. Se precisar de ajuda com sua conta de voluntária, '
          'fale com a coordenação do Elas por Elas.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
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
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => context.go(AppRoutes.inicio),
                      child: const Text('Acessar direto sem conta →'),
                    ),
                    const SizedBox(height: 18),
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
                        onPressed: _showForgotPasswordInfo,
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
