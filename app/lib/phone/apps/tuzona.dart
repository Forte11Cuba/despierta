import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/card.dart';
import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../comic_view.dart';
import '../guide_ring.dart';
import '../theme.dart';
import '../ui_strings.dart';
import '../../engine/tuzona_state.dart';
import 'tuzona_details.dart';

/// TuZona, el banco ficticio, con el aspecto de la app bancaria en la que se inspira (parodia:
/// nombres e iconos propios, sin logos reales).
///
/// Lo que pide el guion (script.md §2.3 y §6, spec §4.3): el saldo arriba; Transferir → "A una
/// tarjeta" (escribir el número de `transfer.card`) o "A un amigo" (elegir a `transfer.to`) →
/// formulario, y su **ACEPTAR** es el `await: pay`. Después, la ruedita gira 5 segundos y se para
/// sola (la para [GameController]), y el error sale en un aviso con **Reintentar** (`await: retry`).
/// **Balance** muestra el mismo saldo que el inicio y que el indicador. La pantalla en la que
/// está el jugador la lleva el motor ([StoryEngine.tuzonaPage]), para las pistas por pantalla.
class TuZonaApp extends StatelessWidget {
  const TuZonaApp({super.key, required this.engine, this.hintShown});

  final StoryEngine engine;

  /// El globo de ayuda está a la vista: con la pista de la tarjeta, la flecha de la barra late.
  final ValueListenable<bool>? hintShown;

  /// Servicios de decorado: avisan y se quedan donde estaban (script.md §2.3).
  static void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(milliseconds: 1600)));
  }

  /// Ya se tocó ACEPTAR en esta escena: lo que sigue (ruedita, error) va sobre el formulario.
  static bool _afterPay(StoryEngine e) {
    if (e.loading) return true;
    final l = e.currentLine;
    if (l == null) return false;
    final lines = e.scene.lines;
    final payIdx = lines.indexWhere((x) => x.awaitSpec?.kind == AwaitKind.pay);
    return payIdx >= 0 && lines.indexOf(l) > payIdx;
  }

  @override
  Widget build(BuildContext context) {
    final e = engine;
    final msgs = e.screenLog('tuzona').where((m) => m.speaker == 'tuzona').toList();
    final afterPay = _afterPay(e);
    // Tras ACEPTAR: la ruedita y el aviso van sobre el formulario; con TuZona que funciona, al
    // pararse la ruedita, los Detalles de la transferencia (como EnZona).
    final page = afterPay && (e.loading || !e.tuzonaWorks) ? TzPage.form : e.tuzonaPage;
    // El aviso "Transferencia realizada." se ve mientras su línea está en curso; después, los Detalles.
    final showResult = afterPay && (e.loading || !e.tuzonaWorks || e.currentLine?.speaker == 'tuzona');
    final caption = e.caption;
    final t = e.transfer;
    void unavailable() => _toast(context, UiStrings.tzUnavailable);

    final Widget body = switch (page) {
      // El saldo es el del indicador ("Tu dinero", {salario}); si el guion ya lo dijo con su
      // mensaje ("Saldo disponible: …"), se muestra ese texto.
      TzPage.home => _Home(
        balance: msgs.isEmpty ? e.balance : msgs.first.text,
        guideTransfer: e.awaits(AwaitKind.pay),
        onTransfer: e.tuzonaTransfer,
        onBalance: e.tuzonaBalance,
        onUnavailable: unavailable,
      ),
      TzPage.balance => _Balance(balance: e.balance, onBack: e.tuzonaBack),
      TzPage.transfer => _Transfer(
        e: e,
        onBack: e.tuzonaBack,
        onToCard: e.tuzonaToCard,
        onToFriend: e.tuzonaToFriend,
        onUnavailable: unavailable,
      ),
      TzPage.friends => _Friends(
        names: [for (final f in t?.friends ?? const <String>[]) e.fill(f)],
        onBack: e.tuzonaBack,
        // Sin amigos guardados, la flecha late: a un desconocido se le paga "A una tarjeta".
        backGuide: t?.friends == null ? hintShown : null,
        onPick: (i) {
          if (!e.tuzonaPickFriend(t!.friends![i])) unavailable();
        },
      ),
      TzPage.history => _History(e: e),
      TzPage.details => _Details(e: e),
      TzPage.card || TzPage.form => _TransferForm(
        // La misma pantalla para escribir la tarjeta (`card`) y el resto (`form`): lo escrito se queda.
        key: ValueKey('tz-form-${e.scene.id}-${page == TzPage.card ? TzPage.card : e.tuzonaVia}'),
        e: e,
        friend: page == TzPage.form && e.tuzonaVia == TzPage.friends,
        // Con la pista de la tarjeta a la vista, la flecha que vuelve a Transferir late: quien no
        // tiene la tarjeta encuentra la otra vía (A un amigo). Solo con `transfer.friends`.
        backGuide: page == TzPage.card && t?.friends != null ? hintShown : null,
      ),
    };

    return ColoredBox(
      color: DColors.tzBg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          body,
          if (showResult)
            _Result(
              ok: e.tuzonaWorks,
              loading: e.loading,
              message: msgs.isEmpty ? '' : msgs.last.text,
              onRetry: e.awaits(AwaitKind.retry) ? e.retry : null,
            ),
          if (caption != null)
            Positioned(left: 12, right: 12, bottom: 16, child: CaptionBox(caption, tapHint: e.waitsForTap)),
        ],
      ),
    );
  }
}

