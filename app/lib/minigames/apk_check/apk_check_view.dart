// "El sello" en el teléfono (script.md §12.15): el archivo recibido y sus Detalles, el aviso de apps
// desconocidas, Apklisto y la web de quien hizo la app en Balsa, comparar los sellos enteros, borrar
// el archivo y el teléfono de pruebas de quien guía (otro marco, más viejo). Quien guía habla en
// globos con su seña, abajo. El juego nunca instala el archivo. Lógica en apk_check_game.dart.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../../phone/app_icons.dart';
import '../../phone/apps/balsa.dart';
import '../../phone/apps/barter_chat_view.dart' show SignAvatar;
import '../../phone/comic_view.dart' show ThoughtCloud;
import '../../phone/guide_ring.dart';
import '../../phone/seal_row.dart';
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'apk_check_game.dart';

const _bg = Color(0xFFF4F5F6);
const _ink = Color(0xFF1F2A33);
const _muted = Color(0xFF6B7782);

class ApkCheckView extends StatefulWidget {
  const ApkCheckView({
    super.key,
    required this.spec,
    required this.engine,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
  });

  final ApkCheckSpec spec;
  final StoryEngine engine;
  final void Function(Map<String, int> vars, bool deleted) onComplete;
  final List<String> initialLog;
  final void Function(List<String>)? onLog;

  @override
  State<ApkCheckView> createState() => _ApkCheckViewState();
}

class _ApkCheckViewState extends State<ApkCheckView> {
  late final StoreItem? _item = widget.engine.chapter.phone.store
      .where((i) => i.app == widget.spec.storeApp)
      .firstOrNull;
  late final ApkCheckGame g = ApkCheckGame.replay(widget.spec, widget.initialLog, website: _item?.website);
  Timer? _hintTimer;
  bool _hint = false;
  bool _done = false;

