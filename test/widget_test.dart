import 'package:flutter_test/flutter_test.dart';

import 'package:caderno_do_balcao/main.dart';

void main() {
  testWidgets('o app abre e mostra o nome na tela vazia', (tester) async {
    await tester.pumpWidget(const CadernoDoBalcaoApp());

    expect(find.text('Caderno do Balcão'), findsOneWidget);
  });
}
