import 'package:material_ui/material_ui.dart';

import '../../utils/validadores.dart';
import '../../widgets/campo_texto.dart';

/// Formulário de cliente, para cadastro e edição (cartão C07).
///
/// Contrato com a camada de dados (Lucas): o formulário recebe e devolve os
/// dados no mesmo formato de `Cliente.toMap()`, com os nomes das colunas da
/// tabela `clientes` do plano (nome, telefone, email, documento, endereco,
/// observacoes).
///
/// - Cadastro: `inicial` nulo.
/// - Edição: `inicial` com `cliente.toMap()`. Campos que o formulário não
///   mostra (id, criado_em) voltam como vieram.
///
/// Ao salvar, fecha a tela devolvendo o mapa com `Navigator.pop`. Quem abriu
/// a tela converte com `Cliente.fromMap` e grava no repositório.
class ClienteFormPage extends StatefulWidget {
  const ClienteFormPage({super.key, this.inicial});

  final Map<String, Object?>? inicial;

  bool get editando => inicial != null;

  @override
  State<ClienteFormPage> createState() => _ClienteFormPageState();
}

class _ClienteFormPageState extends State<ClienteFormPage> {
  final _form = GlobalKey<FormState>();

  late final _nome = _campo('nome');
  late final _telefone = _campo('telefone');
  late final _email = _campo('email');
  late final _documento = _campo('documento');
  late final _endereco = _campo('endereco');
  late final _observacoes = _campo('observacoes');

  TextEditingController _campo(String chave) {
    final valor = widget.inicial?[chave];
    return TextEditingController(text: valor == null ? '' : '$valor');
  }

  String? _textoOuNulo(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  void _salvar() {
    if (!_form.currentState!.validate()) return;

    final dados = <String, Object?>{
      ...?widget.inicial,
      'nome': _nome.text.trim(),
      'telefone': _telefone.text.trim(),
      'email': _textoOuNulo(_email),
      'documento': _textoOuNulo(_documento),
      'endereco': _textoOuNulo(_endereco),
      'observacoes': _textoOuNulo(_observacoes),
    };

    Navigator.of(context).pop(dados);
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
    return Scaffold(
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
            CampoTexto(controller: _endereco, rotulo: 'Endereço', linhas: 2),
            CampoTexto(
              controller: _observacoes,
              rotulo: 'Observações',
              ajuda: 'Ex.: compra fiado, prefere entrega',
              linhas: 3,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
