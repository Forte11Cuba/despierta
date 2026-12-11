// "Las pruebas" (script.md §12.13): Mostrón › Chat › Disputas, un chat aparte entre el jugador y el
// árbitro (avatar: su seña con `arbiter`, o una balanza gris). Compartir la clave del chat (el botón
// de la llave de la cabecera), adjuntar la prueba que sale del banco, escribir y esperar el fallo. Con la interfaz de Mostrón. Lógica en dispute_game.dart.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../bitcoin_apps/mostron/mostron_app.dart' show MoColors;
import '../../engine/model.dart';
import '../../phone/comic_view.dart' show ThoughtCloud;
import '../../phone/guide_ring.dart';
import '../../phone/theme.dart' show DColors;
import '../../phone/ui_strings.dart';
import '../../phone/apps/barter_chat_view.dart' show SignAvatar;
import 'dispute_game.dart';

class DisputeView extends StatefulWidget {
  const DisputeView({
    super.key,
    required this.spec,
    required this.text,
    required this.onResult,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
    this.historyPreview,
    this.receiptPreview,
    this.holdCanceled,
    this.hintSign,
  });

  /// `hint_sign` (script.md §6.1): la seña de quien da las pistas, junto a la pista.
  final String? hintSign;

  final DisputeSpec spec;
  final String Function(GText) text;

  /// El fallo (`cancel` o `settle`): el motor devuelve o paga lo retenido.
  final void Function(String result) onResult;
  final VoidCallback onComplete;
  final List<String> initialLog;
  final void Function(List<String>)? onLog;

  /// Miniatura de la prueba que se adjunta: tu Historial de TuZona (la pinta el teléfono).
  final Widget? historyPreview;
  final Widget? receiptPreview;

  /// `naranjita.hold.canceled`, para el aviso de Naranjita tras cancelar.
  final String? holdCanceled;

  @override
  State<DisputeView> createState() => _DisputeViewState();
}

class _DisputeViewState extends State<DisputeView> {
  late final DisputeGame g = DisputeGame.replay(widget.spec, widget.initialLog);
  Timer? _arrive;
  Timer? _hintTimer;
  bool _hint = false;

  @override
  void initState() {
    super.initState();
    _watch();
  }

  @override
  void dispose() {
    _arrive?.cancel();
    _hintTimer?.cancel();
    super.dispose();
  }

  /// "Esperando que se asigne un árbitro" dura ≈ 1 s (respuesta de la interfaz).
  void _watch() {
    if (g.result != null) widget.onResult(g.result!);
    if (g.waiting) {
      _arrive ??= Timer(const Duration(seconds: 1), () {
        _arrive = null;
        if (mounted) _do(g.arrive);
      });
    }
    _hintTimer?.cancel();
    _hint = false;
    _hintTimer = Timer(const Duration(seconds: 15), () {
      if (mounted) setState(() => _hint = true);
    });
  }

  void _do(void Function() f) {
    setState(f);
    widget.onLog?.call(List.of(g.log));
    _watch();
    if (g.finished) widget.onComplete();
  }

