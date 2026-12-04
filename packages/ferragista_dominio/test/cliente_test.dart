import 'package:ferragista_dominio/cliente.dart';
import 'package:test/test.dart';

void main() {
  const mapa = <String, Object?>{
    'id': null,
    'nome': 'Cliente de teste',
    'telefone': '0000-0000',
    'email': null,
    'documento': null,
    'endereco': null,
    'observacoes': null,
    'criadoEm': null,
  };

  test('Cliente preserva cada campo na conversão para mapa', () {
    const objeto = Cliente(nome: 'Cliente de teste', telefone: '0000-0000');
    expect(objeto.toMap(), mapa);
  });

  test('Cliente restaura campos antigos com valores opcionais vazios', () {
    final objeto = Cliente.fromMap(const {
      'nome': 'Cliente de teste',
      'telefone': '0000-0000',
    });
    expect(objeto.toMap(), mapa);
  });
}
