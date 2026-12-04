# Camada de dados da ferragista

Pacote Dart com modelos, contratos e repositórios SQLite para Produtos e Clientes. O app usa os repositórios por injeção; as telas não criam SQL nem abrem o banco diretamente.

## Esquema e regras

O schema versionado atual é v2. A migração de v1 para v2 preserva IDs e valores salvos. `DatabaseHelper` recebe uma `DatabaseFactory`, para usar `sqflite` no Android e `sqflite_common_ffi` nos testes locais.

Produto mantém o construtor anterior e inclui categoria, unidade `un`, custo opcional em centavos, estoque mínimo, fornecedor, ID e data de criação. Preços são inteiros em centavos; quantidades são inteiros não negativos. Cliente mantém nome e telefone e inclui email opcional, documento, endereço, observações, ID e data de criação. Email é validado quando informado. Datas são geradas pelo SQLite e preservadas em edições.

Os repositórios estão em `lib/sqlite_repositories.dart`. As buscas são parciais e literais para `%` e `_`, parametrizadas e ordenadas por ID. A comparação não remove acentos e o `lower()` do SQLite tem limitações para caracteres fora de ASCII.

Use apenas dados fictícios nos testes. Para a ligação das interfaces com as telas Flutter, consulte [GUIA_TELAS.md](GUIA_TELAS.md). Valores de dinheiro da UI devem ser convertidos explicitamente para centavos antes da persistência.
