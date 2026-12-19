// Pantallas de Naranjita 1.3: Lightning (diseño de la persona, 9 dic 2026; textos del motor en
// ui_strings.dart, marcados REVISAR hasta que el guion del capítulo 4 los fije).
//
// - Inicio: saldo en la cadena, la tarjeta Lightning con el cubo ("Puedes enviar" / "Puedes
//   recibir", Pendiente, "No cabe"), Recibir y Pagar, y una sola lista de movimientos (cadena y
//   Lightning).
// - Abrir canal: cuánto se pone de la cadena, la comisión y la capacidad, con el cubo de muestra.
// - Recibir › Por la cadena / Por Lightning › Crear factura (importe y nota con sugerencias) ›
//   la factura (QR, texto en grupos de 4 con el final resaltado, Copiar, "Caduca en 1 hora.").
// - Pagar › Escanear (la cámara de Naranjita, dentro de la historia) o Pegar factura › Resumen
//   (importe, nota, comisión, aviso del subsidio) › Pagado (el cubo baja).
// - Detalle de un pago Lightning ("no está en ningún bloque") y de la apertura del canal (en la
//   cadena: Pendiente y después su bloque).
//
// Los widgets no conocen el motor: reciben la wallet y avisan con [NjLnActions].

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../phone/app_icons.dart';
import '../../../phone/guide_ring.dart';
import '../../../phone/theme.dart';
import '../../../phone/ui_strings.dart';
import '../address_view.dart' show QrView;
import '../naranjita_app.dart' show NjBar, NjColors;
import '../naranjita_backup.dart' show NoBackupStrip;
import '../naranjita_blocks.dart' show movementDate;
import '../naranjita_chain.dart' show groupsOf4;
import '../naranjita_state.dart';
import 'bucket.dart';
import 'invoice.dart';
import 'ln_state.dart';

/// Lo que Naranjita 1.3 le pide al motor. Cada acción es la de un `await` del guion
/// (`open_channel`, `create_invoice`, `scan`, `pay_invoice`, `ln_details`).
class NjLnActions {
  const NjLnActions({
    required this.openChannel,
    required this.createInvoice,
    required this.copyInvoice,
    required this.scan,
    required this.paste,
    required this.checkPay,
    required this.payInvoice,
    this.lnDetails,
    this.pasted,
    this.fees = const {'normal': defaultOpenFee},
    this.peer = '',
    this.feeNote,
    this.suggestOpen,
    this.suggestAmount,
    this.suggestNote,
    this.guideOpen = false,
    this.guideReceiveLn = false,
    this.guideCreate = false,
    this.guideCopy = false,
    this.guidePay = false,
    this.guideScan = false,
    this.guidePayConfirm = false,
    this.guideDetails = false,
    this.hold,
  });

  /// Capítulo 6 (`naranjita.hold`, script.md §2.5): los textos de un pago retenido, ya resueltos:
  /// `pending`, `paid`, `canceled` y `balance`.
  final Map<String, String>? hold;

  /// **Abrir** con [amount] sats de la cadena y la comisión [fee] (`low`, `normal`, `high`). Null:
  /// abierto (Pendiente).
  final LnError? Function(int amount, String fee) openChannel;

  /// **Crear factura**. Null: el motor no la crea (por ejemplo, otro importe que el del guion).
  final LnInvoice? Function(int amount, String note) createInvoice;

  /// **Copiar** la factura: pasa al portapapeles del juego.
  final void Function(String code) copyInvoice;

  /// La cámara lee el código que tiene delante. Null: no hay ninguno.
  final String? Function() scan;

  /// Lo que hay en el portapapeles del juego (Pegar).
  final String? Function() paste;

  /// ¿Se puede pagar ahora? Null: sí.
  final LnError? Function(String code) checkPay;

  /// **Pagar** en el Resumen. Null: pagado.
  final LnError? Function(String code) payInvoice;

  /// Se abrió el detalle de un pago Lightning.
  final void Function(LnPayment p)? lnDetails;

  /// **Pegar factura** → Resumen (cumple `paste_invoice`).
  final void Function(String code)? pasted;

  /// Comisiones de la cadena para abrir: `low`, `normal`, `high` → sats (las del guion).
  final Map<String, int> fees;

  /// Con quién se abre el canal (`lightning.peer`).
  final String peer;

  /// Bajo una comisión 0 (`lightning.fee_note`).
  final String? feeNote;

  /// Sugerencias del autocompletado (el guion fija el importe y la nota; el jugador los escribe).
  final int? suggestOpen;
  final int? suggestAmount;
  final String? suggestNote;

  /// Aros naranjas en lo que el guion espera que se toque.
  final bool guideOpen;
  final bool guideReceiveLn;
  final bool guideCreate;
  final bool guideCopy;
  final bool guidePay;
  final bool guideScan;
  final bool guidePayConfirm;
  final bool guideDetails;
}

String lnErrorText(LnError e) => UiStrings.njLnErrors[e.name] ?? '';

Widget _orangeButton(
  String key,
  String label, {
  required VoidCallback? onPressed,
  IconData? icon,
  bool guide = false,
  bool outlined = false,
}) {
  final style = outlined
      ? OutlinedButton.styleFrom(
          foregroundColor: DColors.orange,
          side: const BorderSide(color: DColors.orange, width: 1.4),
          minimumSize: const Size.fromHeight(48),
        )
      : FilledButton.styleFrom(
          backgroundColor: DColors.orange,
          foregroundColor: Colors.black,
          disabledBackgroundColor: const Color(0xFF4A3A28),
          minimumSize: const Size.fromHeight(48),
        );
  final text = Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600));
  final Widget button = outlined
      ? (icon == null
            ? OutlinedButton(key: ValueKey(key), style: style, onPressed: onPressed, child: text)
            : OutlinedButton.icon(
                key: ValueKey(key),
                style: style,
                onPressed: onPressed,
                icon: Icon(icon),
                label: text,
              ))
      : (icon == null
            ? FilledButton(key: ValueKey(key), style: style, onPressed: onPressed, child: text)
            : FilledButton.icon(key: ValueKey(key), style: style, onPressed: onPressed, icon: Icon(icon), label: text));
  return GuideRing(color: NjColors.bandText, active: guide, shape: BoxShape.rectangle, radius: 28, child: button);
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.valueKey, this.mono = false, this.strong = false});

  final String label;
  final String value;
  final Key? valueKey;
  final bool mono;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: NjColors.muted, fontSize: 12.5)),
        const SizedBox(height: 2),
        Text(
          value,
          key: valueKey,
          style: TextStyle(
            color: strong ? NjColors.bandText : NjColors.text,
            fontSize: mono ? 13 : 16,
            fontFamily: mono ? 'monospace' : null,
            height: 1.35,
          ),
        ),
      ],
    ),
  );
}