  Future<void> _attachSheet() async {
    final opts = g.step!.options;
    final i = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: MoColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Text(
                widget.text(widget.spec.labels['attach'] ?? const GText.plain(UiStrings.moAttach)),
                style: const TextStyle(color: MoColors.text, fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
            for (var i = 0; i < opts.length; i++)
              ListTile(
                key: ValueKey('dp-option-${opts[i].id}'),
                leading: const Icon(Icons.image_outlined, color: MoColors.limeSoft),
                title: Text(widget.text(opts[i].text), style: const TextStyle(color: MoColors.text)),
                onTap: () => Navigator.of(context).pop(i),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
    if (i != null) _do(() => g.attach(i));
  }

  /// La hoja de confirmación de `share_key`: Cancelar (o cerrarla) da el pensamiento `refuse`.
  Future<void> _keySheet() async {
    if (!g.canShareKey) return; // Antes del paso, o ya compartida: no pasa nada.
    final k = g.step!.shareKey!;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: MoColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.text(k.title),
                key: const ValueKey('dp-key-title'),
                style: const TextStyle(color: MoColors.text, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(widget.text(k.body), style: const TextStyle(color: MoColors.text2, height: 1.45)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('dp-key-cancel'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: MoColors.text,
                        side: const BorderSide(color: MoColors.muted),
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text(UiStrings.moCancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('dp-key-confirm'),
                      style: FilledButton.styleFrom(
                        backgroundColor: MoColors.lime,
                        foregroundColor: MoColors.ink,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(widget.text(k.confirm)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    _do(ok == true ? g.shareKey : g.refuseKey);
  }

  /// El botón de la llave (como en Mostro): sale cuando hay árbitro, con el aro naranja mientras el
  /// paso espera y verde cuando ya se compartió.
  Widget _keyButton() {
    final shared = g.keyShared;
    final waiting = g.canShareKey;
    final label = shared != null ? widget.text(shared) : UiStrings.moShareKey;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        preferBelow: true,
        verticalOffset: 34,
        child: GuideRing(
          key: const ValueKey('dp-key-ring'),
          active: waiting,
          color: DColors.orange,
          strokeWidth: 3.0,
          shape: BoxShape.circle,
          padding: const EdgeInsets.all(6),
          child: InkResponse(
            key: const ValueKey('dp-key'),
            radius: 24,
            onTap: _keySheet,
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: waiting
                  ? BoxDecoration(shape: BoxShape.circle, color: MoColors.lime.withValues(alpha: 0.18))
                  : null,
              child: Icon(Icons.key_rounded, size: 22, color: shared != null || waiting ? MoColors.lime : MoColors.text),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.spec.labels;
    final hint = g.hint;
    return Material(
      color: MoColors.bg,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: MoColors.text, fontSize: 14.5),
        child: Stack(
          children: [
            Column(
              children: [
                Container(
                  color: MoColors.bar,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Row(
                    children: [
                      // Con `arbiter`, su seña (en el capítulo 6, Mayra); sin él, la balanza.
                      SignAvatar(
                        sign: widget.spec.arbiterSign,
                        size: 40,
                        fallback: const CircleAvatar(
                          backgroundColor: Color(0xFF3A4152),
                          child: Icon(Icons.balance_rounded, color: MoColors.grey),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.spec.arbiterName == null
                                  ? UiStrings.moArbiter
                                  : widget.text(widget.spec.arbiterName!),
                              key: const ValueKey('dp-arbiter'),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            Text(
                              widget.text(l['header'] ?? const GText.plain('')),
                              key: const ValueKey('dp-header'),
                              style: const TextStyle(color: MoColors.muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      if (g.showKey) ...[const SizedBox(width: 6), _keyButton()],
                    ],
                  ),
                ),
                Row(
                  children: [
                    for (final (label, on) in [(UiStrings.moMessages, false), (UiStrings.moDisputes, true)])
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: on ? MoColors.lime : Colors.transparent, width: 2),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(label, style: TextStyle(color: on ? MoColors.lime : MoColors.muted)),
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: GestureDetector(
                    key: const ValueKey('dispute-chat'),
                    behavior: HitTestBehavior.opaque,
                    onTap: g.waitsTap ? () => _do(g.tap) : null,
                    child: ListView(
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      children: [for (final x in g.entries.reversed) _entry(x)],
                    ),
                  ),
                ),
                if (_hint && hint != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                    child: Row(
                      children: [
                        if (widget.hintSign != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: SignAvatar(sign: widget.hintSign, size: 26, fallback: const SizedBox.shrink()),
                          ),
                        Expanded(
                          child: Text(
                            widget.text(hint),
                            key: const ValueKey('dp-hint'),
                            style: const TextStyle(color: MoColors.amber, fontSize: 13.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                _composer(),
              ],
            ),
            if (g.thought != null)
              Positioned.fill(
                child: GestureDetector(
                  key: const ValueKey('dp-thought'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _do(g.tap),
                  child: ColoredBox(
                    color: const Color(0x66000000),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ThoughtCloud(widget.text(g.thought!), tapHint: true),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _composer() {
    final write = g.canWrite ? widget.text(g.step!.text!) : null;
    return Container(
      color: MoColors.bar,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: g.canFinish
          ? FilledButton(
              key: const ValueKey('dp-finish'),
              style: FilledButton.styleFrom(
                backgroundColor: MoColors.lime,
                foregroundColor: MoColors.ink,
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: () => _do(g.finish),
              child: const Text(UiStrings.mrFinish),
            )
          : Row(
              children: [
                IconButton(
                  key: const ValueKey('dp-attach'),
                  tooltip: UiStrings.moAttach,
                  icon: Icon(Icons.attach_file_rounded, color: g.canAttach ? MoColors.lime : MoColors.muted),
                  onPressed: g.canAttach ? _attachSheet : null,
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: MoColors.card, borderRadius: BorderRadius.circular(20)),
                    child: Text(
                      write ?? UiStrings.moWriteHint,
                      key: const ValueKey('dp-compose'),
                      style: TextStyle(color: write == null ? MoColors.muted : MoColors.text),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('dp-send'),
                  tooltip: UiStrings.moSendMsg,
                  icon: Icon(Icons.send_rounded, color: write != null ? MoColors.lime : MoColors.muted),
                  onPressed: write != null ? () => _do(g.write) : null,
                ),
              ],
            ),
    );
  }

  Widget _entry(DisputeEntry x) {
    final l = widget.spec.labels;
    switch (x) {
      case DisputeNote(:final label):
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            widget.text(l[label] ?? GText.plain(label == 'waiting' ? UiStrings.moWaitArbiter : '')),
            key: ValueKey('dp-note-$label'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: MoColors.muted, fontSize: 13),
          ),
        );
      case DisputeBubble(:final say):
        return _bubble(
          say.name == 'tu',
          Text(widget.text(say.text), style: const TextStyle(color: Colors.white, height: 1.3)),
        );
      case DisputeAttachment(:final option):
        return _bubble(
          true,
          Column(
            key: ValueKey('dp-attached-${option.id}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 220, child: widget.historyPreview ?? const SizedBox.shrink()),
              const SizedBox(height: 4),
              Text(widget.text(option.text), style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            ],
          ),
        );
      case DisputeKeyShared(:final shared):
        final t = widget.text(shared);
        return _bubble(
          true,
          Semantics(
            label: t,
            excludeSemantics: true,
            child: Row(
              key: const ValueKey('dp-key-shared'),
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.key_rounded, size: 18, color: MoColors.limeSoft),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(t, style: const TextStyle(color: Colors.white, height: 1.3)),
                ),
              ],
            ),
          ),
        );
      case DisputeVerdict(:final result):
        final cancel = result != 'settle';
        return Container(
          key: const ValueKey('dp-verdict'),
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: MoColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MoColors.lime.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cancel ? UiStrings.moDisputeWon : UiStrings.moStatus['settled-by-admin']!,
                style: const TextStyle(color: MoColors.lime, fontWeight: FontWeight.w700, fontSize: 16),
              ),
              if (cancel) ...[
                const Text(UiStrings.moCanceledAdmin, style: TextStyle(color: MoColors.text)),
                const Text(UiStrings.moSatsStay, style: TextStyle(color: MoColors.text2)),
                if (widget.holdCanceled != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.bolt, size: 16, color: MoColors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${UiStrings.appNames['naranjita']}: ${widget.holdCanceled}',
                            style: const TextStyle(color: MoColors.grey, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );
    }
  }

  Widget _bubble(bool mine, Widget child) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 280),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
      decoration: BoxDecoration(
        color: mine ? MoColors.mine : const Color(0xFF3A4152),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    ),
  );
}
