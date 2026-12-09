import 'package:intl/intl.dart';

/// Catálogo oficial de domínios e metadados do Elas por Elas (Pernambuco),
/// sincronizado com `js/dados-exemplo.js` e migration `V3__integracao_frontend.sql`.
class SupportCatalog {
  const SupportCatalog._();

  static const Map<String, String> tiposServico = <String, String>{
    'PSICOLOGICO': 'Atendimento psicológico',
    'JURIDICO': 'Atendimento jurídico',
    'ASSISTENCIA_SOCIAL': 'Assistência social',
    'SAUDE_MULHER': 'Saúde da mulher',
    'VIOLENCIA_DOMESTICA': 'Apoio à vítima de violência doméstica',
    'ORIENTACAO_PROFISSIONAL': 'Orientação profissional',
    'APOIO_FINANCEIRO': 'Apoio financeiro',
    'DELEGACIA': 'Delegacia especializada',
    'OUTROS': 'Outros',
  };

  static const Map<String, String> modalidades = <String, String>{
    'PRESENCIAL': 'Presencial',
    'ONLINE': 'Online',
    'TELEFONE': 'Telefone',
    'WHATSAPP': 'WhatsApp',
  };

  static const Map<String, String> categoriasPosto = <String, String>{
    'DELEGACIA': 'Delegacia',
    'CENTRO_REFERENCIA': 'Centro de referência',
    'DEFENSORIA': 'Defensoria',
    'SAUDE': 'Saúde',
    'ASSISTENCIA': 'Assistência social',
  };

  static const Map<String, String> areasVoluntaria = <String, String>{
    'PSICOLOGIA': 'Psicologia',
    'DIREITO': 'Direito',
    'SERVICO_SOCIAL': 'Serviço social',
    'SAUDE': 'Saúde',
    'CARREIRA': 'Carreira',
    'OUTRA': 'Outra',
  };

  static const Map<String, List<String>> bairrosPorMunicipio =
      <String, List<String>>{
    'Recife': <String>[
      'Boa Viagem',
      'Boa Vista',
      'Casa Amarela',
      'Santo Amaro',
      'Várzea',
      'Afogados',
      'Ibura',
      'Espinheiro',
      'Madalena',
      'Curado',
    ],
    'Olinda': <String>[
      'Bairro Novo',
      'Carmo',
      'Casa Caiada',
      'Rio Doce',
      'Peixinhos',
    ],
    'Jaboatão dos Guararapes': <String>[
      'Piedade',
      'Candeias',
      'Prazeres',
      'Cavaleiro',
    ],
    'Paulista': <String>['Centro', 'Janga', 'Maranguape'],
    'Caruaru': <String>['Centro', 'Maurício de Nassau', 'Salgado'],
    'Petrolina': <String>['Centro', 'Areia Branca', 'Cohab Massangano'],
  };

  static String serviceLabel(String code) => tiposServico[code] ?? code;

  static String modalityLabel(String code) => modalidades[code] ?? code;

  static String unitCategoryLabel(String code) =>
      categoriasPosto[code] ?? 'Centro de referência';

  static String areaLabel(String? code) =>
      areasVoluntaria[code] ?? 'Profissional voluntária';

  static String formatDateBr(DateTime? date) {
    if (date == null) return 'Data não informada';
    return DateFormat('dd/MM/yyyy').format(date.toLocal());
  }

  /// Normaliza texto removendo diacríticos comuns do português para busca
  /// sem sensibilidade a acentos ou caixa alta/baixa.
  static String normalize(String? input) {
    if (input == null || input.isEmpty) return '';
    const Map<String, String> replacements = <String, String>{
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ã': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'õ': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
      'ñ': 'n',
    };
    final StringBuffer buffer = StringBuffer();
    for (final String char in input.trim().toLowerCase().split('')) {
      buffer.write(replacements[char] ?? char);
    }
    return buffer.toString();
  }
}
