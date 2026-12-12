// Marañón: la wallet de fichas de ecash del juego (script.md §2.8, specs/05-the-blackout.md §7.2),
// con la disposición de ElCaju (MIT: se imita la disposición, no el logo, los recursos, los textos
// ni el código). Todo está en dos botones, **Recibir** y **Enviar**, y en cada uno se elige
// **Fichas** o **Lightning** (Lightning siempre segundo, como en Naranjita):
// - Inicio: el chip de la mint activa ("● La Esquina", punto gris; nunca naranja), Ajustes, el saldo
//   grande con "En fichas" debajo y la fila Recibir · (Escanear) · Enviar. Sin Historial en la 1.0.
// - Recibir › Fichas (Pegar o Escanear) y Recibir › Lightning (cargar: importe → Crear factura → la
//   factura de la mint, para pagarla con Naranjita; `mint_tokens`).
// - Enviar › Fichas (importe; sin datos, solo las fichas que ya tienes, con las que sugiere Marañón
//   marcadas) y Enviar › Lightning (pasar a tu wallet: el importe opcional arriba, Pegar factura y
//   Escanear siempre a la vista, Resumen y Pagar; `melt_quote` y `melt`).
// - Ajustes: las mints (la activa marcada, Añadir una mint), la versión y Acerca de.
// Sin datos, las opciones de Lightning salen en gris con "Sin conexión". Los pagos con fichas de
// verdad se juegan en los minijuegos del capítulo 5 ("La cuadra" y "Los vales"). Grises: las fichas
// y los vales nunca son naranjas.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../../phone/app_icons.dart';
import '../../phone/guide_ring.dart';
import '../../phone/ui_strings.dart';
import '../naranjita/address_view.dart' show QrView;
import '../naranjita/lightning/ln_screens.dart' show InvoiceText, SuggestField;
import 'maranon_state.dart' show MaranonState;

abstract final class MrColors {
  static const bg = Color(0xFF1B1E21);
  static const card = Color(0xFF262A2E);
  static const text = Color(0xFFE8EAEC);
  static const muted = Color(0xFF9AA1A7);
  static const dim = Color(0xFF5C6369); // el punto del chip sin datos
  static const accent = Color(0xFFD5D8DB); // gris claro: el marañón
  static const ink = Color(0xFF1B1E21);
}

enum MrPage { home, addMint, receive, receiveTokens, load, bill, send, sendTokens, melt, scan, settings }

/// "Tus fichas: 2 048 · 256 · …", con las de [marked] (si las hay) dentro de un borde gris claro
/// (nunca naranja). También la usa el teléfono de "La cuadra".
class TokenList extends StatelessWidget {
  const TokenList({super.key, required this.tokens, this.marked = const [], this.color = MrColors.muted});

  final List<int> tokens;
  final List<int> marked;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final left = [...marked];
    final style = TextStyle(color: color, fontSize: 13.5);
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(UiStrings.mrYourTokensLabel, style: style),
        if (tokens.isNotEmpty) Text('·', style: style),
        for (var i = 0; i < tokens.length; i++) ...[
          if (i > 0) Text('·', style: style),
          if (left.remove(tokens[i]))
            Container(
              key: ValueKey('mr-token-marked-${tokens[i]}'),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                border: Border.all(color: MrColors.accent, width: 1.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                UiStrings.groupThousands(tokens[i]),
                style: style.copyWith(color: MrColors.text, fontWeight: FontWeight.w700),
              ),
            )
          else
            Text(UiStrings.groupThousands(tokens[i]), style: style),
        ],
      ],
    );
  }
}

class MaranonApp extends StatefulWidget {
  const MaranonApp({super.key, required this.engine});

  final StoryEngine engine;

  @override
  State<MaranonApp> createState() => _MaranonAppState();
}

class _MaranonAppState extends State<MaranonApp> {
  MrPage _page = MrPage.home;
  MrPage _scanBack = MrPage.home;
  String? _bill;
  String? _receiveNotice;

  // Enviar › Lightning
  String? _meltCode;
  bool _paying = false;
  bool _paid = false;

  final _amount = TextEditingController();

