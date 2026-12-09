import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../../domain/models/user_session.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/quick_exit_button.dart';
import '../../../core/widgets/status_banner.dart';
import '../auth_validators.dart';

/// Cadastro de usuária comum (`ROLE_USER` — US-07.2).
class RegisterUserView extends StatefulWidget {
  const RegisterUserView({
    super.key,
    this.redirectTo,
  });

  final String? redirectTo;

  @override
  State<RegisterUserView> createState() => _RegisterUserViewState();
}

class _RegisterUserViewState extends State<RegisterUserView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  String? _selectedMunicipio;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final UserSession session =
          await context.read<AuthRepository>().registerUser(
                nome: _nameController.text,
                email: _emailController.text,
                senha: _passwordController.text,
                municipio: _selectedMunicipio,
              );
      if (!mounted) return;
      final String destination = AppRouter.resolvePostLoginDestination(
        role: session.user.role,
        redirectTo: widget.redirectTo,
      );
      context.go(destination);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.displayMessage);
    } catch (_) {
      setState(() {
        _errorMessage = 'Não foi possível criar sua conta agora.';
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
    final List<String> cities =
        SupportCatalog.bairrosPorMunicipio.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar conta'),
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
                    Text('Crie sua conta!', style: text.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Com uma conta você guarda serviços e voluntárias em Meu apoio. '
                      'Não pedimos documentos.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      key: const Key('reg_user_name'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        hintText: 'Como podemos te chamar?',
                      ),
                      validator: AuthValidators.fullName,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reg_user_email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        hintText: 'seu@email.com',
                      ),
                      validator: AuthValidators.email,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedMunicipio,
                      decoration: const InputDecoration(
                        labelText: 'Município (opcional)',
                      ),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Prefiro não informar'),
                        ),
                        ...cities.map(
                          (String city) => DropdownMenuItem<String?>(
                            value: city,
                            child: Text(city),
                          ),
                        ),
                      ],
                      onChanged: (String? value) =>
                          setState(() => _selectedMunicipio = value),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reg_user_password'),
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Senha',
                        helperText:
                            'Use pelo menos 8 caracteres, com letras e números.',
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Mostrar senha'
                              : 'Ocultar senha',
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
                      key: const Key('reg_user_confirm'),
                      controller: _confirmController,
                      obscureText: _obscureConfirm,
                      decoration: InputDecoration(
                        labelText: 'Confirmar senha',
                        suffixIcon: IconButton(
                          tooltip: _obscureConfirm
                              ? 'Mostrar confirmação de senha'
                              : 'Ocultar confirmação de senha',
                          onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (String? value) =>
                          AuthValidators.confirmPassword(
                        value,
                        _passwordController.text,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_errorMessage != null) ...<Widget>[
                      StatusBanner(
                        type: StatusBannerType.error,
                        title: _errorMessage!,
                      ),
                      const SizedBox(height: 14),
                    ],
                    AppCoralButton(
                      key: const Key('reg_user_submit'),
                      label: 'Criar conta',
                      isLoading: _isSubmitting,
                      fullWidth: true,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () => context.pop(),
                        child: const Text('Já tem uma conta? Acessar'),
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            context.pushReplacement(AppRoutes.cadastroVoluntaria),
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
