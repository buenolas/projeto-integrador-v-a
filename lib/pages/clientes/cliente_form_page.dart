import 'package:ferragista_dominio/cliente.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/validadores.dart';
import '../../widgets/campo_texto.dart';
import '../../widgets/mensagens.dart';
import '../../widgets/protecao_de_saida.dart';

/// Formulário de cliente, para cadastro e edição (cartão C07).
///
/// - Cadastro: [inicial] nulo.
/// - Edição: [inicial] com o cliente atual; id e data de cadastro são mantidos.
///
/// [aoSalvar] grava o cliente (no repositório) e devolve o cliente salvo. Se
/// der erro, a mensagem aparece e a tela continua aberta com o que foi
/// digitado. Se der certo, a tela fecha devolvendo o cliente salvo.
class ClienteFormPage extends StatefulWidget {
  const ClienteFormPage({super.key, this.inicial, required this.aoSalvar});

  final Cliente? inicial;
  final Future<Cliente> Function(Cliente cliente) aoSalvar;

  bool get editando => inicial != null;

  @override
  State<ClienteFormPage> createState() => _ClienteFormPageState();
}

class _ClienteFormPageState extends State<ClienteFormPage> {
  final _form = GlobalKey<FormState>();
  bool _salvando = false;

  late final Cliente? _c = widget.inicial;
  late final _nome = TextEditingController(text: _c?.nome);
  late final _telefone = TextEditingController(text: _c?.telefone);
  late final _email = TextEditingController(text: _c?.email);
  late final _documento = TextEditingController(text: _c?.documento);
  late final _endereco = TextEditingController(text: _c?.endereco);
  late final _observacoes = TextEditingController(text: _c?.observacoes);

  String? _textoOuNulo(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _salvar() async {
    if (_salvando || !_form.currentState!.validate()) return;

    final cliente = Cliente(
      id: _c?.id,
      nome: _nome.text.trim(),
      telefone: _telefone.text.trim(),
      email: _textoOuNulo(_email),
      documento: _textoOuNulo(_documento),
      endereco: _textoOuNulo(_endereco),
      observacoes: _textoOuNulo(_observacoes),
      criadoEm: _c?.criadoEm,
    );

    setState(() => _salvando = true);
    try {
      final salvo = await widget.aoSalvar(cliente);
      if (mounted) Navigator.of(context).pop(salvo);
    } catch (erro) {
      if (!mounted) return;
      setState(() => _salvando = false);
      mostrarMensagem(context, descreverErro(erro));
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nome,
      _telefone,
      _email,
      _documento,
      _endereco,
      _observacoes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProtecaoDeSaida(
      campos: [_nome, _telefone, _email, _documento, _endereco, _observacoes],
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.editando ? 'Editar cliente' : 'Novo cliente'),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CampoTexto(
                controller: _nome,
                rotulo: 'Nome *',
                maiusculas: TextCapitalization.words,
                validator: (v) => Validadores.obrigatorio(v, 'o nome'),
              ),
              CampoTexto(
                controller: _telefone,
                rotulo: 'Telefone com DDD *',
                ajuda: 'Ex.: (62) 99999-1234',
                teclado: TextInputType.phone,
                validator: Validadores.telefone,
              ),
              CampoTexto(
                controller: _email,
                rotulo: 'E-mail',
                teclado: TextInputType.emailAddress,
                validator: Validadores.email,
              ),
              CampoTexto(controller: _documento, rotulo: 'CPF ou CNPJ'),
              CampoTexto(
                controller: _endereco,
                rotulo: 'Endereço',
                linhas: 2,
                maiusculas: TextCapitalization.sentences,
              ),
              CampoTexto(
                controller: _observacoes,
                rotulo: 'Observações',
                ajuda: 'Ex.: compra fiado, prefere entrega',
                linhas: 3,
                maiusculas: TextCapitalization.sentences,
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _salvando ? null : _salvar,
                icon: const Icon(Icons.save),
                label: Text(_salvando ? 'Salvando...' : 'Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
