import 'package:material_ui/material_ui.dart';

import '../utils/validadores.dart';

/// Pergunta antes de excluir (cartões P08 e C08).
///
/// Devolve `true` só se a pessoa tocar em "Excluir". Fechar o aviso ou tocar
/// em "Cancelar" devolve `false`.
Future<bool> confirmarExclusao(
  BuildContext context, {
  required String titulo,
  required String mensagem,
}) async {
  final confirmou = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(contexto).colorScheme.error,
            minimumSize: const Size(0, 40),
          ),
          onPressed: () => Navigator.of(contexto).pop(true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  return confirmou ?? false;
}

/// Pergunta se pode fechar um formulário com alterações não salvas.
///
/// Devolve `true` só se a pessoa tocar em "Descartar". "Continuar editando"
/// ou fechar o aviso devolve `false`, e o formulário continua como estava.
Future<bool> confirmarDescarte(BuildContext context) async {
  final descartar = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      title: const Text('Descartar alterações?'),
      content: const Text('O que você digitou ainda não foi salvo.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(false),
          child: const Text('Continuar editando'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(contexto).colorScheme.error,
            minimumSize: const Size(0, 40),
          ),
          onPressed: () => Navigator.of(contexto).pop(true),
          child: const Text('Descartar'),
        ),
      ],
    ),
  );
  return descartar ?? false;
}

/// Pede a quantidade de uma entrada ou saída de estoque (cartão E02).
///
/// Aceita só número inteiro maior que zero. Devolve a quantidade, ou `null`
/// se a pessoa cancelar.
Future<int?> pedirQuantidade(
  BuildContext context, {
  required String titulo,
  required String unidade,
}) {
  return showDialog<int>(
    context: context,
    builder: (_) => _DialogoQuantidade(titulo: titulo, unidade: unidade),
  );
}

class _DialogoQuantidade extends StatefulWidget {
  const _DialogoQuantidade({required this.titulo, required this.unidade});

  final String titulo;
  final String unidade;

  @override
  State<_DialogoQuantidade> createState() => _DialogoQuantidadeState();
}

class _DialogoQuantidadeState extends State<_DialogoQuantidade> {
  final _form = GlobalKey<FormState>();
  final _quantidade = TextEditingController();

  String? _validar(String? valor) {
    final erro = Validadores.inteiroNaoNegativo(valor, 'a quantidade');
    if (erro != null) return erro;
    if (Validadores.lerInteiro(valor) == 0) {
      return 'Digite um valor maior que zero.';
    }
    return null;
  }

  void _confirmar() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(Validadores.lerInteiro(_quantidade.text));
  }

  @override
  void dispose() {
    _quantidade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _quantidade,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Quantidade',
            suffixText: widget.unidade,
            border: const OutlineInputBorder(),
          ),
          validator: _validar,
          onFieldSubmitted: (_) => _confirmar(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: _confirmar,
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}
