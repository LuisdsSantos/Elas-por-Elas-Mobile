import '../models/tipo_servico_model.dart';
import '../models/unidade_apoio_model.dart';

/// Catálogo embutido dos 8 pontos de apoio públicos de referência em Pernambuco,
/// espelhado de `V4__seed_unidades_apoio.sql` (08/12/2026).
///
/// Utilizado apenas como fallback de emergência quando o aplicativo é aberto
/// pela primeira vez sem conexão com o servidor e sem cache prévio.
class PernambucoReferenceUnits {
  const PernambucoReferenceUnits._();

  static const TipoServicoModel _sDelegacia = TipoServicoModel(
    id: 'ref-delegacia',
    codigo: 'DELEGACIA',
    nome: 'Delegacia especializada',
  );
  static const TipoServicoModel _sViolencia = TipoServicoModel(
    id: 'ref-violencia',
    codigo: 'VIOLENCIA_DOMESTICA',
    nome: 'Apoio à vítima de violência doméstica',
  );
  static const TipoServicoModel _sPsico = TipoServicoModel(
    id: 'ref-psico',
    codigo: 'PSICOLOGICO',
    nome: 'Atendimento psicológico',
  );
  static const TipoServicoModel _sJuridico = TipoServicoModel(
    id: 'ref-juridico',
    codigo: 'JURIDICO',
    nome: 'Atendimento jurídico',
  );
  static const TipoServicoModel _sAssistencia = TipoServicoModel(
    id: 'ref-assistencia',
    codigo: 'ASSISTENCIA_SOCIAL',
    nome: 'Assistência social',
  );
  static const TipoServicoModel _sSaude = TipoServicoModel(
    id: 'ref-saude',
    codigo: 'SAUDE_MULHER',
    nome: 'Saúde da mulher',
  );
  static const TipoServicoModel _sFinanceiro = TipoServicoModel(
    id: 'ref-financeiro',
    codigo: 'APOIO_FINANCEIRO',
    nome: 'Apoio financeiro',
  );

