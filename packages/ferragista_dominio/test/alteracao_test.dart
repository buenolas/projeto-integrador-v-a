import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:test/test.dart';

void main() {
  test('altera preço e exclui apenas o produto selecionado', () async {
    final repo = ProdutosEmMemoria();
    const a =
        Produto(codigo: '001', nome: 'Porca', precoCentavos: 10, quantidade: 2);
    const b =
        Produto(codigo: '1', nome: 'Prego', precoCentavos: 20, quantidade: 1);
    await repo.inserir(a);
    await repo.inserir(b);
    expect(await repo.atualizarPreco('0001', 99), isFalse);
    expect(await repo.excluir('0001'), isFalse);
    expect(await repo.listar(), [a, b]);
    expect(await repo.atualizarPreco('001', 99), isTrue);
    final itens = await repo.listar();
    expect(itens.first.toMap(), {...a.toMap(), 'precoCentavos': 99});
    expect(itens.last, b);
    await expectLater(repo.inserir(a), throwsStateError);
    expect(await repo.excluir('001'), isTrue);
    expect(await repo.listar(), [b]);
    expect(await repo.excluir('001'), isFalse);
  });

  test('altera telefone e exclui pelo registro, inclusive entre homônimos',
      () async {
    final repo = ClientesEmMemoria();
    const cliente = Cliente(nome: 'Nome fictício', telefone: '000-01');
    await repo.inserir(cliente);
    await repo.inserir(cliente);
    final antes = await repo.listar();
    final id = antes.first.id;
    expect(await repo.atualizarTelefone(-1, '000-02'), isFalse);
    expect(await repo.excluir(-1), isFalse);
    await expectLater(repo.atualizarTelefone(id, '   '), throwsArgumentError);
    expect(await repo.listar(), antes);
    expect(await repo.atualizarTelefone(id, ' (00) 000-02 '), isTrue);
    final depois = await repo.listar();
    expect(depois.first.id, id);
    expect(depois.first.cliente.toMap(),
        {...cliente.toMap(), 'id': id, 'telefone': ' (00) 000-02 '});
    expect(depois.last, antes.last);
    expect(await repo.excluir(id), isTrue);
    expect(await repo.listar(), [antes.last]);
    expect(await repo.atualizarTelefone(id, '001'), isFalse);
    expect(await repo.listar(), [antes.last]);
  });
}
