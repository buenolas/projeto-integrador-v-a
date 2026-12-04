import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:caderno_do_balcao/main.dart';

/// Apoio aos testes de tela: monta o app inteiro com os repositórios em
/// memória do pacote do Lucas (os mesmos contratos do SQLite), numa tela de
/// celular alta o bastante para mostrar todos os botões do detalhe.
Future<void> abrirApp(
  WidgetTester tester, {
  RepositorioProdutos? produtos,
  RepositorioClientes? clientes,
  Future<void> Function(BuildContext context)? abrirDemonstracao,
}) async {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    CadernoDoBalcaoApp(
      produtos: produtos ?? ProdutosEmMemoria(),
      clientes: clientes ?? ClientesEmMemoria(),
      abrirDemonstracao: abrirDemonstracao,
    ),
  );
  await tester.pumpAndSettle();
}

/// Toca no texto e espera as animações terminarem.
Future<void> tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

/// Produtos fictícios para os testes (nenhum dado real).
Future<ProdutosEmMemoria> produtosDeExemplo() async {
  final repositorio = ProdutosEmMemoria();
  await repositorio.inserir(
    const Produto(
      codigo: 'MRT-27',
      nome: 'Martelo de unha 27 mm',
      categoria: 'Ferramentas',
      precoCentavos: 3990,
      quantidade: 12,
      estoqueMinimo: 3,
    ),
  );
  await repositorio.inserir(
    const Produto(
      codigo: 'CIM-50',
      nome: 'Cimento Votorán 50 kg',
      precoCentavos: 3450,
      quantidade: 2,
      estoqueMinimo: 5,
    ),
  );
  return repositorio;
}

/// Clientes fictícios para os testes (nenhum dado real).
Future<ClientesEmMemoria> clientesDeExemplo() async {
  final repositorio = ClientesEmMemoria();
  await repositorio.inserir(
    const Cliente(nome: 'José da Obra', telefone: '(62) 99999-1234'),
  );
  await repositorio.inserir(
    const Cliente(
      nome: 'Ângela Reformas',
      telefone: '(62) 3210-5555',
      email: 'angela@exemplo.com',
    ),
  );
  return repositorio;
}
