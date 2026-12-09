import 'package:material_ui/material_ui.dart';

import '../../domain/services/community_safety_guard.dart';
import '../models/community_models.dart';
import '../services/api_client.dart';

/// Repositório da Roda de Conversa Anônima e Moderação (EP-10).
///
/// Conecta-se aos endpoints `/api/v1/rodas/*` do back-end `elas-por-elas`.
/// Caso o servidor esteja indisponível ou ainda não possua a migration V5,
/// mantém um ambiente local seguro e funcional (espelhando `rodas-dados.js` e `painel.js`).
class CommunityRepository {
  CommunityRepository({required ApiClient apiClient}) : _apiClient = apiClient {
    _resetLocalFallback();
  }

  final ApiClient _apiClient;

  late List<CommunityRoomModel> _localRooms;
  late List<ModerationReportModel> _localReports;
  late List<ModerationRiskAlertModel> _localRiskAlerts;
  late List<ModerationShiftModel> _localShifts;
  int _localSeq = 1;

  bool _lastLoadedFromFallback = false;
  bool get isUsingLocalFallback => _lastLoadedFromFallback;

  void _resetLocalFallback() {
    final DateTime now = DateTime.now();
    _localRooms = <CommunityRoomModel>[
      CommunityRoomModel(
        slug: 'acolhimento',
        name: 'Acolhimento',
        description: 'Para chegar, se apresentar e desabafar.',
        color: const Color(0xFF7B4FC4),
        messages: <CommunityMessageModel>[
          CommunityMessageModel(
            id: 'seed-acolhimento-1',
            roomSlug: 'acolhimento',
            author: 'Moderação',
            isModeration: true,
            text:
                'Bem-vinda à roda de Acolhimento 💜 Aqui você pode falar no seu tempo. Lembre-se: use só o apelido e não compartilhe dados pessoais.',
            supportsCount: 4,
            createdAt: now.subtract(const Duration(minutes: 25)),
          ),
          CommunityMessageModel(
            id: 'seed-acolhimento-2',
            roomSlug: 'acolhimento',
            author: 'Girassol',
            isModeration: false,
            text:
                'Hoje foi um dia difícil, mas consegui conversar com alguém de confiança.',
            supportsCount: 3,
            createdAt: now.subtract(const Duration(minutes: 14)),
          ),
          CommunityMessageModel(
            id: 'seed-acolhimento-3',
            roomSlug: 'acolhimento',
            author: 'Lua',
            isModeration: false,
            text:
                'Que bom, Girassol. Esse primeiro passo é muito importante.',
            supportsCount: 2,
            createdAt: now.subtract(const Duration(minutes: 9)),
          ),
        ],
      ),
      CommunityRoomModel(
        slug: 'recomecos',
        name: 'Recomeços',
        description: 'Vida nova, rotina nova, conquistas do dia a dia.',
        color: const Color(0xFF246B4C),
        messages: <CommunityMessageModel>[
          CommunityMessageModel(
            id: 'seed-recomecos-1',
            roomSlug: 'recomecos',
            author: 'Moderação',
            isModeration: true,
            text:
                'Esta roda é para celebrar recomeços, dos grandes aos pequenos.',
            supportsCount: 2,
            createdAt: now.subtract(const Duration(minutes: 40)),
          ),
          CommunityMessageModel(
            id: 'seed-recomecos-2',
            roomSlug: 'recomecos',
            author: 'Jasmim',
            isModeration: false,
            text:
                'Consegui meu primeiro emprego depois de muito tempo! Estou muito feliz.',
            supportsCount: 5,
            createdAt: now.subtract(const Duration(minutes: 18)),
          ),
        ],
      ),
      CommunityRoomModel(
        slug: 'maternidade',
        name: 'Mães',
        description: 'Cuidar dos filhos enquanto cuida de si.',
        color: const Color(0xFFC2185B),
        messages: <CommunityMessageModel>[
          CommunityMessageModel(
            id: 'seed-maternidade-1',
            roomSlug: 'maternidade',
            author: 'Moderação',
            isModeration: true,
            text:
                'Roda para mães trocarem experiências. Não compartilhe nomes ou escolas das crianças.',
            supportsCount: 2,
            createdAt: now.subtract(const Duration(minutes: 50)),
          ),
          CommunityMessageModel(
            id: 'seed-maternidade-2',
            roomSlug: 'maternidade',
            author: 'Violeta',
            isModeration: false,
            text:
                'Alguém tem dica de como explicar a separação para uma criança de 6 anos?',
            supportsCount: 1,
            createdAt: now.subtract(const Duration(minutes: 20)),
          ),
        ],
      ),
      CommunityRoomModel(
        slug: 'autoestima',
        name: 'Autoestima',
        description: 'Se reconhecer, se cuidar, se gostar.',
        color: const Color(0xFFB9553F),
        messages: <CommunityMessageModel>[
          CommunityMessageModel(
            id: 'seed-autoestima-1',
            roomSlug: 'autoestima',
            author: 'Moderação',
            isModeration: true,
            text: 'Que tal começar dizendo uma coisa que você gosta em você?',
            supportsCount: 3,
            createdAt: now.subtract(const Duration(minutes: 35)),
          ),
          CommunityMessageModel(
            id: 'seed-autoestima-2',
            roomSlug: 'autoestima',
            author: 'Aurora',
            isModeration: false,
            text: 'Eu gosto de como eu não desisto, mesmo cansada.',
            supportsCount: 4,
            createdAt: now.subtract(const Duration(minutes: 12)),
          ),
        ],
      ),
    ];

    _localReports = <ModerationReportModel>[];
    _localRiskAlerts = <ModerationRiskAlertModel>[];
    _localShifts = <ModerationShiftModel>[
      const ModerationShiftModel(
        id: 'shift-seg',
        dayOfWeek: 'Segunda',
        timeSlot: '19h às 21h',
        capacity: 2,
        occupied: 1,
        isMine: false,
      ),
      const ModerationShiftModel(
        id: 'shift-ter',
        dayOfWeek: 'Terça',
        timeSlot: '19h às 21h',
        capacity: 2,
        occupied: 1,
        isMine: false,
      ),
      const ModerationShiftModel(
        id: 'shift-qua',
        dayOfWeek: 'Quarta',
        timeSlot: '12h às 14h',
        capacity: 2,
        occupied: 0,
        isMine: false,
      ),
      const ModerationShiftModel(
        id: 'shift-qui',
        dayOfWeek: 'Quinta',
        timeSlot: '19h às 21h',
        capacity: 2,
        occupied: 1,
        isMine: false,
      ),
      const ModerationShiftModel(
        id: 'shift-sab',
        dayOfWeek: 'Sábado',
        timeSlot: '10h às 12h',
        capacity: 2,
        occupied: 1,
        isMine: false,
      ),
    ];
  }

