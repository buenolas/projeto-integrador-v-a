import 'package:ferragista_dominio/cliente.dart';
import 'package:test/test.dart';

void main() {
  const mapa = <String, Object?>{
    'nome': 'Cliente de teste',
    'telefone': '0000-0000',
  };

  test('Cliente preserva cada campo na conversão para mapa', () {
    const objeto = Cliente(
      nome: 'Cliente de teste',
      telefone: '0000-0000',
    );
    expect(objeto.toMap(), mapa);
  });

  test('Cliente restaura os campos e reproduz o mapa original', () {
    final objeto = Cliente.fromMap(mapa);
    expect(objeto.nome, mapa['nome']);
    expect(objeto.telefone, mapa['telefone']);
    expect(objeto.toMap(), mapa);
  });
}
