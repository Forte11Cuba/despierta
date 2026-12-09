// Solo para desarrollo: Naranjita 1.3 suelta, sin guion, para probar Lightning en Linux mientras el
// guion del capítulo 4 no está aprobado (`flutter run -d linux --dart-define=NJ_LAB=1`). En una
// compilación sin NJ_LAB, `main.dart` no la usa y el compilador la quita.
//
// Empieza con 10 000 sats confirmados en la cadena. La barra de arriba (fuera del teléfono) hace lo
// que haría el guion: que llegue un bloque, que Tomás enseñe una factura, que alguien pague la
// última factura del jugador, que pase una hora.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../naranjita_app.dart';
import '../naranjita_state.dart';
import '../wallet/naranjita_wallet.dart';
import 'ln_screens.dart';

/// Comisiones de la cadena del laboratorio (las del guion del capítulo 4).
const labFees = {'low': 100, 'normal': 200, 'high': 600};

class NaranjitaLab extends StatefulWidget {
  const NaranjitaLab({super.key});

  @override
  State<NaranjitaLab> createState() => _NaranjitaLabState();
}

class _NaranjitaLabState extends State<NaranjitaLab> {
  late final NaranjitaState w;
  String? clipboard;
  int minutes = 9 * 60;
  String? last;

  static const day = 4;

  String get clock => '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    final seed = newGameMnemonic();
    w = NaranjitaState(
      mnemonic: seed,
      welcomed: true,
      version: '1.3',
      verified: true,
      movements: [NaranjitaMovement(10000, confirmed: true, day: 3, clock: '18:20')],
    )..ensureChain(6);
    w.address = deriveRegtestAddress(seed);
  }

  void _say(String s) => setState(() => last = s);

  @override
  Widget build(BuildContext context) {
    final actions = NjLnActions(
      openChannel: (amount, fee) {
        final e = w.openChannel(amount, fee: labFees[fee]!, day: day, clock: clock);
        setState(() {});
        return e;
      },
      createInvoice: (amount, note) {
        final inv = w.createInvoice(amount, note, day: day, clock: clock);
        setState(() {});
        return inv;
      },
      copyInvoice: (code) {
        clipboard = code;
        Clipboard.setData(ClipboardData(text: code));
      },
      scan: () => w.lightning.lastToPay?.code,
      paste: () => clipboard,
      checkPay: (code) => w.lightning.checkPay(code, day * 1440 + minutes),
      payInvoice: (code) {
        final e = w.payInvoice(code, day: day, clock: clock);
        setState(() {});
        return e;
      },
      suggestOpen: 10000,
      fees: labFees,
      peer: 'Nodo de Naranjita',
      noRoom: 'No cabe: tu canal está lleno de tu lado.',
      suggestAmount: 8000,
      suggestNote: 'De tu tía',
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF2A2D31),
        body: SafeArea(
          child: Column(
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _btn('+1 bloque', () {
                    w.addBlocks(1);
                    _say('Bloque ${w.tip}');
                  }),
                  _btn('Factura de Tomás (8 000)', () {
                    w.addInvoiceFrom('Tomás', 8000, 'Rebobinar turbina', day: day, clock: clock);
                    _say('Tomás enseña su factura: Pagar › Escanear');
                  }),
                  _btn('Pagan mi factura', () {
                    final inv = w.lightning.lastOwnOpen;
                    if (inv == null) return _say('No hay factura tuya sin cobrar');
                    final e = w.receiveInvoice(inv.code, day: day, clock: clock);
                    _say(e == null ? 'Recibidos ${inv.sats}' : 'Error: ${e.name}');
                  }),
                  _btn('+1 hora', () {
                    minutes += 60;
                    _say('Son las $clock');
                  }),
                ],
              ),
              if (last != null)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(last!, style: const TextStyle(color: Colors.white70)),
                ),
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: 360,
                    height: 640,
                    child: NaranjitaApp(
                      wallet: w,
                      version: w.version,
                      onStart: () {},
                      onCopy: (a) => clipboard = a,
                      today: day,
                      ln: actions,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _btn(String label, VoidCallback onTap) => OutlinedButton(
    onPressed: onTap,
    child: Text(label, style: const TextStyle(color: Colors.white)),
  );
}