  StoryEngine get e => widget.engine;
  String t(GText x) => e.text(x);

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
      widget.onComplete(Map.of(g.vars), g.fileDeleted);
    }
  }

  bool _waits(ApkStepKind k) => g.waiting == k;

  @override
  Widget build(BuildContext context) {
    final bubble = g.bubble;
    final opts = g.options;
    final hint = g.hint;
    return Material(
      color: _bg,
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(child: _screen()),
              if (_hint && hint != null && bubble == null)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFFF3E0),
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                  child: Row(
                    children: [
                      SignAvatar(sign: widget.spec.guideSign, size: 24, fallback: const SizedBox.shrink()),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t(hint),
                          key: const ValueKey('apk-hint'),
                          style: const TextStyle(color: Color(0xFF5A4630), fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              if (opts != null) _options(opts),
              if (_waits(ApkStepKind.finish))
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: FilledButton(
                    key: const ValueKey('apk-finish'),
                    style: FilledButton.styleFrom(
                      backgroundColor: DColors.orange,
                      foregroundColor: DColors.ink,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => _do(g.finish),
                    child: const Text(UiStrings.finish),
                  ),
                ),
              _navBar(),
            ],
          ),
          if (g.warning) Positioned.fill(child: _warning()),
          if (g.confirmDelete) Positioned.fill(child: _deleteAsk()),
          if (g.testPhone) Positioned.fill(child: _testPhone()),
          if (bubble != null)
            Positioned.fill(
              child: GestureDetector(
                key: const ValueKey('apk-bubble'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _do(g.tap),
                child: ColoredBox(
                  color: const Color(0x40000000),
                  child: bubble.thought
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: ThoughtCloud(t(bubble.text), tapHint: true),
                          ),
                        )
                      : Align(alignment: Alignment.bottomCenter, child: _guideBubble(t(bubble.text))),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// El globo de quien guía: su seña, sin nombre delante.
  Widget _guideBubble(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 70),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SignAvatar(
            sign: widget.spec.guideSign,
            size: 44,
            fallback: const CircleAvatar(radius: 22, child: Icon(Icons.person)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              key: const ValueKey('apk-say'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6)],
              ),
              child: Text(text, style: const TextStyle(color: _ink, fontSize: 15.5, height: 1.3)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navBar() {
    final b = g.queue.isEmpty;
    return Container(
      color: const Color(0xFF22272B),
      child: Row(
        children: [
          Expanded(
            child: TextButton.icon(
              key: const ValueKey('apk-nav-files'),
              onPressed: b ? () => _do(g.goFiles) : null,
              icon: const Icon(Icons.folder_open, color: Colors.white70),
              label: const Text(UiStrings.files, style: TextStyle(color: Colors.white70)),
            ),
          ),
          Expanded(
            child: GuideRing(
              active:
                  _waits(ApkStepKind.openSite) &&
                  g.screen != ApkScreen.home &&
                  g.screen != ApkScreen.store &&
                  g.screen != ApkScreen.storeItem,
              shape: BoxShape.rectangle,
              radius: 10,
              padding: EdgeInsets.zero,
              child: TextButton.icon(
                key: const ValueKey('apk-nav-home'),
                onPressed: b ? () => _do(g.goHome) : null,
                icon: const Icon(Icons.circle_outlined, color: Colors.white70),
                label: const Text(UiStrings.homeScreen, style: TextStyle(color: Colors.white70)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(String s) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
    child: Text(
      s,
      style: const TextStyle(color: _ink, fontSize: 20, fontWeight: FontWeight.w600),
    ),
  );

  Widget _screen() {
    final spec = widget.spec;
    switch (g.screen) {
      case ApkScreen.files:
        return ListView(
          children: [
            _title(UiStrings.files),
            if (!g.fileDeleted)
              GuideRing(
                active: _waits(ApkStepKind.openFile),
                shape: BoxShape.rectangle,
                radius: 12,
                child: ListTile(
                  key: const ValueKey('apk-file'),
                  leading: const Icon(Icons.inventory_2_outlined, size: 36, color: _muted),
                  title: Text(spec.fileName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(spec.fileSize),
                  onTap: () => _do(g.openFile),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(UiStrings.filesEmpty, key: ValueKey('apk-no-files'), textAlign: TextAlign.center),
              ),
          ],
        );
      case ApkScreen.details:
        return _details();
      case ApkScreen.home:
        return GridView.count(
          crossAxisCount: 4,
          padding: const EdgeInsets.all(18),
          children: [
            for (final (id, key) in [('apklisto', 'apk-home-apklisto'), ('browser', 'apk-home-browser')])
              GuideRing(
                active: id == 'apklisto' && _waits(ApkStepKind.openSite),
                padding: const EdgeInsets.all(2),
                child: InkWell(
                  key: ValueKey(key),
                  onTap: id == 'apklisto' ? () => _do(g.openStore) : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(id == 'browser' ? 'balsa' : id, size: 44),
                      const SizedBox(height: 4),
                      Text(UiStrings.appNames[id] ?? '', style: const TextStyle(fontSize: 11.5, color: _ink)),
                    ],
                  ),
                ),
              ),
          ],
        );
      case ApkScreen.store:
        final it = _item;
        return ListView(
          children: [
            _title(UiStrings.appNames['apklisto'] ?? ''),
            if (it != null)
              GuideRing(
                active: _waits(ApkStepKind.openSite),
                shape: BoxShape.rectangle,
                radius: 12,
                child: ListTile(
                  key: const ValueKey('apk-store-item'),
                  leading: AppIcon(it.app, size: 44),
                  title: Text(UiStrings.appNames[it.app] ?? it.app),
                  subtitle: it.publisher == null ? null : Text(it.publisher!),
                  onTap: () => _do(g.openStoreItem),
                ),
              ),
          ],
        );
      case ApkScreen.storeItem:
        final it = _item;
        if (it == null) return const SizedBox.shrink();
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                AppIcon(it.app, size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        UiStrings.appNames[it.app] ?? it.app,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _ink),
                      ),
                      if (it.publisher != null) ...[
                        const Text(UiStrings.developer, style: TextStyle(fontSize: 12, color: _muted)),
                        Text(it.publisher!, style: const TextStyle(fontSize: 14, color: Color(0xFF2E7D32))),
                      ],
                      if (it.website != null)
                        GuideRing(
                          active: _waits(ApkStepKind.openSite),
                          shape: BoxShape.rectangle,
                          radius: 6,
                          child: InkWell(
                            key: const ValueKey('apk-website'),
                            onTap: () => _do(() => g.openWebsite(it.website!)),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                UiStrings.website,
                                style: TextStyle(color: Color(0xFF1565C0), decoration: TextDecoration.underline),
                              ),
                            ),
                          ),
                        ),
                      if (it.version != null)
                        Text(
                          UiStrings.storeVersion(it.version!),
                          style: const TextStyle(fontSize: 12.5, color: _muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(it.text, style: const TextStyle(color: _ink, fontSize: 15)),
          ],
        );
      case ApkScreen.browser:
        final page = e.chapter.phone.page(g.url);
        final official = g.url == spec.officialPage;
        return Stack(
          children: [
            BalsaFrame(
              key: ValueKey('apk-balsa-${g.url}'),
              url: g.url,
              page: page,
              text: e.text,
              barOpen: g.barOpen,
              onTapBar: () => _do(g.tapBar),
              onLink: (to) => _do(() => g.followLink(to)),
              onCompare: official && _waits(ApkStepKind.compareSeals) && !g.comparing ? () => _do(g.compare) : null,
              guideBar: _waits(ApkStepKind.tapBar),
              guideLink: _waits(ApkStepKind.openPage) ? g.step?.url : null,
              guideCompare: _waits(ApkStepKind.compareSeals),
            ),
            if (g.comparing && page?.seal != null)
              Positioned(left: 0, right: 0, bottom: 0, child: _sealsCompared(page!.seal!.value)),
          ],
        );
    }
  }

  Widget _details() {
    final spec = widget.spec;
    final wantsTap = _waits(ApkStepKind.tap) ? g.step?.field : null;
    Widget row(String field, String label, Widget value) => GuideRing(
      active: wantsTap == field,
      shape: BoxShape.rectangle,
      radius: 8,
      padding: const EdgeInsets.all(2),
      child: InkWell(
        key: ValueKey('apk-row-$field'),
        onTap: () => _do(() => g.tapRow(field)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFDDE2E8))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
              const SizedBox(height: 3),
              value,
            ],
          ),
        ),
      ),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        _title(UiStrings.fileDetails),
        Row(
          children: [
            const Icon(Icons.inventory_2_outlined, size: 48, color: _muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spec.fileName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: _ink),
                  ),
                  Text(spec.fileSize, style: const TextStyle(color: _muted)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        row(
          'origin',
          UiStrings.fileOrigin,
          Text(UiStrings.fileOriginBluetooth(spec.fileFrom), style: const TextStyle(color: _ink, fontSize: 15)),
        ),
        row(
          'publisher',
          UiStrings.filePublisher,
          Text(
            spec.filePublisher ?? UiStrings.fileNoPublisher,
            key: const ValueKey('apk-publisher'),
            style: const TextStyle(color: _ink, fontSize: 15),
          ),
        ),
        row('seal', UiStrings.fileSeal, SealRow(spec.fileSeal, key: const ValueKey('apk-file-seal'))),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: GuideRing(
                active: _waits(ApkStepKind.tryInstall),
                shape: BoxShape.rectangle,
                radius: 24,
                child: FilledButton(
                  key: const ValueKey('apk-install'),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF3F7F5C)),
                  onPressed: () => _do(g.install),
                  child: const Text(UiStrings.fileInstall),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GuideRing(
                active: _waits(ApkStepKind.deleteFile),
                shape: BoxShape.rectangle,
                radius: 24,
                child: OutlinedButton(
                  key: const ValueKey('apk-delete'),
                  onPressed: () => _do(g.delete),
                  child: const Text(UiStrings.fileDelete),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Las dos filas, una encima de otra, con los símbolos que no coinciden marcados.
  Widget _sealsCompared(String official) {
    final mine = widget.spec.fileSeal;
    final diff = {
      for (var i = 0; i < mine.length && i < official.length; i++)
        if (mine[i] != official[i]) i,
    };
    return Container(
      key: const ValueKey('apk-seals'),
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.spec.fileName, style: const TextStyle(color: _muted, fontSize: 13)),
          const SizedBox(height: 4),
          SealRow(mine, highlight: diff),
          const SizedBox(height: 10),
          Text(widget.spec.officialPage.split('/').first, style: const TextStyle(color: _muted, fontSize: 13)),
          const SizedBox(height: 4),
          SealRow(official),
        ],
      ),
    );
  }

  Widget _options(List<ApkOption> opts) {
    return Container(
      color: const Color(0xFF1C1F22),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < opts.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: OutlinedButton(
                key: ValueKey('apk-option-$i'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF5A6168)),
                  minimumSize: const Size.fromHeight(46),
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () => _do(() => g.choose(i)),
                child: Text(t(opts[i].text)),
              ),
            ),
        ],
      ),
    );
  }

  /// El aviso de apps desconocidas: **Ajustes** no activa nada.
  Widget _warning() => _dialog(
    key: 'apk-warning',
    text: UiStrings.unknownApps,
    actions: [
      (UiStrings.settings, 'apk-warn-settings', () => _do(() => g.warningAnswer(settings: true))),
      (UiStrings.cancel, 'apk-warn-cancel', () => _do(() => g.warningAnswer(settings: false))),
    ],
  );

  Widget _deleteAsk() => _dialog(
    key: 'apk-delete-ask',
    text: UiStrings.fileDeleteAsk(widget.spec.fileName),
    actions: [
      (UiStrings.cancel, 'apk-delete-cancel', () => _do(() => g.confirmDeleteAnswer(false))),
      (UiStrings.fileDelete, 'apk-delete-confirm', () => _do(() => g.confirmDeleteAnswer(true))),
    ],
  );

  Widget _dialog({required String key, required String text, required List<(String, String, VoidCallback)> actions}) {
    return ColoredBox(
      color: const Color(0x80000000),
      child: Center(
        child: Container(
          key: ValueKey(key),
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.shield_outlined, color: _muted),
              const SizedBox(height: 10),
              Text(text, style: const TextStyle(color: _ink, fontSize: 15.5, height: 1.35)),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.end,
                children: [
                  for (final (label, k, onTap) in actions)
                    TextButton(key: ValueKey(k), onPressed: onTap, child: Text(label)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// El teléfono de pruebas: otro marco, más viejo y gastado, con las peticiones una detrás de otra.
  /// El jugador marca las raras (no contesta Permitir ni No permitir).
  Widget _testPhone() {
    final spec = widget.spec;
    return ColoredBox(
      color: const Color(0x99000000),
      child: Center(
        child: Container(
          key: const ValueKey('apk-test-phone'),
          width: 290,
          margin: const EdgeInsets.symmetric(vertical: 24),
          padding: const EdgeInsets.fromLTRB(10, 18, 10, 18),
          decoration: BoxDecoration(
            color: const Color(0xFF5B5148),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFF3B342E), width: 4),
          ),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFD9D4CB), borderRadius: BorderRadius.circular(8)),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      AppIcon(spec.storeApp, size: 26),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          UiStrings.testPhoneOf(spec.guideName),
                          style: const TextStyle(color: _ink, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final r in spec.requests)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        key: ValueKey('apk-req-${r.id}'),
                        onTap: () => _do(() => g.tapRequest(r.id)),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: g.markedRequests.contains(r.id)
                                  ? const Color(0xFFC62828)
                                  : const Color(0xFFBDB6AC),
                              width: g.markedRequests.contains(r.id) ? 2.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(t(r.text), style: const TextStyle(color: _ink, fontSize: 14)),
                              ),
                              if (g.markedRequests.contains(r.id))
                                const Icon(Icons.close, key: ValueKey('apk-req-marked'), color: Color(0xFFC62828)),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
