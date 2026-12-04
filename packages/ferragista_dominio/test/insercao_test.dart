import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:test/test.dart';

void main() {
  test('recusa outro produto com o mesmo código', () async {
    final InsercaoProdutos repo = ProdutosEmMemoria();
    Produto produto(String codigo, String nome) =>
        Produto(codigo: codigo, nome: nome, precoCentavos: 99, quantidade: 1);
    await repo.inserir(produto('007', 'Arruela fictícia'));
    await repo.inserir(produto('008', 'Prego fictício'));
    await expectLater(
        repo.inserir(produto('007', 'Outro item')), throwsStateError);
  });

  for (final branco in ['', '  \t']) {
    test('recusa nome em branco (comprimento ${branco.length})', () async {
      final InsercaoClientes repo = ClientesEmMemoria();
      await expectLater(repo.inserir(Cliente(nome: branco, telefone: '0000')),
          throwsArgumentError);
    });

    test('recusa telefone em branco (comprimento ${branco.length})', () async {
      final InsercaoClientes repo = ClientesEmMemoria();
      await expectLater(repo.inserir(Cliente(nome: 'Teste', telefone: branco)),
          throwsArgumentError);
    });
  }

  test('inserção preserva o telefone textual', () async {
    final InsercaoClientes repo = ClientesEmMemoria();
    const telefone = ' (00) 0000-0000 ';
    final cadastrado =
        await repo.inserir(const Cliente(nome: 'Teste', telefone: telefone));
    expect(cadastrado.telefone, telefone);
  });
}
