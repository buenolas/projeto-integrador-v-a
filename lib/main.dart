import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CadernoDoBalcaoApp());
}

/// Raiz do aplicativo "Caderno do Balcão".
///
/// Metáfora do XP: o app é o caderno do balcão, ou seja, o que o dono da
/// ferragem anotava no papel agora fica no celular.
///
/// Por enquanto mostra só uma tela vazia (cartão G03). A tela inicial com
/// menu entra no cartão N01.
class CadernoDoBalcaoApp extends StatelessWidget {
  const CadernoDoBalcaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caderno do Balcão',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      home: const Scaffold(body: Center(child: Text('Caderno do Balcão'))),
    );
  }
}
