// "Los anzuelos" sobre el chat de verdad (script.md §12.14): la conversación con la interfaz de la
// mensajería, los mensajes del Agente partidos en trozos que se tocan, el anzuelo pequeño con su
// etiqueta al marcar uno, la vista Comparar (el comprobante arriba y el Historial de TuZona abajo) y
// las opciones de Decidir. Sin cronómetro. Lógica en hooks_game.dart.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../engine/card.dart';
import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../../engine/tuzona_state.dart';
import '../../phone/apps/balsa.dart';
import '../../phone/apps/chat.dart' show ChatStyle, senderColor;
import '../../phone/apps/chat_extras.dart';
import '../../phone/apps/tuzona_details.dart' show TzTransferDetails;
import '../../phone/comic_view.dart' show ThoughtCloud;
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'hooks_game.dart';

class HooksView extends StatefulWidget {
  const HooksView({
    super.key,
    required this.spec,
    required this.engine,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
  });

  final HooksSpec spec;
  final StoryEngine engine;
  final void Function(Map<String, int> vars, String markAgent) onComplete;
  final List<String> initialLog;
  final void Function(List<String>)? onLog;

  @override
  State<HooksView> createState() => _HooksViewState();
}

class _HooksViewState extends State<HooksView> {
  late final Map<String, List<GText>> _think = {
    for (final c in widget.spec.choices)
      if (c.browse != null) c.browse!: widget.engine.chapter.phone.page(c.browse)?.fields?.think ?? const [],
  };
  late final HooksGame g = HooksGame.replay(widget.spec, widget.initialLog, pageThink: _think);
  Timer? _hintTimer;
  bool _hint = false;
  bool _done = false;

  StoryEngine get e => widget.engine;

