// Máquina de estados de la cajita (specs/08-the-fortress.md §8.0–8.2).
//
// Fiel al funcionamiento real: dos botones (arriba = anterior, abajo = siguiente, los dos a la vez
// = elegir), tres estados de inicio (Sin configurar, Guardada, Activa), contraseña extra, PIN con
// consulta al servidor (sin gastar intento si el servidor no contesta), modo sin guardar con teclado
// BIP-39 de tres filas, verificación de dirección empezando en ✗, firma sin enseñar el cambio y
// Restablecer con número de seis cifras.

import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../engine/cajita_state.dart';
import '../../phone/ui_strings.dart';
import 'cajita_wallet.dart';

/// Pantallas de la cajita (spec §8.2).
enum CajitaScreen {
  off,
  boot,
  home,
  connectHint,
  session,
  options,
  passphraseMenu,
  passphraseFreq,
  deviceMenu,
  deviceSettings,
  deviceInfo,
  setupStart,
  setupAction,
  setupLength,
  wordsNotice,
  wordsPages,
  verifyWord,
  passphraseEntry,
  passphraseConfirm,
  pinNew,
  pinRepeat,
  pinUnlock,
  pinBusy,
  serverError,
  serverFailed,
  tempConfirm,
  tempLength,
  tempMethod,
  wordKeyboard,
  wordPickList,
  verifyAddress,
  signOutput,
  signConfirm,
  resetConfirm,
  resetNumber,
}

/// Opción de un menú o pantalla de la cajita.
class CajitaOption {
  const CajitaOption(this.id, this.label, {this.disabled = false, this.isOk = false, this.isCancel = false});

  final String id;
  final String label;
  final bool disabled;
  final bool isOk;
  final bool isCancel;
}

/// Petición de firma que Naranjita envía a la cajita por el cable.
class CajitaSignRequest {
  const CajitaSignRequest({required this.amountSats, required this.toAddress, required this.feeSats});

  final int amountSats;
  final String toAddress;
  final int feeSats;
}

/// Controlador de la pantallita y los dos botones de la cajita.
class CajitaController extends ChangeNotifier {
  CajitaController({
    required this.state,
    this.serverUp = true,
    this.touchEnabled = true,
    this.autoTimers = true,
    Random? random,
    this.onCableChanged,
    this.onPassphraseEnabled,
    this.onPassphraseSet,
    this.onPinSaved,
    this.onUnlocked,
    this.onServerFailed,
    this.onAddressVerified,
    this.onSignResult,
    this.onReset,
    this.onTempWordPicked,
    this.onNotice,
  }) : _rnd = random ?? Random.secure() {
    _screen = state.connected ? CajitaScreen.home : CajitaScreen.off;
    _focus = 0;
  }

  /// Estado persistente compartido con el motor.
  final CajitaState state;

  /// Si el servidor de PIN contesta (`cajita_server == 'up'`).
  bool serverUp;

  /// En el juego se puede tocar la pantallita, salvo en "Dos botones" (`touchEnabled: false`).
  bool touchEnabled;

  /// False en tests unitarios para evitar esperas temporales al arrancar o consultar el servidor.
  bool autoTimers;

  final Random _rnd;
  Timer? _busyTimer;
  bool _disposed = false;

  // Callbacks hacia el motor o la vista padre.
  final void Function(bool connected)? onCableChanged;
  final VoidCallback? onPassphraseEnabled;
  final void Function(String passphrase)? onPassphraseSet;
  final VoidCallback? onPinSaved;
  final void Function(bool matchesWatchOnly)? onUnlocked;
  final VoidCallback? onServerFailed;
  final void Function(bool accepted)? onAddressVerified;
  final void Function(bool signed)? onSignResult;
  final VoidCallback? onReset;
  final void Function(String word)? onTempWordPicked;
  final void Function(String message)? onNotice;

  CajitaScreen _screen = CajitaScreen.off;
  CajitaScreen get screen => _screen;

  int _focus = 0;
  int get focus => _focus;

  /// Texto breve de aviso o error dentro de la pantallita (por ejemplo, "Eso no hace falta hoy.").
  String? _statusMessage;
  String? get statusMessage => _statusMessage;

  /// Mensaje en pantalla ocupada (`Guardando el PIN…`, `Comprobando…`, `Reintentando…`).
  String _busyText = '';
  String get busyText => _busyText;

  /// Palabras de la semilla actual (12 palabras).
  List<String> get seedWords => (state.mnemonic ?? '').trim().isEmpty ? const [] : state.mnemonic!.trim().split(' ');

