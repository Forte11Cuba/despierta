// Interfaz de "Los vales" (script.md §12.11), plano "mesa" de día: los vecinos alrededor de la mesa
// (sus manos con su teléfono, entrando cada uno por su borde), tus manos abajo, el vale delante (con
// su QR falso y su cifra) y tu teléfono (pieza del kit) con Marañón pintado en su pantalla. Nada
// naranja: las fichas y los vales son grises. Sin cronómetro; no se puede perder. 360×640 dp.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../bitcoin_apps/maranon/voucher_view.dart';
import '../../engine/model.dart';
import '../../phone/app_icons.dart';
import '../../phone/comic_view.dart' show ThoughtCloud;
import '../../phone/screen_quad.dart';
import '../../phone/ui_strings.dart';
import '../ledger/ledger_game.dart' show LedgerSay;
import '../table/table_stage.dart';
import 'vouchers_game.dart';

const vouchersHintDelay = Duration(seconds: 15);

/// Lo que tarda "Comprobando con la mint…" (espera de interfaz, spec del capítulo 5).
const vouchersCheckTime = Duration(milliseconds: 1000);

class VouchersView extends StatefulWidget {
  const VouchersView({
    super.key,
    required this.spec,
    required this.text,
    required this.tokens,
    required this.onComplete,
    this.paper = const {},
    this.vars = const {},
    this.voucherTokens = const {},
    this.voucherAmounts = const {},
    this.spentByOther = const {},
    this.mintName = '',
    this.voucher,
    this.folder = '',
    this.gender = 'n',
  });

  final VouchersSpec spec;
  final String Function(GText) text;
  final List<int> tokens;
  final Set<String> paper;
  final Map<String, int> vars;
  final Map<String, List<int>> voucherTokens;

  /// Lo que vale cada vale (para "N sats canjeados." en el teléfono de otro).
  final Map<String, int> voucherAmounts;
  final Set<String> spentByOther;
  final String mintName;
  final VoucherDrawing? Function(String id)? voucher;
  final String folder;
  final String gender;
  final void Function(List<int> tokens, Set<String> paper) onComplete;

  @override
  State<VouchersView> createState() => _VouchersViewState();
}

