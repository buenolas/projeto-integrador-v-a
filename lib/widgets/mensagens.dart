import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common/sqlite_api.dart' show DatabaseException;

/// Mostra um aviso curto na parte de baixo da tela ("Produto cadastrado.").
void mostrarMensagem(BuildContext context, String texto) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));
}

/// Traduz o erro dos repositórios numa frase para o dono da ferragem.
///
/// - Os repositórios do Lucas já lançam mensagens em português, como
///   "Código de produto já cadastrado." (StateError e ArgumentError).
/// - Na edição, o banco pode recusar direto (DatabaseException): código
///   repetido ou valor fora das regras da tabela. Também viram frases claras.
/// - Qualquer outro erro vira uma frase genérica.
String descreverErro(Object erro) {
  if (erro is StateError) return erro.message;
  if (erro is ArgumentError && erro.message != null) return '${erro.message}';
  if (erro is DatabaseException) {
    if (erro.isUniqueConstraintError()) {
      return 'Código de produto já cadastrado.';
    }
    if (erro.toString().contains('CHECK constraint failed')) {
      return 'Algum valor não é aceito: confira preços e quantidades.';
    }
  }
  return 'Não foi possível salvar. Tente de novo.';
}
