import 'package:ferragista_dominio/produto.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema.dart';
import '../../utils/formatos.dart';

/// Um produto na lista (P06) e na tela de estoque baixo (E02): nome, código,
/// estoque e preço de venda. Estoque baixo aparece destacado em laranja.
class ProdutoTile extends StatelessWidget {
  const ProdutoTile({super.key, required this.produto, required this.aoTocar});

  final Produto produto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final baixo = Formatos.estoqueBaixo(
      quantidade: produto.quantidade,
      minimo: produto.estoqueMinimo,
    );
    final estoque = Formatos.quantidade(produto.quantidade, produto.unidade);

    return ListTile(
      onTap: aoTocar,
      leading: Icon(
        baixo ? Icons.warning_amber : Icons.inventory_2,
        color: baixo ? CoresDoBalcao.laranja : CoresDoBalcao.grafite,
      ),
      title: Text(produto.nome),
      subtitle: Text(
        baixo
            ? 'Cód. ${produto.codigo} · $estoque · Estoque baixo'
            : 'Cód. ${produto.codigo} · $estoque',
        style: baixo
            ? const TextStyle(
                color: CoresDoBalcao.laranja,
                fontWeight: FontWeight.w600,
              )
            : null,
      ),
      trailing: Text(
        Formatos.reaisDeCentavos(produto.precoCentavos),
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
