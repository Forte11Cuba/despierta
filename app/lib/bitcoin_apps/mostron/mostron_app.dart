// Mostrón 1.0 (script.md §2.9, specs/06-the-plaza.md §7): la app P2P del juego. Imita la
// disposición, la paleta y las etiquetas cortas de Mostro (con permiso de su equipo) con código y
// dibujos propios, sin su mascota. Nada naranja: lima, salmón, ámbar y gris sobre #12161F.
// La navegación la lleva el motor ([StoryEngine.mostronPage]) para que el guion pueda abrir el
// chat o la operación desde un aviso.

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../../engine/tuzona_state.dart' show time12;
import '../../phone/app_icons.dart';
import '../../phone/apps/chat.dart' show copyMessage;
import '../../phone/apps/tuzona_details.dart';
import '../../phone/guide_ring.dart';
import '../../phone/ui_strings.dart';
import '../naranjita/address_view.dart' show QrView;
import 'mostron_state.dart';

/// Colores de Mostrón (spec §7.10).
abstract final class MoColors {
  static const bg = Color(0xFF12161F);
  static const card = Color(0xFF1A2030);
  static const bar = Color(0xFF151A24);
  static const lime = Color(0xFF92D64F);
  static const limeSoft = Color(0xFFC6F09A);
  static const ink = Color(0xFF12161F);
  static const salmon = Color(0xFFFF8B8B);
  static const salmonInk = Color(0xFF2A1015);
  static const amber = Color(0xFFF7DE72);
  static const amberDot = Color(0xFFF2D14B);
  static const grey = Color(0xFFA6B0C2);
  static const text = Color(0xFFEEF1F6);
  static const text2 = Color(0xFFD6DCE8);
  static const muted = Color(0xFF8B97AD);
  static const mine = Color(0xFF6E4FA8);
}

const _num = [FontFeature.tabularFigures()];

class MostronApp extends StatelessWidget {
  const MostronApp({super.key, required this.engine});

  final StoryEngine engine;

  @override
  Widget build(BuildContext context) {
    final e = engine;
    final m = e.mostron;
    if (m == null || !m.welcomed) return _Welcome(e: e);
    final page = e.mostronPage;
    final Widget body = switch (page) {
      'order' when e.mostronSpec?.order(e.mostronSel) != null => _OrderDetail(
        e: e,
        o: e.mostronSpec!.order(e.mostronSel)!,
      ),
      'create' => _CreateOrder(key: ValueKey('mo-create-${e.mostronFormOrder?.id}'), e: e),
      'trade' when e.trade(e.mostronSel) != null => _TradeScreen(e: e, t: e.trade(e.mostronSel)!),
      'chat' when e.mostronSel != null => _TradeChat(e: e, id: e.mostronSel!),
      'trades' => _TradesList(e: e),
      'chats' => _ChatsList(e: e),
      'settings' => _Settings(e: e),
      _ => _Book(e: e),
    };
    final tab = switch (page) {
      'trades' || 'trade' => 1,
      'chats' || 'chat' => 2,
      _ => 0,
    };
    return Material(
      color: MoColors.bg,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: MoColors.text, fontSize: 14.5),
        child: Column(
          children: [
            Expanded(child: body),
            _BottomNav(e: e, tab: tab),
          ],
        ),
      ),
    );
  }
}

// --- Piezas comunes ---------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  const _TopBar({required this.e, this.title, this.back = false});

  final StoryEngine e;
  final String? title;
  final bool back;

  @override
  Widget build(BuildContext context) => Container(
    color: MoColors.bar,
    padding: const EdgeInsets.fromLTRB(4, 6, 8, 6),
    child: Row(
      children: [
        if (back)
          IconButton(
            key: const ValueKey('mo-back'),
            tooltip: UiStrings.back,
            icon: const Icon(Icons.arrow_back_rounded, color: MoColors.text),
            onPressed: () => e.goBack(),
          )
        else
          const Padding(padding: EdgeInsets.fromLTRB(12, 0, 10, 0), child: AppIcon('mostron', size: 28)),
        Expanded(
          child: Text(
            title ?? UiStrings.appNames['mostron']!,
            style: const TextStyle(color: MoColors.text, fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          key: const ValueKey('mo-settings'),
          tooltip: UiStrings.settings,
          icon: const Icon(Icons.settings_rounded, color: MoColors.muted),
          onPressed: () => e.mostronGo('settings', null),
        ),
      ],
    ),
  );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.e, required this.tab});

  final StoryEngine e;
  final int tab;

  @override
  Widget build(BuildContext context) {
    Widget item(int i, IconData icon, String label, String key, VoidCallback onTap) => Expanded(
      child: InkWell(
        key: ValueKey(key),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: tab == i ? MoColors.lime : MoColors.muted),
              Text(label, style: TextStyle(fontSize: 11.5, color: tab == i ? MoColors.lime : MoColors.muted)),
            ],
          ),
        ),
      ),
    );
    final action = e.mostron?.trades.values.any(_needsAction) ?? false;
    return Container(
      color: MoColors.bar,
      child: Row(
        children: [
          item(0, Icons.menu_book_rounded, UiStrings.moBook, 'mo-tab-book', () => e.mostronGo('book', null)),
          item(
            1,
            action ? Icons.notifications_active_rounded : Icons.bolt_rounded,
            UiStrings.moTrades,
            'mo-tab-trades',
            () => e.mostronGo('trades', null),
          ),
          item(2, Icons.chat_bubble_rounded, UiStrings.moChat, 'mo-tab-chats', () => e.mostronGo('chats', null)),
        ],
      ),
    );
  }
}

