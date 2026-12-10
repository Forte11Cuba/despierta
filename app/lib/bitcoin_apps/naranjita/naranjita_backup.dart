// Pantallas nuevas de Naranjita 1.2 (specs/03-twelve-words.md §7, script.md §2.5): Bienvenida con
// Crear / Recuperar, "Antes de recibir, tu copia de seguridad", Comprueba tu copia, Recuperar una
// wallet (doce casillas con teclado de sugerencias BIP-39, cada una se corrige por separado) y el
// borrado con dos confirmaciones. Textos del motor (ui_strings.dart). Las pantallas con palabras se
// protegen contra capturas (FLAG_SECURE).

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../phone/app_icons.dart';
import '../../phone/guide_ring.dart';
import '../../phone/phone_navigator.dart';
import '../../phone/secure_screen.dart';
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'naranjita_app.dart' show NjBar, NjColors;
import 'naranjita_state.dart';
import 'wallet/bip39_english.dart';

/// Lo que Naranjita 1.2 le pide al motor.
class Nj12Actions {
  const Nj12Actions({
    required this.create,
    required this.createTap,
    required this.later,
    required this.restoreTap,
    required this.restore,
    required this.wipe,
    required this.verified,
    this.verifyWords = 3,
    this.guideCreate = false,
    this.guideWipe = false,
    this.guideRestore = false,
  });

  /// **Ver mis 12 palabras**: crea la wallet. False si no se puede (no se sale del aviso).
  final bool Function() create;

  /// **Crear una wallet nueva** en la Bienvenida: false si ahora no toca (sale un pensamiento).
  final bool Function() createTap;
  final VoidCallback later;

  /// **Recuperar una wallet**: false si ahora no toca (sale un pensamiento).
  final bool Function() restoreTap;
  final RestoreResult Function(List<String> words) restore;
  final VoidCallback wipe;
  final VoidCallback verified;
  final int verifyWords;
  final bool guideCreate;
  final bool guideWipe;
  final bool guideRestore;
}

