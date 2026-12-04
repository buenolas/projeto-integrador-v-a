import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'tema.dart';

void main() {
  runApp(const CadernoDoBalcaoApp());
}

/// Raiz do aplicativo "Caderno do Balcão".
///
/// Metáfora do XP: o app é o caderno do balcão, ou seja, o que o dono da
/// ferragem anotava no papel agora fica no celular.
class CadernoDoBalcaoApp extends StatelessWidget {
  const CadernoDoBalcaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caderno do Balcão',
      debugShowCheckedModeBanner: false,
      theme: temaDoBalcao(),
      home: const HomePage(),
    );
  }
}