  @override
  void initState() {
    super.initState();
    _armHint();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  void _armHint() {
    _hintTimer?.cancel();
    _hint = false;
    _hintTimer = Timer(const Duration(seconds: 15), () {
      if (mounted) setState(() => _hint = true);
    });
  }

  void _do(void Function() f) {
    setState(f);
    widget.onLog?.call(List.of(g.log));
    _armHint();
    if (g.finished && !_done) {
      _done = true;
      widget.onComplete(Map.of(g.vars), widget.spec.markAgent);
    }
  }

  String t(GText x) => e.text(x);

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final style = ChatStyle.of(spec.chatApp);
    final conv = e.conversationNamed(spec.chatApp, spec.chatName);
    final page = g.browsing == null ? null : e.chapter.phone.page(g.browsing);
    final hint = g.hint;
    return Material(
      color: style.background,
      child: Stack(
        children: [
          Column(
            children: [
              _header(style, conv),
              _strip(),
              Expanded(child: _chat(style, conv)),
              if (_hint && hint != null)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFFF3E0),
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                  child: Text(
                    t(hint),
                    key: const ValueKey('hk-hint'),
                    style: const TextStyle(color: Color(0xFF5A4630), fontSize: 14),
                  ),
                ),
              if (g.stage == HooksStage.choose && g.browsing == null && g.thoughts.isEmpty) _choices(),
            ],
          ),
          if (g.receiptOpen) Positioned.fill(child: _receiptView()),
          if (page != null)
            Positioned.fill(
              child: Column(
                children: [
                  Container(
                    color: const Color(0xFF2F3B45),
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      key: const ValueKey('hk-page-back'),
                      tooltip: UiStrings.back,
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => _do(g.closePage),
                    ),
                  ),
                  Expanded(
                    child: BalsaFrame(
                      key: const ValueKey('hk-page'),
                      url: page.url,
                      page: page,
                      text: e.text,
                      barOpen: true,
                      onField: () => _do(g.tapField),
                    ),
                  ),
                ],
              ),
            ),
          if (g.thoughts.isNotEmpty)
            Positioned.fill(
              child: GestureDetector(
                key: const ValueKey('hk-thought'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _do(g.tap),
                child: ColoredBox(
                  color: const Color(0x66000000),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: ThoughtCloud(t(g.thoughts.first), tapHint: true),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(ChatStyle style, Conversation? conv) {
    final name = widget.spec.chatName;
    final number = e.numberOf(name);
    final group = conv?.isGroup ?? false;
    return Container(
      color: style.bar,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Row(
        children: [
          if (group)
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE2E2E2),
              child: Icon(Icons.groups, color: Color(0xFF8A8A8A)),
            )
          else
            ContactAvatar(engine: e, name: name, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: style.barText, fontSize: 17, fontWeight: FontWeight.w600),
                ),
                if (number != null && number != name)
                  Text(number, style: TextStyle(color: style.barText.withValues(alpha: 0.8), fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// La franja de arriba, en todas las etapas, con la instrucción de la etapa desde el primer
  /// momento: en Marcar, `labels.intro`, cuántos lleva y **Seguir**; en Comparar, `labels.compare`;
  /// en Decidir, `labels.choose` (si el guion no los trae, los del motor).
  Widget _strip() {
    final spec = widget.spec;
    final mark = g.stage == HooksStage.mark;
    final String text;
    switch (g.stage) {
      case HooksStage.mark:
        text = spec.intro == null ? '' : t(spec.intro!);
      case HooksStage.compare:
        text = spec.stripCompare == null ? UiStrings.hooksStripCompare : t(spec.stripCompare!);
      case HooksStage.choose:
        text = spec.stripChoose == null ? UiStrings.hooksStripChoose : t(spec.stripChoose!);
      case HooksStage.done:
        return const SizedBox.shrink();
    }
    return Container(
      key: ValueKey('hk-strip-${g.stage.name}'),
      color: const Color(0xFF2A2F34),
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
      constraints: const BoxConstraints(minHeight: 36),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CustomPaint(painter: HookPainter(color: Colors.white)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              key: const ValueKey('hk-strip-text'),
              style: const TextStyle(color: Colors.white, fontSize: 14.5),
            ),
          ),
          if (mark)
            // Con los que pide `need`, un ✓ en vez de "3 de 2".
            Semantics(
              label: UiStrings.hooksCountSpoken(g.hookCount, spec.need),
              excludeSemantics: true,
              child: g.hookCount >= spec.need
                  ? const Icon(Icons.check, key: ValueKey('hk-count-done'), color: Color(0xFF9CCC65), size: 20)
                  : Text(
                      UiStrings.hooksCount(g.hookCount, spec.need),
                      key: ValueKey('hk-count-${g.hookCount}'),
                      style: const TextStyle(color: Color(0xFFB4BABF), fontSize: 13),
                    ),
            ),
          if (g.canNext) ...[
            const SizedBox(width: 8),
            FilledButton(
              key: const ValueKey('hk-next'),
              style: FilledButton.styleFrom(backgroundColor: DColors.orange, foregroundColor: DColors.ink),
              onPressed: () => _do(g.next),
              child: Text(spec.next == null ? '' : t(spec.next!)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _chat(ChatStyle style, Conversation? conv) {
    final spec = widget.spec;
    final index = {for (var i = 0; i < spec.messages.length; i++) spec.messages[i].line: i};
    final shown = <int>{};
    final items = <Widget>[];
    for (final m in conv?.messages ?? const <ChatMessage>[]) {
      final i = m.line == null ? null : index[m.line];
      if (i != null) {
        shown.add(i);
        items.add(_spanBubble(style, i, m));
      } else {
        items.add(_plainBubble(style, m));
      }
    }
    // Las líneas que aún no están en el chat (capítulo empezado a mitad, en pruebas).
    for (var i = 0; i < spec.messages.length; i++) {
      if (!shown.contains(i)) items.add(_spanBubble(style, i, null));
    }
    return ListView(
      key: const ValueKey('hk-chat'),
      reverse: true,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      children: items.reversed.toList(),
    );
  }

  Widget _plainBubble(ChatStyle style, ChatMessage m) {
    if (m.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          m.text,
          textAlign: TextAlign.center,
          style: TextStyle(color: style.systemText, fontSize: 12.5),
        ),
      );
    }
    final mine = m.speaker == 'player';
    return _frame(
      style,
      mine: mine,
      children: [
        if (!mine && m.sender != null) _sender(m.sender!),
        if (m.forwarded != null) ForwardedHeader(engine: e, forwarded: m.forwarded!),
        if (m.screenshot != null) AppScreenshot(shot: m.screenshot!, width: 120),
        Text(m.text, style: TextStyle(color: style.incomingText, fontSize: 15.5, height: 1.3)),
      ],
    );
  }

  Widget _sender(String s) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Text(
      s,
      style: TextStyle(color: senderColor(s, dark: false), fontSize: 13.5, fontWeight: FontWeight.w700),
    ),
  );

  Widget _frame(ChatStyle style, {required bool mine, required List<Widget> children}) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: mine ? style.outgoing : style.incoming,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }

  Widget _spanBubble(ChatStyle style, int i, ChatMessage? m) {
    final msg = widget.spec.messages[i];
    final line = e.lineAt(msg.line);
    final receipt = m?.receipt ?? line?.receipt;
    final marked = [
      for (var j = 0; j < msg.spans.length; j++)
        if (g.isMarked(i, j)) msg.spans[j],
    ];
    final active = g.stage == HooksStage.mark;
    return _frame(
      style,
      mine: false,
      children: [
        if (line?.sender != null) _sender(line!.sender!),
        if (m?.forwarded ?? line?.forwarded case final f?) ForwardedHeader(engine: e, forwarded: f),
        if (receipt != null) _receiptThumb(receipt, m),
        Wrap(runSpacing: 2, children: [for (var j = 0; j < msg.spans.length; j++) _span(i, j, msg.spans[j], active)]),
        for (final s in marked)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 18, height: 18, child: CustomPaint(painter: HookPainter())),
                const SizedBox(width: 6),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: UiStrings.hookLabels[s.hook] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (s.why != null) TextSpan(text: ' · ${t(s.why!)}'),
                      ],
                    ),
                    key: ValueKey('hk-label-${s.hook}'),
                    style: const TextStyle(color: Color(0xFF7A2E1E), fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _span(int i, int j, HooksSpan s, bool active) {
    final text = t(s.text);
    final style = TextStyle(color: DColors.tvtText, fontSize: 15.5, height: 1.3);
    if (s.plain) return Text(text, style: style);
    final marked = g.isMarked(i, j);
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      decoration: marked
          ? BoxDecoration(
              // El aro de tinta del anzuelo marcado.
              border: Border.all(color: const Color(0xFF7A2E1E), width: 2),
              borderRadius: BorderRadius.circular(8),
            )
          : null,
      child: Text(
        text,
        style: style.copyWith(
          decoration: active && !marked ? TextDecoration.underline : null,
          decorationStyle: TextDecorationStyle.dotted,
          decorationColor: const Color(0xFF8A8A8A),
        ),
      ),
    );
    return Semantics(
      button: active,
      label: marked && s.hook != null ? '$text. ${UiStrings.hookLabels[s.hook] ?? ''}' : text,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('hk-span-$i-$j'),
        behavior: HitTestBehavior.opaque,
        onTap: active ? () => _do(() => g.tapSpan(i, j)) : null,
        child: child,
      ),
    );
  }

  int _receiptAmount(ReceiptSpec r, ChatMessage? m) => m?.receiptCup ?? r.amount ?? 0;

  String _receiptTime(ReceiptSpec r, ChatMessage? m) => m?.receiptAt ?? e.now24(r.timeOffsetMin);

  Widget _receiptThumb(ReceiptSpec r, ChatMessage? m) {
    final canOpen = g.stage == HooksStage.compare && g.thoughts.isEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        key: const ValueKey('hk-receipt'),
        onTap: canOpen ? () => _do(g.openReceipt) : null,
        child: Container(
          decoration: canOpen
              ? BoxDecoration(
                  border: Border.all(color: DColors.orange, width: 2.5),
                  borderRadius: BorderRadius.circular(10),
                )
              : null,
          child: SizedBox(
            width: 180,
            child: TzTransferDetails(
              compact: true,
              amount: _receiptAmount(r, m),
              date: e.tzDate('hoy'),
              time: time12(_receiptTime(r, m)),
              op: r.op,
              toCard: r.card,
              bank: r.bank,
              fromName: r.fromName,
              fromCard: r.fromCard,
            ),
          ),
        ),
      ),
    );
  }

  /// La foto del comprobante a pantalla completa y, con **Comparar con mi Historial**, la pantalla
  /// partida en dos.
  Widget _receiptView() {
    final ref = widget.spec.compare?.receipt;
    final conv = e.conversationNamed(widget.spec.chatApp, widget.spec.chatName);
    final m = conv?.messages.where((x) => x.line == ref).firstOrNull;
    final r = m?.receipt ?? (ref == null ? null : e.lineAt(ref)?.receipt);
    if (r == null) return const SizedBox.shrink();
    final receipt = _tappableReceipt(r, m);
    return Material(
      key: const ValueKey('hk-receipt-view'),
      color: const Color(0xFF1C1F22),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('hk-close'),
                tooltip: UiStrings.closePhoto,
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => _do(g.close),
              ),
              // Con Comparar hecho, una pista para que se sepa cómo volver al chat.
              if (g.comparing && g.compareDone && g.thoughts.isEmpty)
                const Expanded(
                  child: Text(
                    UiStrings.hooksCloseHint,
                    key: ValueKey('hk-close-hint'),
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                )
              else
                const Spacer(),
            ],
          ),
          if (!g.comparing) ...[
            Expanded(
              child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: receipt),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                key: const ValueKey('hk-compare'),
                style: FilledButton.styleFrom(backgroundColor: DColors.tzBlue, minimumSize: const Size.fromHeight(48)),
                onPressed: () => _do(g.startCompare),
                icon: const Icon(Icons.compare_arrows),
                label: const Text(UiStrings.compareHistory),
              ),
            ),
          ] else ...[
            Expanded(
              flex: 11,
              child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 8), child: receipt),
            ),
            Expanded(flex: 9, child: _history()),
          ],
        ],
      ),
    );
  }

  Widget _tappableReceipt(ReceiptSpec r, ChatMessage? m) {
    final cmp = g.comparing;
    final mine = cardDigits(e.myCard);
    final card = r.card;
    Widget field(CompareField f, String label, Widget value) {
      final touched = g.touched.contains(f);
      return InkWell(
        key: ValueKey('hk-field-${f.name}'),
        onTap: cmp ? () => _do(() => g.touch(f)) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: DColors.tzLine)),
            color: touched ? const Color(0xFFFFF3E0) : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(color: DColors.tzMuted, fontSize: 13.5)),
              ),
              Flexible(child: value),
            ],
          ),
        ),
      );
    }

    Text v(String s) => Text(
      s,
      textAlign: TextAlign.right,
      style: const TextStyle(color: DColors.tzText, fontSize: 14),
    );
    // La tarjeta de destino: tras tocarla, se resaltan las cifras que no coinciden con la tuya.
    final showDiff = g.touched.contains(CompareField.card);
    final formatted = formatCard(card);
    var d = 0;
    final cardText = Text.rich(
      TextSpan(
        children: [
          for (final ch in formatted.split(''))
            if (ch == ' ')
              const TextSpan(text: ' ')
            else
              TextSpan(
                text: ch,
                style: showDiff && d < mine.length && mine[d++] != ch
                    ? const TextStyle(
                        color: Color(0xFFC62828),
                        fontWeight: FontWeight.w800,
                        backgroundColor: Color(0x33C62828),
                      )
                    : null,
              ),
        ],
      ),
      key: const ValueKey('hk-card'),
      textAlign: TextAlign.right,
      style: const TextStyle(color: DColors.tzText, fontSize: 14, letterSpacing: 0.6),
    );
    final last4 = r.fromCard.length < 4 ? r.fromCard : r.fromCard.substring(r.fromCard.length - 4);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            UiStrings.tzConfirmed,
            textAlign: TextAlign.center,
            style: TextStyle(color: DColors.tzGreen, fontSize: 16),
          ),
          const SizedBox(height: 6),
          field(CompareField.amount, UiStrings.tzAmount, v('${_receiptAmount(r, m)}.00 CUP')),
          field(CompareField.bank, UiStrings.tzToBankLabel, v(r.bank)),
          field(CompareField.card, UiStrings.tzToCardLabel, cardText),
          field(CompareField.date, UiStrings.tzDate, v(e.tzDate('hoy'))),
          field(CompareField.time, UiStrings.tzTime, v(time12(_receiptTime(r, m)))),
          field(CompareField.op, UiStrings.tzOp, v(r.op)),
          field(CompareField.name, UiStrings.tzFromAccount, v('${r.fromName.toUpperCase()} · ($last4) CUP')),
        ],
      ),
    );
  }

  /// Abajo, el Historial de TuZona con tu tarjeta completa y la hora del teléfono.
  Widget _history() {
    final rows = e.tuzonaHistory;
    return Container(
      key: const ValueKey('hk-history'),
      color: DColors.tzBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: DColors.tzBlueDark,
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    UiStrings.yourCard(formatCard(cardDigits(e.myCard))),
                    key: const ValueKey('hk-your-card'),
                    style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.schedule, color: Colors.white70, size: 15),
                const SizedBox(width: 3),
                Text(
                  e.clock,
                  key: const ValueKey('hk-clock'),
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
            child: Text(
              UiStrings.tzHistory,
              style: const TextStyle(color: DColors.tzText, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final x in rows)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: DColors.tzLine)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                x.incoming
                                    ? UiStrings.tzReceived
                                    : x.card != null
                                    ? UiStrings.tzBankShort(x.bank ?? '', x.card!)
                                    : (x.label ?? ''),
                                style: const TextStyle(color: DColors.tzText, fontSize: 13.5),
                              ),
                              Text(
                                '${e.tzDate(x.day)} ${time12(x.time)}',
                                style: const TextStyle(color: DColors.tzMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          tzAmount(x.amount),
                          style: TextStyle(
                            color: x.incoming ? DColors.tzGreen : DColors.tzText,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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

  Widget _choices() {
    final spec = widget.spec;
    return Container(
      color: const Color(0xFF1C1F22),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < spec.choices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: OutlinedButton(
                key: ValueKey('hk-choice-$i'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF5A6168)),
                  minimumSize: const Size.fromHeight(46),
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () => _do(() => g.choose(i)),
                child: Text(t(spec.choices[i].text)),
              ),
            ),
        ],
      ),
    );
  }
}