/// Chip de estado: punto de 6 px y etiqueta en mayúsculas (spec §7.5).
class _Chip extends StatelessWidget {
  const _Chip(this.label, this.color, {super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4),
        ),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap, this.border, super.key});

  final Widget child;
  final VoidCallback? onTap;
  final Color? border;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: MoColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border ?? const Color(0x14FFFFFF)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          // Material pone el estilo de texto del tema (claro): aquí, el de Mostrón.
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: MoColors.text, fontSize: 14.5),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// Botón principal (lima) o secundario (contorno).
class _Btn extends StatelessWidget {
  const _Btn(
    this.label, {
    required this.onPressed,
    this.primary = true,
    this.danger = false,
    this.guide = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final bool danger;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    final b = primary
        ? FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MoColors.lime,
              foregroundColor: MoColors.ink,
              disabledBackgroundColor: MoColors.lime.withValues(alpha: 0.35),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            onPressed: onPressed,
            child: Text(label, textAlign: TextAlign.center),
          )
        : OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: danger ? MoColors.salmon : MoColors.text2,
              side: BorderSide(color: danger ? MoColors.salmon : const Color(0x33FFFFFF)),
              minimumSize: const Size.fromHeight(42),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: onPressed,
            child: Text(label, textAlign: TextAlign.center),
          );
    return GuideRing(active: guide, shape: BoxShape.rectangle, radius: 18, padding: const EdgeInsets.all(2), child: b);
  }
}

/// Avatar de la otra parte: un círculo de color con un animal geométrico que pinta el motor
/// (spec §3). El color sale del alias.
class _Avatar extends StatelessWidget {
  const _Avatar(this.alias, {this.size = 36});

  final String alias;
  final double size;

  static const _colors = [
    Color(0xFF2E7D7A),
    Color(0xFF7A3B5C),
    Color(0xFF4A5BA8),
    Color(0xFF8A6A2E),
    Color(0xFF3F7D3A),
  ];

  @override
  Widget build(BuildContext context) {
    final c = _colors[alias.runes.fold(0, (a, r) => a + r) % _colors.length];
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _AnimalPainter(c, alias.runes.fold(0, (a, r) => a * 31 + r) % 3)),
    );
  }
}

/// Tres animales de pocas formas (pájaro, pez, lagarto), en blanco sobre el círculo.
class _AnimalPainter extends CustomPainter {
  _AnimalPainter(this.color, this.kind);

  final Color color;
  final int kind;

  @override
  void paint(Canvas canvas, Size s) {
    final r = s.width / 2;
    canvas.drawCircle(Offset(r, r), r, Paint()..color = color);
    final p = Paint()..color = const Color(0xF2FFFFFF);
    final w = s.width;
    switch (kind) {
      case 0: // Pájaro: cuerpo, cabeza, pico y cola.
        canvas.drawOval(Rect.fromLTWH(w * .28, w * .42, w * .42, w * .26), p);
        canvas.drawCircle(Offset(w * .66, w * .40), w * .11, p);
        canvas.drawPath(
          Path()
            ..moveTo(w * .76, w * .38)
            ..lineTo(w * .86, w * .42)
            ..lineTo(w * .76, w * .45)
            ..close(),
          p,
        );
        canvas.drawPath(
          Path()
            ..moveTo(w * .30, w * .52)
            ..lineTo(w * .16, w * .44)
            ..lineTo(w * .20, w * .60)
            ..close(),
          p,
        );
      case 1: // Pez: cuerpo y cola.
        canvas.drawOval(Rect.fromLTWH(w * .26, w * .36, w * .44, w * .28), p);
        canvas.drawPath(
          Path()
            ..moveTo(w * .28, w * .50)
            ..lineTo(w * .14, w * .38)
            ..lineTo(w * .14, w * .62)
            ..close(),
          p,
        );
        canvas.drawCircle(Offset(w * .60, w * .46), w * .03, Paint()..color = color);
      default: // Lagarto: cuerpo largo, cabeza y patas.
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * .22, w * .45, w * .5, w * .12), Radius.circular(w * .06)),
          p,
        );
        canvas.drawCircle(Offset(w * .74, w * .51), w * .08, p);
        for (final x in [.32, .58]) {
          canvas.drawRect(Rect.fromLTWH(w * x, w * .36, w * .05, w * .28), p);
        }
    }
  }

  @override
  bool shouldRepaint(_AnimalPainter old) => old.color != color || old.kind != kind;
}

String _monthYear(StoryEngine e, int monthsAgo) {
  final m = e.month ?? '2026-03';
  final p = m.split('-');
  final total = (int.tryParse(p.first) ?? 2026) * 12 + (int.tryParse(p.length > 1 ? p[1] : '3') ?? 3) - 1 - monthsAgo;
  return '${UiStrings.moMonths[total % 12]} ${total ~/ 12}';
}

String _reputation(StoryEngine e, MostronOrder o) {
  if (o.isNew) return '${UiStrings.moNew} · ${UiStrings.moNoReviews}';
  return [
    UiStrings.moStars(o.rating ?? 0),
    if (o.reviews != null) UiStrings.moReviews(o.reviews!),
    if (o.sinceMonths != null) UiStrings.moSince(_monthYear(e, o.sinceMonths!)),
  ].join(' · ');
}

/// La operación le pide algo al jugador (chip TE TOCA).
bool _needsAction(MostronTrade t) => _verb(t) != null;

String? _verb(MostronTrade t) => switch (t.status) {
  TradeStatus.waitingBuyerInvoice when t.buy => UiStrings.moVerbInvoice,
  TradeStatus.waitingPayment when !t.buy => UiStrings.moVerbLock,
  TradeStatus.active when t.buy => UiStrings.moVerbPay,
  TradeStatus.fiatSent when !t.buy => UiStrings.moVerbRelease,
  TradeStatus.success when t.buy && t.stars == null => UiStrings.moVerbRate,
  _ => null,
};

(String, Color) _chip(MostronTrade t) {
  if (t.status == TradeStatus.dispute) return (UiStrings.moChipDispute, MoColors.salmon);
  if (t.closed) return (UiStrings.moChipClosed, MoColors.grey);
  if (_needsAction(t)) return (UiStrings.moChipYourTurn, MoColors.lime);
  if (t.status == TradeStatus.active) return (UiStrings.moChipActive, MoColors.limeSoft);
  return (UiStrings.moChipWaiting, MoColors.amberDot);
}

