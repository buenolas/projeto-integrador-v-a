# Ligação dos repositórios às telas

As telas Flutter devem receber interfaces, não criar a factory SQLite nem executar SQL:

- Lista de produtos: RepositorioProdutos.listar(busca: texto). A busca inclui nome/código, é literal para % e _, e a ordem segue o ID.
- Formulário de produto: inserir(produto) para novo; atualizar(produto) para edição completa. Use atualizarPreco(codigo, centavos) para a ação já existente.
- Lista de clientes: RepositorioClientes.listar(busca: texto). Cada resultado tem id técnico em RegistroCliente.
- Formulário de cliente: inserir(cliente) retorna o registro com ID e criadoEm; atualizar(cliente) salva todos os campos. atualizarTelefone(id, telefone) permanece disponível.
- Exclusões usam excluir(codigo) em Produto e excluir(id) em Cliente.

O app declara `ferragista_dominio` por path em `pubspec.yaml`. O factory Android injetável está em `lib/data/ferragista_database.dart`; `criarDatabaseHelper()` usa a factory do sqflite por padrão e aceita outra `DatabaseFactory` quando necessário. O composition root abre o helper uma vez e injeta o helper e o mesmo caminho local em `ProdutosSqlite` e `ClientesSqlite`. Feche o helper ao encerrar a camada de dados. Testes Windows injetam `databaseFactoryFfi` diretamente no helper.

Produto mantém compatibilidade com o construtor antigo e adiciona categoria, unidade un, custo em centavos opcional, estoque mínimo, fornecedor, ID e data de criação. Cliente mantém nome e telefone e adiciona email opcional, documento, endereço, observações, ID e data de criação. Datas de criação são geradas pelo SQLite e preservadas nas edições. O email é verificado ao inserir ou editar. Nenhum dado real deve ser usado em testes.
