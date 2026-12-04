import 'package:ferragista_dominio/insercao.dart';
import 'package:material_ui/material_ui.dart';

import 'clientes/clientes_lista_page.dart';
import 'produtos/estoque_baixo_page.dart';
import 'produtos/produtos_lista_page.dart';

/// Tela inicial (cartão N01): nome, logotipo e o menu principal.
///
/// Cada botão abre a tela correspondente: Produtos, Clientes e Estoque baixo.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.produtos, required this.clientes});

  /// Repositórios do Lucas, repassados para as telas de cada botão.
  final RepositorioProdutos produtos;
  final RepositorioClientes clientes;

  void _abrir(BuildContext context, Widget tela) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 120,
                      height: 120,
                      semanticLabel: 'Logotipo do Caderno do Balcão',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Caderno do Balcão',
                    textAlign: TextAlign.center,
                    style: textos.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Produtos, clientes e estoque da ferragem',
                    textAlign: TextAlign.center,
                    style: textos.bodyLarge,
                  ),
                  const SizedBox(height: 40),
                  FilledButton.icon(
                    onPressed: () => _abrir(
                      context,
                      ProdutosListaPage(repositorio: produtos),
                    ),
                    icon: const Icon(Icons.inventory_2),
                    label: const Text('Produtos'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _abrir(
                      context,
                      ClientesListaPage(repositorio: clientes),
                    ),
                    icon: const Icon(Icons.people),
                    label: const Text('Clientes'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _abrir(
                      context,
                      EstoqueBaixoPage(repositorio: produtos),
                    ),
                    icon: const Icon(Icons.warning_amber),
                    label: const Text('Estoque baixo'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
