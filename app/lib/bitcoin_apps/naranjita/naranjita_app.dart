// Naranjita: la wallet propia del juego (specs/01-melting-money.md §7 y 02-everyones-ledger.md §7).
//
// 1.0, solo recibir. Pantallas: bienvenida (la primera vez), inicio (saldo en sats, Recibir,
// movimientos), Recibir (QR, dirección en grupos de 4 y Copiar) y Ajustes de la app (la versión).
// 1.1, ver bloques: Novedades al abrirla tras actualizar, "En el bloque N" en cada movimiento
// confirmado, Detalles del movimiento y Ver el bloque (naranjita_blocks.dart). Sin banda del
// Simulador: el aviso está en Ajustes › Acerca de (script.md §2.5, 9 dic 2026). Sin equivalente en
// dólares ni en CUP: los sats del Simulador no tienen precio.
//
// 1.3, Lightning (lightning/ln_screens.dart): con [NaranjitaApp.ln], el inicio lleva el cubo del
// canal, Recibir elige cadena o Lightning, y aparecen Pagar, Abrir canal y los detalles sin bloque.
//
// El widget no conoce el motor: recibe el estado de la wallet y avisa de lo que toca el jugador.

import 'package:flutter/material.dart';

import '../../engine/cajita_state.dart';
import '../../phone/app_icons.dart';
import '../../phone/guide_ring.dart';
import '../../phone/phone_navigator.dart';
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'address_view.dart';
import 'lightning/ln_screens.dart';
import 'lightning/ln_state.dart';
import 'naranjita_backup.dart';
import 'features.dart';
import 'lightning/ln_address_screens.dart';
import 'naranjita_blocks.dart';
import 'naranjita_state.dart';
import 'onchain/onchain_screens.dart';

/// Colores de Naranjita: fondo oscuro y el naranja de la marca (es la única app naranja).
abstract final class NjColors {
  static const bg = Color(0xFF17130F);
  static const card = Color(0xFF241D16);
  static const text = Color(0xFFF2ECE6);
  static const muted = Color(0xFFA89C90);
  static const bandText = Color(0xFFFFD9A8);
  static const ok = Color(0xFF7BC67E);
}

enum NjPage {
  home,
  receive,
  settings,
  details,
  block,
  warning,
  verify,
  restore,
  // 1.3: Lightning.
  receiveChoice,
  sendChoice,
  receiveLn,
  invoice,
  openChannel,
  pay,
  scan,
  summary,
  paid,
  lnDetails,
  openDetails,
  // 1.4: la dirección Lightning.
  lnAddressCreate,
  lnAddress,
  // 1.5: enviar on-chain y hardware wallet (solo mirar).
  sendOnchain,
  sendOnchainSummary,
  hwWallet,
  hwReceive,
  hwSend,
  hwTxDetails,
  accelerate,
  hwAdd,
  swap,
}

class NaranjitaApp extends StatefulWidget {
  const NaranjitaApp({
    super.key,
    required this.wallet,
    required this.version,
    required this.onStart,
    required this.onCopy,
    this.guideReceive = false,
    this.guideCopy = false,
    this.onPage,
    this.whatsNew,
    this.onContinue,
    this.onTxDetails,
    this.onViewBlock,
    this.onFindTx,
    this.guideTx = false,
    this.guideViewBlock = false,
    this.guideFindTx = false,
    this.today,
    this.v12,
    this.mempool = false,
    this.ln,
    this.offline = false,
    this.openPayCode,
    this.onTryPay,
    this.lnAddress,
    this.v15,
    this.onWebsite,
    this.guideWebsite = false,
  });

  /// Naranjita 1.5 (enviar on-chain, comisiones dinámicas, Acelerar y hardware wallet solo mirar).
  final NjV15Actions? v15;

  /// Ajustes › Acerca de › **Sitio web** (script.md §2.10.1): abre la web de Naranjita en Balsa.
  /// Null si la web no existe en el capítulo o no hay navegador.
  final VoidCallback? onWebsite;

  /// La historia espera la web de Naranjita: aro en Sitio web.
  final bool guideWebsite;

  /// Naranjita 1.4 (dirección Lightning). Null sin la función `lnAddressReceive`.
  final NjLnAddressActions? lnAddress;

  /// Sin datos (script.md §2.7): Pagar y Recibir por Lightning dan "Sin conexión…".
  final bool offline;