Widget _orange(String key, String label, VoidCallback? onPressed, {bool guide = false, double height = 50}) =>
    GuideRing(
      color: NjColors.bandText,
      active: guide,
      shape: BoxShape.rectangle,
      radius: 28,
      child: FilledButton(
        key: ValueKey(key),
        style: FilledButton.styleFrom(
          backgroundColor: DColors.orange,
          foregroundColor: Colors.black,
          minimumSize: Size.fromHeight(height),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );

/// Bienvenida de la 1.2: **Crear una wallet nueva** y **Recuperar una wallet**.
class Welcome12 extends StatelessWidget {
  const Welcome12({super.key, required this.version, required this.onCreate, required this.onRestore, this.a});

  final String version;
  final VoidCallback onCreate;
  final VoidCallback onRestore;
  final Nj12Actions? a;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('nj-welcome12'),
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Spacer(),
          const AppIcon('naranjita', size: 96),
          const SizedBox(height: 18),
          Text(
            UiStrings.njTitle(version),
            style: const TextStyle(color: NjColors.text, fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          _orange('nj-create', UiStrings.njCreate, onCreate, guide: a?.guideCreate ?? false),
          const SizedBox(height: 12),
          GuideRing(
            color: NjColors.bandText,
            active: a?.guideRestore ?? false,
            shape: BoxShape.rectangle,
            radius: 28,
            child: OutlinedButton(
              key: const ValueKey('nj-restore'),
              style: OutlinedButton.styleFrom(
                foregroundColor: NjColors.text,
                side: const BorderSide(color: NjColors.muted),
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: onRestore,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(UiStrings.njRestore, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text(UiStrings.njRestoreSub, style: TextStyle(fontSize: 12.5, color: NjColors.muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Antes de recibir, tu copia de seguridad": el aviso, **Ver mis 12 palabras** y **Más tarde**.
class BackupWarning extends StatelessWidget {
  const BackupWarning({
    super.key,
    required this.onShow,
    required this.onLater,
    required this.onBack,
    this.guide = false,
  });

  final VoidCallback onShow;
  final VoidCallback onLater;
  final VoidCallback onBack;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('nj-backup-warning'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: '', onBack: onBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  UiStrings.njBackupTitle,
                  style: TextStyle(color: NjColors.text, fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                for (final l in UiStrings.njBackupLines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(l, style: const TextStyle(color: NjColors.text, fontSize: 15.5, height: 1.4)),
                  ),
                const SizedBox(height: 14),
                _orange('nj-show-words', UiStrings.njShowWords, onShow, guide: guide),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    key: const ValueKey('nj-later'),
                    onPressed: onLater,
                    child: const Text(UiStrings.njLater, style: TextStyle(color: NjColors.muted, fontSize: 13.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Franja "Sin copia de seguridad" con **Hacerla** (arriba del inicio).
class NoBackupStrip extends StatelessWidget {
  const NoBackupStrip({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('nj-no-backup'),
      color: const Color(0xFF5A3A12),
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: NjColors.bandText, size: 18),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(UiStrings.njNoBackup, style: TextStyle(color: NjColors.text)),
          ),
          TextButton(
            key: const ValueKey('nj-do-backup'),
            onPressed: onTap,
            child: const Text(UiStrings.njDoBackup, style: TextStyle(color: NjColors.bandText)),
          ),
        ],
      ),
    );
  }
}

/// Comprueba tu copia: [count] posiciones al azar, cuatro opciones cada una. "Mira tu hoja, no la
/// pantalla." Al terminar, "Copia comprobada."
class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key, required this.words, required this.count, required this.onDone, required this.onBack});

  final List<String> words;
  final int count;
  final VoidCallback onDone;
  final VoidCallback onBack;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final _rnd = Random();
  late final List<int> _positions = ([
    for (var i = 1; i <= widget.words.length; i++) i,
  ]..shuffle(_rnd)).take(widget.count.clamp(1, widget.words.length)).toList();
  int _q = 0;
  int? _wrong;
  bool _done = false;
  late List<String> _options = _optionsFor(_positions.first);

  List<String> _optionsFor(int p) {
    final o = <String>{widget.words[p - 1]};
    while (o.length < 4) {
      final w = bip39English[_rnd.nextInt(bip39English.length)];
      if (!widget.words.contains(w)) o.add(w);
    }
    return o.toList()..shuffle(_rnd);
  }

  void _answer(String w) {
    final p = _positions[_q];
    setState(() {
      if (w != widget.words[p - 1]) {
        _wrong = p;
        return;
      }
      _wrong = null;
      _q++;
      if (_q >= _positions.length) {
        _done = true;
        widget.onDone();
      } else {
        _options = _optionsFor(_positions[_q]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SecureScreen(
      child: Column(
        key: const ValueKey('nj-verify'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NjBar(title: UiStrings.njVerifyTitle, onBack: widget.onBack),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            child: Text(
              _done ? UiStrings.njVerified : UiStrings.njVerifyLook,
              key: ValueKey(_done ? 'nj-verified' : 'nj-verify-look'),
              style: TextStyle(color: _done ? NjColors.ok : NjColors.muted, fontSize: 16),
            ),
          ),
          if (!_done) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(
                UiStrings.njVerifyAsk(_positions[_q]),
                key: ValueKey('nj-verify-ask-${_positions[_q]}'),
                style: const TextStyle(color: NjColors.text, fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final w in _options)
                    SizedBox(
                      width: 140,
                      child: OutlinedButton(
                        key: ValueKey('nj-verify-$w'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: NjColors.text,
                          side: const BorderSide(color: NjColors.muted),
                          minimumSize: const Size.fromHeight(46),
                        ),
                        onPressed: () => _answer(w),
                        child: Text(w),
                      ),
                    ),
                ],
              ),
            ),
            if (_wrong != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  UiStrings.njVerifyWrong(_wrong!),
                  key: const ValueKey('nj-verify-wrong'),
                  style: const TextStyle(color: Color(0xFFE6A39B), fontSize: 15),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Recuperar una wallet: doce casillas numeradas y un teclado con sugerencias de la lista BIP-39
/// (solo acepta palabras de la lista). Tocar una casilla la abre para reescribir solo esa.
class RestoreScreen extends StatefulWidget {
  const RestoreScreen({
    super.key,
    required this.onRestore,
    required this.onBack,
    required this.onRestored,
    this.guide = false,
  });

  final RestoreResult Function(List<String> words) onRestore;
  final VoidCallback onBack;

  /// Recuperada: "Buscando tus movimientos…" y después el inicio.
  final VoidCallback onRestored;
  final bool guide;

  @override
  State<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends State<RestoreScreen> {
  final List<String?> _words = List.filled(12, null);
  int _slot = 0;

  /// Lo tecleado en cada casilla y aún sin elegir: cambiar de casilla no lo pierde.
  final Map<int, String> _drafts = {};

  String get _typed => _drafts[_slot] ?? '';
  set _typed(String v) => v.isEmpty ? _drafts.remove(_slot) : _drafts[_slot] = v;
  String? _error;
  bool _searching = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<String> get _suggestions =>
      _typed.isEmpty ? const [] : bip39English.where((w) => w.startsWith(_typed)).take(4).toList();

  void _key(String c) => setState(() {
    _error = null;
    if (_typed.length < 8) _typed += c;
  });

  void _backspace() => setState(() {
    if (_typed.isNotEmpty) _typed = _typed.substring(0, _typed.length - 1);
  });

  /// La palabra de la lista a la que lleva lo tecleado, si no hay duda (exacta o una sola que
  /// empiece así).
  static String? _resolve(String typed) {
    if (typed.isEmpty) return null;
    final m = bip39English.where((w) => w.startsWith(typed)).take(2).toList();
    if (m.contains(typed)) return typed;
    return m.length == 1 ? m.single : null;
  }

  /// Tocar una casilla: lo tecleado en la que se deja, si no hay duda, se escribe en **esa**
  /// casilla; si no, se guarda como borrador. Ninguna otra casilla cambia.
  void _select(int i) => setState(() {
    if (i == _slot) return;
    final w = _resolve(_typed);
    if (w != null) {
      _words[_slot] = w;
      _typed = '';
    }
    _slot = i;
  });

  /// Una sugerencia escribe solo en la casilla activa y pasa a la siguiente vacía **después** de
  /// ella (si no hay, a la primera vacía). Nunca toca las demás casillas.
  void _pick(String w) => setState(() {
    final at = _slot;
    _words[at] = w;
    _typed = '';
    _error = null;
    var next = -1;
    for (var k = 1; k <= 12 && next < 0; k++) {
      final i = (at + k) % 12;
      if (_words[i] == null) next = i;
    }
    if (next >= 0) _slot = next;
  });

  void _restore() {
    final r = widget.onRestore([for (final w in _words) w!]);
    setState(() {
      switch (r) {
        case RestoreResult.invalid:
          _error = UiStrings.njRestoreInvalid;
        case RestoreResult.notThisWallet:
          _error = UiStrings.njRestoreNotThis;
        case RestoreResult.ok:
          _searching = true;
          _timer = Timer(const Duration(seconds: 2), widget.onRestored);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final full = _words.every((w) => w != null);
    if (_searching) {
      return const Center(
        key: ValueKey('nj-searching'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: DColors.orange),
            SizedBox(height: 16),
            Text(UiStrings.njRestoreSearching, style: TextStyle(color: NjColors.text, fontSize: 16)),
          ],
        ),
      );
    }
    return SecureScreen(
      child: Column(
        key: const ValueKey('nj-restore-screen'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NjBar(title: UiStrings.njRestore, onBack: widget.onBack),
          // Lo de arriba se desplaza si no cabe; el teclado y Recuperar quedan siempre abajo.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 6),
                    child: Text(UiStrings.njRestoreAsk, style: TextStyle(color: NjColors.text, fontSize: 15)),
                  ),
                  // Las doce casillas, en cuatro columnas.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: GridView.count(
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 3.2,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      children: [
                        for (var i = 0; i < 12; i++)
                          InkWell(
                            key: ValueKey('nj-slot-${i + 1}'),
                            onTap: () => _select(i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: NjColors.card,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: i == _slot ? DColors.orange : const Color(0xFF3A3026)),
                              ),
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${i + 1}. ${_drafts[i] ?? _words[i] ?? ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _drafts.containsKey(i) ? NjColors.bandText : NjColors.text,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // El aviso y las sugerencias, fijos justo encima del teclado: siempre a la vista, aunque las
          // casillas tengan que desplazarse en una pantalla pequeña.
          SizedBox(
            height: _error == null ? 0 : 40,
            child: _error == null
                ? null
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    child: Text(
                      _error!,
                      key: const ValueKey('nj-restore-error'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFFE6A39B), fontSize: 13),
                    ),
                  ),
          ),
          // Sugerencias de la lista BIP-39: solo se aceptan palabras de la lista.
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              children: [
                for (final w in _suggestions)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(key: ValueKey('nj-suggest-$w'), label: Text(w), onPressed: () => _pick(w)),
                  ),
              ],
            ),
          ),
          _Keyboard(onKey: _key, onBackspace: _backspace),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: _orange(
              'nj-restore-do',
              UiStrings.njRestoreDo,
              full ? _restore : null,
              guide: widget.guide && full,
              height: 44,
            ),
          ),
        ],
      ),
    );
  }
}

/// Teclado del motor: letras de la a a la z y borrar (no hay mayúsculas ni números en la lista).
class _Keyboard extends StatelessWidget {
  const _Keyboard({required this.onKey, required this.onBackspace});

  final void Function(String) onKey;
  final VoidCallback onBackspace;

  static const _rows = ['qwertyuiop', 'asdfghjkl', 'zxcvbnm'];

  @override
  Widget build(BuildContext context) {
    Widget key(String label, VoidCallback onTap, {Key? k, double flex = 1}) => Expanded(
      flex: (flex * 10).round(),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: const Color(0xFF3A3026),
          borderRadius: BorderRadius.circular(5),
          child: InkWell(
            key: k,
            onTap: onTap,
            child: SizedBox(
              height: 31,
              child: Center(
                child: Text(label, style: const TextStyle(color: NjColors.text, fontSize: 16)),
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          for (var r = 0; r < _rows.length; r++)
            Row(
              children: [
                for (final c in _rows[r].split('')) key(c, () => onKey(c), k: ValueKey('nj-key-$c')),
                if (r == 2) key('⌫', onBackspace, k: const ValueKey('nj-key-back'), flex: 1.6),
              ],
            ),
        ],
      ),
    );
  }
}

/// Borrar la wallet: el aviso y dos confirmaciones. Devuelve true si se confirmó todo.
Future<bool> confirmWipe(BuildContext context) async {
  Future<bool> ask(String text, String yes, String key) async {
    // Cabe a 360 dp: ancho máximo de 300, el texto con desplazamiento y los botones uno debajo
    // del otro (el peligroso arriba, en rojo apagado; Cancelar debajo).
    final r = await showPhoneDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.4))),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: ValueKey(key),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF7A3B36),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(yes, textAlign: TextAlign.center),
                ),
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(UiStrings.cancel)),
              ],
            ),
          ),
        ),
      ),
    );
    return r == true;
  }

  if (!await ask('${UiStrings.njWipeWarn}\n\n${UiStrings.njWipeAsk}', UiStrings.njWipeYes, 'nj-wipe-yes')) {
    return false;
  }
  if (!context.mounted) return false;
  return ask(UiStrings.njWipeSure, UiStrings.njWipeDo, 'nj-wipe-do');
}
