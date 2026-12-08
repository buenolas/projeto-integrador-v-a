# Caderno do Balcão

Aplicativo Flutter pensado para o dono de uma ferragem cadastrar **produtos** e
**clientes** e controlar o **estoque**, com os dados guardados num banco
**SQLite** no próprio celular.

Projeto Integrador V-A do curso de Análise e Desenvolvimento de Sistemas da
PUC Goiás, feito com a metodologia **XP (Extreme Programming)**.

> **Metáfora do XP:** o app é o "caderno do balcão". O que o dono da ferragem
> anotava no papel agora fica no celular.

> **Sobre o parceiro:** não houve parceria com uma organização real. O
> contexto da ferragem é um cenário simulado pela equipe.

## Equipe

| Integrante | Papel |
|---|---|
| Hugo Leonardo Cardoso Moisés | Telas e implementação do app |
| Lucas Bueno | Banco de dados e repositórios |
| João Vitor Bueno | Relatório e vídeo de apresentação |

Quadro Kanban do projeto (cartões, iterações e responsáveis):
https://github.com/users/buenolas/projects/1 (também na aba **Projects** do
repositório)

## O que o app faz

- **Produtos:** cadastrar, listar, buscar por nome ou código (sem diferenciar
  maiúsculas e acentos), ver o detalhe, editar e excluir (com confirmação).
- **Clientes:** cadastrar, listar, buscar por nome ou telefone, ver o detalhe,
  editar e excluir (com confirmação).
- **Estoque:** registrar entrada e saída no detalhe do produto (o estoque
  nunca fica negativo), destaque laranja para o estoque baixo e uma tela só
  com os produtos que precisam de reposição.
- **Validações:** campos obrigatórios, preços e quantidades sem valores
  negativos, código de produto sem repetição, telefone com DDD e e-mail válido.
- **Cuidados no balcão:** voltar de um formulário com algo digitado e não
  salvo pergunta antes de descartar; o telefone digitado só com números
  aparece como "(62) 99999-1234"; o teclado já abre com maiúscula nos nomes e
  em maiúsculas no código do produto.

### Demonstração com dados fictícios

Na tela inicial, **Abrir demonstração com dados fictícios** pede confirmação e
abre um ambiente separado em `caderno_do_balcao_demonstracao.db`. Esse banco
recebe 10 produtos (2 deles com estoque baixo, para a tela de reposição ter o
que mostrar) e 5 clientes de exemplo; o SQLite principal não é lido nem
alterado. Códigos `DEMO-P` e pares nome/telefone já existentes no banco de
demonstração são ignorados, sem atualização nem exclusão. Preços ficam em
centavos e estoques em unidades inteiras. Os telefones são claramente fictícios
e os e-mails usam o domínio reservado `.test`. A ação pode ser repetida para
completar uma carga parcial. É esse ambiente que o vídeo e o roteiro de
teste de aceitação usam.

## Requisitos

- Flutter 3.50 ou mais novo (Dart 3.14), canal stable
- Para rodar no celular: Android SDK (Android Studio) e um emulador ou um
  celular com depuração USB ligada
- Para rodar os testes basta o Flutter: os testes do banco usam o
  `sqflite_common_ffi`, que roda o SQLite no computador, sem emulador

## Como rodar

```bash
git clone https://github.com/buenolas/projeto-integrador-v-a.git
cd projeto-integrador-v-a
flutter pub get
flutter run            # com um emulador aberto ou um celular conectado
```

Para gerar o instalador do Android:

```bash
flutter build apk --release
# o arquivo fica em build/app/outputs/flutter-apk/app-release.apk
```

Para montar o .zip da entrega (código do último commit, APK e documentos,
conferindo o limite de 150 MB do Lyceum):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\empacotar_entrega.ps1 -Extras "C:\caminho\Relatorio.pdf"
# gera entrega\PI-VA_Caderno_do_Balcao.zip
```

## Como testar

```bash
# app (telas, formulários e integração com o SQLite)
flutter analyze
flutter test

