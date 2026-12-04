import 'package:material_ui/material_ui.dart';

/// Uma linha "rótulo: valor" das telas de detalhe (P08 e C08).
/// Valor vazio aparece como um traço.
class LinhaInfo extends StatelessWidget {
  const LinhaInfo({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.valor,
    this.destaque,
  });

  final IconData icone;
  final String rotulo;
  final String? valor;

  /// Cor para chamar atenção, como no estoque baixo.
  final Color? destaque;

  @override
  Widget build(BuildContext context) {
    final texto = (valor == null || valor!.trim().isEmpty) ? '—' : valor!;

    return ListTile(
      dense: true,
      leading: Icon(icone, color: destaque),
      title: Text(rotulo),
      subtitle: Text(
        texto,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: destaque,
          fontWeight: destaque == null ? null : FontWeight.w600,
        ),
      ),
    );
  }
}
