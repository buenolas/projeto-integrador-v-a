import 'dart:io';

import 'package:caderno_do_balcao/dados_demonstracao.dart';
import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/database_helper.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:ferragista_dominio/sqlite_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory diretorio;
  late DatabaseHelper helperPrincipal;
  late DatabaseHelper helperDemo;
  late ProdutosSqlite produtosPrincipais;
  late ClientesSqlite clientesPrincipais;
  late ProdutosSqlite produtosDemo;
  late ClientesSqlite clientesDemo;

  setUpAll(() async {
    sqfliteFfiInit();
    diretorio = await Directory.systemTemp.createTemp('q01-demonstracao-');
  });

  setUp(() async {
    helperPrincipal = DatabaseHelper(factory: databaseFactoryFfiNoIsolate);
    helperDemo = DatabaseHelper(factory: databaseFactoryFfiNoIsolate);
    produtosPrincipais = ProdutosSqlite(
      helper: helperPrincipal,
      path: p.join(diretorio.path, 'principal.db'),
    );
    clientesPrincipais = ClientesSqlite(
      helper: helperPrincipal,
      path: p.join(diretorio.path, 'principal.db'),
    );
    produtosDemo = ProdutosSqlite(
      helper: helperDemo,
      path: p.join(diretorio.path, nomeBancoDemonstracao),
    );
    clientesDemo = ClientesSqlite(
      helper: helperDemo,
      path: p.join(diretorio.path, nomeBancoDemonstracao),
    );
    await produtosPrincipais.inserir(
      const Produto(
        codigo: 'EXIST-001',
        nome: 'Produto ficticio preexistente',
        precoCentavos: 12345,
        quantidade: 17,
      ),
    );
    await clientesPrincipais.inserir(
      const Cliente(
        nome: 'Cliente ficticio preexistente',
        telefone: '00000000099',
      ),
    );
  });

  tearDown(() async {
    await helperPrincipal.close();
    await helperDemo.close();
  });

  tearDownAll(() async => diretorio.delete(recursive: true));

  test('grava e repete exemplos so no arquivo separado', () async {
    final primeira = await carregarDadosDemonstracao(
      produtos: produtosDemo,
      clientes: clientesDemo,
    );
    final repetida = await carregarDadosDemonstracao(
      produtos: produtosDemo,
      clientes: clientesDemo,
    );

    expect(primeira.produtosAdicionados, 10);
    expect(primeira.clientesAdicionados, 5);
    expect(repetida.produtosAdicionados, 0);
    expect(repetida.clientesAdicionados, 0);
    expect(await produtosDemo.listar(), hasLength(10));
    expect(await clientesDemo.listar(), hasLength(5));

    final principal = (await produtosPrincipais.listar()).single;
    expect(principal.codigo, 'EXIST-001');
    expect(principal.precoCentavos, 12345);
    expect(principal.quantidade, 17);
    expect((await clientesPrincipais.listar()), hasLength(1));

    await helperDemo.close();
    helperDemo = DatabaseHelper(factory: databaseFactoryFfiNoIsolate);
    produtosDemo = ProdutosSqlite(
      helper: helperDemo,
      path: p.join(diretorio.path, nomeBancoDemonstracao),
    );
    clientesDemo = ClientesSqlite(
      helper: helperDemo,
      path: p.join(diretorio.path, nomeBancoDemonstracao),
    );
    expect(await produtosDemo.listar(), hasLength(10));
    expect(await clientesDemo.listar(), hasLength(5));
  });
}