// --- Inicio --------------------------------------------------------------------------

/// Servicios de la cuadrícula: icono y color propios (Material Icons), en el orden de
/// [UiStrings.tzServices].
const _serviceIcons = <(IconData, Color)>[
  (Icons.swap_horiz, Color(0xFF1C74CF)), // Transferir
  (Icons.account_balance_wallet_outlined, Color(0xFF2E9D5B)), // Balance
  (Icons.storefront_outlined, Color(0xFF8E44AD)), // Tienda
  (Icons.card_giftcard, Color(0xFFD81B60)), // Regalo
  (Icons.volunteer_activism_outlined, Color(0xFFE53935)), // Donar
  (Icons.lightbulb_outline, Color(0xFFF9A825)), // Electricidad
  (Icons.phone_android, Color(0xFF00897B)), // Telefonía
  (Icons.receipt_long_outlined, Color(0xFF5D6D7E)), // Impuestos
  (Icons.local_fire_department_outlined, Color(0xFFEF6C00)), // Gas
  (Icons.local_post_office_outlined, Color(0xFF3949AB)), // Correos
  (Icons.payments_outlined, Color(0xFF6D4C41)), // Efectivo en tienda
  (Icons.shopping_bag_outlined, Color(0xFF0097A7)), // Mis compras
];

class _Home extends StatelessWidget {
  const _Home({
    required this.balance,
    required this.guideTransfer,
    required this.onTransfer,
    required this.onBalance,
    required this.onUnavailable,
  });

  final String balance;
  final VoidCallback onBalance;

  /// El guion espera el pago: Transferir lleva el aro naranja de las guías.
  final bool guideTransfer;
  final VoidCallback onTransfer;
  final VoidCallback onUnavailable;

