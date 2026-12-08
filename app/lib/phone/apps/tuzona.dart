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
    final page = afterPay ? TzPage.form : e.tuzonaPage;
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
        onBack: e.tuzonaBack,
        onToCard: e.tuzonaToCard,
        onToFriend: e.tuzonaToFriend,
        onUnavailable: unavailable,
      ),
      TzPage.card => _CardEntry(
        key: ValueKey('tz-card-${e.scene.id}'),
        onBack: e.tuzonaBack,
        // Con la pista de esta pantalla a la vista, la flecha que vuelve a Transferir late: quien
        // no tiene la tarjeta encuentra la otra vía (A un amigo).
        backGuide: hintShown,
        onSubmit: (number) {
          if (!e.tuzonaEnterCard(number) && t?.cardError != null) _toast(context, e.fill(t!.cardError!));
        },
      ),
      TzPage.friends => _Friends(
        names: [for (final f in t?.friends ?? const <String>[]) e.fill(f)],
        onBack: e.tuzonaBack,
        onPick: (i) {
          if (!e.tuzonaPickFriend(t!.friends![i])) unavailable();
        },
      ),
      TzPage.form => _CardForm(
        key: ValueKey('tz-form-${e.scene.id}'),
        title: e.tuzonaVia == TzPage.friends ? UiStrings.tzFriendFormTitle : UiStrings.tzCardFormTitle,
        transfer: t,
        recipientCard: switch ((e.tuzonaCard, t?.card)) {
          (final typed?, _) => formatCard(typed),
          (null, final card?) => formatCard(card), // Por amigos: la de `card`, completa.
          _ => formatCard(UiStrings.tzRecipientCardNumber),
        },
        fill: e.fill,
        onBack: e.tuzonaBack,
        onAccept: e.awaits(AwaitKind.pay) ? e.pay : null,
      ),
    };

    return ColoredBox(
      color: DColors.tzBg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          body,
          if (afterPay)
            _Result(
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
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: DColors.tzText, height: 1.15),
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
  const _Bar({required this.title, required this.onBack, this.trailing, this.backGuide});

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
            Text(
              trailing!,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
        ],
      ),
    );
  }
}

final _never = ValueNotifier<bool>(false);

class _Transfer extends StatelessWidget {
  const _Transfer({
    required this.onBack,
    required this.onToCard,
    required this.onToFriend,
    required this.onUnavailable,
  });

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
          _Bar(title: UiStrings.tzTransfer, onBack: onBack, trailing: UiStrings.tzHistory),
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
                      option(
                        Icons.credit_card,
                        UiStrings.tzToCard,
                        onTap: onToCard,
                        key: const ValueKey('tuzona-to-card'),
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
                      for (final (bank, card, amount) in UiStrings.tzRecents) ...[
                        _Recent(bank: bank, card: card, amount: amount),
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
  const _Recent({required this.bank, required this.card, required this.amount});

  final String bank;
  final String card;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
                Text(maskCardShort(card), style: const TextStyle(color: DColors.tzMuted, fontSize: 12.5)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(color: DColors.tzText, fontSize: 14.5, fontWeight: FontWeight.w600),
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
    );
  }
}

// --- Transferir a una tarjeta ----------------------------------------------------------

/// Formulario de transferencia. Los datos salen del bloque `transfer` de la escena (script.md
/// §2.3) y el jugador no escribe en él: sin `transfer`, sale vacío. ACEPTAR es el `await: pay`.
class _CardForm extends StatelessWidget {
  const _CardForm({
    super.key,
    required this.title,
    this.transfer,
    required this.recipientCard,
    required this.fill,
    required this.onBack,
    required this.onAccept,
  });

  final String title;
  final TransferSpec? transfer;

  /// Tarjeta del destinatario, completa (16 cifras, Luhn inválido): la que escribió el jugador, la
  /// de `card` (por amigos) o una ficticia del motor (script.md §2.3).
  final String recipientCard;

  /// Sustituye `{nombre}` y `{salario}` en los datos del guion.
  final String Function(String) fill;
  final VoidCallback onBack;
  final VoidCallback? onAccept;

  /// Moneda del importe: el guion da el número y el motor añade "CUP" (script.md §2.3).
  static const _currency = 'CUP';

  String _f(String? s) => s == null ? '' : fill(s);

