import 'package:sqflite_common/sqlite_api.dart';

import 'cliente.dart';
import 'database_helper.dart';
import 'insercao.dart';
import 'produto.dart';

class ProdutosSqlite implements RepositorioProdutos {
  ProdutosSqlite({required DatabaseHelper helper, required this.path})
      : _helper = helper;

  final DatabaseHelper _helper;
  final String path;
  Future<Database> get _db => _helper.open(path: path);

  Map<String, Object?> _campos(Produto p) => {
        'codigo': p.codigo,
        'nome': p.nome,
        'categoria': p.categoria,
        'unidade': p.unidade,
        'preco_custo_centavos': p.precoCustoCentavos,
        'preco_venda_centavos': p.precoCentavos,
        'quantidade': p.quantidade,
        'estoque_minimo': p.estoqueMinimo,
        'fornecedor': p.fornecedor,
      };

  void _validar(Produto p) {
    if (p.unidade != 'un') throw ArgumentError('A unidade deste projeto é un.');
    if (p.precoCentavos < 0 ||
        (p.precoCustoCentavos != null && p.precoCustoCentavos! < 0) ||
        p.quantidade < 0 ||
        p.estoqueMinimo < 0) {
      throw ArgumentError('Preços e quantidades não podem ser negativos.');
    }
  }

  Produto _produto(Map<String, Object?> row) => Produto.fromMap(row);

  @override
  Future<void> inserir(Produto produto) async {
    _validar(produto);
    try {
      await (await _db).insert('produtos', _campos(produto));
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
    return rows.map(_produto).toList();
  }

  @override
  Future<bool> atualizar(Produto produto) async {
    _validar(produto);
    final count = await (await _db).update(
      'produtos',
      _campos(produto),
      where: produto.id == null ? 'codigo = ?' : 'id = ?',
      whereArgs: [produto.id ?? produto.codigo],
    );
    return count > 0;
  }

  @override
  Future<bool> atualizarPreco(String codigo, int precoCentavos) async {
    if (precoCentavos < 0) throw ArgumentError('Preço não pode ser negativo.');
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

class ClientesSqlite implements RepositorioClientes {
  ClientesSqlite({required DatabaseHelper helper, required this.path})
      : _helper = helper;

  final DatabaseHelper _helper;
  final String path;
  Future<Database> get _db => _helper.open(path: path);

  void _validar(Cliente cliente) {
    if (cliente.nome.trim().isEmpty || cliente.telefone.trim().isEmpty) {
      throw ArgumentError('Nome e telefone são obrigatórios.');
    }
    if (!cliente.emailValido) throw ArgumentError('Email inválido.');
  }

  Map<String, Object?> _campos(Cliente c) => {
        'nome': c.nome,
        'telefone': c.telefone,
        'email': c.email?.trim().isEmpty == true ? null : c.email,
        'documento': c.documento,
        'endereco': c.endereco,
        'observacoes': c.observacoes,
      };

  @override
  Future<Cliente> inserir(Cliente cliente) async {
    _validar(cliente);
    final db = await _db;
    final id = await db.insert('clientes', _campos(cliente));
    final row =
        (await db.query('clientes', where: 'id = ?', whereArgs: [id])).single;
    return Cliente.fromMap(row);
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
        .map((row) => (id: row['id'] as int, cliente: Cliente.fromMap(row)))
        .toList();
  }

  @override
  Future<bool> atualizar(Cliente cliente) async {
    _validar(cliente);
    final id = cliente.id;
    if (id == null) return false;
    final count = await (await _db).update(
      'clientes',
      _campos(cliente),
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  @override
  Future<bool> atualizarTelefone(int id, String telefone) async {
    if (telefone.trim().isEmpty) throw ArgumentError('Telefone obrigatório.');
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
