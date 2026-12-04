import 'package:ferragista_dominio/insercao.dart';
import 'package:material_ui/material_ui.dart';

import 'clientes/clientes_lista_page.dart';
import 'produtos/estoque_baixo_page.dart';
import 'produtos/produtos_lista_page.dart';

/// Tela inicial (cartão N01): nome, logotipo e o menu principal.
///
/// Cada botão abre a tela correspondente: Produtos, Clientes e Estoque baixo.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.produtos,
    required this.clientes,
    this.abrirDemonstracao,
    this.modoDemonstracao = false,
  });

  /// Repositórios do Lucas, repassados para as telas de cada botão.
  final RepositorioProdutos produtos;
  final RepositorioClientes clientes;
  final Future<void> Function(BuildContext context)? abrirDemonstracao;
  final bool modoDemonstracao;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _carregandoDemonstracao = false;

  void _abrir(BuildContext context, Widget tela) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  Future<void> _abrirDemonstracao() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abrir ambiente de demonstração?'),
        content: const Text(
          'Este ambiente usa um arquivo SQLite separado com 10 produtos e 5 '
          'clientes fictícios. Ele não lê nem altera os dados do aplicativo. '
          'Exemplos já carregados nele serão ignorados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Abrir demonstração'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;

    setState(() => _carregandoDemonstracao = true);
    try {
      await widget.abrirDemonstracao!(context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Demonstração encerrada. Seus dados não foram alterados.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível abrir a demonstração. Tente de novo.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _carregandoDemonstracao = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      appBar: widget.modoDemonstracao
          ? AppBar(title: const Text('Demonstração com dados fictícios'))
          : null,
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
                      ProdutosListaPage(repositorio: widget.produtos),
                    ),
                    icon: const Icon(Icons.inventory_2),
                    label: const Text('Produtos'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _abrir(
                      context,
                      ClientesListaPage(repositorio: widget.clientes),
                    ),
                    icon: const Icon(Icons.people),
                    label: const Text('Clientes'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _abrir(
                      context,
                      EstoqueBaixoPage(repositorio: widget.produtos),
                    ),
                    icon: const Icon(Icons.warning_amber),
                    label: const Text('Estoque baixo'),
                  ),
                  if (!widget.modoDemonstracao &&
                      widget.abrirDemonstracao != null) ...[
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: _carregandoDemonstracao
                          ? null
                          : _abrirDemonstracao,
                      icon: const Icon(Icons.science_outlined),
                      label: Text(
                        _carregandoDemonstracao
                            ? 'Abrindo demonstração...'
                            : 'Abrir demonstração com dados fictícios',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Usa um banco separado; não mistura os exemplos com seus dados.',
                      textAlign: TextAlign.center,
                      style: textos.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
