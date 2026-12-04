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
    expect(await db.getVersion(), 2);
  });

  test('migra schema v1 preservando IDs e valores salvos', () async {
    final path = '${pasta.path}/v1-existente.db';
    final antigo = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE produtos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              codigo TEXT NOT NULL UNIQUE CHECK (length(trim(codigo)) > 0),
              nome TEXT NOT NULL CHECK (length(trim(nome)) > 0),
              categoria TEXT,
              unidade TEXT NOT NULL DEFAULT 'un',
              preco_custo_centavos INTEGER NOT NULL DEFAULT 0
                CHECK (typeof(preco_custo_centavos) = 'integer' AND preco_custo_centavos >= 0),
              preco_venda_centavos INTEGER NOT NULL DEFAULT 0
                CHECK (typeof(preco_venda_centavos) = 'integer' AND preco_venda_centavos >= 0),
              quantidade INTEGER NOT NULL DEFAULT 0
                CHECK (typeof(quantidade) = 'integer' AND quantidade >= 0),
              estoque_minimo INTEGER NOT NULL DEFAULT 0
                CHECK (typeof(estoque_minimo) = 'integer' AND estoque_minimo >= 0),
              fornecedor TEXT,
              criado_em TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE clientes (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nome TEXT NOT NULL,
              telefone TEXT NOT NULL,
              email TEXT,
              documento TEXT,
              endereco TEXT,
              observacoes TEXT,
              criado_em TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    await antigo.insert('produtos', {
      'id': 41,
      'codigo': '0041',
      'nome': 'Item preservado',
      'unidade': 'un',
      'preco_custo_centavos': 15,
      'preco_venda_centavos': 30,
      'quantidade': 7,
      'estoque_minimo': 2,
      'criado_em': '2026-01-02T03:04:05.000Z',
    });
    await antigo.insert('clientes', {
      'id': 52,
      'nome': 'Cliente preservado',
      'telefone': '0052',
      'criado_em': '2026-01-02T03:04:05.000Z',
    });
    await antigo.close();

    final db = await helper.open(path: path);
    final produto = (await db.query('produtos')).single;
    final cliente = (await db.query('clientes')).single;
    expect(await db.getVersion(), 2);
    expect(produto['id'], 41);
    expect(produto['codigo'], '0041');
    expect(produto['preco_venda_centavos'], 30);
    expect(produto['criado_em'], '2026-01-02T03:04:05.000Z');
    expect(cliente['id'], 52);
    expect(cliente['telefone'], '0052');
  });
}
