import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/formatos.dart';
import '../../widgets/campo_busca.dart';
import '../../widgets/lista_vazia.dart';
import '../../widgets/mensagens.dart';
import 'produto_detalhe_page.dart';
import 'produto_form_page.dart';
import 'produto_tile.dart';

/// Lista de produtos com busca (cartão P06).
///
/// Busca por nome ou código sem diferenciar maiúsculas e acentos. O botão
/// "Novo produto" abre o formulário (P07); tocar num produto abre o detalhe
/// (P08). A lista recarrega ao voltar dessas telas.
class ProdutosListaPage extends StatefulWidget {
  const ProdutosListaPage({super.key, required this.repositorio});

  final RepositorioProdutos repositorio;

  @override
  State<ProdutosListaPage> createState() => _ProdutosListaPageState();
}

class _ProdutosListaPageState extends State<ProdutosListaPage> {
  List<Produto> _produtos = const [];
  String _busca = '';
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Lê todos os produtos e filtra na tela, porque o SQLite não ignora
  /// acentos na busca (ver README do pacote do Lucas).
  Future<void> _carregar() async {
    try {
      final lista = await widget.repositorio.listar();
      if (!mounted) return;
      setState(() {
        _produtos = lista;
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

  List<Produto> get _filtrados => [
    for (final p in _produtos)
      if (Formatos.contem(p.nome, _busca) || Formatos.contem(p.codigo, _busca))
        p,
  ];

  Future<void> _novo() async {
    final salvo = await Navigator.of(context).push<Produto>(
      MaterialPageRoute(
        builder: (_) => ProdutoFormPage(aoSalvar: widget.repositorio.inserir),
      ),
    );
    if (salvo == null || !mounted) return;
    mostrarMensagem(context, 'Produto cadastrado.');
    await _carregar();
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
    if (_produtos.isEmpty) {
      return const ListaVazia(
        icone: Icons.inventory_2,
        mensagem:
            'Nenhum produto cadastrado ainda.\n'
            'Toque em "Novo produto" para começar.',
      );
    }
    final filtrados = _filtrados;
    if (filtrados.isEmpty) {
      return ListaVazia(
        icone: Icons.search_off,
        mensagem: 'Nenhum produto encontrado para "${_busca.trim()}".',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: filtrados.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) => ProdutoTile(
        produto: filtrados[i],
        aoTocar: () => _abrir(filtrados[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produtos')),
      body: Column(
        children: [
          CampoBusca(
            dica: 'Buscar por nome ou código',
            aoMudar: (texto) => setState(() => _busca = texto),
          ),
          Expanded(child: _conteudo()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _novo,
        icon: const Icon(Icons.add),
        label: const Text('Novo produto'),
      ),
    );
  }
}
