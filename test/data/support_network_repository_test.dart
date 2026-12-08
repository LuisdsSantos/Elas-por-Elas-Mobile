import 'dart:convert';
import 'dart:io';

import 'package:elas_por_elas_mobile/data/repositories/support_network_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SupportNetworkRepository (cache offline)', () {
    test('salva snapshot da API e usa fallback em cache quando fica offline', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cacheService = LocalCacheService(prefs);

      bool simulateOffline = false;

      final MockClient mockHttp = MockClient((http.Request request) async {
        if (simulateOffline) {
          throw const SocketException('Sem internet');
        }
        if (request.url.path.endsWith('/unidades')) {
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'u-1',
                'nome': 'Centro de Referência Clarice Lispector',
                'cidade': 'Recife',
                'bairro': 'Boa Vista',
                'ativa': true,
                'servicos': <Map<String, dynamic>>[],
                'modalidades': <String>['PRESENCIAL', 'TELEFONE'],
                'categoria': 'CENTRO_REFERENCIA',
                'latitude': -8.0597,
                'longitude': -34.8893,
              },
            ]),
            200,
            headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[]),
          200,
          headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
        );
      });

      final ApiClient apiClient = ApiClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenProvider: () => null,
        httpClient: mockHttp,
      );

      final SupportNetworkRepository repository = SupportNetworkRepository(
        apiClient: apiClient,
        cacheService: cacheService,
      );

      // 1. Primeira carga online
      final SupportNetworkSnapshot online = await repository.fetchNetwork();
      expect(online.isFromCache, isFalse);
      expect(online.unidades, hasLength(1));
      expect(online.unidades.first.nome, contains('Clarice Lispector'));

      // 2. Segunda carga sem internet (força refresh para testar fallback)
      simulateOffline = true;
      final SupportNetworkSnapshot offline =
          await repository.fetchNetwork(forceRefresh: true);
      expect(offline.isFromCache, isTrue);
      expect(offline.unidades, hasLength(1));
      expect(offline.cachedAt, isNotNull);
    });
  });
}