  StoryEngine get e => widget.engine;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _go(MrPage p) => setState(() {
    if (_page == MrPage.home && p != MrPage.home) e.maranonReceivedSeen();
    if (p != _page) {
      _amount.clear();
      _receiveNotice = null;
    }
    if (p == MrPage.scan) _scanBack = _page;
    _page = p;
    if (p != MrPage.melt) {
      _meltCode = null;
      _paid = false;
    }
  });

  String get _mintName {
    final id = e.maranonMint;
    return id == null ? '' : e.chapter.maranon?.mint(id)?.name ?? id;
  }

  bool get _down {
    final id = e.maranonMint;
    return id != null && (e.maranon?.down.contains(id) ?? false);
  }

  bool get _guideLoad => e.awaits(AwaitKind.mintTokens);
  bool get _guideMelt => e.awaits(AwaitKind.meltQuote) || e.awaits(AwaitKind.melt);

  Widget _button(String key, String label, VoidCallback? onPressed, {bool guide = false, IconData? icon}) => GuideRing(
    active: guide,
    shape: BoxShape.rectangle,
    radius: 26,
    child: FilledButton.icon(
      key: ValueKey(key),
      style: FilledButton.styleFrom(
        backgroundColor: MrColors.accent,
        foregroundColor: MrColors.ink,
        disabledBackgroundColor: const Color(0xFF3A4046),
        disabledForegroundColor: MrColors.muted,
        minimumSize: const Size.fromHeight(46),
      ),
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.chevron_right),
      label: Text(label, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
    ),
  );

