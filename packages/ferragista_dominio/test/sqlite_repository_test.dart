import 'dart:io';

import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/database_helper.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:ferragista_dominio/sqlite_repositories.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

void main() {
  late Directory temp;
  late DatabaseHelper helper;
  late ProdutosSqlite produtos;
  late ClientesSqlite clientes;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('ferragista-crud-');
    helper = DatabaseHelper(factory: databaseFactoryFfi);
    final path = '${temp.path}/crud.db';
    produtos = ProdutosSqlite(helper: helper, path: path);
    clientes = ClientesSqlite(helper: helper, path: path);
  });

  tearDown(() async {
    await helper.close();
    await temp.delete(recursive: true);
  });

  test('produto cria, busca literalmente, atualiza e persiste após reabrir',
      () async {
    const a = Produto(
        codigo: '0007',
        nome: 'Parafuso % especial',
        precoCentavos: 125,
        quantidade: 3);
    const b = Produto(
        codigo: '0008',
        nome: 'Porca _ especial',
        precoCentavos: 50,
        quantidade: 8);
    await produtos.inserir(a);
    await produtos.inserir(b);
    expect(
      (await produtos.listar()).map((p) => p.codigo).toList(),
      ['0007', '0008'],
    );
    expect((await produtos.listar(busca: '%')).single.codigo, '0007');
    expect((await produtos.listar(busca: '_')).single.codigo, '0008');
    expect((await produtos.listar(busca: '007')).single.codigo, '0007');
    await expectLater(produtos.inserir(a), throwsStateError);
    expect(await produtos.atualizarPreco('0007', 200), isTrue);
    await helper.close();

    helper = DatabaseHelper(factory: databaseFactoryFfi);
    produtos = ProdutosSqlite(helper: helper, path: '${temp.path}/crud.db');
    final recuperado = await produtos.listar();
    expect(recuperado.first.codigo, '0007');
    expect(recuperado.first.precoCentavos, 200);
    expect(recuperado.first.quantidade, 3);
    expect(await produtos.atualizarPreco('ausente', 5), isFalse);
    expect(await produtos.excluir('0007'), isTrue);
    expect(await produtos.excluir('0007'), isFalse);
    expect((await produtos.listar()).map((p) => p.codigo), ['0008']);
  });

  test('cliente cria, busca, edita e persiste id e telefone com zeros',
      () async {
    final primeiro = await clientes.inserir(
      const Cliente(nome: 'João de exemplo', telefone: '001-002'),
    );
    final segundo = await clientes.inserir(
      const Cliente(nome: 'Ana de exemplo', telefone: '003-004'),
    );
    final listados = await clientes.listar();
    expect(listados.map((r) => r.cliente.nome), [primeiro.nome, segundo.nome]);
    expect(listados.first.id, greaterThan(0));
    expect((await clientes.listar(busca: '001-')).single.id, listados.first.id);
    expect(
        await clientes.atualizarTelefone(listados.first.id, '000-009'), isTrue);
    await helper.close();

    helper = DatabaseHelper(factory: databaseFactoryFfi);
    clientes = ClientesSqlite(helper: helper, path: '${temp.path}/crud.db');
    final recuperados = await clientes.listar();
    expect(recuperados.first.id, listados.first.id);
    expect(recuperados.first.cliente.telefone, '000-009');
    expect(await clientes.atualizarTelefone(-1, '999'), isFalse);
    expect(await clientes.excluir(listados.first.id), isTrue);
    expect(await clientes.excluir(listados.first.id), isFalse);
    expect((await clientes.listar()).single.id, listados.last.id);
  });
  test('SQLite preserva o contrato básico do adaptador em memória', () async {
    final memoria = ProdutosEmMemoria();
    const produto = Produto(
      codigo: '00%1',
      nome: 'Parafuso fictício',
      precoCentavos: 250,
      quantidade: 4,
    );
    await memoria.inserir(produto);
    await produtos.inserir(produto);
    expect(
      (await memoria.listar(busca: 'fict')).single.copyWith(id: null).toMap(),
      (await produtos.listar(busca: 'fict'))
          .single
          .copyWith(
            id: null,
            criadoEm: null,
          )
          .toMap(),
    );

    final clientesMemoria = ClientesEmMemoria();
    const cliente = Cliente(nome: 'Pessoa fictícia', telefone: '000-123');
    await clientesMemoria.inserir(cliente);
    await clientes.inserir(cliente);
    expect(
      (await clientesMemoria.listar(busca: '000-'))
          .single
          .cliente
          .copyWith(id: null)
          .toMap(),
      (await clientes.listar(busca: '000-'))
          .single
          .cliente
          .copyWith(id: null, criadoEm: null)
          .toMap(),
    );
  });
}
