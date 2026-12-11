import 'package:despierta/phone/hint_layer.dart';
import 'package:despierta/phone/guide_ring.dart';
import 'package:despierta/recording.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Modo de grabación de pantalla: sin la bandera, nada cambia.
void main() {
  test('sin RECORDING, la bandera está apagada y START solo vale en depuración', () {
    expect(kRecording, isFalse);
    expect(RecordingFrame.defaultEnabled, isFalse);
    expect(kStartAllowed, isTrue); // los tests corren en modo depuración
    expect(startAllowed(debug: false, recording: false), isFalse);
    expect(startAllowed(debug: true, recording: false), isTrue);
    expect(startAllowed(debug: false, recording: true), isTrue);
  });

  test('sin RECORDING, la ventana de Linux no se toca', () async {
    // Sin la bandera vuelve sin llamar al canal "despierta/window".
    await setUpRecordingWindow();
  });

  testWidgets('RecordingFrame apagado devuelve la app tal cual', (tester) async {
    const child = SizedBox(key: ValueKey('app'));
    await tester.pumpWidget(const RecordingFrame(child: child));
    expect(find.byType(FittedBox), findsNothing);
    expect(find.byType(AspectRatio), findsNothing);
    expect(tester.widget(find.byKey(const ValueKey('app'))), same(child));
  });

  testWidgets('RecordingFrame encendido encaja un lienzo de 360x640', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Size? seen;
    double? ratio;
    await tester.pumpWidget(
      RecordingFrame(
        enabled: true,
        child: Builder(
          builder: (context) {
            seen = MediaQuery.sizeOf(context);
            ratio = MediaQuery.devicePixelRatioOf(context);
            return const SizedBox.expand();
          },
        ),
      ),
    );
    expect(seen, recordingCanvas);
    expect(ratio, 2);
  });

  testWidgets('sin RECORDING, el "?" de las pistas sigue latiendo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(child: HelpButton(onTap: () {}, pulse: true)),
      ),
    );
    expect(tester.widget<GuideRing>(find.byType(GuideRing)).active, isTrue);
  });
}