/// Una factura escrita en grupos de 4, con los dos últimos grupos resaltados: lo que se compara al
/// pegarla (el principio es igual en todas las del mismo importe).
class InvoiceText extends StatelessWidget {
  const InvoiceText(this.code, {super.key, this.fontSize = 13, this.endGroups = 2});

  final String code;
  final double fontSize;
  final int endGroups;

  @override
  Widget build(BuildContext context) {
    final groups = groupsOf4(code).split(' ');
    final base = TextStyle(
      color: NjColors.muted,
      fontSize: fontSize,
      height: 1.45,
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Courier', 'RobotoMono'],
    );
    final strong = base.copyWith(color: NjColors.bandText, fontWeight: FontWeight.w700);
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) TextSpan(text: ' ', style: base),
            TextSpan(text: groups[i], style: i >= groups.length - endGroups ? strong : base),
          ],
        ],
      ),
    );
  }
}

/// Campo con autocompletado de una sola sugerencia: al empezar a escribir algo que encaja con
/// [suggestion], sale debajo y basta tocarla.
class SuggestField extends StatefulWidget {
  const SuggestField({
    super.key,
    required this.label,
    required this.controller,
    this.suggestion,
    this.shown,
    this.numeric = false,
    this.fieldKey,
    this.onChanged,
    this.offerAlways = false,
    this.helper,
    this.accent = DColors.orange,
  });

  /// El color del subrayado al escribir, del cursor y del borde de la sugerencia: el naranja de
  /// Naranjita por defecto; Marañón lo pide en gris (sus pantallas nunca son naranjas). Con otro
  /// color, la etiqueta flotante y la selección también lo usan (no el color del tema).
  final Color accent;

  /// La sugerencia se ofrece también con el campo vacío o con otra cifra (no solo al empezar a
  /// escribirla): en Abrir canal, para que se vea qué importe poner sin pistas.
  final bool offerAlways;

  /// Una línea de ayuda bajo el campo.
  final String? helper;

  final String label;
  final TextEditingController controller;

  /// Lo que se escribe al tocar la sugerencia.
  final String? suggestion;

  /// Cómo se ve la sugerencia (por ejemplo, "15 000" para 15000). Por defecto, [suggestion].
  final String? shown;
  final bool numeric;
  final Key? fieldKey;
  final VoidCallback? onChanged;

  @override
  State<SuggestField> createState() => _SuggestFieldState();
}

class _SuggestFieldState extends State<SuggestField> {
  bool get _offer {
    final s = widget.suggestion;
    final t = widget.controller.text.trim().toLowerCase();
    if (s == null) return false;
    if (widget.offerAlways) return s.toLowerCase() != t;
    if (t.isEmpty) return false;
    return s.toLowerCase().startsWith(t) && s.toLowerCase() != t;
  }

  @override
  Widget build(BuildContext context) {
    final own = widget.accent != DColors.orange;
    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: widget.fieldKey,
          controller: widget.controller,
          keyboardType: widget.numeric ? TextInputType.number : TextInputType.text,
          inputFormatters: widget.numeric ? [FilteringTextInputFormatter.digitsOnly] : null,
          style: const TextStyle(color: NjColors.text, fontSize: 17),
          cursorColor: widget.accent,
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: const TextStyle(color: NjColors.muted),
            floatingLabelStyle: own ? const TextStyle(color: NjColors.muted) : null,
            helperText: widget.helper,
            helperMaxLines: 3,
            helperStyle: const TextStyle(color: NjColors.muted, fontSize: 12.5),
            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: NjColors.muted)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: widget.accent, width: 2)),
          ),
          onChanged: (_) {
            setState(() {});
            widget.onChanged?.call();
          },
        ),
        if (_offer)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ActionChip(
              key: ValueKey('${(widget.fieldKey as ValueKey?)?.value ?? widget.label}-suggest'),
              backgroundColor: NjColors.card,
              side: BorderSide(color: widget.accent),
              label: Text(
                widget.shown ?? widget.suggestion!,
                style: const TextStyle(color: NjColors.text, fontSize: 15),
              ),
              onPressed: () {
                widget.controller
                  ..text = widget.suggestion!
                  ..selection = TextSelection.collapsed(offset: widget.suggestion!.length);
                setState(() {});
                widget.onChanged?.call();
              },
            ),
          ),
      ],
    );
    if (!own) return field;
    return TextSelectionTheme(
      data: TextSelectionThemeData(
        cursorColor: widget.accent,
        selectionColor: widget.accent.withValues(alpha: 0.35),
        selectionHandleColor: widget.accent,
      ),
      child: field,
    );
  }
}

// --- Inicio ---

/// Una fila de la lista de movimientos de la 1.3: cobros y aperturas en la cadena, y pagos de
/// Lightning, en el orden en que pasaron.
sealed class LnTimelineItem {
  const LnTimelineItem();
}

class OnChainItem extends LnTimelineItem {
  const OnChainItem(this.movement);
  final NaranjitaMovement movement;
}

class LightningItem extends LnTimelineItem {
  const LightningItem(this.payment);
  final LnPayment payment;
}

/// Movimientos de la cadena y pagos de Lightning, el más nuevo primero. Los movimientos de antes de
/// la 1.3 (sin número de orden) van al final, en su orden.
List<LnTimelineItem> lnTimeline(NaranjitaState w) {
  final items = <(int, int, LnTimelineItem)>[
    for (var i = 0; i < w.movements.length; i++) (w.movements[i].seq ?? -1, i, OnChainItem(w.movements[i])),
    for (var i = 0; i < w.lightning.payments.length; i++)
      (w.lightning.payments[i].seq, w.movements.length + i, LightningItem(w.lightning.payments[i])),
  ]..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
  return [for (final e in items.reversed) e.$3];
}

/// Inicio de Naranjita 1.3.
class LnHome extends StatelessWidget {
  const LnHome({
    super.key,
    required this.wallet,
    required this.a,
    required this.onReceive,
    required this.onPay,
    required this.onOpenChannel,
    required this.onSettings,
    required this.onMovement,
    required this.onOpenDetails,
    required this.onPayment,
    this.noBackup,
    this.guideSettings = false,
    this.guideReceive = false,
    this.guideSend = false,
    this.guideTx = false,
    this.hwCard,
    this.pendingIncoming,
    this.onOpenMempool,
    this.guideMempool = false,
    this.onSwap,
    this.guideSwap = false,
  });

