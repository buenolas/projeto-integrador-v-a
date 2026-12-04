import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';

const nomeBancoDemonstracao = 'caderno_do_balcao_demonstracao.db';

/// Resumo da carga. Registros que ja existiam nao contam como adicionados.
class ResultadoCargaDemonstracao {
  const ResultadoCargaDemonstracao({
    required this.produtosAdicionados,
    required this.clientesAdicionados,
  });

  final int produtosAdicionados;
  final int clientesAdicionados;
}

const _produtosFicticios = <Produto>[
  Produto(
    codigo: 'DEMO-P001',
    nome: 'Martelo de unha 27 mm',
    categoria: 'Ferramentas',
    precoCustoCentavos: 2500,
    precoCentavos: 3990,
    quantidade: 12,
    estoqueMinimo: 3,
  ),
  Produto(
    codigo: 'DEMO-P002',
    nome: 'Chave de fenda 6 mm',
    categoria: 'Ferramentas',
    precoCustoCentavos: 1200,
    precoCentavos: 1990,
    quantidade: 18,
    estoqueMinimo: 4,
  ),
  Produto(
    codigo: 'DEMO-P003',
    nome: 'Fita isolante 19 mm',
    categoria: 'Eletrica',
    precoCustoCentavos: 450,
    precoCentavos: 790,
    quantidade: 25,
    estoqueMinimo: 5,
  ),
  Produto(
    codigo: 'DEMO-P004',
    nome: 'Luva de protecao tamanho G',
    categoria: 'Seguranca',
    precoCustoCentavos: 800,
    precoCentavos: 1290,
    quantidade: 10,
    estoqueMinimo: 2,
  ),
  Produto(
    codigo: 'DEMO-P005',
    nome: 'Trena 5 metros',
    categoria: 'Ferramentas',
    precoCustoCentavos: 1800,
    precoCentavos: 2990,
    quantidade: 8,
    estoqueMinimo: 2,
  ),
  Produto(
    codigo: 'DEMO-P006',
    nome: 'Broca para concreto 8 mm',
    categoria: 'Ferramentas',
    precoCustoCentavos: 650,
    precoCentavos: 1090,
    quantidade: 14,
    estoqueMinimo: 3,
  ),
  Produto(
    codigo: 'DEMO-P007',
    nome: 'Extensao eletrica 3 tomadas',
    categoria: 'Eletrica',
    precoCustoCentavos: 2200,
    precoCentavos: 3490,
    quantidade: 6,
    estoqueMinimo: 2,
  ),
  Produto(
    codigo: 'DEMO-P008',
    nome: 'Cadeado 30 mm',
    categoria: 'Seguranca',
    precoCustoCentavos: 1400,
    precoCentavos: 2290,
    quantidade: 9,
    estoqueMinimo: 2,
  ),
  Produto(
    codigo: 'DEMO-P009',
    nome: 'Pincel para pintura 2 polegadas',
    categoria: 'Pintura',
    precoCustoCentavos: 500,
    precoCentavos: 890,
    quantidade: 16,
    estoqueMinimo: 4,
  ),
  Produto(
    codigo: 'DEMO-P010',
    nome: 'Silicone vedante 280 g',
    categoria: 'Construcao',
    precoCustoCentavos: 1750,
    precoCentavos: 2890,
    quantidade: 7,
    estoqueMinimo: 2,
  ),
];

const _clientesFicticios = <Cliente>[
  Cliente(
    nome: 'Cliente Demonstracao 01',
    telefone: '00000000001',
    email: 'cliente01@example.test',
  ),
  Cliente(
    nome: 'Cliente Demonstracao 02',
    telefone: '00000000002',
    email: 'cliente02@example.test',
  ),
  Cliente(
    nome: 'Cliente Demonstracao 03',
    telefone: '00000000003',
    email: 'cliente03@example.test',
  ),
  Cliente(
    nome: 'Cliente Demonstracao 04',
    telefone: '00000000004',
    email: 'cliente04@example.test',
  ),
  Cliente(
    nome: 'Cliente Demonstracao 05',
    telefone: '00000000005',
    email: 'cliente05@example.test',
  ),
];

/// Insere exemplos ficticios sem modificar registros existentes.
///
/// Codigos DEMO-P e pares de nome/telefone dos clientes identificam apenas
/// estes exemplos. Consultar antes de inserir torna chamadas repetidas
/// idempotentes e permite completar uma carga parcial.
Future<ResultadoCargaDemonstracao> carregarDadosDemonstracao({
  required RepositorioProdutos produtos,
  required RepositorioClientes clientes,
}) async {
  final codigosExistentes = (await produtos.listar())
      .map((produto) => produto.codigo)
      .toSet();
  var produtosAdicionados = 0;
  for (final produto in _produtosFicticios) {
    if (!codigosExistentes.add(produto.codigo)) continue;
    await produtos.inserir(produto);
    produtosAdicionados++;
  }

  String chaveCliente(Cliente cliente) =>
      '${cliente.nome.trim().toLowerCase()}|${cliente.telefone.trim()}';

  final clientesExistentes = (await clientes.listar())
      .map((registro) => chaveCliente(registro.cliente))
      .toSet();
  var clientesAdicionados = 0;
  for (final cliente in _clientesFicticios) {
    if (!clientesExistentes.add(chaveCliente(cliente))) continue;
    await clientes.inserir(cliente);
    clientesAdicionados++;
  }

  return ResultadoCargaDemonstracao(
    produtosAdicionados: produtosAdicionados,
    clientesAdicionados: clientesAdicionados,
  );
}
