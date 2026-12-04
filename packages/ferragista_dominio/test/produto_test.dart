import 'package:ferragista_dominio/produto.dart';
import 'package:test/test.dart';

void main() {
  const mapa = <String, Object?>{
    'id': null,
    'codigo': '0007',
    'nome': 'Parafuso de teste',
    'categoria': null,
    'unidade': 'un',
    'precoCustoCentavos': null,
    'precoCentavos': 1299,
    'quantidade': 0,
    'estoqueMinimo': 0,
    'fornecedor': null,
    'criadoEm': null,
  };

  test('Produto preserva cada campo na conversão para mapa', () {
    const objeto = Produto(
      codigo: '0007',
      nome: 'Parafuso de teste',
      precoCentavos: 1299,
      quantidade: 0,
    );
    expect(objeto.toMap(), mapa);
  });

  test('Produto restaura campos antigos com valores v4 padrão', () {
    final objeto = Produto.fromMap(const {
      'codigo': '0007',
      'nome': 'Parafuso de teste',
      'precoCentavos': 1299,
      'quantidade': 0,
    });
    expect(objeto.toMap(), mapa);
  });
}
