// Marañón: la wallet de fichas de ecash del juego (script.md §2.8, specs/05-the-blackout.md §7.2).
// Pantallas: Bienvenida (Añadir una mint), ficha de la mint (por un enlace), Inicio (saldo por mint,
// Cargar, Pagar / Pagar sin conexión, Escanear, Pasar a una wallet), Cargar (la factura de la mint
// para pagarla con Naranjita), Pasar a una wallet (la estimación, Pegar factura, Pasar) y Ajustes.
// Pagar sin conexión y Escanear se juegan en los minijuegos del capítulo 5 ("La cuadra" y "Los
// vales"): aquí se ven, sin uso. Grises: las fichas y los vales nunca son naranjas.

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

abstract final class MrColors {
  static const bg = Color(0xFF1B1E21);
  static const card = Color(0xFF262A2E);
  static const text = Color(0xFFE8EAEC);
  static const muted = Color(0xFF9AA1A7);
  static const accent = Color(0xFFD5D8DB); // gris claro: el marañón
  static const ink = Color(0xFF1B1E21);
}

enum MrPage { home, addMint, load, bill, melt, settings }

class MaranonApp extends StatefulWidget {
  const MaranonApp({super.key, required this.engine});

  final StoryEngine engine;

  @override
  State<MaranonApp> createState() => _MaranonAppState();
}

class _MaranonAppState extends State<MaranonApp> {
  MrPage _page = MrPage.home;
  String? _bill;

  // Pasar a una wallet
  String? _meltCode;
  bool _paying = false;
  bool _paid = false;

  StoryEngine get e => widget.engine;

  void _go(MrPage p) => setState(() {
    if (_page == MrPage.home && p != MrPage.home) e.maranonReceivedSeen();
    _page = p;
    if (p != MrPage.melt) {
      _meltCode = null;
      _paid = false;
    }
  });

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
      body = _page == MrPage.addMint ? _addMint() : _welcome();
    } else {
      body = switch (_page) {
        MrPage.load => _load(),
        MrPage.bill when _bill != null => _billView(_bill!),
        MrPage.melt => _melt(),
        MrPage.settings => _settings(),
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

  Widget _addMint() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _bar(UiStrings.mrAddMint, () => _go(MrPage.home)),
      const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          UiStrings.mrAddMintHow,
          key: ValueKey('mr-add-mint-how'),
          style: TextStyle(color: MrColors.text, fontSize: 15.5, height: 1.4),
        ),
      ),
    ],
  );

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

  Widget _home() {
    final m = e.maranon!;
    final received = m.received;
    final online = !e.offline;
    final melting = e.awaits(AwaitKind.meltQuote) || e.awaits(AwaitKind.melt);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
          child: Row(
            children: [
              const AppIcon('maranon', size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  UiStrings.appNames['maranon']!,
                  style: const TextStyle(color: MrColors.text, fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              for (final id in m.mints)
                Builder(
                  builder: (context) {
                    final down = m.down.contains(id);
                    final name = e.chapter.maranon?.mint(id)?.name ?? id;
                    return Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(color: MrColors.card, borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UiStrings.mrBalance(name, m.balance(id)),
                            key: ValueKey('mr-balance-${m.balance(id)}'),
                            style: TextStyle(
                              color: down ? MrColors.muted : MrColors.text,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (down)
                            const Text(UiStrings.mrMintDown, style: TextStyle(color: MrColors.muted, fontSize: 13)),
                        ],
                      ),
                    );
                  },
                ),
              if (received != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    UiStrings.mrReceived(received),
                    key: const ValueKey('mr-received'),
                    style: const TextStyle(color: MrColors.accent, fontSize: 15.5, fontWeight: FontWeight.w600),
                  ),
                ),
              _button(
                'mr-load',
                UiStrings.mrLoad,
                online ? () => _go(MrPage.load) : null,
                guide: e.awaits(AwaitKind.mintTokens),
                icon: Icons.south_west,
              ),
              const SizedBox(height: 8),
              _button('mr-pay', online ? UiStrings.mrPay : UiStrings.mrPayOffline, null, icon: Icons.north_east),
              const SizedBox(height: 8),
              _button('mr-scan', UiStrings.mrScan, null, icon: Icons.qr_code_scanner),
              const SizedBox(height: 8),
              _button(
                'mr-melt',
                UiStrings.mrMelt,
                online ? () => _go(MrPage.melt) : null,
                guide: melting,
                icon: Icons.output,
              ),
              const SizedBox(height: 16),
              const Text(
                UiStrings.mrFootnote,
                key: ValueKey('mr-footnote'),
                style: TextStyle(color: MrColors.muted, fontSize: 13, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }

  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Widget _load() {
    final s = e.maranonSuggestLoad;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bar(UiStrings.mrLoad, () => _go(MrPage.home)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              SuggestField(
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
                          _amount.clear();
                          _bill = code;
                          _go(MrPage.bill);
                        }
                      },
                guide: e.awaits(AwaitKind.mintTokens),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _billView(String code) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _bar(UiStrings.mrPayThis, () => _go(MrPage.home)),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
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
              guide: e.awaits(AwaitKind.mintTokens),
              icon: Icons.copy,
            ),
          ],
        ),
      ),
    ],
  );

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
    } else if (quote == null) {
      children.addAll([
        SuggestField(
          fieldKey: const ValueKey('mr-melt-amount'),
          label: UiStrings.mrAmount,
          controller: _amount,
          numeric: true,
          suggestion: s?.toString(),
          shown: s == null ? null : UiStrings.groupThousands(s),
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 20),
        _button(
          'mr-quote',
          UiStrings.mrMelt,
          (int.tryParse(_amount.text) ?? 0) <= 0
              ? null
              : () {
                  if (e.maranonMeltQuote(int.parse(_amount.text)) != null) {
                    _amount.clear();
                    setState(() {});
                  }
                },
          guide: e.awaits(AwaitKind.meltQuote),
        ),
      ]);
    } else {
      children.addAll([
        Text(
          UiStrings.mrQuote(quote.$1, quote.$2),
          key: const ValueKey('mr-quote-text'),
          style: const TextStyle(color: MrColors.text, fontSize: 16, height: 1.4),
        ),
        const SizedBox(height: 16),
        if (preview == null)
          _button(
            'mr-paste',
            UiStrings.mrPasteInvoice,
            () {
              final c = e.clipboard;
              if (c != null && e.maranonMeltPreview(c) != null) setState(() => _meltCode = c);
            },
            guide: e.awaits(AwaitKind.melt),
            icon: Icons.content_paste,
          )
        else ...[
          Text(
            UiStrings.mrMeltSummary(preview.$1, preview.$2, preview.$3.fold(0, (a, t) => a + t)),
            key: const ValueKey('mr-melt-summary'),
            style: const TextStyle(color: MrColors.text, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _button('mr-pass', UiStrings.mrPass, () {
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
        ],
      ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bar(UiStrings.mrMelt, () => _go(MrPage.home)),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: children),
        ),
      ],
    );
  }

  Widget _settings() {
    final m = e.maranon!;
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
            title: Text(e.chapter.maranon?.mint(id)?.name ?? id, style: const TextStyle(color: MrColors.text)),
            subtitle: Text(e.chapter.maranon?.mint(id)?.url ?? '', style: const TextStyle(color: MrColors.muted)),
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
