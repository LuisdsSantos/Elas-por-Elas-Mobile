/// Item salvo na lista Meu Apoio (`MeuApoioDtos.Response`).
class MeuApoioItemModel {
  const MeuApoioItemModel({
    required this.id,
    this.unidadeId,
    this.unidadeNome,
    this.profissionalId,
    this.profissionalNome,
    this.criadoEm,
  });

  final String id;
  final String? unidadeId;
  final String? unidadeNome;
  final String? profissionalId;
  final String? profissionalNome;
  final DateTime? criadoEm;

  bool get isUnit => unidadeId != null;

  String get targetId => unidadeId ?? profissionalId ?? '';

  String get displayName => unidadeNome ?? profissionalNome ?? '';

  factory MeuApoioItemModel.fromJson(Map<String, dynamic> json) {
    return MeuApoioItemModel(
      id: json['id'] as String,
      unidadeId: json['unidadeId'] as String?,
      unidadeNome: json['unidadeNome'] as String?,
      profissionalId: json['profissionalId'] as String?,
      profissionalNome: json['profissionalNome'] as String?,
      criadoEm: json['criadoEm'] != null
          ? DateTime.tryParse(json['criadoEm'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'unidadeId': unidadeId,
      'unidadeNome': unidadeNome,
      'profissionalId': profissionalId,
      'profissionalNome': profissionalNome,
      'criadoEm': criadoEm?.toIso8601String(),
    };
  }
}
