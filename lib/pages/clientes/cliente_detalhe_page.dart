import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/formatos.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/linha_info.dart';
import '../../widgets/mensagens.dart';
import 'cliente_form_page.dart';

/// Detalhe do cliente e exclusão com confirmação (cartão C08).
///
/// Ações: editar (abre o formulário do C07) e excluir (pede confirmação
/// antes). Ao excluir, volta para a lista, que recarrega sozinha.
class ClienteDetalhePage extends StatefulWidget {
  const ClienteDetalhePage({
    super.key,
    required this.cliente,
    required this.repositorio,
  });

  /// Precisa ter o id preenchido (a lista já entrega assim).
  final Cliente cliente;
  final RepositorioClientes repositorio;

  @override
  State<ClienteDetalhePage> createState() => _ClienteDetalhePageState();
}

class _ClienteDetalhePageState extends State<ClienteDetalhePage> {
  late Cliente _cliente = widget.cliente;

  Future<Cliente> _gravar(Cliente cliente) async {
    final achou = await widget.repositorio.atualizar(cliente);
    if (!achou) {
      throw StateError('Cliente não encontrado. Volte e atualize a lista.');
    }
    return cliente;
  }

  Future<void> _editar() async {
    final editado = await Navigator.of(context).push<Cliente>(
      MaterialPageRoute(
        builder: (_) => ClienteFormPage(inicial: _cliente, aoSalvar: _gravar),
      ),
    );
    if (editado == null || !mounted) return;
    setState(() => _cliente = editado);
    mostrarMensagem(context, 'Cliente atualizado.');
  }

  Future<void> _excluir() async {
    final confirmou = await confirmarExclusao(
      context,
      titulo: 'Excluir cliente?',
      mensagem:
          'O cliente "${_cliente.nome}" será apagado do caderno. '
          'Essa ação não pode ser desfeita.',
    );
    if (!confirmou || !mounted) return;

    try {
      await widget.repositorio.excluir(_cliente.id!);
    } catch (erro) {
      if (mounted) mostrarMensagem(context, descreverErro(erro));
      return;
    }
    if (!mounted) return;
    mostrarMensagem(context, 'Cliente excluído.');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = _cliente;

    return Scaffold(
      appBar: AppBar(title: Text(c.nome)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          LinhaInfo(
            icone: Icons.phone,
            rotulo: 'Telefone',
            valor: Formatos.telefone(c.telefone),
          ),
          LinhaInfo(icone: Icons.email, rotulo: 'E-mail', valor: c.email),
          LinhaInfo(
            icone: Icons.badge,
            rotulo: 'CPF ou CNPJ',
            valor: c.documento,
          ),
          LinhaInfo(icone: Icons.home, rotulo: 'Endereço', valor: c.endereco),
          LinhaInfo(
            icone: Icons.notes,
            rotulo: 'Observações',
            valor: c.observacoes,
          ),
          LinhaInfo(
            icone: Icons.event,
            rotulo: 'Cadastrado em',
            valor: Formatos.data(c.criadoEm),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
              label: const Text('Excluir cliente'),
            ),
          ),
        ],
      ),
    );
  }
}
