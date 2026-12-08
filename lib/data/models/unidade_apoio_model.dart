import 'tipo_servico_model.dart';

/// Modelo de unidade de apoio alinhado a `UnidadeApoioDtos.Response`.
class UnidadeApoioModel {
  const UnidadeApoioModel({
    required this.id,
    required this.nome,
    required this.cidade,
    required this.ativa,
    required this.servicos,
    required this.modalidades,
    this.descricao,
    this.bairro,
    this.endereco,
    this.telefone,
    this.site,
    this.verificadoEm,
    this.criadoEm,
    this.categoria,
    this.horarioFuncionamento,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String nome;
  final String? descricao;
  final String cidade;
  final String? bairro;
  final String? endereco;
  final String? telefone;
  final String? site;
  final bool ativa;
  final DateTime? verificadoEm;
  final DateTime? criadoEm;
  final List<TipoServicoModel> servicos;
  final String? categoria;
  final String? horarioFuncionamento;
  final List<String> modalidades;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;

  /// Resolve a categoria de mapa seguindo a mesma regra de fallback de `api.js`.
  String get resolvedCategory {
    const Set<String> known = <String>{
      'DELEGACIA',
      'CENTRO_REFERENCIA',
      'DEFENSORIA',
      'SAUDE',
      'ASSISTENCIA',
    };
    if (categoria != null && known.contains(categoria)) {
      return categoria!;
    }
    final Set<String> codes = servicos.map((s) => s.codigo).toSet();
    if (codes.contains('DELEGACIA')) return 'DELEGACIA';
    if (codes.contains('SAUDE_MULHER')) return 'SAUDE';
    if (codes.contains('JURIDICO')) return 'DEFENSORIA';
    if (codes.contains('ASSISTENCIA_SOCIAL')) return 'ASSISTENCIA';
    return 'CENTRO_REFERENCIA';
  }

  factory UnidadeApoioModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawServices =
        (json['servicos'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> rawModes =
        (json['modalidades'] as List<dynamic>?) ?? <dynamic>[];

    return UnidadeApoioModel(
      id: json['id'] as String,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String?,
      cidade: json['cidade'] as String,
      bairro: json['bairro'] as String?,
      endereco: json['endereco'] as String?,
      telefone: json['telefone'] as String?,
      site: json['site'] as String?,
      ativa: (json['ativa'] as bool?) ?? true,
      verificadoEm: json['verificadoEm'] != null
          ? DateTime.tryParse(json['verificadoEm'] as String)
          : null,
      criadoEm: json['criadoEm'] != null
          ? DateTime.tryParse(json['criadoEm'] as String)
          : null,
      servicos: rawServices
          .cast<Map<String, dynamic>>()
          .map<TipoServicoModel>(TipoServicoModel.fromJson)
          .toList(),
      categoria: json['categoria'] as String?,
      horarioFuncionamento: json['horarioFuncionamento'] as String?,
      modalidades: rawModes.map<String>((dynamic e) => e.toString()).toList(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'cidade': cidade,
      'bairro': bairro,
      'endereco': endereco,
      'telefone': telefone,
      'site': site,
      'ativa': ativa,
      'verificadoEm': verificadoEm?.toIso8601String(),
      'criadoEm': criadoEm?.toIso8601String(),
      'servicos': servicos.map((s) => s.toJson()).toList(),
      'categoria': categoria,
      'horarioFuncionamento': horarioFuncionamento,
      'modalidades': modalidades,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
