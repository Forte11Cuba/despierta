// Recorrido de pantallas: el menú de inicio con sus subpantallas y los capítulos 0 a 6 enteros, a
// 360×640 con las fuentes de verdad. En cada estado nuevo guarda una captura y busca a máquina lo
// que se ve mal en el teléfono: desbordes, textos cortados o con elipsis, textos fuera de la
// pantalla o recortados por su caja, zonas tocables de menos de 48 dp, poco contraste e imágenes
// que faltan.
//
// Solo corre con TOUR_OUT=<carpeta> (es largo):
//   TOUR_OUT=/tmp/recorrido flutter test test/phone/screen_tour_test.dart
// Deja <carpeta>/<capítulo>/NNN-<escena>-<estado>.png y <carpeta>/<capítulo>/findings.json.
// Con TOUR_ONLY=<capítulo> (p. ej. 03-twelve-words o menu) corre solo ese.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter1_test.dart' show Ch1Driver, chapter1Engine, loadChapter1, prologueEnd;
import '../engine/chapter3_test.dart' show chapter2End, chapter3Step;
import '../engine/chapter4_test.dart' show chapter4Step;
import '../engine/chapter5_test.dart' show chapter5Step;
import '../engine/chapter6_test.dart' as ch6 show step;
import '../engine/prologue_test.dart' show Bot, follow, loadPrologue;
import 'blackout_as_person_test.dart' show playCuadra, playSobre, playVales;
import 'person_driver.dart';
import 'plaza_as_person_test.dart' show mockClipboard, playLata, playPruebas;

final _out = Platform.environment['TOUR_OUT'];
final _only = Platform.environment['TOUR_ONLY'];
const _w = 360.0, _h = 640.0;

class Finding {
  Finding(this.kind, this.detail, this.where, this.shot);
  final String kind, detail, where;
  String shot;
  Map<String, String> toJson() => {'kind': kind, 'detail': detail, 'where': where, 'shot': shot};
}

/// Lo que mira y guarda el recorrido de un capítulo.
class Tour {
  Tour(this.tester, this.folder) {
    Directory('$_out/$folder').createSync(recursive: true);
  }

  final WidgetTester tester;
  final String folder;
  GameController? c;
  int n = 0;
  String? _sig, _lineSig, _lastShot;
  ui.Image? _last;
  String? _lastName;
  bool _lastSaved = true;
  final findings = <String, Finding>{};
  String label = 'menu';
  bool busy = false;
  SemanticsHandle? semantics;
  int tapNodes = 0;

  String get _where {
    final e = c?.engine;
    if (e == null || !(c!.inPhone)) return label;
    return '${e.scene.id}/${e.currentLine?.id ?? '-'}';
  }

  void add(String kind, String detail) {
    final key = '$kind|$detail';
    findings.putIfAbsent(key, () => Finding(kind, detail, _where, _lastShot ?? ''));
  }

  String _slug(String s) => s.replaceAll(RegExp(r'[^A-Za-z0-9áéíóúñ_-]+'), '-');

  /// Estado "de pantalla": cambia cuando hay algo nuevo que mirar.
  (String, String) _signature() {
    final ctrl = c;
    if (ctrl == null || !ctrl.inPhone) return ('menu|$label', 'menu|$label');
    final e = ctrl.engine;
    final l = e.currentLine;
    final parts = <String>[
      e.scene.id,
      if (e.phase != Phase.story) e.phase.name,
      if (e.scene.kind == 'phone') e.screenApp ?? '',
      if (e.scene.kind == 'phone' && e.openChatKey != null) 'chat',
      if (e.thought != null || e.flashThought != null) 'pensamiento',
      if (e.aside != null) 'aparte',
      if (e.choices != null) 'opciones',
      if (e.banner != null) 'aviso',
      if (e.installing != null) 'instalando',
      if (e.loading) 'cargando',
      if (e.scene.kind == 'comic') l?.id ?? '',
      if (e.phase == Phase.quiz) 'p${e.quizSession?.current?.id}',
      if (e.minigame != null) 'juego-${_visibleTextHash()}',
    ];
    final sig = parts.join('|');
    return (sig, '$sig|${l?.id}|${e.state.phone.chats.fold<int>(0, (a, ch) => a + ch.messages.length)}');
  }

  int _visibleTextHash() {
    final texts = <String>[
      for (final el in find.byType(RichText).evaluate()) (el.widget as RichText).text.toPlainText(),
    ];
    return Object.hashAll(texts) & 0xFFFF;
  }

