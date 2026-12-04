/// Validações usadas nos formulários de produto (P07) e cliente (C07).
///
/// Cada validador devolve `null` quando o valor está certo, ou a mensagem de
/// erro que aparece embaixo do campo. Os testes estão em
/// `test/validadores_test.dart`.
abstract final class Validadores {
  /// Campo de texto que não pode ficar vazio.
  ///
  /// [campo] já vem com o artigo: "o nome", "o código", "a unidade".
  static String? obrigatorio(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) return 'Informe $campo.';
    return null;
  }

  /// Converte "12,50" ou "12.50" em 12.5. Devolve `null` se não for número.
  static double? lerDecimal(String? valor) {
    final texto = (valor ?? '').trim().replaceAll(',', '.');
    if (texto.isEmpty) return null;
    return double.tryParse(texto);
  }

  /// Converte reais digitados em centavos, como o banco guarda:
  /// "39,90" vira 3990. Devolve `null` para vazio ou texto inválido.
  static int? lerCentavos(String? valor) {
    final reais = lerDecimal(valor);
    return reais == null ? null : (reais * 100).round();
  }

  /// Converte o texto em número inteiro. Devolve `null` se não for inteiro.
  static int? lerInteiro(String? valor) => int.tryParse((valor ?? '').trim());

  /// Valor em dinheiro: aceita vírgula ou ponto e não aceita negativo.
  static String? valorNaoNegativo(
    String? valor,
    String campo, {
    bool obrigatorio = true,
  }) {
    if ((valor ?? '').trim().isEmpty) {
      return obrigatorio ? 'Informe $campo.' : null;
    }
    final numero = lerDecimal(valor);
    if (numero == null) return 'Digite um número válido.';
    if (numero < 0) return 'O valor não pode ser negativo.';
    return null;
  }

  /// Quantidade: número inteiro, sem negativo.
  static String? inteiroNaoNegativo(
    String? valor,
    String campo, {
    bool obrigatorio = true,
  }) {
    if ((valor ?? '').trim().isEmpty) {
      return obrigatorio ? 'Informe $campo.' : null;
    }
    final numero = lerInteiro(valor);
    if (numero == null) return 'Digite um número inteiro.';
    if (numero < 0) return 'O valor não pode ser negativo.';
    return null;
  }

  /// Telefone obrigatório, com DDD: 10 dígitos (fixo) ou 11 (celular).
  /// Aceita com ou sem máscara: "(62) 99999-1234" ou "62999991234".
  static String? telefone(String? valor) {
    if ((valor ?? '').trim().isEmpty) return 'Informe o telefone.';
    final digitos = valor!.replaceAll(RegExp(r'\D'), '');
    if (digitos.length < 10 || digitos.length > 11) {
      return 'Digite o telefone com DDD.';
    }
    return null;
  }

  static final _formatoEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// E-mail é opcional; se for preenchido, precisa ter formato válido.
  static String? email(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return null;
    if (!_formatoEmail.hasMatch(texto)) return 'Digite um e-mail válido.';
    return null;
  }
}
