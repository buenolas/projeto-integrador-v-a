const _manter = Object();

class Produto {
  const Produto({
    this.id,
    required this.codigo,
    required this.nome,
    this.categoria,
    this.unidade = 'un',
    this.precoCustoCentavos,
    required this.precoCentavos,
    required this.quantidade,
    this.estoqueMinimo = 0,
    this.fornecedor,
    this.criadoEm,
  });

  factory Produto.fromMap(Map<String, Object?> mapa) {
    final criadoEm = mapa['criadoEm'] ?? mapa['criado_em'];
    return Produto(
      id: mapa['id'] as int?,
      codigo: mapa['codigo'] as String,
      nome: mapa['nome'] as String,
      categoria: mapa['categoria'] as String?,
      unidade: mapa['unidade'] as String? ?? 'un',
      precoCustoCentavos:
          (mapa['precoCustoCentavos'] ?? mapa['preco_custo_centavos']) as int?,
      precoCentavos: (mapa['precoCentavos'] ??
              mapa['preco_venda_centavos'] as int?) as int? ??
          0,
      quantidade: mapa['quantidade'] as int? ?? 0,
      estoqueMinimo:
          (mapa['estoqueMinimo'] ?? mapa['estoque_minimo']) as int? ?? 0,
      fornecedor: mapa['fornecedor'] as String?,
      criadoEm: criadoEm == null
          ? null
          : criadoEm is DateTime
              ? criadoEm
              : DateTime.parse(criadoEm as String),
    );
  }

  final int? id;
  final String codigo;
  final String nome;
  final String? categoria;
  final String unidade;
  final int? precoCustoCentavos;
  final int precoCentavos;
  final int quantidade;
  final int estoqueMinimo;
  final String? fornecedor;
  final DateTime? criadoEm;

  Produto copyWith({
    Object? id = _manter,
    String? codigo,
    String? nome,
    Object? categoria = _manter,
    String? unidade,
    Object? precoCustoCentavos = _manter,
    int? precoCentavos,
    int? quantidade,
    int? estoqueMinimo,
    Object? fornecedor = _manter,
    Object? criadoEm = _manter,
  }) =>
      Produto(
        id: identical(id, _manter) ? this.id : id as int?,
        codigo: codigo ?? this.codigo,
        nome: nome ?? this.nome,
        categoria: identical(categoria, _manter)
            ? this.categoria
            : categoria as String?,
        unidade: unidade ?? this.unidade,
        precoCustoCentavos: identical(precoCustoCentavos, _manter)
            ? this.precoCustoCentavos
            : precoCustoCentavos as int?,
        precoCentavos: precoCentavos ?? this.precoCentavos,
        quantidade: quantidade ?? this.quantidade,
        estoqueMinimo: estoqueMinimo ?? this.estoqueMinimo,
        fornecedor: identical(fornecedor, _manter)
            ? this.fornecedor
            : fornecedor as String?,
        criadoEm: identical(criadoEm, _manter)
            ? this.criadoEm
            : criadoEm as DateTime?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'codigo': codigo,
        'nome': nome,
        'categoria': categoria,
        'unidade': unidade,
        'precoCustoCentavos': precoCustoCentavos,
        'precoCentavos': precoCentavos,
        'quantidade': quantidade,
        'estoqueMinimo': estoqueMinimo,
        'fornecedor': fornecedor,
        'criadoEm': criadoEm?.toUtc().toIso8601String(),
      };
}
