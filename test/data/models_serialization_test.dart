import 'package:elas_por_elas_mobile/data/models/auth_models.dart';
import 'package:elas_por_elas_mobile/data/models/meu_apoio_model.dart';
import 'package:elas_por_elas_mobile/data/models/profissional_model.dart';
import 'package:elas_por_elas_mobile/data/models/unidade_apoio_model.dart';
import 'package:elas_por_elas_mobile/domain/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Serialização de modelos da API elas-por-elas', () {
    test('AuthResponseDto converte resposta de login em UserSession', () {
      final Map<String, dynamic> payload = <String, dynamic>{
        'token': 'jwt-token-123',
        'tipo': 'Bearer',
        'expiraEmMinutos': 60,
        'usuaria': <String, dynamic>{
          'id': '11111111-1111-1111-1111-111111111111',
          'nome': 'Maria Silva',
          'email': 'maria@example.com',
          'cidadeUf': 'Recife, PE',
          'role': 'ADMIN',
          'criadoEm': '2026-12-08T19:00:00Z',
        },
      };

      final AuthResponseDto dto = AuthResponseDto.fromJson(payload);
      final DateTime now = DateTime.utc(2026, 12, 8, 20);
      final session = dto.toSession(now: now);

      expect(session.token, 'jwt-token-123');
      expect(session.user.role, UserRole.admin);
      expect(session.user.firstName, 'Maria');
      expect(session.user.initials, 'MS');
      expect(session.isExpired(now: now.add(const Duration(minutes: 30))), isFalse);
      expect(session.isExpired(now: now.add(const Duration(minutes: 61))), isTrue);
    });

    test('UnidadeApoioModel suporta formato da migration V4 e fallback de categoria', () {
      final Map<String, dynamic> payload = <String, dynamic>{
        'id': '22222222-2222-2222-2222-222222222222',
        'nome': 'DEAM Santo Amaro',
        'descricao': 'Atendimento 24h',
        'cidade': 'Recife',
        'bairro': 'Santo Amaro',
        'endereco': 'Praça do Campo Santo, s/n',
        'telefone': '(81) 3184-3352',
        'site': 'https://www.policiacivil.pe.gov.br',
        'ativa': true,
        'verificadoEm': '2026-12-08T19:57:00Z',
        'criadoEm': '2026-12-08T19:57:00Z',
        'servicos': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': '33333333-3333-3333-3333-333333333333',
            'codigo': 'DELEGACIA',
            'nome': 'Delegacia especializada',
          },
        ],
        'categoria': null,
        'horarioFuncionamento': '24 horas',
        'modalidades': <String>['PRESENCIAL', 'TELEFONE'],
        'latitude': -8.0482,
        'longitude': -34.8786,
      };

      final UnidadeApoioModel unit = UnidadeApoioModel.fromJson(payload);

      expect(unit.hasCoordinates, isTrue);
      expect(unit.resolvedCategory, 'DELEGACIA');
      expect(unit.modalidades, <String>['PRESENCIAL', 'TELEFONE']);

      final UnidadeApoioModel roundTrip =
          UnidadeApoioModel.fromJson(unit.toJson());
      expect(roundTrip.nome, unit.nome);
      expect(roundTrip.latitude, unit.latitude);
    });

    test('ProfissionalModel e MeuApoioItemModel preservam todos os campos', () {
      final ProfissionalModel prof = ProfissionalModel.fromJson(<String, dynamic>{
        'id': '44444444-4444-4444-4444-444444444444',
        'tipoServicoId': '55555555-5555-5555-5555-555555555555',
        'tipoServico': 'Atendimento psicológico',
        'nome': 'Ana Voluntária',
        'telefone': '(81) 99999-0000',
        'area': 'PSICOLOGIA',
        'profissao': 'Psicóloga',
        'registroProfissional': 'CRP 02/12345',
        'biografia': 'Acolhimento psicológico gratuito.',
        'cidadeUf': 'Recife, PE',
        'bairro': 'Boa Vista',
        'endereco': null,
        'modalidades': <String>['ONLINE', 'WHATSAPP'],
        'disponibilidade': 'Seg e Qua',
        'servicos': <Map<String, dynamic>>[],
        'status': 'APROVADA',
        'ativa': true,
        'verificadoEm': '2026-12-08T18:00:00Z',
        'criadoEm': '2026-12-08T17:00:00Z',
        'unidades': <Map<String, dynamic>>[],
      });

      expect(prof.municipio, 'Recife');
      expect(prof.isApproved, isTrue);

      final MeuApoioItemModel saved = MeuApoioItemModel.fromJson(<String, dynamic>{
        'id': '66666666-6666-6666-6666-666666666666',
        'unidadeId': '22222222-2222-2222-2222-222222222222',
        'unidadeNome': 'DEAM Santo Amaro',
        'profissionalId': null,
        'profissionalNome': null,
        'criadoEm': '2026-12-08T20:00:00Z',
      });

      expect(saved.isUnit, isTrue);
      expect(saved.targetId, '22222222-2222-2222-2222-222222222222');
      expect(saved.displayName, 'DEAM Santo Amaro');
    });
  });
}
