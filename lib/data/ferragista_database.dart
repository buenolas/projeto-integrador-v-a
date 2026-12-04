import 'package:ferragista_dominio/database_helper.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common/sqlite_api.dart';

/// Factory Android; DatabaseHelper aceita DatabaseFactory alternativo em testes.
DatabaseHelper criarDatabaseHelper({DatabaseFactory? factory}) {
  return DatabaseHelper(factory: factory ?? sqflite.databaseFactory);
}
