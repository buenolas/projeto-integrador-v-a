import 'package:material_ui/material_ui.dart';

/// Cores do "Caderno do Balcão" (cartão N02).
///
/// Laranja de ferragem para o que é ação e destaque; grafite para textos e
/// barras, lembrando ferramenta e metal.
abstract final class CoresDoBalcao {
  static const laranja = Color(0xFFE65100);
  static const grafite = Color(0xFF37474F);
  static const fundo = Color(0xFFFAF7F2);
}

/// Tema único do app, usado no [MaterialApp].
ThemeData temaDoBalcao() {
  final esquema = ColorScheme.fromSeed(
    seedColor: CoresDoBalcao.laranja,
    primary: CoresDoBalcao.laranja,
    secondary: CoresDoBalcao.grafite,
    surface: CoresDoBalcao.fundo,
  );

  final base = ThemeData(
    colorScheme: esquema,
    scaffoldBackgroundColor: CoresDoBalcao.fundo,
    appBarTheme: const AppBarTheme(
      backgroundColor: CoresDoBalcao.grafite,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
  );

  // Botões grandes, fáceis de tocar no balcão, com a fonte do próprio tema.
  return base.copyWith(
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: CoresDoBalcao.laranja,
      foregroundColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: CoresDoBalcao.laranja,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        textStyle: base.textTheme.labelLarge?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
