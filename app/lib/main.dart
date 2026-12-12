import 'package:flutter/material.dart';

import 'bitcoin_apps/cajita/cajita_device.dart';
import 'bitcoin_apps/naranjita/lightning/ln_lab.dart';
import 'engine/model.dart' show AwaitKind;
import 'phone/comic_view.dart' show SceneImageScope;
import 'phone/game_controller.dart';
import 'phone/credits.dart' show NoticeScreen;
import 'menu/menu_screen.dart';
import 'phone/phone_navigator.dart';
import 'phone/phone_shell.dart';
import 'recording.dart';

/// Solo en desarrollo: `--dart-define=NJ_LAB=1` abre Naranjita 1.3 suelta (Lightning sin guion).
const _njLab = String.fromEnvironment('NJ_LAB');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_njLab.isNotEmpty) return runApp(const NaranjitaLab());
  // El motor no arranca hasta Continuar o Nueva partida (specs/menu.md §3.1). En depuración (o en
  // modo de grabación de pantalla), con START=<capítulo>/<escena>, se va directo al teléfono.
  await setUpRecordingWindow();
  final controller = await GameController.open();
  if (controller.hasDebugStart) controller.resume();
  runApp(
    RecordingFrame(
      enabled: RecordingFrame.defaultEnabled,
      child: DespiertaApp(controller: controller),
    ),
  );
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
      // Las viñetas con las manos del protagonista, según su género (script.md §8.0), en todas las rutas.
      builder: (context, child) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) =>
            SceneImageScope(gender: controller.gender, variants: controller.imageVariants, child: child!),
      ),
      // El aviso, el menú y los créditos van fuera del teléfono simulado, nunca dentro de sus apps.
      // Primero el aviso (la primera vez); después, siempre el menú (specs/menu.md §3.1).
      home: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (!controller.noticeSeen) return NoticeScreen(onAccept: controller.acceptNotice);
          if (!controller.inPhone) return MenuScreen(c: controller);
          return PhoneFrame(
            onMenu: controller.openMenu,
            // "Tu hoja", fuera del marco del teléfono (specs/03-twelve-words.md §7.5).
            sheet: controller.engine.sheetVisible ? controller.engine.naranjita?.sheet : null,
            // Capítulo 8: la cajita junto al teléfono cuando la escena declara `device: cajita`.
            cajita: controller.showCajitaDevice
                ? CajitaDevice(
                    controller: controller.cajitaController,
                    guideCable: controller.engine.awaits(AwaitKind.hwCable),
                    guideUnplug: controller.engine.awaits(AwaitKind.hwUnplug),
                  )
                : null,
            // Los avisos de las apps del teléfono, dentro de su marco.
            child: PhoneNavigator(child: PhoneShell(c: controller)),
          );
        },
      ),
    );
  }
}
