import 'cliente.dart';
import 'produto.dart';

abstract interface class InsercaoProdutos {
  Future<void> inserir(Produto produto);
}

abstract interface class InsercaoClientes {
  Future<Cliente> inserir(Cliente cliente);
}

/// Chave técnica do repositório, estável durante a vida do cadastro.
typedef RegistroCliente = ({int id, Cliente cliente});

/// A lista segue a ordem de inserção. A busca parcial ignora caixa e espaços
/// nas pontas do termo. Acentos, pontuação e zeros iniciais são preservados.
abstract interface class RepositorioProdutos implements InsercaoProdutos {
  Future<List<Produto>> listar({String busca = ''});
  Future<bool> atualizar(Produto produto);
  Future<bool> atualizarPreco(String codigo, int precoCentavos);
  Future<bool> excluir(String codigo);
}

/// Mesmas regras de ordem e busca de [RepositorioProdutos].
abstract interface class RepositorioClientes implements InsercaoClientes {
  Future<List<RegistroCliente>> listar({String busca = ''});
  Future<bool> atualizar(Cliente cliente);
  Future<bool> atualizarTelefone(int id, String telefone);
  Future<bool> excluir(int id);
}

/// Adaptador de referência para testes. Os dados vivem nesta instância.
class ProdutosEmMemoria implements RepositorioProdutos {
  @override
  Future<List<Produto>> listar({String busca = ''}) async {
    final termo = busca.trim().toLowerCase();
    return _produtos.values
        .where((p) =>
            p.nome.toLowerCase().contains(termo) ||
            p.codigo.toLowerCase().contains(termo))
        .toList();
  }

  @override
  Future<bool> atualizarPreco(String codigo, int precoCentavos) async {
    final atual = _produtos[codigo];
    if (atual == null) return false;
    _produtos[codigo] = Produto(
        codigo: codigo,
        nome: atual.nome,
        precoCentavos: precoCentavos,
        quantidade: atual.quantidade);
    return true;
  }

  @override
  Future<bool> atualizar(Produto produto) async {
    final atual = _produtos[produto.codigo];
    if (atual == null) return false;
    _produtos[produto.codigo] = produto.copyWith(
      id: atual.id,
      criadoEm: atual.criadoEm,
    );
    return true;
  }

  @override
  Future<bool> excluir(String codigo) async => _produtos.remove(codigo) != null;

  final _produtos = <String, Produto>{};

  @override
  Future<void> inserir(Produto produto) async {
    if (_produtos.containsKey(produto.codigo)) {
      throw StateError('Código de produto já cadastrado.');
    }
    _produtos[produto.codigo] = produto;
  }
}

/// Adaptador de referência para testes. Os dados vivem nesta instância.
class ClientesEmMemoria implements RepositorioClientes {
  @override
  Future<bool> atualizarTelefone(int id, String telefone) async {
    final atual = _clientes[id];
    if (atual == null) return false;
    _validarTelefone(telefone);
    _clientes[id] = atual.copyWith(telefone: telefone);
    return true;
  }

  @override
  Future<bool> atualizar(Cliente cliente) async {
    final id = cliente.id;
    if (id == null || !_clientes.containsKey(id)) return false;
    if (!cliente.emailValido) throw ArgumentError('Email inválido.');
    final atual = _clientes[id]!;
    _clientes[id] = cliente.copyWith(criadoEm: atual.criadoEm);
    return true;
  }

  @override
  Future<bool> excluir(int id) async => _clientes.remove(id) != null;

  final _clientes = <int, Cliente>{};
  int _proximoId = 1;

  void _validarTelefone(String telefone) {
    if (telefone.trim().isEmpty) {
      throw ArgumentError('Telefone obrigatório.');
    }
  }

  @override
  Future<List<RegistroCliente>> listar({String busca = ''}) async {
    final termo = busca.trim().toLowerCase();
    return [
      for (final registro in _clientes.entries)
        if (registro.value.nome.toLowerCase().contains(termo) ||
            registro.value.telefone.toLowerCase().contains(termo))
          (id: registro.key, cliente: registro.value),
    ];
  }

  @override
  Future<Cliente> inserir(Cliente cliente) async {
    if (cliente.nome.trim().isEmpty) {
      throw ArgumentError('Nome obrigatório.');
    }
    _validarTelefone(cliente.telefone);
    if (!cliente.emailValido) throw ArgumentError('Email inválido.');
    final cadastrado = cliente.copyWith(id: _proximoId++);
    _clientes[cadastrado.id!] = cadastrado;
    return cadastrado;
  }
}
