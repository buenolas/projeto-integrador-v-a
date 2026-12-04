import 'package:sqflite_common/sqlite_api.dart';

import 'cliente.dart';
import 'database_helper.dart';
import 'insercao.dart';
import 'produto.dart';

/// Repositórios SQLite do CRUD inicial. Código e telefone permanecem texto.
class ProdutosSqlite implements RepositorioProdutos {
  ProdutosSqlite({required DatabaseHelper helper, required this.path})
      : _helper = helper;

  final DatabaseHelper _helper;
  final String path;

  Future<Database> get _db => _helper.open(path: path);

  @override
  Future<void> inserir(Produto produto) async {
    try {
      await (await _db).insert('produtos', {
        'codigo': produto.codigo,
        'nome': produto.nome,
        'preco_venda_centavos': produto.precoCentavos,
        'quantidade': produto.quantidade,
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw StateError('Código de produto já cadastrado.');
      }
      rethrow;
    }
  }

  @override
  Future<List<Produto>> listar({String busca = ''}) async {
    final db = await _db;
    final termo = busca.trim();
    final rows = termo.isEmpty
        ? await db.query('produtos', orderBy: 'id ASC')
        : await db.rawQuery(
            '''SELECT * FROM produtos
               WHERE instr(lower(nome), lower(?)) > 0
                  OR instr(lower(codigo), lower(?)) > 0
               ORDER BY id ASC''',
            [termo, termo],
          );
    return rows
        .map((row) => Produto(
              codigo: row['codigo'] as String,
              nome: row['nome'] as String,
              precoCentavos: row['preco_venda_centavos'] as int,
              quantidade: row['quantidade'] as int,
            ))
        .toList();
  }

  @override
  Future<bool> atualizarPreco(String codigo, int precoCentavos) async {
    final count = await (await _db).update(
      'produtos',
      {'preco_venda_centavos': precoCentavos},
      where: 'codigo = ?',
      whereArgs: [codigo],
    );
    return count > 0;
  }

  @override
  Future<bool> excluir(String codigo) async {
    final count = await (await _db).delete(
      'produtos',
      where: 'codigo = ?',
      whereArgs: [codigo],
    );
    return count > 0;
  }
}

/// Registros de cliente expõem o ID técnico gerado pelo SQLite.
class ClientesSqlite implements RepositorioClientes {
  ClientesSqlite({required DatabaseHelper helper, required this.path})
      : _helper = helper;

  final DatabaseHelper _helper;
  final String path;

  Future<Database> get _db => _helper.open(path: path);

  @override
  Future<Cliente> inserir(Cliente cliente) async {
    await (await _db).insert('clientes', {
      'nome': cliente.nome,
      'telefone': cliente.telefone,
    });
    return cliente;
  }

  @override
  Future<List<RegistroCliente>> listar({String busca = ''}) async {
    final db = await _db;
    final termo = busca.trim();
    final rows = termo.isEmpty
        ? await db.query('clientes', orderBy: 'id ASC')
        : await db.rawQuery(
            '''SELECT * FROM clientes
               WHERE instr(lower(nome), lower(?)) > 0
                  OR instr(lower(telefone), lower(?)) > 0
               ORDER BY id ASC''',
            [termo, termo],
          );
    return rows
        .map((row) => (
              id: row['id'] as int,
              cliente: Cliente(
                nome: row['nome'] as String,
                telefone: row['telefone'] as String,
              ),
            ))
        .toList();
  }

  @override
  Future<bool> atualizarTelefone(int id, String telefone) async {
    final count = await (await _db).update(
      'clientes',
      {'telefone': telefone},
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  @override
  Future<bool> excluir(int id) async {
    final count = await (await _db).delete(
      'clientes',
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }
}
