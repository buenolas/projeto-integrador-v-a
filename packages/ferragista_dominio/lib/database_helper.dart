import 'package:sqflite_common/sqlite_api.dart';

/// Abre o mesmo esquema pela factory injetada. No Flutter, passe a factory
/// fornecida por sqflite. Testes Windows podem passar databaseFactoryFfi.
class DatabaseHelper {
  DatabaseHelper({required DatabaseFactory factory}) : _factory = factory;

  static const schemaVersion = 1;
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
      ),
    );
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) await db.close();
  }
}
