import 'package:material_ui/material_ui.dart';

import '../../utils/validadores.dart';
import '../../widgets/campo_texto.dart';

/// Formulário de produto, para cadastro e edição (cartão P07).
///
/// Contrato com a camada de dados (Lucas): o formulário recebe e devolve os
/// dados no mesmo formato de `Produto.toMap()`, com os nomes das colunas da
/// tabela `produtos` do plano (codigo, nome, categoria, unidade, preco_custo,
/// preco_venda, quantidade, estoque_minimo, fornecedor).
///
/// - Cadastro: `inicial` nulo.
/// - Edição: `inicial` com `produto.toMap()`. Campos que o formulário não
///   mostra (id, criado_em) voltam como vieram.
///
/// Ao salvar, fecha a tela devolvendo o mapa com `Navigator.pop`. Quem abriu
/// a tela converte com `Produto.fromMap` e grava no repositório.
class ProdutoFormPage extends StatefulWidget {
  const ProdutoFormPage({super.key, this.inicial});

  final Map<String, Object?>? inicial;

  bool get editando => inicial != null;

  @override
  State<ProdutoFormPage> createState() => _ProdutoFormPageState();
}

class _ProdutoFormPageState extends State<ProdutoFormPage> {
  final _form = GlobalKey<FormState>();

  late final _codigo = _campo('codigo');
  late final _nome = _campo('nome');
  late final _categoria = _campo('categoria');
  late final _unidade = _campo('unidade', padrao: 'un');
  late final _precoVenda = _campoDinheiro('preco_venda');
  late final _precoCusto = _campoDinheiro('preco_custo');
  late final _quantidade = _campo('quantidade', padrao: '0');
  late final _estoqueMinimo = _campo('estoque_minimo', padrao: '0');
  late final _fornecedor = _campo('fornecedor');

  TextEditingController _campo(String chave, {String padrao = ''}) {
    final valor = widget.inicial?[chave];
    return TextEditingController(text: valor == null ? padrao : '$valor');
  }

  /// Mostra dinheiro no jeito brasileiro: 12.5 vira "12,50".
  TextEditingController _campoDinheiro(String chave) {
    final valor = widget.inicial?[chave];
    final texto = valor is num
        ? valor.toStringAsFixed(2).replaceAll('.', ',')
        : '';
    return TextEditingController(text: texto);
  }

  String? _textoOuNulo(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  void _salvar() {
    if (!_form.currentState!.validate()) return;

    final dados = <String, Object?>{
      ...?widget.inicial,
      'codigo': _codigo.text.trim(),
      'nome': _nome.text.trim(),
      'categoria': _textoOuNulo(_categoria),
      'unidade': _unidade.text.trim(),
      'preco_venda': Validadores.lerDecimal(_precoVenda.text),
      'preco_custo': Validadores.lerDecimal(_precoCusto.text),
      'quantidade': Validadores.lerInteiro(_quantidade.text) ?? 0,
      'estoque_minimo': Validadores.lerInteiro(_estoqueMinimo.text) ?? 0,
      'fornecedor': _textoOuNulo(_fornecedor),
    };

    Navigator.of(context).pop(dados);
  }

  @override
  void dispose() {
    for (final c in [
      _codigo,
      _nome,
      _categoria,
      _unidade,
      _precoVenda,
      _precoCusto,
      _quantidade,
      _estoqueMinimo,
      _fornecedor,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const dinheiro = TextInputType.numberWithOptions(decimal: true);
    const inteiro = TextInputType.number;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editando ? 'Editar produto' : 'Novo produto'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CampoTexto(
              controller: _codigo,
              rotulo: 'Código *',
              validator: (v) => Validadores.obrigatorio(v, 'o código'),
            ),
            CampoTexto(
              controller: _nome,
              rotulo: 'Nome *',
              validator: (v) => Validadores.obrigatorio(v, 'o nome'),
            ),
            CampoTexto(controller: _categoria, rotulo: 'Categoria'),
            CampoTexto(
              controller: _unidade,
              rotulo: 'Unidade *',
              ajuda: 'Ex.: un, pç, kg, m, cx, rolo',
              validator: (v) => Validadores.obrigatorio(v, 'a unidade'),
            ),
            CampoTexto(
              controller: _precoVenda,
              rotulo: 'Preço de venda (R\$) *',
              teclado: dinheiro,
              validator: (v) =>
                  Validadores.valorNaoNegativo(v, 'o preço de venda'),
            ),
            CampoTexto(
              controller: _precoCusto,
              rotulo: 'Preço de custo (R\$)',
              teclado: dinheiro,
              validator: (v) => Validadores.valorNaoNegativo(
                v,
                'o preço de custo',
                obrigatorio: false,
              ),
            ),
            CampoTexto(
              controller: _quantidade,
              rotulo: 'Quantidade em estoque *',
              teclado: inteiro,
              validator: (v) =>
                  Validadores.inteiroNaoNegativo(v, 'a quantidade'),
            ),
            CampoTexto(
              controller: _estoqueMinimo,
              rotulo: 'Estoque mínimo',
              ajuda: 'Abaixo disso o produto aparece em "Estoque baixo"',
              teclado: inteiro,
              validator: (v) => Validadores.inteiroNaoNegativo(
                v,
                'o estoque mínimo',
                obrigatorio: false,
              ),
            ),
            CampoTexto(controller: _fornecedor, rotulo: 'Fornecedor'),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
