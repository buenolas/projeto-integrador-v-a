import 'package:ferragista_dominio/produto.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/formatos.dart';
import '../../utils/validadores.dart';
import '../../widgets/campo_texto.dart';
import '../../widgets/mensagens.dart';
import '../../widgets/protecao_de_saida.dart';

/// Formulário de produto, para cadastro e edição (cartão P07).
///
/// - Cadastro: [inicial] nulo.
/// - Edição: [inicial] com o produto atual; id e data de cadastro são mantidos.
///
/// Os preços são digitados em reais ("39,90") e viram centavos (3990), que é
/// como o banco do Lucas guarda dinheiro. A unidade é sempre "un", porque o
/// banco só aceita essa unidade por enquanto.
///
/// [aoSalvar] grava o produto (no repositório). Se der erro, por exemplo
/// código repetido, a mensagem aparece e a tela continua aberta com o que foi
/// digitado. Se der certo, a tela fecha devolvendo o produto salvo.
class ProdutoFormPage extends StatefulWidget {
  const ProdutoFormPage({super.key, this.inicial, required this.aoSalvar});

  final Produto? inicial;
  final Future<void> Function(Produto produto) aoSalvar;

  bool get editando => inicial != null;

  @override
  State<ProdutoFormPage> createState() => _ProdutoFormPageState();
}

class _ProdutoFormPageState extends State<ProdutoFormPage> {
  final _form = GlobalKey<FormState>();
  bool _salvando = false;

  late final Produto? _p = widget.inicial;
  late final _codigo = TextEditingController(text: _p?.codigo);
  late final _nome = TextEditingController(text: _p?.nome);
  late final _categoria = TextEditingController(text: _p?.categoria);
  late final _precoVenda = TextEditingController(
    text: Formatos.centavosParaCampo(_p?.precoCentavos),
  );
  late final _precoCusto = TextEditingController(
    text: Formatos.centavosParaCampo(_p?.precoCustoCentavos),
  );
  late final _quantidade = TextEditingController(
    text: '${_p?.quantidade ?? 0}',
  );
  late final _estoqueMinimo = TextEditingController(
    text: '${_p?.estoqueMinimo ?? 0}',
  );
  late final _fornecedor = TextEditingController(text: _p?.fornecedor);

  String? _textoOuNulo(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _salvar() async {
    if (_salvando || !_form.currentState!.validate()) return;

    final produto = Produto(
      id: _p?.id,
      codigo: _codigo.text.trim(),
      nome: _nome.text.trim(),
      categoria: _textoOuNulo(_categoria),
      unidade: 'un',
      precoCentavos: Validadores.lerCentavos(_precoVenda.text)!,
      precoCustoCentavos: Validadores.lerCentavos(_precoCusto.text),
      quantidade: Validadores.lerInteiro(_quantidade.text) ?? 0,
      estoqueMinimo: Validadores.lerInteiro(_estoqueMinimo.text) ?? 0,
      fornecedor: _textoOuNulo(_fornecedor),
      criadoEm: _p?.criadoEm,
    );

    setState(() => _salvando = true);
    try {
      await widget.aoSalvar(produto);
      if (mounted) Navigator.of(context).pop(produto);
    } catch (erro) {
      if (!mounted) return;
      setState(() => _salvando = false);
      mostrarMensagem(context, descreverErro(erro));
    }
  }

  @override
  void dispose() {
    for (final c in [
      _codigo,
      _nome,
      _categoria,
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

    return ProtecaoDeSaida(
      campos: [
        _codigo,
        _nome,
        _categoria,
        _precoVenda,
        _precoCusto,
        _quantidade,
        _estoqueMinimo,
        _fornecedor,
      ],
      child: Scaffold(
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
                maiusculas: TextCapitalization.characters,
                validator: (v) => Validadores.obrigatorio(v, 'o código'),
              ),
              CampoTexto(
                controller: _nome,
                rotulo: 'Nome *',
                maiusculas: TextCapitalization.sentences,
                validator: (v) => Validadores.obrigatorio(v, 'o nome'),
              ),
              CampoTexto(
                controller: _categoria,
                rotulo: 'Categoria',
                maiusculas: TextCapitalization.sentences,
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
                rotulo: 'Quantidade em estoque (un) *',
                teclado: inteiro,
                validator: (v) =>
                    Validadores.inteiroNaoNegativo(v, 'a quantidade'),
              ),
              CampoTexto(
                controller: _estoqueMinimo,
                rotulo: 'Estoque mínimo (un)',
                ajuda:
                    'Com esta quantidade ou menos, o produto aparece em '
                    '"Estoque baixo"',
                teclado: inteiro,
                validator: (v) => Validadores.inteiroNaoNegativo(
                  v,
                  'o estoque mínimo',
                  obrigatorio: false,
                ),
              ),
              CampoTexto(
                controller: _fornecedor,
                rotulo: 'Fornecedor',
                maiusculas: TextCapitalization.words,
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _salvando ? null : _salvar,
                icon: const Icon(Icons.save),
                label: Text(_salvando ? 'Salvando...' : 'Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
