import '../constants/support_catalog.dart';
import '../models/support_result_item.dart';
import '../models/triage_models.dart';

/// Resultado da filtragem geográfica após a triagem.
class TriageSearchOutput {
  const TriageSearchOutput({
    required this.items,
    required this.matchesInNeighborhood,
    required this.summary,
  });

  final List<SupportResultItem> items;
  final int matchesInNeighborhood;
  final String summary;
}

/// Motor puro da árvore de decisão do Elas por Elas (9 perguntas Sim/Não),
/// preservando 100% da lógica de `js/buscar.js`.
class TriageEngine {
  const TriageEngine._();

  static const String initialQuestionId = 'perigo';
  static const int maxSteps = 9;

  static const Map<String, TriageQuestion> questions = <String, TriageQuestion>{
    'perigo': TriageQuestion(
      id: 'perigo',
      texto: 'Você está em perigo agora ou com medo de que algo aconteça hoje?',
      ajuda: 'Se a resposta for sim, a primeira coisa é a sua segurança.',
      proximoSeSim: 'emergencia',
      proximoSeNao: 'violencia',
    ),
    'violencia': TriageQuestion(
      id: 'violencia',
      texto:
          'Você está passando ou já passou por alguma situação de violência?',
      ajuda:
          'Pode ser física, psicológica, sexual, patrimonial (controle do seu dinheiro ou dos seus objetos) ou moral (humilhações e ofensas).',
      proximoSeSim: 'ocorrencia',
      proximoSeNao: 'direitos',
    ),
    'ocorrencia': TriageQuestion(
      id: 'ocorrencia',
      texto:
          'Você quer registrar uma ocorrência ou pedir uma medida protetiva?',
      ajuda:
          'A medida protetiva é uma ordem da Justiça que obriga a pessoa a ficar longe de você.',
      proximoSeSim: 'delegacia',
      proximoSeNao: 'acolhimento',
    ),
    'acolhimento': TriageQuestion(
      id: 'acolhimento',
      texto:
          'Você gostaria de ter alguém para conversar e te orientar sobre os próximos passos?',
      ajuda:
          'Os centros de referência acolhem e orientam, sem obrigar você a denunciar.',
      proximoSeSim: 'centro',
      proximoSeNao: 'direitos',
    ),
    'direitos': TriageQuestion(
      id: 'direitos',
      texto:
          'Você tem dúvidas sobre seus direitos, como divórcio, guarda dos filhos ou pensão?',
      ajuda: 'Advogadas e a Defensoria Pública orientam de graça.',
      proximoSeSim: 'juridico',
      proximoSeNao: 'emocional',
    ),
    'emocional': TriageQuestion(
      id: 'emocional',
      texto:
          'Você sente que precisa de apoio para lidar com o que está sentindo?',
      ajuda:
          'Tristeza, ansiedade, medo ou cansaço que não passam também merecem cuidado.',
      proximoSeSim: 'psicologico',
      proximoSeNao: 'renda',
    ),
    'renda': TriageQuestion(
      id: 'renda',
      texto:
          'Você precisa de ajuda com renda, benefícios sociais ou moradia?',
      ajuda: 'Programas como o Bolsa Família e o aluguel social podem ajudar.',
      proximoSeSim: 'social',
      proximoSeNao: 'saude',
    ),
    'saude': TriageQuestion(
      id: 'saude',
      texto:
          'Você precisa de cuidados de saúde, como consulta, exames ou saúde sexual?',
      ajuda: 'Há serviços de saúde voltados para mulheres na rede pública.',
      proximoSeSim: 'saudeMulher',
      proximoSeNao: 'trabalho',
    ),
    'trabalho': TriageQuestion(
      id: 'trabalho',
      texto:
          'Você gostaria de apoio para conseguir trabalho ou voltar ao mercado?',
      ajuda: 'Voluntárias ajudam com currículo e preparação para entrevistas.',
      proximoSeSim: 'carreira',
      proximoSeNao: 'geral',
    ),
  };

