import 'package:material_ui/material_ui.dart';

/// Campo de texto com o espaçamento e o estilo padrão dos formulários
/// (produto e cliente).
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.controller,
    required this.rotulo,
    this.ajuda,
    this.teclado,
    this.validator,
    this.linhas = 1,
  });

  final TextEditingController controller;
  final String rotulo;
  final String? ajuda;
  final TextInputType? teclado;
  final FormFieldValidator<String>? validator;

  /// Mais de uma linha para textos longos, como observações e endereço.
  final int linhas;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: linhas > 1 ? TextInputType.multiline : teclado,
        textInputAction: linhas > 1
            ? TextInputAction.newline
            : TextInputAction.next,
        minLines: 1,
        maxLines: linhas,
        decoration: InputDecoration(
          labelText: rotulo,
          helperText: ajuda,
          helperMaxLines: 2,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }
}
