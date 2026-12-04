/// Formatos de exibição usados nas listas, no detalhe e na busca.
///
/// Testes em `test/formatos_test.dart`.
abstract final class Formatos {
  /// Dinheiro no padrão brasileiro: 1234.5 vira "R$ 1.234,50".
  /// Sem valor, mostra um traço.
  static String reais(num? valor) {
    if (valor == null) return '—';
    final partes = valor.toStringAsFixed(2).split('.');
    final inteiro = partes[0].replaceFirst('-', '');
    final sinal = valor < 0 ? '-' : '';

    final milhar = StringBuffer();
    for (var i = 0; i < inteiro.length; i++) {
      final restantes = inteiro.length - i;
      milhar.write(inteiro[i]);
      if (restantes > 1 && restantes % 3 == 1) milhar.write('.');
    }
    return 'R\$ $sinal$milhar,${partes[1]}';
  }

  /// Centavos (como o banco guarda) em reais: 3990 vira "R$ 39,90".
  static String reaisDeCentavos(int? centavos) =>
      centavos == null ? '—' : reais(centavos / 100);

  /// Centavos no formato do campo do formulário: 3990 vira "39,90".
  static String centavosParaCampo(int? centavos) => centavos == null
      ? ''
      : (centavos / 100).toStringAsFixed(2).replaceAll('.', ',');

  /// Data no padrão brasileiro, no horário do aparelho: "04/12/2026".
  static String data(DateTime? momento) {
    if (momento == null) return '—';
    final local = momento.toLocal();
    String doisDigitos(int n) => n.toString().padLeft(2, '0');
    return '${doisDigitos(local.day)}/${doisDigitos(local.month)}/${local.year}';
  }

  /// Telefone com DDD para exibir: "62999991234" vira "(62) 99999-1234" e
  /// "6232105555" vira "(62) 3210-5555". Fora desses tamanhos (por exemplo,
  /// com +55), aparece como foi digitado. O banco guarda o que foi digitado.
  static String telefone(String telefone) {
    final digitos = telefone.replaceAll(RegExp(r'\D'), '');
    if (digitos.length != 10 && digitos.length != 11) return telefone.trim();
    final ddd = digitos.substring(0, 2);
    final meio = digitos.substring(2, digitos.length - 4);
    final fim = digitos.substring(digitos.length - 4);
    return '($ddd) $meio-$fim';
  }

  /// Quantidade com a unidade: "12 un", "3 kg". Sem unidade, usa "un".
  static String quantidade(int quantidade, String? unidade) {
    final u = (unidade ?? '').trim();
    return '$quantidade ${u.isEmpty ? 'un' : u}';
  }

  /// Regra do estoque baixo (cartões E01 e E02): quantidade menor ou igual
  /// ao estoque mínimo.
  static bool estoqueBaixo({required int quantidade, required int minimo}) =>
      quantidade <= minimo;

  /// Busca simples: [texto] contém [busca], sem diferenciar maiúsculas e
  /// acentos ("votoran" encontra "Votorán").
  static bool contem(String? texto, String busca) {
    final b = _normalizar(busca);
    if (b.isEmpty) return true;
    if (texto == null) return false;
    return _normalizar(texto).contains(b);
  }

  static const _comAcento = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  static const _semAcento = 'aaaaaeeeeiiiiooooouuuucn';

  static String _normalizar(String texto) {
    final minusculo = texto.trim().toLowerCase();
    final saida = StringBuffer();
    for (final letra in minusculo.split('')) {
      final i = _comAcento.indexOf(letra);
      saida.write(i == -1 ? letra : _semAcento[i]);
    }
    return saida.toString();
  }
}
