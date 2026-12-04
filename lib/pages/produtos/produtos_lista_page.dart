import 'package:material_ui/material_ui.dart';

import '../../widgets/lista_vazia.dart';

/// Lista de produtos (cartão P06).
///
/// Por enquanto mostra só o aviso de lista vazia. A lista, a busca e a
/// ligação com o repositório de produtos entram quando o Lucas integrar os
/// cartões P01 a P05.
class ProdutosListaPage extends StatelessWidget {
  const ProdutosListaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produtos')),
      body: const ListaVazia(
        icone: Icons.inventory_2,
        mensagem: 'Nenhum produto cadastrado ainda.',
      ),
    );
  }
}