  static const _headerH = 150.0;
  static const _logo = 78.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: _headerH + _logo / 2,
                child: Stack(
                  children: [
                    Container(
                      height: _headerH,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [DColors.tzBlueDark, DColors.tzBlueLight],
                        ),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
                      ),
                      padding: const EdgeInsets.fromLTRB(26, 18, 26, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _HeaderAction(icon: Icons.qr_code_scanner, label: UiStrings.tzScan, onTap: onUnavailable),
                          _HeaderAction(icon: Icons.qr_code_2, label: UiStrings.tzReceive, onTap: onUnavailable),
                        ],
                      ),
                    ),
                    // El logo en un círculo blanco que corta la cabecera.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: _headerH - _logo / 2,
                      child: Center(
                        child: Container(
                          width: _logo,
                          height: _logo,
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))],
                          ),
                          child: const AppIcon('tuzona', size: _logo - 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DColors.tzLine),
                  ),
                  constraints: const BoxConstraints(minHeight: 52),
                  alignment: Alignment.center,
                  child: Text(
                    balance,
                    key: const ValueKey('tuzona-balance'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, color: DColors.tzText, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                mainAxisSpacing: 6,
                childAspectRatio: 0.92,
                children: [
                  for (var i = 0; i < UiStrings.tzServices.length; i++)
                    _Service(
                      key: ValueKey('tuzona-service-$i'),
                      icon: _serviceIcons[i].$1,
                      color: _serviceIcons[i].$2,
                      label: UiStrings.tzServices[i],
                      onTap: switch (i) {
                        0 => onTransfer,
                        1 => onBalance,
                        _ => onUnavailable,
                      },
                      guide: i == 0 && guideTransfer,
                    ),
                ],
              ),
            ],
          ),
        ),
        const _BottomBar(),
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(onTap: onTap, radius: 44, child: _content());
  }

  Widget _content() {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: Colors.white, size: 32),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _Service extends StatelessWidget {
  const _Service({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.guide = false,
  });

  final bool guide;

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GuideRing(
          active: guide,
          shape: BoxShape.rectangle,
          radius: 17,
          padding: const EdgeInsets.all(3),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 26),
          ),
        ),
        const SizedBox(height: 6),
        // Flexible: con letra grande, la etiqueta se corta con elipsis dentro de su casilla.
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: DColors.tzText, height: 1.15),
          ),
        ),
      ],
    );
    // Solo Transferir lleva a algún sitio; el resto avisa de que no hay servicio.
    return InkResponse(onTap: onTap, radius: 40, child: content);
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
        height: 54,
        decoration: BoxDecoration(color: DColors.tzBlue, borderRadius: BorderRadius.circular(27)),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Icon(Icons.home_rounded, color: Colors.white, size: 26),
            Icon(Icons.notifications_none_rounded, color: Color(0xB3FFFFFF), size: 26),
            Icon(Icons.contacts_outlined, color: Color(0xB3FFFFFF), size: 24),
            Icon(Icons.person_outline_rounded, color: Color(0xB3FFFFFF), size: 26),
          ],
        ),
      ),
    );
  }
}

// --- Balance -------------------------------------------------------------------------

/// Balance: el mismo saldo que el inicio y que "Tu dinero". Pantalla simple, con flecha para
/// volver; no hace avanzar la historia (script.md §2.3).
class _Balance extends StatelessWidget {
  const _Balance({required this.balance, required this.onBack});

