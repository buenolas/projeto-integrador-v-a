import 'package:material_ui/material_ui.dart';

/// Campo de busca das listas de produtos (P06) e clientes (C06).
///
/// Avisa [aoMudar] a cada letra digitada. O "x" limpa a busca.
class CampoBusca extends StatefulWidget {
  const CampoBusca({super.key, required this.dica, required this.aoMudar});

  /// Texto de exemplo dentro do campo, como "Buscar por nome ou código".
  final String dica;
  final ValueChanged<String> aoMudar;

  @override
  State<CampoBusca> createState() => _CampoBuscaState();
}

class _CampoBuscaState extends State<CampoBusca> {
  final _texto = TextEditingController();

  void _limpar() {
    _texto.clear();
    widget.aoMudar('');
    setState(() {});
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _texto,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: widget.dica,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _texto.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpar busca',
                  icon: const Icon(Icons.close),
                  onPressed: _limpar,
                ),
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        onChanged: (valor) {
          widget.aoMudar(valor);
          setState(() {});
        },
      ),
    );
  }
}
