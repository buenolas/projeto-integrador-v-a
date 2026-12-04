import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:caderno_do_balcao/tema.dart';

import 'apoio/app_de_teste.dart';

void main() {
  testWidgets('o app abre na tela inicial com o tema da ferragem', (
    tester,
  ) async {
    await abrirApp(tester);

    expect(find.text('Caderno do Balcão'), findsOneWidget);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.colorScheme.primary, CoresDoBalcao.laranja);
  });
}
