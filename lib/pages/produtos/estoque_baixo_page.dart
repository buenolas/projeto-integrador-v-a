import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/formatos.dart';
import '../../widgets/lista_vazia.dart';
import 'produto_detalhe_page.dart';
import 'produto_tile.dart';

/// Produtos com estoque baixo (cartão E02, desejável).
///
/// Mostra os produtos com quantidade menor ou igual ao estoque mínimo. Tocar
/// num produto abre o detalhe, onde dá para registrar a entrada da reposição.
class EstoqueBaixoPage extends StatefulWidget {
  const EstoqueBaixoPage({super.key, required this.repositorio});

  final RepositorioProdutos repositorio;

  @override
  State<EstoqueBaixoPage> createState() => _EstoqueBaixoPageState();
}

class _EstoqueBaixoPageState extends State<EstoqueBaixoPage> {
  List<Produto> _baixos = const [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final todos = await widget.repositorio.listar();
      if (!mounted) return;
      setState(() {
        _baixos = [
          for (final p in todos)
            if (Formatos.estoqueBaixo(
              quantidade: p.quantidade,
              minimo: p.estoqueMinimo,
            ))
              p,
        ];
        _carregando = false;
        _erro = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = 'Não foi possível carregar os produtos.';
      });
    }
  }

  Future<void> _abrir(Produto produto) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProdutoDetalhePage(
          produto: produto,
          repositorio: widget.repositorio,
        ),
      ),
    );
    await _carregar();
  }

  Widget _conteudo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return ListaVazia(icone: Icons.error_outline, mensagem: _erro!);
    }
    if (_baixos.isEmpty) {
      return const ListaVazia(
        icone: Icons.check_circle_outline,
        mensagem: 'Nenhum produto com estoque baixo.',
      );
    }
    return ListView.separated(
      itemCount: _baixos.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) =>
          ProdutoTile(produto: _baixos[i], aoTocar: () => _abrir(_baixos[i])),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estoque baixo')),
      body: _conteudo(),
    );
  }
}