class _VouchersViewState extends State<VouchersView> {
  late final VouchersGame game = VouchersGame(
    widget.spec,
    tokens: widget.tokens,
    paper: widget.paper,
    vars: widget.vars,
    voucherTokens: widget.voucherTokens,
    spentByOther: widget.spentByOther,
  );
  Timer? _hintTimer;
  Timer? _check;
  bool _hint = false;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _check?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String name(String id) => id == 'tu' ? '' : t(widget.spec.seats.firstWhere((s) => s.id == id).name);

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.waitsButton) {
      _hintTimer = Timer(vouchersHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(void Function() f) {
    final before = game.step;
    setState(f);
    if (game.step != before) _arm();
    if (game.finished && !_sent) {
      _sent = true;
      widget.onComplete(List.of(game.tokens), Set.of(game.paper));
    }
  }

  void _touch(String id) {
    if (!game.touchVoucher(id)) return;
    setState(() {});
    _check = Timer(vouchersCheckTime, () {
      if (mounted) _do(game.scanDone);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = game.current;
    final fb = game.feedback;
    final hint = _hint && game.hintKey != null ? widget.spec.hints[game.hintKey] : null;
    Widget bubble(LedgerSay say, Key key) => say.name == 'tu'
        ? ThoughtCloud(t(say.text), key: key)
        : TableBubble(key: key, name: name(say.name), text: t(say.text));

    Widget? top;
    if (fb != null) {
      top = bubble(fb, const ValueKey('vo-feedback'));
    } else if (s != null) {
      top = switch (s.kind) {
        VouchersStepKind.think => ThoughtCloud(t(s.text!), key: const ValueKey('vo-think'), tapHint: true),
        VouchersStepKind.say => bubble(s.say!, const ValueKey('vo-say')),
        VouchersStepKind.ask || VouchersStepKind.keep => ThoughtCloud(t(s.text!), key: const ValueKey('vo-question')),
        VouchersStepKind.otherScan => TableBubble(
          key: const ValueKey('vo-other-scan'),
          name: name(s.seat!),
          text: widget.spentByOther.contains(s.voucher)
              ? UiStrings.mrSpent
              : UiStrings.mrRedeemed(widget.voucherAmounts[s.voucher] ?? 0),
        ),
        VouchersStepKind.pass => TableBubble(
          key: const ValueKey('vo-pass'),
          text: '${name(s.from!)} → ${name(s.to!)} · ${UiStrings.sats(s.amount)}',
        ),
        _ => null,
      };
    }

    final buttons = <Widget>[];
    if (game.waitsButton && s != null) {
      switch (s.kind) {
        case VouchersStepKind.choice || VouchersStepKind.ask || VouchersStepKind.keep:
          for (var i = 0; i < s.options.length; i++) {
            buttons.add(
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TableButton(
                  t(s.options[i].text),
                  key: ValueKey('vo-option-$i'),
                  onPressed: () => _do(() => game.choose(i)),
                ),
              ),
            );
          }
        case VouchersStepKind.finish:
          buttons.add(
            TableButton(
              widget.spec.labels['finish'] == null ? UiStrings.mrFinish : t(widget.spec.labels['finish']!),
              key: const ValueKey('vo-finish'),
              onPressed: () => _do(game.finish),
            ),
          );
        default:
          break;
      }
    }

    final seats = widget.spec.seats;
    final status = switch (game.scan) {
      ScanPhase.checking => UiStrings.mrChecking(widget.mintName),
      // Solo "500 sats canjeados.": las fichas sueltas que se comprueban con el vale (`check`) ya
      // estaban en el saldo, y un "Canjeadas." debajo se leía repetido.
      ScanPhase.done => UiStrings.mrRedeemed(widget.voucherTokens[s?.voucher]?.fold<int>(0, (a, b) => a + b) ?? 0),
      ScanPhase.idle => '',
    };
    final balance =
        '${widget.spec.labels['balance'] == null ? '' : t(widget.spec.labels['balance']!)}: '
        '${UiStrings.sats(game.balance)}';
    return GestureDetector(
      key: const ValueKey('vouchers-table'),
      behavior: HitTestBehavior.opaque,
      onTap: game.waitsButton || game.scan == ScanPhase.checking ? null : () => _do(game.tap),
      child: TableStage(
        table: widget.spec.background == null ? 'mesa-noche' : null,
        background: widget.spec.background,
        folder: widget.folder,
        lamp: const Alignment(0, -0.4),
        // De día: como mucho un 40 %, como en "Dos cubos".
        backgroundDim: const Color(0x66000000),
        // Tus manos, tu teléfono y el vale van juntos, pegados al borde de abajo de la pantalla, por
        // encima de los botones (que tapan solo el corte de la manga).
        bottom: [
          PlayerHandsAtEdge(
            playerHands(widget.gender, 'apoyadas'),
            left: VouchersLayout.hands.left,
            width: VouchersLayout.hands.width,
            sink: VouchersLayout.handsSink,
          ),
          for (var i = 0; i < widget.spec.table.length; i++)
            if (widget.voucher?.call(widget.spec.table[i]) case final v?)
              Positioned(
                left: VouchersLayout.voucher.left + i * 24,
                top: VouchersLayout.voucher.top + i * 18,
                child: GestureDetector(
                  key: ValueKey('vo-voucher-${v.id}'),
                  onTap: () => _touch(v.id),
                  child: Opacity(
                    opacity: game.redeemed.contains(v.id) ? 0.6 : 1,
                    child: game.redeemed.contains(v.id)
                        // Canjeado: arrugado y apartado.
                        ? VoucherPaper(
                            voucher: v,
                            width: VouchersLayout.crumpledWidth,
                            kit: 'vale-arrugado',
                            shadow: true,
                          )
                        : VoucherPaper(voucher: v, width: VouchersLayout.voucher.width, shadow: true),
                  ),
                ),
              ),
          Positioned(
            left: VouchersLayout.phone.left,
            top: VouchersLayout.phone.top,
            child: PhoneWithScreen(
              key: ValueKey('vo-phone-${game.balance}'),
              width: VouchersLayout.phone.width,
              child: _MaranonScreen(balance: balance, status: status, statusKey: ValueKey('vo-scan-${game.scan.name}')),
            ),
          ),
        ],
        writing: [
          // Los vecinos alrededor de la mesa, con el brazo entrando desde su borde y la manga fuera
          // de la pantalla: Mercy por la izquierda, Yunior por arriba, Rolando por la derecha.
          for (var i = 0; i < seats.length && i < 3; i++) ...[
            VouchersLayout.seat(
              i,
              KitPiece(
                neighborHands(seats[i].sign, 'sujeta', fallback: const ['apoyadas']),
                key: ValueKey('vo-hands-${seats[i].id}'),
                width: VouchersLayout.seatWidth,
                height: neighborHolds(seats[i].sign) ? VouchersLayout.seatHeight : null,
                turns: VouchersLayout.seatTurns[i],
              ),
            ),
            // La pieza `sujeta` de Yunior es el puño, sin teléfono: el suyo, en la mesa.
            if (!neighborHolds(seats[i].sign))
              Positioned(
                left: VouchersLayout.loosePhone[i].dx,
                top: VouchersLayout.loosePhone[i].dy,
                child: const KitPiece('telefono-vecino', width: 46),
              ),
          ],
          for (var i = 0; i < seats.length && i < 3; i++)
            Positioned(
              left: VouchersLayout.names[i].dx,
              top: VouchersLayout.names[i].dy,
              width: 110,
              child: Text(
                t(seats[i].name),
                textAlign: TextAlign.center,
                style: hand(17, color: Colors.white).copyWith(shadows: _shadow),
              ),
            ),
          if (s?.kind == VouchersStepKind.keep)
            Positioned(
              left: VouchersLayout.keep.dx,
              top: VouchersLayout.keep.dy,
              child: Row(
                children: [
                  for (final o in s!.options)
                    Padding(
                      padding: const EdgeInsets.only(right: 18),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 8.0 + o.amount / 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFB8BEC4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          Text(
                            UiStrings.groupThousands(o.amount),
                            style: hand(15, color: Colors.white).copyWith(shadows: _shadow),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
        ui: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 40,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: game.waitsButton
                        ? IconButton(
                            key: const ValueKey('vo-hint'),
                            tooltip: UiStrings.hintButton,
                            onPressed: () => setState(() => _hint = true),
                            icon: const Icon(Icons.help_outline, color: Colors.white),
                          )
                        : null,
                  ),
                ),
                if (top != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 130),
                    child: SingleChildScrollView(child: top),
                  ),
                const Spacer(),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TableBubble(key: const ValueKey('vo-hint-text'), text: t(hint)),
                  ),
                ...buttons,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _shadow = [Shadow(color: Color(0xCC000000), blurRadius: 4, offset: Offset(0, 1))];

/// ¿La pieza `sujeta` de este vecino lleva el teléfono en la mano? (La de Yunior es el puño.)
bool neighborHolds(String sign) => sign == 'mercy' || sign == 'rolando';

/// Dónde va cada cosa en la mesa de "Los vales", en unidades del lienzo (360 × 640). Los vecinos y
/// sus nombres, en el lienzo de arriba; tus manos, tu teléfono y el vale, en el de abajo
/// (`TableStage.bottom`), pegados al borde de abajo de la pantalla.
abstract final class VouchersLayout {
  /// Ancho de la pieza de las manos de un vecino antes de girarla.
  static const seatWidth = 124.0;

  /// Alto de las piezas `sujeta` de Mercy y Rolando (298 × 320) a [seatWidth].
  static const seatHeight = seatWidth * 320 / 298;

  /// Cuartos de vuelta de cada asiento (en el sentido de las agujas del reloj). Las piezas `sujeta`
  /// de Mercy y Rolando son los dos antebrazos vistos desde arriba, con las mangas arriba: Mercy,
  /// tres cuartos (las mangas a la izquierda); Rolando, un cuarto (a la derecha). La de Yunior (el
  /// puño), con la manga arriba: sin girar.
  static const seatTurns = [3, 0, 1];

  /// Cuánto se mete la manga fuera de la pantalla: el puño de la manga queda justo en el borde.
  static const sleeveOut = 22.0;

  static Widget seat(int i, Widget child) => switch (i) {
    0 => Positioned(left: -sleeveOut, top: 190, child: child),
    1 => Positioned(left: 176, top: -26 + 8, child: child),
    _ => Positioned(right: -sleeveOut, top: 200, child: child),
  };

  /// El teléfono en la mesa de quien no lo tiene en la mano (por asiento).
  static const loosePhone = [Offset(70, 290), Offset(128, 60), Offset(250, 360)];

  /// Nombres, por asiento.
  static const names = [Offset(0, 368), Offset(222, 52), Offset(250, 172)];

  /// Las barras de "qué te quedas".
  static const keep = Offset(120, 180);

  static const hands = Rect.fromLTWH(70, 0, 220, 0);
  static const handsSink = 8.0;

  /// El vale abierto: a 170 de ancho el QR se lee.
  static const voucher = Rect.fromLTWH(8, 400, 170, 0);
  static const crumpledWidth = 96.0;

  /// Tu teléfono, delante de tus manos.
  static const phone = Rect.fromLTWH(196, 372, 140, 0);
}

/// Una pieza del kit con su sombra (la silueta tintada y desplazada, sin desenfoque: barata),
/// girada [turns] cuartos de vuelta en el sentido de las agujas del reloj.
class KitPiece extends StatelessWidget {
  const KitPiece(this.kit, {super.key, required this.width, this.turns = 0, this.height});

  final String kit;

  /// Alto de la pieza antes de girarla, si se conoce: así ocupa su sitio aunque la imagen aún no
  /// haya cargado (girada, su ancho es este alto).
  final double? height;

  /// Ancho de la pieza antes de girarla.
  final double width;
  final int turns;

  static const shadowOffset = Offset(4, 6);
  static const shadowColor = Color(0x4D000000);

  @override
  Widget build(BuildContext context) {
    Widget img({Color? tint}) => RotatedBox(
      quarterTurns: turns,
      child: SizedBox(
        width: width,
        height: height,
        child: KitObject(kit, width: width, fit: BoxFit.fitWidth, tint: tint),
      ),
    );
    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: shadowOffset,
            child: img(tint: shadowColor),
          ),
          img(),
        ],
      ),
    );
  }
}

/// Tu teléfono como objeto del kit (`telefono-viejo`, 188 × 320) con [child] pintado en su pantalla.
class PhoneWithScreen extends StatelessWidget {
  const PhoneWithScreen({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  static const kit = 'telefono-viejo';
  static const aspect = 188 / 320;

  /// Las 4 esquinas de la pantalla en la pieza (fracciones medidas sobre el PNG).
  static const screen = [0.125, 0.162, 0.838, 0.162, 0.838, 0.75, 0.125, 0.75];

  @override
  Widget build(BuildContext context) {
    final size = Size(width, width / aspect);
    final corners = [for (final c in cornersFrom(screen)!) Offset(c.dx * size.width, c.dy * size.height)];
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          KitPiece(kit, width: width),
          QuadScreen(
            corners: corners,
            radius: 0.03,
            builder: (s) => SizedBox.fromSize(size: s, child: child),
          ),
        ],
      ),
    );
  }
}

/// Marañón en la pantalla de tu teléfono: el saldo en fichas y lo que pasa al escanear.
class _MaranonScreen extends StatelessWidget {
  const _MaranonScreen({required this.balance, required this.status, required this.statusKey});

  final String balance;
  final String status;
  final Key statusKey;

  static const _design = 110.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final k = c.maxWidth / _design;
        return ColoredBox(
          color: const Color(0xFF1B1E21),
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox(
              width: _design,
              height: c.maxHeight / k,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: AppIcon('maranon', size: 26)),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        balance,
                        style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        status,
                        key: statusKey,
                        style: const TextStyle(color: Color(0xFFD5D8DB), fontSize: 11.5, height: 1.25),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
