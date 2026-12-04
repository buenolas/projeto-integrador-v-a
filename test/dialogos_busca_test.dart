import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:caderno_do_balcao/tema.dart';
import 'package:caderno_do_balcao/widgets/campo_busca.dart';
import 'package:caderno_do_balcao/widgets/dialogos.dart';

/// Monta uma tela com um botão que executa [acao] e guarda o resultado.
Future<Object? Function()> telaCom(
  WidgetTester tester,
  Future<Object?> Function(BuildContext) acao,
) async {
  Object? resultado = 'nada';
  await tester.pumpWidget(
    MaterialApp(
      theme: temaDoBalcao(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => resultado = await acao(context),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return () => resultado;
}

void main() {
  group('confirmarExclusao (P08 e C08)', () {
    Future<Object?> abrirAviso(BuildContext c) => confirmarExclusao(
      c,
      titulo: 'Excluir produto?',
      mensagem: 'O produto "Martelo" será apagado.',
    );

    testWidgets('mostra o aviso e devolve true ao excluir', (tester) async {
      final resultado = await telaCom(tester, abrirAviso);
      expect(find.text('Excluir produto?'), findsOneWidget);
      expect(find.text('O produto "Martelo" será apagado.'), findsOneWidget);

      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();

      expect(resultado(), isTrue);
    });

    testWidgets('devolve false ao cancelar', (tester) async {
      final resultado = await telaCom(tester, abrirAviso);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(resultado(), isFalse);
    });
  });

  group('pedirQuantidade (E02)', () {
    Future<Object?> abrirDialogo(BuildContext c) =>
        pedirQuantidade(c, titulo: 'Entrada de estoque', unidade: 'un');

    testWidgets('recusa zero, negativo e decimal', (tester) async {
      await telaCom(tester, abrirDialogo);
      expect(find.text('Entrada de estoque'), findsOneWidget);

      for (final (digitado, erro) in [
        ('0', 'Digite um valor maior que zero.'),
        ('-2', 'O valor não pode ser negativo.'),
        ('1,5', 'Digite um número inteiro.'),
        ('', 'Informe a quantidade.'),
      ]) {
        await tester.enterText(find.byType(TextFormField), digitado);
        await tester.tap(find.text('Confirmar'));
        await tester.pumpAndSettle();
        expect(find.text(erro), findsOneWidget, reason: 'digitado: $digitado');
      }
    });

    testWidgets('devolve a quantidade ao confirmar', (tester) async {
      final resultado = await telaCom(tester, abrirDialogo);

      await tester.enterText(find.byType(TextFormField), '15');
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      expect(resultado(), 15);
    });

    testWidgets('devolve null ao cancelar', (tester) async {
      final resultado = await telaCom(tester, abrirDialogo);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(resultado(), isNull);
    });
  });

  group('CampoBusca (P06 e C06)', () {
    testWidgets('avisa cada mudança e o "x" limpa a busca', (tester) async {
      final buscas = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CampoBusca(dica: 'Buscar por nome', aoMudar: buscas.add),
          ),
        ),
      );
      expect(find.text('Buscar por nome'), findsOneWidget);
      expect(find.byTooltip('Limpar busca'), findsNothing);

      await tester.enterText(find.byType(TextField), 'mar');
      await tester.pump();
      expect(buscas.last, 'mar');

      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pump();
      expect(buscas.last, '');
      expect(find.text('mar'), findsNothing);
    });
  });
}