  /// Página actual de las palabras (0, 1, 2 → palabras 1-4, 5-8, 9-12).
  int _wordsPage = 0;
  int get wordsPage => _wordsPage;

  // Comprobación de palabras (4 rondas).
  int _verifyRound = 0;
  int get verifyRound => _verifyRound;
  int _verifyTargetIndex = 0; // 0..11
  int get verifyTargetIndex => _verifyTargetIndex;
  List<String> _verifyChoices = const [];
  List<String> get verifyChoices => _verifyChoices;

  // Contraseña extra.
  String _passphraseDraft = '';
  String get passphraseDraft => _passphraseDraft;
  String? _passphraseError;
  String? get passphraseError => _passphraseError;
  bool _passphraseForUnlock = false;

  // PIN (6 puntos).
  int _pinDots = 0;
  int get pinDots => _pinDots;

  // Teclado de palabras (modo sin guardar).
  int _wordNumber = 1;
  int get wordNumber => _wordNumber;
  String _wordPrefix = '';
  String get wordPrefix => _wordPrefix;
  List<String> _wordCandidates = const [];
  List<String> get wordCandidates => _wordCandidates;

  /// Letras del teclado BIP-39 en tres filas (A-J, K-S, T-Z) más borrar (`⌫`).
  static const keyboardKeys = [
    'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', //
    'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', //
    't', 'u', 'v', 'w', 'x', 'y', 'z', '⌫',
  ];

  // Verificación de dirección y firma.
  String? _pendingAddress;
  String? get pendingAddress => _pendingAddress;
  CajitaSignRequest? _pendingSign;
  CajitaSignRequest? get pendingSign => _pendingSign;

  // Restablecer: 6 cifras al azar.
  String _resetCode = '';
  String get resetCode => _resetCode;
  String _resetEntered = '';
  String get resetEntered => _resetEntered;

  /// ¿La pantalla actual muestra datos sensibles que requieren `FLAG_SECURE`?
  bool get isSensitive => const {
    CajitaScreen.wordsPages,
    CajitaScreen.verifyWord,
    CajitaScreen.passphraseEntry,
    CajitaScreen.passphraseConfirm,
    CajitaScreen.wordKeyboard,
    CajitaScreen.wordPickList,
  }.contains(_screen);

  /// ¿Tiene una sesión activa abierta?
  bool get isActive => state.unlocked;

  /// ¿Tiene una wallet guardada con PIN (cerrada)?
  bool get isStoredLocked => state.pinSet && !state.unlocked;

  /// ¿Está sin configurar?
  bool get isUnconfigured => !state.pinSet && !state.unlocked;

  @override
  void dispose() {
    _disposed = true;
    _busyTimer?.cancel();
    super.dispose();
  }

  /// Enchufa el cable: arranca con el destello y el logo de Llavecita.
  void connectCable() {
    if (state.connected && _screen != CajitaScreen.off) return;
    state.connected = true;
    onCableChanged?.call(true);
    _goBoot();
  }

  /// Desenchufa el cable: apaga la pantalla y olvida cualquier sesión abierta (o sin guardar).
  void unplugCable() {
    _busyTimer?.cancel();
    state
      ..connected = false
      ..unlocked = false
      ..temporaryOpen = false
      ..activeFingerprint = null;
    _pendingAddress = null;
    _pendingSign = null;
    _screen = CajitaScreen.off;
    _focus = 0;
    _statusMessage = null;
    onCableChanged?.call(false);
    notifyListeners();
  }

  void _goBoot() {
    _busyTimer?.cancel();
    _screen = CajitaScreen.boot;
    _focus = 0;
    _statusMessage = null;
    notifyListeners();
    if (autoTimers) {
      _busyTimer = Timer(const Duration(milliseconds: 550), finishBoot);
    }
  }

  /// Termina la pantalla de arranque y pasa a Inicio.
  void finishBoot() {
    if (_screen != CajitaScreen.boot) return;
    _setScreen(CajitaScreen.home);
  }

  /// Naranjita pide configurar un PIN nuevo (al añadir por primera vez) o abrir con PIN.
  void requestPinForConnection({bool isNew = false}) {
    if (!state.connected) connectCable();
    _busyTimer?.cancel();
    _pinDots = 0;
    _setScreen(isNew || !state.pinSet ? CajitaScreen.pinNew : CajitaScreen.pinUnlock);
  }

