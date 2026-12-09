import '../../data/models/profissional_model.dart';
import '../../data/models/unidade_apoio_model.dart';
import '../constants/support_catalog.dart';

/// Tipo de destino retornado na busca unificada (triagem / favoritos).
enum SupportDestinationType { unidade, profissional }

/// Modelo de domínio unificado para exibição de resultados (Unidades + Voluntárias),
/// alinhado aos adaptadores `adaptarUnidade` e `adaptarProfissional` de `js/api.js`.
class SupportResultItem {
  const SupportResultItem({
    required this.id,
    required this.type,
    required this.nome,
    required this.municipio,
    required this.bairro,
    required this.telefone,
    required this.descricao,
    required this.servicosCodigos,
    required this.modalidades,
    this.endereco,
    this.registroProfissional,
    this.verificadoEm,
    this.categoriaPosto,
    this.horarioFuncionamento,
    this.latitude,
    this.longitude,
    this.area,
    this.profissao,
    this.disponibilidade,
  });

  final String id;
  final SupportDestinationType type;
  final String nome;
  final String municipio;
  final String bairro;
  final String? endereco;
  final String telefone;
  final String descricao;
  final List<String> servicosCodigos;
  final List<String> modalidades;
  final String? registroProfissional;
  final DateTime? verificadoEm;
  final String? categoriaPosto;
  final String? horarioFuncionamento;
  final double? latitude;
  final double? longitude;
  final String? area;
  final String? profissao;
  final String? disponibilidade;

  bool get isUnit => type == SupportDestinationType.unidade;
  bool get hasWhatsApp => modalidades.contains('WHATSAPP');
  bool get hasCoordinates => latitude != null && longitude != null;

  String get displayLocation {
    if (endereco != null && endereco!.trim().isNotEmpty) {
      final String bairroText = bairro.isNotEmpty ? ' · $bairro' : '';
      return '${endereco!.trim()}$bairroText, $municipio';
    }
    return 'Atendimento à distância · $municipio';
  }

  factory SupportResultItem.fromUnit(UnidadeApoioModel unit) {
    final List<String> validModes = unit.modalidades
        .where(SupportCatalog.modalidades.containsKey)
        .toList();

    return SupportResultItem(
      id: unit.id,
      type: SupportDestinationType.unidade,
      nome: unit.nome,
      municipio: unit.cidade,
      bairro: unit.bairro ?? '',
      endereco: unit.endereco ?? 'Endereço não informado',
      telefone: unit.telefone ?? '',
      descricao: unit.descricao ?? '',
      servicosCodigos: unit.servicos.map((s) => s.codigo).toList(),
      modalidades: validModes.isNotEmpty
          ? validModes
          : const <String>['PRESENCIAL', 'TELEFONE'],
      verificadoEm: unit.verificadoEm ?? unit.criadoEm,
      categoriaPosto: unit.resolvedCategory,
      horarioFuncionamento: unit.horarioFuncionamento ?? 'Consulte por telefone',
      latitude: unit.latitude,
      longitude: unit.longitude,
    );
  }

  factory SupportResultItem.fromVolunteer(ProfissionalModel prof) {
    final List<String> validModes = prof.modalidades
        .where(SupportCatalog.modalidades.containsKey)
        .toList();

    return SupportResultItem(
      id: prof.id,
      type: SupportDestinationType.profissional,
      nome: prof.nome,
      municipio: prof.municipio,
      bairro: prof.bairro ?? '',
      endereco: prof.endereco,
      telefone: prof.telefone ?? '',
      descricao: prof.biografia ?? '',
      servicosCodigos: prof.servicos.map((s) => s.codigo).toList(),
      modalidades: validModes,
      registroProfissional: prof.registroProfissional,
      verificadoEm: prof.verificadoEm,
      area: prof.area,
      profissao: prof.profissao ?? SupportCatalog.areaLabel(prof.area),
      disponibilidade: prof.disponibilidade ?? 'A combinar',
    );
  }
}
