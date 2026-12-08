import 'tipo_servico_model.dart';

/// Vínculo resumido de unidade retornado dentro de `ProfissionalDtos.Response`.
class ProfissionalUnidadeModel {
  const ProfissionalUnidadeModel({
    required this.id,
    required this.nome,
    required this.cidade,
    this.bairro,
  });

  final String id;
  final String nome;
  final String cidade;
  final String? bairro;

  factory ProfissionalUnidadeModel.fromJson(Map<String, dynamic> json) {
    return ProfissionalUnidadeModel(
      id: json['id'] as String,
      nome: json['nome'] as String,
      cidade: json['cidade'] as String,
      bairro: json['bairro'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'nome': nome,
      'cidade': cidade,
      'bairro': bairro,
    };
  }
}

/// Modelo de profissional voluntária alinhado a `ProfissionalDtos.Response`.
class ProfissionalModel {
  const ProfissionalModel({
    required this.id,
    required this.tipoServicoId,
    required this.tipoServico,
    required this.nome,
    required this.modalidades,
    required this.servicos,
    required this.status,
    required this.ativa,
    required this.unidades,
    this.telefone,
    this.area,
    this.profissao,
    this.registroProfissional,
    this.biografia,
    this.cidadeUf,
    this.bairro,
    this.endereco,
    this.disponibilidade,
    this.verificadoEm,
    this.criadoEm,
  });

  final String id;
  final String tipoServicoId;
  final String tipoServico;
  final String nome;
  final String? telefone;
  final String? area;
  final String? profissao;
  final String? registroProfissional;
  final String? biografia;
  final String? cidadeUf;
  final String? bairro;
  final String? endereco;
  final List<String> modalidades;
  final String? disponibilidade;
  final List<TipoServicoModel> servicos;
  final String status;
  final bool ativa;
  final DateTime? verificadoEm;
  final DateTime? criadoEm;
  final List<ProfissionalUnidadeModel> unidades;

  String get municipio => (cidadeUf ?? '').split(',').first.trim();

  bool get isApproved => status == 'APROVADA' || verificadoEm != null;

  factory ProfissionalModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawModes =
        (json['modalidades'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> rawServices =
        (json['servicos'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> rawUnits =
        (json['unidades'] as List<dynamic>?) ?? <dynamic>[];

    return ProfissionalModel(
      id: json['id'] as String,
      tipoServicoId: json['tipoServicoId'] as String,
      tipoServico: json['tipoServico'] as String,
      nome: json['nome'] as String,
      telefone: json['telefone'] as String?,
      area: json['area'] as String?,
      profissao: json['profissao'] as String?,
      registroProfissional: json['registroProfissional'] as String?,
      biografia: json['biografia'] as String?,
      cidadeUf: json['cidadeUf'] as String?,
      bairro: json['bairro'] as String?,
      endereco: json['endereco'] as String?,
      modalidades: rawModes.map<String>((dynamic e) => e.toString()).toList(),
      disponibilidade: json['disponibilidade'] as String?,
      servicos: rawServices
          .cast<Map<String, dynamic>>()
          .map<TipoServicoModel>(TipoServicoModel.fromJson)
          .toList(),
      status: (json['status'] as String?) ?? 'EM_ANALISE',
      ativa: (json['ativa'] as bool?) ?? true,
      verificadoEm: json['verificadoEm'] != null
          ? DateTime.tryParse(json['verificadoEm'] as String)
          : null,
      criadoEm: json['criadoEm'] != null
          ? DateTime.tryParse(json['criadoEm'] as String)
          : null,
      unidades: rawUnits
          .cast<Map<String, dynamic>>()
          .map<ProfissionalUnidadeModel>(ProfissionalUnidadeModel.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'tipoServicoId': tipoServicoId,
      'tipoServico': tipoServico,
      'nome': nome,
      'telefone': telefone,
      'area': area,
      'profissao': profissao,
      'registroProfissional': registroProfissional,
      'biografia': biografia,
      'cidadeUf': cidadeUf,
      'bairro': bairro,
      'endereco': endereco,
      'modalidades': modalidades,
      'disponibilidade': disponibilidade,
      'servicos': servicos.map((s) => s.toJson()).toList(),
      'status': status,
      'ativa': ativa,
      'verificadoEm': verificadoEm?.toIso8601String(),
      'criadoEm': criadoEm?.toIso8601String(),
      'unidades': unidades.map((u) => u.toJson()).toList(),
    };
  }
}
