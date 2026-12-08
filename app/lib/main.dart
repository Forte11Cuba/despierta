import 'package:flutter/material.dart';

import 'phone/game_controller.dart';
import 'phone/phone_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = await GameController.load();
  runApp(DespiertaApp(controller: controller));
}

class DespiertaApp extends StatelessWidget {
  const DespiertaApp({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Despierta',
      debugShowCheckedModeBanner: false,
      // Sin fuentes descargadas: se usa la del sistema (todo funciona sin conexión).
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF56616B))),
      home: PhoneFrame(child: PhoneShell(c: controller)),
    );
  }
}