  /// Abre directamente el Resumen de esta factura (**Abrir en mi wallet** de Mostrón).
  final String? openPayCode;

  /// Se cerró el aviso "Sin conexión…" (cumple `try_pay`).
  final VoidCallback? onTryPay;

  /// Naranjita 1.3 (Lightning). Null antes de la 1.3.
  final NjLnActions? ln;

  /// Naranjita 1.2 (copia de seguridad, borrar y recuperar). Null en la 1.0 y la 1.1.
  final Nj12Actions? v12;

  final NaranjitaState wallet;

  /// Versión instalada ("1.0", "1.1").
  final String version;

  /// Bienvenida → **Empezar**.
  final VoidCallback onStart;

  /// Recibir → **Copiar**, con la dirección.
  final void Function(String address) onCopy;

  /// El guion espera que copie la dirección: aro en Recibir (inicio) y en Copiar (Recibir).
  final bool guideReceive;
  final bool guideCopy;

  /// Avisa al cambiar de pantalla (para las pistas).
  final void Function(NjPage page)? onPage;

  /// 1.1: texto de las Novedades (`naranjita.whats_new`) y **Seguir**.
  final String? whatsNew;
  final VoidCallback? onContinue;

  /// 1.1: tocar un movimiento, **Ver el bloque** y la transacción propia dentro del bloque.
  final VoidCallback? onTxDetails;
  final VoidCallback? onViewBlock;
  final VoidCallback? onFindTx;

  /// El guion espera cada una de esas acciones: aro naranja en lo que hay que tocar.
  final bool guideTx;
  final bool guideViewBlock;
  final bool guideFindTx;

  /// Día de hoy (número de capítulo), para la fecha de los Detalles ("Ayer, 1:55").
  final int? today;

  /// 1.3: bloques en espera y comisiones en Ver el bloque. Desactivado hasta que el guion lo pida
  /// (hoy nadie lo pone a true).
  final bool mempool;

  bool get blocks => naranjitaHas(version, Feature.blocks);

  @override
  State<NaranjitaApp> createState() => _NaranjitaAppState();
}

class _NaranjitaAppState extends State<NaranjitaApp> {
  NjPage _page = NjPage.home;

  @override
  void initState() {
    super.initState();
    final code = widget.openPayCode;
    if (code != null && widget.ln != null) {
      _payCode = code;
      _page = NjPage.summary;
    }
  }

  /// Movimiento de los Detalles y de Ver el bloque.
  NaranjitaMovement? _movement;

  // 1.3: la factura creada, la que se va a pagar, el último pago y lo que había antes de pagar.
  LnInvoice? _invoice;
  String? _payCode;
  LnPayment? _payment;
  int _paidBefore = 0;

  // 1.5: borrador de envío on-chain, movimiento seleccionado y si es la cuenta señuelo ("Pequeña").
  OnchainDraft? _onchainDraft;
  CajitaMovement? _hwMovement;
  bool _hwDecoy = false;

