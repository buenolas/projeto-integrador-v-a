import 'package:flutter_test/flutter_test.dart';

import 'package:caderno_do_balcao/utils/validadores.dart';

/// Testes escritos antes do código (TDD), para as validações dos
/// formulários de produto (P07) e cliente (C07).
void main() {
  group('obrigatorio', () {
    test('recusa vazio e só espaços', () {
      expect(Validadores.obrigatorio('', 'o nome'), 'Informe o nome.');
      expect(Validadores.obrigatorio('   ', 'o nome'), 'Informe o nome.');
      expect(Validadores.obrigatorio(null, 'o código'), 'Informe o código.');
    });

    test('aceita texto preenchido', () {
      expect(Validadores.obrigatorio('Martelo', 'o nome'), isNull);
    });
  });

  group('lerDecimal', () {
    test('aceita vírgula ou ponto e ignora espaços', () {
      expect(Validadores.lerDecimal('12,50'), 12.5);
      expect(Validadores.lerDecimal('12.50'), 12.5);
      expect(Validadores.lerDecimal(' 7 '), 7.0);
    });

    test('devolve null para vazio ou texto inválido', () {
      expect(Validadores.lerDecimal(''), isNull);
      expect(Validadores.lerDecimal('abc'), isNull);
      expect(Validadores.lerDecimal('1,2,3'), isNull);
    });
  });

  group('lerCentavos', () {
    test(
      'converte reais digitados em centavos, sem erro de arredondamento',
      () {
        expect(Validadores.lerCentavos('39,90'), 3990);
        expect(Validadores.lerCentavos('0.1'), 10);
        expect(Validadores.lerCentavos('19,99'), 1999);
        expect(Validadores.lerCentavos('7'), 700);
      },
    );

    test('devolve null para vazio ou inválido', () {
      expect(Validadores.lerCentavos(''), isNull);
      expect(Validadores.lerCentavos('dez'), isNull);
    });
  });

  group('valorNaoNegativo', () {
    test('obrigatório: recusa vazio, inválido e negativo', () {
      expect(
        Validadores.valorNaoNegativo('', 'o preço de venda'),
        'Informe o preço de venda.',
      );
      expect(
        Validadores.valorNaoNegativo('dez', 'o preço de venda'),
        'Digite um número válido.',
      );
      expect(
        Validadores.valorNaoNegativo('-1', 'o preço de venda'),
        'O valor não pode ser negativo.',
      );
    });

    test('opcional: aceita vazio, mas não negativo', () {
      expect(
        Validadores.valorNaoNegativo(
          '',
          'o preço de custo',
          obrigatorio: false,
        ),
        isNull,
      );
      expect(
        Validadores.valorNaoNegativo(
          '-0,01',
          'o preço de custo',
          obrigatorio: false,
        ),
        'O valor não pode ser negativo.',
      );
    });

    test('aceita zero e valores positivos', () {
      expect(Validadores.valorNaoNegativo('0', 'o preço'), isNull);
      expect(Validadores.valorNaoNegativo('19,90', 'o preço'), isNull);
    });
  });

  group('inteiroNaoNegativo', () {
    test('recusa decimal, texto e negativo', () {
      expect(
        Validadores.inteiroNaoNegativo('2,5', 'a quantidade'),
        'Digite um número inteiro.',
      );
      expect(
        Validadores.inteiroNaoNegativo('x', 'a quantidade'),
        'Digite um número inteiro.',
      );
      expect(
        Validadores.inteiroNaoNegativo('-3', 'a quantidade'),
        'O valor não pode ser negativo.',
      );
    });

    test('vazio conta como zero quando não é obrigatório', () {
      expect(
        Validadores.inteiroNaoNegativo(
          '',
          'o estoque mínimo',
          obrigatorio: false,
        ),
        isNull,
      );
    });

    test('aceita zero e positivos', () {
      expect(Validadores.inteiroNaoNegativo('0', 'a quantidade'), isNull);
      expect(Validadores.inteiroNaoNegativo('150', 'a quantidade'), isNull);
    });
  });

  group('telefone', () {
    test('é obrigatório e precisa de DDD (10 ou 11 dígitos)', () {
      expect(Validadores.telefone(''), 'Informe o telefone.');
      expect(Validadores.telefone('9999-1234'), 'Digite o telefone com DDD.');
      expect(
        Validadores.telefone('(62) 9 9999-1234 12'),
        'Digite o telefone com DDD.',
      );
    });

    test('aceita com ou sem máscara', () {
      expect(Validadores.telefone('(62) 99999-1234'), isNull);
      expect(Validadores.telefone('6232101234'), isNull);
    });
  });

  group('email', () {
    test('vazio é aceito, porque o e-mail é opcional', () {
      expect(Validadores.email(''), isNull);
      expect(Validadores.email(null), isNull);
    });

    test('se preenchido, precisa ser válido', () {
      expect(Validadores.email('joao@'), 'Digite um e-mail válido.');
      expect(Validadores.email('joao.com'), 'Digite um e-mail válido.');
      expect(Validadores.email('joao @ex.com'), 'Digite um e-mail válido.');
      expect(Validadores.email('joao@ferragem.com.br'), isNull);
    });
  });
}
