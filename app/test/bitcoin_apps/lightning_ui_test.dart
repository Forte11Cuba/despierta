// Pantallas de Naranjita 1.3 (Lightning) a 360×640 dp, sin desbordes: abrir el canal, crear una
// factura, escanear y pagar, el detalle sin bloque, "No cabe" y el cubo.

import 'package:despierta/bitcoin_apps/naranjita/lightning/bucket.dart';
import 'package:despierta/bitcoin_apps/naranjita/lightning/ln_screens.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_app.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _seed = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
const _day = 4;
const _clock = '9:00';
const _fees = {'low': 100, 'normal': 200, 'high': 600};

NaranjitaState _wallet() => NaranjitaState(
  mnemonic: _seed,
  address: 'bcrt1qcr8te4kr609gcawutmrza0j4xv80jy8zmfp6l0',
  welcomed: true,
  version: '1.3',
  verified: true,
  movements: [NaranjitaMovement(10000, confirmed: true, day: 3, clock: '18:20')],
)..ensureChain(6);

/// Naranjita 1.3 con acciones que cambian la wallet directamente (como hará el motor).
class _Host extends StatefulWidget {
  const _Host(this.w, {this.log, this.offline = false});

  final NaranjitaState w;
  final List<String>? log;
  final bool offline;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  String? clipboard;

