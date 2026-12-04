class Produto {
  const Produto({
    required this.codigo,
    required this.nome,
    required this.precoCentavos,
    required this.quantidade,
  });

  factory Produto.fromMap(Map<String, Object?> mapa) {
    return Produto(
      codigo: mapa['codigo'] as String,
      nome: mapa['nome'] as String,
      precoCentavos: mapa['precoCentavos'] as int,
      quantidade: mapa['quantidade'] as int,
    );
  }

  final String codigo;
  final String nome;
  final int precoCentavos;
  final int quantidade;

  Map<String, Object?> toMap() => {
        'codigo': codigo,
        'nome': nome,
        'precoCentavos': precoCentavos,
        'quantidade': quantidade,
      };
}
