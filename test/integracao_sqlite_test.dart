import 'package:ferragista_dominio/cliente.dart';
import 'package:ferragista_dominio/database_helper.dart';
import 'package:ferragista_dominio/produto.dart';
import 'package:ferragista_dominio/sqlite_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// DatabaseException vem do sqflite_common, já exportado pelo sqflite_ffi.

import 'package:caderno_do_balcao/utils/formatos.dart';
import 'package:caderno_do_balcao/utils/validadores.dart';
import 'package:caderno_do_balcao/widgets/mensagens.dart';

/// Contrato entre as telas (Hugo) e o banco SQLite (Lucas).
///
/// Grava no SQLite real (em memória, pelo sqflite_common_ffi) exatamente o
/// que as telas produzem: preço digitado em reais convertido para centavos,
/// unidade "un", edição pelo id, entrada e saída de estoque com copyWith e o
/// id do cliente vindo do registro da lista.
void main() {
  late DatabaseHelper helper;
  late ProdutosSqlite produtos;
  late ClientesSqlite clientes;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    helper = DatabaseHelper(factory: databaseFactoryFfiNoIsolate);
    produtos = ProdutosSqlite(helper: helper, path: inMemoryDatabasePath);
    clientes = ClientesSqlite(helper: helper, path: inMemoryDatabasePath);
  });

  tearDown(() => helper.close());

  test('produto do formulário (reais → centavos, unidade un) é gravado e '
      'lido de volta igual', () async {
    await produtos.inserir(
      Produto(
        codigo: 'MRT-27',
        nome: 'Martelo de unha 27 mm',
        precoCentavos: Validadores.lerCentavos('39,90')!,
        precoCustoCentavos: Validadores.lerCentavos('25.5'),
        quantidade: 12,
        estoqueMinimo: 3,
      ),
    );

    final lido = (await produtos.listar()).single;
    expect(lido.id, isNotNull);
    expect(lido.criadoEm, isNotNull);
    expect(lido.unidade, 'un');
    expect(Formatos.reaisDeCentavos(lido.precoCentavos), r'R$ 39,90');
    expect(Formatos.reaisDeCentavos(lido.precoCustoCentavos), r'R$ 25,50');
  });

  test(
    'edição, entrada e saída de estoque usam atualizar e mantêm a data',
    () async {
      await produtos.inserir(
        const Produto(
          codigo: 'CIM-50',
          nome: 'Cimento 50 kg',
          precoCentavos: 3450,
          quantidade: 2,
          estoqueMinimo: 5,
        ),
      );
      final original = (await produtos.listar()).single;

      expect(
        await produtos.atualizar(original.copyWith(quantidade: 12)),
        isTrue,
      );
      expect(
        await produtos.atualizar(
          original.copyWith(quantidade: 7, precoCentavos: 3600),
        ),
        isTrue,
      );

      final lido = (await produtos.listar()).single;
      expect(lido.quantidade, 7);
      expect(lido.precoCentavos, 3600);
      expect(lido.criadoEm, original.criadoEm);
      expect(
        Formatos.estoqueBaixo(quantidade: lido.quantidade, minimo: 5),
        isFalse,
      );
    },
  );

  test('código repetido devolve a mensagem que a tela mostra', () async {
    const produto = Produto(
      codigo: 'PRF-6',
      nome: 'Parafuso',
      precoCentavos: 50,
      quantidade: 100,
    );
    await produtos.inserir(produto);

    expect(
      () => produtos.inserir(produto),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          'Código de produto já cadastrado.',
        ),
      ),
    );
  });

  test('valor recusado pelas regras da tabela vira uma frase clara', () async {
    final db = await helper.open(path: inMemoryDatabasePath);
    Object? erro;
    try {
      await db.insert('produtos', {
        'codigo': 'NEG-1',
        'nome': 'Negativo',
        'preco_venda_centavos': -1,
        'quantidade': 1,
      });
    } catch (e) {
      erro = e;
    }

    expect(erro, isA<DatabaseException>());
    expect(
      descreverErro(erro!),
      'Algum valor não é aceito: confira preços e quantidades.',
    );
  });

  test('editar para um código que já existe também mostra a mensagem certa '
      '(e não a genérica)', () async {
    await produtos.inserir(
      const Produto(
        codigo: 'PRF-6',
        nome: 'Parafuso',
        precoCentavos: 50,
        quantidade: 100,
      ),
    );
    await produtos.inserir(
      const Produto(
        codigo: 'PRG-2',
        nome: 'Prego',
        precoCentavos: 10,
        quantidade: 300,
      ),
    );
    final prego = (await produtos.listar(busca: 'PRG-2')).single;

    Object? erro;
    try {
      await produtos.atualizar(prego.copyWith(codigo: 'PRF-6'));
    } catch (e) {
      erro = e;
    }

    expect(erro, isNotNull);
    expect(descreverErro(erro!), 'Código de produto já cadastrado.');
  });

  test('excluir pelo código tira o produto do banco', () async {
    await produtos.inserir(
      const Produto(
        codigo: 'TRN-5',
        nome: 'Trena',
        precoCentavos: 2490,
        quantidade: 4,
      ),
    );
    expect(await produtos.excluir('TRN-5'), isTrue);
    expect(await produtos.listar(), isEmpty);
  });

  test('cliente: cadastro, edição pelo id do registro e exclusão', () async {
    final salvo = await clientes.inserir(
      const Cliente(nome: 'José da Obra', telefone: '(62) 99999-1234'),
    );
    expect(salvo.id, isNotNull);

    final registro = (await clientes.listar()).single;
    final daLista = registro.cliente.copyWith(id: registro.id);
    expect(
      await clientes.atualizar(daLista.copyWith(email: 'jose@exemplo.com')),
      isTrue,
    );

    final lido = (await clientes.listar()).single.cliente;
    expect(lido.email, 'jose@exemplo.com');
    expect(lido.criadoEm, salvo.criadoEm);

    expect(await clientes.excluir(registro.id), isTrue);
    expect(await clientes.listar(), isEmpty);
  });
}