  @override
  Widget build(BuildContext context) {
    final deco = InputDecoration(
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: DColors.tzLine),
      ),
    );
    // Campo de solo lectura: parece un campo de texto, pero no abre el teclado.
    Widget field(String label, String value, {String? suffix, Widget? leading, Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InputDecorator(
        isEmpty: value.isEmpty,
        decoration: deco.copyWith(labelText: label, suffixText: value.isEmpty ? null : suffix),
        child: Row(
          children: [
            ?leading,
            Expanded(
              child: Text(value, style: const TextStyle(fontSize: 16, color: DColors.tzText)),
            ),
            ?trailing,
          ],
        ),
      ),
    );
    final to = _f(transfer?.to);
    return Material(
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(title: title, onBack: onBack),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              children: [
                // Destinatario (`to`): su nombre, del guion; la tarjeta, completa; el móvil, ficticio.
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
                field(UiStrings.tzCardNumber, recipientCard),
                field(UiStrings.tzAmount, _f(transfer?.amount), suffix: _currency),
                field(UiStrings.tzRecipientPhone, UiStrings.tzRecipientPhoneValue),
                field(UiStrings.tzDescription, _f(transfer?.note)),
                // Selector de tarjeta de origen: decorado, solo hay una.
                field(
                  UiStrings.tzFromCard,
                  formatCard(UiStrings.tzMyCardNumber),
                  leading: const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(Icons.credit_card, size: 20, color: DColors.tzBlue),
                  ),
                  trailing: const Icon(Icons.arrow_drop_down, color: DColors.tzMuted),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  key: const ValueKey('tuzona-accept'),
                  style: FilledButton.styleFrom(
                    backgroundColor: DColors.tzBlue,
                    minimumSize: const Size.fromHeight(50),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                  ),
                  onPressed: onAccept,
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

// --- A una tarjeta: escribir el número ---------------------------------------------------

/// "Transferir a una tarjeta": el jugador escribe el número (teclado numérico, se agrupa de 4 en 4)
/// o lo pega con **Pegar** (solo las cifras). Al llegar a 16 cifras, o al confirmar en el teclado,
/// se comprueba (script.md §2.3).
class _CardEntry extends StatefulWidget {
  const _CardEntry({super.key, required this.onBack, required this.onSubmit, this.backGuide});

  final VoidCallback onBack;
  final void Function(String number) onSubmit;
  final ValueListenable<bool>? backGuide;

  @override
  State<_CardEntry> createState() => _CardEntryState();
}

class _CardEntryState extends State<_CardEntry> {
  late final _ctl = TextEditingController();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _changed(String v) {
    if (cardDigits(v).length == 16) widget.onSubmit(v);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final digits = cardDigits(data?.text ?? '');
    final v = formatCard(digits.length > 16 ? digits.substring(0, 16) : digits);
    _ctl.value = TextEditingValue(
      text: v,
      selection: TextSelection.collapsed(offset: v.length),
    );
    _changed(v);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(title: UiStrings.tzCardFormTitle, onBack: widget.onBack, backGuide: widget.backGuide),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('tuzona-card-field'),
                    controller: _ctl,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    autocorrect: false,
                    enableSuggestions: false,
                    inputFormatters: const [CardNumberFormatter()],
                    style: const TextStyle(fontSize: 18, color: DColors.tzText, letterSpacing: 1),
                    onChanged: _changed,
                    onSubmitted: widget.onSubmit,
                    decoration: InputDecoration(
                      labelText: UiStrings.tzCardNumber,
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.credit_card, color: DColors.tzBlue),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: DColors.tzLine),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: DColors.tzBlue, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  key: const ValueKey('tuzona-card-paste'),
                  style: TextButton.styleFrom(foregroundColor: DColors.tzBlue),
                  icon: const Icon(Icons.content_paste, size: 20),
                  label: const Text(UiStrings.tzPaste, style: TextStyle(fontWeight: FontWeight.w600)),
                  onPressed: _paste,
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
  const _Friends({required this.names, required this.onBack, required this.onPick});

  final List<String> names;
  final VoidCallback onBack;
  final void Function(int) onPick;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bar(title: UiStrings.tzFriendFormTitle, onBack: onBack),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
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
  const _Result({required this.loading, required this.message, required this.onRetry});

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
                    const Icon(Icons.error_outline, color: DColors.tzMuted, size: 36),
                    const SizedBox(height: 10),
                    Text(
                      message,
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
