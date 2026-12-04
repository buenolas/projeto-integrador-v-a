import 'package:material_ui/material_ui.dart';

import 'dialogos.dart';

/// Protege um formulário contra a perda do que foi digitado.
///
/// Se algum dos [campos] estiver diferente de quando a tela abriu, voltar
/// (seta da barra ou botão "voltar" do Android) pergunta antes de descartar.
/// Sem mudanças, a tela fecha direto. Fechar ao salvar (`Navigator.pop` com o
/// resultado) não passa por aqui.
class ProtecaoDeSaida extends StatefulWidget {
  const ProtecaoDeSaida({super.key, required this.campos, required this.child});

  final List<TextEditingController> campos;
  final Widget child;

  @override
  State<ProtecaoDeSaida> createState() => _ProtecaoDeSaidaState();
}

class _ProtecaoDeSaidaState extends State<ProtecaoDeSaida> {
  // Foto dos campos ao abrir a tela. Tirada no initState (e não com `late`),
  // para não ser criada só depois da primeira digitação.
  late final List<String> _iniciais;
  bool _alterado = false;

  @override
  void initState() {
    super.initState();
    _iniciais = [for (final c in widget.campos) c.text];
    for (final c in widget.campos) {
      c.addListener(_verificar);
    }
  }

  void _verificar() {
    var alterado = false;
    for (var i = 0; i < widget.campos.length; i++) {
      if (widget.campos[i].text != _iniciais[i]) {
        alterado = true;
        break;
      }
    }
    if (alterado != _alterado) setState(() => _alterado = alterado);
  }

  Future<void> _aoTentarVoltar(bool saiu, Object? _) async {
    if (saiu) return;
    final navegador = Navigator.of(context);
    if (await confirmarDescarte(context)) navegador.pop();
  }

  @override
  void dispose() {
    for (final c in widget.campos) {
      c.removeListener(_verificar);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_alterado,
      onPopInvokedWithResult: _aoTentarVoltar,
      child: widget.child,
    );
  }
}
