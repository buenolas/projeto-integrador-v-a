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
  });

  setUp(() async {
    diretorio = await Directory.systemTemp.createTemp('q01-demonstracao-');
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
    await diretorio.delete(recursive: true);
  });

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

  test('reabrir banco antigo nao duplica clientes ficticios legados', () async {
    final caminhoLegado = p.join(
      diretorio.path,
      'legado',
      nomeBancoDemonstracao,
    );
    await Directory(p.dirname(caminhoLegado)).create();
    produtosDemo = ProdutosSqlite(helper: helperDemo, path: caminhoLegado);
    clientesDemo = ClientesSqlite(helper: helperDemo, path: caminhoLegado);

    for (var numero = 1; numero <= 10; numero++) {
      final codigo = 'DEMO-P${numero.toString().padLeft(3, '0')}';
      await produtosDemo.inserir(
        Produto(
          codigo: codigo,
          nome: 'Produto ficticio legado $numero',
          precoCentavos: 100,
          quantidade: 1,
        ),
      );
    }
    expect(await produtosDemo.listar(), hasLength(10));
    for (var numero = 1; numero <= 5; numero++) {
      await clientesDemo.inserir(
        Cliente(
          nome: 'Cliente Demonstracao ${numero.toString().padLeft(2, '0')}',
          telefone: '0000000000$numero',
        ),
      );
    }
    await clientesDemo.inserir(
      const Cliente(
        nome: 'Contato ficticio personalizado',
        telefone: '00000000199',
      ),
    );

    final carga = await carregarDadosDemonstracao(
      produtos: produtosDemo,
      clientes: clientesDemo,
    );
    expect(carga.clientesAdicionados, 0);
    final clientesAposCarga = await clientesDemo.listar();
    expect(clientesAposCarga, hasLength(6));
    for (var numero = 1; numero <= 5; numero++) {
      final telefone = '0000000000$numero';
      final nomeLegado =
          'Cliente Demonstracao ${numero.toString().padLeft(2, '0')}';
      expect(
        clientesAposCarga
            .singleWhere((r) => r.cliente.telefone == telefone)
            .cliente
            .nome,
        nomeLegado,
      );
    }
    expect(
      clientesAposCarga.map((r) => r.cliente.nome),
      contains('Contato ficticio personalizado'),
    );
    expect((await clientesPrincipais.listar()), hasLength(1));

    await helperDemo.close();
    helperDemo = DatabaseHelper(factory: databaseFactoryFfiNoIsolate);
    produtosDemo = ProdutosSqlite(helper: helperDemo, path: caminhoLegado);
    clientesDemo = ClientesSqlite(helper: helperDemo, path: caminhoLegado);

    final reentrada = await carregarDadosDemonstracao(
      produtos: produtosDemo,
      clientes: clientesDemo,
    );
    expect(reentrada.clientesAdicionados, 0);
    final clientesReabertos = await clientesDemo.listar();
    expect(clientesReabertos, hasLength(6));
    for (var numero = 1; numero <= 5; numero++) {
      final telefone = '0000000000$numero';
      expect(
        clientesReabertos
            .singleWhere((r) => r.cliente.telefone == telefone)
            .cliente
            .nome,
        'Cliente Demonstracao ${numero.toString().padLeft(2, '0')}',
      );
    }
    expect((await clientesPrincipais.listar()), hasLength(1));
  });

  test('alias legado exige o par exato de nome e telefone', () async {
    final caminhoLegado = p.join(
      diretorio.path,
      'quase-legado',
      nomeBancoDemonstracao,
    );
    await Directory(p.dirname(caminhoLegado)).create();
    produtosDemo = ProdutosSqlite(helper: helperDemo, path: caminhoLegado);
    clientesDemo = ClientesSqlite(helper: helperDemo, path: caminhoLegado);

    for (var numero = 1; numero <= 5; numero++) {
      final nome = numero == 3
          ? 'Cliente Demonstracao extra 03'
          : 'Cliente Demonstracao ${numero.toString().padLeft(2, '0')}';
      final telefone = numero == 2 ? '00000000902' : '0000000000$numero';
      await clientesDemo.inserir(Cliente(nome: nome, telefone: telefone));
    }

    final carga = await carregarDadosDemonstracao(
      produtos: produtosDemo,
      clientes: clientesDemo,
    );
    expect(carga.clientesAdicionados, 2);
    expect(await clientesDemo.listar(), hasLength(7));
    expect(
      (await clientesDemo.listar())
          .map((r) => r.cliente.telefone)
          .where((telefone) => telefone == '00000000902'),
      ['00000000902'],
    );
  });
}
