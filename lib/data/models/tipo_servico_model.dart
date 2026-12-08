/// Categoria de serviço retornada por `GET /api/v1/tipos-servico`.
class TipoServicoModel {
  const TipoServicoModel({
    required this.id,
    required this.codigo,
    required this.nome,
    this.descricao,
  });

  final String id;
  final String codigo;
  final String nome;
  final String? descricao;

  factory TipoServicoModel.fromJson(Map<String, dynamic> json) {
    return TipoServicoModel(
      id: json['id'] as String,
      codigo: json['codigo'] as String,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'codigo': codigo,
      'nome': nome,
      'descricao': descricao,
    };
  }
}
