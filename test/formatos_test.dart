import 'package:flutter_test/flutter_test.dart';

import 'package:caderno_do_balcao/utils/formatos.dart';

/// Testes escritos antes do código (TDD) para os formatos usados nas listas
/// e no detalhe (P06, P08, C06, C08, E02).
void main() {
  group('reais', () {
    test('usa vírgula nos centavos e ponto no milhar', () {
      expect(Formatos.reais(39.9), r'R$ 39,90');
      expect(Formatos.reais(0), r'R$ 0,00');
      expect(Formatos.reais(1234.5), r'R$ 1.234,50');
      expect(Formatos.reais(1234567.891), r'R$ 1.234.567,89');
    });

    test('mostra traço quando não há valor', () {
      expect(Formatos.reais(null), '—');
    });
  });

  group('centavos', () {
    test('reaisDeCentavos converte o valor do banco para exibir', () {
      expect(Formatos.reaisDeCentavos(3990), r'R$ 39,90');
      expect(Formatos.reaisDeCentavos(123456), r'R$ 1.234,56');
      expect(Formatos.reaisDeCentavos(null), '—');
    });

    test('centavosParaCampo preenche o formulário na edição', () {
      expect(Formatos.centavosParaCampo(1250), '12,50');
      expect(Formatos.centavosParaCampo(5), '0,05');
      expect(Formatos.centavosParaCampo(null), '');
    });
  });

  test('data usa dia/mês/ano', () {
    expect(Formatos.data(DateTime(2026, 12, 4, 15, 30)), '04/12/2026');
    expect(Formatos.data(null), '—');
  });

  group('quantidade', () {
    test('junta número e unidade', () {
      expect(Formatos.quantidade(12, 'un'), '12 un');
      expect(Formatos.quantidade(0, 'kg'), '0 kg');
    });

    test('usa "un" quando a unidade vem vazia', () {
      expect(Formatos.quantidade(5, null), '5 un');
      expect(Formatos.quantidade(5, '  '), '5 un');
    });
  });

  group('estoqueBaixo', () {
    test('é baixo quando a quantidade é menor ou igual ao mínimo', () {
      expect(Formatos.estoqueBaixo(quantidade: 3, minimo: 5), isTrue);
      expect(Formatos.estoqueBaixo(quantidade: 5, minimo: 5), isTrue);
      expect(Formatos.estoqueBaixo(quantidade: 6, minimo: 5), isFalse);
    });

    test('mínimo zero só avisa quando o estoque acabou', () {
      expect(Formatos.estoqueBaixo(quantidade: 0, minimo: 0), isTrue);
      expect(Formatos.estoqueBaixo(quantidade: 1, minimo: 0), isFalse);
    });
  });

  group('contem (busca)', () {
    test('ignora maiúsculas, acentos e espaços nas pontas', () {
      expect(Formatos.contem('Martelo de Unha', ' martelo '), isTrue);
      expect(Formatos.contem('Cimento Votorán', 'votoran'), isTrue);
      expect(Formatos.contem('Ação', 'acao'), isTrue);
      expect(Formatos.contem('Parafuso', 'prego'), isFalse);
    });

    test('busca vazia encontra tudo e texto nulo não encontra nada', () {
      expect(Formatos.contem('Qualquer', ''), isTrue);
      expect(Formatos.contem(null, 'a'), isFalse);
    });
  });
}