  static const Map<String, TriageOutcome> outcomes = <String, TriageOutcome>{
    'emergencia': TriageOutcome(
      id: 'emergencia',
      titulo: 'Sua segurança vem primeiro',
      rotuloServico: 'delegacia da mulher',
      texto:
          'Ligue agora para o 190. Se puder, vá para um lugar seguro ou peça ajuda a alguém de confiança. Depois, a delegacia da mulher pode registrar a ocorrência e pedir uma medida protetiva.',
      tiposServico: <String>['DELEGACIA'],
      urgente: true,
    ),
    'delegacia': TriageOutcome(
      id: 'delegacia',
      titulo: 'Delegacia especializada',
      texto:
          'A delegacia da mulher registra a ocorrência e pede a medida protetiva. A Defensoria Pública e advogadas voluntárias podem te acompanhar de graça.',
      tiposServico: <String>['DELEGACIA', 'JURIDICO'],
    ),
    'centro': TriageOutcome(
      id: 'centro',
      titulo: 'Centro de referência da mulher',
      texto:
          'Um lugar para ser ouvida e orientada, com apoio psicológico, social e jurídico, no seu tempo e sem obrigação de denunciar.',
      tiposServico: <String>['VIOLENCIA_DOMESTICA', 'PSICOLOGICO'],
      excluirTipos: <String>['DELEGACIA'],
    ),
    'juridico': TriageOutcome(
      id: 'juridico',
      titulo: 'Orientação jurídica',
      texto:
          'A Defensoria Pública e advogadas voluntárias explicam seus direitos e os próximos passos, sem custo.',
      tiposServico: <String>['JURIDICO'],
      excluirTipos: <String>['DELEGACIA'],
    ),
    'psicologico': TriageOutcome(
      id: 'psicologico',
      titulo: 'Apoio psicológico',
      texto:
          'Psicólogas da rede e voluntárias oferecem escuta e acompanhamento gratuitos.',
      tiposServico: <String>['PSICOLOGICO'],
    ),
    'social': TriageOutcome(
      id: 'social',
      titulo: 'Assistência social',
      texto:
          'O CRAS e assistentes sociais ajudam a acessar benefícios, programas de renda e moradia.',
      tiposServico: <String>['ASSISTENCIA_SOCIAL', 'APOIO_FINANCEIRO'],
    ),
    'saudeMulher': TriageOutcome(
      id: 'saudeMulher',
      titulo: 'Saúde da mulher',
      texto:
          'Serviços de saúde e profissionais voluntárias orientam sobre consultas, exames e cuidados.',
      tiposServico: <String>['SAUDE_MULHER'],
    ),
    'carreira': TriageOutcome(
      id: 'carreira',
      titulo: 'Orientação profissional',
      texto:
          'Voluntárias ajudam com currículo, entrevistas e a volta ao mercado de trabalho.',
      tiposServico: <String>['ORIENTACAO_PROFISSIONAL'],
    ),
    'geral': TriageOutcome(
      id: 'geral',
      titulo: 'Acolhimento e orientação',
      texto:
          'Pelas suas respostas, um bom começo é uma conversa de orientação. O 180 atende 24 horas, de graça, e os serviços abaixo também podem te ouvir.',
      tiposServico: <String>['PSICOLOGICO', 'ASSISTENCIA_SOCIAL', 'JURIDICO'],
      excluirTipos: <String>['DELEGACIA'],
    ),
  };

  /// Filtra os serviços da rede pelo resultado da triagem, município e bairro
  /// (priorizando serviços no bairro informado no topo da lista).
  static TriageSearchOutput filterResults({
    required List<SupportResultItem> allItems,
    required TriageOutcome outcome,
    required String municipio,
    String? bairro,
  }) {
    final String municipioNorm = SupportCatalog.normalize(municipio);
    final List<SupportResultItem> inCity = allItems.where((SupportResultItem item) {
      final bool sameCity =
          SupportCatalog.normalize(item.municipio) == municipioNorm;
      final bool hasDesiredService = item.servicosCodigos
          .any((String code) => outcome.tiposServico.contains(code));
      final bool hasExcludedService = item.servicosCodigos
          .any((String code) => outcome.excluirTipos.contains(code));
      return sameCity && hasDesiredService && !hasExcludedService;
    }).toList();

    final String bairroTrim = (bairro ?? '').trim();
    final String bairroNorm = SupportCatalog.normalize(bairroTrim);

    List<SupportResultItem> ordered = inCity;
    int matchesInNeighborhood = 0;

    if (bairroNorm.isNotEmpty) {
      final List<SupportResultItem> near = inCity
          .where(
            (SupportResultItem item) =>
                SupportCatalog.normalize(item.bairro).contains(bairroNorm),
          )
          .toList();
      final List<SupportResultItem> others = inCity
          .where((SupportResultItem item) => !near.contains(item))
          .toList();
      ordered = <SupportResultItem>[...near, ...others];
      matchesInNeighborhood = near.length;
    }

    final String plural = ordered.length == 1 ? 'serviço' : 'serviços';
    String summary =
        '${ordered.length} $plural de ${outcome.resumoServico} em $municipio';

    if (bairroTrim.isNotEmpty && ordered.isNotEmpty) {
      summary += matchesInNeighborhood > 0
          ? ' · $matchesInNeighborhood no bairro $bairroTrim, mostrados primeiro'
          : ' · nenhum no bairro $bairroTrim, mostrando o restante do município';
    }

    return TriageSearchOutput(
      items: ordered,
      matchesInNeighborhood: matchesInNeighborhood,
      summary: summary,
    );
  }
}
