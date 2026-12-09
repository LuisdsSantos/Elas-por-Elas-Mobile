import 'package:elas_por_elas_mobile/domain/services/community_safety_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CommunitySafetyGuard', () {
    test('detecta telefone, e-mail, CPF e endereço como dados pessoais', () {
      expect(
        CommunitySafetyGuard.containsPersonalData('Me chama no (81) 99999-1234'),
        isTrue,
      );
      expect(
        CommunitySafetyGuard.containsPersonalData('Meu email é maria@teste.com'),
        isTrue,
      );
      expect(
        CommunitySafetyGuard.containsPersonalData('CPF 123.456.789-00'),
        isTrue,
      );
      expect(
        CommunitySafetyGuard.containsPersonalData('Moro na Rua das Flores 12'),
        isTrue,
      );
      expect(
        CommunitySafetyGuard.containsPersonalData('Hoje consegui conversar e me sinto mais leve.'),
        isFalse,
      );
    });

    test('valida apelidos bloqueando curtos, PII, números longos e reservados', () {
      expect(CommunitySafetyGuard.validateNickname('A'), isNotNull);
      expect(CommunitySafetyGuard.validateNickname('ana1234'), isNotNull);
      expect(CommunitySafetyGuard.validateNickname('Moderação'), isNotNull);
      expect(CommunitySafetyGuard.validateNickname('Girassol'), isNotNull);
      expect(CommunitySafetyGuard.validateNickname('a@b.com'), isNotNull);
      expect(CommunitySafetyGuard.validateNickname('Brisa'), isNull);
    });

    test('detecta sinais de perigo imediato (190) e risco à vida (188)', () {
      expect(
        CommunitySafetyGuard.detectRisk('Socorro, ele está aqui em casa'),
        CommunityRiskSignal.perigoAgora,
      );
      expect(
        CommunitySafetyGuard.detectRisk('Não quero mais viver assim'),
        CommunityRiskSignal.riscoVida,
      );
      expect(
        CommunitySafetyGuard.detectRisk('Obrigada pelo acolhimento de todas'),
        isNull,
      );
    });
  });
}
