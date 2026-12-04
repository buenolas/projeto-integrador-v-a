import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/sqlite_repositories.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as caminhos;
import 'package:sqflite/sqflite.dart' show getDatabasesPath;

import 'data/ferragista_database.dart';
import 'dados_demonstracao.dart';
import 'pages/home_page.dart';
import 'tema.dart';

/// Abre o banco SQLite do aparelho uma única vez e entrega os repositórios
/// às telas, como pede o guia do Lucas
/// (packages/ferragista_dominio/GUIA_TELAS.md).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final helper = criarDatabaseHelper();
  final arquivo = caminhos.join(
    await getDatabasesPath(),
    'caderno_do_balcao.db',
  );

  // O guia pede para fechar o banco ao encerrar a camada de dados: fecha
  // quando o sistema encerra o app.
  AppLifecycleListener(onDetach: helper.close);

  runApp(
    CadernoDoBalcaoApp(
      produtos: ProdutosSqlite(helper: helper, path: arquivo),
      clientes: ClientesSqlite(helper: helper, path: arquivo),
      abrirDemonstracao: _abrirDemonstracao,
    ),
  );
}

/// Abre exemplos em um arquivo SQLite separado, sem tocar no banco principal.
Future<void> _abrirDemonstracao(BuildContext context) async {
  final helperDemo = criarDatabaseHelper();
  final arquivoDemo = caminhos.join(
    await getDatabasesPath(),
    nomeBancoDemonstracao,
  );
  final produtosDemo = ProdutosSqlite(helper: helperDemo, path: arquivoDemo);
  final clientesDemo = ClientesSqlite(helper: helperDemo, path: arquivoDemo);

  try {
    await carregarDadosDemonstracao(
      produtos: produtosDemo,
      clientes: clientesDemo,
    );
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => HomePage(
          produtos: produtosDemo,
          clientes: clientesDemo,
          modoDemonstracao: true,
        ),
      ),
    );
  } finally {
    await helperDemo.close();
  }
}

/// Raiz do aplicativo "Caderno do Balcão".
///
/// Metáfora do XP: o app é o caderno do balcão, ou seja, o que o dono da
/// ferragem anotava no papel agora fica no celular.
///
/// Recebe os repositórios por parâmetro: no aparelho, os do SQLite; nos
/// testes, os em memória do pacote do Lucas.
class CadernoDoBalcaoApp extends StatelessWidget {
  const CadernoDoBalcaoApp({
    super.key,
    required this.produtos,
    required this.clientes,
    this.abrirDemonstracao,
  });

  final RepositorioProdutos produtos;
  final RepositorioClientes clientes;
  final Future<void> Function(BuildContext context)? abrirDemonstracao;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caderno do Balcão',
      debugShowCheckedModeBanner: false,
      theme: temaDoBalcao(),
      home: HomePage(
        produtos: produtos,
        clientes: clientes,
        abrirDemonstracao: abrirDemonstracao,
      ),
    );
  }
}