  /// "Sin conexión. Lightning necesita internet…" (motor); al cerrarlo, [NaranjitaApp.onTryPay].
  Future<void> _offline() async {
    await showPhoneDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('nj-offline'),
        backgroundColor: NjColors.card,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        scrollable: true,
        content: const Text(UiStrings.offlineLightning, style: TextStyle(color: NjColors.text, fontSize: 16)),
        actions: [
          TextButton(
            key: const ValueKey('nj-offline-close'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(UiStrings.close, style: TextStyle(color: NjColors.bandText)),
          ),
        ],
      ),
    );
    widget.onTryPay?.call();
  }

  void _showPayment(LnPayment p) {
    _payment = p;
    _go(NjPage.lnDetails);
    widget.ln?.lnDetails?.call(p);
  }

  void _go(NjPage p) {
    setState(() => _page = p);
    widget.onPage?.call(p);
  }

  /// Pantallas de la 1.3 (y su inicio). Null: la de siempre.
  Widget? _lnPage(NaranjitaState w, NjLnActions a) {
    final v12 = widget.v12;
    final v15 = widget.v15;
    final pendingIncoming = v15 != null &&
            v15.cajita.lastTx != null &&
            !v15.cajita.lastTx!.confirmed &&
            v15.cajita.lastTx!.to == 'naranjita'
        ? v15.cajita.lastTx!.amount
        : null;
    Widget home() => LnHome(
      wallet: w,
      a: a,
      noBackup: v12 != null && !w.verified ? () => _go(NjPage.verify) : null,
      guideSettings:
          (v12?.guideWipe ?? false) ||
          (v15?.guideHwAdd ?? false) ||
          (v15?.guideHwRemoveCajita ?? false) ||
          (v15?.guideHwRemovePequena ?? false),
      guideReceive: widget.guideReceive,
      guideSend: v15?.guideSendOnchain ?? false,
      guideTx: widget.guideTx,
      hwCard: v15 != null && (v15.cajita.addedToNaranjita || v15.cajita.decoyAdded)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (v15.cajita.addedToNaranjita)
                  CajitaHomeCard(
                    cajita: v15.cajita,
                    guide: v15.guideHwCard || v15.guideHwReceive || v15.guideAccelerate,
                    onTap: () {
                      _hwDecoy = false;
                      _go(NjPage.hwWallet);
                    },
                  ),
                if (v15.cajita.addedToNaranjita && v15.cajita.decoyAdded) const SizedBox(height: 10),
                if (v15.cajita.decoyAdded)
                  CajitaHomeCard(
                    cajita: v15.cajita,
                    decoy: true,
                    guide: v15.guideDecoyCard,
                    onTap: () {
                      _hwDecoy = true;
                      _go(NjPage.hwWallet);
                    },
                  ),
              ],
            )
          : null,
      pendingIncoming: pendingIncoming,
      onOpenMempool: v15?.onOpenMempool,
      guideMempool: v15?.guideViewQueue ?? false,
      onSwap: v15?.onSwap == null ? null : () => _go(NjPage.swap),
      guideSwap: v15?.guideSwap ?? false,
      onReceive: () => _go(NjPage.receiveChoice),
      onPay: () => _go(NjPage.sendChoice),
      onOpenChannel: () => _go(NjPage.openChannel),
      onSettings: () => _go(NjPage.settings),
      onMovement: (mv) {
        _movement = mv;
        _go(NjPage.details);
        widget.onTxDetails?.call();
      },
      onOpenDetails: (mv) {
        _movement = mv;
        _go(NjPage.openDetails);
      },
      onPayment: _showPayment,
    );
    final m = _movement;
    return switch (_page) {
      NjPage.home || NjPage.warning || NjPage.restore => home(),
      NjPage.receiveChoice => ReceiveChoice(
        onBack: () => _go(NjPage.home),
        onChain: () => _go(NjPage.receive),
        onLightning: widget.offline ? _offline : () => _go(NjPage.receiveLn),
        guideChain: widget.guideCopy,
        guideLightning: a.guideReceiveLn || a.guideCreate,
      ),
      // Sin conexión, el aviso sale al elegir Lightning (en Enviar y en Recibir), no al tocar Enviar.
      NjPage.sendChoice => SendChoice(
        onBack: () => _go(NjPage.home),
        onChain: v15 == null ? null : () => _go(NjPage.sendOnchain),
        guideChain: v15?.guideSendOnchain ?? false,
        onLightning: widget.offline ? _offline : () => _go(NjPage.pay),
        guideLightning: a.guidePay || a.guideScan,
      ),
      NjPage.sendOnchain when v15 != null => SendOnchainScreen(
        wallet: w,
        a: v15,
        onBack: () => _go(NjPage.sendChoice),
        onReview: (draft) {
          _onchainDraft = draft;
          _go(NjPage.sendOnchainSummary);
        },
      ),
      NjPage.hwSend when v15 != null => SendOnchainScreen(
        wallet: w,
        a: v15,
        fromCajita: true,
        onBack: () => _go(NjPage.hwWallet),
        onReview: (draft) {
          _onchainDraft = draft;
          _go(NjPage.sendOnchainSummary);
        },
      ),
      NjPage.sendOnchainSummary when v15 != null && _onchainDraft != null => SendOnchainSummaryScreen(
        draft: _onchainDraft!,
        a: v15,
        onBack: () => _go(_onchainDraft!.source == 'cajita' ? NjPage.hwSend : NjPage.sendOnchain),
        onSent: () => _go(_onchainDraft!.source == 'cajita' ? NjPage.hwWallet : NjPage.home),
      ),
      NjPage.hwWallet when v15 != null => HwWalletScreen(
        a: v15,
        decoy: _hwDecoy,
        onBack: () => _go(NjPage.home),
        onReceive: () => _go(NjPage.hwReceive),
        onSend: () => _go(NjPage.hwSend),
        onMovement: (mv) {
          _hwMovement = mv;
          _go(NjPage.hwTxDetails);
        },
      ),
      NjPage.hwReceive when v15 != null => HwReceiveScreen(
        a: v15,
        decoy: _hwDecoy,
        onBack: () => _go(NjPage.hwWallet),
      ),
      NjPage.hwTxDetails when v15 != null && _hwMovement != null => HwTxDetailsScreen(
        movement: _hwMovement!,
        a: v15,
        tipHeight: w.tip,
        onBack: () => _go(NjPage.hwWallet),
        onAccelerate: () => _go(NjPage.accelerate),
      ),
      NjPage.accelerate when v15 != null && _hwMovement != null => AccelerateScreen(
        movement: _hwMovement!,
        a: v15,
        onBack: () => _go(NjPage.hwTxDetails),
        onDone: () => _go(NjPage.hwWallet),
      ),
      NjPage.hwAdd when v15 != null => HwAddScreen(
        a: v15,
        onBack: () => _go(NjPage.settings),
        onSaved: () => _go(NjPage.home),
      ),
      NjPage.swap when v15 != null => SwapScreen(
        wallet: w,
        a: v15,
        onBack: () => _go(NjPage.home),
        onDone: () => _go(NjPage.home),
      ),
      NjPage.receiveLn => CreateInvoiceScreen(
        a: a,
        channel: w.channel,
        top: switch (widget.lnAddress) {
          final la? => LnAddressCard(
            a: la,
            onCreate: () => _go(NjPage.lnAddressCreate),
            onOpen: () => _go(NjPage.lnAddress),
          ),
          null => null,
        },
        onBack: () => _go(NjPage.receiveChoice),
        onCreated: (inv) {
          _invoice = inv;
          _go(NjPage.invoice);
        },
      ),
      NjPage.invoice when _invoice != null => InvoiceScreen(invoice: _invoice!, a: a, onBack: () => _go(NjPage.home)),
      NjPage.openChannel => OpenChannelScreen(
        wallet: w,
        a: a,
        onBack: () => _go(NjPage.home),
        onOpened: () => _go(NjPage.home),
      ),
      NjPage.pay => PayScreen(
        a: a,
        onBack: () => _go(NjPage.sendChoice),
        onScan: () => _go(NjPage.scan),
        onCode: (code) {
          _payCode = code;
          _go(NjPage.summary);
          a.pasted?.call(code);
        },
      ),
      NjPage.scan => ScanScreen(
        wallet: w,
        a: a,
        onBack: () => _go(NjPage.pay),
        onRead: (code) {
          _payCode = code;
          _go(NjPage.summary);
        },
      ),
      NjPage.summary when _payCode != null => PaySummaryScreen(
        wallet: w,
        code: _payCode!,
        a: a,
        onBack: () => _go(NjPage.pay),
        onPaid: (p, before) {
          // El bloqueo de Mostrón: vuelve al inicio, con el pago pendiente y retenido.
          if (p.hold != null) {
            _go(NjPage.home);
            return;
          }
          _payment = p;
          _paidBefore = before;
          _go(NjPage.paid);
        },
      ),
      NjPage.paid when _payment != null => PaidScreen(
        wallet: w,
        payment: _payment!,
        before: _paidBefore,
        guideDetails: a.guideDetails,
        onDone: () => _go(NjPage.home),
        onDetails: () => _showPayment(_payment!),
      ),
      NjPage.lnDetails when _payment != null => LnPaymentDetails(
        payment: _payment!,
        today: widget.today,
        onBack: () => _go(NjPage.home),
      ),
      NjPage.lnAddressCreate when widget.lnAddress != null => CreateLnAddressScreen(
        a: widget.lnAddress!,
        onBack: () => _go(NjPage.receiveLn),
        onCreated: () => _go(NjPage.lnAddress),
      ),
      NjPage.lnAddress when widget.lnAddress?.address != null => LnAddressScreen(
        a: widget.lnAddress!,
        onBack: () => _go(NjPage.receiveLn),
      ),
      NjPage.openDetails when m != null => OpenChannelDetails(
        wallet: w,
        peer: a.peer,
        movement: m,
        today: widget.today,
        onBack: () => _go(NjPage.home),
      ),
      NjPage.details || NjPage.block || NjPage.verify || NjPage.receive || NjPage.settings => null,
      _ => home(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.wallet;
    final Widget body;
    final m = _movement;
    final v12 = widget.v12;
    if (v12 != null && (!w.hasWallet || _page == NjPage.restore || _page == NjPage.warning)) {
      // 1.2 sin wallet: Bienvenida (Crear / Recuperar), el aviso de la copia y Recuperar.
      body = switch (_page) {
        NjPage.warning => BackupWarning(
          guide: v12.guideCreate,
          onShow: () {
            if (v12.create()) _go(NjPage.home);
          },
          onLater: v12.later,
          onBack: () => _go(NjPage.home),
        ),
        NjPage.restore => RestoreScreen(
          guide: v12.guideRestore,
          onRestore: v12.restore,
          onBack: () => _go(NjPage.home),
          onRestored: () => _go(NjPage.home),
        ),
        _ => Welcome12(
          version: widget.version,
          a: v12,
          onCreate: () {
            if (v12.createTap()) _go(NjPage.warning);
          },
          onRestore: () {
            if (v12.restoreTap()) _go(NjPage.restore);
          },
        ),
      };
    } else if (!w.welcomed && v12 == null) {
      body = _Welcome(version: widget.version, onStart: widget.onStart);
    } else if (w.whatsNewPending) {
      body = WhatsNewScreen(version: widget.version, text: widget.whatsNew ?? '', onContinue: widget.onContinue);
    } else {
      final lnBody = widget.ln == null ? null : _lnPage(w, widget.ln!);
      body = switch (_page) {
        NjPage.details when m != null => TxDetailsScreen(
          wallet: w,
          movement: m,
          today: widget.today,
          guide: widget.guideViewBlock,
          onBack: () => _go(NjPage.home),
          onViewBlock: () {
            _go(NjPage.block);
            widget.onViewBlock?.call();
          },
        ),
        NjPage.block when m != null => BlockScreen(
          wallet: w,
          movement: m,
          guide: widget.guideFindTx,
          onBack: () => _go(NjPage.details),
          onFindTx: widget.onFindTx,
          mempool: widget.mempool,
        ),
        NjPage.verify when v12 != null && w.mnemonic != null => VerifyScreen(
          words: w.mnemonic!.split(' '),
          count: v12.verifyWords,
          onDone: v12.verified,
          onBack: () => _go(NjPage.home),
        ),
        _ when lnBody != null => lnBody,
        NjPage.home || NjPage.details || NjPage.block || NjPage.warning || NjPage.restore || NjPage.verify => _Home(
          noBackup: v12 != null && !w.verified ? () => _go(NjPage.verify) : null,
          guideSettings: v12?.guideWipe ?? false,
          wallet: w,
          guide: widget.guideReceive,
          blocks: widget.blocks,
          guideTx: widget.guideTx,
          onReceive: () => _go(NjPage.receive),
          onSettings: () => _go(NjPage.settings),
          onMovement: (mv) {
            _movement = mv;
            _go(NjPage.details);
            widget.onTxDetails?.call();
          },
        ),
        NjPage.receiveChoice ||
        NjPage.sendChoice ||
        NjPage.receiveLn ||
        NjPage.invoice ||
        NjPage.openChannel ||
        NjPage.pay ||
        NjPage.scan ||
        NjPage.summary ||
        NjPage.paid ||
        NjPage.lnDetails ||
        NjPage.lnAddressCreate ||
        NjPage.lnAddress ||
        NjPage.openDetails ||
        NjPage.sendOnchain ||
        NjPage.sendOnchainSummary ||
        NjPage.hwWallet ||
        NjPage.hwReceive ||
        NjPage.hwSend ||
        NjPage.hwTxDetails ||
        NjPage.accelerate ||
        NjPage.hwAdd ||
        NjPage.swap => _Home(
          wallet: w,
          guide: widget.guideReceive,
          blocks: widget.blocks,
          onReceive: () => _go(NjPage.receive),
          onSettings: () => _go(NjPage.settings),
        ),
        NjPage.receive => _Receive(
          address: w.address,
          guide: widget.guideCopy,
          onBack: () => _go(NjPage.home),
          onCopy: widget.onCopy,
        ),
        NjPage.settings => _Settings(
          version: widget.version,
          onBack: () => _go(NjPage.home),
          channels: widget.ln == null ? null : ChannelsSection(wallet: w, peer: widget.ln!.peer),
          lnBackup: widget.ln != null,
          lnAddress: widget.lnAddress?.address,
          onLnAddress: () => _go(NjPage.lnAddress),
          v15: widget.v15,
          onHwAdd: () => _go(NjPage.hwAdd),
          onWebsite: widget.onWebsite,
          guideWebsite: widget.guideWebsite,
          v12: v12,
          verified: w.verified,
          onCheck: () => _go(NjPage.verify),
          onWipe: () async {
            if (v12 == null || !await confirmWipe(context)) return;
            v12.wipe();
            _go(NjPage.home);
          },
        ),
      };
    }
    return Material(
      key: const ValueKey('naranjita'),
      color: NjColors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sin banda del Simulador (9 dic 2026): el aviso está en Ajustes › Acerca de.
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.version, required this.onStart});

  final String version;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          FilledButton(
            key: const ValueKey('naranjita-start'),
            style: FilledButton.styleFrom(
              backgroundColor: DColors.orange,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: onStart,
            child: const Text(UiStrings.njStart, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({
    required this.wallet,
    required this.guide,
    required this.onReceive,
    required this.onSettings,
    this.blocks = false,
    this.guideTx = false,
    this.onMovement,
    this.noBackup,
    this.guideSettings = false,
  });

  /// 1.2 sin copia comprobada: la franja "Sin copia de seguridad" con Hacerla.
  final VoidCallback? noBackup;

  /// El guion espera borrar la wallet: aro en el engranaje.
  final bool guideSettings;

  final NaranjitaState wallet;
  final bool guide;
  final VoidCallback onReceive;
  final VoidCallback onSettings;

  /// 1.1: "En el bloque N" y los movimientos confirmados se tocan para ver sus Detalles.
  final bool blocks;
  final bool guideTx;
  final void Function(NaranjitaMovement)? onMovement;

  @override
  Widget build(BuildContext context) {
    final moves = wallet.movements.reversed.toList();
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
        const SizedBox(height: 28),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: Text(
            UiStrings.sats(wallet.balance),
            key: ValueKey('naranjita-balance-${wallet.balance}'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: NjColors.text, fontSize: 40, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: GuideRing(
            color: NjColors.bandText,
            active: guide,
            shape: BoxShape.rectangle,
            radius: 28,
            child: FilledButton.icon(
              key: const ValueKey('naranjita-receive'),
              style: FilledButton.styleFrom(
                backgroundColor: DColors.orange,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: onReceive,
              icon: const Icon(Icons.south_west),
              label: const Text(UiStrings.njReceive, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final m in moves)
                blocks && m.confirmed && m.height != null
                    ? GuideRing(
                        color: NjColors.bandText,
                        active: guideTx && m == wallet.lastConfirmed,
                        shape: BoxShape.rectangle,
                        radius: 12,
                        child: _MovementRow(
                          m,
                          block: m.height,
                          onTap: onMovement == null ? null : () => onMovement!(m),
                        ),
                      )
                    : _MovementRow(m),
            ],
          ),
        ),
      ],
    );
  }
}

class _MovementRow extends StatelessWidget {
  const _MovementRow(this.m, {this.block, this.onTap});

  final NaranjitaMovement m;

  /// 1.1: bloque del movimiento ("En el bloque N").
  final int? block;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: NjColors.card,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        key: block == null ? null : ValueKey('naranjita-movement-$block'),
        onTap: onTap,
        leading: const Icon(Icons.south_west, color: DColors.orange),
        title: Text(
          UiStrings.keepUnit('${UiStrings.njReceived} · ${UiStrings.sats(m.sats)}'),
          style: const TextStyle(color: NjColors.text, fontSize: 15),
        ),
        subtitle: block == null
            ? null
            : Text(UiStrings.njInBlock(block!), style: const TextStyle(color: NjColors.muted, fontSize: 13)),
        trailing: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: Text(
            m.confirmed ? UiStrings.njConfirmed : UiStrings.njPending,
            key: ValueKey('naranjita-status-${m.confirmed}'),
            style: TextStyle(
              color: m.confirmed ? NjColors.ok : NjColors.bandText,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _Receive extends StatelessWidget {
  const _Receive({required this.address, required this.guide, required this.onBack, required this.onCopy});

  /// Null mientras se deriva (unas décimas de segundo tras instalar).
  final String? address;
  final bool guide;
  final VoidCallback onBack;
  final void Function(String) onCopy;

  @override
  Widget build(BuildContext context) {
    final a = address;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njReceive, onBack: onBack),
        Expanded(
          child: a == null
              ? const Center(child: CircularProgressIndicator(color: DColors.orange))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  children: [
                    Center(
                      child: ClipRRect(borderRadius: BorderRadius.circular(8), child: QrView(a, size: 210)),
                    ),
                    const SizedBox(height: 20),
                    AddressText(a, color: NjColors.muted, highlight: NjColors.text),
                    const SizedBox(height: 22),
                    GuideRing(
                      color: NjColors.bandText,
                      active: guide,
                      shape: BoxShape.rectangle,
                      radius: 28,
                      child: FilledButton.icon(
                        key: const ValueKey('naranjita-copy'),
                        style: FilledButton.styleFrom(
                          backgroundColor: DColors.orange,
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: () {
                          onCopy(a);
                          ScaffoldMessenger.maybeOf(context)
                            ?..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(duration: Duration(milliseconds: 1200), content: Text(UiStrings.njCopied)),
                            );
                        },
                        icon: const Icon(Icons.copy),
                        label: const Text(
                          UiStrings.njCopy,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({
    required this.version,
    required this.onBack,
    this.v12,
    this.verified = false,
    this.onCheck,
    this.onWipe,
    this.channels,
    this.lnBackup = false,
    this.lnAddress,
    this.onLnAddress,
    this.v15,
    this.onHwAdd,
    this.onWebsite,
    this.guideWebsite = false,
  });

  /// Naranjita 1.5: sección Hardware wallet (Añadir o Quitar).
  final NjV15Actions? v15;
  final VoidCallback? onHwAdd;

  /// Acerca de › **Sitio web** (script.md §2.10.1).
  final VoidCallback? onWebsite;
  final bool guideWebsite;

  /// 1.4: la entrada **Dirección Lightning** (ver, copiar, compartir; sin borrar ni cambiar).
  final String? lnAddress;
  final VoidCallback? onLnAddress;

  /// 1.3: bajo el estado de la copia, "Tus 12 palabras recuperan también tu saldo de Lightning."
  final bool lnBackup;

  final String version;
  final VoidCallback onBack;

  /// 1.3: Canales (solo lectura).
  final Widget? channels;

  /// 1.2: estado de la copia, Comprobar mi copia y Borrar la wallet de este teléfono.
  final Nj12Actions? v12;
  final bool verified;
  final VoidCallback? onCheck;
  final VoidCallback? onWipe;

  @override
  Widget build(BuildContext context) {
    // Como los ajustes de Android: secciones con título, filas, lo peligroso aparte y en rojo
    // apagado, y Acerca de al final.
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        NjBar(title: UiStrings.njSettings, onBack: onBack),
        if (v12 != null) ...[
          const _Section(UiStrings.njSecBackup),
          _Row(
            key: const ValueKey('nj-backup-status'),
            icon: verified ? Icons.verified_outlined : Icons.error_outline,
            title: verified ? UiStrings.njBackupOk : UiStrings.njBackupNo,
            subtitle: lnBackup ? UiStrings.njLnBackup : null,
          ),
          _Row(
            key: const ValueKey('nj-check-backup'),
            icon: Icons.fact_check_outlined,
            title: UiStrings.njCheckBackup,
            onTap: onCheck,
          ),
          const _Section(UiStrings.njSecPhone),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: GuideRing(
              color: NjColors.bandText,
              active: v12!.guideWipe,
              shape: BoxShape.rectangle,
              radius: 12,
              child: Material(
                color: const Color(0x22C26A62),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: const ValueKey('nj-wipe'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: onWipe,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, color: _danger, size: 22),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(UiStrings.njWipe, style: TextStyle(color: _danger, fontSize: 15)),
                              SizedBox(height: 2),
                              Text(UiStrings.njWipeNote, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        if (channels != null) ...[const _Section(UiStrings.njChannels), channels!],
        if (v15 != null) ...[
          const _Section(UiStrings.njHwSection),
          if (v15!.cajita.addedToNaranjita)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.memory_outlined, color: Color(0xFFE0C070), size: 22),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '${v15!.cajita.hwName} · ${UiStrings.njHwWatchOnly}',
                      style: const TextStyle(color: NjColors.text, fontSize: 15),
                    ),
                  ),
                  GuideRing(
                    color: NjColors.bandText,
                    active: v15!.guideHwRemoveCajita,
                    shape: BoxShape.rectangle,
                    radius: 8,
                    child: TextButton(
                      key: const ValueKey('nj-settings-hw-remove'),
                      onPressed: () {
                        if (v15!.onHwRemoveById != null) {
                          v15!.onHwRemoveById!('cajita');
                        } else {
                          v15!.onHwRemove();
                        }
                      },
                      child: const Text(UiStrings.njHwRemove, style: TextStyle(color: _danger)),
                    ),
                  ),
                ],
              ),
            ),
          if (v15!.cajita.decoyAdded)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.memory_outlined, color: Color(0xFFE0C070), size: 22),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '${v15!.cajita.decoyName} · ${UiStrings.njHwWatchOnly}',
                      style: const TextStyle(color: NjColors.text, fontSize: 15),
                    ),
                  ),
                  GuideRing(
                    color: NjColors.bandText,
                    active: v15!.guideHwRemovePequena,
                    shape: BoxShape.rectangle,
                    radius: 8,
                    child: TextButton(
                      key: const ValueKey('nj-settings-hw-remove-pequena'),
                      onPressed: () => v15!.onHwRemoveById?.call('pequena'),
                      child: const Text(UiStrings.njHwRemove, style: TextStyle(color: _danger)),
                    ),
                  ),
                ],
              ),
            ),
          if (v15!.hwRemoveNote != null && (v15!.cajita.addedToNaranjita || v15!.cajita.decoyAdded))
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                v15!.hwRemoveNote!,
                style: const TextStyle(color: NjColors.muted, fontSize: 12.5, height: 1.35),
              ),
            ),
          if (!v15!.cajita.addedToNaranjita || (v15!.allowMultiple && !v15!.cajita.decoyAdded))
            GuideRing(
              color: NjColors.bandText,
              active: v15!.guideHwAdd,
              shape: BoxShape.rectangle,
              radius: 12,
              child: _Row(
                key: const ValueKey('nj-settings-hw-add'),
                icon: Icons.memory_outlined,
                title: UiStrings.njHwAdd,
                onTap: onHwAdd,
              ),
            ),
        ],
        if (lnAddress != null) ...[
          const _Section(UiStrings.njSettingsLnAddress),
          _Row(
            key: const ValueKey('nj-settings-ln-address'),
            icon: Icons.alternate_email,
            title: lnAddress!,
            onTap: onLnAddress,
          ),
        ],
        const _Section(UiStrings.njSecApp),
        _Row(
          key: const ValueKey('naranjita-version'),
          icon: Icons.system_update_outlined,
          title: UiStrings.njVersion(version),
          subtitle: UiStrings.njSettingsNote,
        ),
        // Acerca de (script.md §2.5): lo que cuenta que los sats no tienen valor real.
        const _Section(UiStrings.njAboutTitle),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 2, 20, onWebsite == null ? 24 : 8),
          child: const Text(
            UiStrings.njAbout,
            key: ValueKey('naranjita-about'),
            style: TextStyle(color: NjColors.text, fontSize: 14.5, height: 1.4),
          ),
        ),
        // La web se busca por tu camino: la tienda o la propia app (capítulo 3, s5-faro).
        if (onWebsite != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GuideRing(
              color: NjColors.bandText,
              active: guideWebsite,
              shape: BoxShape.rectangle,
              radius: 12,
              child: _Row(
                key: const ValueKey('naranjita-website'),
                icon: Icons.public,
                title: UiStrings.website,
                onTap: onWebsite,
              ),
            ),
          ),
      ],
    );
  }
}

/// Rojo apagado: lo que borra (no es el naranja de Bitcoin).
const _danger = Color(0xFFD9897F);

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
    child: Text(
      title,
      style: const TextStyle(color: NjColors.bandText, fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.icon, required this.title, this.subtitle, this.onTap});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: NjColors.muted, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: NjColors.text, fontSize: 15)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: const TextStyle(color: NjColors.muted, fontSize: 12.5)),
                ],
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right, color: NjColors.muted, size: 20),
        ],
      ),
    ),
  );
}

/// Barra con la flecha de volver dentro de la app (como la de TuZona).
class NjBar extends StatelessWidget {
  const NjBar({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: UiStrings.back,
          icon: const Icon(Icons.arrow_back, color: NjColors.text),
          onPressed: onBack,
        ),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: NjColors.text, fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
