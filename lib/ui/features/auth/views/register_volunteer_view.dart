import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/services/api_exception.dart';
import '../../../../domain/constants/support_catalog.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/quick_exit_button.dart';
import '../../../core/widgets/status_banner.dart';
import '../auth_validators.dart';

/// Cadastro unificado de profissional voluntária (US-08.1 — `POST /auth/cadastro-voluntaria`).
class RegisterVolunteerView extends StatefulWidget {
  const RegisterVolunteerView({super.key});

  @override
  State<RegisterVolunteerView> createState() => _RegisterVolunteerViewState();
}

class _RegisterVolunteerViewState extends State<RegisterVolunteerView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _registryController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  String? _selectedArea;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _registryController.dispose();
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
      await context.read<AuthRepository>().registerVolunteer(
            nome: _nameController.text,
            email: _emailController.text,
            senha: _passwordController.text,
            telefone: _phoneController.text,
            area: _selectedArea!,
            registroProfissional: _registryController.text,
          );
      if (!mounted) return;
      context.go(AppRoutes.painelVoluntaria);
    } on ApiException catch (e) {
      setState(() => _errorMessage = e.displayMessage);
    } catch (_) {
      setState(() {
        _errorMessage = 'Não foi possível concluir o cadastro agora.';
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
        title: const Text('Seja voluntária'),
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
                        'Área da voluntária',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.roxoEscuro,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Seja voluntária!', style: text.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Crie sua conta para oferecer atendimento gratuito. Seu perfil só aparece na busca depois que o registro profissional for verificado.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      key: const Key('reg_vol_name'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nome completo',
                        hintText: 'Seu nome completo',
                      ),
                      validator: AuthValidators.fullName,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reg_vol_email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        hintText: 'seu@email.com',
                      ),
                      validator: AuthValidators.email,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reg_vol_phone'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: <TextInputFormatter>[
                        BrPhoneInputFormatter(),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Telefone de contato',
                        hintText: '(81) 90000-0000',
                        helperText:
                            'É o número que as mulheres vão usar para falar com você.',
                      ),
                      validator: AuthValidators.phone,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      key: const Key('reg_vol_area'),
                      initialValue: _selectedArea,
                      decoration: const InputDecoration(
                        labelText: 'Área de atuação',
                      ),
                      hint: const Text('Selecione'),
                      items: SupportCatalog.areasVoluntaria.entries
                          .map<DropdownMenuItem<String>>(
                            (MapEntry<String, String> entry) =>
                                DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                          )
                          .toList(),
                      onChanged: (String? value) =>
                          setState(() => _selectedArea = value),
                      validator: (String? value) => value == null
                          ? 'Escolha sua área de atuação.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reg_vol_registry'),
                      controller: _registryController,
                      decoration: const InputDecoration(
                        labelText: 'Registro profissional',
                        hintText: 'Ex.: CRP 02/12345 ou OAB/PE 12345',
                      ),
                      validator: (String? v) => AuthValidators.requiredText(
                        v,
                        message: 'Informe seu registro profissional.',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reg_vol_password'),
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
                      key: const Key('reg_vol_confirm'),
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
                      key: const Key('reg_vol_submit'),
                      label: 'Criar conta de voluntária',
                      isLoading: _isSubmitting,
                      fullWidth: true,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () => context.pushReplacement(AppRoutes.login),
                        child: const Text('Já tem uma conta? Acessar'),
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
