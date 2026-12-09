import 'package:flutter/material.dart';

import 'bitcoin_apps/naranjita/lightning/ln_lab.dart';
import 'phone/game_controller.dart';
import 'phone/credits.dart';
import 'phone/phone_shell.dart';

/// Solo en desarrollo: `--dart-define=NJ_LAB=1` abre Naranjita 1.3 suelta (Lightning sin guion).
const _njLab = String.fromEnvironment('NJ_LAB');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_njLab.isNotEmpty) return runApp(const NaranjitaLab());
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
      // El aviso y los créditos van fuera del teléfono simulado, nunca dentro de sus apps.
      home: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => controller.noticeSeen
            ? PhoneFrame(
                onInfo: () => showCredits(context),
                // "Tu hoja", fuera del marco del teléfono (specs/03-twelve-words.md §7.5).
                sheet: controller.engine.sheetVisible ? controller.engine.naranjita?.sheet : null,
                child: PhoneShell(c: controller),
              )
            : NoticeScreen(onAccept: controller.acceptNotice),
      ),
    );
  }
}