  @override
  Widget build(BuildContext context) {
    final w = widget.w;
    T act<T>(String name, T Function() f) {
      final r = f();
      widget.log?.add(name);
      setState(() {});
      return r;
    }

    return MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(size: Size(360, 640), disableAnimations: true),
        child: Scaffold(
          body: SizedBox(
            width: 360,
            height: 640,
            child: NaranjitaApp(
              wallet: w,
              version: '1.3',
              onStart: () {},
              onCopy: (_) {},
              today: _day,
              offline: widget.offline,
              onTryPay: () => widget.log?.add('try_pay'),
              ln: NjLnActions(
                openChannel: (a, f) =>
                    act('open_channel', () => w.openChannel(a, fee: _fees[f]!, day: _day, clock: _clock)),
                fees: _fees,
                peer: 'Nodo de Naranjita',
                feeNote: 'Hoy, el nodo de Naranjita no cobra por pasar tus pagos.',
                createInvoice: (a, n) => act('create_invoice', () => w.createInvoice(a, n, day: _day, clock: _clock)),
                copyInvoice: (c) => act('copy', () => clipboard = c),
                scan: () => act('scan', () => w.lightning.lastToPay?.code),
                paste: () => clipboard,
                checkPay: (c) => w.lightning.checkPay(c, _day * 1440 + 9 * 60),
                payInvoice: (c) => act('pay_invoice', () => w.payInvoice(c, day: _day, clock: _clock)),
                lnDetails: (_) => widget.log?.add('ln_details'),
                suggestOpen: 10000,
                suggestAmount: 8000,
                suggestNote: 'Para la turbina',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void _small(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('abrir el canal: sugerencia, 200 + 9 800, Pendiente y al bloque, Confirmado', (tester) async {
    _small(tester);
    final w = _wallet();
    final log = <String>[];
    await tester.pumpWidget(_Host(w, log: log));
    expect(find.byKey(const ValueKey('nj-bucket-empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('naranjita-balance-10000')), findsOneWidget);

    await _tap(tester, 'nj-open-channel');
    await tester.enterText(find.byKey(const ValueKey('nj-open-amount')), '1');
    await tester.pumpAndSettle();
    await _tap(tester, 'nj-open-amount-suggest');
    expect(find.byKey(const ValueKey('nj-open-cap-9800')), findsOneWidget);
    expect(find.text(UiStrings.sats(200)), findsOneWidget);
    expect(find.text(UiStrings.njWith('Nodo de Naranjita')), findsOneWidget);
    // Comisión alta: el canal tendría 9 400; se vuelve a la normal.
    await _tap(tester, 'nj-fee-high');
    expect(find.byKey(const ValueKey('nj-open-cap-9400')), findsOneWidget);
    await _tap(tester, 'nj-fee-normal');
    await _tap(tester, 'nj-open-confirm');

    expect(log, ['open_channel']);
    expect(find.byKey(const ValueKey('nj-bucket')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-can-send-9800')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-can-receive-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-channel-pending')), findsOneWidget);
    expect(find.byKey(const ValueKey('naranjita-balance-0')), findsOneWidget);

    // Llega un bloque (lo hará la línea `block` del guion).
    w.addBlocks(1);
    await tester.pumpWidget(_Host(w, log: log));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nj-channel-pending')), findsNothing);
    await _tap(tester, 'nj-open-${w.channel!.seq}');
    expect(find.byKey(const ValueKey('nj-open-status-true')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-open-block')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('escanear la factura de Tomás y pagar: comisión 0, aviso del subsidio, Pagado y sin bloque', (
    tester,
  ) async {
    _small(tester);
    final w = _wallet()
      ..openChannel(10000)
      ..addBlocks(1);
    w.addInvoiceFrom('Tomás', 8000, 'Rebobinar turbina', day: _day, clock: '8:50');
    final log = <String>[];
    await tester.pumpWidget(_Host(w, log: log));

    await _tap(tester, 'nj-send');

    await _tap(tester, 'nj-send-ln');
    await _tap(tester, 'nj-scan');
    expect(find.byKey(const ValueKey('nj-viewfinder')), findsOneWidget);
    await _tap(tester, 'nj-scan-read');
    expect(find.byKey(const ValueKey('nj-summary-sats')), findsOneWidget);
    expect(find.text('Rebobinar turbina'), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-summary-fee-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-fee-note')), findsOneWidget);
    await _tap(tester, 'nj-pay-confirm');

    expect(find.byKey(const ValueKey('nj-paid')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-can-send-1800')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-can-receive-8000')), findsOneWidget);
    await _tap(tester, 'nj-paid-details');
    expect(find.byKey(const ValueKey('nj-ln-no-block')), findsOneWidget);
    expect(find.text(UiStrings.njNoBlock), findsOneWidget);
    expect(log, ['scan', 'pay_invoice', 'ln_details']);

    // Volver a pagar la misma factura: ya pagada.
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pumpAndSettle();
    await _tap(tester, 'nj-send');
    await _tap(tester, 'nj-send-ln');
    await _tap(tester, 'nj-scan');
    expect(find.text(UiStrings.njScanNothing), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pegar una factura ya pagada o de la red real: no deja pagar', (tester) async {
    _small(tester);
    final w = _wallet()
      ..openChannel(10000)
      ..addBlocks(1);
    final t = w.addInvoiceFrom('Tomás', 1000, 'x', day: _day, clock: '8:50');
    w.payInvoice(t.code, day: _day, clock: '8:55');
    await tester.pumpWidget(_Host(w));
    await _tap(tester, 'nj-send');
    await _tap(tester, 'nj-send-ln');
    await tester.enterText(find.byKey(const ValueKey('nj-paste-field')), t.code);
    await tester.pumpAndSettle();
    await _tap(tester, 'nj-paste-continue');
    expect(find.byKey(const ValueKey('nj-ln-error-alreadyPaid')), findsOneWidget);
    final pay = tester.widget<FilledButton>(find.byKey(const ValueKey('nj-pay-confirm')));
    expect(pay.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recibir › Lightning: importe y nota sugeridos, la factura con QR y Copiar', (tester) async {
    _small(tester);
    final w = _wallet()
      ..openChannel(10000)
      ..addBlocks(1);
    final log = <String>[];
    await tester.pumpWidget(_Host(w, log: log));
    await _tap(tester, 'naranjita-receive');
    expect(find.byKey(const ValueKey('nj-receive-chain')), findsOneWidget);
    await _tap(tester, 'nj-receive-ln');
    await tester.enterText(find.byKey(const ValueKey('nj-invoice-amount')), '80');
    await tester.pumpAndSettle();
    expect(find.text('8 000'), findsOneWidget);
    await _tap(tester, 'nj-invoice-amount-suggest');
    await tester.enterText(find.byKey(const ValueKey('nj-invoice-note')), 'para');
    await tester.pumpAndSettle();
    await _tap(tester, 'nj-invoice-note-suggest');
    await _tap(tester, 'nj-create-invoice');
    final inv = w.lightning.invoices.single;
    expect(inv.sats, 8000);
    expect(inv.note, 'Para la turbina');
    expect(find.byKey(const ValueKey('nj-invoice-code')), findsOneWidget);
    await tester.scrollUntilVisible(find.text(UiStrings.njExpires), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text(UiStrings.njExpires), findsOneWidget);
    await _tap(tester, 'nj-copy-invoice');
    expect(log, ['create_invoice', 'copy']);
    expect(tester.takeException(), isNull);
  });

  // Una factura que no se pudo pagar no queda en la wallet de quien cobra (quien ve el fallo es
  // quien paga): sin tarjeta "Sin cobrar". El fallo queda solo como estado interno.
  testWidgets('Sin tarjeta "Sin cobrar" cuando un cobro no entra', (tester) async {
    _small(tester);
    final w = _wallet()
      ..openChannel(10000)
      ..addBlocks(1);
    w.receiveLn(8000, note: 'Para la turbina', day: _day, clock: _clock);
    await tester.pumpWidget(_Host(w));
    expect(w.lightning.failed?.sats, 8000);
    expect(find.byKey(const ValueKey('nj-no-room')), findsNothing);
    expect(find.text('Sin cobrar'), findsNothing);
    expect(find.byKey(const ValueKey('nj-can-receive-0')), findsOneWidget);
    // Ajustes › Canales, de solo lectura.
    await _tap(tester, 'naranjita-settings');
    expect(find.byKey(const ValueKey('nj-settings-channel')), findsOneWidget);
    expect(find.textContaining('Lightning.'), findsOneWidget); // "Versión 1.3 · … y Lightning."
    expect(tester.takeException(), isNull);
  });

  testWidgets('el cubo y los dos cubos con tubo se dibujan y animan sin errores', (tester) async {
    var left = 6, right = 4, fill = 9800;
    late StateSetter set;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, s) {
            set = s;
            return Column(
              children: [
                SatsBucket(capacity: 9800, fill: fill),
                SatsBucket(capacity: 10, fill: 3, width: 24, height: 28, handle: false),
                BucketPair(left: left, right: right),
              ],
            );
          },
        ),
      ),
    );
    set(() {
      fill = 1800;
      left = 3;
      right = 7;
    });
    await tester.pump(const Duration(milliseconds: 300));
    final painter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<BucketPairPainter>()
        .single;
    expect(painter.flowing, isTrue);
    await tester.pumpAndSettle();
    final done = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<BucketPairPainter>()
        .single;
    expect(done.leftFraction, closeTo(0.3, 1e-9));
    expect(done.flowing, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inicio On-chain, Recibir y Enviar; Enviar ofrece On-chain (en gris) y Lightning', (tester) async {
    _small(tester);
    final w = _wallet()
      ..openChannel(10000)
      ..addBlocks(1);
    await tester.pumpWidget(_Host(w));
    expect(find.text(UiStrings.njOnChain), findsOneWidget);
    expect(find.text('On-chain'), findsOneWidget);
    expect(find.text(UiStrings.njReceive), findsOneWidget);
    expect(find.text(UiStrings.njSend), findsOneWidget);
    expect(find.text('Pagar'), findsNothing);

    await _tap(tester, 'nj-send');
    final chain = tester.widget<ListTile>(find.byKey(const ValueKey('nj-send-chain')));
    expect(chain.enabled, isFalse);
    expect(chain.onTap, isNull);
    expect(find.text(UiStrings.njSendLater), findsOneWidget);
    expect(find.text(UiStrings.njByLightningSub), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nj-send-chain')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nj-send-chain')), findsOneWidget); // No va a ninguna parte.

    await _tap(tester, 'nj-send-ln');
    expect(find.text(UiStrings.njSendLnTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-scan')), findsOneWidget);
    // Atrás vuelve a la elección.
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nj-send-ln')), findsOneWidget);

    // Recibir: las mismas dos opciones, y su título.
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pumpAndSettle();
    await _tap(tester, 'naranjita-receive');
    expect(find.text(UiStrings.njByChainSub), findsOneWidget);
    await _tap(tester, 'nj-receive-ln');
    expect(find.text(UiStrings.njReceiveLnTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin conexión: el aviso sale al elegir Lightning, no al tocar Enviar; al cerrarlo, try_pay', (
    tester,
  ) async {
    _small(tester);
    final w = _wallet()
      ..openChannel(10000)
      ..addBlocks(1);
    final log = <String>[];
    await tester.pumpWidget(_Host(w, log: log, offline: true));
    await _tap(tester, 'nj-send');
    expect(find.text(UiStrings.offlineLightning), findsNothing);
    await _tap(tester, 'nj-send-ln');
    expect(find.text(UiStrings.offlineLightning), findsOneWidget);
    await _tap(tester, 'nj-offline-close');
    expect(find.text(UiStrings.offlineLightning), findsNothing);
    expect(log, ['try_pay']);
    // Recibir › Lightning, igual.
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pumpAndSettle();
    await _tap(tester, 'naranjita-receive');
    await _tap(tester, 'nj-receive-ln');
    expect(find.text(UiStrings.offlineLightning), findsOneWidget);
    await _tap(tester, 'nj-offline-close');
    expect(log, ['try_pay', 'try_pay']);
    expect(tester.takeException(), isNull);
  });
}
