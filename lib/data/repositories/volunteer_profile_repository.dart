import '../models/profissional_model.dart';
import '../services/api_client.dart';

/// Payload de atualização de perfil profissional (`ProfissionalDtos.Request`).
class VolunteerProfileUpdatePayload {
  const VolunteerProfileUpdatePayload({
    required this.area,
    required this.servicoCodigos,
    required this.modalidades,
    this.profissao,
    this.registroProfissional,
    this.biografia,
    this.cidadeUf,
    this.bairro,
    this.endereco,
    this.telefone,
    this.disponibilidade,
  });

  final String area;
  final String? profissao;
  final String? registroProfissional;
  final String? biografia;
  final String? cidadeUf;
  final String? bairro;
  final String? endereco;
  final String? telefone;
  final List<String> modalidades;
  final String? disponibilidade;
  final List<String> servicoCodigos;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'registroProfissional': registroProfissional,
      'biografia': biografia,
      'cidadeUf': cidadeUf,
      'telefone': telefone,
      'area': area,
      'profissao': profissao,
      'bairro': bairro,
      'endereco': endereco,
      'modalidades': modalidades,
      'disponibilidade': disponibilidade,
      'servicoCodigos': servicoCodigos,
    };
  }
}

/// Repositório do painel da profissional voluntária (`/api/v1/profissionais/me`).
class VolunteerProfileRepository {
  VolunteerProfileRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<ProfissionalModel> fetchMyProfile() async {
    final dynamic data =
        await _apiClient.get('/profissionais/me', authenticated: true);
    return ProfissionalModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ProfissionalModel> updateMyProfile(
    VolunteerProfileUpdatePayload payload,
  ) async {
    final dynamic data = await _apiClient.put(
      '/profissionais/me',
      body: payload.toJson(),
      authenticated: true,
    );
    return ProfissionalModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ProfissionalModel> setAvailability(bool disponivel) async {
    final dynamic data = await _apiClient.patch(
      '/profissionais/me/disponibilidade',
      body: <String, dynamic>{'disponivel': disponivel},
      authenticated: true,
    );
    return ProfissionalModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deactivateMyProfile() async {
    await _apiClient.delete('/profissionais/me', authenticated: true);
  }
}
