import 'package:elas_por_elas_mobile/domain/models/support_result_item.dart';
import 'package:elas_por_elas_mobile/domain/models/triage_models.dart';
import 'package:elas_por_elas_mobile/domain/use_cases/triage_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TriageEngine', () {
    test('todos os nós da árvore apontam para perguntas ou resultados válidos', () {
      for (final TriageQuestion q in TriageEngine.questions.values) {
        final bool validYes = TriageEngine.questions.containsKey(q.proximoSeSim) ||
            TriageEngine.outcomes.containsKey(q.proximoSeSim);
        final bool validNo = TriageEngine.questions.containsKey(q.proximoSeNao) ||
            TriageEngine.outcomes.containsKey(q.proximoSeNao);

        expect(validYes, isTrue, reason: 'Destino Sim inválido em ${q.id}');
        expect(validNo, isTrue, reason: 'Destino Não inválido em ${q.id}');
      }
      expect(TriageEngine.questions.length, 9);
      expect(TriageEngine.outcomes.length, 9);
    });

    test('filterResults respeita lista de exclusão (excluirTipos) e prioriza bairro', () {
      const List<SupportResultItem> items = <SupportResultItem>[
        SupportResultItem(
          id: 'deam',
          type: SupportDestinationType.unidade,
          nome: 'DEAM Santo Amaro',
          municipio: 'Recife',
          bairro: 'Santo Amaro',
          telefone: '(81) 3184-3352',
          descricao: 'Delegacia',
          servicosCodigos: <String>['DELEGACIA', 'VIOLENCIA_DOMESTICA'],
          modalidades: <String>['PRESENCIAL'],
        ),
        SupportResultItem(
          id: 'crm-varzea',
          type: SupportDestinationType.unidade,
          nome: 'Apoio Várzea',
          municipio: 'Recife',
          bairro: 'Várzea',
          telefone: '(81) 3000-0001',
          descricao: 'Acolhimento',
          servicosCodigos: <String>['VIOLENCIA_DOMESTICA', 'PSICOLOGICO'],
          modalidades: <String>['PRESENCIAL'],
        ),
        SupportResultItem(
          id: 'crm-bv',
          type: SupportDestinationType.unidade,
          nome: 'Centro Clarice Lispector',
          municipio: 'Recife',
          bairro: 'Boa Vista',
          telefone: '(81) 3355-3008',
          descricao: 'Acolhimento completo',
          servicosCodigos: <String>['VIOLENCIA_DOMESTICA', 'PSICOLOGICO'],
          modalidades: <String>['PRESENCIAL', 'WHATSAPP'],
        ),
      ];

      final TriageOutcome centroOutcome = TriageEngine.outcomes['centro']!;
      final TriageSearchOutput output = TriageEngine.filterResults(
        allItems: items,
        outcome: centroOutcome,
        municipio: 'Recife',
        bairro: 'Boa Vista',
      );

      // DEAM deve ser excluída pois centro exclui DELEGACIA
      expect(output.items.map((SupportResultItem e) => e.id), <String>[
        'crm-bv',
        'crm-varzea',
      ]);
      expect(output.matchesInNeighborhood, 1);
      expect(output.summary, contains('mostrados primeiro'));
    });

    test('normalização de bairro funciona mesmo sem acentos', () {
      const List<SupportResultItem> items = <SupportResultItem>[
        SupportResultItem(
          id: '1',
          type: SupportDestinationType.profissional,
          nome: 'Enfermeira Voluntária',
          municipio: 'Recife',
          bairro: 'Várzea',
          telefone: '(81) 90000-0000',
          descricao: 'Saúde da mulher',
          servicosCodigos: <String>['SAUDE_MULHER'],
          modalidades: <String>['ONLINE'],
        ),
      ];

      final TriageSearchOutput output = TriageEngine.filterResults(
        allItems: items,
        outcome: TriageEngine.outcomes['saudeMulher']!,
        municipio: 'Recife',
        bairro: 'varzea',
      );

      expect(output.matchesInNeighborhood, 1);
      expect(output.items, hasLength(1));
    });
  });
}