// --- Primera vez ---------------------------------------------------------------------------

class _Welcome extends StatelessWidget {
  const _Welcome({required this.e});

  final StoryEngine e;

  @override
  Widget build(BuildContext context) {
    final spec = e.mostronSpec;
    return Material(
      color: MoColors.bg,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
        children: [
          const Center(child: AppIcon('mostron', size: 88)),
          const SizedBox(height: 14),
          Text(
            UiStrings.appNames['mostron']!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: MoColors.text, fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const Text(
            UiStrings.moTagline,
            textAlign: TextAlign.center,
            style: TextStyle(color: MoColors.limeSoft, fontSize: 15),
          ),
          const SizedBox(height: 22),
          for (final w in spec?.welcome ?? const <GText>[])
            _Card(
              child: Text(e.text(w), style: const TextStyle(color: MoColors.text2, fontSize: 15, height: 1.4)),
            ),
          const SizedBox(height: 12),
          _Btn(
            UiStrings.moStart,
            key: const ValueKey('mo-start'),
            guide: e.awaitedApp == 'mostron',
            onPressed: e.mostronStart,
          ),
        ],
      ),
    );
  }
}

// --- Libro ---------------------------------------------------------------------------------

class _Book extends StatefulWidget {
  const _Book({required this.e});

  final StoryEngine e;

  @override
  State<_Book> createState() => _BookState();
}

class _BookState extends State<_Book> {
  /// Pestaña Comprar BTC (las órdenes de venta) o Vender BTC (las de compra).
  bool buyTab = true;

  @override
  Widget build(BuildContext context) {
    final e = widget.e;
    final all = e.mostronSpec?.orders ?? const <MostronOrder>[];
    final shown = [
      // Una orden tomada (por el jugador) ya no está en el libro, como en Mostro.
      for (final o in all)
        if ((o.side == 'sell') == buyTab && e.trade(o.id) == null) o,
    ];
    Widget seg(String label, bool buy) => Expanded(
      child: GestureDetector(
        key: ValueKey('mo-seg-${buy ? 'buy' : 'sell'}'),
        onTap: () => setState(() => buyTab = buy),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: buyTab == buy ? (buy ? const Color(0xFF2B3A22) : const Color(0xFF4C3D44)) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: buyTab == buy ? (buy ? MoColors.lime : MoColors.salmon) : MoColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
    return Stack(
      children: [
        Column(
          children: [
            _TopBar(e: e),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: MoColors.card, borderRadius: BorderRadius.circular(18)),
                child: Row(children: [seg(UiStrings.moBuySats, true), seg(UiStrings.moSellSats, false)]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(UiStrings.moOrdersCount(shown.length), style: const TextStyle(color: MoColors.muted)),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 80),
                children: [for (var i = 0; i < shown.length; i++) _OrderCard(e: e, o: shown[i], minutes: 5 + 9 * i)],
              ),
            ),
          ],
        ),
        Positioned(
          right: 18,
          bottom: 14,
          child: GuideRing(
            active: e.awaits(AwaitKind.createOrder),
            padding: const EdgeInsets.all(3),
            child: FloatingActionButton(
              key: const ValueKey('mo-fab'),
              tooltip: UiStrings.moCreateOrder,
              backgroundColor: MoColors.lime,
              foregroundColor: MoColors.ink,
              shape: const CircleBorder(),
              onPressed: () => e.mostronGo('create', null),
              child: const Icon(Icons.add_rounded, size: 30),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.e, required this.o, required this.minutes});

  final StoryEngine e;
  final MostronOrder o;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final cup = e.cupOf(o.id).map(UiStrings.groupThousands).join(' – ');
    final p = o.premium;
    final guide = e.awaits(AwaitKind.openOrder) && e.pendingAwait!.value == o.id;
    return GuideRing(
      active: false,
      child: _Card(
        key: ValueKey('mo-order-${o.id}'),
        border: guide ? const Color(0x5592D64F) : null,
        onTap: () => e.mostronOpenOrder(o.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _Chip('CUP', MoColors.limeSoft),
                const Spacer(),
                Text(UiStrings.moAgo(minutes), style: const TextStyle(color: MoColors.muted, fontSize: 12.5)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    cup,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, fontFeatures: _num),
                  ),
                ),
                if (p != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        UiStrings.moPct(p),
                        style: TextStyle(
                          color: p > 0 ? MoColors.amber : MoColors.lime,
                          fontWeight: FontWeight.w700,
                          fontFeatures: _num,
                        ),
                      ),
                      const Text(UiStrings.moPremium, style: TextStyle(color: MoColors.muted, fontSize: 11.5)),
                    ],
                  ),
              ],
            ),
            Text(
              o.fixedSats != null ? UiStrings.moFixed(o.fixedSats!) : UiStrings.moMarketPrice,
              style: const TextStyle(color: MoColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.credit_card_rounded, size: 16, color: MoColors.muted),
                const SizedBox(width: 6),
                Text(o.method, style: const TextStyle(color: MoColors.text2)),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: const Color(0x0DFFFFFF), borderRadius: BorderRadius.circular(10)),
              child: _Stars(
                _reputation(e, o),
                key: ValueKey('mo-rep-${o.id}'),
                color: o.isNew ? MoColors.grey : MoColors.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Tomar orden ------------------------------------------------------------------------------

class _Row2 extends StatelessWidget {
  const _Row2(this.label, this.value, {this.valueKey});

  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: MoColors.muted)),
        ),
        Flexible(
          child: Text(
            value,
            key: valueKey,
            textAlign: TextAlign.right,
            style: const TextStyle(color: MoColors.text, fontWeight: FontWeight.w600, fontFeatures: _num),
          ),
        ),
      ],
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.icon = Icons.lock_rounded, this.color = MoColors.limeSoft});

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: color, fontSize: 13.5, height: 1.35)),
        ),
      ],
    ),
  );
}

