import 'package:ferragista_dominio/produto.dart';
import 'package:test/test.dart';

void main() {
  const mapa = <String, Object?>{
    'codigo': '0007',
    'nome': 'Parafuso de teste',
    'precoCentavos': 1299,
    'quantidade': 0,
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

  test('Produto restaura os campos e reproduz o mapa original', () {
    final objeto = Produto.fromMap(mapa);
    expect(objeto.codigo, mapa['codigo']);
    expect(objeto.nome, mapa['nome']);
    expect(objeto.precoCentavos, mapa['precoCentavos']);
    expect(objeto.quantidade, mapa['quantidade']);
    expect(objeto.toMap(), mapa);
  });
}
