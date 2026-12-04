import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema.dart';
import '../../utils/formatos.dart';
import '../../widgets/campo_busca.dart';
import '../../widgets/lista_vazia.dart';
import '../../widgets/mensagens.dart';
import 'cliente_detalhe_page.dart';
import 'cliente_form_page.dart';

/// Lista de clientes com busca (cartão C06).
///
/// Busca por nome ou telefone, sem diferenciar maiúsculas e acentos; no
/// telefone, compara só os números ("62 9999" encontra "(62) 99999-1234").
class ClientesListaPage extends StatefulWidget {
  const ClientesListaPage({super.key, required this.repositorio});

  final RepositorioClientes repositorio;

  @override
  State<ClientesListaPage> createState() => _ClientesListaPageState();
}

class _ClientesListaPageState extends State<ClientesListaPage> {
  List<Cliente> _clientes = const [];
  String _busca = '';
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final registros = await widget.repositorio.listar();
      if (!mounted) return;
      setState(() {
        // O id técnico vem no registro; ele é necessário para editar e excluir.
        _clientes = [for (final r in registros) r.cliente.copyWith(id: r.id)];
        _carregando = false;
        _erro = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = 'Não foi possível carregar os clientes.';
      });
    }
  }

  static String _numeros(String texto) => texto.replaceAll(RegExp(r'\D'), '');

  bool _encontra(Cliente c) {
    if (Formatos.contem(c.nome, _busca)) return true;
    final digitos = _numeros(_busca);
    return digitos.isNotEmpty && _numeros(c.telefone).contains(digitos);
  }

  Future<void> _novo() async {
    final salvo = await Navigator.of(context).push<Cliente>(
      MaterialPageRoute(
        builder: (_) => ClienteFormPage(aoSalvar: widget.repositorio.inserir),
      ),
    );
    if (salvo == null || !mounted) return;
    mostrarMensagem(context, 'Cliente cadastrado.');
    await _carregar();
  }

  Future<void> _abrir(Cliente cliente) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ClienteDetalhePage(
          cliente: cliente,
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
    if (_clientes.isEmpty) {
      return const ListaVazia(
        icone: Icons.people,
        mensagem:
            'Nenhum cliente cadastrado ainda.\n'
            'Toque em "Novo cliente" para começar.',
      );
    }
    final filtrados = [
      for (final c in _clientes)
        if (_busca.trim().isEmpty || _encontra(c)) c,
    ];
    if (filtrados.isEmpty) {
      return ListaVazia(
        icone: Icons.search_off,
        mensagem: 'Nenhum cliente encontrado para "${_busca.trim()}".',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: filtrados.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final c = filtrados[i];
        return ListTile(
          onTap: () => _abrir(c),
          leading: CircleAvatar(
            backgroundColor: CoresDoBalcao.grafite,
            foregroundColor: Colors.white,
            child: Text(c.nome.trim().characters.first.toUpperCase()),
          ),
          title: Text(c.nome),
          subtitle: Text(Formatos.telefone(c.telefone)),
          trailing: const Icon(Icons.chevron_right),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      body: Column(
        children: [
          CampoBusca(
            dica: 'Buscar por nome ou telefone',
            aoMudar: (texto) => setState(() => _busca = texto),
          ),
          Expanded(child: _conteudo()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _novo,
        icon: const Icon(Icons.person_add),
        label: const Text('Novo cliente'),
      ),
    );
  }
}