  String _nameFor(String sig) {
    final parts = sig.split('|');
    final scene = parts.first;
    final rest = parts.skip(1).where((p) => !p.startsWith('juego-')).join('-');
    final mg = parts.any((p) => p.startsWith('juego-')) ? 'juego' : '';
    return _slug([scene, rest, mg].where((s) => s.isNotEmpty).join('-'));
  }

  Future<ui.Image> _grab() async {
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    return (await tester.runAsync(() => layer.toImage(view.paintBounds)))!;
  }

  /// En los tests las imágenes se decodifican fuera del reloj falso: sin esto salen en blanco.
  Future<void> _decodeImages() async {
    final els = find.byType(Image).evaluate().toList();
    if (els.isEmpty) return;
    await tester.runAsync(() async {
      for (final el in els) {
        if (!el.mounted) continue;
        await precacheImage((el.widget as Image).image, el, onError: (_, _) {});
      }
    });
    await tester.pump();
  }

  Future<void> _save(ui.Image img, String name) async {
    final png = await tester.runAsync(() => img.toByteData(format: ui.ImageByteFormat.png));
    File('$_out/$folder/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  }

  /// Mira la pantalla: excepciones, comprobaciones y, si el estado es nuevo, una captura.
  Future<void> observe({bool force = false}) async {
    if (busy) return;
    busy = true;
    try {
      final ex = tester.takeException();
      if (ex != null) add('excepción', '$ex'.split('\n').first);
      if (c == null && !force) return;
      final (sig, lineSig) = _signature();
      if (!force && lineSig == _lineSig) return;
      // Una viñeta con la imagen sola (antes del primer toque): sin captura, el texto viene ya.
      final comicImageOnly = c?.inPhone == true && c!.engine.scene.kind == 'comic' && has('comic-reveal');
      _lineSig = lineSig;
      if (comicImageOnly) return;
      await _decodeImages();
      final img = await _grab();
      if (sig != _sig || force) {
        // La última vista del estado anterior, si cambió desde su primera captura (el chat lleno).
        if (!_lastSaved && _last != null) await _save(_last!, '${_lastName!}-fin');
        _last?.dispose();
        _last = null;
        _sig = sig;
        n++;
        final name = '${n.toString().padLeft(3, '0')}-${_nameFor(sig)}';
        _lastShot = '$folder/$name.png';
        await _save(img, name);
        _lastName = name;
        _lastSaved = true;
        img.dispose();
        await _checks(full: true);
      } else {
        _last?.dispose();
        _last = img;
        _lastSaved = false;
        await _checks(full: false);
      }
    } finally {
      busy = false;
    }
  }

  Future<void> flush() async {
    if (!_lastSaved && _last != null) await _save(_last!, '${_lastName!}-fin');
    _last?.dispose();
    _last = null;
    _lastSaved = true;
    final list = findings.values.map((f) => f.toJson()).toList();
    File('$_out/$folder/findings.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert(list));
    // ignore: avoid_print
    print('$folder: $n capturas, ${findings.length} hallazgos, $tapNodes zonas tocables vistas');
    semantics?.dispose();
    semantics = null;
  }

  Future<void> _checks({required bool full}) async {
    _checkTexts();
    _checkImages();
    _checkSemantics();
    if (full) {
      final ev = await textContrastGuideline.evaluate(tester);
      if (!ev.passed) {
        final lines = ev.reason!.split('\n');
        for (var i = 0; i < lines.length; i++) {
          if (!lines[i].contains('Expected contrast')) continue;
          final node = i > 0 ? lines[i - 1] : '';
          final label = RegExp(r'label: "([^"]*)"').firstMatch(node)?.group(1) ?? node;
          final ratio = RegExp(r'found ([\d.]+) for a font size of ([\d.]+)').firstMatch(lines[i]);
          add(
            'contraste',
            '"${label.length > 50 ? '${label.substring(0, 50)}…' : label}" ${ratio?.group(1)} (letra ${ratio?.group(2)})',
          );
        }
      }
    }
  }

  void _checkTexts() {
    for (final el in find.byType(RichText).evaluate()) {
      final ro = el.renderObject;
      if (ro is! RenderParagraph || !ro.hasSize || !ro.attached) continue;
      final text = ro.text.toPlainText().trim();
      if (text.isEmpty) continue;
      final short = text.length > 60 ? '${text.substring(0, 60)}…' : text;
      if (ro.didExceedMaxLines) add('texto cortado', '"$short" (maxLines ${ro.maxLines}, ${ro.overflow.name})');
      if (!ro.softWrap && ro.maxLines == null) {
        final need = ro.getMaxIntrinsicWidth(double.infinity);
        if (need > ro.size.width + 1) {
          add('texto más ancho que su caja', '"$short" (${need.round()} > ${ro.size.width.round()})');
        }
      }
      final r = MatrixUtils.transformRect(ro.getTransformTo(null), Offset.zero & ro.size);
      if (r.width < 2 || r.height < 2) continue;
      // Dentro de algo que se desplaza, estar fuera es lo normal.
      var inViewport = false;
      RenderObject? p = ro.parent;
      Rect? clip;
      String? clipBy;
      while (p != null) {
        if (p is RenderAbstractViewport) {
          inViewport = true;
          break;
        }
        if (clip == null &&
            p is RenderBox &&
            p.hasSize &&
            (p is RenderClipRect || p is RenderClipRRect || p is RenderClipPath)) {
          final pr = MatrixUtils.transformRect(p.getTransformTo(null), Offset.zero & p.size);
          if (pr.width > 4 && pr.height > 4 && !_inside(r, pr)) {
            clip = pr;
            clipBy = p.runtimeType.toString();
          }
        }
        p = p.parent;
      }
      if (inViewport) continue;
      final screen = const Rect.fromLTWH(0, 0, _w, _h);
      if (r.overlaps(screen) && !_inside(r, screen)) {
        add('texto fuera de pantalla', '"$short" en ${_fmt(r)}');
      } else if (clip != null && r.overlaps(clip)) {
        add('texto recortado por su caja', '"$short" ${_fmt(r)} en $clipBy ${_fmt(clip)}');
      }
      if (RegExp(r'^IMG-\d{3}').hasMatch(text)) add('imagen pendiente (gris)', text);
    }
  }

  bool _inside(Rect r, Rect box) =>
      r.left >= box.left - 2 && r.top >= box.top - 2 && r.right <= box.right + 2 && r.bottom <= box.bottom + 2;

  String _fmt(Rect r) => '(${r.left.round()},${r.top.round()} ${r.width.round()}×${r.height.round()})';

  void _checkImages() {
    for (final el in find.byType(Image).evaluate()) {
      ImageProvider p = (el.widget as Image).image;
      if (p is ResizeImage) p = p.imageProvider;
      if (p is AssetImage && p.package == null) {
        final path = p.assetName;
        if (!File(path).existsSync()) {
          final kit = path.contains('/kit/');
          add(kit ? 'pieza de kit que falta' : 'imagen que falta', path);
        }
      }
    }
  }

  void _checkSemantics() {
    final owner = tester.binding.rootPipelineOwner;
    SemanticsNode? root;
    void findRoot(PipelineOwner o) {
      root ??= o.semanticsOwner?.rootSemanticsNode;
      o.visitChildren(findRoot);
    }

    findRoot(owner);
    final r0 = root;
    if (r0 == null) return;
    final dpr = tester.view.devicePixelRatio;
    final screen = const Rect.fromLTWH(0, 0, _w, _h);
    void visit(SemanticsNode node, Matrix4 parent) {
      final t = node.transform == null ? parent : (parent.clone()..multiply(node.transform!));
      final rp = MatrixUtils.transformRect(t, node.rect);
      final r = Rect.fromLTRB(rp.left / dpr, rp.top / dpr, rp.right / dpr, rp.bottom / dpr);
      final d = node.getSemanticsData();
      if (!node.isInvisible && !d.flagsCollection.isHidden && d.hasAction(SemanticsAction.tap)) {
        tapNodes++;
        final label = (d.label.isEmpty ? d.tooltip : d.label).replaceAll('\n', ' ');
        final short = label.length > 40 ? '${label.substring(0, 40)}…' : label;
        final visible = r.intersect(screen);
        if (r.overlaps(screen) && !_inside(r, screen)) {
          add('zona tocable fuera de pantalla', '"$short" en ${_fmt(r)}');
        }
        if (visible.width > 1 && visible.height > 1 && (r.width < 47.5 || r.height < 47.5)) {
          add('zona tocable < 48 dp', '"$short" ${r.width.round()}×${r.height.round()}');
        }
      }
      node.visitChildren((ch) {
        visit(ch, t);
        return true;
      });
    }

    visit(r0, Matrix4.identity());
  }
}

/// Pequeña ayuda para un toque que puede fallar sin romper el recorrido.
Future<bool> _try(Tour t, String what, Future<void> Function() f) async {
  try {
    await f();
    return true;
  } on TestFailure catch (err) {
    t.add('el recorrido no pudo', '$what: ${'$err'.split('\n').first}');
    return false;
  }
}

/// Juega un minijuego sin conductor propio tocando lo que se pueda tocar, por turnos.
Future<void> explore(Tour t, GameController c, {int max = 90}) async {
  final tester = t.tester;
  final e = c.engine;
  final scene = e.scene.id;
  final taps = <String, int>{};
  for (var i = 0; i < max && e.scene.id == scene && e.minigame != null; i++) {
    await t.observe();
    final cands = <(String, Element)>[];
    for (final el in find.byWidgetPredicate((w) => w.key is ValueKey<String>).evaluate()) {
      final k = (el.widget.key! as ValueKey<String>).value;
      if (k.startsWith('menu-') || k.startsWith('nav-') || k == 'hint-bubble') continue;
      if (!_tappable(el)) continue;
      final ro = el.renderObject;
      if (ro is! RenderBox || !ro.hasSize || !ro.attached) continue;
      final center = ro.localToGlobal(ro.size.center(Offset.zero));
      if (!const Rect.fromLTWH(0, 0, _w, _h).contains(center)) continue;
      if (!tester.hitTestOnBinding(center).path.any((h) => h.target == ro)) continue;
      cands.add((k, el));
    }
    if (has('hint-bubble')) await dismissHint(tester);
    if (cands.isEmpty) {
      await tapCenter(tester);
      continue;
    }
    cands.sort((a, b) => (taps[a.$1] ?? 0).compareTo(taps[b.$1] ?? 0));
    final (k, el) = cands.first;
    taps[k] = (taps[k] ?? 0) + 1;
    final ro = el.renderObject! as RenderBox;
    await tester.tapAt(ro.localToGlobal(ro.size.center(Offset.zero)));
    await wait(tester, 600);
  }
}

bool _tappable(Element root) {
  var found = false;
  void visit(Element el, int depth) {
    if (found || depth > 6) return;
    final w = el.widget;
    if ((w is GestureDetector && (w.onTap != null || w.onTapDown != null || w.onTapUp != null)) ||
        (w is InkResponse && w.onTap != null) ||
        (w is ButtonStyleButton && w.enabled) ||
        (w is IconButton && w.onPressed != null)) {
      found = true;
      return;
    }
    el.visitChildren((ch) => visit(ch, depth + 1));
  }

  visit(root, 0);
  return found;
}

/// Juega el capítulo: viñetas y pensamientos con toques (para ver el texto), minijuegos con sus
/// conductores de toques (o [explore]) y el resto con el conductor del motor de cada capítulo.
Future<void> drive(
  Tour t,
  GameController c,
  void Function(StoryEngine) step, {
  Map<String, Future<void> Function(WidgetTester, GameController)> players = const {},
  int maxSteps = 4000,
}) async {
  final tester = t.tester;
  final e = c.engine;
  for (var i = 0; i < maxSteps && e.phase != Phase.ended; i++) {
    await t.observe();
    final w = e.naranjita;
    if (w != null && w.hasWallet && w.address == null) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      continue;
    }
    if (e.minigame != null) {
      final id = e.scene.minigame;
      final player = players[id];
      final scene = e.scene.id;
      if (player != null) {
        await _try(t, 'minijuego $id', () => player(tester, c));
      } else {
        await explore(t, c);
      }
      if (e.scene.id == scene && e.minigame != null) {
        t.add('el recorrido no pudo', 'minijuego $id: no se terminó con toques; se completa por el motor');
      } else {
        continue;
      }
    }
    if (e.phase == Phase.story &&
        e.scene.kind == 'comic' &&
        e.choices == null &&
        (has('comic-reveal') || e.waitsForTap)) {
      final before = '${e.scene.id}/${e.currentLine?.id}/${has('comic-reveal')}';
      if (await _try(t, 'viñeta', () async {
        if (has('comic-reveal')) {
          await tapKey(tester, 'comic-reveal');
        } else {
          await tapCenter(tester);
        }
      })) {
        if ('${e.scene.id}/${e.currentLine?.id}/${has('comic-reveal')}' != before) continue;
      }
    }
    if (has('thought-overlay') && e.choices == null) {
      if (await _try(t, 'pensamiento', () => tapKey(tester, 'thought-overlay'))) continue;
    }
    try {
      step(e);
    } on TestFailure catch (err) {
      t.add('el recorrido no pudo', 'conductor: ${'$err'.split('\n').first}');
      break;
    }
    await wait(tester, 300);
  }
  await t.observe();
  if (e.phase != Phase.ended) t.add('el recorrido no pudo', 'no se llegó al final (${e.scene.id})');
  await wait(tester, 4000);
  await t.observe(force: true);
}

Future<GameController> _boot(WidgetTester tester, {MemorySaveStore? store, String start = ''}) async {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final c = (await tester.runAsync(() => GameController.load(store: store ?? MemorySaveStore(), start: start)))!;
  await tester.pumpWidget(DespiertaApp(controller: c));
  await tester.pump();
  return c;
}

Future<Tour> _tour(WidgetTester tester, String folder) async {
  final t = Tour(tester, folder);
  t.semantics = tester.ensureSemantics();
  afterWait = () => t.observe();
  addTearDown(() => afterWait = null);
  return t;
}

void _chapter2Step(StoryEngine e) {
  if (e.installing != null) return e.installDone();
  if (e.minigame != null) return e.completeMinigame();
  if (e.banner?.opensApp == true && e.awaits(AwaitKind.notification)) return e.tapBanner();
  if (e.choices != null) return e.choose(0);
  final a = e.pendingAwait;
  switch (a?.kind) {
    case AwaitKind.app:
      if (e.screenApp != 'home' && e.screenApp != a!.value) return e.goBack();
      e.openApp(a!.value!);
      if (a.value == 'naranjita' && e.naranjita!.whatsNewPending) e.naranjitaContinue();
    case AwaitKind.update:
      e.update(a!.value!);
    case AwaitKind.txDetails:
      e.naranjitaTxDetails();
    case AwaitKind.viewBlock:
      e.naranjitaViewBlock();
    case AwaitKind.findTx:
      e.naranjitaFindTx();
    default:
      e.advance();
  }
}

/// El menú: toca [key], captura (y desplaza hasta el final, con capturas), y vuelve.
Future<void> _menuPage(Tour t, String key, String name, {String back = 'menu-back'}) async {
  final tester = t.tester;
  final before = t.label;
  t.label = name;
  await tester.tap(find.byKey(ValueKey(key)));
  await wait(tester, 800);
  await t.observe(force: true);
  final scroll = find.byWidgetPredicate(
    (w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == Axis.vertical,
  );
  for (var i = 0; i < 12 && scroll.evaluate().isNotEmpty; i++) {
    final pos = tester.state<ScrollableState>(scroll.first).position;
    if (pos.pixels >= pos.maxScrollExtent - 1) break;
    await tester.drag(scroll.first, const Offset(0, -450));
    await wait(tester, 500);
    t.label = '$name-${i + 2}';
    await t.observe(force: true);
  }
  if (has(back)) {
    await tester.tap(find.byKey(ValueKey(back)));
  } else {
    await tester.binding.handlePopRoute();
  }
  await wait(tester, 800);
  t.label = before;
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    // En Android, `monospace` es Droid Sans Mono; DejaVu Sans Mono tiene el mismo ancho por letra.
    // Un estilo sin familia usa en los tests la letra de cajitas (FlutterTest); en Android, Roboto.
    final mf = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('FlutterTest');
    for (final f in ['Roboto-Regular.ttf', 'Roboto-Bold.ttf', 'Roboto-Italic.ttf']) {
      if (File('$mf/$f').existsSync()) {
        roboto.addFont(Future.value(ByteData.view(File('$mf/$f').readAsBytesSync().buffer)));
      }
    }
    await roboto.load();
    const mono = '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf';
    if (File(mono).existsSync()) {
      final bytes = File(mono).readAsBytesSync();
      await (FontLoader('monospace')..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
    }
  });
  bool skip(String id) => _out == null || (_only != null && _only != id);

  testWidgets('menú de inicio y sus subpantallas', skip: skip('menu'), (tester) async {
    final t = await _tour(tester, 'menu');
    for (final withGame in [false, true]) {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      final store = MemorySaveStore();
      if (withGame) {
        final c0 = (await tester.runAsync(
          () => GameController.load(store: MemorySaveStore(), start: '06-the-plaza/s3-comprar'),
        ))!;
        await store.write('save', jsonDecode(jsonEncode(c0.engine.state.toJson())) as Map<String, Object?>);
        c0.dispose();
      }
      final c = (await tester.runAsync(() => GameController.open(store: store)))!;
      await tester.pumpWidget(DespiertaApp(controller: c));
      final tag = withGame ? 'con-partida' : 'sin-partida';
      await wait(tester, 800);
      t.label = 'menu-$tag';
      await t.observe(force: true);
      for (final (k, name) in [
        ('menu-stories', 'historias'),
        ('menu-words', 'palabras'),
        ('menu-real-apps', 'apps-de-verdad'),
        ('menu-settings', 'ajustes'),
        ('menu-credits', 'creditos'),
      ]) {
        if (!has(k)) {
          t.add('el recorrido no pudo', 'menú $tag: no está $k');
          continue;
        }
        await _try(t, 'menú $name', () => _menuPage(t, k, '$name-$tag'));
        if (!has('menu-screen')) {
          // Historias vuelve sola al elegir; si no, atrás.
          await tester.binding.handlePopRoute();
          await wait(tester, 800);
        }
      }
      if (withGame) {
        await tester.tap(find.byKey(const ValueKey('menu-new-game')));
        await wait(tester, 800);
        t.label = 'nueva-partida-confirmar';
        await t.observe(force: true);
        if (has('erase-cancel')) await tester.tap(find.byKey(const ValueKey('erase-cancel')));
        await wait(tester, 800);
      } else {
        await tester.tap(find.byKey(const ValueKey('menu-new-game')));
        await wait(tester, 800);
        t.label = 'configura';
        await t.observe(force: true);
      }
      await tester.pumpWidget(const SizedBox());
      c.dispose();
    }
    await t.flush();
  });

  testWidgets('00 Prólogo', skip: skip('00-prologue'), (tester) async {
    final t = await _tour(tester, '00-prologue');
    final c = await _boot(tester);
    t.c = c;
    final bot = Bot(c.engine, pick: follow);
    await drive(t, c, (e) => bot.step());
    await t.flush();
  });

  testWidgets('01 El dinero que se derrite', skip: skip('01-melting-money'), (tester) async {
    final t = await _tour(tester, '01-melting-money');
    final ch1 = loadChapter1();
    final st = GameState.continueFrom(prologueEnd(loadPrologue(), 0), loadPrologue(), ch1);
    final c = await _boot(tester, store: MemorySaveStore()..files['save'] = jsonEncode(st.toJson()));
    t.c = c;
    final d = Ch1Driver(c.engine);
    await drive(t, c, (e) => d.step());
    await t.flush();
  });

  testWidgets('02 El libro de todos', skip: skip('02-everyones-ledger'), (tester) async {
    final t = await _tour(tester, '02-everyones-ledger');
    final e1 = chapter1Engine();
    Ch1Driver(e1).run();
    final c = await _boot(tester, store: MemorySaveStore()..files['save'] = jsonEncode(e1.state.toJson()));
    c.continueToNext();
    await wait(tester, 300);
    t.c = c;
    await drive(t, c, _chapter2Step);
    await t.flush();
  });

  testWidgets('03 Las 12 palabras', skip: skip('03-twelve-words'), (tester) async {
    final t = await _tour(tester, '03-twelve-words');
    final c = await _boot(tester, store: MemorySaveStore()..files['save'] = jsonEncode(chapter2End().toJson()));
    c.continueToNext();
    await wait(tester, 300);
    t.c = c;
    await drive(t, c, (e) => chapter3Step(e));
    await t.flush();
  });

  testWidgets('04 El rayo', skip: skip('04-the-lightning'), (tester) async {
    final t = await _tour(tester, '04-the-lightning');
    final c = await _boot(tester, start: '04-the-lightning/s1-tormenta');
    t.c = c;
    await drive(t, c, chapter4Step);
    await t.flush();
  });

  testWidgets('05 El apagón', skip: skip('05-the-blackout'), (tester) async {
    final t = await _tour(tester, '05-the-blackout');
    final c = await _boot(tester, start: '05-the-blackout/s1-apagon');
    t.c = c;
    await drive(t, c, chapter5Step, players: {'cuadra': playCuadra, 'vales': playVales, 'sobre': playSobre});
    await t.flush();
  });

  testWidgets('06 Timbiriche', skip: skip('06-the-plaza'), (tester) async {
    mockClipboard(tester);
    final t = await _tour(tester, '06-the-plaza');
    final c = await _boot(tester, start: '06-the-plaza/s1-manana');
    t.c = c;
    final tried = <String>{};
    await drive(t, c, (e) => ch6.step(e, tried), players: {'lata': playLata, 'pruebas': playPruebas});
    await t.flush();
  });
}