  static const List<UnidadeApoioModel> all = <UnidadeApoioModel>[
    UnidadeApoioModel(
      id: 'v4-deam-santo-amaro',
      nome:
          'Delegacia Especializada de Atendimento à Mulher (DEAM Santo Amaro)',
      descricao:
          'Registro de ocorrência, investigação e pedido de medidas protetivas. Atendimento 24 horas.',
      cidade: 'Recife',
      bairro: 'Santo Amaro',
      endereco: 'Praça do Campo Santo, s/n',
      telefone: '(81) 3184-3352',
      site: 'https://www.policiacivil.pe.gov.br',
      ativa: true,
      servicos: <TipoServicoModel>[_sDelegacia, _sViolencia],
      categoria: 'DELEGACIA',
      horarioFuncionamento: '24 horas',
      modalidades: <String>['PRESENCIAL', 'TELEFONE'],
      latitude: -8.0482,
      longitude: -34.8786,
    ),
    UnidadeApoioModel(
      id: 'v4-crm-clarice-lispector',
      nome: 'Centro de Referência Clarice Lispector',
      descricao:
          'Acolhimento, acompanhamento psicológico, assistência social e orientação jurídica gratuita.',
      cidade: 'Recife',
      bairro: 'Boa Vista',
      endereco: 'Rua Bernardo Guimarães, 470',
      telefone: '(81) 3355-3008',
      site: 'https://www2.recife.pe.gov.br',
      ativa: true,
      servicos: <TipoServicoModel>[
        _sPsico,
        _sAssistencia,
        _sJuridico,
        _sViolencia,
      ],
      categoria: 'CENTRO_REFERENCIA',
      horarioFuncionamento: 'Seg a sex, 8h às 17h',
      modalidades: <String>['PRESENCIAL', 'TELEFONE', 'WHATSAPP'],
      latitude: -8.0597,
      longitude: -34.8893,
    ),
    UnidadeApoioModel(
      id: 'v4-defensoria-nudem',
      nome: 'Defensoria Pública — Núcleo de Defesa da Mulher (NUDEM)',
      descricao:
          'Orientação jurídica gratuita, divórcio, guarda, pensão alimentícia e acompanhamento de medidas protetivas.',
      cidade: 'Recife',
      bairro: 'Boa Vista',
      endereco: 'Av. Manoel Borba, 640',
      telefone: '(81) 3182-3700',
      site: 'https://www.defensoria.pe.def.br',
      ativa: true,
      servicos: <TipoServicoModel>[_sJuridico, _sViolencia],
      categoria: 'DEFENSORIA',
      horarioFuncionamento: 'Seg a sex, 8h às 14h',
      modalidades: <String>['PRESENCIAL', 'TELEFONE'],
      latitude: -8.0628,
      longitude: -34.8838,
    ),
    UnidadeApoioModel(
      id: 'v4-hospital-mulher-recife',
      nome: 'Hospital da Mulher do Recife Dra. Mercês Pontes Cunha',
      descricao:
          'Atendimento de saúde da mulher, acolhimento multidisciplinar e urgência ginecológica e obstétrica.',
      cidade: 'Recife',
      bairro: 'Curado',
      endereco: 'BR-101 Sul, Km 73',
      telefone: '(81) 2011-0100',
      site: 'https://www2.recife.pe.gov.br',
      ativa: true,
      servicos: <TipoServicoModel>[_sSaude, _sPsico],
      categoria: 'SAUDE',
      horarioFuncionamento: '24 horas',
      modalidades: <String>['PRESENCIAL', 'TELEFONE'],
      latitude: -8.0751,
      longitude: -34.9616,
    ),
    UnidadeApoioModel(
      id: 'v4-cras-boa-viagem',
      nome: 'CRAS Boa Viagem',
      descricao:
          'Cadastro em benefícios sociais, programas de transferência de renda e encaminhamento para a rede de proteção.',
      cidade: 'Recife',
      bairro: 'Boa Viagem',
      endereco: 'Rua Barão de Souza Leão, 425',
      telefone: '(81) 3355-4321',
      site: 'https://www2.recife.pe.gov.br',
      ativa: true,
      servicos: <TipoServicoModel>[_sAssistencia, _sFinanceiro],
      categoria: 'ASSISTENCIA',
      horarioFuncionamento: 'Seg a sex, 8h às 17h',
      modalidades: <String>['PRESENCIAL', 'TELEFONE'],
      latitude: -8.1219,
      longitude: -34.9006,
    ),
    UnidadeApoioModel(
      id: 'v4-ceam-olinda',
      nome: 'Centro Especializado de Atendimento à Mulher Márcia Dangremon',
      descricao:
          'Acolhimento psicossocial, escuta qualificada e orientação jurídica para mulheres em situação de violência.',
      cidade: 'Olinda',
      bairro: 'Bairro Novo',
      endereco: 'Rua Maria Ramos, 131',
      telefone: '(81) 3429-2707',
      site: 'https://www.olinda.pe.gov.br',
      ativa: true,
      servicos: <TipoServicoModel>[
        _sPsico,
        _sAssistencia,
        _sJuridico,
        _sViolencia,
      ],
      categoria: 'CENTRO_REFERENCIA',
      horarioFuncionamento: 'Seg a sex, 8h às 17h',
      modalidades: <String>['PRESENCIAL', 'TELEFONE', 'WHATSAPP'],
      latitude: -7.9971,
      longitude: -34.8414,
    ),
    UnidadeApoioModel(
      id: 'v4-deam-jaboatao',
      nome: 'Delegacia Especializada de Atendimento à Mulher de Jaboatão',
      descricao:
          'Registro de boletim de ocorrência e solicitação de medidas protetivas de urgência.',
      cidade: 'Jaboatão dos Guararapes',
      bairro: 'Prazeres',
      endereco: 'Estrada da Batalha, s/n',
      telefone: '(81) 3184-3445',
      site: 'https://www.policiacivil.pe.gov.br',
      ativa: true,
      servicos: <TipoServicoModel>[_sDelegacia, _sViolencia],
      categoria: 'DELEGACIA',
      horarioFuncionamento: 'Seg a sex, 8h às 18h',
      modalidades: <String>['PRESENCIAL', 'TELEFONE'],
      latitude: -8.1617,
      longitude: -34.9182,
    ),
    UnidadeApoioModel(
      id: 'v4-crm-caruaru',
      nome: 'Centro de Referência da Mulher Maria Bonita',
      descricao:
          'Atendimento psicológico, social e encaminhamento para a rede de proteção no Agreste.',
      cidade: 'Caruaru',
      bairro: 'Maurício de Nassau',
      endereco: 'Rua José Mariano, 120',
      telefone: '(81) 3727-0210',
      site: 'https://caruaru.pe.gov.br',
      ativa: true,
      servicos: <TipoServicoModel>[_sPsico, _sAssistencia, _sViolencia],
      categoria: 'CENTRO_REFERENCIA',
      horarioFuncionamento: 'Seg a sex, 8h às 17h',
      modalidades: <String>['PRESENCIAL', 'TELEFONE'],
      latitude: -8.2736,
      longitude: -35.9739,
    ),
  ];
}
