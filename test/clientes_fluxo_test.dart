import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio/app_de_teste.dart';

/// Fluxos de cliente de ponta a ponta, com o repositório em memória do
/// pacote do Lucas: C06 (lista e busca), C07 (formulário) e C08 (detalhe e
/// exclusão).
void main() {
  Future<void> preencher(WidgetTester tester, String rotulo, String texto) =>
      tester.enterText(find.widgetWithText(TextFormField, rotulo), texto);

  Future<void> buscar(WidgetTester tester, String texto) async {
    await tester.enterText(find.byType(TextField), texto);
    await tester.pumpAndSettle();
  }

  testWidgets('C06/C07: lista vazia, cadastro e cliente na lista', (
    tester,
  ) async {
    await abrirApp(tester);
    await tocar(tester, 'Clientes');
    expect(find.textContaining('Nenhum cliente cadastrado ainda.'), findsOne);

    await tocar(tester, 'Novo cliente');
    await preencher(tester, 'Nome *', 'Construtora Exemplo');
    await preencher(tester, 'Telefone com DDD *', '(62) 98888-7777');
    await tocar(tester, 'Salvar');

    expect(find.text('Cliente cadastrado.'), findsOneWidget);
    expect(find.text('Construtora Exemplo'), findsOneWidget);
    expect(find.text('(62) 98888-7777'), findsOneWidget);
  });

  testWidgets('telefone digitado só com números aparece formatado', (
    tester,
  ) async {
    await abrirApp(tester);
    await tocar(tester, 'Clientes');
    await tocar(tester, 'Novo cliente');
    await preencher(tester, 'Nome *', 'Construtora Exemplo');
    await preencher(tester, 'Telefone com DDD *', '62988887777');
    await tocar(tester, 'Salvar');

    // Na lista e no detalhe.
    expect(find.text('(62) 98888-7777'), findsOneWidget);
    await tocar(tester, 'Construtora Exemplo');
    expect(find.text('(62) 98888-7777'), findsOneWidget);
  });

  testWidgets('C06: busca por nome sem acento e por números do telefone', (
    tester,
  ) async {
    await abrirApp(tester, clientes: await clientesDeExemplo());
    await tocar(tester, 'Clientes');
    expect(find.text('José da Obra'), findsOneWidget);
    expect(find.text('Ângela Reformas'), findsOneWidget);

    await buscar(tester, 'angela');
    expect(find.text('Ângela Reformas'), findsOneWidget);
    expect(find.text('José da Obra'), findsNothing);

    await buscar(tester, '62 9999');
    expect(find.text('José da Obra'), findsOneWidget);
    expect(find.text('Ângela Reformas'), findsNothing);

    await buscar(tester, 'Pedro');
    expect(find.text('Nenhum cliente encontrado para "Pedro".'), findsOne);
  });

  testWidgets('C08: detalhe mostra os dados e a edição atualiza a tela', (
    tester,
  ) async {
    await abrirApp(tester, clientes: await clientesDeExemplo());
    await tocar(tester, 'Clientes');
    await tocar(tester, 'Ângela Reformas');

    expect(find.text('(62) 3210-5555'), findsOneWidget);
    expect(find.text('angela@exemplo.com'), findsOneWidget);

    await tocar(tester, 'Editar');
    await preencher(tester, 'Observações', 'Paga no fim do mês');
    await tocar(tester, 'Salvar');

    expect(find.text('Cliente atualizado.'), findsOneWidget);
    expect(find.text('Paga no fim do mês'), findsOneWidget);
  });

  testWidgets('C08: excluir pede confirmação e tira o cliente da lista', (
    tester,
  ) async {
    final repositorio = await clientesDeExemplo();
    await abrirApp(tester, clientes: repositorio);
    await tocar(tester, 'Clientes');
    await tocar(tester, 'José da Obra');

    await tocar(tester, 'Excluir cliente');
    expect(find.text('Excluir cliente?'), findsOneWidget);
    await tocar(tester, 'Excluir');

    expect(find.text('Cliente excluído.'), findsOneWidget);
    expect(find.text('José da Obra'), findsNothing);
    expect(find.text('Ângela Reformas'), findsOneWidget);
    expect((await repositorio.listar()).length, 1);
  });
}
