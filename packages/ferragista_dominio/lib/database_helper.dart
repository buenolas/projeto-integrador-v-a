import 'package:sqflite_common/sqlite_api.dart';

/// Abre o mesmo esquema pela factory injetada. No Flutter, passe a factory
/// fornecida por sqflite. Testes Windows podem passar databaseFactoryFfi.
class DatabaseHelper {
  DatabaseHelper({required DatabaseFactory factory}) : _factory = factory;

  static const schemaVersion = 2;
  final DatabaseFactory _factory;
  Database? _database;

  Future<Database> open({required String path}) async {
    return _database ??= await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE produtos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              codigo TEXT NOT NULL UNIQUE CHECK (length(trim(codigo)) > 0),
              nome TEXT NOT NULL CHECK (length(trim(nome)) > 0),
              categoria TEXT,
              unidade TEXT NOT NULL DEFAULT 'un' CHECK (unidade = 'un'),
              preco_custo_centavos INTEGER
                CHECK (preco_custo_centavos IS NULL OR
                  (typeof(preco_custo_centavos) = 'integer' AND preco_custo_centavos >= 0)),
              preco_venda_centavos INTEGER NOT NULL DEFAULT 0
                CHECK (typeof(preco_venda_centavos) = 'integer' AND preco_venda_centavos >= 0),
              quantidade INTEGER NOT NULL DEFAULT 0
                CHECK (typeof(quantidade) = 'integer' AND quantidade >= 0),
              estoque_minimo INTEGER NOT NULL DEFAULT 0
                CHECK (typeof(estoque_minimo) = 'integer' AND estoque_minimo >= 0),
              fornecedor TEXT,
              criado_em TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
            )
          ''');
          await db.execute('''
            CREATE TABLE clientes (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nome TEXT NOT NULL CHECK (length(trim(nome)) > 0),
              telefone TEXT NOT NULL CHECK (length(trim(telefone)) > 0),
              email TEXT,
              documento TEXT,
              endereco TEXT,
              observacoes TEXT,
              criado_em TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('''
              CREATE TABLE produtos_v2 (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                codigo TEXT NOT NULL UNIQUE CHECK (length(trim(codigo)) > 0),
                nome TEXT NOT NULL CHECK (length(trim(nome)) > 0),
                categoria TEXT,
                unidade TEXT NOT NULL DEFAULT 'un' CHECK (unidade = 'un'),
                preco_custo_centavos INTEGER
                  CHECK (preco_custo_centavos IS NULL OR
                    (typeof(preco_custo_centavos) = 'integer' AND preco_custo_centavos >= 0)),
                preco_venda_centavos INTEGER NOT NULL DEFAULT 0
                  CHECK (typeof(preco_venda_centavos) = 'integer' AND preco_venda_centavos >= 0),
                quantidade INTEGER NOT NULL DEFAULT 0
                  CHECK (typeof(quantidade) = 'integer' AND quantidade >= 0),
                estoque_minimo INTEGER NOT NULL DEFAULT 0
                  CHECK (typeof(estoque_minimo) = 'integer' AND estoque_minimo >= 0),
                fornecedor TEXT,
                criado_em TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
              )
            ''');
            await db.execute('''
              INSERT INTO produtos_v2
                (id, codigo, nome, categoria, unidade, preco_custo_centavos,
                 preco_venda_centavos, quantidade, estoque_minimo, fornecedor, criado_em)
              SELECT id, codigo, nome, categoria, unidade, preco_custo_centavos,
                     preco_venda_centavos, quantidade, estoque_minimo, fornecedor, criado_em
              FROM produtos ORDER BY id
            ''');
            await db.execute('DROP TABLE produtos');
            await db.execute('ALTER TABLE produtos_v2 RENAME TO produtos');
          }
        },
      ),
    );
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) await db.close();
  }
}