/// Barra de acciones de abajo: un solo botón principal y los secundarios (spec §7.9, pantalla 6).
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('mo-action-bar'),
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
    color: MoColors.bar,
    child: Column(mainAxisSize: MainAxisSize.min, children: children),
  );
}

class _OrderDetail extends StatelessWidget {
  const _OrderDetail({required this.e, required this.o});

  final StoryEngine e;
  final MostronOrder o;

  @override
  Widget build(BuildContext context) {
    final buy = o.side == 'sell';
    return Column(
      children: [
        _TopBar(e: e, title: buy ? UiStrings.moBuySats : UiStrings.moSellSats, back: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            children: [
              Align(alignment: Alignment.centerLeft, child: _Chip(UiStrings.moYouBuy, MoColors.lime)),
              const SizedBox(height: 10),
              _Card(
                child: Column(
                  children: [
                    _Row2(UiStrings.moYouPay, e.cupText(o.id), valueKey: ValueKey('mo-detail-cup-${o.id}')),
                    _Row2(UiStrings.moYouGet, UiStrings.sats(o.fixedSats ?? o.max ?? 0)),
                    _Row2(UiStrings.moPayWith, o.method),
                  ],
                ),
              ),
              _Card(
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: MoColors.amber, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(UiStrings.moSeller, style: TextStyle(color: MoColors.muted)),
                          _Stars(_reputation(e, o), color: MoColors.text, size: 14.5),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const _Note(UiStrings.moTakeNote),
            ],
          ),
        ),
        _ActionBar(
          children: [
            _Btn(
              UiStrings.moTake,
              key: const ValueKey('mo-take'),
              guide: e.awaits(AwaitKind.takeOrder),
              onPressed: () => e.mostronTakeOrder(o.id),
            ),
          ],
        ),
      ],
    );
  }
}

// --- Crear orden ---------------------------------------------------------------------------------

class _CreateOrder extends StatefulWidget {
  const _CreateOrder({super.key, required this.e});

  final StoryEngine e;

  @override
  State<_CreateOrder> createState() => _CreateOrderState();
}