  /// Limpa qualquer estado em memória sensível (ex.: acionamento da Saída Rápida).
  void clearSensitiveState() {
    _resetLocalFallback();
  }

  /// Carrega as 4 salas e suas mensagens ativas.
  Future<List<CommunityRoomModel>> fetchRooms() async {
    try {
      final dynamic data = await _apiClient.get('/rodas');
      final List<CommunityRoomModel> rooms = (data as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map<CommunityRoomModel>(CommunityRoomModel.fromJson)
          .toList();
      _lastLoadedFromFallback = false;
      return rooms;
    } catch (_) {
      _lastLoadedFromFallback = true;
      return _localRooms
          .map<CommunityRoomModel>(
            (CommunityRoomModel r) => r.copyWith(
              messages: List<CommunityMessageModel>.of(r.messages),
            ),
          )
          .toList();
    }
  }

  /// Publica mensagem anônima na sala [roomSlug].
  Future<CommunitySendResult> sendMessage({
    required String roomSlug,
    required String nickname,
    required String text,
  }) async {
    try {
      final dynamic data = await _apiClient.post(
        '/rodas/$roomSlug/mensagens',
        body: <String, dynamic>{
          'apelido': nickname.trim(),
          'texto': text.trim(),
        },
      );
      final Map<String, dynamic> map = data as Map<String, dynamic>;
      final CommunityMessageModel msg = CommunityMessageModel.fromJson(
        map['mensagem'] as Map<String, dynamic>,
        isMine: true,
      );
      final CommunityMessageModel? autoReply = map['respostaAutomatica'] != null
          ? CommunityMessageModel.fromJson(
              map['respostaAutomatica'] as Map<String, dynamic>,
            )
          : null;
      final CommunityRiskSignal? risk =
          CommunityRiskSignal.fromApi(map['sinalRisco'] as String?);
      _lastLoadedFromFallback = false;
      return CommunitySendResult(
        message: msg,
        autoReply: autoReply,
        riskSignal: risk,
      );
    } catch (_) {
      _lastLoadedFromFallback = true;
      return _sendMessageLocally(
        roomSlug: roomSlug,
        nickname: nickname.trim(),
        text: text.trim(),
      );
    }
  }

  CommunitySendResult _sendMessageLocally({
    required String roomSlug,
    required String nickname,
    required String text,
  }) {
    final DateTime now = DateTime.now();
    final CommunityRiskSignal? risk = CommunitySafetyGuard.detectRisk(text);
    final CommunityMessageModel msg = CommunityMessageModel(
      id: 'local-msg-${_localSeq++}',
      roomSlug: roomSlug,
      author: nickname,
      isModeration: false,
      text: text,
      supportsCount: 0,
      riskSignal: risk,
      createdAt: now,
      isMine: true,
    );

    CommunityMessageModel? autoReply;
    if (risk == CommunityRiskSignal.perigoAgora) {
      autoReply = CommunityMessageModel(
        id: 'local-mod-${_localSeq++}',
        roomSlug: roomSlug,
        author: 'Moderação',
        isModeration: true,
        text:
            'Estamos aqui com você. Se estiver em perigo agora, ligue 190. Sua segurança vem primeiro.',
        supportsCount: 0,
        createdAt: now.add(const Duration(seconds: 1)),
      );
      _localRiskAlerts.insert(
        0,
        ModerationRiskAlertModel(
          messageId: msg.id,
          roomSlug: roomSlug,
          roomName: _roomNameFor(roomSlug),
          riskSignal: risk!,
          text:
              'Uma mensagem com sinal de perigo imediato recebeu a orientação do 190. Acompanhe a conversa.',
          createdAt: now,
        ),
      );
    } else if (risk == CommunityRiskSignal.riscoVida) {
      autoReply = CommunityMessageModel(
        id: 'local-mod-${_localSeq++}',
        roomSlug: roomSlug,
        author: 'Moderação',
        isModeration: true,
        text:
            'Obrigada por confiar na roda. O que você sente importa. Por favor, ligue 188 (CVV) agora: é gratuito e funciona 24h. Estamos aqui.',
        supportsCount: 0,
        createdAt: now.add(const Duration(seconds: 1)),
      );
      _localRiskAlerts.insert(
        0,
        ModerationRiskAlertModel(
          messageId: msg.id,
          roomSlug: roomSlug,
          roomName: _roomNameFor(roomSlug),
          riskSignal: risk!,
          text:
              'Uma mensagem com sinal de risco à vida recebeu a resposta automática com o 188 (CVV). Acompanhe a conversa com acolhimento.',
          createdAt: now,
        ),
      );
    }

    _localRooms = _localRooms.map<CommunityRoomModel>((CommunityRoomModel r) {
      if (r.slug != roomSlug) return r;
      return r.copyWith(
        messages: <CommunityMessageModel>[
          ...r.messages,
          msg,
          if (autoReply != null) autoReply,
        ],
      );
    }).toList();

    return CommunitySendResult(
      message: msg,
      autoReply: autoReply,
      riskSignal: risk,
    );
  }

  /// Registra reação "💜 Apoiar" em uma mensagem.
  Future<void> supportMessage(String messageId) async {
    try {
      await _apiClient.post('/rodas/mensagens/$messageId/apoiar');
    } catch (_) {
      _localRooms = _localRooms.map<CommunityRoomModel>((CommunityRoomModel r) {
        return r.copyWith(
          messages: r.messages.map<CommunityMessageModel>(
            (CommunityMessageModel m) => m.id == messageId
                ? m.copyWith(supportsCount: m.supportsCount + 1)
                : m,
          ).toList(),
        );
      }).toList();
    }
  }

  /// Envia denúncia de mensagem para a fila de moderação.
  Future<void> reportMessage({
    required CommunityMessageModel message,
    required String reason,
  }) async {
    try {
      await _apiClient.post(
        '/rodas/mensagens/${message.id}/denunciar',
        body: <String, dynamic>{'motivo': reason},
      );
    } catch (_) {
      _localReports.insert(
        0,
        ModerationReportModel(
          id: 'local-rep-${_localSeq++}',
          messageId: message.id,
          roomSlug: message.roomSlug,
          roomName: _roomNameFor(message.roomSlug),
          nickname: message.author,
          reason: reason,
          text: message.text,
          createdAt: DateTime.now(),
        ),
      );
    }
  }

  /// Carrega o painel de moderação e turnos da voluntária (US-10.3 + US-10.4).
  Future<ModerationDashboardModel> fetchModerationDashboard() async {
    try {
      final dynamic data =
          await _apiClient.get('/rodas/moderacao', authenticated: true);
      final Map<String, dynamic> map = data as Map<String, dynamic>;
      final List<ModerationRiskAlertModel> alerts =
          ((map['alertasRisco'] as List<dynamic>?) ?? const <dynamic>[])
              .cast<Map<String, dynamic>>()
              .map<ModerationRiskAlertModel>(ModerationRiskAlertModel.fromJson)
              .toList();
      final List<ModerationReportModel> reports =
          ((map['denuncias'] as List<dynamic>?) ?? const <dynamic>[])
              .cast<Map<String, dynamic>>()
              .map<ModerationReportModel>(ModerationReportModel.fromJson)
              .toList();
      final List<ModerationShiftModel> shifts =
          ((map['turnos'] as List<dynamic>?) ?? const <dynamic>[])
              .cast<Map<String, dynamic>>()
              .map<ModerationShiftModel>(ModerationShiftModel.fromJson)
              .toList();
      return ModerationDashboardModel(
        riskAlerts: alerts,
        reports: reports,
        shifts: shifts,
        isLocalFallback: false,
      );
    } catch (_) {
      return ModerationDashboardModel(
        riskAlerts: List<ModerationRiskAlertModel>.of(_localRiskAlerts),
        reports: List<ModerationReportModel>.of(_localReports),
        shifts: List<ModerationShiftModel>.of(_localShifts),
        isLocalFallback: true,
      );
    }
  }

  /// Registra decisão de moderação sobre uma denúncia (`REMOVER`, `BLOQUEAR`, `MANTER`).
  Future<ModerationReportModel?> decideReport({
    required String reportId,
    required String decision,
  }) async {
    try {
      final dynamic data = await _apiClient.post(
        '/rodas/moderacao/denuncias/$reportId/decisao',
        body: <String, dynamic>{'decisao': decision},
        authenticated: true,
      );
      return ModerationReportModel.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      ModerationReportModel? updated;
      _localReports =
          _localReports.map<ModerationReportModel>((ModerationReportModel r) {
        if (r.id != reportId) return r;
        updated = r.copyWith(decision: decision);
        if (decision == 'REMOVER' || decision == 'BLOQUEAR') {
          _removeLocalMessage(r.messageId);
        }
        return updated!;
      }).toList();
      return updated;
    }
  }

  /// Marca um alerta de risco como acompanhado pela moderação.
  Future<void> acknowledgeRiskAlert(String messageId) async {
    try {
      await _apiClient.post(
        '/rodas/moderacao/alertas/$messageId/acompanhado',
        authenticated: true,
      );
    } catch (_) {
      _localRiskAlerts.removeWhere(
        (ModerationRiskAlertModel a) => a.messageId == messageId,
      );
    }
  }

  /// Publica resposta oficial como "Moderação Elas por Elas".
  Future<void> replyAsModeration({
    required String roomSlug,
    required String text,
  }) async {
    try {
      await _apiClient.post(
        '/rodas/$roomSlug/moderacao/responder',
        body: <String, dynamic>{'texto': text.trim()},
        authenticated: true,
      );
    } catch (_) {
      final CommunityMessageModel modMsg = CommunityMessageModel(
        id: 'local-mod-${_localSeq++}',
        roomSlug: roomSlug,
        author: 'Moderação',
        isModeration: true,
        text: text.trim(),
        supportsCount: 0,
        createdAt: DateTime.now(),
      );
      _localRooms = _localRooms.map<CommunityRoomModel>((CommunityRoomModel r) {
        if (r.slug != roomSlug) return r;
        return r.copyWith(
          messages: <CommunityMessageModel>[...r.messages, modMsg],
        );
      }).toList();
    }
  }

  /// Alterna a inscrição da voluntária em um turno semanal de moderação (US-10.4).
  Future<ModerationShiftModel?> toggleShift(String shiftId) async {
    try {
      final dynamic data = await _apiClient.post(
        '/rodas/moderacao/turnos/$shiftId/alternar',
        authenticated: true,
      );
      return ModerationShiftModel.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      ModerationShiftModel? updated;
      _localShifts =
          _localShifts.map<ModerationShiftModel>((ModerationShiftModel s) {
        if (s.id != shiftId) return s;
        if (s.isFull) return s;
        final bool nextMine = !s.isMine;
        updated = s.copyWith(
          isMine: nextMine,
          occupied: (s.occupied + (nextMine ? 1 : -1)).clamp(0, s.capacity),
        );
        return updated!;
      }).toList();
      return updated;
    }
  }

  void _removeLocalMessage(String messageId) {
    _localRooms = _localRooms.map<CommunityRoomModel>((CommunityRoomModel r) {
      return r.copyWith(
        messages: r.messages
            .where((CommunityMessageModel m) => m.id != messageId)
            .toList(),
      );
    }).toList();
  }

  String _roomNameFor(String slug) {
    for (final CommunityRoomModel r in _localRooms) {
      if (r.slug == slug) return r.name;
    }
    return slug;
  }
}
