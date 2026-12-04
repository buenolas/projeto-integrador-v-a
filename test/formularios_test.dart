import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:caderno_do_balcao/pages/clientes/cliente_form_page.dart';
import 'package:caderno_do_balcao/pages/produtos/produto_form_page.dart';
import 'package:caderno_do_balcao/tema.dart';

/// Abre [formulario] por cima de uma tela vazia e devolve uma função que lê o
/// resultado entregue pelo `Navigator.pop` ao salvar.
Future<Object? Function()> abrir(WidgetTester tester, Widget formulario) async {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  Object? resultado;
  await tester.pumpWidget(
    MaterialApp(
      theme: temaDoBalcao(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              resultado = await Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => formulario));
            },
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return () => resultado;
}

Future<void> preencher(WidgetTester tester, String rotulo, String texto) =>
    tester.enterText(find.widgetWithText(TextFormField, rotulo), texto);

Future<void> salvar(WidgetTester tester) async {
  await tester.tap(find.text('Salvar'));
  await tester.pumpAndSettle();
}

void main() {
  group('formulário de produto (P07)', () {
    late List<Produto> gravados;
    Future<void> gravar(Produto p) async => gravados.add(p);

    setUp(() => gravados = []);

    testWidgets('não salva vazio e mostra os campos obrigatórios', (
      tester,
    ) async {
      final resultado = await abrir(tester, ProdutoFormPage(aoSalvar: gravar));
      expect(find.text('Novo produto'), findsOneWidget);

      await salvar(tester);

      expect(find.text('Informe o código.'), findsOneWidget);
      expect(find.text('Informe o nome.'), findsOneWidget);
      expect(find.text('Informe o preço de venda.'), findsOneWidget);
      expect(find.byType(ProdutoFormPage), findsOneWidget);
      expect(gravados, isEmpty);
      expect(resultado(), isNull);
    });

    testWidgets('recusa preço e quantidade negativos', (tester) async {
      await abrir(tester, ProdutoFormPage(aoSalvar: gravar));
      await preencher(tester, 'Código *', 'MRT-01');
      await preencher(tester, 'Nome *', 'Martelo');
      await preencher(tester, 'Preço de venda (R\$) *', '-5');
      await preencher(tester, 'Quantidade em estoque (un) *', '-1');

      await salvar(tester);

      expect(find.text('O valor não pode ser negativo.'), findsNWidgets(2));
      expect(gravados, isEmpty);
    });

    testWidgets('converte reais em centavos e salva o produto', (tester) async {
      final resultado = await abrir(tester, ProdutoFormPage(aoSalvar: gravar));
      await preencher(tester, 'Código *', ' MRT-01 ');
      await preencher(tester, 'Nome *', 'Martelo de unha 27 mm');
      await preencher(tester, 'Categoria', 'Ferramentas');
      await preencher(tester, 'Preço de venda (R\$) *', '39,90');
      await preencher(tester, 'Preço de custo (R\$)', '25.5');
      await preencher(tester, 'Quantidade em estoque (un) *', '12');
      await preencher(tester, 'Estoque mínimo (un)', '3');

      await salvar(tester);

      expect(find.byType(ProdutoFormPage), findsNothing);
      final p = gravados.single;
      expect(resultado(), same(p));
      expect(p.codigo, 'MRT-01');
      expect(p.nome, 'Martelo de unha 27 mm');
      expect(p.categoria, 'Ferramentas');
      expect(p.unidade, 'un');
      expect(p.precoCentavos, 3990);
      expect(p.precoCustoCentavos, 2550);
      expect(p.quantidade, 12);
      expect(p.estoqueMinimo, 3);
      expect(p.fornecedor, isNull);
    });

    testWidgets('se o repositório recusar, mostra o erro e não fecha', (
      tester,
    ) async {
      await abrir(
        tester,
        ProdutoFormPage(
          aoSalvar: (_) async =>
              throw StateError('Código de produto já cadastrado.'),
        ),
      );
      await preencher(tester, 'Código *', 'MRT-01');
      await preencher(tester, 'Nome *', 'Martelo');
      await preencher(tester, 'Preço de venda (R\$) *', '10');

      await salvar(tester);

      expect(find.text('Código de produto já cadastrado.'), findsOneWidget);
      expect(find.byType(ProdutoFormPage), findsOneWidget);
      expect(find.text('Martelo'), findsOneWidget);
    });

    testWidgets('na edição, preenche os campos e mantém id e data', (
      tester,
    ) async {
      final criado = DateTime.utc(2026, 12, 4, 10);
      await abrir(
        tester,
        ProdutoFormPage(
          aoSalvar: gravar,
          inicial: Produto(
            id: 7,
            codigo: 'PRF-6',
            nome: 'Parafuso 6 mm',
            precoCentavos: 1250,
            quantidade: 40,
            estoqueMinimo: 10,
            fornecedor: 'Fornecedor Exemplo',
            criadoEm: criado,
          ),
        ),
      );
      expect(find.text('Editar produto'), findsOneWidget);
      expect(find.text('12,50'), findsOneWidget);
      expect(find.text('Parafuso 6 mm'), findsOneWidget);

      await preencher(tester, 'Quantidade em estoque (un) *', '35');
      await salvar(tester);

      final p = gravados.single;
      expect(p.id, 7);
      expect(p.criadoEm, criado);
      expect(p.quantidade, 35);
      expect(p.precoCentavos, 1250);
      expect(p.fornecedor, 'Fornecedor Exemplo');
    });
  });

  group('formulário de cliente (C07)', () {
    late List<Cliente> gravados;
    Future<Cliente> gravar(Cliente c) async {
      gravados.add(c);
      return c.copyWith(id: c.id ?? 99);
    }

    setUp(() => gravados = []);

    testWidgets('nome e telefone são obrigatórios', (tester) async {
      await abrir(tester, ClienteFormPage(aoSalvar: gravar));
      expect(find.text('Novo cliente'), findsOneWidget);

      await salvar(tester);

      expect(find.text('Informe o nome.'), findsOneWidget);
      expect(find.text('Informe o telefone.'), findsOneWidget);
      expect(gravados, isEmpty);
    });

    testWidgets('e-mail preenchido precisa ser válido', (tester) async {
      await abrir(tester, ClienteFormPage(aoSalvar: gravar));
      await preencher(tester, 'Nome *', 'José da Obra');
      await preencher(tester, 'Telefone com DDD *', '(62) 99999-1234');
      await preencher(tester, 'E-mail', 'jose@obra');

      await salvar(tester);

      expect(find.text('Digite um e-mail válido.'), findsOneWidget);
      expect(gravados, isEmpty);
    });

    testWidgets('salva e devolve o cliente com o id do repositório', (
      tester,
    ) async {
      final resultado = await abrir(tester, ClienteFormPage(aoSalvar: gravar));
      await preencher(tester, 'Nome *', ' José da Obra ');
      await preencher(tester, 'Telefone com DDD *', '(62) 99999-1234');
      await preencher(tester, 'Observações', 'Compra fiado');

      await salvar(tester);

      final c = gravados.single;
      expect(c.nome, 'José da Obra');
      expect(c.telefone, '(62) 99999-1234');
      expect(c.email, isNull);
      expect(c.observacoes, 'Compra fiado');
      expect((resultado() as Cliente).id, 99);
    });

    testWidgets('na edição, mantém id e data', (tester) async {
      final criado = DateTime.utc(2026, 12, 4, 10);
      await abrir(
        tester,
        ClienteFormPage(
          aoSalvar: gravar,
          inicial: Cliente(
            id: 3,
            nome: 'Maria',
            telefone: '6232101234',
            email: 'maria@exemplo.com',
            criadoEm: criado,
          ),
        ),
      );
      expect(find.text('Editar cliente'), findsOneWidget);
      expect(find.text('maria@exemplo.com'), findsOneWidget);

      await salvar(tester);

      final c = gravados.single;
      expect(c.id, 3);
      expect(c.criadoEm, criado);
      expect(c.nome, 'Maria');
    });
  });

  group('voltar sem salvar', () {
    testWidgets('formulário sem mudanças fecha direto', (tester) async {
      await abrir(tester, ProdutoFormPage(aoSalvar: (_) async {}));

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Descartar alterações?'), findsNothing);
      expect(find.byType(ProdutoFormPage), findsNothing);
    });

    testWidgets('com algo digitado, pergunta antes de descartar', (
      tester,
    ) async {
      final gravados = <Produto>[];
      await abrir(
        tester,
        ProdutoFormPage(aoSalvar: (p) async => gravados.add(p)),
      );
      await preencher(tester, 'Nome *', 'Martelo');
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Descartar alterações?'), findsOneWidget);

      // Continuar editando: o que foi digitado continua lá.
      await tester.tap(find.text('Continuar editando'));
      await tester.pumpAndSettle();
      expect(find.byType(ProdutoFormPage), findsOneWidget);
      expect(find.text('Martelo'), findsOneWidget);

      // Descartar: fecha sem gravar.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(find.byType(ProdutoFormPage), findsNothing);
      expect(gravados, isEmpty);
    });

    testWidgets('na edição do cliente, mudar um campo também pergunta', (
      tester,
    ) async {
      await abrir(
        tester,
        ClienteFormPage(
          aoSalvar: (c) async => c,
          inicial: const Cliente(id: 1, nome: 'Maria', telefone: '6232101234'),
        ),
      );
      await preencher(tester, 'Observações', 'Compra fiado');
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Descartar alterações?'), findsOneWidget);
    });

    testWidgets('depois de salvar, fecha sem perguntar', (tester) async {
      await abrir(tester, ClienteFormPage(aoSalvar: (c) async => c));
      await preencher(tester, 'Nome *', 'José da Obra');
      await preencher(tester, 'Telefone com DDD *', '62999991234');

      await salvar(tester);

      expect(find.text('Descartar alterações?'), findsNothing);
      expect(find.byType(ClienteFormPage), findsNothing);
    });
  });

  testWidgets('teclado: nome do produto com maiúscula e código em maiúsculas', (
    tester,
  ) async {
    TextCapitalization capitalizacao(String rotulo) => tester
        .widget<TextField>(
          find.descendant(
            of: find.widgetWithText(TextFormField, rotulo),
            matching: find.byType(TextField),
          ),
        )
        .textCapitalization;

    await abrir(tester, ProdutoFormPage(aoSalvar: (_) async {}));
    expect(capitalizacao('Código *'), TextCapitalization.characters);
    expect(capitalizacao('Nome *'), TextCapitalization.sentences);
    expect(capitalizacao('Preço de venda (R\$) *'), TextCapitalization.none);
  });

  testWidgets('teclado: nome do cliente com maiúscula em cada palavra', (
    tester,
  ) async {
    TextCapitalization capitalizacao(String rotulo) => tester
        .widget<TextField>(
          find.descendant(
            of: find.widgetWithText(TextFormField, rotulo),
            matching: find.byType(TextField),
          ),
        )
        .textCapitalization;

    await abrir(tester, ClienteFormPage(aoSalvar: (c) async => c));
    expect(capitalizacao('Nome *'), TextCapitalization.words);
    expect(capitalizacao('E-mail'), TextCapitalization.none);
    expect(capitalizacao('Observações'), TextCapitalization.sentences);
  });
}
