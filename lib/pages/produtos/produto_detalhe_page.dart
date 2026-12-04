import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema.dart';
import '../../utils/formatos.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/linha_info.dart';
import '../../widgets/mensagens.dart';
import 'produto_form_page.dart';

/// Detalhe do produto (cartão P08) com entrada e saída de estoque (E02).
///
/// Ações: registrar entrada, registrar saída, editar (abre o formulário do
/// P07) e excluir (pede confirmação antes). Ao excluir, volta para a lista,
/// que recarrega sozinha.
class ProdutoDetalhePage extends StatefulWidget {
  const ProdutoDetalhePage({
    super.key,
    required this.produto,
    required this.repositorio,
  });

  final Produto produto;
  final RepositorioProdutos repositorio;

  @override
  State<ProdutoDetalhePage> createState() => _ProdutoDetalhePageState();
}

class _ProdutoDetalhePageState extends State<ProdutoDetalhePage> {
  late Produto _produto = widget.produto;

  Future<void> _gravar(Produto produto) async {
    final achou = await widget.repositorio.atualizar(produto);
    if (!achou) {
      throw StateError('Produto não encontrado. Volte e atualize a lista.');
    }
  }

  Future<void> _editar() async {
    final editado = await Navigator.of(context).push<Produto>(
      MaterialPageRoute(
        builder: (_) => ProdutoFormPage(inicial: _produto, aoSalvar: _gravar),
      ),
    );
    if (editado == null || !mounted) return;
    setState(() => _produto = editado);
    mostrarMensagem(context, 'Produto atualizado.');
  }

  Future<void> _movimentar({required bool entrada}) async {
    final unidade = _produto.unidade;
    final quantidade = await pedirQuantidade(
      context,
      titulo: entrada ? 'Entrada de estoque' : 'Saída de estoque',
      unidade: unidade,
    );
    if (quantidade == null || !mounted) return;

    final novaQuantidade = entrada
        ? _produto.quantidade + quantidade
        : _produto.quantidade - quantidade;
    if (novaQuantidade < 0) {
      mostrarMensagem(
        context,
        'Saída maior que o estoque atual '
        '(${Formatos.quantidade(_produto.quantidade, unidade)}).',
      );
      return;
    }

    final atualizado = _produto.copyWith(quantidade: novaQuantidade);
    try {
      await _gravar(atualizado);
    } catch (erro) {
      if (mounted) mostrarMensagem(context, descreverErro(erro));
      return;
    }
    if (!mounted) return;
    setState(() => _produto = atualizado);
    final movimento = Formatos.quantidade(quantidade, unidade);
    final estoque = Formatos.quantidade(novaQuantidade, unidade);
    mostrarMensagem(
      context,
      entrada
          ? 'Entrada de $movimento registrada. Estoque: $estoque.'
          : 'Saída de $movimento registrada. Estoque: $estoque.',
    );
  }

  Future<void> _excluir() async {
    final confirmou = await confirmarExclusao(
      context,
      titulo: 'Excluir produto?',
      mensagem:
          'O produto "${_produto.nome}" será apagado do caderno. '
          'Essa ação não pode ser desfeita.',
    );
    if (!confirmou || !mounted) return;

    try {
      await widget.repositorio.excluir(_produto.codigo);
    } catch (erro) {
      if (mounted) mostrarMensagem(context, descreverErro(erro));
      return;
    }
    if (!mounted) return;
    mostrarMensagem(context, 'Produto excluído.');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final p = _produto;
    final baixo = Formatos.estoqueBaixo(
      quantidade: p.quantidade,
      minimo: p.estoqueMinimo,
    );

    return Scaffold(
      appBar: AppBar(title: Text(p.nome)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (baixo)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: CoresDoBalcao.laranja.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber, color: CoresDoBalcao.laranja),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Estoque baixo: hora de repor este produto.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          LinhaInfo(icone: Icons.qr_code, rotulo: 'Código', valor: p.codigo),
          LinhaInfo(
            icone: Icons.category,
            rotulo: 'Categoria',
            valor: p.categoria,
          ),
          LinhaInfo(
            icone: Icons.sell,
            rotulo: 'Preço de venda',
            valor: Formatos.reaisDeCentavos(p.precoCentavos),
          ),
          LinhaInfo(
            icone: Icons.receipt_long,
            rotulo: 'Preço de custo',
            valor: Formatos.reaisDeCentavos(p.precoCustoCentavos),
          ),
          LinhaInfo(
            icone: Icons.inventory_2,
            rotulo: 'Estoque',
            valor: Formatos.quantidade(p.quantidade, p.unidade),
            destaque: baixo ? CoresDoBalcao.laranja : null,
          ),
          LinhaInfo(
            icone: Icons.low_priority,
            rotulo: 'Estoque mínimo',
            valor: Formatos.quantidade(p.estoqueMinimo, p.unidade),
          ),
          LinhaInfo(
            icone: Icons.local_shipping,
            rotulo: 'Fornecedor',
            valor: p.fornecedor,
          ),
          LinhaInfo(
            icone: Icons.event,
            rotulo: 'Cadastrado em',
            valor: Formatos.data(p.criadoEm),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _movimentar(entrada: true),
                    icon: const Icon(Icons.add),
                    label: const Text('Entrada'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _movimentar(entrada: false),
                    icon: const Icon(Icons.remove),
                    label: const Text('Saída'),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: FilledButton.icon(
              onPressed: _editar,
              icon: const Icon(Icons.edit),
              label: const Text('Editar'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: _excluir,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Excluir produto'),
            ),
          ),
        ],
      ),
    );
  }
}
