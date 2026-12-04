import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:caderno_do_balcao/main.dart';
import 'package:caderno_do_balcao/tema.dart';

void main() {
  testWidgets('o app abre na tela inicial com o tema da ferragem', (
    tester,
  ) async {
    await tester.pumpWidget(const CadernoDoBalcaoApp());

    expect(find.text('Caderno do Balcão'), findsOneWidget);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.colorScheme.primary, CoresDoBalcao.laranja);
  });
}
