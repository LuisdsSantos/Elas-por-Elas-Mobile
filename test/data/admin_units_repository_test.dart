import 'dart:convert';

import 'package:elas_por_elas_mobile/data/repositories/admin_units_repository.dart';
import 'package:elas_por_elas_mobile/data/repositories/support_network_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AdminUnitsRepository (EP-09)', () {
    test('executa CRUD completo de unidades e limpa cache em memória da rede',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cacheService = LocalCacheService(prefs);

      final List<Map<String, dynamic>> dbUnits = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'u-1',
          'nome': 'DEAM Santo Amaro',
          'cidade': 'Recife',
          'bairro': 'Santo Amaro',
          'ativa': true,
          'servicos': <Map<String, dynamic>>[],
          'modalidades': <String>['PRESENCIAL'],
          'categoria': 'DELEGACIA',
          'latitude': -8.0482,
          'longitude': -34.8786,
        },
      ];

      final MockClient mockHttp = MockClient((http.Request request) async {
        final String path = request.url.path;

        if (request.method == 'GET' && path.endsWith('/tipos-servico')) {
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'ts-1',
                'codigo': 'DELEGACIA',
                'nome': 'Delegacia especializada',
              },
            ]),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }

        if (request.method == 'GET' && path.endsWith('/unidades')) {
          return http.Response(
            jsonEncode(dbUnits),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }

        if (request.method == 'POST' && path.endsWith('/unidades')) {
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          final Map<String, dynamic> created = <String, dynamic>{
            'id': 'u-2',
            'nome': body['nome'],
            'cidade': body['cidade'],
            'bairro': body['bairro'],
            'ativa': true,
            'servicos': <Map<String, dynamic>>[],
            'modalidades': body['modalidades'] ?? <String>[],
            'categoria': body['categoria'],
            'latitude': body['latitude'],
            'longitude': body['longitude'],
          };
          dbUnits.add(created);
          return http.Response(
            jsonEncode(created),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }

        if (request.method == 'PUT' && path.endsWith('/unidades/u-2')) {
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          dbUnits[1]['nome'] = body['nome'];
          return http.Response(
            jsonEncode(dbUnits[1]),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }

        if (request.method == 'DELETE' && path.endsWith('/unidades/u-2')) {
          dbUnits.removeWhere((Map<String, dynamic> u) => u['id'] == 'u-2');
          return http.Response('', 204);
        }

        return http.Response(jsonEncode(<dynamic>[]), 200);
      });

      final ApiClient apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => 'jwt-admin',
        httpClient: mockHttp,
      );
      final SupportNetworkRepository networkRepo = SupportNetworkRepository(
        apiClient: apiClient,
        cacheService: cacheService,
      );
      final AdminUnitsRepository adminRepo = AdminUnitsRepository(
        apiClient: apiClient,
        supportNetworkRepository: networkRepo,
      );

      final types = await adminRepo.fetchServiceTypes();
      expect(types, hasLength(1));

      final created = await adminRepo.createUnit(
        const AdminUnitPayload(
          nome: 'CRM Olinda',
          cidade: 'Olinda',
          bairro: 'Bairro Novo',
          categoria: 'CENTRO_REFERENCIA',
          tipoServicoIds: <String>['ts-1'],
          modalidades: <String>['PRESENCIAL', 'TELEFONE'],
          latitude: -7.9971,
          longitude: -34.8414,
        ),
      );
      expect(created.id, 'u-2');
      expect((await adminRepo.fetchUnits()).length, 2);

      final updated = await adminRepo.updateUnit(
        'u-2',
        const AdminUnitPayload(
          nome: 'CEAM Márcia Dangremon',
          cidade: 'Olinda',
          tipoServicoIds: <String>[],
          modalidades: <String>['PRESENCIAL'],
        ),
      );
      expect(updated.nome, 'CEAM Márcia Dangremon');

      await adminRepo.deleteUnit('u-2');
      expect((await adminRepo.fetchUnits()).length, 1);
    });
  });
}
