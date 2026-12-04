const _manter = Object();

class Cliente {
  const Cliente({
    this.id,
    required this.nome,
    required this.telefone,
    this.email,
    this.documento,
    this.endereco,
    this.observacoes,
    this.criadoEm,
  });

  factory Cliente.fromMap(Map<String, Object?> mapa) {
    final criadoEm = mapa['criadoEm'] ?? mapa['criado_em'];
    return Cliente(
      id: mapa['id'] as int?,
      nome: mapa['nome'] as String,
      telefone: mapa['telefone'] as String,
      email: mapa['email'] as String?,
      documento: (mapa['documento'] ?? mapa['doc']) as String?,
      endereco: mapa['endereco'] as String?,
      observacoes: (mapa['observacoes'] ?? mapa['obs']) as String?,
      criadoEm: criadoEm == null
          ? null
          : criadoEm is DateTime
              ? criadoEm
              : DateTime.parse(criadoEm as String),
    );
  }

  final int? id;
  final String nome;
  final String telefone;
  final String? email;
  final String? documento;
  final String? endereco;
  final String? observacoes;
  final DateTime? criadoEm;

  Cliente copyWith({
    Object? id = _manter,
    String? nome,
    String? telefone,
    Object? email = _manter,
    Object? documento = _manter,
    Object? endereco = _manter,
    Object? observacoes = _manter,
    Object? criadoEm = _manter,
  }) =>
      Cliente(
        id: identical(id, _manter) ? this.id : id as int?,
        nome: nome ?? this.nome,
        telefone: telefone ?? this.telefone,
        email: identical(email, _manter) ? this.email : email as String?,
        documento: identical(documento, _manter)
            ? this.documento
            : documento as String?,
        endereco:
            identical(endereco, _manter) ? this.endereco : endereco as String?,
        observacoes: identical(observacoes, _manter)
            ? this.observacoes
            : observacoes as String?,
        criadoEm: identical(criadoEm, _manter)
            ? this.criadoEm
            : criadoEm as DateTime?,
      );

  bool get emailValido =>
      email == null ||
      email!.trim().isEmpty ||
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email!.trim());

  Map<String, Object?> toMap() => {
        'id': id,
        'nome': nome,
        'telefone': telefone,
        'email': email,
        'documento': documento,
        'endereco': endereco,
        'observacoes': observacoes,
        'criadoEm': criadoEm?.toUtc().toIso8601String(),
      };
}
