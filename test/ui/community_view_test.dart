import 'dart:convert';

import 'package:elas_por_elas_mobile/app.dart';
import 'package:elas_por_elas_mobile/data/repositories/community_repository.dart';
import 'package:elas_por_elas_mobile/data/repositories/session_repository.dart';
import 'package:elas_por_elas_mobile/data/services/api_client.dart';
import 'package:elas_por_elas_mobile/data/services/local_cache_service.dart';
import 'package:elas_por_elas_mobile/data/services/session_storage.dart';
import 'package:elas_por_elas_mobile/ui/core/router/app_routes.dart';
import 'package:elas_por_elas_mobile/ui/features/community/view_models/community_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Roda de Conversa valida apelido, bloqueia PII, confirma envio real, exibe alerta 190 e mostra falha quando API falha',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'prefs.onboarding_done': true,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final LocalCacheService cacheService = LocalCacheService(prefs);
      final SessionRepository sessionRepository =
          SessionRepository(storage: InMemorySessionStorage());

      bool failNextSend = false;
      bool failNextReport = false;
      final List<Map<String, dynamic>> msgsAcolhimento = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'm-mod-1',
          'rodaSlug': 'acolhimento',
          'autora': 'Moderação',
          'moderacao': true,
          'texto': 'Bem-vinda à roda de Acolhimento 💜',
          'apoios': 1,
          'sinalRisco': null,
          'criadoEm': '2026-12-08T20:00:00Z',
        },
        <String, dynamic>{
          'id': 'm-user-2',
          'rodaSlug': 'acolhimento',
          'autora': 'Lua',
          'moderacao': false,
          'texto': 'Hoje consegui pedir ajuda.',
          'apoios': 0,
          'sinalRisco': null,
          'criadoEm': '2026-12-08T20:05:00Z',
        },
      ];

      final MockClient mockHttp = MockClient((http.Request request) async {
        final String path = request.url.path;
        if (request.method == 'GET' && path.endsWith('/rodas')) {
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'slug': 'acolhimento',
                'nome': 'Acolhimento',
                'descricao': 'Para chegar, se apresentar e desabafar.',
                'corHex': '#7B4FC4',
                'mensagens': msgsAcolhimento,
              },
            ]),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'POST' && path.endsWith('/acolhimento/mensagens')) {
          if (failNextSend) {
            return http.Response(
              jsonEncode(<String, dynamic>{'error': 'Servidor indisponível'}),
              503,
              headers: <String, String>{
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          final String texto = body['texto'] as String;
          final bool isDanger = texto.toLowerCase().contains('perigo');
          final Map<String, dynamic> created = <String, dynamic>{
            'id': 'm-new-${msgsAcolhimento.length + 1}',
            'rodaSlug': 'acolhimento',
            'autora': body['apelido'],
            'moderacao': false,
            'texto': texto,
            'apoios': 0,
            'sinalRisco': isDanger ? 'PERIGO_AGORA' : null,
            'criadoEm': '2026-12-08T20:10:00Z',
          };
          msgsAcolhimento.add(created);
          Map<String, dynamic>? autoReply;
          if (isDanger) {
            autoReply = <String, dynamic>{
              'id': 'm-auto-${msgsAcolhimento.length + 1}',
              'rodaSlug': 'acolhimento',
              'autora': 'Moderação',
              'moderacao': true,
              'texto':
                  'Estamos aqui com você. Se estiver em perigo agora, ligue 190. Sua segurança vem primeiro.',
              'apoios': 0,
              'sinalRisco': null,
              'criadoEm': '2026-12-08T20:10:01Z',
            };
            msgsAcolhimento.add(autoReply);
          }
          return http.Response(
            jsonEncode(<String, dynamic>{
              'mensagem': created,
              'respostaAutomatica': autoReply,
              'sinalRisco': isDanger ? 'PERIGO_AGORA' : null,
            }),
            201,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (request.method == 'POST' && path.endsWith('/denunciar')) {
          if (failNextReport) {
            return http.Response(
              jsonEncode(<String, dynamic>{'error': 'Falha temporária'}),
              503,
              headers: <String, String>{
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }
          return http.Response(jsonEncode(<String, dynamic>{'id': 'rep-1'}), 201);
        }
        return http.Response('{}', 404);
      });

      final ApiClient apiClient = ApiClient(
        baseUrl: 'https://api.test/api/v1',
        tokenProvider: () => null,
        httpClient: mockHttp,
      );

      await tester.pumpWidget(
        ElasPorElasApp(
          sessionRepository: sessionRepository,
          cacheService: cacheService,
          apiClient: apiClient,
          initialLocation: AppRoutes.rodaDeConversa,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Escolhe sugestão de apelido "Brisa"
      await tester.tap(find.byKey(const Key('community_suggest_Brisa')));
      await tester.pumpAndSettle();

      // 2. Tenta entrar sem aceitar combinados -> exibe erro
      await tester.scrollUntilVisible(
        find.byKey(const Key('community_join_btn')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('community_join_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('community_join_error')), findsOneWidget);

      // 3. Aceita combinados e entra na roda
      await tester.ensureVisible(
        find.byKey(const Key('community_rules_checkbox')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('community_rules_checkbox')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('community_join_btn')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('community_join_btn')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Você: Brisa'), findsOneWidget);

      // 4. Envia texto com telefone -> bloqueado pelo filtro anti-PII
      await tester.enterText(
        find.byKey(const Key('community_message_input')),
        'Meu número é (81) 98888-7777',
      );
      await tester.tap(find.byKey(const Key('community_send_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('community_alert_banner')), findsOneWidget);
      expect(find.textContaining('não envie telefone'), findsOneWidget);

      // 5. Falha da API ao enviar -> mostra falha clara e NÃO limpa o texto digitado
      failNextSend = true;
      await tester.enterText(
        find.byKey(const Key('community_message_input')),
        'Mensagem que deve avisar erro',
      );
      await tester.tap(find.byKey(const Key('community_send_btn')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Mensagem não enviada'), findsOneWidget);
      final TextField field = tester.widget<TextField>(
        find.byKey(const Key('community_message_input')),
      );
      expect(field.controller?.text, 'Mensagem que deve avisar erro');
      failNextSend = false;

      // 6. Falha da API ao denunciar -> mostra erro e NÃO oculta mensagem
      failNextReport = true;
      await tester.ensureVisible(
        find.byKey(const Key('community_report_m-user-2')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('community_report_m-user-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('community_confirm_report_btn')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Denúncia não enviada'), findsOneWidget);
      expect(find.text('Hoje consegui pedir ajuda.'), findsOneWidget);
      failNextReport = false;

      // 7. Envia mensagem com sinal de perigo imediato -> exibe alerta 190 e resposta da Moderação
      await tester.enterText(
        find.byKey(const Key('community_message_input')),
        'Socorro, estou em perigo agora',
      );
      await tester.tap(find.byKey(const Key('community_send_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Ligar 190 agora'), findsOneWidget);
      expect(find.textContaining('Sua segurança vem primeiro'), findsOneWidget);

      // Cancela timers pendentes ao desmontar
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  test(
    'Dois clientes na mesma Roda sincronizam mensagens recebidas via servidor',
    () async {
      final List<Map<String, dynamic>> serverMessages = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'm-seed-1',
          'rodaSlug': 'acolhimento',
          'autora': 'Moderação',
          'moderacao': true,
          'texto': 'Bem-vinda!',
          'apoios': 0,
          'sinalRisco': null,
          'criadoEm': '2026-12-08T20:00:00Z',
        },
      ];

      final MockClient sharedBackend = MockClient((http.Request req) async {
        if (req.method == 'GET' && req.url.path.endsWith('/rodas')) {
          return http.Response(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'slug': 'acolhimento',
                'nome': 'Acolhimento',
                'descricao': 'Espaço seguro',
                'corHex': '#7B4FC4',
                'mensagens': serverMessages,
              },
            ]),
            200,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        if (req.method == 'POST' &&
            req.url.path.endsWith('/acolhimento/mensagens')) {
          final Map<String, dynamic> body =
              jsonDecode(req.body) as Map<String, dynamic>;
          final Map<String, dynamic> msg = <String, dynamic>{
            'id': 'm-${serverMessages.length + 1}',
            'rodaSlug': 'acolhimento',
            'autora': body['apelido'],
            'moderacao': false,
            'texto': body['texto'],
            'apoios': 0,
            'sinalRisco': null,
            'criadoEm': '2026-12-08T20:05:00Z',
          };
          serverMessages.add(msg);
          return http.Response(
            jsonEncode(<String, dynamic>{
              'mensagem': msg,
              'respostaAutomatica': null,
              'sinalRisco': null,
            }),
            201,
            headers: <String, String>{
              'content-type': 'application/json; charset=utf-8',
            },
          );
        }
        return http.Response('{}', 404);
      });

      final CommunityRepository repoA = CommunityRepository(
        apiClient: ApiClient(
          baseUrl: 'https://api.test/api/v1',
          tokenProvider: () => null,
          httpClient: sharedBackend,
        ),
        demoMode: false,
      );
      final CommunityRepository repoB = CommunityRepository(
        apiClient: ApiClient(
          baseUrl: 'https://api.test/api/v1',
          tokenProvider: () => null,
          httpClient: sharedBackend,
        ),
        demoMode: false,
      );

      final CommunityViewModel clientA = CommunityViewModel(
        repository: repoA,
        enablePolling: false,
      );
      final CommunityViewModel clientB = CommunityViewModel(
        repository: repoB,
        enablePolling: false,
      );

      await clientA.join(rawNickname: 'Brisa', acceptedRules: true);
      await clientB.join(rawNickname: 'Lótus', acceptedRules: true);

      final bool sent = await clientA.sendMessage('Olá Lótus, estou com você!');
      expect(sent, isTrue);

      await clientB.loadRooms(silent: true);
      expect(
        clientB.activeRoom!.messages.any(
          (m) => m.author == 'Brisa' && m.text == 'Olá Lótus, estou com você!',
        ),
        isTrue,
      );

      clientA.dispose();
      clientB.dispose();
    },
  );
}
