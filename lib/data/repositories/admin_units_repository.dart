import '../models/profissional_model.dart';
import '../models/tipo_servico_model.dart';
import '../models/unidade_apoio_model.dart';
import '../services/api_client.dart';
import 'support_network_repository.dart';

/// Payload de criação/atualização de unidade (`UnidadeApoioDtos.Request`).
class AdminUnitPayload {
  const AdminUnitPayload({
    required this.nome,
    required this.cidade,
    required this.tipoServicoIds,
    required this.modalidades,
    this.descricao,
    this.bairro,
    this.endereco,
    this.telefone,
    this.site,
    this.categoria,
    this.horarioFuncionamento,
    this.latitude,
    this.longitude,
  });

  final String nome;
  final String? descricao;
  final String cidade;
  final String? bairro;
  final String? endereco;
  final String? telefone;
  final String? site;
  final List<String> tipoServicoIds;
  final String? categoria;
  final String? horarioFuncionamento;
  final List<String> modalidades;
  final double? latitude;
  final double? longitude;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'nome': nome,
      'descricao': descricao,
      'cidade': cidade,
      'bairro': bairro,
      'endereco': endereco,
      'telefone': telefone,
      'site': site,
      'tipoServicoIds': tipoServicoIds,
      'categoria': categoria,
      'horarioFuncionamento': horarioFuncionamento,
      'modalidades': modalidades,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

/// Repositório administrativo de pontos de apoio (`/api/v1/unidades` e `/tipos-servico`).
class AdminUnitsRepository {
  AdminUnitsRepository({
    required ApiClient apiClient,
    required SupportNetworkRepository supportNetworkRepository,
  })  : _apiClient = apiClient,
        _supportNetworkRepository = supportNetworkRepository;

  final ApiClient _apiClient;
  final SupportNetworkRepository _supportNetworkRepository;

  Future<List<UnidadeApoioModel>> fetchUnits() async {
    final dynamic data = await _apiClient.get('/unidades');
    final List<UnidadeApoioModel> units = (data as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map<UnidadeApoioModel>(UnidadeApoioModel.fromJson)
        .toList()
      ..sort(
        (UnidadeApoioModel a, UnidadeApoioModel b) =>
            a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
      );
    return units;
  }

  Future<List<TipoServicoModel>> fetchServiceTypes() async {
    final dynamic data = await _apiClient.get('/tipos-servico');
    return (data as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map<TipoServicoModel>(TipoServicoModel.fromJson)
        .toList();
  }

  Future<UnidadeApoioModel> createUnit(AdminUnitPayload payload) async {
    final dynamic data = await _apiClient.post(
      '/unidades',
      body: payload.toJson(),
      authenticated: true,
    );
    _supportNetworkRepository.clearInMemoryCache();
    return UnidadeApoioModel.fromJson(data as Map<String, dynamic>);
  }

  Future<UnidadeApoioModel> updateUnit(
    String id,
    AdminUnitPayload payload,
  ) async {
    final dynamic data = await _apiClient.put(
      '/unidades/$id',
      body: payload.toJson(),
      authenticated: true,
    );
    _supportNetworkRepository.clearInMemoryCache();
    return UnidadeApoioModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteUnit(String id) async {
    await _apiClient.delete('/unidades/$id', authenticated: true);
    _supportNetworkRepository.clearInMemoryCache();
  }

  /// Lista profissionais em análise aguardando verificação (`GET /profissionais/pendentes` — US-11.1).
  Future<List<ProfissionalModel>> fetchPendingVolunteers() async {
    final dynamic data = await _apiClient.get(
      '/profissionais/pendentes',
      authenticated: true,
    );
    return (data as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map<ProfissionalModel>(ProfissionalModel.fromJson)
        .toList();
  }

  /// Aprova e publica o registro de uma profissional voluntária (`POST /profissionais/{id}/verificacao`).
  Future<ProfissionalModel> verifyVolunteer(String id) async {
    final dynamic data = await _apiClient.post(
      '/profissionais/$id/verificacao',
      authenticated: true,
    );
    _supportNetworkRepository.clearInMemoryCache();
    return ProfissionalModel.fromJson(data as Map<String, dynamic>);
  }
}
