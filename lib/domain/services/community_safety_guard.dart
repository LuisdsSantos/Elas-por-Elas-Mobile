import 'package:material_ui/material_ui.dart';

/// Sinal de risco detectado em uma mensagem da Roda de Conversa (US-10.2).
enum CommunityRiskSignal {
  perigoAgora('PERIGO_AGORA'),
  riscoVida('RISCO_VIDA');

  const CommunityRiskSignal(this.apiValue);
  final String apiValue;

  static CommunityRiskSignal? fromApi(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final CommunityRiskSignal v in CommunityRiskSignal.values) {
      if (v.apiValue == raw.toUpperCase()) return v;
    }
    return null;
  }
}

/// Motor de segurança e proteção anti-PII da Roda de Conversa (US-10.1 / US-10.2),
/// alinhado às regras de `Elas-por-Elas-Front/js/chat.js`.
class CommunitySafetyGuard {
  const CommunitySafetyGuard._();

  static const List<String> nicknameSuggestions = <String>[
    'Brisa',
    'Margarida',
    'Lótus',
    'Hortênsia',
    'Camélia',
    'Íris',
    'Dália',
    'Gardênia',
    'Acácia',
    'Magnólia',
  ];

  static const List<String> reservedNicknames = <String>[
    'girassol',
    'lua',
    'orquídea',
    'maré',
    'estrela',
    'jasmim',
    'aurora',
    'violeta',
    'açucena',
  ];

  static const List<String> quickReplies = <String>[
    'Obrigada por dividir isso com a gente 💜',
    'Estou com você. Leva o tempo que precisar.',
    'Você foi muito forte em falar sobre isso.',
    'Você não está sozinha nessa.',
  ];

  static const List<String> reportReasons = <String>[
    'Pedido de contato pessoal',
    'Julgamento ou desrespeito',
    'Exposição de dados pessoais',
    'Propaganda ou golpe',
    'Outro motivo',
  ];

  static const List<String> rules = <String>[
    'Use apenas um apelido. Não compartilhe seu nome completo, telefone, e-mail, CPF ou endereço.',
    'Escute com acolhimento e sem julgamentos. Cada mulher tem o próprio tempo.',
    'Não divulgue informações de terceiros nem nomes ou escolas de crianças.',
    'É proibido pedir contato privado, cobrar por atendimento ou fazer propaganda.',
    'Se você estiver em perigo imediato, ligue 190 ou use a Saída Rápida no topo da tela.',
  ];

  static final List<RegExp> _piiPatterns = <RegExp>[
    RegExp(r'\(?\b\d{2}\)?\s?9?\d{4}[-\s]?\d{4}\b'),
    RegExp(r'[^\s@]+@[^\s@]+\.[^\s@]+'),
    RegExp(
      r'\b(rua|r\.|av\.?|avenida|travessa|tv\.|estrada|rodovia)\s+\S+',
      caseSensitive: false,
    ),
    RegExp(r'\b\d{3}\.?\d{3}\.?\d{3}-?\d{2}\b'),
  ];

  static final RegExp _longDigits = RegExp(r'\d{4,}');
  static final RegExp _moderationWord = RegExp(r'modera', caseSensitive: false);

  static final RegExp _dangerNowPattern = RegExp(
    r'(estou em perigo|ele est[aá] aqui|vai me bater|me amea[cç]ou agora|socorro)',
    caseSensitive: false,
  );

  static final RegExp _lifeRiskPattern = RegExp(
    r'(me matar|suic[ií]d|tirar (a )?minha vida|n[aã]o quero mais viver|acabar com tudo|me machucar)',
    caseSensitive: false,
  );

  static const List<Color> _avatarPalette = <Color>[
    Color(0xFF7B4FC4),
    Color(0xFF246B4C),
    Color(0xFFC2185B),
    Color(0xFFB9553F),
    Color(0xFF2F6FB0),
    Color(0xFF8E44AD),
  ];

  /// Retorna `true` se o texto contém telefone, e-mail, CPF ou endereço.
  static bool containsPersonalData(String text) {
    return _piiPatterns.any((RegExp pattern) => pattern.hasMatch(text));
  }

  /// Valida o apelido escolhido na entrada anônima (US-10.1).
  static String? validateNickname(String? raw) {
    final String value = (raw ?? '').trim();
    if (value.length < 2) {
      return 'Escolha um apelido com pelo menos 2 letras.';
    }
    if (value.length > 40) {
      return 'Use um apelido mais curto (até 40 caracteres).';
    }
    if (containsPersonalData(value) || _longDigits.hasMatch(value)) {
      return 'O apelido não pode ter telefone, e-mail ou números longos.';
    }
    if (_moderationWord.hasMatch(value) ||
        reservedNicknames.contains(value.toLowerCase())) {
      return 'Esse apelido já está em uso na roda. Escolha outro.';
    }
    return null;
  }

  /// Valida a mensagem antes do envio, bloqueando vazamento de PII.
  static String? validateMessage(String raw) {
    final String text = raw.trim();
    if (text.isEmpty) {
      return 'Escreva uma mensagem antes de enviar.';
    }
    if (containsPersonalData(text)) {
      return 'Por segurança, não envie telefone, e-mail, CPF ou endereço na roda. Edite a mensagem e tente de novo.';
    }
    return null;
  }

  /// Detecta sinais de perigo imediato (`190`) ou risco à vida (`188`).
  static CommunityRiskSignal? detectRisk(String text) {
    if (_dangerNowPattern.hasMatch(text)) {
      return CommunityRiskSignal.perigoAgora;
    }
    if (_lifeRiskPattern.hasMatch(text)) {
      return CommunityRiskSignal.riscoVida;
    }
    return null;
  }

  /// Cor determinística acessível para o avatar da participante.
  static Color colorForName(String name) {
    int hash = 0;
    for (final int unit in name.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return _avatarPalette[hash % _avatarPalette.length];
  }
}