class _CreateOrderState extends State<_CreateOrder> {
  late final MostronOrder? target = widget.e.mostronFormOrder;
  late String side = target?.prefill != null ? target!.side : 'buy';
  late final _ctl = TextEditingController(
    text: target?.prefill != null && target?.fixedSats != null ? UiStrings.groupThousands(target!.fixedSats!) : '',
  );

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  int get sats => int.tryParse(_ctl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  @override
  Widget build(BuildContext context) {
    final e = widget.e;
    final t = target;
    final suggest = t?.fixedSats;
    final showSuggest = suggest != null && _ctl.text.isNotEmpty && sats != suggest;
    // Con la orden del guion (`create_order`), solo vale esa. Sin ella, el formulario funciona igual
    // y Publicar responde con un pensamiento (no se publica nada que la historia no conozca).
    final ready = t != null ? side == t.side && sats == t.fixedSats : sats > 0;
    Widget sideBtn(String s, String label, Color color) => Expanded(
      child: GestureDetector(
        key: ValueKey('mo-side-$s'),
        onTap: () => setState(() => side = s),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: side == s ? color.withValues(alpha: 0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(color: side == s ? color : MoColors.muted, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
    return Column(
      children: [
        _TopBar(e: e, title: UiStrings.moCreateOrder, back: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: MoColors.card, borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    sideBtn('buy', UiStrings.moBuy, MoColors.lime),
                    sideBtn('sell', UiStrings.moSell, MoColors.salmon),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(UiStrings.moFixedSats, style: const TextStyle(color: MoColors.muted)),
              const SizedBox(height: 6),
              TextField(
                key: const ValueKey('mo-sats'),
                controller: _ctl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: MoColors.text, fontSize: 22, fontFeatures: _num),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: MoColors.card,
                  suffixText: 'sats',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              if (showSuggest)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    key: const ValueKey('mo-sats-suggest'),
                    onPressed: () => setState(() => _ctl.text = UiStrings.groupThousands(suggest)),
                    child: Text(UiStrings.groupThousands(suggest), style: const TextStyle(color: MoColors.lime)),
                  ),
                ),
              const SizedBox(height: 10),
              if (ready && t != null)
                Text(
                  UiStrings.moYouReceive(e.cupText(t.id)),
                  key: const ValueKey('mo-create-cup'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFeatures: _num),
                ),
              const SizedBox(height: 14),
              Text(UiStrings.moMethod, style: const TextStyle(color: MoColors.muted)),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  avatar: const Icon(Icons.check_rounded, color: MoColors.ink, size: 18),
                  label: Text(t?.method ?? 'TuZona'),
                  backgroundColor: MoColors.limeSoft,
                  labelStyle: const TextStyle(color: MoColors.ink, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        _ActionBar(
          children: [
            _Btn(
              UiStrings.moPublish,
              key: const ValueKey('mo-publish'),
              guide: ready && t != null,
              onPressed: !ready
                  ? null
                  : t != null
                  ? () => e.mostronCreateOrder(side, sats)
                  : () {
                      ScaffoldMessenger.maybeOf(context)
                        ?..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(content: Text(UiStrings.moPublishNotNow), duration: Duration(seconds: 2)),
                        );
                      e.mostronPublishOutside();
                    },
            ),
          ],
        ),
      ],
    );
  }
}

// --- La operación ---------------------------------------------------------------------------------

class _TradeScreen extends StatelessWidget {
  const _TradeScreen({required this.e, required this.t});

  final StoryEngine e;
  final MostronTrade t;

  MostronOrder get o => e.mostronSpec!.order(t.order)!;

  @override
  Widget build(BuildContext context) {
    final alias = o.counterpartAlias ?? '';
    final cup = e.cupText(t.order);
    final (chip, color) = _chip(t);
    final children = <Widget>[];
    final actions = <Widget>[];
    String? title;
    void chatCard() => children.add(
      _Card(
        key: const ValueKey('mo-open-chat'),
        border: const Color(0x5592D64F),
        onTap: () => e.mostronGo('chat', t.order),
        child: Row(
          children: [
            _Avatar(alias),
            const SizedBox(width: 10),
            Expanded(
              child: Text(alias, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.chat_bubble_rounded, color: MoColors.lime),
          ],
        ),
      ),
    );
    void lockedSecondaries() {
      if (!e.mostronLockedButtons) return;
      actions.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(
                child: _Btn(
                  UiStrings.moCancel,
                  key: const ValueKey('mo-cancel'),
                  primary: false,
                  danger: true,
                  onPressed: () => _confirm(
                    context,
                    UiStrings.moCancelTitle,
                    UiStrings.moCancelLockedBody,
                    UiStrings.moCancelYes,
                    () => e.mostronCancel(t.order),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Btn(
                  UiStrings.moOpenDispute,
                  key: const ValueKey('mo-dispute'),
                  primary: false,
                  onPressed: () => _confirm(
                    context,
                    UiStrings.moDisputeTitle,
                    UiStrings.moDisputeBody,
                    UiStrings.moYes,
                    () => e.mostronDispute(t.order),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final sats = o.fixedSats ?? 0;
    if (t.buy) {
      switch (t.status) {
        case TradeStatus.waitingBuyerInvoice:
          return _ReceiveInvoice(key: ValueKey('mo-recv-${t.order}'), e: e, t: t);
        case TradeStatus.waitingPayment:
          title = UiStrings.moWaitSellerLock;
          children.add(
            const _Note(UiStrings.moNoChatYet, icon: Icons.chat_bubble_outline_rounded, color: MoColors.grey),
          );
        case TradeStatus.active:
          title = UiStrings.moSendFiat(cup);
          children.add(const _Note(UiStrings.moLockedBuy));
          chatCard();
          actions.add(
            _Btn(
              UiStrings.moFiatSent,
              key: const ValueKey('mo-fiat-sent'),
              guide: e.awaits(AwaitKind.fiatSent),
              onPressed: () => e.mostronFiatSent(t.order),
            ),
          );
          lockedSecondaries();
        case TradeStatus.fiatSent:
          title = UiStrings.moWaitRelease;
          chatCard();
        case TradeStatus.success:
          title = UiStrings.moCompleted;
          // Calificar sale cuando el guion lo pide (o después, si quedó sin hacer: TE TOCA).
          if (o.rate && (t.stars != null || !e.mostronRateLater)) {
            children.add(_Rate(key: ValueKey('mo-rate-${t.order}'), e: e, t: t, alias: alias));
          }
          chatCard();
      }
    } else {
      switch (t.status) {
        case TradeStatus.pending:
          title = UiStrings.moWaitTaker;
          children.add(
            _Card(
              child: Column(
                children: [
                  _Row2(UiStrings.moYouGive, UiStrings.sats(sats)),
                  _Row2(UiStrings.moYouGet, cup),
                  _Row2(UiStrings.moPaidWith, o.method),
                ],
              ),
            ),
          );
        case TradeStatus.waitingPayment:
          return _LockScreen(e: e, t: t, o: o);
        case TradeStatus.active:
          title = UiStrings.moWaitBuyerFiat(cup);
          children
            ..add(const _Note(UiStrings.moPassData, icon: Icons.info_outline_rounded, color: MoColors.amber))
            ..add(const _Note(UiStrings.moLockedSell));
          chatCard();
          lockedSecondaries();
        case TradeStatus.fiatSent:
          title = UiStrings.moConfirmFiat(cup);
          children.add(const _Note(UiStrings.moCheckBank, icon: Icons.warning_amber_rounded, color: MoColors.amber));
          chatCard();
          actions.add(
            _Btn(
              UiStrings.moRelease,
              key: const ValueKey('mo-release'),
              guide: e.awaits(AwaitKind.release) || e.awaits(AwaitKind.releaseAttempt),
              onPressed: () => _releaseSheet(context),
            ),
          );
          lockedSecondaries();
        case TradeStatus.dispute:
          title = UiStrings.moInDispute;
          chatCard();
        case TradeStatus.canceledByAdmin:
          title = UiStrings.moCanceledAdmin;
          children.add(const _Note(UiStrings.moSatsStay));
        case TradeStatus.success:
          title = UiStrings.moCompleted;
          chatCard();
      }
    }
    final steps = t.buy ? UiStrings.moStepsBuy : UiStrings.moStepsSell;
    final done = _stepsDone(t);
    return Column(
      children: [
        _TopBar(e: e, title: UiStrings.moYourTrade, back: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            children: [
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${t.buy ? UiStrings.moYouBuy : UiStrings.moYouSell} · $cup · ${UiStrings.sats(sats)}',
                            style: const TextStyle(color: MoColors.muted, fontSize: 12.5, fontFeatures: _num),
                          ),
                        ),
                        _Chip(chip, color, key: ValueKey('mo-chip-$chip')),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title ?? '',
                      key: const ValueKey('mo-trade-title'),
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, fontFeatures: _num),
                    ),
                    if (t.status == TradeStatus.canceledByAdmin)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(UiStrings.moDisputeWon, style: TextStyle(color: MoColors.lime)),
                      ),
                  ],
                ),
              ),
              ...children,
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      UiStrings.moYourTrade.toUpperCase(),
                      style: const TextStyle(color: MoColors.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    for (var i = 0; i < steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Icon(
                              i < done
                                  ? Icons.check_rounded
                                  : (i == done ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                              size: 18,
                              color: i <= done ? MoColors.lime : MoColors.muted,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              steps[i],
                              style: TextStyle(color: i <= done ? MoColors.text : MoColors.muted, fontSize: 13.5),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (actions.isNotEmpty) _ActionBar(children: actions),
      ],
    );
  }

  /// Pasos de la línea de tiempo ya hechos.
  int _stepsDone(MostronTrade t) => switch (t.status) {
    TradeStatus.pending => 0,
    TradeStatus.waitingBuyerInvoice || TradeStatus.waitingPayment => 1,
    TradeStatus.active => 2,
    TradeStatus.fiatSent || TradeStatus.dispute => 3,
    TradeStatus.success => t.buy ? (t.stars == null ? 5 : 6) : 4,
    _ => 1,
  };

  Future<void> _releaseSheet(BuildContext context) async {
    final yes = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: MoColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              UiStrings.moReleaseTitle,
              style: TextStyle(color: MoColors.text, fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(UiStrings.moReleaseBody, style: TextStyle(color: MoColors.text2, fontSize: 15, height: 1.35)),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _Btn(
                    UiStrings.moBackBtn,
                    key: const ValueKey('mo-release-back'),
                    primary: false,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Btn(
                    UiStrings.moReleaseYes,
                    key: const ValueKey('mo-release-yes'),
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (yes == null) return;
    e.mostronRelease(t.order, confirm: yes);
  }
}

/// La hoja "Sobre este nombre" (spec §7.11): al tocar el alias o el avatar.
Future<void> _aliasSheet(BuildContext context, String alias, num? rating) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: MoColors.card,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (context) => Padding(
    key: const ValueKey('mo-alias-sheet'),
    padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          UiStrings.moAliasTitle,
          style: TextStyle(color: MoColors.text, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        _Avatar(alias, size: 56),
        const SizedBox(height: 8),
        Text(
          alias,
          style: const TextStyle(color: MoColors.text, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        if (rating != null) _Stars(UiStrings.moStars(rating), color: MoColors.amber, size: 15, center: true),
        const SizedBox(height: 12),
        const Text(UiStrings.moAliasBody, style: TextStyle(color: MoColors.text2, fontSize: 14.5, height: 1.4)),
        const SizedBox(height: 16),
        _Btn(
          UiStrings.close,
          key: const ValueKey('mo-alias-close'),
          primary: false,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  ),
);

Future<void> _confirm(BuildContext context, String title, String body, String yes, VoidCallback onYes) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: MoColors.card,
      title: Text(title, style: const TextStyle(color: MoColors.text)),
      content: Text(body, style: const TextStyle(color: MoColors.text2)),
      actions: [
        TextButton(
          key: const ValueKey('mo-confirm-no'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(UiStrings.moBackBtn, style: TextStyle(color: MoColors.text2)),
        ),
        TextButton(
          key: const ValueKey('mo-confirm-yes'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(yes, style: const TextStyle(color: MoColors.salmon)),
        ),
      ],
    ),
  );
  if (ok == true) onYes();
}

/// Recibir tus sats: pegar la factura de Naranjita y enviarla (spec §7.9, pantalla 3).
class _ReceiveInvoice extends StatefulWidget {
  const _ReceiveInvoice({super.key, required this.e, required this.t});

  final StoryEngine e;
  final MostronTrade t;

  @override
  State<_ReceiveInvoice> createState() => _ReceiveInvoiceState();
}

class _ReceiveInvoiceState extends State<_ReceiveInvoice> {
  String? pasted;

  @override
  Widget build(BuildContext context) {
    final e = widget.e, id = widget.t.order;
    final sats = e.mostronReceive(id);
    final fee = e.mostronFee(e.mostronSpec?.order(id)?.fixedSats ?? 0);
    final ok = e.mostronInvoiceOk(id, pasted);
    return Column(
      children: [
        _TopBar(e: e, title: UiStrings.moReceiveTitle, back: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            children: [
              Text(
                UiStrings.moReceive(sats, fee),
                style: const TextStyle(fontSize: 16, height: 1.4, fontFeatures: _num),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MoColors.lime.withValues(alpha: 0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      pasted ?? UiStrings.moPasteHere,
                      key: const ValueKey('mo-invoice-box'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: pasted == null ? MoColors.limeSoft : MoColors.text2, fontSize: 13.5),
                    ),
                    const SizedBox(height: 8),
                    _Btn(
                      UiStrings.moPaste,
                      key: const ValueKey('mo-paste'),
                      primary: false,
                      guide: e.awaits(AwaitKind.submitInvoice) && !ok,
                      onPressed: () => setState(() => pasted = e.mostronPaste),
                    ),
                  ],
                ),
              ),
              if (ok)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(UiStrings.moInvoiceOk(sats), style: const TextStyle(color: MoColors.lime)),
                ),
            ],
          ),
        ),
        _ActionBar(
          children: [
            _Btn(
              UiStrings.moSendInvoice,
              key: const ValueKey('mo-send-invoice'),
              guide: ok,
              onPressed: ok ? () => e.mostronSubmitInvoice(id, pasted!) : null,
            ),
          ],
        ),
      ],
    );
  }
}

/// Bloquear tus sats (spec §7.9, pantalla 5): la factura retenida, solo alias y ★ de quien toma.
class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.e, required this.t, required this.o});

  final StoryEngine e;
  final MostronTrade t;
  final MostronOrder o;

  @override
  Widget build(BuildContext context) {
    final sats = o.fixedSats ?? 0;
    final fee = e.mostronFee(sats);
    final lockNote = e.mostronSpec?.lockNote;
    return Column(
      children: [
        _TopBar(e: e, title: UiStrings.moLockTitle, back: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            children: [
              const Text(UiStrings.moToPay, style: TextStyle(color: MoColors.muted)),
              Text(
                UiStrings.sats(sats + fee),
                key: ValueKey('mo-lock-${sats + fee}'),
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, fontFeatures: _num),
              ),
              Text(UiStrings.moFeeIncluded(fee), style: const TextStyle(color: MoColors.muted)),
              const SizedBox(height: 10),
              if (t.holdCode != null)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: QrView(t.holdCode!, size: 150),
                  ),
                ),
              const SizedBox(height: 10),
              if (lockNote != null) _Note(e.text(lockNote), icon: Icons.schedule_rounded, color: MoColors.amber),
              const _Note(UiStrings.moLockNote),
              _Card(
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(UiStrings.moBuyer, style: TextStyle(color: MoColors.muted)),
                        ),
                        InkWell(
                          key: const ValueKey('mo-taker-alias'),
                          onTap: () => _aliasSheet(context, o.takerAlias ?? '', o.takerRating),
                          child: Row(
                            children: [
                              _Avatar(o.takerAlias ?? '', size: 24),
                              const SizedBox(width: 6),
                              Text(
                                '${o.takerAlias ?? ''} · ',
                                key: const ValueKey('mo-taker'),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              _Stars(
                                UiStrings.moStars(o.takerRating ?? 0),
                                color: MoColors.amber,
                                size: 14.5,
                                center: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    _Row2(UiStrings.moYouGet, '${e.cupText(o.id)} · ${o.method}'),
                  ],
                ),
              ),
            ],
          ),
        ),
        _ActionBar(
          children: [
            _Btn(
              UiStrings.moOpenWallet,
              key: const ValueKey('mo-open-wallet'),
              guide: e.awaits(AwaitKind.lock),
              onPressed: () => e.mostronOpenWallet(t.order),
            ),
            TextButton(
              key: const ValueKey('mo-cancel-trade'),
              onPressed: () => _confirm(
                context,
                UiStrings.moCancelTitle,
                UiStrings.moCancelBody,
                UiStrings.moCancelYes,
                () => e.mostronCancel(t.order),
              ),
              child: const Text(UiStrings.moCancelTrade, style: TextStyle(color: MoColors.salmon)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Calificar (spec §7.9, pantalla 9).
class _Rate extends StatefulWidget {
  const _Rate({super.key, required this.e, required this.t, required this.alias});

  final StoryEngine e;
  final MostronTrade t;
  final String alias;

  @override
  State<_Rate> createState() => _RateState();
}

class _RateState extends State<_Rate> {
  int stars = 0;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (t.stars != null) {
      return _Card(child: _Stars(UiStrings.moRated(widget.alias, t.stars!), color: MoColors.amber, size: 14.5));
    }
    return _Card(
      border: const Color(0x5592D64F),
      child: Column(
        children: [
          Text(
            UiStrings.moRateTitle(widget.alias),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            UiStrings.moRateWhy,
            textAlign: TextAlign.center,
            style: TextStyle(color: MoColors.text2, fontSize: 13.5, height: 1.35),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                GuideRing(
                  // La app pide la calificación: las estrellas laten hasta elegir.
                  active: stars == 0 && widget.e.awaits(AwaitKind.rate),
                  padding: const EdgeInsets.all(1),
                  child: IconButton(
                    key: ValueKey('mo-star-$i'),
                    icon: Icon(
                      i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: MoColors.amber,
                      size: 32,
                    ),
                    onPressed: () => setState(() => stars = i),
                  ),
                ),
            ],
          ),
          _Btn(
            UiStrings.moSendRating,
            key: const ValueKey('mo-rate'),
            guide: stars > 0 && widget.e.awaits(AwaitKind.rate),
            onPressed: stars == 0 ? null : () => widget.e.mostronRate(t.order, stars),
          ),
        ],
      ),
    );
  }
}

// --- Chat de la operación ------------------------------------------------------------------------

class _TradeChat extends StatelessWidget {
  const _TradeChat({required this.e, required this.id});

  final StoryEngine e;
  final String id;

  @override
  Widget build(BuildContext context) {
    final o = e.mostronSpec?.order(id);
    final t = e.trade(id);
    final alias = o?.counterpartAlias ?? '';
    final sats = o?.fixedSats ?? 0;
    final open = t != null && (TradeStatus.locked.contains(t.status) || t.closed);
    final msgs = e.tradeMessages(id);
    return Column(
      children: [
        Container(
          color: MoColors.bar,
          padding: const EdgeInsets.fromLTRB(4, 6, 10, 8),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('mo-back'),
                tooltip: UiStrings.back,
                icon: const Icon(Icons.arrow_back_rounded, color: MoColors.text),
                onPressed: () => e.goBack(),
              ),
              Expanded(
                child: InkWell(
                  key: const ValueKey('mo-chat-alias'),
                  onTap: () => _aliasSheet(context, alias, o?.mine == true ? o?.takerRating : o?.rating),
                  child: Row(
                    children: [
                      _Avatar(alias),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(alias, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            Text(
                              t == null ? '' : (t.buy ? UiStrings.moBuyingCtx(sats) : UiStrings.moSellingCtx(sats)),
                              style: const TextStyle(color: MoColors.muted, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (t != null)
                GuideRing(
                  // La historia espera algo en la pantalla de la operación (calificar, pagar…).
                  active: e.mostronTradeAction,
                  shape: BoxShape.rectangle,
                  radius: 10,
                  padding: const EdgeInsets.all(2),
                  child: TextButton(
                    key: const ValueKey('mo-view-trade'),
                    onPressed: () => e.mostronGo('trade', id),
                    child: const Text(UiStrings.moViewTrade, style: TextStyle(color: MoColors.lime)),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: !open
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      UiStrings.moNoChatYet,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: MoColors.muted),
                    ),
                  ),
                )
              : ListView(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  children: [
                    for (final m in msgs.reversed)
                      _MoBubble(
                        key: ValueKey('mo-msg-${m.serial}'),
                        mine: m.speaker == 'player',
                        text: m.text,
                        child: m.receipt == null
                            ? null
                            : SizedBox(
                                width: 230,
                                child: TzTransferDetails(
                                  key: const ValueKey('mo-receipt'),
                                  compact: true,
                                  amount: m.receiptCup ?? 0,
                                  date: e.tzDate('hoy'),
                                  time: time12(m.receiptAt ?? '0:00'),
                                  op: m.receipt!.op,
                                  toCard: m.receipt!.card,
                                  bank: m.receipt!.bank,
                                  fromName: m.receipt!.fromName,
                                  fromCard: m.receipt!.fromCard,
                                ),
                              ),
                      ),
                    const Padding(
                      key: ValueKey('mo-alias-line'),
                      padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(
                        UiStrings.moAliasLine,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: MoColors.muted, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
        ),
        Container(
          color: MoColors.bar,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              const Icon(Icons.attach_file_rounded, color: MoColors.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: MoColors.card, borderRadius: BorderRadius.circular(20)),
                  child: const Text(UiStrings.moWriteHint, style: TextStyle(color: MoColors.muted)),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.send_rounded, color: MoColors.lime),
            ],
          ),
        ),
      ],
    );
  }
}

class _MoBubble extends StatelessWidget {
  const _MoBubble({super.key, required this.mine, required this.text, this.child});

  final bool mine;
  final String text;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: GestureDetector(
      onLongPress: () => copyMessage(context, text),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 270),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
        decoration: BoxDecoration(
          color: mine ? MoColors.mine : const Color(0xFF24485A),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (child != null) ...[child!, const SizedBox(height: 6)],
            Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.3)),
          ],
        ),
      ),
    ),
  );
}

// --- Listas -------------------------------------------------------------------------------------------

class _TradesList extends StatelessWidget {
  const _TradesList({required this.e});

  final StoryEngine e;

  @override
  Widget build(BuildContext context) {
    final all = e.mostron?.ordered ?? const <MostronTrade>[];
    final groups = [
      (UiStrings.moNeedAction, all.where(_needsAction).toList()),
      (UiStrings.moInProgress, all.where((t) => !_needsAction(t) && !t.closed).toList()),
      (UiStrings.moClosed, all.where((t) => !_needsAction(t) && t.closed).toList()),
    ];
    return Column(
      children: [
        _TopBar(e: e, title: UiStrings.moTrades),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            children: [
              for (final (title, list) in groups)
                if (list.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 6, 0, 8),
                    child: Text(title.toUpperCase(), style: const TextStyle(color: MoColors.muted, fontSize: 12)),
                  ),
                  for (final t in list) _tradeRow(t),
                ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _tradeRow(MostronTrade t) {
    final o = e.mostronSpec?.order(t.order);
    final (chip, color) = _chip(t);
    final verb = _verb(t);
    return _Card(
      key: ValueKey('mo-trade-${t.order}'),
      onTap: () => e.mostronGo('trade', t.order),
      child: Row(
        children: [
          _Avatar(o?.counterpartAlias ?? ''),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t.buy ? UiStrings.moYouBuy : UiStrings.moYouSell} · ${e.cupText(t.order)}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontFeatures: _num),
                ),
                Text(
                  verb ?? (UiStrings.moStatus[t.status] ?? ''),
                  style: const TextStyle(color: MoColors.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          _Chip(chip, color),
        ],
      ),
    );
  }
}

class _ChatsList extends StatefulWidget {
  const _ChatsList({required this.e});

  final StoryEngine e;

  @override
  State<_ChatsList> createState() => _ChatsListState();
}

class _ChatsListState extends State<_ChatsList> {
  bool disputes = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.e;
    final trades = e.mostron?.ordered ?? const <MostronTrade>[];
    final list = [
      for (final t in trades)
        if (disputes
            ? (t.status == TradeStatus.dispute || t.status == TradeStatus.canceledByAdmin)
            : e.tradeMessages(t.order).isNotEmpty)
          t,
    ];
    Widget tab(String label, bool d) => Expanded(
      child: InkWell(
        key: ValueKey('mo-chats-${d ? 'disputes' : 'messages'}'),
        onTap: () => setState(() => disputes = d),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: disputes == d ? MoColors.lime : Colors.transparent, width: 2)),
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(color: disputes == d ? MoColors.lime : MoColors.muted)),
        ),
      ),
    );
    return Column(
      children: [
        _TopBar(e: e, title: UiStrings.moChat),
        Row(children: [tab(UiStrings.moMessages, false), tab(UiStrings.moDisputes, true)]),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            children: [
              for (final t in list)
                _Card(
                  key: ValueKey('mo-chat-${t.order}'),
                  onTap: () => e.mostronGo(disputes ? 'trade' : 'chat', t.order),
                  child: Row(
                    children: [
                      disputes
                          ? const CircleAvatar(
                              backgroundColor: Color(0xFF3A4152),
                              child: Icon(Icons.balance_rounded, color: MoColors.grey),
                            )
                          : _Avatar(e.mostronSpec?.order(t.order)?.counterpartAlias ?? ''),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              disputes ? UiStrings.moArbiter : (e.mostronSpec?.order(t.order)?.counterpartAlias ?? ''),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              disputes ? (UiStrings.moStatus[t.status] ?? '') : e.tradeMessages(t.order).last.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: MoColors.muted, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 30),
                  child: Text(
                    UiStrings.moChatEmpty,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: MoColors.muted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({required this.e});

  final StoryEngine e;

  @override
  Widget build(BuildContext context) {
    final s = e.mostronSpec;
    return Column(
      children: [
        _TopBar(e: e, title: UiStrings.settings, back: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            children: [
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Row2(UiStrings.moNode, s?.node ?? ''),
                    if (s?.nodeNote != null)
                      Text(e.text(s!.nodeNote!), style: const TextStyle(color: MoColors.text2, height: 1.35)),
                  ],
                ),
              ),
              _Card(
                key: const ValueKey('mo-about'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(UiStrings.moAbout, style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    const Text(UiStrings.moAboutText, style: TextStyle(color: MoColors.text2, height: 1.4)),
                    const SizedBox(height: 6),
                    Text(UiStrings.moVersion, style: const TextStyle(color: MoColors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Una estrella de Material (`star_rounded`) y el texto: así la ★ no depende de la fuente.
class _Stars extends StatelessWidget {
  const _Stars(this.text, {super.key, required this.color, this.size = 12.5, this.center = false});

  final String text;
  final Color color;
  final double size;
  final bool center;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
    children: [
      Icon(Icons.star_rounded, size: size + 3, color: color),
      const SizedBox(width: 3),
      Flexible(
        child: Text(
          text,
          style: TextStyle(color: color, fontSize: size, fontFeatures: _num),
        ),
      ),
    ],
  );
}
