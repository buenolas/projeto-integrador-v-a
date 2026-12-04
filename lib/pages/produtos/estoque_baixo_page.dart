import 'package:material_ui/material_ui.dart';

import '../../widgets/lista_vazia.dart';

/// Produtos com estoque baixo (cartão E02, desejável).
///
/// Por enquanto mostra só o aviso de lista vazia. A consulta de estoque baixo
/// entra quando o Lucas integrar o cartão E01.
class EstoqueBaixoPage extends StatelessWidget {
  const EstoqueBaixoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estoque baixo')),
      body: const ListaVazia(
        icone: Icons.warning_amber,
        mensagem: 'Nenhum produto com estoque baixo.',
      ),
    );
  }
}
