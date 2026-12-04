import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:test/test.dart';

void main() {
  test('lista e filtra produtos na ordem de cadastro', () async {
    final repo = ProdutosEmMemoria();
    expect(await repo.listar(), isEmpty);
    const a = Produto(
        codigo: 'Z-007', nome: 'Porca', precoCentavos: 90, quantidade: 2);
    const b = Produto(
        codigo: 'A-12', nome: 'Prego', precoCentavos: 80, quantidade: 1);
    await repo.inserir(a);
    await repo.inserir(b);
    expect(await repo.listar(), [a, b]);
    expect(await repo.listar(busca: ' ORC '), [a]);
    expect(await repo.listar(busca: '-00'), [a]);
    expect(await repo.listar(busca: '0007'), isEmpty);
  });

  test('lista e filtra clientes na ordem de cadastro', () async {
    final repo = ClientesEmMemoria();
    expect(await repo.listar(), isEmpty);
    const a = Cliente(nome: 'Zilda Teste', telefone: '001-23');
    const b = Cliente(nome: 'Ana Teste', telefone: '002-45');
    await repo.inserir(a);
    await repo.inserir(b);
    final todos = await repo.listar(busca: '  ');
    expect(todos.map((r) => r.cliente.nome), [a.nome, b.nome]);
    expect(await repo.listar(busca: ' ILD '), [todos.first]);
    expect(await repo.listar(busca: '02-4'), [todos.last]);
    expect(await repo.listar(busca: '024'), isEmpty);
  });
}