# pacote do banco de dados
cd packages/ferragista_dominio
flutter pub get
flutter analyze
flutter test
```

Os testes do app incluem:

| Arquivo | O que verifica |
|---|---|
| `validadores_test.dart`, `formatos_test.dart` | Regras dos campos, dinheiro em reais e centavos, datas, busca sem acento |
| `formularios_test.dart` | Formulários de produto e cliente: obrigatórios, negativos, e-mail, edição |
| `dialogos_busca_test.dart` | Confirmação de exclusão, quantidade de estoque e campo de busca |
| `home_page_test.dart`, `widget_test.dart` | Tela inicial, tema, navegação e abertura da demonstração |
| `dados_demonstracao_test.dart`, `dados_demonstracao_sqlite_test.dart` | Carga dos exemplos: quantidades, estoque baixo, repetição sem duplicar e banco separado |
| `produtos_fluxo_test.dart`, `clientes_fluxo_test.dart` | Fluxos completos, do cadastro à exclusão, como o usuário faria |
| `integracao_sqlite_test.dart` | O que as telas gravam é aceito pelo SQLite real |

O roteiro de teste de aceitação, preparado mas não aplicado, está em
[`docs/teste-de-aceitacao.md`](docs/teste-de-aceitacao.md).

## Estrutura do projeto

```
lib/
  main.dart                  abre o banco (e o da demonstração) e entrega os repositórios às telas
  tema.dart                  cores e estilo do app (laranja e grafite)
  dados_demonstracao.dart    10 produtos e 5 clientes fictícios da demonstração
  data/
    ferragista_database.dart cria o DatabaseHelper com o sqflite do Android
  pages/
    home_page.dart           tela inicial com o menu
    produtos/                lista, detalhe, formulário e estoque baixo
    clientes/                lista, detalhe e formulário
  utils/
    validadores.dart         regras dos campos dos formulários
    formatos.dart            dinheiro, quantidade, data e busca sem acento
  widgets/                   peças reaproveitadas (busca, campos, diálogos)
packages/
  ferragista_dominio/        modelos, DatabaseHelper e repositórios SQLite
test/                        testes do app (apoio/ tem o app montado para teste)
assets/images/logo.png       logotipo usado na tela inicial
```

As telas não escrevem SQL nem abrem o banco: elas recebem os repositórios
(`RepositorioProdutos` e `RepositorioClientes`) prontos do `main.dart`. Nos
testes, entram os repositórios em memória do próprio pacote.

## Banco de dados

SQLite local, com duas tabelas (`produtos` e `clientes`). O detalhe do
esquema, das regras e da migração está no
[README do pacote](packages/ferragista_dominio/README.md), e a forma de ligar
as telas está no [GUIA_TELAS.md](packages/ferragista_dominio/GUIA_TELAS.md).

- Dinheiro é guardado em **centavos** (inteiro). A tela mostra e recebe em
  reais ("39,90") e converte.
- A unidade dos produtos é **un** (é a que o banco aceita hoje).
- Código de produto é único; preços e quantidades não podem ser negativos.

## Como a equipe trabalha (XP)

- **Cartões e iterações:** cada tarefa é uma issue com critério de aceite,
  responsável e iteração (milestone), acompanhada no quadro Kanban.
- **Entregas pequenas:** cada cartão vira um commit ou um PR pequeno.
- **Testes primeiro (TDD):** as regras de validação, formatos e modelos têm
  testes escritos antes do código.
- **Revisão em par:** todo PR descreve o que muda e como testar, e passa por
  revisão, `flutter analyze` e `flutter test` antes do merge.
- **Padrão de código:** `dart format` e `flutter_lints`, com nomes do domínio
  em português (Produto, Cliente, estoque).
- **Commits:** a primeira linha diz o cartão e o que mudou (por exemplo,
  `P07 e C07: formulários de produto e cliente com validações`), e
  `Closes #N` fecha a issue quando o código entra na `main`.
