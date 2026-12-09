import 'package:elas_por_elas_mobile/data/models/tipo_servico_model.dart';
import 'package:elas_por_elas_mobile/data/repositories/admin_units_repository.dart';
import 'package:elas_por_elas_mobile/ui/core/theme/app_theme.dart';
import 'package:elas_por_elas_mobile/ui/features/admin_panel/views/admin_unit_form_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'AdminUnitFormView valida coordenadas parciais e permite limpar pin e submeter',
    (WidgetTester tester) async {
      AdminUnitPayload? submittedPayload;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: AdminUnitFormView(
            serviceTypes: const <TipoServicoModel>[
              TipoServicoModel(
                id: 'ts-1',
                codigo: 'PSICOLOGICO',
                nome: 'Atendimento psicológico',
              ),
            ],
            onSubmit: (AdminUnitPayload payload) async {
              submittedPayload = payload;
              return null;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Preenche nome, categoria e município
      await tester.enterText(
        find.byKey(const Key('admin_unit_name')),
        'Casa da Mulher Pernambucana',
      );
      await tester.tap(find.byKey(const Key('admin_unit_category')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Centro de referência').last);
      await tester.pumpAndSettle();

      final Finder mainScroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.byKey(const Key('admin_unit_city')),
        200,
        scrollable: mainScroll,
      );
      await tester.enterText(
        find.byKey(const Key('admin_unit_city')),
        'Recife',
      );

      // Informa apenas latitude (sem longitude) -> deve exibir erro de coordenadas
      await tester.scrollUntilVisible(
        find.byKey(const Key('admin_unit_lat')),
        250,
        scrollable: mainScroll,
      );
      await tester.enterText(
        find.byKey(const Key('admin_unit_lat')),
        '-8.0597',
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('admin_unit_submit')),
        250,
        scrollable: mainScroll,
      );
      await tester.tap(find.byKey(const Key('admin_unit_submit')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_coords_error')), findsOneWidget);
      expect(submittedPayload, isNull);

      // Limpa o pin e submete novamente -> sucesso
      await tester.tap(find.byKey(const Key('admin_clear_pin')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('admin_unit_submit')));
      await tester.pumpAndSettle();

      expect(submittedPayload, isNotNull);
      expect(submittedPayload!.nome, 'Casa da Mulher Pernambucana');
      expect(submittedPayload!.cidade, 'Recife');
      expect(submittedPayload!.latitude, isNull);
    },
  );
}