  final String balance;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(title: UiStrings.tzBalance, onBack: onBack),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: DColors.tzLine),
              ),
              child: Column(
                children: [
                  const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF2E9D5B), size: 36),
                  const SizedBox(height: 12),
                  Text(
                    balance,
                    key: const ValueKey('tuzona-balance-amount'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, color: DColors.tzText, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Transferir ----------------------------------------------------------------------

/// Barra azul de las pantallas interiores: flecha atrás, título y, opcionalmente, algo a la derecha.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.title,
    required this.onBack,
    this.trailing,
    this.backGuide,
    this.onTrailing,
    this.trailingGuide = false,
  });

  final VoidCallback? onTrailing;
  final bool trailingGuide;

  final String title;
  final VoidCallback onBack;
  final String? trailing;

  /// Mientras valga true, la flecha lleva el aro naranja que late.
  final ValueListenable<bool>? backGuide;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DColors.tzBlue,
      padding: const EdgeInsets.fromLTRB(4, 6, 14, 6),
      child: Row(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: backGuide ?? _never,
            builder: (context, guide, child) =>
                GuideRing(active: guide, fill: true, strokeWidth: 2, padding: const EdgeInsets.all(2), child: child!),
            child: IconButton(
              key: const ValueKey('tuzona-back'),
              tooltip: UiStrings.back,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: onBack,
            ),
          ),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ),
          if (trailing != null)
            GuideRing(
              active: trailingGuide,
              shape: BoxShape.rectangle,
              radius: 8,
              padding: const EdgeInsets.all(2),
              child: InkWell(
                key: const ValueKey('tuzona-history'),
                onTap: onTrailing,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: Text(
                    trailing!,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final _never = ValueNotifier<bool>(false);

class _Transfer extends StatelessWidget {
  const _Transfer({
    required this.e,
    required this.onBack,
    required this.onToCard,
    required this.onToFriend,
    required this.onUnavailable,
  });

  final StoryEngine e;
  final VoidCallback onBack;
  final VoidCallback onUnavailable;
  final VoidCallback onToCard;
  final VoidCallback onToFriend;

  @override
  Widget build(BuildContext context) {
    Widget option(IconData icon, String label, {VoidCallback? onTap, Key? key}) => ListTile(
      key: key,
      leading: Icon(icon, color: DColors.tzBlue),
      title: Text(label, style: const TextStyle(color: DColors.tzText, fontSize: 15.5)),
      trailing: const Icon(Icons.chevron_right, color: DColors.tzMuted),
      onTap: onTap,
    );
    return Material(
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(
            title: UiStrings.tzTransfer,
            onBack: onBack,
            trailing: UiStrings.tzHistory,
            onTrailing: e.tuzonaOpenHistory,
            trailingGuide: e.awaits(AwaitKind.tuzonaMovements),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Material(
                  color: Colors.white,
                  child: Column(
                    children: [
                      option(
                        Icons.person_outline,
                        UiStrings.tzToFriend,
                        onTap: onToFriend,
                        key: const ValueKey('tuzona-to-friend'),
                      ),
                      const Divider(height: 1, color: DColors.tzLine),
                      option(Icons.account_balance_outlined, UiStrings.tzToAccount, onTap: onUnavailable),
                      const Divider(height: 1, color: DColors.tzLine),
                      // Sin amigos guardados (pagar a un desconocido), la guía lleva a "A una tarjeta".
                      GuideRing(
                        active: e.awaits(AwaitKind.pay) && e.transfer?.friends == null && e.transfer?.card != null,
                        shape: BoxShape.rectangle,
                        radius: 8,
                        padding: const EdgeInsets.all(2),
                        child: option(
                          Icons.credit_card,
                          UiStrings.tzToCard,
                          onTap: onToCard,
                          key: const ValueKey('tuzona-to-card'),
                        ),
                      ),
                      const Divider(height: 1, color: DColors.tzLine),
                      option(Icons.wallet_outlined, UiStrings.tzToMyCard, onTap: onUnavailable),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 18, 16, 8),
                  child: Text(
                    UiStrings.tzRecent,
                    style: TextStyle(color: DColors.tzMuted, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                ColoredBox(
                  color: Colors.white,
                  child: Column(
                    children: [
                      // Lo que pagaste tú en este capítulo y, debajo, los de decorado.
                      for (final x in e.tuzonaHistory.where((x) => !x.incoming && x.card != null)) ...[
                        _Recent(
                          bank: UiStrings.tzBankShort(x.bank ?? '', x.card!),
                          from: UiStrings.tzBankShort(e.myBank, e.myCard),
                          amount: tzAmount(x.amount),
                          when: '${e.tzDate(x.day)} ${time12(x.time)}',
                          onTap: () => e.tuzonaOpenDetails(x),
                        ),
                        const Divider(height: 1, color: DColors.tzLine),
                      ],
                      for (final (bank, card, amount, yesterday) in UiStrings.tzRecents) ...[
                        _Recent(
                          bank: UiStrings.tzBankShort(bank, card),
                          from: UiStrings.tzBankShort(e.myBank, e.myCard),
                          amount: tzAmount(amount),
                          when: e.tzDate(yesterday ? 'ayer' : 'hoy'),
                        ),
                        const Divider(height: 1, color: DColors.tzLine),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent({super.key, required this.bank, required this.from, required this.amount, this.when, this.onTap});

  /// `Banco(últimos 4)` de destino (o de tu tarjeta, en un ingreso).
  final String bank;

  /// Debajo, en gris: `Banco(últimos 4)` de tu tarjeta de origen.
  final String from;
  final String amount;
  final String? when;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE6EEF8),
              child: Icon(Icons.account_balance, size: 18, color: DColors.tzBlue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bank,
                    style: const TextStyle(color: DColors.tzText, fontSize: 14.5, fontWeight: FontWeight.w600),
                  ),
                  Text(from, style: const TextStyle(color: DColors.tzMuted, fontSize: 12.5)),
                  if (when != null) Text(when!, style: const TextStyle(color: DColors.tzMuted, fontSize: 11.5)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amount,
                  style: TextStyle(
                    color: amount.startsWith('+') ? const Color(0xFF4E8A63) : DColors.tzText,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: DColors.tzGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    UiStrings.tzAccepted,
                    style: TextStyle(color: DColors.tzGreen, fontSize: 10.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- Historial y Detalles (script.md §2.3.1) ---------------------------------------------

class _History extends StatelessWidget {
  const _History({required this.e});

  final StoryEngine e;

  @override
  Widget build(BuildContext context) {
    final list = e.tuzonaHistory;
    return Material(
      key: const ValueKey('tuzona-history-page'),
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(title: UiStrings.tzHistory, onBack: e.tuzonaBack),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ColoredBox(
                  color: Colors.white,
                  child: Column(
                    children: [
                      for (final x in list) ...[
                        _Recent(
                          key: ValueKey('tz-row-${x.op}'),
                          bank: x.incoming
                              ? UiStrings.tzReceived
                              : x.card != null
                              ? UiStrings.tzBankShort(x.bank ?? '', x.card!)
                              : (x.label ?? ''),
                          from: UiStrings.tzBankShort(e.myBank, e.myCard),
                          amount: tzAmount(x.amount),
                          when: '${e.tzDate(x.day)} ${time12(x.time)}',
                          onTap: () => e.tuzonaOpenDetails(x),
                        ),
                        const Divider(height: 1, color: DColors.tzLine),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.e});

  final StoryEngine e;

  @override
  Widget build(BuildContext context) {
    final x = e.tuzonaDetail;
    return Material(
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(title: UiStrings.tzDetailsTitle, onBack: e.tuzonaBack),
          if (x != null)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TzTransferDetails(
                    key: const ValueKey('tz-details'),
                    amount: x.amount.abs(),
                    incoming: x.incoming,
                    date: e.tzDate(x.day),
                    time: time12(x.time),
                    op: x.op,
                    // Un ingreso: solo la transacción y tu tarjeta (sin datos de quien paga).
                    toCard: x.incoming ? e.myCard : x.card,
                    bank: x.incoming ? e.myBank : (x.bank ?? x.label),
                    mobile: x.mobile,
                    fromName: x.incoming ? null : e.state.name,
                    fromCard: x.incoming ? null : e.myCard,
                    fromBank: x.incoming ? null : e.myBank,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// --- Transferir a una tarjeta ----------------------------------------------------------

/// Formulario de transferencia, como en EnZona: **lo rellena el jugador** (revisión del cap. 6, 9 dic
/// 2026). No. Tarjeta (se escribe o se pega con **Pegar**; por la vía de amigos ya está), Importe,
/// Móvil a confirmar (opcional), Descripción (opcional) y la Tarjeta de origen (la suya). Al escribir
/// la tarjeta de `transfer.card`, la pantalla pasa de `card` a `form` (y la pista con ella).
/// **ACEPTAR** comprueba la tarjeta y el importe; si algo no vale, avisa en el campo y no envía.
class _TransferForm extends StatefulWidget {
  const _TransferForm({super.key, required this.e, required this.friend, this.backGuide});

  final StoryEngine e;

  /// Se llegó por "A un amigo": la tarjeta es la del amigo y no se escribe.
  final bool friend;
  final ValueListenable<bool>? backGuide;

  @override
  State<_TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends State<_TransferForm> {
  final _card = TextEditingController();
  final _amount = TextEditingController();
  final _mobile = TextEditingController();
  final _note = TextEditingController();
  String? _cardError;
  String? _amountError;

  StoryEngine get e => widget.e;

  @override
  void dispose() {
    _card.dispose();
    _amount.dispose();
    _mobile.dispose();
    _note.dispose();
    super.dispose();
  }

  /// La tarjeta cambió: el motor la compara con `card`. Con 16 cifras que no coinciden, el aviso.
  void _cardChanged(String v) {
    final t = e.transfer;
    final digits = cardDigits(v);
    final ok = e.tuzonaEnterCard(v);
    setState(() => _cardError = !ok && digits.length == 16 && t?.cardError != null ? e.fill(t!.cardError!) : null);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final digits = cardDigits(data?.text ?? '');
    final v = formatCard(digits.length > 16 ? digits.substring(0, 16) : digits);
    _card.value = TextEditingValue(
      text: v,
      selection: TextSelection.collapsed(offset: v.length),
    );
    _cardChanged(v);
  }

  /// Con `transfer.order` (capítulo 6) el formulario sale vacío y lo rellena el jugador; sin él
  /// (el Prólogo, a Yunior), el importe, el móvil y la descripción vienen del guion (esquema §2.3).
  bool get _typed => e.transfer?.order != null;

  void _accept() {
    final t = e.transfer;
    final bad = _typed
        ? e.payTyped(card: _card.text, amount: _amount.text, mobile: _mobile.text, note: _note.text)
        : e.payTyped(
            card: _card.text,
            amount: e.transferAmount ?? '',
            mobile: t?.mobile ?? '',
            note: t?.note == null ? '' : e.fill(t!.note!),
          );
    setState(() {
      _cardError = bad != TzField.card
          ? null
          : cardDigits(_card.text).isEmpty || t?.cardError == null
          ? UiStrings.tzCardMissing
          : e.fill(t!.cardError!);
      _amountError = bad != TzField.amount
          ? null
          : _amount.text.trim().isEmpty
          ? UiStrings.tzAmountMissing
          : t?.amountError != null
          ? e.fill(t!.amountError!)
          : UiStrings.tzAmountMismatch;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = e.transfer;
    final friend = widget.friend;
    InputDecoration deco(String label, {String? suffix, String? error, Widget? prefix}) => InputDecoration(
      labelText: label,
      suffixText: suffix,
      errorText: error,
      errorMaxLines: 2,
      prefixIcon: prefix,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: DColors.tzLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: DColors.tzBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFC62828)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFC62828), width: 1.5),
      ),
    );
    const text = TextStyle(fontSize: 16, color: DColors.tzText);
    Widget gap(Widget w) => Padding(padding: const EdgeInsets.only(bottom: 14), child: w);
    final to = (friend || !_typed) && t?.to != null ? e.fill(t!.to!) : '';
    final enabled = e.awaits(AwaitKind.pay);
    return Material(
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(
            title: friend ? UiStrings.tzFriendFormTitle : UiStrings.tzCardFormTitle,
            onBack: e.tuzonaBack,
            backGuide: widget.backGuide,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              children: [
                // Destinatario (`to`, el Prólogo): su nombre, del guion. Con `order` no hay `to`.
                if (to.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          backgroundColor: Color(0xFFE6EEF8),
                          child: Icon(Icons.person, color: DColors.tzBlue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            to,
                            key: const ValueKey('tuzona-to'),
                            style: const TextStyle(fontSize: 17, color: DColors.tzText, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (friend)
                  // La tarjeta del amigo ya la tiene el banco: completa y sin escribir.
                  gap(
                    InputDecorator(
                      decoration: deco(UiStrings.tzCardNumber),
                      child: Text(formatCard(t?.card ?? UiStrings.tzRecipientCardNumber), style: text),
                    ),
                  )
                else
                  gap(
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const ValueKey('tuzona-card-field'),
                            controller: _card,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            autocorrect: false,
                            enableSuggestions: false,
                            inputFormatters: const [CardNumberFormatter()],
                            style: text.copyWith(letterSpacing: 1),
                            onChanged: _cardChanged,
                            onSubmitted: _cardChanged,
                            decoration: deco(UiStrings.tzCardNumber, error: _cardError),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: TextButton.icon(
                            key: const ValueKey('tuzona-card-paste'),
                            style: TextButton.styleFrom(foregroundColor: DColors.tzBlue),
                            icon: const Icon(Icons.content_paste, size: 20),
                            label: const Text(UiStrings.tzPaste, style: TextStyle(fontWeight: FontWeight.w600)),
                            onPressed: _paste,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (!_typed) ...[
                  // Prólogo: los datos del guion, sin escribir (campos de solo lectura).
                  gap(
                    InputDecorator(
                      decoration: deco(UiStrings.tzAmount, suffix: 'CUP', error: _amountError),
                      child: Text(e.transferAmount ?? '', style: text),
                    ),
                  ),
                  gap(
                    InputDecorator(
                      isEmpty: (t?.mobile ?? '').isEmpty,
                      decoration: deco('${UiStrings.tzRecipientPhone} ${UiStrings.tzOptional}'),
                      child: Text(t?.mobile ?? '', style: text),
                    ),
                  ),
                  gap(
                    InputDecorator(
                      isEmpty: t?.note == null,
                      decoration: deco(UiStrings.tzDescription),
                      child: Text(t?.note == null ? '' : e.fill(t!.note!), style: text),
                    ),
                  ),
                ] else ...[
                  gap(
                    TextField(
                      key: const ValueKey('tuzona-amount'),
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                      style: text,
                      onChanged: (_) {
                        if (_amountError != null) setState(() => _amountError = null);
                      },
                      decoration: deco(UiStrings.tzAmount, suffix: 'CUP', error: _amountError),
                    ),
                  ),
                  // Opcional: Mayra lo dice en el guion (déjalo vacío).
                  gap(
                    TextField(
                      key: const ValueKey('tuzona-mobile'),
                      controller: _mobile,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                      style: text,
                      decoration: deco('${UiStrings.tzRecipientPhone} ${UiStrings.tzOptional}'),
                    ),
                  ),
                  gap(
                    TextField(
                      key: const ValueKey('tuzona-note'),
                      controller: _note,
                      maxLength: 40,
                      style: text,
                      // `note` del guion, como sugerencia en gris (esquema §2.3): no se rellena solo.
                      decoration: deco(UiStrings.tzDescription).copyWith(
                        counterText: '',
                        hintText: t?.note == null ? null : e.fill(t!.note!),
                        hintStyle: const TextStyle(color: Color(0xFFA9B1BA)),
                        floatingLabelBehavior: t?.note == null ? null : FloatingLabelBehavior.always,
                      ),
                    ),
                  ),
                ],
                // Tarjeta de origen: un selector con la única tarjeta del jugador, ya elegida.
                gap(
                  DropdownButtonFormField<String>(
                    key: const ValueKey('tuzona-from-card'),
                    initialValue: e.myCard,
                    isExpanded: true,
                    decoration: deco(
                      UiStrings.tzFromCard,
                      prefix: const Icon(Icons.credit_card, size: 20, color: DColors.tzBlue),
                    ),
                    style: text,
                    dropdownColor: Colors.white,
                    items: [DropdownMenuItem(value: e.myCard, child: Text(formatCard(e.myCard)))],
                    onChanged: (_) {},
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  key: const ValueKey('tuzona-accept'),
                  style: FilledButton.styleFrom(
                    backgroundColor: DColors.tzBlue,
                    minimumSize: const Size.fromHeight(50),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                  ),
                  onPressed: enabled ? _accept : null,
                  child: const Text(UiStrings.tzAccept),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Solo cifras, como mucho 16, agrupadas de 4 en 4 con espacios.
class CardNumberFormatter extends TextInputFormatter {
  const CardNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = cardDigits(newValue.text);
    if (digits.length > 16) digits = digits.substring(0, 16);
    // El cursor se queda detrás de la misma cifra.
    final before = cardDigits(newValue.text.substring(0, newValue.selection.end.clamp(0, newValue.text.length)));
    final text = formatCard(digits);
    var offset = 0;
    for (var seen = 0; offset < text.length && seen < before.length.clamp(0, digits.length); offset++) {
      if (text[offset] != ' ') seen++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

// --- A un amigo ---------------------------------------------------------------------------

/// "Transferir a un amigo": la lista `transfer.friends`.
class _Friends extends StatelessWidget {
  const _Friends({required this.names, required this.onBack, required this.onPick, this.backGuide});

  final List<String> names;
  final VoidCallback onBack;
  final void Function(int) onPick;
  final ValueListenable<bool>? backGuide;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(title: UiStrings.tzFriendFormTitle, onBack: onBack, backGuide: backGuide),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Sin amigos guardados: a alguien que no conoces se le paga "A una tarjeta".
                if (names.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 40, 24, 0),
                    child: Column(
                      children: [
                        Icon(Icons.people_outline, size: 48, color: DColors.tzMuted),
                        SizedBox(height: 12),
                        Text(
                          UiStrings.tzNoFriends,
                          key: ValueKey('tuzona-no-friends'),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: DColors.tzMuted, fontSize: 15, height: 1.35),
                        ),
                      ],
                    ),
                  )
                else
                  Material(
                    color: Colors.white,
                    child: Column(
                      children: [
                        for (var i = 0; i < names.length; i++) ...[
                          ListTile(
                            key: ValueKey('tuzona-friend-$i'),
                            leading: const CircleAvatar(
                              radius: 20,
                              backgroundColor: Color(0xFFE6EEF8),
                              child: Icon(Icons.person, color: DColors.tzBlue),
                            ),
                            title: Text(names[i], style: const TextStyle(color: DColors.tzText, fontSize: 16)),
                            trailing: const Icon(Icons.chevron_right, color: DColors.tzMuted),
                            onTap: () => onPick(i),
                          ),
                          const Divider(height: 1, color: DColors.tzLine),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lo que pasa tras ACEPTAR, encima del formulario: la ruedita (5 s, se para sola) y
/// después el mensaje de la app, con Reintentar cuando el guion lo espera. El velo no captura
/// el toque para sí: tapa el formulario y deja que el toque llegue al teléfono para seguir.
class _Result extends StatelessWidget {
  const _Result({required this.loading, required this.message, required this.onRetry, this.ok = false});

  /// TuZona funciona (`tuzona.loading`): la transferencia sale bien.
  final bool ok;

  final bool loading;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0x80000000),
      child: Center(
        child: loading
            ? Container(
                width: 88,
                height: 88,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: const CircularProgressIndicator(strokeWidth: 3, color: DColors.tzBlue),
              )
            : Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      ok ? Icons.check_circle_outline : Icons.error_outline,
                      color: ok ? DColors.tzGreen : DColors.tzMuted,
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message.isEmpty && ok ? UiStrings.tzDone : message,
                      key: const ValueKey('tuzona-result'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 17, color: DColors.tzText, height: 1.3),
                    ),
                    if (onRetry != null) ...[
                      const SizedBox(height: 14),
                      TextButton(
                        key: const ValueKey('tuzona-retry'),
                        style: TextButton.styleFrom(foregroundColor: DColors.tzBlue),
                        onPressed: onRetry,
                        child: const Text(UiStrings.retry, style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ] else
                      const SizedBox(height: 8),
                  ],
                ),
              ),
      ),
    );
  }
}
