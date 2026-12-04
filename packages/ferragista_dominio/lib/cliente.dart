class Cliente {
  const Cliente({
    required this.nome,
    required this.telefone,
  });

  factory Cliente.fromMap(Map<String, Object?> mapa) {
    return Cliente(
      nome: mapa['nome'] as String,
      telefone: mapa['telefone'] as String,
    );
  }

  final String nome;
  final String telefone;

  Map<String, Object?> toMap() => {
        'nome': nome,
        'telefone': telefone,
      };
}
