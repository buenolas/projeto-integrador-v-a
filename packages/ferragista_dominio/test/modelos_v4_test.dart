import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/database_helper.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:ferragista_dominio/sqlite_repositories.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

import 'dart:io';

void main() {
  late Directory temp;
  late DatabaseHelper helper;
  late ProdutosSqlite produtos;
  late ClientesSqlite clientes;
  final criadoEm = DateTime.utc(2026, 12, 4);

  setUpAll(sqfliteFfiInit);
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('ferragista-v4-');
    helper = DatabaseHelper(factory: databaseFactoryFfi);
    final path = '${temp.path}/v4.db';
    produtos = ProdutosSqlite(helper: helper, path: path);
    clientes = ClientesSqlite(helper: helper, path: path);
  });
  tearDown(() async {
    await helper.close();
    await temp.delete(recursive: true);
  });

  test('Produto faz round-trip dos campos v4 e ID no mapa', () {
    final item = Produto(
      id: 17,
      codigo: '0007',
      nome: 'Parafuso fictício',
      categoria: 'Fixadores',
      unidade: 'un',
      precoCustoCentavos: 125,
      precoCentavos: 250,
      quantidade: 9,
      estoqueMinimo: 2,
      fornecedor: 'Fornecedor fictício',
      criadoEm: criadoEm,
    );
    expect(Produto.fromMap(item.toMap()).toMap(), item.toMap());
  });

  test('Cliente faz round-trip dos campos opcionais e ID', () {
    final cliente = Cliente(
      id: 21,
      nome: 'Pessoa de exemplo',
      telefone: '001-009',
      email: 'exemplo@teste.invalid',
      documento: 'DOC-FICTICIO',
      endereco: 'Rua de exemplo',
      observacoes: 'Dado fictício',
      criadoEm: criadoEm,
    );
    expect(Cliente.fromMap(cliente.toMap()).toMap(), cliente.toMap());
  });

  test('SQLite persiste campos v4, edição mantém ID e criado_em e reabre',
      () async {
    await produtos.inserir(Produto(
      codigo: '0007',
      nome: 'Parafuso',
      categoria: 'Fixadores',
      precoCustoCentavos: 125,
      precoCentavos: 250,
      quantidade: 9,
      estoqueMinimo: 2,
      fornecedor: 'Fornecedor fictício',
    ));
    final inserido = (await produtos.listar()).single;
    expect(inserido.id, isNotNull);
    expect(inserido.criadoEm, isNotNull);
    expect(
        await produtos.atualizar(Produto(
          id: inserido.id,
          codigo: inserido.codigo,
          nome: 'Parafuso alterado',
          categoria: 'Ferragens',
          unidade: 'un',
          precoCustoCentavos: 150,
          precoCentavos: 275,
          quantidade: 8,
          estoqueMinimo: 3,
          fornecedor: 'Outro fornecedor fictício',
          criadoEm: DateTime.utc(2000),
        )),
        isTrue);
    final editado = (await produtos.listar()).single;
    expect(editado.id, inserido.id);
    expect(editado.criadoEm, inserido.criadoEm);
    expect(editado.precoCustoCentavos, 150);
    expect(editado.categoria, 'Ferragens');
    await helper.close();
    helper = DatabaseHelper(factory: databaseFactoryFfi);
    produtos = ProdutosSqlite(helper: helper, path: '${temp.path}/v4.db');
    expect((await produtos.listar()).single.toMap(), editado.toMap());
  });

  test('SQLite persiste cliente opcional, valida email e preserva ao editar',
      () async {
    final criado = await clientes.inserir(const Cliente(
      nome: 'Pessoa fictícia',
      telefone: '000-123',
      email: 'pessoa@teste.invalid',
      documento: 'DOC-TESTE',
      endereco: 'Rua fictícia',
      observacoes: 'Observação de teste',
    ));
    final atual = await clientes.listar();
    expect(criado.id, greaterThan(0));
    expect(atual.single.cliente.email, 'pessoa@teste.invalid');
    expect(
        await clientes.atualizar(criado.copyWith(telefone: '000-999')), isTrue);
    final atualizado = (await clientes.listar()).single;
    expect(atualizado.id, criado.id);
    expect(atualizado.cliente.documento, 'DOC-TESTE');
    expect(atualizado.cliente.telefone, '000-999');
    expect(atualizado.cliente.criadoEm, criado.criadoEm);
    await helper.close();
    helper = DatabaseHelper(factory: databaseFactoryFfi);
    clientes = ClientesSqlite(helper: helper, path: '${temp.path}/v4.db');
    final reaberto = (await clientes.listar()).single;
    expect(reaberto.id, criado.id);
    expect(reaberto.cliente.criadoEm, criado.criadoEm);
    expect(reaberto.cliente.email, 'pessoa@teste.invalid');
    await expectLater(
      clientes.inserir(
          const Cliente(nome: 'Teste', telefone: '001', email: 'ruim')),
      throwsArgumentError,
    );
  });

  test('unidade fora de un e dinheiro negativo são recusados', () async {
    await expectLater(
        produtos.inserir(const Produto(
          codigo: 'BAD',
          nome: 'Item fictício',
          precoCentavos: 0,
          quantidade: 0,
          unidade: 'kg',
        )),
        throwsArgumentError);
    await expectLater(
        produtos.inserir(const Produto(
          codigo: 'BAD2',
          nome: 'Item fictício',
          precoCentavos: -1,
          quantidade: 0,
        )),
        throwsArgumentError);
  });
}