  /// Naranjita pide comprobar una dirección en la pantallita (la selección empieza en ✗).
  void requestVerifyAddress(String address) {
    if (!state.connected) connectCable();
    _busyTimer?.cancel();
    _pendingAddress = address;
    _setScreen(CajitaScreen.verifyAddress, initialFocus: 0); // 0 = ✗
  }

  /// Naranjita envía un pago por el cable para revisar y firmar.
  void requestSign(CajitaSignRequest req) {
    if (!state.connected) connectCable();
    _busyTimer?.cancel();
    _pendingSign = req;
    if (!state.unlocked && state.pinSet) {
      // Si se cerró sola, primero pide el PIN (y luego la contraseña extra si está activa).
      _pinDots = 0;
      _setScreen(CajitaScreen.pinUnlock);
    } else {
      _setScreen(CajitaScreen.signOutput, initialFocus: 0); // 0 = ✗
    }
  }

  /// Entra directamente al teclado de palabras (para "Dos botones" en Fase 3 o tests).
  void startWordKeyboard(int wordIndex1Based) {
    _wordNumber = wordIndex1Based;
    _wordPrefix = '';
    _wordCandidates = const [];
    _setScreen(CajitaScreen.wordKeyboard);
    _focusRandomValidKeyboardKey();
  }

  void _setScreen(CajitaScreen next, {int initialFocus = 0, String? status}) {
    _screen = next;
    _focus = initialFocus;
    _statusMessage = status;
    notifyListeners();
  }

