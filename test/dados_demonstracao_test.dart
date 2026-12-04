import 'package:caderno_do_balcao/dados_demonstracao.dart';
import 'package:caderno_do_balcao/utils/formatos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';

void main() {
  test(
    'carrega 10 produtos e 5 clientes ficticios com valores validos',
    () async {
      final produtos = ProdutosEmMemoria();
      final clientes = ClientesEmMemoria();

      final resultado = await carregarDadosDemonstracao(
        produtos: produtos,
        clientes: clientes,
      );

      expect(resultado.produtosAdicionados, 10);
      expect(resultado.clientesAdicionados, 5);

      final listaProdutos = await produtos.listar();
      expect(listaProdutos, hasLength(10));
      expect(listaProdutos.every((p) => p.unidade == 'un'), isTrue);
      expect(listaProdutos.every((p) => p.precoCentavos >= 0), isTrue);
      expect(listaProdutos.every((p) => p.quantidade >= 0), isTrue);
      expect(listaProdutos.every((p) => p.estoqueMinimo >= 0), isTrue);

      final listaClientes = await clientes.listar();
      expect(listaClientes, hasLength(5));
      expect(
        listaClientes.every((r) => r.cliente.email?.endsWith('.test') == true),
        isTrue,
      );
    },
  );

  test('traz produtos com estoque baixo para a tela de reposição', () async {
    final produtos = ProdutosEmMemoria();
    await carregarDadosDemonstracao(
      produtos: produtos,
      clientes: ClientesEmMemoria(),
    );

    final baixos = (await produtos.listar())
        .where(
          (p) => Formatos.estoqueBaixo(
            quantidade: p.quantidade,
            minimo: p.estoqueMinimo,
          ),
        )
        .map((p) => p.codigo)
        .toSet();

    // Dois itens bastam para mostrar a tela sem esconder o resto da lista.
    expect(baixos, {'DEMO-P007', 'DEMO-P010'});
  });

  test('nao altera registros existentes e e idempotente', () async {
    final produtos = ProdutosEmMemoria();
    final clientes = ClientesEmMemoria();
    const produtoExistente = Produto(
      codigo: 'DEMO-P001',
      nome: 'Produto que ja existia',
      precoCentavos: 1,
      quantidade: 7,
    );
    const clienteExistente = Cliente(
      nome: 'Cliente Demonstração 01',
      telefone: '00000000001',
      observacoes: 'Registro anterior',
    );
    await produtos.inserir(produtoExistente);
    await clientes.inserir(clienteExistente);

    final primeira = await carregarDadosDemonstracao(
      produtos: produtos,
      clientes: clientes,
    );
    final segunda = await carregarDadosDemonstracao(
      produtos: produtos,
      clientes: clientes,
    );

    expect(primeira.produtosAdicionados, 9);
    expect(primeira.clientesAdicionados, 4);
    expect(segunda.produtosAdicionados, 0);
    expect(segunda.clientesAdicionados, 0);
    expect(
      (await produtos.listar()).firstWhere((p) => p.codigo == 'DEMO-P001'),
      produtoExistente,
    );
    expect(
      (await clientes.listar())
          .firstWhere((r) => r.cliente.nome == clienteExistente.nome)
          .cliente
          .observacoes,
      'Registro anterior',
    );
    expect(await produtos.listar(), hasLength(10));
    expect(await clientes.listar(), hasLength(5));
  });
}
