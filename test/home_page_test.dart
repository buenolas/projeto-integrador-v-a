import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:caderno_do_balcao/pages/clientes/clientes_lista_page.dart';
import 'package:caderno_do_balcao/pages/home_page.dart';
import 'package:caderno_do_balcao/pages/produtos/estoque_baixo_page.dart';
import 'package:caderno_do_balcao/pages/produtos/produtos_lista_page.dart';
import 'package:caderno_do_balcao/tema.dart';

/// Testes do cartão N01: a tela inicial mostra nome e logotipo, e cada botão
/// leva à tela certa.
Future<void> abrirHome(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(theme: temaDoBalcao(), home: const HomePage()),
  );
}

void main() {
  testWidgets('mostra nome, logotipo e os três botões do menu', (tester) async {
    await abrirHome(tester);

    expect(find.text('Caderno do Balcão'), findsOneWidget);
    expect(find.bySemanticsLabel('Logotipo do Caderno do Balcão'), findsOne);
    expect(find.text('Produtos'), findsOneWidget);
    expect(find.text('Clientes'), findsOneWidget);
    expect(find.text('Estoque baixo'), findsOneWidget);
  });

  final destinos = <String, Type>{
    'Produtos': ProdutosListaPage,
    'Clientes': ClientesListaPage,
    'Estoque baixo': EstoqueBaixoPage,
  };

  destinos.forEach((botao, tela) {
    testWidgets('o botão "$botao" abre a tela certa e volta', (tester) async {
      await abrirHome(tester);

      await tester.tap(find.text(botao));
      await tester.pumpAndSettle();

      expect(find.byType(tela), findsOneWidget);
      expect(find.widgetWithText(AppBar, botao), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
