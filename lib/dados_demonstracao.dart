import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/insercao.dart';
import 'package:ferragista_dominio/produto.dart';

const nomeBancoDemonstracao = 'caderno_do_balcao_demonstracao.db';

/// Resumo da carga. Registros que já existiam não contam como adicionados.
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
    categoria: 'Elétrica',
    precoCustoCentavos: 450,
    precoCentavos: 790,
    quantidade: 25,
    estoqueMinimo: 5,
  ),
  Produto(
    codigo: 'DEMO-P004',
    nome: 'Luva de proteção tamanho G',
    categoria: 'Segurança',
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
    nome: 'Extensão elétrica 3 tomadas',
    categoria: 'Elétrica',
    precoCustoCentavos: 2200,
    precoCentavos: 3490,
    // Abaixo do mínimo: aparece na tela Estoque baixo da demonstração.
    quantidade: 1,
    estoqueMinimo: 3,
  ),
  Produto(
    codigo: 'DEMO-P008',
    nome: 'Cadeado 30 mm',
    categoria: 'Segurança',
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
    categoria: 'Construção',
    precoCustoCentavos: 1750,
    precoCentavos: 2890,
    // No limite do mínimo: também conta como estoque baixo.
    quantidade: 2,
    estoqueMinimo: 2,
  ),
];

const _clientesFicticios = <Cliente>[
  Cliente(
    nome: 'Cliente Demonstração 01',
    telefone: '00000000001',
    email: 'cliente01@example.test',
  ),
  Cliente(
    nome: 'Cliente Demonstração 02',
    telefone: '00000000002',
    email: 'cliente02@example.test',
  ),
  Cliente(
    nome: 'Cliente Demonstração 03',
    telefone: '00000000003',
    email: 'cliente03@example.test',
  ),
  Cliente(
    nome: 'Cliente Demonstração 04',
    telefone: '00000000004',
    email: 'cliente04@example.test',
  ),
  Cliente(
    nome: 'Cliente Demonstração 05',
    telefone: '00000000005',
    email: 'cliente05@example.test',
  ),
];

/// Pares exatos gravados pela primeira versão da demonstração.
///
/// Não remove nem altera os registros antigos; apenas os reconhece como os
/// mesmos exemplos com a grafia atualizada.
const _chavesClientesLegadas = <String, String>{
  'cliente demonstracao 01|00000000001': 'cliente demonstração 01|00000000001',
  'cliente demonstracao 02|00000000002': 'cliente demonstração 02|00000000002',
  'cliente demonstracao 03|00000000003': 'cliente demonstração 03|00000000003',
  'cliente demonstracao 04|00000000004': 'cliente demonstração 04|00000000004',
  'cliente demonstracao 05|00000000005': 'cliente demonstração 05|00000000005',
};

/// Insere exemplos fictícios sem modificar registros existentes.
///
/// Códigos DEMO-P e pares de nome/telefone dos clientes identificam apenas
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

  final clientesExistentes = <String>{};
  for (final registro in await clientes.listar()) {
    final chave = chaveCliente(registro.cliente);
    clientesExistentes.add(chave);
    final equivalenteAtual = _chavesClientesLegadas[chave];
    if (equivalenteAtual != null) clientesExistentes.add(equivalenteAtual);
  }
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
