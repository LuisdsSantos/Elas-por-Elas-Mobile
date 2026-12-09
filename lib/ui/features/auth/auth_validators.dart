import 'package:flutter/services.dart';

/// Validadores de formulário alinhados a `js/auth.js`.
class AuthValidators {
  const AuthValidators._();

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? requiredText(String? value, {String message = 'Preencha este campo.'}) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? fullName(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Preencha este campo.';
    if (v.length < 3) return 'Digite seu nome completo.';
    return null;
  }

  static String? email(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Preencha este campo.';
    if (!_emailRegex.hasMatch(v)) {
      return 'Digite um e-mail válido, como nome@email.com.';
    }
    return null;
  }

  static String? phone(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Preencha este campo.';
    final String digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return 'Digite o telefone com DDD.';
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Preencha este campo.';
    return null;
  }

  static String? newPassword(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return 'Preencha este campo.';
    if (v.length < 8) {
      return 'A senha precisa ter pelo menos 8 caracteres.';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Use letras e números na senha.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Preencha este campo.';
    if (value != original) return 'As senhas não são iguais.';
    return null;
  }
}

/// Máscara brasileira para telefone fixo ou celular: `(81) 90000-0000`.
class BrPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 11) {
      digits = digits.substring(0, 11);
    }

    String formatted = digits;
    if (digits.length > 6) {
      formatted =
          '(${digits.substring(0, 2)}) ${digits.substring(2, digits.length - 4)}-${digits.substring(digits.length - 4)}';
    } else if (digits.length > 2) {
      formatted = '(${digits.substring(0, 2)}) ${digits.substring(2)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
