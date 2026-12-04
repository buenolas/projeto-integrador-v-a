import 'package:material_ui/material_ui.dart';

/// Aviso mostrado quando uma lista não tem itens.
class ListaVazia extends StatelessWidget {
  const ListaVazia({super.key, required this.icone, required this.mensagem});

  final IconData icone;
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: tema.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