  Widget _bar(String title, VoidCallback onBack) => Row(
    children: [
      IconButton(
        tooltip: UiStrings.back,
        icon: const Icon(Icons.arrow_back, color: MrColors.text),
        onPressed: onBack,
      ),
      Expanded(
        child: Text(
          title,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: MrColors.text, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );

  Widget _page2(String title, MrPage back, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _bar(title, () => _go(back)),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: children),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final m = e.maranon;
    final card = e.maranonMintCard;
    final Widget body;
    if (m == null) {
      body = const SizedBox.shrink();
    } else if (card != null) {
      body = _mintCard(card);
    } else if (m.mints.isEmpty) {
      body = _page == MrPage.addMint ? _addMint(MrPage.home) : _welcome();
    } else {
      body = switch (_page) {
        MrPage.receive => _receive(),
        MrPage.receiveTokens => _receiveTokens(),
        MrPage.load => _load(),
        MrPage.bill when _bill != null => _billView(_bill!),
        MrPage.send => _send(),
        MrPage.sendTokens => _sendTokens(m),
        MrPage.melt => _melt(),
        MrPage.scan => _scan(),
        MrPage.settings => _settings(),
        MrPage.addMint => _addMint(MrPage.settings),
        _ => _home(),
      };
    }
    return Material(key: const ValueKey('maranon'), color: MrColors.bg, child: body);
  }

  Widget _welcome() => Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      children: [
        const Spacer(),
        const AppIcon('maranon', size: 96),
        const SizedBox(height: 18),
        const Text(
          UiStrings.mrTitle,
          key: ValueKey('mr-welcome'),
          textAlign: TextAlign.center,
          style: TextStyle(color: MrColors.text, fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        _button('mr-add-mint', UiStrings.mrAddMint, () {
          e.maranonAddMintTap();
          _go(MrPage.addMint);
        }, guide: e.awaitedApp == 'maranon'),
      ],
    ),
  );

  Widget _addMint(MrPage back) => _page2(UiStrings.mrAddMint, back, const [
    Text(
      UiStrings.mrAddMintHow,
      key: ValueKey('mr-add-mint-how'),
      style: TextStyle(color: MrColors.text, fontSize: 15.5, height: 1.4),
    ),
  ]);

  Widget _mintCard(String id) {
    final mint = e.chapter.maranon?.mint(id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bar(UiStrings.mrAddMint, () {
          e.maranonMintCard = null;
          _go(MrPage.home);
        }),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Text(
                mint?.name ?? id,
                key: ValueKey('mr-mint-$id'),
                style: const TextStyle(color: MrColors.text, fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                [for (final u in mint?.units ?? const <String>[]) UiStrings.mrUnits[u] ?? u].join(' · '),
                style: const TextStyle(color: MrColors.muted, fontSize: 14),
              ),
              Text(mint?.url ?? '', style: const TextStyle(color: MrColors.muted, fontSize: 12.5)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: MrColors.card, borderRadius: BorderRadius.circular(10)),
                child: const Text(
                  UiStrings.mrMintWarning,
                  key: ValueKey('mr-mint-warning'),
                  style: TextStyle(color: MrColors.text, fontSize: 14.5, height: 1.4),
                ),
              ),
              const SizedBox(height: 20),
              _button(
                'mr-add',
                UiStrings.mrAdd,
                e.offline ? null : () => e.maranonAddMint(id),
                guide: e.awaits(AwaitKind.addMint),
                icon: Icons.add,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Inicio ---

  Widget _home() {
    final m = e.maranon!;
    final mint = e.maranonMint!;
    final received = m.received;
    final down = _down;
    final balance = m.balance(mint);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
          child: Row(
            children: [
              // El chip de la mint activa: punto gris claro; sin datos, gris oscuro. Nunca naranja.
              Container(
                key: const ValueKey('mr-mint-chip'),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: MrColors.card, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 10, color: e.offline || down ? MrColors.dim : MrColors.accent),
                    const SizedBox(width: 6),
                    Text(
                      _mintName,
                      style: const TextStyle(color: MrColors.text, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                key: const ValueKey('mr-settings'),
                tooltip: UiStrings.settings,
                icon: const Icon(Icons.settings_outlined, color: MrColors.muted),
                onPressed: () => _go(MrPage.settings),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
            children: [
              Text(
                UiStrings.sats(balance),
                key: ValueKey('mr-balance-$balance'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: down ? MrColors.muted : MrColors.text,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                down ? UiStrings.mrMintDown : UiStrings.mrInTokens,
                key: ValueKey(down ? 'mr-mint-down' : 'mr-in-tokens'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: MrColors.muted, fontSize: 14),
              ),
              if (received != null) ...[
                const SizedBox(height: 20),
                Text(
                  UiStrings.mrReceived(received),
                  key: const ValueKey('mr-received'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: MrColors.accent, fontSize: 15.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Center(
                  child: TokenList(key: const ValueKey('mr-your-tokens'), tokens: m.of(mint)),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: _button(
                  'mr-receive',
                  UiStrings.mrReceive,
                  () => _go(MrPage.receive),
                  guide: _guideLoad,
                  icon: Icons.south_west,
                ),
              ),
              const SizedBox(width: 12),
              Tooltip(
                message: UiStrings.mrScan,
                child: Material(
                  color: MrColors.accent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const ValueKey('mr-scan'),
                    customBorder: const CircleBorder(),
                    onTap: () => _go(MrPage.scan),
                    child: const SizedBox.square(
                      dimension: 56,
                      child: Icon(Icons.qr_code_scanner, color: MrColors.ink, size: 28),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _button(
                  'mr-send',
                  UiStrings.mrSend,
                  () => _go(MrPage.send),
                  guide: _guideMelt,
                  icon: Icons.north_east,
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            UiStrings.mrFootnote,
            key: ValueKey('mr-footnote'),
            textAlign: TextAlign.center,
            style: TextStyle(color: MrColors.muted, fontSize: 13, height: 1.35),
          ),
        ),
      ],
    );
  }

  // --- Recibir y Enviar: Fichas o Lightning ---

  /// Una de las dos opciones de Recibir o Enviar. [onTap] null: en gris, con [sub] (el motivo).
  Widget _option(String key, IconData icon, String label, String sub, VoidCallback? onTap, {bool guide = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GuideRing(
          active: guide,
          shape: BoxShape.rectangle,
          radius: 12,
          child: Card(
            color: MrColors.card,
            margin: EdgeInsets.zero,
            child: ListTile(
              key: ValueKey(key),
              enabled: onTap != null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: Icon(icon, color: onTap == null ? MrColors.dim : MrColors.accent, size: 28),
              title: Text(label, style: TextStyle(color: onTap == null ? MrColors.muted : MrColors.text, fontSize: 16)),
              subtitle: Text(sub, style: const TextStyle(color: MrColors.muted)),
              trailing: onTap == null ? null : const Icon(Icons.chevron_right, color: MrColors.muted),
              onTap: onTap,
            ),
          ),
        ),
      );

  /// Lo que dice una opción de Lightning que no se puede usar (o null si se puede).
  String? get _lnBlocked => e.offline ? UiStrings.mrNoConnection : (_down ? UiStrings.mrNoConnect(_mintName) : null);

  Widget _receive() {
    final blocked = _lnBlocked;
    return _page2(UiStrings.mrReceive, MrPage.home, [
      _option(
        'mr-receive-tokens',
        Icons.toll_outlined,
        UiStrings.mrViaTokens,
        UiStrings.mrReceiveTokensSub,
        () => _go(MrPage.receiveTokens),
      ),
      _option(
        'mr-receive-ln',
        Icons.bolt,
        UiStrings.mrViaLightning,
        blocked ?? UiStrings.mrReceiveLnSub,
        blocked != null ? null : () => _go(MrPage.load),
        guide: _guideLoad,
      ),
    ]);
  }

  Widget _send() {
    final blocked = _lnBlocked;
    return _page2(UiStrings.mrSend, MrPage.home, [
      _option(
        'mr-send-tokens',
        Icons.toll_outlined,
        UiStrings.mrViaTokens,
        UiStrings.mrSendTokensSub,
        () => _go(MrPage.sendTokens),
      ),
      _option(
        'mr-send-ln',
        Icons.bolt,
        UiStrings.mrViaLightning,
        blocked ?? UiStrings.mrSendLnSub,
        blocked != null ? null : () => _go(MrPage.melt),
        guide: _guideMelt,
      ),
    ]);
  }

  /// Recibir › Fichas: Pegar o Escanear. Sin datos funcionan ambos (se guarda sin comprobar con la
  /// mint); con datos y la mint caída, no se puede comprobar nada.
  Widget _receiveTokens() {
    return _page2(UiStrings.mrViaTokens, MrPage.receive, [
      const Text(UiStrings.mrReceiveTokensSub, style: TextStyle(color: MrColors.text, fontSize: 15.5, height: 1.4)),
      const SizedBox(height: 16),
      if (!e.offline && _down)
        Text(
          UiStrings.mrNoConnect(_mintName),
          key: const ValueKey('mr-no-connect'),
          style: const TextStyle(color: MrColors.text, fontSize: 15),
        )
      else ...[
        _button('mr-receive-paste', UiStrings.mrPaste, _pasteTokens, icon: Icons.content_paste),
        const SizedBox(height: 10),
        _button('mr-receive-scan', UiStrings.mrScan, () => _go(MrPage.scan), icon: Icons.qr_code_scanner),
        if (_receiveNotice != null) ...[
          const SizedBox(height: 14),
          Text(
            _receiveNotice!,
            key: const ValueKey('mr-receive-notice'),
            style: const TextStyle(color: MrColors.text, fontSize: 15, height: 1.4),
          ),
        ],
      ],
    ]);
  }

  void _pasteTokens() {
    final c = (e.clipboard ?? '').trim();
    if (c.startsWith('cashu') && e.offline) {
      setState(() => _receiveNotice = UiStrings.mrStored);
    }
  }

  /// La cámara de Marañón, dentro de la historia (no usa la del teléfono). Funciona también sin
  /// datos. En el capítulo 5 no hay nada que leer con ella en el teléfono: el vale se escanea en la
  /// mesa ("Los vales").
  Widget _scan() => _page2(UiStrings.mrScan, _scanBack, [
    Center(
      child: Container(
        key: const ValueKey('mr-viewfinder'),
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: MrColors.accent, width: 2),
        ),
        alignment: Alignment.center,
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            UiStrings.njScanNothing,
            textAlign: TextAlign.center,
            style: TextStyle(color: MrColors.muted),
          ),
        ),
      ),
    ),
  ]);

  // --- Recibir › Lightning: cargar ---

  Widget _load() {
    final s = e.maranonSuggestLoad;
    return _page2(UiStrings.mrViaLightning, MrPage.receive, [
      const Text(UiStrings.mrReceiveLnSub, style: TextStyle(color: MrColors.muted, fontSize: 14)),
      const SizedBox(height: 8),
      SuggestField(
        accent: MrColors.accent,
        fieldKey: const ValueKey('mr-load-amount'),
        label: UiStrings.mrAmount,
        controller: _amount,
        numeric: true,
        suggestion: s?.toString(),
        shown: s == null ? null : UiStrings.groupThousands(s),
        onChanged: () => setState(() {}),
      ),
      const SizedBox(height: 20),
      _button(
        'mr-create',
        UiStrings.mrCreateInvoice,
        (int.tryParse(_amount.text) ?? 0) <= 0
            ? null
            : () {
                final code = e.maranonCreateBill(int.parse(_amount.text));
                if (code != null) {
                  _bill = code;
                  _go(MrPage.bill);
                }
              },
        guide: _guideLoad,
      ),
    ]);
  }

  Widget _billView(String code) => _page2(UiStrings.mrPayThis, MrPage.home, [
    Center(
      child: ClipRRect(borderRadius: BorderRadius.circular(8), child: QrView(code.toUpperCase(), size: 180)),
    ),
    const SizedBox(height: 12),
    InvoiceText(code, key: const ValueKey('mr-bill-code')),
    const SizedBox(height: 14),
    _button(
      'mr-copy',
      UiStrings.njCopy,
      () {
        e.maranonCopyBill(code);
        Clipboard.setData(ClipboardData(text: code));
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(duration: Duration(milliseconds: 1200), content: Text(UiStrings.njInvoiceCopied)),
          );
      },
      guide: _guideLoad,
      icon: Icons.copy,
    ),
  ]);

  // --- Enviar › Fichas ---

  /// El importe y, sin datos, las fichas que ya tienes con las que sugiere Marañón marcadas (y "No
  /// tienes fichas para N exactos. Puedes dar M." si no suman justo). En el teléfono no hay a quién
  /// darlas: se dan en "La cuadra".
  Widget _sendTokens(MaranonState m) {
    final mint = e.maranonMint!;
    final amount = int.tryParse(_amount.text) ?? 0;
    final pick = amount <= 0 ? null : m.suggest(mint, amount);
    final give = pick?.fold(0, (a, t) => a + t);
    return _page2(UiStrings.mrViaTokens, MrPage.send, [
      SuggestField(
        accent: MrColors.accent,
        fieldKey: const ValueKey('mr-send-amount'),
        label: UiStrings.mrAmount,
        controller: _amount,
        numeric: true,
        onChanged: () => setState(() {}),
      ),
      const SizedBox(height: 14),
      if (e.offline) ...[
        const Text(
          UiStrings.mrOfflineOnlyOwn,
          key: ValueKey('mr-offline-only-own'),
          style: TextStyle(color: MrColors.text, fontSize: 15, height: 1.35),
        ),
        const SizedBox(height: 8),
        TokenList(key: const ValueKey('mr-send-tokens-list'), tokens: m.of(mint), marked: pick ?? const []),
        if (give != null && give != amount) ...[
          const SizedBox(height: 8),
          Text(
            UiStrings.mrNoExact(amount, give),
            key: const ValueKey('mr-no-exact'),
            style: const TextStyle(color: MrColors.text, fontSize: 15, height: 1.35),
          ),
        ],
        const SizedBox(height: 12),
        const Text(
          UiStrings.mrOfflineWarning,
          key: ValueKey('mr-offline-warning'),
          style: TextStyle(color: MrColors.muted, fontSize: 13.5, height: 1.35),
        ),
      ] else
        TokenList(key: const ValueKey('mr-send-tokens-list'), tokens: m.of(mint)),
    ]);
  }

  // --- Enviar › Lightning: pasar a tu wallet ---

  Widget _melt() {
    final quote = e.maranonQuote;
    final s = e.awaits(AwaitKind.meltQuote) ? (e.pendingAwait!.data as MeltAwait?)?.amount : null;
    final preview = _meltCode == null ? null : e.maranonMeltPreview(_meltCode!);
    final children = <Widget>[];
    if (_paid) {
      children.add(
        const Text(
          UiStrings.mrPaid,
          key: ValueKey('mr-paid'),
          textAlign: TextAlign.center,
          style: TextStyle(color: MrColors.text, fontSize: 24, fontWeight: FontWeight.w700),
        ),
      );
    } else if (_paying) {
      children.add(
        const Text(
          UiStrings.mrPaying,
          key: ValueKey('mr-paying'),
          textAlign: TextAlign.center,
          style: TextStyle(color: MrColors.text, fontSize: 18),
        ),
      );
    } else if (preview != null) {
      children.addAll([
        Text(
          UiStrings.mrMeltSummary(preview.$1, preview.$2, preview.$3.fold(0, (a, t) => a + t)),
          key: const ValueKey('mr-melt-summary'),
          style: const TextStyle(color: MrColors.text, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        _button('mr-pay-ln', UiStrings.mrPayLn, () {
          setState(() => _paying = true);
          // "Pagando por Lightning…": una espera de interfaz breve.
          Timer(const Duration(milliseconds: 900), () {
            if (!mounted) return;
            final code = _meltCode!;
            setState(() {
              _paying = false;
              _paid = true;
            });
            e.maranonMelt(code);
          });
        }, guide: e.awaits(AwaitKind.melt)),
      ]);
    } else {
      // Arriba, opcional, la estimación: "¿Cuánto quieres pasar a tu wallet?" → "pide N − F" (se
      // calcula al escribir). Debajo, siempre, Pegar factura y Escanear.
      final typed = int.tryParse(_amount.text) ?? 0;
      children.addAll([
        SuggestField(
          accent: MrColors.accent,
          fieldKey: const ValueKey('mr-melt-amount'),
          label: UiStrings.mrMeltAsk,
          controller: _amount,
          numeric: true,
          suggestion: s?.toString(),
          shown: s == null ? null : UiStrings.groupThousands(s),
          onChanged: () {
            final n = int.tryParse(_amount.text) ?? 0;
            if (n > 0) e.maranonMeltQuote(n);
            setState(() {});
          },
        ),
        if (quote != null && quote.$1 == typed) ...[
          const SizedBox(height: 10),
          Text(
            UiStrings.mrQuote(quote.$1, quote.$2),
            key: const ValueKey('mr-quote-text'),
            style: const TextStyle(color: MrColors.text, fontSize: 16, height: 1.4),
          ),
        ],
        const SizedBox(height: 20),
        _button(
          'mr-paste',
          UiStrings.mrPasteInvoice,
          () {
            final c = e.clipboard;
            if (c != null && e.maranonMeltPreview(c) != null) setState(() => _meltCode = c);
          },
          guide: e.awaits(AwaitKind.melt),
          icon: Icons.content_paste,
        ),
        const SizedBox(height: 10),
        _button('mr-ln-scan', UiStrings.mrScan, () => _go(MrPage.scan), icon: Icons.qr_code_scanner),
      ]);
    }
    return _page2(UiStrings.mrViaLightning, MrPage.send, children);
  }

  // --- Ajustes ---

  Widget _settings() {
    final m = e.maranon!;
    final active = e.maranonMint;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _bar(UiStrings.settings, () => _go(MrPage.home)),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Text(
            UiStrings.mrMints,
            style: TextStyle(color: MrColors.accent, fontWeight: FontWeight.w600),
          ),
        ),
        for (final id in m.mints)
          ListTile(
            key: ValueKey('mr-settings-mint-$id'),
            title: Text(e.chapter.maranon?.mint(id)?.name ?? id, style: const TextStyle(color: MrColors.text)),
            subtitle: Text(
              [if (id == active) UiStrings.mrActiveMint, e.chapter.maranon?.mint(id)?.url ?? ''].join(' · '),
              style: const TextStyle(color: MrColors.muted),
            ),
          ),
        ListTile(
          key: const ValueKey('mr-settings-add-mint'),
          leading: const Icon(Icons.add, color: MrColors.accent),
          title: const Text(UiStrings.mrAddMint, style: TextStyle(color: MrColors.text)),
          onTap: () => _go(MrPage.addMint),
        ),
        const ListTile(
          title: Text(UiStrings.mrVersion, style: TextStyle(color: MrColors.text)),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Text(
            UiStrings.njAboutTitle,
            style: TextStyle(color: MrColors.accent, fontWeight: FontWeight.w600),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Text(UiStrings.mrAbout, style: TextStyle(color: MrColors.text, height: 1.4)),
        ),
      ],
    );
  }
}
