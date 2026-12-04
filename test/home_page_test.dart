import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:caderno_do_balcao/pages/clientes/clientes_lista_page.dart';
import 'package:caderno_do_balcao/pages/home_page.dart';
import 'package:caderno_do_balcao/pages/produtos/estoque_baixo_page.dart';
import 'package:caderno_do_balcao/pages/produtos/produtos_lista_page.dart';
import 'package:caderno_do_balcao/dados_demonstracao.dart';
import 'package:ferragista_dominio/insercao.dart';

import 'apoio/app_de_teste.dart';

/// Testes do cartão N01: a tela inicial mostra nome e logotipo, e cada botão
/// leva à tela certa.
void main() {
  testWidgets('mostra nome, logotipo e os três botões do menu', (tester) async {
    await abrirApp(tester);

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
      await abrirApp(tester);

      await tocar(tester, botao);

      expect(find.byType(tela), findsOneWidget);
      expect(find.widgetWithText(AppBar, botao), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
    });
  });

  testWidgets('abre amostras em repositorios separados dos dados principais', (
    tester,
  ) async {
    final produtosPrincipais = ProdutosEmMemoria();
    final clientesPrincipais = ClientesEmMemoria();
    final produtosDemo = ProdutosEmMemoria();
    final clientesDemo = ClientesEmMemoria();
    Future<void> abrirDemonstracao(BuildContext context) async {
      await carregarDadosDemonstracao(
        produtos: produtosDemo,
        clientes: clientesDemo,
      );
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => HomePage(
            produtos: produtosDemo,
            clientes: clientesDemo,
            modoDemonstracao: true,
          ),
        ),
      );
    }

    await abrirApp(
      tester,
      produtos: produtosPrincipais,
      clientes: clientesPrincipais,
      abrirDemonstracao: abrirDemonstracao,
    );

    await tocar(tester, 'Abrir demonstração com dados fictícios');
    expect(find.text('Abrir ambiente de demonstração?'), findsOneWidget);
    expect(await produtosPrincipais.listar(), isEmpty);
    expect(await clientesPrincipais.listar(), isEmpty);

    await tocar(tester, 'Abrir demonstração');
    expect(find.text('Demonstração com dados fictícios'), findsOneWidget);
    expect(await produtosDemo.listar(), hasLength(10));
    expect(await clientesDemo.listar(), hasLength(5));
    expect(await produtosPrincipais.listar(), isEmpty);
    expect(await clientesPrincipais.listar(), isEmpty);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, 'Abrir demonstração com dados fictícios');
    await tocar(tester, 'Abrir demonstração');
    expect(await produtosDemo.listar(), hasLength(10));
    expect(await clientesDemo.listar(), hasLength(5));
    expect(await produtosPrincipais.listar(), isEmpty);
    expect(await clientesPrincipais.listar(), isEmpty);
  });

  testWidgets('falha ao abrir a demonstração mostra mensagem simples', (
    tester,
  ) async {
    await abrirApp(
      tester,
      abrirDemonstracao: (_) async =>
          throw StateError('database is locked (code 5)'),
    );

    await tocar(tester, 'Abrir demonstração com dados fictícios');
    await tocar(tester, 'Abrir demonstração');

    expect(
      find.text('Não foi possível abrir a demonstração. Tente de novo.'),
      findsOneWidget,
    );
    expect(find.textContaining('database is locked'), findsNothing);
    expect(find.text('Abrir demonstração com dados fictícios'), findsOneWidget);
  });
}
