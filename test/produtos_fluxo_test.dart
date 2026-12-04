import 'package:ferragista_dominio/produto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio/app_de_teste.dart';

/// Fluxos de produto de ponta a ponta, com o repositório em memória do
/// pacote do Lucas: P06 (lista e busca), P07 (formulário), P08 (detalhe e
/// exclusão) e E02 (entrada, saída e estoque baixo).
void main() {
  Future<void> preencher(WidgetTester tester, String rotulo, String texto) =>
      tester.enterText(find.widgetWithText(TextFormField, rotulo), texto);

  Future<void> movimentar(
    WidgetTester tester,
    String botao,
    String quantidade,
  ) async {
    await tocar(tester, botao);
    await tester.enterText(find.byType(TextFormField), quantidade);
    await tocar(tester, 'Confirmar');
  }

  testWidgets('P06/P07: lista vazia, cadastro e produto na lista', (
    tester,
  ) async {
    await abrirApp(tester);
    await tocar(tester, 'Produtos');
    expect(find.textContaining('Nenhum produto cadastrado ainda.'), findsOne);

    await tocar(tester, 'Novo produto');
    await preencher(tester, 'Código *', 'TRN-10');
    await preencher(tester, 'Nome *', 'Trena 5 m');
    await preencher(tester, 'Preço de venda (R\$) *', '24,90');
    await preencher(tester, 'Quantidade em estoque (un) *', '8');
    await tocar(tester, 'Salvar');

    expect(find.text('Produto cadastrado.'), findsOneWidget);
    expect(find.text('Trena 5 m'), findsOneWidget);
    expect(find.text(r'R$ 24,90'), findsOneWidget);
    expect(find.text('Cód. TRN-10 · 8 un'), findsOneWidget);
  });

  testWidgets('P06: busca sem acento e por código, com aviso de nada achado', (
    tester,
  ) async {
    await abrirApp(tester, produtos: await produtosDeExemplo());
    await tocar(tester, 'Produtos');
    expect(find.text('Martelo de unha 27 mm'), findsOneWidget);
    expect(find.text('Cimento Votorán 50 kg'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'votoran');
    await tester.pumpAndSettle();
    expect(find.text('Cimento Votorán 50 kg'), findsOneWidget);
    expect(find.text('Martelo de unha 27 mm'), findsNothing);

    await tester.enterText(find.byType(TextField), 'mrt');
    await tester.pumpAndSettle();
    expect(find.text('Martelo de unha 27 mm'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum produto encontrado para "xyz".'), findsOneWidget);
  });

  testWidgets('P07: código repetido mostra o erro do banco e mantém o '
      'formulário aberto', (tester) async {
    await abrirApp(tester, produtos: await produtosDeExemplo());
    await tocar(tester, 'Produtos');
    await tocar(tester, 'Novo produto');
    await preencher(tester, 'Código *', 'MRT-27');
    await preencher(tester, 'Nome *', 'Outro martelo');
    await preencher(tester, 'Preço de venda (R\$) *', '10');
    await tocar(tester, 'Salvar');

    expect(find.text('Código de produto já cadastrado.'), findsOneWidget);
    expect(find.text('Novo produto'), findsOneWidget);
  });

  testWidgets('E02: produto com estoque baixo aparece destacado na lista', (
    tester,
  ) async {
    await abrirApp(tester, produtos: await produtosDeExemplo());
    await tocar(tester, 'Produtos');

    expect(find.text('Cód. CIM-50 · 2 un · Estoque baixo'), findsOneWidget);
    expect(find.text('Cód. MRT-27 · 12 un'), findsOneWidget);
  });

  testWidgets('P08: detalhe mostra os dados e a edição atualiza a tela', (
    tester,
  ) async {
    await abrirApp(tester, produtos: await produtosDeExemplo());
    await tocar(tester, 'Produtos');
    await tocar(tester, 'Martelo de unha 27 mm');

    expect(find.text('MRT-27'), findsOneWidget);
    expect(find.text('Ferramentas'), findsOneWidget);
    expect(find.text(r'R$ 39,90'), findsOneWidget);
    expect(find.text('12 un'), findsOneWidget);

    await tocar(tester, 'Editar');
    await preencher(tester, 'Preço de venda (R\$) *', '42');
    await tocar(tester, 'Salvar');

    expect(find.text('Produto atualizado.'), findsOneWidget);
    expect(find.text(r'R$ 42,00'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(r'R$ 42,00'), findsOneWidget);
  });

  testWidgets('E02: entrada e saída de estoque, sem deixar ficar negativo', (
    tester,
  ) async {
    final repositorio = await produtosDeExemplo();
    await abrirApp(tester, produtos: repositorio);
    await tocar(tester, 'Produtos');
    await tocar(tester, 'Martelo de unha 27 mm');

    await movimentar(tester, 'Entrada', '5');
    expect(
      find.text('Entrada de 5 un registrada. Estoque: 17 un.'),
      findsOneWidget,
    );
    expect(find.text('17 un'), findsOneWidget);

    await movimentar(tester, 'Saída', '20');
    expect(
      find.text('Saída maior que o estoque atual (17 un).'),
      findsOneWidget,
    );
    expect(find.text('17 un'), findsOneWidget);

    await movimentar(tester, 'Saída', '15');
    expect(find.text('2 un'), findsOneWidget);
    expect(
      find.text('Estoque baixo: hora de repor este produto.'),
      findsOneWidget,
    );

    final salvo = (await repositorio.listar(busca: 'MRT-27')).single;
    expect(salvo.quantidade, 2);
  });

  testWidgets('P08: excluir pede confirmação; cancelar não apaga', (
    tester,
  ) async {
    final repositorio = await produtosDeExemplo();
    await abrirApp(tester, produtos: repositorio);
    await tocar(tester, 'Produtos');
    await tocar(tester, 'Martelo de unha 27 mm');

    await tocar(tester, 'Excluir produto');
    expect(find.text('Excluir produto?'), findsOneWidget);
    await tocar(tester, 'Cancelar');
    expect(find.text('MRT-27'), findsOneWidget);

    await tocar(tester, 'Excluir produto');
    await tocar(tester, 'Excluir');

    expect(find.text('Produto excluído.'), findsOneWidget);
    expect(find.text('Martelo de unha 27 mm'), findsNothing);
    expect(find.text('Cimento Votorán 50 kg'), findsOneWidget);
    expect((await repositorio.listar()).map((Produto p) => p.codigo), [
      'CIM-50',
    ]);
  });

  testWidgets('E02: tela de estoque baixo lista só o que precisa repor e '
      'some depois da entrada', (tester) async {
    await abrirApp(tester, produtos: await produtosDeExemplo());
    await tocar(tester, 'Estoque baixo');

    expect(find.text('Cimento Votorán 50 kg'), findsOneWidget);
    expect(find.text('Martelo de unha 27 mm'), findsNothing);

    await tocar(tester, 'Cimento Votorán 50 kg');
    await movimentar(tester, 'Entrada', '10');
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Nenhum produto com estoque baixo.'), findsOneWidget);
  });
}
