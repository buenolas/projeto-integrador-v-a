# Prévia local da ferragista simulada

O estoque é contado exclusivamente em unidades inteiras. O cenário é simulado, sem parceiro real confirmado. Use apenas dados fictícios, como o produto DEMO-001 e o cliente de exemplo.

No Windows, clique duas vezes em `abrir-previa.cmd` nesta pasta e abra http://127.0.0.1:18743/ no navegador. O iniciador usa o Dart portátil já preparado ou o Dart disponível no PATH. Com Dart no terminal, também é possível executar `dart tool/previa.dart`. Para encerrar uma execução iniciada pelo arquivo, use Ctrl+C na janela.

A página temporária usa os repositórios Dart em memória. Reiniciar restaura os exemplos e descarta os cadastros da sessão. O aplicativo Android em Flutter é uma entrega separada.

## Banco local

O esquema inicial versionado (versão 1) está em lib/database_helper.dart. O helper recebe uma DatabaseFactory: no Android, a camada de integração pode fornecer a factory sqflite; no Windows, os testes usam sqflite_common_ffi. O pacote Dart mantém a dependência comum e não depende do Flutter.

O dinheiro é armazenado em INTEGER como centavos. Isso preserva o contrato do domínio e evita arredondamento de ponto flutuante. A interface pode exibir reais, mas deve converter explicitamente para centavos inteiros antes da gravação. A versão inicial cria produtos e clientes com chaves técnicas e constraints mínimas, usando apenas fixtures fictícias nos testes.

## Limites da persistência CRUD atual

Os repositórios atuais persistem os campos cobertos pelos modelos provisórios: código, nome, preço de venda em centavos e quantidade de Produto; nome e telefone de Cliente. O schema já reserva categoria, unidade, preço de custo, estoque mínimo, fornecedor e criado_em para Produto, além de email, documento, endereço, observações e criado_em para Cliente. Os modelos e os métodos de inserção ainda não expõem esses campos. O email opcional também ainda não tem validação. O suporte completo depende de ampliar os modelos sem remover os construtores já usados pelo app e pela prévia.
A busca SQLite usa parâmetros e trata % e _ como caracteres literais via instr. A comparação sem diferença de caixa segue lower() do SQLite, que não normaliza acentos e pode ter limitações fora de ASCII. O resultado é ordenado pelo ID técnico crescente.
