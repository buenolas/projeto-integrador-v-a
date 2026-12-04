import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:caderno_do_balcao/pages/clientes/cliente_form_page.dart';
import 'package:caderno_do_balcao/pages/produtos/produto_form_page.dart';
import 'package:caderno_do_balcao/tema.dart';

/// Abre [formulario] por cima de uma tela vazia e devolve uma função que lê o
/// resultado entregue pelo `Navigator.pop` ao salvar.
Future<Map<String, Object?>? Function()> abrir(
  WidgetTester tester,
  Widget formulario,
) async {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  Map<String, Object?>? resultado;
  await tester.pumpWidget(
    MaterialApp(
      theme: temaDoBalcao(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              resultado = await Navigator.of(context)
                  .push<Map<String, Object?>>(
                    MaterialPageRoute(builder: (_) => formulario),
                  );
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
    testWidgets('não salva vazio e mostra os campos obrigatórios', (
      tester,
    ) async {
      final resultado = await abrir(tester, const ProdutoFormPage());
      expect(find.text('Novo produto'), findsOneWidget);

      await salvar(tester);

      expect(find.text('Informe o código.'), findsOneWidget);
      expect(find.text('Informe o nome.'), findsOneWidget);
      expect(find.text('Informe o preço de venda.'), findsOneWidget);
      expect(find.byType(ProdutoFormPage), findsOneWidget);
      expect(resultado(), isNull);
    });

    testWidgets('recusa preço e quantidade negativos', (tester) async {
      await abrir(tester, const ProdutoFormPage());
      await preencher(tester, 'Código *', 'MRT-01');
      await preencher(tester, 'Nome *', 'Martelo');
      await preencher(tester, 'Preço de venda (R\$) *', '-5');
      await preencher(tester, 'Quantidade em estoque *', '-1');

      await salvar(tester);

      expect(find.text('O valor não pode ser negativo.'), findsNWidgets(2));
      expect(find.byType(ProdutoFormPage), findsOneWidget);
    });

    testWidgets('salva e devolve os dados no formato da tabela produtos', (
      tester,
    ) async {
      final resultado = await abrir(tester, const ProdutoFormPage());
      await preencher(tester, 'Código *', ' MRT-01 ');
      await preencher(tester, 'Nome *', 'Martelo de unha 27 mm');
      await preencher(tester, 'Categoria', 'Ferramentas');
      await preencher(tester, 'Preço de venda (R\$) *', '39,90');
      await preencher(tester, 'Preço de custo (R\$)', '25.5');
      await preencher(tester, 'Quantidade em estoque *', '12');
      await preencher(tester, 'Estoque mínimo', '3');

      await salvar(tester);

      expect(find.byType(ProdutoFormPage), findsNothing);
      expect(resultado(), {
        'codigo': 'MRT-01',
        'nome': 'Martelo de unha 27 mm',
        'categoria': 'Ferramentas',
        'unidade': 'un',
        'preco_venda': 39.9,
        'preco_custo': 25.5,
        'quantidade': 12,
        'estoque_minimo': 3,
        'fornecedor': null,
      });
    });

    testWidgets('na edição, preenche os campos e mantém id e criado_em', (
      tester,
    ) async {
      final resultado = await abrir(
        tester,
        const ProdutoFormPage(
          inicial: {
            'id': 7,
            'codigo': 'PRF-6',
            'nome': 'Parafuso 6 mm',
            'categoria': null,
            'unidade': 'cx',
            'preco_custo': null,
            'preco_venda': 12.5,
            'quantidade': 40,
            'estoque_minimo': 10,
            'fornecedor': 'Ciser',
            'criado_em': '2026-12-04T10:00:00',
          },
        ),
      );
      expect(find.text('Editar produto'), findsOneWidget);
      expect(find.text('12,50'), findsOneWidget);
      expect(find.text('Parafuso 6 mm'), findsOneWidget);

      await preencher(tester, 'Quantidade em estoque *', '35');
      await salvar(tester);

      final dados = resultado()!;
      expect(dados['id'], 7);
      expect(dados['criado_em'], '2026-12-04T10:00:00');
      expect(dados['quantidade'], 35);
      expect(dados['preco_venda'], 12.5);
      expect(dados['unidade'], 'cx');
    });
  });

  group('formulário de cliente (C07)', () {
    testWidgets('nome e telefone são obrigatórios', (tester) async {
      final resultado = await abrir(tester, const ClienteFormPage());
      expect(find.text('Novo cliente'), findsOneWidget);

      await salvar(tester);

      expect(find.text('Informe o nome.'), findsOneWidget);
      expect(find.text('Informe o telefone.'), findsOneWidget);
      expect(resultado(), isNull);
    });

    testWidgets('e-mail preenchido precisa ser válido', (tester) async {
      await abrir(tester, const ClienteFormPage());
      await preencher(tester, 'Nome *', 'Seu Zé da Obra');
      await preencher(tester, 'Telefone com DDD *', '(62) 99999-1234');
      await preencher(tester, 'E-mail', 'ze@obra');

      await salvar(tester);

      expect(find.text('Digite um e-mail válido.'), findsOneWidget);
      expect(find.byType(ClienteFormPage), findsOneWidget);
    });

    testWidgets('salva e devolve os dados no formato da tabela clientes', (
      tester,
    ) async {
      final resultado = await abrir(tester, const ClienteFormPage());
      await preencher(tester, 'Nome *', ' Seu Zé da Obra ');
      await preencher(tester, 'Telefone com DDD *', '(62) 99999-1234');
      await preencher(tester, 'Observações', 'Compra fiado');

      await salvar(tester);

      expect(resultado(), {
        'nome': 'Seu Zé da Obra',
        'telefone': '(62) 99999-1234',
        'email': null,
        'documento': null,
        'endereco': null,
        'observacoes': 'Compra fiado',
      });
    });

    testWidgets('na edição, mantém id e criado_em', (tester) async {
      final resultado = await abrir(
        tester,
        const ClienteFormPage(
          inicial: {
            'id': 3,
            'nome': 'Maria',
            'telefone': '6232101234',
            'email': 'maria@ex.com',
            'documento': null,
            'endereco': null,
            'observacoes': null,
            'criado_em': '2026-12-04T10:00:00',
          },
        ),
      );
      expect(find.text('Editar cliente'), findsOneWidget);
      expect(find.text('maria@ex.com'), findsOneWidget);

      await salvar(tester);

      final dados = resultado()!;
      expect(dados['id'], 3);
      expect(dados['criado_em'], '2026-12-04T10:00:00');
      expect(dados['nome'], 'Maria');
    });
  });
}