  /// Opciones visibles en la pantalla actual (para menús, diálogos y botones).
  List<CajitaOption> get currentOptions => switch (_screen) {
    CajitaScreen.home =>
      isActive
          ? const [CajitaOption('session', UiStrings.cjSession), CajitaOption('options', UiStrings.cjOptions)]
          : isStoredLocked
          ? const [CajitaOption('connect', UiStrings.cjConnect), CajitaOption('options', UiStrings.cjOptions)]
          : const [CajitaOption('configure', UiStrings.cjConfigure), CajitaOption('options', UiStrings.cjOptions)],
    CajitaScreen.connectHint => const [CajitaOption('back', UiStrings.back)],
    CajitaScreen.session => const [
      CajitaOption('exit', UiStrings.cjExit),
      CajitaOption('power_off', UiStrings.cjPowerOff),
      CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.options =>
      isActive
          ? const [
              CajitaOption('wallet', UiStrings.cjWallet),
              CajitaOption('device', UiStrings.cjDevice),
              CajitaOption('security', UiStrings.cjSecurity),
              CajitaOption('back', UiStrings.back),
            ]
          : isStoredLocked
          ? const [
              CajitaOption('passphrase', UiStrings.cjPassphrase),
              CajitaOption('device', UiStrings.cjDevice),
              CajitaOption('temporary', UiStrings.cjTemporary),
              CajitaOption('back', UiStrings.back),
            ]
          : const [
              CajitaOption('temporary', UiStrings.cjTemporary),
              CajitaOption('passphrase', UiStrings.cjPassphrase),
              CajitaOption('device', UiStrings.cjDevice),
              CajitaOption('back', UiStrings.back),
            ],
    CajitaScreen.passphraseMenu => [
      CajitaOption(
        'freq',
        '${UiStrings.cjFrequency} · ${state.passphraseOn ? UiStrings.cjAlways : UiStrings.cjDisabled}',
      ),
      const CajitaOption('method', '${UiStrings.cjMethod} · ${UiStrings.cjManual}', disabled: true),
      const CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.passphraseFreq => const [
      CajitaOption('disabled', UiStrings.cjDisabled),
      CajitaOption('always', UiStrings.cjAlways),
    ],
    CajitaScreen.deviceMenu => [
      const CajitaOption('settings', UiStrings.cjSettings),
      if (!isUnconfigured) const CajitaOption('reset', UiStrings.cjReset),
      const CajitaOption('info', UiStrings.cjInfo),
      const CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.deviceSettings || CajitaScreen.deviceInfo || CajitaScreen.serverFailed => const [
      CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.setupStart => const [
      CajitaOption('begin', UiStrings.cjBegin),
      CajitaOption('advanced', UiStrings.cjAdvanced, disabled: true),
      CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.setupAction => const [
      CajitaOption('new', UiStrings.cjCreateNew),
      CajitaOption('recover', UiStrings.cjRecover),
      CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.setupLength || CajitaScreen.tempLength => const [
      CajitaOption('12', UiStrings.cjWords12),
      CajitaOption('24', UiStrings.cjWords24),
      CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.wordsNotice => const [CajitaOption('continue', UiStrings.njContinue)],
    CajitaScreen.wordsPages => [
      CajitaOption('prev', _wordsPage == 0 ? UiStrings.cjExit : UiStrings.cjPrevious),
      CajitaOption('next', _wordsPage == 2 ? UiStrings.cjCheck : UiStrings.cjNext),
    ],
    CajitaScreen.verifyWord => [for (var i = 0; i < _verifyChoices.length; i++) CajitaOption('w$i', _verifyChoices[i])],
    CajitaScreen.passphraseConfirm || CajitaScreen.serverError || CajitaScreen.resetConfirm => const [
      CajitaOption('no', UiStrings.moNo, isCancel: true),
      CajitaOption('yes', UiStrings.moYes, isOk: true),
    ],
    CajitaScreen.tempConfirm => const [
      CajitaOption('continue', UiStrings.njContinue),
      CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.tempMethod => const [
      CajitaOption('word', UiStrings.cjByWord),
      CajitaOption('number', UiStrings.cjByNumber),
      CajitaOption('back', UiStrings.back),
    ],
    CajitaScreen.wordPickList => [
      for (final w in _wordCandidates) CajitaOption('pick:$w', w),
      const CajitaOption('backspace', UiStrings.cjDelete),
    ],
    CajitaScreen.verifyAddress || CajitaScreen.signOutput || CajitaScreen.signConfirm => const [
      CajitaOption('reject', '✗', isCancel: true),
      CajitaOption('accept', '✓', isOk: true),
    ],
    _ => const [],
  };

  /// Conjunto de letras válidas ahora mismo en `wordKeyboard`.
  Set<String> get validKeyboardLetters => bip39ValidNextLetters(_wordPrefix);

  bool isKeyboardKeyEnabled(int index) {
    final k = keyboardKeys[index];
    if (k == '⌫') return _wordPrefix.isNotEmpty;
    return validKeyboardLetters.contains(k);
  }

  void _focusRandomValidKeyboardKey() {
    final enabled = [
      for (var i = 0; i < keyboardKeys.length; i++)
        if (keyboardKeys[i] != '⌫' && validKeyboardLetters.contains(keyboardKeys[i])) i,
    ];
    if (enabled.isNotEmpty) {
      _focus = enabled[_rnd.nextInt(enabled.length)];
    } else {
      _focus = keyboardKeys.length - 1;
    }
    notifyListeners();
  }

  // --- Botones físicos (arriba = anterior, abajo = siguiente, los dos = elegir) ---

  /// Botón de arriba: opción o letra anterior.
  void pressUp() {
    if (_screen == CajitaScreen.off || _screen == CajitaScreen.pinBusy) return;
    if (_screen == CajitaScreen.boot) {
      finishBoot();
      return;
    }
    if (_screen == CajitaScreen.wordKeyboard) {
      _moveKeyboard(-1);
      return;
    }
    final opts = currentOptions;
    if (opts.isEmpty) return;
    var next = _focus;
    for (var i = 0; i < opts.length; i++) {
      next = (next - 1 + opts.length) % opts.length;
      if (!opts[next].disabled) {
        _focus = next;
        notifyListeners();
        return;
      }
    }
  }

  /// Botón de abajo: opción o letra siguiente.
  void pressDown() {
    if (_screen == CajitaScreen.off || _screen == CajitaScreen.pinBusy) return;
    if (_screen == CajitaScreen.boot) {
      finishBoot();
      return;
    }
    if (_screen == CajitaScreen.wordKeyboard) {
      _moveKeyboard(1);
      return;
    }
    final opts = currentOptions;
    if (opts.isEmpty) return;
    var next = _focus;
    for (var i = 0; i < opts.length; i++) {
      next = (next + 1) % opts.length;
      if (!opts[next].disabled) {
        _focus = next;
        notifyListeners();
        return;
      }
    }
  }

  void _moveKeyboard(int delta) {
    final n = keyboardKeys.length;
    var next = _focus;
    for (var i = 0; i < n; i++) {
      next = (next + delta + n) % n;
      if (isKeyboardKeyEnabled(next)) {
        _focus = next;
        notifyListeners();
        return;
      }
    }
  }

  /// Los dos botones a la vez: elegir la opción con foco.
  void pressBoth() {
    if (_screen == CajitaScreen.off || _screen == CajitaScreen.pinBusy) return;
    if (_screen == CajitaScreen.boot) {
      finishBoot();
      return;
    }
    if (_screen == CajitaScreen.wordKeyboard) {
      _activateKeyboardKey(_focus);
      return;
    }
    final opts = currentOptions;
    if (opts.isEmpty || _focus < 0 || _focus >= opts.length) return;
    final opt = opts[_focus];
    if (opt.disabled) return;
    _activateOption(opt.id);
  }

  /// Toque directo en una opción de la pantallita (cuando [touchEnabled] es true).
  void tapOption(int index) {
    if (!touchEnabled) return;
    final opts = currentOptions;
    if (index < 0 || index >= opts.length || opts[index].disabled) return;
    _focus = index;
    _activateOption(opts[index].id);
  }

  void _activateKeyboardKey(int index) {
    if (!isKeyboardKeyEnabled(index)) return;
    final k = keyboardKeys[index];
    if (k == '⌫') {
      if (_wordPrefix.isNotEmpty) {
        _wordPrefix = _wordPrefix.substring(0, _wordPrefix.length - 1);
        _focusRandomValidKeyboardKey();
      }
      return;
    }
    _wordPrefix += k;
    final candidates = bip39Candidates(_wordPrefix);
    if (candidates.length <= 10) {
      _wordCandidates = candidates;
      _setScreen(CajitaScreen.wordPickList, initialFocus: 0);
    } else {
      _focusRandomValidKeyboardKey();
    }
  }

  void _activateOption(String id) {
    _statusMessage = null;
    switch (_screen) {
      case CajitaScreen.home:
        if (id == 'configure') {
          _setScreen(CajitaScreen.setupStart);
        } else if (id == 'connect') {
          if (isStoredLocked && state.connected) {
            requestPinForConnection(isNew: false);
          } else {
            _setScreen(CajitaScreen.connectHint);
          }
        } else if (id == 'session') {
          _setScreen(CajitaScreen.session);
        } else if (id == 'options') {
          _setScreen(CajitaScreen.options);
        }
      case CajitaScreen.connectHint:
        _setScreen(CajitaScreen.home);
      case CajitaScreen.session:
        if (id == 'exit') {
          state
            ..unlocked = false
            ..temporaryOpen = false
            ..activeFingerprint = null;
          _setScreen(CajitaScreen.home);
        } else if (id == 'power_off') {
          unplugCable();
        } else {
          _setScreen(CajitaScreen.home);
        }
      case CajitaScreen.options:
        if (id == 'passphrase') {
          _setScreen(CajitaScreen.passphraseMenu);
        } else if (id == 'device') {
          _setScreen(CajitaScreen.deviceMenu);
        } else if (id == 'temporary') {
          _setScreen(CajitaScreen.tempConfirm);
        } else if (id == 'wallet' || id == 'security') {
          _statusMessage = UiStrings.cjActiveNotToday;
          onNotice?.call(UiStrings.cjActiveNotToday);
          notifyListeners();
        } else {
          _setScreen(CajitaScreen.home);
        }
      case CajitaScreen.passphraseMenu:
        if (id == 'freq') {
          _setScreen(CajitaScreen.passphraseFreq, initialFocus: state.passphraseOn ? 1 : 0);
        } else {
          _setScreen(CajitaScreen.options);
        }
      case CajitaScreen.passphraseFreq:
        final on = id == 'always';
        state.passphraseOn = on;
        if (on) onPassphraseEnabled?.call();
        _setScreen(CajitaScreen.passphraseMenu);
      case CajitaScreen.deviceMenu:
        if (id == 'settings') {
          _setScreen(CajitaScreen.deviceSettings);
        } else if (id == 'info') {
          _setScreen(CajitaScreen.deviceInfo);
        } else if (id == 'reset') {
          _setScreen(CajitaScreen.resetConfirm, initialFocus: 0); // 0 = No
        } else {
          _setScreen(CajitaScreen.options);
        }
      case CajitaScreen.deviceSettings || CajitaScreen.deviceInfo:
        _setScreen(CajitaScreen.deviceMenu);
      case CajitaScreen.setupStart:
        if (id == 'begin') {
          _setScreen(CajitaScreen.setupAction);
        } else {
          _setScreen(CajitaScreen.home);
        }
      case CajitaScreen.setupAction:
        if (id == 'new') {
          _setScreen(CajitaScreen.setupLength);
        } else if (id == 'recover') {
          _statusMessage = UiStrings.cjActiveNotToday;
          notifyListeners();
        } else {
          _setScreen(CajitaScreen.setupStart);
        }
      case CajitaScreen.setupLength:
        if (id == '12') {
          state.mnemonic ??= generateCajitaMnemonic(random: _rnd);
          _setScreen(CajitaScreen.wordsNotice);
        } else if (id == '24') {
          _statusMessage = UiStrings.cjWords12;
          notifyListeners();
        } else {
          _setScreen(CajitaScreen.setupAction);
        }
      case CajitaScreen.wordsNotice:
        _wordsPage = 0;
        _setScreen(CajitaScreen.wordsPages, initialFocus: 1); // foco en Siguiente
      case CajitaScreen.wordsPages:
        if (id == 'next') {
          if (_wordsPage < 2) {
            _wordsPage++;
            _setScreen(CajitaScreen.wordsPages, initialFocus: 1);
          } else {
            _startVerifyRound(0);
          }
        } else {
          if (_wordsPage > 0) {
            _wordsPage--;
            _setScreen(CajitaScreen.wordsPages, initialFocus: 1);
          }
        }
      case CajitaScreen.verifyWord:
        final idx = int.tryParse(id.substring(1)) ?? -1;
        if (idx >= 0 && idx < _verifyChoices.length && _verifyChoices[idx] == seedWords[_verifyTargetIndex]) {
          if (_verifyRound < 3) {
            _startVerifyRound(_verifyRound + 1);
          } else if (state.passphraseOn) {
            _startPassphraseEntry(forUnlock: false);
          } else {
            _setScreen(CajitaScreen.connectHint);
          }
        } else {
          _wordsPage = 0;
          _setScreen(CajitaScreen.wordsPages, initialFocus: 1, status: UiStrings.cjVerifyWrong);
        }
      case CajitaScreen.passphraseConfirm:
        if (id == 'yes') {
          _confirmPassphrase();
        } else {
          _setScreen(CajitaScreen.passphraseEntry);
        }
      case CajitaScreen.serverError:
        if (id == 'yes') {
          _retryServerUnlock();
        } else {
          _setScreen(CajitaScreen.serverFailed);
          onServerFailed?.call();
        }
      case CajitaScreen.serverFailed:
        _setScreen(CajitaScreen.home);
      case CajitaScreen.tempConfirm:
        if (id == 'continue') {
          _setScreen(CajitaScreen.tempLength);
        } else {
          _setScreen(CajitaScreen.options);
        }
      case CajitaScreen.tempLength:
        if (id == '12') {
          _setScreen(CajitaScreen.tempMethod);
        } else if (id == 'back') {
          _setScreen(CajitaScreen.tempConfirm);
        }
      case CajitaScreen.tempMethod:
        if (id == 'word') {
          startWordKeyboard(1);
        } else if (id == 'back') {
          _setScreen(CajitaScreen.tempLength);
        }
      case CajitaScreen.wordPickList:
        if (id == 'backspace') {
          if (_wordPrefix.isNotEmpty) {
            _wordPrefix = _wordPrefix.substring(0, _wordPrefix.length - 1);
          }
          _setScreen(CajitaScreen.wordKeyboard);
          _focusRandomValidKeyboardKey();
        } else if (id.startsWith('pick:')) {
          final picked = id.substring(5);
          onTempWordPicked?.call(picked);
        }
      case CajitaScreen.verifyAddress:
        final ok = id == 'accept';
        onAddressVerified?.call(ok);
        if (ok) {
          _pendingAddress = null;
          _setScreen(CajitaScreen.home);
        }
      case CajitaScreen.signOutput:
        if (id == 'accept') {
          _setScreen(CajitaScreen.signConfirm, initialFocus: 0); // 0 = ✗
        } else {
          _pendingSign = null;
          onSignResult?.call(false);
          _setScreen(CajitaScreen.home);
        }
      case CajitaScreen.signConfirm:
        final ok = id == 'accept';
        _pendingSign = null;
        onSignResult?.call(ok);
        _setScreen(CajitaScreen.home);
      case CajitaScreen.resetConfirm:
        if (id == 'yes') {
          _resetCode = [for (var i = 0; i < 6; i++) _rnd.nextInt(10)].join();
          _resetEntered = '';
          _setScreen(CajitaScreen.resetNumber);
        } else {
          _setScreen(CajitaScreen.deviceMenu);
        }
      default:
        break;
    }
  }

  void _startVerifyRound(int round) {
    final words = seedWords;
    if (words.length < 12) return;
    _verifyRound = round;
    final groupStart = round * 3;
    _verifyTargetIndex = groupStart + _rnd.nextInt(3);
    final correct = words[_verifyTargetIndex];
    final pool = <String>{correct};
    while (pool.length < 6) {
      pool.add(words[_rnd.nextInt(words.length)]);
      if (pool.length < 6) {
        final candidates = bip39Candidates(correct[0]);
        if (candidates.isNotEmpty) pool.add(candidates[_rnd.nextInt(candidates.length)]);
      }
    }
    _verifyChoices = pool.toList()..shuffle(_rnd);
    _setScreen(CajitaScreen.verifyWord, initialFocus: 0);
  }

  // --- Contraseña extra (entrada táctil a-z) ---

  void _startPassphraseEntry({required bool forUnlock}) {
    _passphraseForUnlock = forUnlock;
    _passphraseDraft = '';
    _passphraseError = null;
    _setScreen(CajitaScreen.passphraseEntry);
  }

  /// Abre la entrada de contraseña extra para una apertura (tras PIN o sin guardar).
  void startPassphraseForUnlock() => _startPassphraseEntry(forUnlock: true);

  void typePassphraseChar(String ch) {
    if (_screen != CajitaScreen.passphraseEntry) return;
    if (_passphraseDraft.length >= cajitaPassphraseMax) return;
    if (!RegExp(r'^[a-z]$').hasMatch(ch)) return;
    _passphraseDraft += ch;
    _passphraseError = null;
    notifyListeners();
  }

  void backspacePassphrase() {
    if (_screen != CajitaScreen.passphraseEntry || _passphraseDraft.isEmpty) return;
    _passphraseDraft = _passphraseDraft.substring(0, _passphraseDraft.length - 1);
    _passphraseError = null;
    notifyListeners();
  }

  void submitPassphrase() {
    if (_screen != CajitaScreen.passphraseEntry) return;
    if (!_passphraseForUnlock) {
      final err = validateCajitaPassphrase(_passphraseDraft, seedWords);
      if (err == CajitaPassphraseError.tooShort) {
        _passphraseError = UiStrings.cjPassphraseMin;
        notifyListeners();
        return;
      }
      if (err == CajitaPassphraseError.inSeed) {
        _passphraseError = UiStrings.cjPassphraseInSeed;
        notifyListeners();
        return;
      }
      if (err != CajitaPassphraseError.ok) {
        _passphraseError = UiStrings.cjPassphraseMin;
        notifyListeners();
        return;
      }
    }
    _setScreen(CajitaScreen.passphraseConfirm, initialFocus: 1);
  }

  static bool get _underTest => !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  void _deriveAccount(
    String mnemonic, {
    required String passphrase,
    required int addressIndex,
    required String busyText,
    required void Function(CajitaAccount acct) onDone,
  }) {
    if (!autoTimers || _underTest) {
      onDone(deriveCajitaAccount(mnemonic, passphrase: passphrase, addressIndex: addressIndex));
      return;
    }
    _busyText = busyText;
    _setScreen(CajitaScreen.pinBusy);
    compute(deriveCajitaAccountFromArgs, <Object>[mnemonic, passphrase, addressIndex]).then((acct) {
      if (_disposed) return;
      onDone(acct);
    });
  }

  void _confirmPassphrase() {
    final pass = _passphraseDraft;
    final mnemonic = state.mnemonic;
    if (!_passphraseForUnlock) {
      state.passphrase = pass;
      void finish(CajitaAccount? acct) {
        if (acct != null) {
          state
            ..activeFingerprint = acct.fingerprint
            ..watchFingerprint ??= acct.fingerprint
            ..address = acct.address;
        }
        onPassphraseSet?.call(pass);
        _setScreen(CajitaScreen.connectHint);
      }

      if (mnemonic == null) {
        finish(null);
      } else {
        _deriveAccount(
          mnemonic,
          passphrase: pass,
          addressIndex: state.addressIndex,
          busyText: UiStrings.cjPinChecking,
          onDone: finish,
        );
      }
      return;
    }
    // Apertura (con PIN o sin guardar): derivamos con la contraseña escrita y comprobamos la huella.
    void finishUnlock(CajitaAccount? acct) {
      var matches = true;
      if (acct != null) {
        state.activeFingerprint = acct.fingerprint;
        matches = state.watchFingerprint == null || state.watchFingerprint == acct.fingerprint;
      }
      state.unlocked = true;
      onUnlocked?.call(matches);
      if (_pendingSign != null && matches) {
        _setScreen(CajitaScreen.signOutput, initialFocus: 0);
      } else {
        _setScreen(CajitaScreen.home);
      }
    }

    if (mnemonic == null) {
      finishUnlock(null);
    } else {
      _deriveAccount(
        mnemonic,
        passphrase: pass,
        addressIndex: state.addressIndex,
        busyText: UiStrings.cjPinChecking,
        onDone: finishUnlock,
      );
    }
  }

  // --- PIN (6 dígitos 0–9) ---

  /// Pulsa un dígito numérico (0–9) en el teclado de PIN de la cajita.
  void tapPinDigit(int digit) {
    if (digit < 0 || digit > 9) return;
    tapPinDot();
  }

  /// Borra el último dígito del PIN antes de completar los 6.
  void backspacePin() {
    if (_screen != CajitaScreen.pinNew && _screen != CajitaScreen.pinRepeat && _screen != CajitaScreen.pinUnlock) {
      return;
    }
    if (_pinDots <= 0) return;
    _pinDots--;
    notifyListeners();
  }

  void tapPinDot() {
    if (_screen != CajitaScreen.pinNew && _screen != CajitaScreen.pinRepeat && _screen != CajitaScreen.pinUnlock) {
      return;
    }
    if (_pinDots >= 6) return;
    _pinDots++;
    notifyListeners();
    if (_pinDots < 6) return;

    if (_screen == CajitaScreen.pinNew) {
      _pinDots = 0;
      _setScreen(CajitaScreen.pinRepeat);
    } else if (_screen == CajitaScreen.pinRepeat) {
      _busyText = UiStrings.cjPinSaving;
      _setScreen(CajitaScreen.pinBusy);
      _scheduleBusy(_finishPinSave);
    } else if (_screen == CajitaScreen.pinUnlock) {
      _busyText = UiStrings.cjPinChecking;
      _setScreen(CajitaScreen.pinBusy);
      _scheduleBusy(_finishPinUnlock);
    }
  }

  void _scheduleBusy(VoidCallback fn) {
    _busyTimer?.cancel();
    if (autoTimers) {
      _busyTimer = Timer(const Duration(milliseconds: 450), fn);
    } else {
      fn();
    }
  }

  void _finishPinSave() {
    state
      ..pinSet = true
      ..unlocked = true
      ..temporaryOpen = false;
    void finish(CajitaAccount? acct) {
      if (acct != null) {
        state
          ..activeFingerprint = acct.fingerprint
          ..watchFingerprint ??= acct.fingerprint
          ..address ??= acct.address;
      }
      onPinSaved?.call();
      _setScreen(CajitaScreen.home);
    }

    if (state.mnemonic != null && state.activeFingerprint == null) {
      _deriveAccount(
        state.mnemonic!,
        passphrase: state.passphrase ?? '',
        addressIndex: state.addressIndex,
        busyText: UiStrings.cjPinSaving,
        onDone: finish,
      );
    } else {
      finish(null);
    }
  }

  void _finishPinUnlock() {
    if (!serverUp) {
      _setScreen(CajitaScreen.serverError, initialFocus: 1); // foco en Sí (o No)
      return;
    }
    if (state.passphraseOn) {
      _startPassphraseEntry(forUnlock: true);
      return;
    }
    state.unlocked = true;
    onUnlocked?.call(true);
    if (_pendingSign != null) {
      _setScreen(CajitaScreen.signOutput, initialFocus: 0);
    } else {
      _setScreen(CajitaScreen.home);
    }
  }

  void _retryServerUnlock() {
    _busyText = UiStrings.cjPinRetrying;
    _setScreen(CajitaScreen.pinBusy);
    _scheduleBusy(_finishPinUnlock);
  }

  // --- Restablecer: confirmar con el número de 6 cifras ---

  void tapResetDigit(String digit) {
    if (_screen != CajitaScreen.resetNumber || _resetCode.length != 6) return;
    final expected = _resetCode[_resetEntered.length];
    if (digit != expected) return;
    _resetEntered += digit;
    notifyListeners();
    if (_resetEntered.length == 6) {
      state
        ..pinSet = false
        ..passphraseOn = false
        ..unlocked = false
        ..temporaryOpen = false
        ..activeFingerprint = null
        ..mode = 'temporary';
      onReset?.call();
      _goBoot();
    }
  }
}
