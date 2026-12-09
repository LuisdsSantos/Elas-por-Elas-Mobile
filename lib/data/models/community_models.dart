import 'package:material_ui/material_ui.dart';

import '../../domain/services/community_safety_guard.dart';

/// Mensagem exibida em uma sala da Roda de Conversa (EP-10).
class CommunityMessageModel {
  const CommunityMessageModel({
    required this.id,
    required this.roomSlug,
    required this.author,
    required this.isModeration,
    required this.text,
    required this.supportsCount,
    required this.createdAt,
    this.riskSignal,
    this.isMine = false,
  });

  final String id;
  final String roomSlug;
  final String author;
  final bool isModeration;
  final String text;
  final int supportsCount;
  final DateTime createdAt;
  final CommunityRiskSignal? riskSignal;
  final bool isMine;

  String get formattedTime {
    final DateTime local = createdAt.toLocal();
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  CommunityMessageModel copyWith({
    int? supportsCount,
    bool? isMine,
  }) {
    return CommunityMessageModel(
      id: id,
      roomSlug: roomSlug,
      author: author,
      isModeration: isModeration,
      text: text,
      supportsCount: supportsCount ?? this.supportsCount,
      createdAt: createdAt,
      riskSignal: riskSignal,
      isMine: isMine ?? this.isMine,
    );
  }

  factory CommunityMessageModel.fromJson(
    Map<String, dynamic> json, {
    bool isMine = false,
  }) {
    return CommunityMessageModel(
      id: json['id'].toString(),
      roomSlug: (json['rodaSlug'] as String?) ?? 'acolhimento',
      author: (json['autora'] as String?) ?? 'Participante',
      isModeration: (json['moderacao'] as bool?) ?? false,
      text: (json['texto'] as String?) ?? '',
      supportsCount: (json['apoios'] as num?)?.toInt() ?? 0,
      riskSignal: CommunityRiskSignal.fromApi(json['sinalRisco'] as String?),
      createdAt: json['criadoEm'] != null
          ? DateTime.tryParse(json['criadoEm'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isMine: isMine,
    );
  }
}

/// Sala temática da Roda de Conversa (Acolhimento, Recomeços, Mães, Autoestima).
class CommunityRoomModel {
  const CommunityRoomModel({
    required this.slug,
    required this.name,
    required this.description,
    required this.color,
    required this.messages,
  });

  final String slug;
  final String name;
  final String description;
  final Color color;
  final List<CommunityMessageModel> messages;

  CommunityRoomModel copyWith({
    List<CommunityMessageModel>? messages,
  }) {
    return CommunityRoomModel(
      slug: slug,
      name: name,
      description: description,
      color: color,
      messages: messages ?? this.messages,
    );
  }

  factory CommunityRoomModel.fromJson(Map<String, dynamic> json) {
    final List<CommunityMessageModel> msgs =
        ((json['mensagens'] as List<dynamic>?) ?? const <dynamic>[])
            .cast<Map<String, dynamic>>()
            .map<CommunityMessageModel>(CommunityMessageModel.fromJson)
            .toList();
    return CommunityRoomModel(
      slug: (json['slug'] as String?) ?? 'acolhimento',
      name: (json['nome'] as String?) ?? 'Roda',
      description: (json['descricao'] as String?) ?? '',
      color: _parseHexColor(json['corHex'] as String?),
      messages: msgs,
    );
  }

  static Color _parseHexColor(String? hex) {
    if (hex == null || hex.isEmpty) return const Color(0xFF7B4FC4);
    final String clean = hex.replaceFirst('#', '');
    final int? parsed = int.tryParse(clean, radix: 16);
    if (parsed == null) return const Color(0xFF7B4FC4);
    return Color(0xFF000000 | parsed);
  }
}

/// Retorno da publicação de uma mensagem (incluindo eventual resposta automática de risco).
class CommunitySendResult {
  const CommunitySendResult({
    required this.message,
    this.autoReply,
    this.riskSignal,
  });

  final CommunityMessageModel message;
  final CommunityMessageModel? autoReply;
  final CommunityRiskSignal? riskSignal;
}

/// Denúncia pendente ou resolvida na fila de moderação (US-10.3).
class ModerationReportModel {
  const ModerationReportModel({
    required this.id,
    required this.messageId,
    required this.roomSlug,
    required this.roomName,
    required this.nickname,
    required this.reason,
    required this.text,
    required this.createdAt,
    this.decision,
  });

  final String id;
  final String messageId;
  final String roomSlug;
  final String roomName;
  final String nickname;
  final String reason;
  final String text;
  final DateTime createdAt;
  final String? decision;

  bool get isPending => decision == null || decision!.isEmpty;

  String get formattedTime {
    final DateTime local = createdAt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  String get decisionLabel => switch (decision) {
        'REMOVER' => '✓ Mensagem removida da roda.',
        'BLOQUEAR' =>
          '✓ Mensagem removida. A participante ficará 24h sem enviar mensagens.',
        'MANTER' => '✓ Mensagem mantida. A denúncia foi arquivada.',
        _ => '',
      };

  ModerationReportModel copyWith({String? decision}) {
    return ModerationReportModel(
      id: id,
      messageId: messageId,
      roomSlug: roomSlug,
      roomName: roomName,
      nickname: nickname,
      reason: reason,
      text: text,
      createdAt: createdAt,
      decision: decision ?? this.decision,
    );
  }

  factory ModerationReportModel.fromJson(Map<String, dynamic> json) {
    return ModerationReportModel(
      id: json['id'].toString(),
      messageId: json['mensagemId'].toString(),
      roomSlug: (json['rodaSlug'] as String?) ?? 'acolhimento',
      roomName: (json['rodaNome'] as String?) ?? 'Acolhimento',
      nickname: (json['apelido'] as String?) ?? 'Participante',
      reason: (json['motivo'] as String?) ?? 'Denúncia',
      text: (json['texto'] as String?) ?? '',
      decision: json['decisao'] as String?,
      createdAt: json['criadoEm'] != null
          ? DateTime.tryParse(json['criadoEm'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// Alerta de risco ativo exibido no painel de moderação (US-10.3).
class ModerationRiskAlertModel {
  const ModerationRiskAlertModel({
    required this.messageId,
    required this.roomSlug,
    required this.roomName,
    required this.riskSignal,
    required this.text,
    required this.createdAt,
  });

  final String messageId;
  final String roomSlug;
  final String roomName;
  final CommunityRiskSignal riskSignal;
  final String text;
  final DateTime createdAt;

  String get formattedTime {
    final DateTime local = createdAt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  factory ModerationRiskAlertModel.fromJson(Map<String, dynamic> json) {
    return ModerationRiskAlertModel(
      messageId: json['mensagemId'].toString(),
      roomSlug: (json['rodaSlug'] as String?) ?? 'acolhimento',
      roomName: (json['rodaNome'] as String?) ?? 'Acolhimento',
      riskSignal: CommunityRiskSignal.fromApi(json['sinalRisco'] as String?) ??
          CommunityRiskSignal.riscoVida,
      text: (json['texto'] as String?) ?? '',
      createdAt: json['criadoEm'] != null
          ? DateTime.tryParse(json['criadoEm'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// Turno semanal na escala de moderação das voluntárias (US-10.4).
class ModerationShiftModel {
  const ModerationShiftModel({
    required this.id,
    required this.dayOfWeek,
    required this.timeSlot,
    required this.capacity,
    required this.occupied,
    required this.isMine,
  });

  final String id;
  final String dayOfWeek;
  final String timeSlot;
  final int capacity;
  final int occupied;
  final bool isMine;

  bool get isFull => occupied >= capacity && !isMine;

  ModerationShiftModel copyWith({int? occupied, bool? isMine}) {
    return ModerationShiftModel(
      id: id,
      dayOfWeek: dayOfWeek,
      timeSlot: timeSlot,
      capacity: capacity,
      occupied: occupied ?? this.occupied,
      isMine: isMine ?? this.isMine,
    );
  }

  factory ModerationShiftModel.fromJson(Map<String, dynamic> json) {
    return ModerationShiftModel(
      id: json['id'].toString(),
      dayOfWeek: (json['diaSemana'] as String?) ?? '',
      timeSlot: (json['horario'] as String?) ?? '',
      capacity: (json['vagas'] as num?)?.toInt() ?? 2,
      occupied: (json['ocupadas'] as num?)?.toInt() ?? 0,
      isMine: (json['minha'] as bool?) ?? false,
    );
  }
}

/// Snapshot consolidado da moderação das rodas e turnos (US-10.3 + US-10.4).
class ModerationDashboardModel {
  const ModerationDashboardModel({
    required this.riskAlerts,
    required this.reports,
    required this.shifts,
    required this.isLocalFallback,
  });

  final List<ModerationRiskAlertModel> riskAlerts;
  final List<ModerationReportModel> reports;
  final List<ModerationShiftModel> shifts;
  final bool isLocalFallback;

  int get pendingReportsCount =>
      reports.where((ModerationReportModel r) => r.isPending).length;

  ModerationShiftModel? get nextShift {
    for (final ModerationShiftModel s in shifts) {
      if (s.isMine) return s;
    }
    return null;
  }
}