  final NaranjitaState wallet;
  final NjLnActions a;
  final VoidCallback onReceive;
  final VoidCallback onPay;
  final VoidCallback onOpenChannel;
  final VoidCallback onSettings;
  final void Function(NaranjitaMovement m) onMovement;
  final void Function(NaranjitaMovement m) onOpenDetails;
  final void Function(LnPayment p) onPayment;
  final VoidCallback? noBackup;
  final bool guideSettings;
  final bool guideReceive;
  final bool guideSend;
  final bool guideTx;

  /// Naranjita 1.5: tarjeta **Cajita · solo mirar** debajo de Lightning.
  final Widget? hwCard;

  /// Naranjita 1.5: pago on-chain entrante pendiente (sin botón Acelerar).
  final int? pendingIncoming;

  /// Naranjita 1.5: acceso discreto a La Cola (`lacola.kvola`) desde el inicio.
  final VoidCallback? onOpenMempool;
  final bool guideMempool;

  /// Naranjita 1.5: botón **Cambiar** (swap explícito Lightning ↔ On-chain).
  final VoidCallback? onSwap;
  final bool guideSwap;

  @override
  Widget build(BuildContext context) {
    final w = wallet;
    // `ln_details`: el aro va en el último pago hecho (el de Tomás), aunque luego llegara un cobro.
    final lastPaid = w.lightning.payments.where((p) => !p.incoming).lastOrNull ?? w.lightning.lastPayment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (noBackup != null) NoBackupStrip(onTap: noBackup!),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
          child: Row(
            children: [
              const AppIcon('naranjita', size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  UiStrings.appNames['naranjita']!,
                  style: const TextStyle(color: NjColors.text, fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              GuideRing(
                color: NjColors.bandText,
                active: guideSettings,
                padding: const EdgeInsets.all(2),
                child: IconButton(
                  key: const ValueKey('naranjita-settings'),
                  tooltip: UiStrings.njSettings,
                  icon: const Icon(Icons.settings_outlined, color: NjColors.muted),
                  onPressed: onSettings,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 92),
            children: [
              const Text(
                UiStrings.njOnChain,
                textAlign: TextAlign.center,
                style: TextStyle(color: NjColors.muted, fontSize: 13),
              ),
              Text(
                UiStrings.sats(w.balance),
                key: ValueKey('naranjita-balance-${w.balance}'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: NjColors.text, fontSize: 30, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              LightningCard(wallet: w, a: a, onOpenChannel: onOpenChannel),
              if (hwCard != null) ...[const SizedBox(height: 10), hwCard!],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _orangeButton(
                      'naranjita-receive',
                      UiStrings.njReceive,
                      icon: Icons.south_west,
                      guide: guideReceive || a.guideReceiveLn || a.guideCreate,
                      onPressed: onReceive,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _orangeButton(
                      'nj-send',
                      UiStrings.njSend,
                      icon: Icons.north_east,
                      outlined: true,
                      guide: guideSend || a.guidePay || a.guideScan,
                      onPressed: onPay,
                    ),
                  ),
                ],
              ),
              if (onSwap != null || onOpenMempool != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (onSwap != null)
                        GuideRing(
                          color: NjColors.bandText,
                          active: guideSwap,
                          shape: BoxShape.rectangle,
                          radius: 20,
                          child: OutlinedButton.icon(
                            key: const ValueKey('nj-swap'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: NjColors.text,
                              side: const BorderSide(color: Color(0xFF4A423A)),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: onSwap,
                            icon: const Icon(Icons.swap_horiz, size: 17),
                            label: const Text(UiStrings.njSwap, style: TextStyle(fontSize: 13)),
                          ),
                        ),
                      if (onOpenMempool != null)
                        GuideRing(
                          color: NjColors.bandText,
                          active: guideMempool,
                          shape: BoxShape.rectangle,
                          radius: 20,
                          child: TextButton.icon(
                            key: const ValueKey('nj-home-mempool'),
                            style: TextButton.styleFrom(
                              foregroundColor: guideMempool ? NjColors.text : NjColors.muted,
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: onOpenMempool,
                            icon: const Icon(Icons.layers_outlined, size: 16),
                            label: const Text(UiStrings.njViewMempool, style: TextStyle(fontSize: 13)),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              if (pendingIncoming != null && pendingIncoming! > 0)
                _Row(
                  key: const ValueKey('nj-onchain-receiving-pending'),
                  icon: Icons.south_west,
                  title: '${UiStrings.njOnchainReceiving} · ${UiStrings.sats(pendingIncoming!)}',
                  status: UiStrings.njPending,
                  ok: false,
                ),
              for (final item in lnTimeline(w))
                switch (item) {
                  OnChainItem(movement: final m) when m.isChannelOpen => _Row(
                    key: ValueKey('nj-open-${m.seq}'),
                    icon: Icons.link,
                    title: '${UiStrings.njOpenChannel} · ${UiStrings.sats(w.channelOf(m)?.capacity ?? -m.sats)}',
                    subtitle: [
                      if (w.channelOf(m) case final c?) UiStrings.njOpenFeeOf(c.openFee),
                      if (m.height != null) UiStrings.njInBlock(m.height!),
                    ].join('\n'),
                    status: m.confirmed ? UiStrings.njConfirmed : UiStrings.njPending,
                    ok: m.confirmed,
                    onTap: () => onOpenDetails(m),
                  ),
                  OnChainItem(movement: final m) => GuideRing(
                    color: NjColors.bandText,
                    active: guideTx && m == w.lastConfirmed,
                    shape: BoxShape.rectangle,
                    radius: 12,
                    child: _Row(
                      key: m.height == null ? null : ValueKey('naranjita-movement-${m.height}'),
                      icon: Icons.south_west,
                      title: '${UiStrings.njReceived} · ${UiStrings.sats(m.sats)}',
                      subtitle: m.height == null ? null : UiStrings.njInBlock(m.height!),
                      status: m.confirmed ? UiStrings.njConfirmed : UiStrings.njPending,
                      ok: m.confirmed,
                      onTap: m.confirmed && m.height != null ? () => onMovement(m) : null,
                    ),
                  ),
                  LightningItem(payment: final p) => GuideRing(
                    color: NjColors.bandText,
                    active: a.guideDetails && p == lastPaid,
                    shape: BoxShape.rectangle,
                    radius: 12,
                    child: p.hold != null
                        // Pago retenido (capítulo 6): candado gris y el texto de `naranjita.hold`.
                        ? _Row(
                            key: ValueKey('nj-hold-${p.seq}-${p.hold}'),
                            icon: p.held ? Icons.lock_outline : Icons.bolt,
                            iconColor: NjColors.muted,
                            title: '${UiStrings.sats(p.sats + p.fee)} · ${p.note}',
                            subtitle: a.hold?[p.hold == LnHold.held ? 'pending' : p.hold!] ?? '',
                            status: null,
                            onTap: () => onPayment(p),
                          )
                        : _Row(
                            key: ValueKey('nj-ln-${p.seq}'),
                            icon: Icons.bolt,
                            iconColor: NjColors.muted,
                            title:
                                '${p.incoming ? UiStrings.njReceived : UiStrings.njPaid} · ${UiStrings.sats(p.sats)}',
                            subtitle: p.toAddress
                                ? UiStrings.njToAddress
                                : p.note.isEmpty
                                ? UiStrings.njLightning
                                : '${UiStrings.njLightning} · ${p.note}',
                            status: p.incoming ? UiStrings.njReceived : UiStrings.njPaid,
                            ok: true,
                            onTap: () => onPayment(p),
                          ),
                  ),
                },
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.status,
    this.ok = false,
    this.onTap,
    this.iconColor = DColors.orange,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final String? status;
  final bool ok;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: NjColors.card,
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor),
      title: Text(UiStrings.keepUnit(title), style: const TextStyle(color: NjColors.text, fontSize: 15)),
      // Hasta dos renglones: "comisión 200" y "En el bloque 7 015" van cada uno en el suyo.
      subtitle: subtitle == null || subtitle!.isEmpty
          ? null
          : Text(
              UiStrings.keepUnit(subtitle!),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: NjColors.muted, fontSize: 13),
            ),
      trailing: status == null
          ? null
          : Text(
              status!,
              style: TextStyle(
                color: ok ? NjColors.ok : NjColors.bandText,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
    ),
  );
}

/// La tarjeta Lightning del inicio: sin canal, el cubo vacío y **Abrir canal**; con canal, el cubo
/// y lo que puedes enviar y recibir. Un cobro que no cupo no deja tarjeta: en la vida real, quien ve
/// el fallo es quien paga (decidido por la persona, 9 dic 2026); aquí lo cuenta el cubo lleno.
class LightningCard extends StatelessWidget {
  const LightningCard({super.key, required this.wallet, required this.a, required this.onOpenChannel});

  final NaranjitaState wallet;
  final NjLnActions a;
  final VoidCallback onOpenChannel;

  @override
  Widget build(BuildContext context) {
    final c = wallet.channel;
    return Container(
      key: const ValueKey('nj-ln-card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: NjColors.card, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.bolt, color: DColors.orange, size: 20),
              SizedBox(width: 6),
              Text(
                UiStrings.njLightning,
                style: TextStyle(color: NjColors.text, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (c == null)
            Row(
              children: [
                const SatsBucket(key: ValueKey('nj-bucket-empty'), capacity: 1, fill: 0, width: 60, height: 70),
                const SizedBox(width: 16),
                Expanded(
                  child: _orangeButton(
                    'nj-open-channel',
                    UiStrings.njOpenChannel,
                    onPressed: onOpenChannel,
                    guide: a.guideOpen,
                  ),
                ),
              ],
            )
          else
            ChannelSummary(channel: c, peer: a.peer, held: wallet.lightning.held, heldLabel: a.hold?['balance']),
        ],
      ),
    );
  }
}

/// El cubo de un canal con "Puedes enviar" y "Puedes recibir" al lado (y, debajo, quién tiene lo
/// del otro lado). Pendiente de su bloque: el cubo con trazo discontinuo y "Esperando un bloque".
class ChannelSummary extends StatelessWidget {
  const ChannelSummary({
    super.key,
    required this.channel,
    this.peer = '',
    this.fillFrom,
    this.bucketHeight = 84,
    this.held = 0,
    this.heldLabel,
  });

  /// Lo retenido por un pago a una factura retenida: "Puedes enviar" baja en esa cantidad y sale
  /// aparte, "Retenidos: N". El cubo no cambia (script.md §2.5).
  final int held;
  final String? heldLabel;

  final LnChannel channel;
  final String peer;
  final int? fillFrom;
  final double bucketHeight;

  @override
  Widget build(BuildContext context) {
    final c = channel;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SatsBucket(
          key: const ValueKey('nj-bucket'),
          capacity: c.capacity,
          fill: c.local,
          fillFrom: fillFrom,
          height: bucketHeight,
          width: bucketHeight * 0.85,
          dashed: c.pending,
          semanticLabel:
              '${UiStrings.njCanSend}: ${UiStrings.sats(c.local)}. ${UiStrings.njCanReceive}: ${UiStrings.sats(c.remote)}.',
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(UiStrings.njCanSend, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
              Text(
                UiStrings.sats(c.local - held),
                key: ValueKey('nj-can-send-${c.local - held}'),
                style: const TextStyle(color: DColors.orange, fontSize: 19, fontWeight: FontWeight.w700),
              ),
              if (held > 0)
                Row(
                  key: ValueKey('nj-held-$held'),
                  children: [
                    const Icon(Icons.lock_outline, size: 14, color: NjColors.muted),
                    const SizedBox(width: 4),
                    Text(
                      '${heldLabel ?? ''}: ${UiStrings.groupThousands(held)}',
                      style: const TextStyle(color: NjColors.muted, fontSize: 12.5),
                    ),
                  ],
                ),
              const SizedBox(height: 6),
              const Text(UiStrings.njCanReceive, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
              Text(
                UiStrings.sats(c.remote),
                key: ValueKey('nj-can-receive-${c.remote}'),
                style: const TextStyle(color: NjColors.text, fontSize: 17, fontWeight: FontWeight.w600),
              ),
              if (peer.isNotEmpty)
                Text(UiStrings.njHeldBy(peer), style: const TextStyle(color: NjColors.muted, fontSize: 11.5)),
              if (c.pending) ...[
                const SizedBox(height: 6),
                const Text(
                  UiStrings.njWaitingBlock,
                  key: ValueKey('nj-channel-pending'),
                  style: TextStyle(color: NjColors.bandText, fontSize: 12.5, height: 1.3),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// --- Abrir canal ---

class OpenChannelScreen extends StatefulWidget {
  const OpenChannelScreen({
    super.key,
    required this.wallet,
    required this.a,
    required this.onBack,
    required this.onOpened,
  });

  final NaranjitaState wallet;
  final NjLnActions a;
  final VoidCallback onBack;
  final VoidCallback onOpened;

  @override
  State<OpenChannelScreen> createState() => _OpenChannelScreenState();
}

class _OpenChannelScreenState extends State<OpenChannelScreen> {
  final _amount = TextEditingController();
  late String _fee = widget.a.fees.containsKey('normal') ? 'normal' : widget.a.fees.keys.first;
  LnError? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _value => int.tryParse(_amount.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final fees = widget.a.fees;
    final fee = fees[_fee] ?? defaultOpenFee;
    final cap = _value > fee ? _value - fee : 0;
    // Lo que se sugiere: lo que espera el guion o, sin guion, todo lo de la cadena.
    final balance = widget.wallet.balance;
    final s = widget.a.suggestOpen ?? (balance > fee ? balance : null);
    final empty = _amount.text.trim().isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njOpenChannel, onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              if (widget.a.peer.isNotEmpty)
                Text(
                  UiStrings.njWith(widget.a.peer),
                  key: const ValueKey('nj-open-peer'),
                  style: const TextStyle(color: NjColors.text, fontSize: 15.5),
                ),
              const SizedBox(height: 4),
              Text(
                UiStrings.njOpenAvailable(widget.wallet.balance),
                style: const TextStyle(color: NjColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 4),
              SuggestField(
                fieldKey: const ValueKey('nj-open-amount'),
                label: UiStrings.njOpenAmount,
                controller: _amount,
                numeric: true,
                suggestion: s?.toString(),
                shown: s == null
                    ? null
                    : s == balance
                    ? UiStrings.njOpenAll(UiStrings.groupThousands(s))
                    : UiStrings.groupThousands(s),
                offerAlways: true,
                helper: UiStrings.njOpenAmountHelp,
                onChanged: () => setState(() => _error = null),
              ),
              const SizedBox(height: 14),
              const Text(UiStrings.njOpenFee, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final k in const ['low', 'normal', 'high'])
                    if (fees[k] != null)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _FeeOption(
                            key: ValueKey('nj-fee-$k'),
                            name: UiStrings.njFeeNames[k]!,
                            sats: fees[k]!,
                            speed: UiStrings.njFeeSpeeds[k]!,
                            selected: _fee == k,
                            onTap: () => setState(() {
                              _fee = k;
                              _error = null;
                            }),
                          ),
                        ),
                      ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  SatsBucket(capacity: cap == 0 ? 1 : cap, fill: cap, width: 52, height: 62, dashed: true),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _Field(
                      UiStrings.njChannelWillHave,
                      // Sin importe, "—": "0 sats" parecía que el canal iba a quedar vacío.
                      empty ? UiStrings.njChannelWillHaveEmpty : UiStrings.sats(cap),
                      valueKey: ValueKey(empty ? 'nj-open-cap-none' : 'nj-open-cap-$cap'),
                      strong: true,
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  lnErrorText(_error!),
                  key: ValueKey('nj-ln-error-${_error!.name}'),
                  style: const TextStyle(color: Color(0xFFD9897F), fontSize: 14),
                ),
              ],
              const SizedBox(height: 16),
              _orangeButton(
                'nj-open-confirm',
                UiStrings.open,
                guide: widget.a.guideOpen,
                onPressed: _value <= 0
                    ? null
                    : () {
                        final e = widget.a.openChannel(_value, _fee);
                        if (e == null && widget.wallet.channel != null) {
                          widget.onOpened();
                        } else if (e != null) {
                          setState(() => _error = e);
                        }
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Una de las tres comisiones de la cadena: nombre, cifra y si es más lenta o más rápida.
class _FeeOption extends StatelessWidget {
  const _FeeOption({
    super.key,
    required this.name,
    required this.sats,
    required this.speed,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int sats;
  final String speed;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? const Color(0xFF3A2A16) : NjColors.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: selected ? DColors.orange : const Color(0xFF3A332C), width: selected ? 2 : 1),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          children: [
            Text(
              name,
              style: const TextStyle(color: NjColors.text, fontSize: 14.5, fontWeight: FontWeight.w600),
            ),
            Text(UiStrings.sats(sats), style: const TextStyle(color: NjColors.text, fontSize: 13)),
            Text(speed, style: const TextStyle(color: NjColors.muted, fontSize: 11.5)),
          ],
        ),
      ),
    ),
  );
}

// --- Recibir ---

/// Recibir en la 1.3: **On-chain** (la dirección, como antes) o **Lightning**.
class ReceiveChoice extends StatelessWidget {
  const ReceiveChoice({
    super.key,
    required this.onBack,
    required this.onChain,
    required this.onLightning,
    this.guideChain = false,
    this.guideLightning = false,
  });

  final VoidCallback onBack;
  final VoidCallback onChain;
  final VoidCallback onLightning;
  final bool guideChain;
  final bool guideLightning;

  @override
  Widget build(BuildContext context) => _Choice(
    title: UiStrings.njReceive,
    onBack: onBack,
    options: [
      ('nj-receive-chain', Icons.link, UiStrings.njByChain, UiStrings.njByChainSub, onChain, guideChain),
      ('nj-receive-ln', Icons.bolt, UiStrings.njByLightning, UiStrings.njByLightningSub, onLightning, guideLightning),
    ],
  );
}

/// Enviar en la 1.3 y 1.5: las mismas dos opciones que Recibir. En la 1.3–1.4, **On-chain** sale
/// en gris ("Llega en una versión próxima"); en la 1.5, [onChain] lo activa con "Por la cadena, a
/// una dirección.".
class SendChoice extends StatelessWidget {
  const SendChoice({
    super.key,
    required this.onBack,
    required this.onLightning,
    this.onChain,
    this.guideChain = false,
    this.guideLightning = false,
  });

  final VoidCallback onBack;
  final VoidCallback onLightning;
  final VoidCallback? onChain;
  final bool guideChain;
  final bool guideLightning;

  @override
  Widget build(BuildContext context) => _Choice(
    title: UiStrings.njSend,
    onBack: onBack,
    options: [
      (
        'nj-send-chain',
        Icons.link,
        UiStrings.njByChain,
        onChain == null ? UiStrings.njSendLater : UiStrings.njSendChainSub,
        onChain,
        guideChain,
      ),
      ('nj-send-ln', Icons.bolt, UiStrings.njByLightning, UiStrings.njByLightningSub, onLightning, guideLightning),
    ],
  );
}

class _Choice extends StatelessWidget {
  const _Choice({required this.title, required this.onBack, required this.options});

  final String title;
  final VoidCallback onBack;

  /// Clave, icono, nombre, texto de debajo, al tocar (null: en gris, no se puede tocar) y guía.
  final List<(String, IconData, String, String?, VoidCallback?, bool)> options;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NjBar(title: title, onBack: onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            for (final (key, icon, label, sub, onTap, guide) in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GuideRing(
                  color: NjColors.bandText,
                  active: guide,
                  shape: BoxShape.rectangle,
                  radius: 12,
                  child: Card(
                    color: NjColors.card,
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      key: ValueKey(key),
                      enabled: onTap != null,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: Icon(icon, color: onTap == null ? NjColors.muted : DColors.orange, size: 28),
                      title: Text(
                        label,
                        style: TextStyle(color: onTap == null ? NjColors.muted : NjColors.text, fontSize: 16),
                      ),
                      subtitle: sub == null ? null : Text(sub, style: const TextStyle(color: NjColors.muted)),
                      trailing: onTap == null ? null : const Icon(Icons.chevron_right, color: NjColors.muted),
                      onTap: onTap,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Recibir › Lightning: importe y nota → **Crear factura**.
class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({
    super.key,
    required this.a,
    required this.onBack,
    required this.onCreated,
    this.channel,
    this.top,
  });

  final NjLnActions a;

  /// 1.4: la tarjeta **Tu dirección Lightning**, arriba; debajo, "O con una factura".
  final Widget? top;

  /// El canal: su cubo pequeño arriba, con "Puedes recibir" a la vista.
  final LnChannel? channel;
  final VoidCallback onBack;
  final void Function(LnInvoice inv) onCreated;

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _value => int.tryParse(_amount.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.a.suggestAmount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njReceiveLnTitle, onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              if (widget.top != null) ...[
                widget.top!,
                const SizedBox(height: 16),
                const Text(
                  UiStrings.njOrInvoice,
                  style: TextStyle(color: NjColors.text, fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
              ],
              if (widget.channel case final c?)
                Row(
                  children: [
                    SatsBucket(
                      capacity: c.capacity,
                      fill: c.local,
                      width: 40,
                      height: 48,
                      handle: false,
                      dashed: c.pending,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${UiStrings.njCanReceive}: ${UiStrings.sats(c.remote)}',
                        key: ValueKey('nj-invoice-room-${c.remote}'),
                        style: const TextStyle(color: NjColors.text, fontSize: 15),
                      ),
                    ),
                  ],
                ),
              SuggestField(
                fieldKey: const ValueKey('nj-invoice-amount'),
                label: UiStrings.njAmount,
                controller: _amount,
                numeric: true,
                suggestion: s?.toString(),
                shown: s == null ? null : UiStrings.groupThousands(s),
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 10),
              SuggestField(
                fieldKey: const ValueKey('nj-invoice-note'),
                label: UiStrings.njNote,
                controller: _note,
                suggestion: widget.a.suggestNote,
              ),
              const SizedBox(height: 22),
              _orangeButton(
                'nj-create-invoice',
                UiStrings.njCreateInvoice,
                guide: widget.a.guideCreate,
                onPressed: _value <= 0
                    ? null
                    : () {
                        final note = _note.text.trim().isEmpty ? (widget.a.suggestNote ?? '') : _note.text.trim();
                        final inv = widget.a.createInvoice(_value, note);
                        if (inv != null) widget.onCreated(inv);
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// El corazón de una factura: el QR, el importe y la nota. Lo usan [InvoiceScreen] y [InvoiceFace].
class InvoiceSummary extends StatelessWidget {
  const InvoiceSummary({
    super.key,
    required this.code,
    required this.sats,
    this.note = '',
    this.qrSize = 190,
    this.qrKey,
    this.satsKey = const ValueKey('nj-invoice-sats'),
  });

  final String code;
  final int sats;
  final String note;
  final double qrSize;
  final Key? qrKey;
  final Key? satsKey;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: ClipRRect(
          key: qrKey,
          borderRadius: BorderRadius.circular(8),
          child: QrView(code.toUpperCase(), size: qrSize),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        UiStrings.sats(sats),
        key: satsKey,
        textAlign: TextAlign.center,
        style: const TextStyle(color: NjColors.text, fontSize: 22, fontWeight: FontWeight.w700),
      ),
      if (note.isNotEmpty)
        Text(
          note,
          textAlign: TextAlign.center,
          style: const TextStyle(color: NjColors.muted, fontSize: 14.5),
        ),
    ],
  );
}

/// La factura de otra persona vista en la pantalla de su teléfono (viñeta del capítulo 4, la de
/// Tomás): la cabecera de Naranjita, el QR, el importe y la nota; con [received], la marca de
/// visto y "Recibidos …". Llena el tamaño que le den: se compone a un ancho fijo de diseño y se
/// escala, para que se lea igual en cualquier pantalla del dibujo.
class InvoiceFace extends StatelessWidget {
  const InvoiceFace({super.key, required this.code, required this.sats, this.note = '', this.received = false});

  final String code;
  final int sats;
  final String note;
  final bool received;

  /// Ancho de diseño (puntos lógicos antes de escalar).
  static const designWidth = 220.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.hasBoundedWidth ? c.maxWidth : designWidth;
        final h = c.hasBoundedHeight ? c.maxHeight : designWidth * 1.8;
        if (w <= 0 || h <= 0) return const SizedBox.shrink();
        final dh = h * designWidth / w;
        final body = received
            ? Column(
                key: const ValueKey('nj-face-received'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: DColors.orange, size: 96),
                  const SizedBox(height: 10),
                  Text(
                    UiStrings.njInvoiceReceived(sats),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: NjColors.text, fontSize: 21, fontWeight: FontWeight.w700),
                  ),
                ],
              )
            : InvoiceSummary(
                code: code,
                sats: sats,
                note: note,
                qrSize: designWidth - 36,
                qrKey: const ValueKey('comic-invoice-qr'),
                satsKey: const ValueKey('nj-face-sats'),
              );
        return ColoredBox(
          color: NjColors.bg,
          child: FittedBox(
            fit: BoxFit.fill, // Misma proporción: solo escala.
            child: SizedBox(
              width: designWidth,
              height: dh,
              child: Column(
                children: [
                  Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    color: NjColors.card,
                    child: const Row(
                      children: [
                        AppIcon('naranjita', size: 22),
                        SizedBox(width: 8),
                        Text(
                          UiStrings.njInvoice,
                          style: TextStyle(color: NjColors.text, fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(width: designWidth - 20, child: body),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// La factura creada: QR, importe, nota, el texto con el final resaltado, **Copiar** y la caducidad.
class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen({super.key, required this.invoice, required this.a, required this.onBack});

  final LnInvoice invoice;
  final NjLnActions a;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NjBar(title: UiStrings.njInvoice, onBack: onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            InvoiceSummary(code: invoice.code, sats: invoice.sats, note: invoice.note),
            const SizedBox(height: 12),
            InvoiceText(invoice.code, key: const ValueKey('nj-invoice-code')),
            const SizedBox(height: 6),
            const Text(UiStrings.njCheckEnd, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
            const SizedBox(height: 14),
            _orangeButton(
              'nj-copy-invoice',
              UiStrings.njCopy,
              icon: Icons.copy,
              guide: a.guideCopy,
              onPressed: () {
                a.copyInvoice(invoice.code);
                ScaffoldMessenger.maybeOf(context)
                  ?..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(duration: Duration(milliseconds: 1200), content: Text(UiStrings.njInvoiceCopied)),
                  );
              },
            ),
            const SizedBox(height: 8),
            const Text(
              UiStrings.njExpires,
              textAlign: TextAlign.center,
              style: TextStyle(color: NjColors.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    ],
  );
}

// --- Pagar ---

/// Enviar › Lightning: **Escanear** o **Pegar factura**.
class PayScreen extends StatefulWidget {
  const PayScreen({super.key, required this.a, required this.onBack, required this.onScan, required this.onCode});

  final NjLnActions a;
  final VoidCallback onBack;
  final VoidCallback onScan;
  final void Function(String code) onCode;

  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NjBar(title: UiStrings.njSendLnTitle, onBack: widget.onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          children: [
            _orangeButton(
              'nj-scan',
              UiStrings.njScan,
              icon: Icons.qr_code_scanner,
              guide: widget.a.guideScan,
              onPressed: widget.onScan,
            ),
            const SizedBox(height: 22),
            TextField(
              key: const ValueKey('nj-paste-field'),
              controller: _code,
              minLines: 2,
              maxLines: 4,
              style: const TextStyle(color: NjColors.text, fontFamily: 'monospace', fontSize: 13),
              cursorColor: DColors.orange,
              decoration: InputDecoration(
                hintText: UiStrings.njPasteHint,
                hintStyle: const TextStyle(color: NjColors.muted),
                filled: true,
                fillColor: NjColors.card,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                suffixIcon: IconButton(
                  key: const ValueKey('nj-paste'),
                  tooltip: UiStrings.njPasteInvoice,
                  icon: const Icon(Icons.content_paste, color: NjColors.muted),
                  onPressed: () {
                    final t = widget.a.paste();
                    if (t != null) setState(() => _code.text = t);
                  },
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            _orangeButton(
              'nj-paste-continue',
              UiStrings.njPasteInvoice,
              outlined: true,
              guide: widget.a.guidePay,
              onPressed: _code.text.trim().isEmpty && widget.a.paste() == null
                  ? null
                  : () {
                      final text = _code.text.trim().isEmpty ? (widget.a.paste() ?? '') : _code.text;
                      if (text.trim().isEmpty) return;
                      if (_code.text.trim().isEmpty) setState(() => _code.text = text);
                      widget.onCode(text);
                    },
            ),
          ],
        ),
      ),
    ],
  );
}

/// La cámara de Naranjita, dentro de la historia: el visor con el código que tiene delante (la
/// última factura de otra persona) y **Leer el código**. No usa la cámara del teléfono.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key, required this.wallet, required this.a, required this.onBack, required this.onRead});

  final NaranjitaState wallet;
  final NjLnActions a;
  final VoidCallback onBack;
  final void Function(String code) onRead;

  @override
  Widget build(BuildContext context) {
    final target = wallet.lightning.lastToPay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njScan, onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Center(
                child: Container(
                  key: const ValueKey('nj-viewfinder'),
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DColors.orange, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: target == null
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            UiStrings.njScanNothing,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: NjColors.muted),
                          ),
                        )
                      : Opacity(opacity: 0.85, child: QrView(target.code.toUpperCase(), size: 180)),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                UiStrings.njScanAim,
                textAlign: TextAlign.center,
                style: TextStyle(color: NjColors.muted, fontSize: 14),
              ),
              const SizedBox(height: 18),
              _orangeButton(
                'nj-scan-read',
                UiStrings.njScanRead,
                guide: a.guideScan,
                onPressed: target == null
                    ? null
                    : () {
                        final code = a.scan();
                        if (code != null) onRead(code);
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Resumen antes de pagar: importe, nota, a quién, comisión y el aviso del subsidio.
class PaySummaryScreen extends StatelessWidget {
  const PaySummaryScreen({
    super.key,
    required this.wallet,
    required this.code,
    required this.a,
    required this.onBack,
    required this.onPaid,
  });

  final NaranjitaState wallet;
  final String code;
  final NjLnActions a;
  final VoidCallback onBack;
  final void Function(LnPayment p, int before) onPaid;

  @override
  Widget build(BuildContext context) {
    final inv = wallet.lightning.find(code);
    final dec = decodeInvoice(code);
    final error = a.checkPay(code);
    final sats = inv?.sats ?? dec.sats;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njSummary, onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              if (sats != null)
                Text(
                  UiStrings.sats(sats),
                  key: const ValueKey('nj-summary-sats'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: NjColors.text, fontSize: 28, fontWeight: FontWeight.w700),
                ),
              const SizedBox(height: 8),
              if ((inv?.note ?? dec.note)?.isNotEmpty ?? false) _Field(UiStrings.njNote, inv?.note ?? dec.note!),
              if (inv?.from != null) _Field(UiStrings.njTo, inv!.from!),
              if (inv != null) ...[
                _Field(UiStrings.njFee, UiStrings.sats(inv.fee), valueKey: ValueKey('nj-summary-fee-${inv.fee}')),
                if (inv.fee == 0 && a.feeNote != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 6),
                    child: Text(
                      a.feeNote!,
                      key: const ValueKey('nj-fee-note'),
                      style: const TextStyle(color: NjColors.muted, fontSize: 12.5, height: 1.35),
                    ),
                  ),
              ],
              if (wallet.channel != null) _Field(UiStrings.njCanSend, UiStrings.sats(wallet.lightning.sendable)),
              if (inv?.hold == true)
                Container(
                  key: const ValueKey('nj-hold-note'),
                  margin: const EdgeInsets.only(top: 10, bottom: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: NjColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DColors.orange.withValues(alpha: 0.45)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 18, color: DColors.orange),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          UiStrings.njHoldNote,
                          style: TextStyle(color: NjColors.text, fontSize: 13, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(
                  lnErrorText(error),
                  key: ValueKey('nj-ln-error-${error.name}'),
                  style: const TextStyle(color: Color(0xFFD9897F), fontSize: 14.5),
                ),
              ],
              const SizedBox(height: 18),
              _orangeButton(
                'nj-pay-confirm',
                UiStrings.njPay,
                guide: a.guidePayConfirm,
                onPressed: error != null
                    ? null
                    : () {
                        final before = wallet.lightning.sendable;
                        if (a.payInvoice(code) == null) onPaid(wallet.lightning.lastPayment!, before);
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// **Pagado**: la marca aparece en menos de un segundo y el agua del cubo baja.
class PaidScreen extends StatelessWidget {
  const PaidScreen({
    super.key,
    required this.wallet,
    required this.payment,
    required this.before,
    required this.onDone,
    required this.onDetails,
    this.guideDetails = false,
  });

  final NaranjitaState wallet;
  final LnPayment payment;

  /// Lo que podías enviar antes de pagar (de ahí baja el agua).
  final int before;
  final VoidCallback onDone;
  final VoidCallback onDetails;
  final bool guideDetails;

  @override
  Widget build(BuildContext context) {
    final noAnim = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final c = wallet.channel;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: noAnim ? Duration.zero : const Duration(milliseconds: 450),
          curve: Curves.easeOutBack,
          builder: (context, t, child) => Transform.scale(scale: t, child: child),
          child: const Icon(Icons.check_circle, key: ValueKey('nj-paid-check'), color: NjColors.ok, size: 72),
        ),
        const SizedBox(height: 10),
        const Text(
          UiStrings.njPaid,
          key: ValueKey('nj-paid'),
          textAlign: TextAlign.center,
          style: TextStyle(color: NjColors.text, fontSize: 24, fontWeight: FontWeight.w700),
        ),
        Text(
          UiStrings.sats(payment.sats),
          textAlign: TextAlign.center,
          style: const TextStyle(color: NjColors.muted, fontSize: 16),
        ),
        const SizedBox(height: 20),
        if (c != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: NjColors.card, borderRadius: BorderRadius.circular(14)),
            child: ChannelSummary(channel: c, fillFrom: before),
          ),
        const SizedBox(height: 20),
        _orangeButton(
          'nj-paid-details',
          UiStrings.njSeeDetails,
          outlined: true,
          guide: guideDetails,
          onPressed: onDetails,
        ),
        const SizedBox(height: 10),
        _orangeButton('nj-paid-done', UiStrings.njDone, onPressed: onDone),
      ],
    );
  }
}

// --- Detalles ---

/// Detalle de un pago Lightning: sin bloque.
class LnPaymentDetails extends StatelessWidget {
  const LnPaymentDetails({super.key, required this.payment, required this.onBack, this.today});

  final LnPayment payment;
  final VoidCallback onBack;
  final int? today;

  @override
  Widget build(BuildContext context) {
    final p = payment;
    final date = movementDate(NaranjitaMovement(p.sats, day: p.day, clock: p.clock), today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njDetails, onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              Text(
                p.toAddress
                    ? '${UiStrings.njReceivedToAddress} · ${UiStrings.sats(p.sats)}'
                    : '${p.incoming ? UiStrings.njReceivedLn : UiStrings.njPaidLn} · ${UiStrings.sats(p.sats)}',
                key: p.toAddress ? const ValueKey('nj-ln-details-address') : null,
                style: const TextStyle(color: NjColors.text, fontSize: 20, fontWeight: FontWeight.w700),
              ),
              if (p.toAddress)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    UiStrings.njAddressNewInvoice,
                    style: TextStyle(color: NjColors.muted, fontSize: 14, height: 1.35),
                  ),
                ),
              _Field(UiStrings.njStatus, p.incoming ? UiStrings.njReceived : UiStrings.njPaid),
              if (p.peer != null) _Field(UiStrings.njTo, p.peer!),
              if (p.note.isNotEmpty) _Field(UiStrings.njNote, p.note),
              if (!p.incoming) _Field(UiStrings.njFee, UiStrings.sats(p.fee)),
              if (date.isNotEmpty) _Field(UiStrings.njDate, date),
              const _Field(UiStrings.njBlock, UiStrings.njNoBlock, valueKey: ValueKey('nj-ln-no-block'), strong: true),
              const SizedBox(height: 4),
              const Text(UiStrings.njInvoice, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
              const SizedBox(height: 2),
              InvoiceText(p.invoice, fontSize: 11.5),
            ],
          ),
        ),
      ],
    );
  }
}

/// Detalle de la apertura del canal: está en la cadena (Pendiente o en su bloque).
class OpenChannelDetails extends StatelessWidget {
  const OpenChannelDetails({
    super.key,
    required this.wallet,
    required this.movement,
    required this.onBack,
    this.today,
    this.peer = '',
  });

  final String peer;

  final NaranjitaState wallet;
  final NaranjitaMovement movement;
  final VoidCallback onBack;
  final int? today;

  @override
  Widget build(BuildContext context) {
    final m = movement;
    final c = wallet.lightning.channels.where((c) => c.seq == m.seq).firstOrNull;
    final date = movementDate(m, today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njDetails, onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              Text(
                '${UiStrings.njOpenChannel} · ${UiStrings.sats(c?.capacity ?? -m.sats)}',
                style: const TextStyle(color: NjColors.text, fontSize: 20, fontWeight: FontWeight.w700),
              ),
              _Field(
                UiStrings.njStatus,
                m.confirmed ? UiStrings.njConfirmed : UiStrings.njPending,
                valueKey: ValueKey('nj-open-status-${m.confirmed}'),
              ),
              if (peer.isNotEmpty) _Field(UiStrings.njTo, peer),
              if (c != null) ...[
                _Field(UiStrings.njOpenFee, UiStrings.sats(c.openFee)),
                _Field(UiStrings.njCapacity, UiStrings.sats(c.capacity)),
              ],
              if (date.isNotEmpty) _Field(UiStrings.njDate, date),
              if (m.height != null) ...[
                _Field(
                  UiStrings.njBlock,
                  UiStrings.groupThousands(m.height!),
                  valueKey: const ValueKey('nj-open-block'),
                ),
                _Field(UiStrings.njConfirmations, UiStrings.groupThousands(wallet.confirmations(m))),
              ],
              _Field(UiStrings.njTxid, groupsOf4(wallet.txid(m)), mono: true),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ajustes › **Canales** (solo lectura): el canal con el nodo de Naranjita y su cubo.
class ChannelsSection extends StatelessWidget {
  const ChannelsSection({super.key, required this.wallet, this.peer = ''});

  final NaranjitaState wallet;
  final String peer;

  @override
  Widget build(BuildContext context) {
    final c = wallet.channel;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: c == null
          ? const SatsBucket(capacity: 1, fill: 0, width: 46, height: 54)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${peer.isEmpty ? UiStrings.njNodeTitle : peer} · ${UiStrings.sats(c.capacity)}',
                  key: const ValueKey('nj-settings-channel'),
                  style: const TextStyle(color: NjColors.text, fontSize: 15),
                ),
                const SizedBox(height: 8),
                ChannelSummary(channel: c, peer: peer, bucketHeight: 64),
              ],
            ),
    );
  }
}
