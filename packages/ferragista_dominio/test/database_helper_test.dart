import 'dart:io';

import 'package:ferragista_dominio/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

import 'fixtures/database_fixtures.dart';

void main() {
  late Directory pasta;
  late DatabaseHelper helper;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    pasta = await Directory.systemTemp.createTemp('ferragista-db-');
    helper = DatabaseHelper(factory: databaseFactoryFfi);
  });

  tearDown(() async {
    await helper.close();
    await pasta.delete(recursive: true);
  });

  test('cria tabelas versionadas e aceita os cadastros mínimos', () async {
    final db = await helper.open(path: '${pasta.path}/teste.db');
    final tabelas = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
    );
    expect(
        tabelas.map((r) => r['name']), containsAll(['clientes', 'produtos']));

    final produtoId = await db.insert('produtos', produtoMinimo);
    final clienteId = await db.insert('clientes', clienteMinimo);
    expect(produtoId, greaterThan(0));
    expect(clienteId, greaterThan(0));
    expect((await db.query('produtos')).single['unidade'], 'un');
  });

  test('aplica unicidade, obrigatórios, não negatividade e inteiros', () async {
    final db = await helper.open(path: '${pasta.path}/constraints.db');
    await db.insert('produtos', {'codigo': 'DUP', 'nome': 'Item'});
    expect(
      () => db.insert('produtos', {'codigo': 'DUP', 'nome': 'Outro'}),
      throwsA(anything),
    );
    expect(
      () => db.insert('produtos', {'codigo': '', 'nome': 'Item'}),
      throwsA(anything),
    );
    expect(
      () => db.insert('produtos', {
        'codigo': 'NEG',
        'nome': 'Item',
        'preco_venda_centavos': -1,
      }),
      throwsA(anything),
    );
    expect(
      () => db.insert('produtos', {
        'codigo': 'REAL',
        'nome': 'Item',
        'quantidade': 1.5,
      }),
      throwsA(anything),
    );
    expect(
      () => db.insert('clientes', {'nome': ' ', 'telefone': '001'}),
      throwsA(anything),
    );
    expect(
      () => db.insert('clientes', {'nome': 'Pessoa', 'telefone': ''}),
      throwsA(anything),
    );
  });

  test('mantém schema ao fechar e reabrir o arquivo', () async {
    final path = '${pasta.path}/reabrir.db';
    var db = await helper.open(path: path);
    await db.insert('clientes', clienteTelefoneComZero);
    await helper.close();

    db = await helper.open(path: path);
    expect(await db.query('clientes'), hasLength(1));
    expect((await db.query('clientes')).single['telefone'], '0007');
    expect(await db.getVersion(), 1);
  });
}
