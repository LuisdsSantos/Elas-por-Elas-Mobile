import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Modelo de guia educativo offline para profissionais voluntárias (US-08.5).
class VolunteerGuide {
  const VolunteerGuide({
    required this.title,
    required this.summary,
    required this.color,
    required this.bullets,
    this.footerNote,
  });

  final String title;
  final String summary;
  final Color color;
  final List<String> bullets;
  final String? footerNote;
}

/// Os 5 guias oficiais migrados de `js/painel.js`, 100% disponíveis offline.
class VolunteerGuidesCatalog {
  const VolunteerGuidesCatalog._();

  static const List<VolunteerGuide> all = <VolunteerGuide>[
    VolunteerGuide(
      title: 'Primeiro acolhimento',
      summary: 'Como receber o primeiro contato com escuta e respeito.',
      color: AppColors.catCentroReferencia,
      bullets: <String>[
        'Escute sem julgar e acredite no que ela conta.',
        'Não peça detalhes do que aconteceu. Ela fala o que quiser, quando quiser.',
        'Pergunte se ela está segura agora e se este é um bom momento para conversar.',
        'Combine uma forma segura de contato: horários, se pode receber mensagens e se alguém tem acesso ao celular dela.',
        'Respeite as decisões dela, mesmo que sejam diferentes do que você faria.',
        'Não prometa o que não pode cumprir.',
      ],
    ),
    VolunteerGuide(
      title: 'Encaminhar para a rede',
      summary: 'Qual serviço indicar em cada situação.',
      color: AppColors.catDefensoria,
      bullets: <String>[
        '190 · Polícia Militar: perigo imediato.',
        '180 · Central de Atendimento à Mulher: orientação e denúncia, 24h e gratuito.',
        'Delegacia da Mulher: registro de ocorrência e pedido de medidas protetivas.',
        'Centro de referência da mulher: acompanhamento psicológico, social e jurídico.',
        'Defensoria Pública: assistência jurídica gratuita.',
        'CRAS / CREAS: benefícios e proteção social.',
        '192 · SAMU: emergência de saúde · 188 · CVV: apoio emocional 24h.',
      ],
      footerNote:
          'Use o mapa do Elas por Elas para encontrar o endereço do serviço mais perto dela.',
    ),
    VolunteerGuide(
      title: 'Código de conduta',
      summary: 'Compromissos de toda voluntária da rede.',
      color: AppColors.catDelegacia,
      bullets: <String>[
        'O atendimento é gratuito. Não cobre nem ofereça serviços pagos depois.',
        'Sigilo: não compartilhe nada do que ela contar, nem com outras voluntárias.',
        'Não registre relatos na plataforma. O Elas por Elas não guarda histórias.',
        'Atue dentro da sua profissão e siga o código de ética do seu conselho.',
        'Não leve conversas da roda de conversa para o privado.',
      ],
    ),
    VolunteerGuide(
      title: 'Moderar a roda',
      summary: 'O que remover e como agir em alertas.',
      color: AppColors.catAssistencia,
      bullets: <String>[
        'Remova mensagens com dados pessoais (telefone, endereço, nomes de terceiros).',
        'Remova pedidos de contato privado, julgamentos, propaganda, links ou conteúdo ofensivo.',
        'Em alertas de risco: responda com acolhimento, reforce o 188 (CVV) e, em perigo, o 190.',
        'Nunca tente resolver situações de risco agudo sozinha pelo privado.',
      ],
    ),
    VolunteerGuide(
      title: 'Cuidando de quem cuida',
      summary: 'Seu bem-estar também importa.',
      color: AppColors.catSaude,
      bullets: <String>[
        'Defina quantos atendimentos você consegue manter por semana.',
        'Use o botão de disponibilidade para fazer pausas sem culpa.',
        'Converse com colegas da sua área sobre casos difíceis, sem identificar ninguém.',
        'Se perceber cansaço intenso, procure apoio para você também.',
      ],
    ),
  ];
}
