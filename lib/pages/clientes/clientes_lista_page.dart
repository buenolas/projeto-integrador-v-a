import 'package:material_ui/material_ui.dart';

import '../../widgets/lista_vazia.dart';

/// Lista de clientes (cartão C06).
///
/// Por enquanto mostra só o aviso de lista vazia. A lista, a busca e a
/// ligação com o repositório de clientes entram quando o Lucas integrar os
/// cartões C01 a C05.
class ClientesListaPage extends StatelessWidget {
  const ClientesListaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      body: const ListaVazia(
        icone: Icons.people,
        mensagem: 'Nenhum cliente cadastrado ainda.',
      ),
    );
  }
}
