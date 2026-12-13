// Pantallas de Naranjita 1.5: Enviar › On-chain (con comisiones dinámicas según La Cola),
// tarjeta Cajita · solo mirar, Recibir con verificación en la cajita, Detalle de movimiento
// pendiente con Acelerar (solo del lado de quien envía), y Ajustes › Hardware wallet
// (specs/08-the-fortress.md §9).

import 'package:flutter/material.dart';

import '../../../engine/cajita_state.dart';
import '../../../phone/guide_ring.dart';
import '../../../phone/theme.dart';
import '../../../phone/ui_strings.dart';
import '../address_view.dart';
import '../lightning/ln_screens.dart' show SuggestField;
import '../naranjita_app.dart' show NjBar, NjColors;
import '../naranjita_state.dart';

/// Una opción de comisión on-chain calculada según el estado de la cola (`calm` | `full`).
class OnchainFeeOption {
  const OnchainFeeOption({required this.id, required this.name, required this.rate, required this.sats, required this.label});

  final String id; // 'low' | 'normal' | 'high'
  final String name;
  final int rate; // sat/vB
  final int sats; // rate * vsize
  final String label;
}

/// Calcula las tres comisiones on-chain según [mempoolState] (`calm` o `full`) y [vsize] (140 vB).
List<OnchainFeeOption> onchainFeeOptions(String mempoolState, {int vsize = 140}) {
  final full = mempoolState == 'full';
  final labels = full ? UiStrings.njFeeLabelFull : UiStrings.njFeeLabelCalm;
  final rates = full ? const {'low': 2, 'normal': 4, 'high': 8} : const {'low': 1, 'normal': 2, 'high': 4};
  return [
    for (final id in const ['low', 'normal', 'high'])
      OnchainFeeOption(
        id: id,
        name: UiStrings.njFeeNames[id]!,
        rate: rates[id]!,
        sats: rates[id]! * vsize,
        label: labels[id]!,
      ),
  ];
}

/// Lo que Naranjita 1.5 le pide al motor. Los widgets no importan `StoryEngine`.
class NjV15Actions {
  const NjV15Actions({
    required this.cajita,
    required this.mempoolState,
    required this.paste,
    required this.onCopyCajitaAddress,
    required this.onOpenMempool,
    required this.onVerifyAddressOnDevice,
    required this.onSendOnchain,
    required this.onAccelerate,
    required this.onRequestSign,
    required this.onConfirmSignedSend,
    required this.onHwAddStart,
    required this.onHwAddSave,
    required this.onHwRemove,
    this.vsize = 140,
    this.swapNote,
    this.hwName = 'Cajita',
    this.cajitaServer = 'up',
    this.serverStatus,
    this.suggestAmount,
    this.addressVerified = false,
    this.signatureReceived = false,
    this.onWrongSource,
    this.guideHwAdd = false,
    this.guideHwCard = false,
    this.guideHwReceive = false,
    this.guideHwCopy = false,
    this.guideSendOnchain = false,
    this.guideViewQueue = false,
    this.guideVerifyOnDevice = false,
    this.guideAccelerate = false,
    this.guideSign = false,
    this.allowMultiple = false,
    this.hwRemoveNote,
    this.onHwRemoveById,
    this.guideHwRemoveCajita = false,
    this.guideHwRemovePequena = false,
    this.guideDecoyCard = false,
    this.onSwap,
    this.suggestSwapAmount,
    this.suggestSwapDirection,
    this.guideSwap = false,
  });

  final CajitaState cajita;
  final String mempoolState; // 'calm' | 'full'
  final int vsize;
  final String? swapNote;
  final String hwName;
  final String cajitaServer; // 'up' | 'down'
  final String? serverStatus;
  final int? suggestAmount;
  final bool addressVerified;
  final bool signatureReceived;
  final bool allowMultiple;
  final String? hwRemoveNote;

  final String? Function() paste;
  final void Function(String address) onCopyCajitaAddress;
  final VoidCallback onOpenMempool;
  final void Function(String address) onVerifyAddressOnDevice;
  final bool Function({required String to, required int amount, required String source, required String fee}) onSendOnchain;
  final VoidCallback? onWrongSource;
  final bool Function(String fee) onAccelerate;
  final void Function({required int amount, required String toAddress, required int feeSats}) onRequestSign;
  final VoidCallback onConfirmSignedSend;
  final VoidCallback onHwAddStart;
  final void Function(String name) onHwAddSave;
  final VoidCallback onHwRemove;
  final void Function(String id)? onHwRemoveById;

  final bool guideHwAdd;
  final bool guideHwCard;
  final bool guideHwReceive;
  final bool guideHwCopy;
  final bool guideSendOnchain;
  final bool guideViewQueue;
  final bool guideVerifyOnDevice;
  final bool guideAccelerate;
  final bool guideSign;
  final bool guideHwRemoveCajita;
  final bool guideHwRemovePequena;
  final bool guideDecoyCard;
  final bool Function({required String direction, required int amount})? onSwap;
  final int? suggestSwapAmount;
  final String? suggestSwapDirection;
  final bool guideSwap;
}

/// Datos de un envío on-chain preparados antes del Resumen.
class OnchainDraft {
  const OnchainDraft({
    required this.address,
    required this.amount,
    required this.source, // 'lightning' | 'onchain' | 'cajita'
    required this.to, // 'cajita' | 'naranjita'
    required this.fee,
  });

  final String address;
  final int amount;
  final String source;
  final String to;
  final OnchainFeeOption fee;
}

/// Tarjeta **Cajita · solo mirar** (o **Pequeña · solo mirar** en cap. 9) en el inicio de Naranjita 1.5.
class CajitaHomeCard extends StatelessWidget {
  const CajitaHomeCard({
    super.key,
    required this.cajita,
    required this.onTap,
    this.guide = false,
    this.decoy = false,
  });

  final CajitaState cajita;
  final VoidCallback onTap;
  final bool guide;
  final bool decoy;

  @override
  Widget build(BuildContext context) {
    final name = decoy ? cajita.decoyName : cajita.hwName;
    final bal = decoy ? cajita.decoyBalanceSats : cajita.balanceSats;
    final moves = decoy ? cajita.decoyMovements : cajita.movements;
    final pendingIn = decoy ? cajita.decoyPendingInSats : cajita.pendingInSats;
    final pending = moves.where((m) => !m.confirmed).length + (pendingIn > 0 && moves.every((m) => m.confirmed) ? 1 : 0);
    return GuideRing(
      color: NjColors.bandText,
      active: guide,
      shape: BoxShape.rectangle,
      radius: 14,
      child: Material(
        key: ValueKey(decoy ? 'nj-hw-card-pequena' : 'nj-hw-card'),
        color: NjColors.card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.memory_outlined, color: Color(0xFFE0C070), size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$name · ${UiStrings.njHwWatchOnly}',
                        style: const TextStyle(color: NjColors.text, fontSize: 15.5, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        UiStrings.sats(bal),
                        key: ValueKey(decoy ? 'nj-hw-decoy-balance-$bal' : 'nj-hw-balance-$bal'),
                        style: const TextStyle(color: NjColors.text, fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      if (pending > 0) ...[
                        const SizedBox(height: 2),
                        Text(
                          UiStrings.njHwPendingCount(pending),
                          key: ValueKey(decoy ? 'nj-hw-decoy-pending-$pending' : 'nj-hw-pending-$pending'),
                          style: const TextStyle(color: NjColors.bandText, fontSize: 12.5),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: NjColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dentro de la tarjeta Cajita (o Pequeña): saldo, Recibir, Enviar y movimientos.
class HwWalletScreen extends StatelessWidget {
  const HwWalletScreen({
    super.key,
    required this.a,
    required this.onBack,
    required this.onReceive,
    required this.onSend,
    required this.onMovement,
    this.decoy = false,
  });

  final NjV15Actions a;
  final VoidCallback onBack;
  final VoidCallback onReceive;
  final VoidCallback onSend;
  final void Function(CajitaMovement m) onMovement;
  final bool decoy;

  @override
  Widget build(BuildContext context) {
    final c = a.cajita;
    final name = decoy ? c.decoyName : c.hwName;
    final bal = decoy ? c.decoyBalanceSats : c.balanceSats;
    final rawMoves = decoy ? c.decoyMovements : c.movements;
    final pendingCount = rawMoves.where((m) => !m.confirmed).length;
    final moves = rawMoves.reversed.toList();
    return Column(
      key: const ValueKey('nj-hw-wallet'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: '$name · ${UiStrings.njHwWatchOnly}', onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
            children: [
              Text(
                UiStrings.sats(bal),
                textAlign: TextAlign.center,
                style: const TextStyle(color: NjColors.text, fontSize: 32, fontWeight: FontWeight.w700),
              ),
              if (pendingCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    UiStrings.njHwPendingCount(pendingCount),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: NjColors.bandText, fontSize: 13),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  UiStrings.njHwSignNote,
                  key: ValueKey('nj-hw-sign-note'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: NjColors.muted, fontSize: 12.5),
                ),
              ),
              if (a.serverStatus != null) ...[
                const SizedBox(height: 10),
                Container(
                  key: const ValueKey('nj-hw-server-status'),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: NjColors.card, borderRadius: BorderRadius.circular(10)),
                  child: Text(a.serverStatus!, style: const TextStyle(color: NjColors.bandText, fontSize: 13)),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: GuideRing(
                      color: NjColors.bandText,
                      active: a.guideHwReceive,
                      shape: BoxShape.rectangle,
                      radius: 28,
                      child: FilledButton.icon(
                        key: const ValueKey('nj-hw-receive'),
                        style: FilledButton.styleFrom(
                          backgroundColor: DColors.orange,
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(46),
                        ),
                        onPressed: onReceive,
                        icon: const Icon(Icons.south_west),
                        label: const Text(UiStrings.njReceive, style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('nj-hw-send'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: DColors.orange,
                        disabledForegroundColor: NjColors.muted,
                        side: BorderSide(color: bal > 0 ? DColors.orange : const Color(0xFF443E38), width: 1.4),
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: bal > 0 ? onSend : null,
                      icon: const Icon(Icons.north_east),
                      label: const Text(UiStrings.njSend, style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (moves.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    UiStrings.njHwNoMoves,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: NjColors.muted, fontSize: 14),
                  ),
                ),
              for (var i = 0; i < moves.length; i++)
                GuideRing(
                  color: NjColors.bandText,
                  active: (a.guideAccelerate || a.guideViewQueue) && !moves[i].confirmed,
                  shape: BoxShape.rectangle,
                  radius: 12,
                  child: Card(
                    color: NjColors.card,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      key: ValueKey('nj-hw-move-$i'),
                      onTap: () => onMovement(moves[i]),
                      leading: Icon(
                        moves[i].incoming ? Icons.south_west : Icons.north_east,
                        color: DColors.orange,
                      ),
                      title: Text(
                        UiStrings.keepUnit(
                          '${moves[i].incoming ? UiStrings.njReceived : UiStrings.njOnchainSent} · ${UiStrings.sats(moves[i].amount)}',
                        ),
                        style: const TextStyle(color: NjColors.text, fontSize: 15),
                      ),
                      subtitle: Text(
                        [
                          if (moves[i].feeSats != null) UiStrings.njOnchainFeeLine(moves[i].feeSats!),
                          if (moves[i].blockHeight != null) UiStrings.njInBlock(moves[i].blockHeight!),
                        ].join(' · '),
                        style: const TextStyle(color: NjColors.muted, fontSize: 12.5),
                      ),
                      trailing: Text(
                        moves[i].confirmed ? UiStrings.njConfirmed : UiStrings.njPending,
                        style: TextStyle(
                          color: moves[i].confirmed ? NjColors.ok : NjColors.bandText,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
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
}
/// Recibir en la tarjeta Cajita: QR, dirección con principio/medio/final, Copiar y Ver en la cajita.
class HwReceiveScreen extends StatefulWidget {
  const HwReceiveScreen({super.key, required this.a, required this.onBack, this.decoy = false});

  final NjV15Actions a;
  final VoidCallback onBack;
  final bool decoy;

  @override
  State<HwReceiveScreen> createState() => _HwReceiveScreenState();
}

class _HwReceiveScreenState extends State<HwReceiveScreen> {
  @override
  void initState() {
    super.initState();
    // Si la cajita está conectada y abierta, enseña la dirección automáticamente en su pantallita.
    final c = widget.a.cajita;
    final addr = (widget.decoy ? c.decoyAddress : c.address) ?? '';
    if (c.connected && c.unlocked && addr.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.a.onVerifyAddressOnDevice(addr);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.a;
    final addr = (widget.decoy ? a.cajita.decoyAddress : a.cajita.address) ?? '';
    final name = widget.decoy ? a.cajita.decoyName : a.cajita.hwName;
    return Column(
      key: const ValueKey('nj-hw-receive-screen'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: '$name · ${UiStrings.njReceive}', onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 92),
            children: [
              if (addr.isNotEmpty) ...[
                Center(
                  child: ClipRRect(borderRadius: BorderRadius.circular(8), child: QrView(addr, size: 185)),
                ),
                const SizedBox(height: 16),
                AddressText(
                  addr,
                  color: NjColors.muted,
                  highlight: NjColors.text,
                  highlightMiddle: true,
                  fontSize: 15.5,
                ),
                const SizedBox(height: 10),
                const Text(
                  UiStrings.njHwCheckAlso,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: NjColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 16),
                GuideRing(
                  color: NjColors.bandText,
                  active: a.guideHwCopy,
                  shape: BoxShape.rectangle,
                  radius: 28,
                  child: FilledButton.icon(
                    key: const ValueKey('nj-hw-copy'),
                    style: FilledButton.styleFrom(
                      backgroundColor: DColors.orange,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () {
                      a.onCopyCajitaAddress(addr);
                      ScaffoldMessenger.maybeOf(context)
                        ?..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(duration: Duration(milliseconds: 1200), content: Text(UiStrings.njCopied)),
                        );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text(UiStrings.njCopy, style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const ValueKey('nj-hw-receive-verify'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: NjColors.text,
                    side: const BorderSide(color: Color(0xFF4A423A)),
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: () => a.onVerifyAddressOnDevice(addr),
                  icon: const Icon(Icons.memory_outlined, size: 18),
                  label: const Text(UiStrings.njHwViewOnDevice),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Enviar › On-chain (desde Naranjita o desde la tarjeta Cajita).
class SendOnchainScreen extends StatefulWidget {
  const SendOnchainScreen({
    super.key,
    required this.wallet,
    required this.a,
    required this.onBack,
    required this.onReview,
    this.fromCajita = false,
  });

  final NaranjitaState wallet;
  final NjV15Actions a;
  final VoidCallback onBack;
  final void Function(OnchainDraft draft) onReview;
  final bool fromCajita;

  @override
  State<SendOnchainScreen> createState() => _SendOnchainScreenState();
}

class _SendOnchainScreenState extends State<SendOnchainScreen> {
  String _address = '';
  final _amount = TextEditingController();
  late String _source;
  String _feeId = 'low';

  @override
  void initState() {
    super.initState();
    _source = widget.fromCajita ? 'cajita' : 'onchain';
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _sats => int.tryParse(_amount.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final fees = onchainFeeOptions(widget.a.mempoolState, vsize: widget.a.vsize);
    final selectedFee = fees.firstWhere((f) => f.id == _feeId, orElse: () => fees.first);
    final ocBal = widget.wallet.balance;
    final needMoreOnchain = !widget.fromCajita && _sats > 0 && ocBal < _sats + selectedFee.sats;

    return Column(
      key: const ValueKey('nj-send-onchain'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: '${UiStrings.njSend} · ${UiStrings.njOnChain}', onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            children: [
              const Text(UiStrings.njOnchainTo, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: NjColors.card, borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_address.isNotEmpty)
                      AddressText(
                        _address,
                        color: NjColors.muted,
                        highlight: NjColors.text,
                        highlightMiddle: true,
                        fontSize: 13.5,
                        textAlign: TextAlign.left,
                      )
                    else
                      const Text('bcrt1q…', style: TextStyle(color: NjColors.muted, fontFamily: 'monospace', fontSize: 13.5)),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        key: const ValueKey('nj-onchain-paste'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DColors.orange,
                          side: const BorderSide(color: DColors.orange),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () {
                          final p = widget.a.paste();
                          if (p != null && p.isNotEmpty) setState(() => _address = p);
                        },
                        icon: const Icon(Icons.content_paste, size: 16),
                        label: const Text(UiStrings.tzPaste),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SuggestField(
                fieldKey: const ValueKey('nj-onchain-amount'),
                label: UiStrings.njOnchainAmount,
                controller: _amount,
                numeric: true,
                suggestion: widget.a.suggestAmount?.toString(),
                shown: widget.a.suggestAmount == null ? null : UiStrings.groupThousands(widget.a.suggestAmount!),
                offerAlways: true,
                onChanged: () => setState(() {}),
              ),
              if (!widget.fromCajita) ...[
                const SizedBox(height: 10),
                Text(
                  '${UiStrings.njOnChain} · ${UiStrings.sats(ocBal)}',
                  key: const ValueKey('nj-onchain-available'),
                  style: const TextStyle(color: NjColors.muted, fontSize: 13),
                ),
                if (needMoreOnchain)
                  Container(
                    key: const ValueKey('nj-onchain-need-swap'),
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A2A16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: DColors.orange),
                    ),
                    child: const Text(
                      UiStrings.njSwapNeedMoreOnchain,
                      style: TextStyle(color: NjColors.text, fontSize: 13, height: 1.3),
                    ),
                  ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text(UiStrings.njOnchainFee, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
                  const Spacer(),
                  GuideRing(
                    color: NjColors.bandText,
                    active: widget.a.guideViewQueue,
                    shape: BoxShape.rectangle,
                    radius: 16,
                    child: TextButton(
                      key: const ValueKey('nj-view-queue'),
                      onPressed: widget.a.onOpenMempool,
                      child: const Text(UiStrings.njOnchainViewQueue, style: TextStyle(color: DColors.orange)),
                    ),
                  ),
                ],
              ),
              for (final f in fees)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _OnchainFeeTile(
                    key: ValueKey('nj-onchain-fee-${f.id}'),
                    option: f,
                    selected: _feeId == f.id,
                    onTap: () => setState(() => _feeId = f.id),
                  ),
                ),
              const SizedBox(height: 10),
              FilledButton(
                key: const ValueKey('nj-onchain-next'),
                style: FilledButton.styleFrom(
                  backgroundColor: DColors.orange,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _address.isEmpty || _sats <= 0 || needMoreOnchain
                    ? null
                    : () {
                        final to = widget.fromCajita
                            ? 'naranjita'
                            : (_address == widget.a.cajita.decoyAddress ? 'pequena' : 'cajita');
                        widget.onReview(
                          OnchainDraft(address: _address, amount: _sats, source: _source, to: to, fee: selectedFee),
                        );
                      },
                child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class _OnchainFeeTile extends StatelessWidget {
  const _OnchainFeeTile({super.key, required this.option, required this.selected, required this.onTap});

  final OnchainFeeOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF3A2A16) : NjColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selected ? DColors.orange : const Color(0xFF3A332C), width: selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${option.name} · ${UiStrings.njSatVb(option.rate)}',
                      style: const TextStyle(color: NjColors.text, fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(option.label, style: const TextStyle(color: NjColors.muted, fontSize: 12)),
                  ],
                ),
              ),
              Text(
                UiStrings.sats(option.sats),
                style: const TextStyle(color: NjColors.bandText, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resumen del envío on-chain: dirección destacada, importe, comisión, total, Ver en la cajita y Enviar.
class SendOnchainSummaryScreen extends StatelessWidget {
  const SendOnchainSummaryScreen({
    super.key,
    required this.draft,
    required this.a,
    required this.onBack,
    required this.onSent,
  });

  final OnchainDraft draft;
  final NjV15Actions a;
  final VoidCallback onBack;
  final VoidCallback onSent;

  @override
  Widget build(BuildContext context) {
    final total = draft.amount + draft.fee.sats;
    final isFromCajita = draft.source == 'cajita';
    final change = isFromCajita ? (a.cajita.balanceSats - total).clamp(0, a.cajita.balanceSats) : null;
    final canSend = isFromCajita ? a.signatureReceived : true;

    return Column(
      key: const ValueKey('nj-onchain-summary'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njOnchainSummary, onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
            children: [
              const Text(UiStrings.njOnchainTo, style: TextStyle(color: NjColors.muted, fontSize: 12.5)),
              const SizedBox(height: 4),
              AddressText(
                draft.address,
                color: NjColors.muted,
                highlight: NjColors.text,
                highlightMiddle: true,
                fontSize: 14,
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 14),
              _SummaryRow(UiStrings.tzAmount, UiStrings.sats(draft.amount)),
              _SummaryRow(
                UiStrings.njOnchainFee,
                UiStrings.njOnchainFeeDetail(draft.fee.rate, draft.fee.sats),
              ),
              _SummaryRow(UiStrings.njOnchainTotal, UiStrings.sats(total), strong: true),
              if (change != null) _SummaryRow(UiStrings.njOnchainChange, UiStrings.sats(change)),
              if (draft.to == 'cajita') ...[
                const SizedBox(height: 14),
                if (a.addressVerified)
                  const Row(
                    key: ValueKey('nj-hw-verified-badge'),
                    children: [
                      Icon(Icons.check_circle_outline, color: NjColors.ok, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(UiStrings.njHwVerified, style: TextStyle(color: NjColors.ok, fontSize: 13.5)),
                      ),
                    ],
                  )
                else
                  GuideRing(
                    color: NjColors.bandText,
                    active: a.guideVerifyOnDevice,
                    shape: BoxShape.rectangle,
                    radius: 28,
                    child: OutlinedButton.icon(
                      key: const ValueKey('nj-verify-on-cajita'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE0C070),
                        side: const BorderSide(color: Color(0xFFE0C070)),
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: () => a.onVerifyAddressOnDevice(draft.address),
                      icon: const Icon(Icons.memory_outlined),
                      label: const Text(UiStrings.njHwViewOnDevice),
                    ),
                  ),
              ],
              if (isFromCajita) ...[
                const SizedBox(height: 14),
                if (a.signatureReceived)
                  const Text(
                    UiStrings.njHwSigReceived,
                    key: ValueKey('nj-sig-received'),
                    style: TextStyle(color: NjColors.ok, fontSize: 14, fontWeight: FontWeight.w600),
                  )
                else
                  GuideRing(
                    color: NjColors.bandText,
                    active: a.guideSign,
                    shape: BoxShape.rectangle,
                    radius: 28,
                    child: OutlinedButton.icon(
                      key: const ValueKey('nj-sign-with-cajita'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE0C070),
                        side: const BorderSide(color: Color(0xFFE0C070)),
                        minimumSize: const Size.fromHeight(46),
                      ),
                      onPressed: () => a.onRequestSign(
                        amount: draft.amount,
                        toAddress: draft.address,
                        feeSats: draft.fee.sats,
                      ),
                      icon: const Icon(Icons.memory_outlined),
                      label: const Text(UiStrings.njHwSignWithDevice),
                    ),
                  ),
              ],
              const SizedBox(height: 18),
              GuideRing(
                color: NjColors.bandText,
                active: a.guideSendOnchain && (!isFromCajita || a.signatureReceived),
                shape: BoxShape.rectangle,
                radius: 28,
                child: FilledButton(
                  key: const ValueKey('nj-onchain-send-confirm'),
                  style: FilledButton.styleFrom(
                    backgroundColor: DColors.orange,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: !canSend
                      ? null
                      : () {
                          if (isFromCajita) {
                            a.onConfirmSignedSend();
                            onSent();
                          } else {
                            final ok = a.onSendOnchain(
                              to: draft.to,
                              amount: draft.amount,
                              source: draft.source,
                              fee: draft.fee.id,
                            );
                            if (ok) onSent();
                          }
                        },
                  child: const Text(UiStrings.send, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: NjColors.muted, fontSize: 13.5))),
          Text(
            value,
            style: TextStyle(
              color: strong ? NjColors.bandText : NjColors.text,
              fontSize: strong ? 16 : 14.5,
              fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Detalle de un movimiento de la tarjeta Cajita (con Ver en La Cola y Acelerar si procede).
class HwTxDetailsScreen extends StatelessWidget {
  const HwTxDetailsScreen({
    super.key,
    required this.movement,
    required this.a,
    required this.onBack,
    required this.onAccelerate,
    this.tipHeight,
  });

  final CajitaMovement movement;
  final NjV15Actions a;
  final VoidCallback onBack;
  final VoidCallback onAccelerate;
  final int? tipHeight;

  @override
  Widget build(BuildContext context) {
    // Acelerar solo aparece del lado de quien envía y si lo firmó una llave del jugador (spec §9.3).
    final canAccelerate = !movement.confirmed && !movement.incoming && !movement.fromLightning;
    final confs = movement.confirmed && movement.blockHeight != null && tipHeight != null
        ? (tipHeight! - movement.blockHeight! + 1).clamp(1, 999999)
        : 0;

    return Column(
      key: const ValueKey('nj-hw-tx-details'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njDetails, onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
            children: [
              Text(
                movement.confirmed ? UiStrings.njConfirmed : UiStrings.njPendingWaitBlock,
                style: TextStyle(
                  color: movement.confirmed ? NjColors.ok : NjColors.bandText,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _SummaryRow(UiStrings.tzAmount, UiStrings.sats(movement.amount), strong: true),
              if (movement.feeRate != null && movement.feeSats != null)
                _SummaryRow(
                  UiStrings.njOnchainFee,
                  UiStrings.njOnchainFeeDetail(movement.feeRate!, movement.feeSats!),
                ),
              if (movement.blockHeight != null) ...[
                _SummaryRow(UiStrings.njBlock, UiStrings.groupThousands(movement.blockHeight!)),
                if (confs > 0) _SummaryRow(UiStrings.njConfirmations, '$confs'),
              ],
              if (!movement.confirmed && movement.fromLightning) ...[
                const SizedBox(height: 10),
                const Text(
                  UiStrings.njAccelerateNodeNote,
                  style: TextStyle(color: NjColors.muted, fontSize: 13),
                ),
              ],
              const SizedBox(height: 18),
              GuideRing(
                color: NjColors.bandText,
                active: a.guideViewQueue,
                shape: BoxShape.rectangle,
                radius: 28,
                child: OutlinedButton.icon(
                  key: const ValueKey('nj-view-in-queue'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DColors.orange,
                    side: const BorderSide(color: DColors.orange),
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: a.onOpenMempool,
                  icon: const Icon(Icons.public),
                  label: const Text(UiStrings.njOnchainViewInQueue),
                ),
              ),
              if (canAccelerate) ...[
                const SizedBox(height: 10),
                GuideRing(
                  color: NjColors.bandText,
                  active: a.guideAccelerate,
                  shape: BoxShape.rectangle,
                  radius: 28,
                  child: FilledButton.icon(
                    key: const ValueKey('nj-accelerate-btn'),
                    style: FilledButton.styleFrom(
                      backgroundColor: DColors.orange,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: onAccelerate,
                    icon: const Icon(Icons.fast_forward),
                    label: const Text(UiStrings.njAccelerate, style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Acelerar un pago pendiente (RBF): solo muestra comisiones estrictamente mayores que la actual.
class AccelerateScreen extends StatefulWidget {
  const AccelerateScreen({
    super.key,
    required this.movement,
    required this.a,
    required this.onBack,
    required this.onDone,
  });

  final CajitaMovement movement;
  final NjV15Actions a;
  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  State<AccelerateScreen> createState() => _AccelerateScreenState();
}

class _AccelerateScreenState extends State<AccelerateScreen> {
  String? _selectedId;
  bool _signRequested = false;

  @override
  Widget build(BuildContext context) {
    final currentRate = widget.movement.feeRate ?? 1;
    final options = [
      for (final f in onchainFeeOptions(widget.a.mempoolState, vsize: widget.a.vsize))
        if (f.rate > currentRate) f,
    ];
    final chosen = options.where((o) => o.id == _selectedId).firstOrNull ?? (options.isNotEmpty ? options.first : null);
    final toAddr = widget.a.cajita.lastTx?.toAddress ?? 'bcrt1q…';

    return Column(
      key: const ValueKey('nj-accelerate-screen'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njAccelerateTitle, onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
            children: [
              const Text(
                UiStrings.njAccelerateReplaces,
                style: TextStyle(color: NjColors.bandText, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              for (final f in options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _OnchainFeeTile(
                    key: ValueKey('nj-accel-fee-${f.id}'),
                    option: f,
                    selected: chosen?.id == f.id,
                    onTap: () => setState(() => _selectedId = f.id),
                  ),
                ),
              if (chosen != null) ...[
                const SizedBox(height: 10),
                _SummaryRow(UiStrings.tzAmount, UiStrings.sats(widget.movement.amount)),
                _SummaryRow(UiStrings.njOnchainFee, UiStrings.njOnchainFeeDetail(chosen.rate, chosen.sats)),
                const SizedBox(height: 16),
                if (widget.a.signatureReceived) ...[
                  const Text(
                    UiStrings.njHwSigReceived,
                    key: ValueKey('nj-accel-sig-ok'),
                    style: TextStyle(color: NjColors.ok, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const ValueKey('nj-accel-send'),
                    style: FilledButton.styleFrom(
                      backgroundColor: DColors.orange,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () {
                      widget.a.onConfirmSignedSend();
                      widget.onDone();
                    },
                    child: const Text(UiStrings.send, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ] else if (_signRequested)
                  const Text(
                    UiStrings.njHwLookAtDevice,
                    key: ValueKey('nj-accel-look'),
                    style: TextStyle(color: NjColors.bandText, fontSize: 14),
                  )
                else
                  FilledButton.icon(
                    key: const ValueKey('nj-accel-sign'),
                    style: FilledButton.styleFrom(
                      backgroundColor: DColors.orange,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () {
                      final accepted = widget.a.onAccelerate(chosen.id);
                      if (!accepted) return;
                      widget.a.onRequestSign(
                        amount: widget.movement.amount,
                        toAddress: toAddr,
                        feeSats: chosen.sats,
                      );
                      setState(() => _signRequested = true);
                    },
                    icon: const Icon(Icons.memory_outlined),
                    label: const Text(UiStrings.njHwSignWithDevice, style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Ajustes › Hardware wallet › Añadir: conecta con la cajita por el cable y la guarda en solo mirar.
class HwAddScreen extends StatefulWidget {
  const HwAddScreen({super.key, required this.a, required this.onBack, required this.onSaved});

  final NjV15Actions a;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<HwAddScreen> createState() => _HwAddScreenState();
}

class _HwAddScreenState extends State<HwAddScreen> {
  late final TextEditingController _name = TextEditingController(text: widget.a.hwName);
  late bool _diyConfirmed = widget.a.cajita.pinSet;

  @override
  void initState() {
    super.initState();
    if (_diyConfirmed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.a.onHwAddStart());
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _confirmDiy() {
    setState(() => _diyConfirmed = true);
    widget.a.onHwAddStart();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.a.cajita;
    return Column(
      key: const ValueKey('nj-hw-add-screen'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: '${UiStrings.njHwSection} · ${UiStrings.njHwAdd}', onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
            children: !_diyConfirmed
                ? [
                    Container(
                      key: const ValueKey('nj-hw-diy-card'),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: NjColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE0C070)),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, color: Color(0xFFE0C070), size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  UiStrings.njHwDiyTitle,
                                  style: TextStyle(color: NjColors.text, fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Text(
                            UiStrings.njHwDiyBody,
                            style: TextStyle(color: NjColors.text, fontSize: 14.5, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    GuideRing(
                      color: NjColors.bandText,
                      active: widget.a.guideHwAdd,
                      shape: BoxShape.rectangle,
                      radius: 28,
                      child: FilledButton(
                        key: const ValueKey('nj-hw-diy-continue'),
                        style: FilledButton.styleFrom(
                          backgroundColor: DColors.orange,
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: _confirmDiy,
                        child: const Text(
                          UiStrings.njHwDiyContinue,
                          style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ]
                : [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: NjColors.card, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Icon(
                            c.connected ? Icons.usb : Icons.usb_off,
                            color: c.connected ? const Color(0xFFE0C070) : NjColors.muted,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              UiStrings.njHwConnectCable,
                              style: const TextStyle(color: NjColors.text, fontSize: 14.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.a.serverStatus != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        widget.a.serverStatus!,
                        key: const ValueKey('nj-hw-add-server'),
                        style: const TextStyle(color: NjColors.bandText, fontSize: 13.5),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      key: const ValueKey('nj-hw-name-field'),
                      controller: _name,
                      style: const TextStyle(color: NjColors.text, fontSize: 16),
                      decoration: const InputDecoration(
                        labelText: UiStrings.njHwNameAsk,
                        labelStyle: TextStyle(color: NjColors.muted),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: NjColors.muted)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: DColors.orange, width: 2)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GuideRing(
                      color: NjColors.bandText,
                      active: widget.a.guideHwAdd,
                      shape: BoxShape.rectangle,
                      radius: 28,
                      child: FilledButton(
                        key: const ValueKey('nj-hw-save'),
                        style: FilledButton.styleFrom(
                          backgroundColor: DColors.orange,
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () {
                          final n = _name.text.trim().isEmpty ? widget.a.hwName : _name.text.trim();
                          widget.a.onHwAddSave(n);
                          widget.onSaved();
                        },
                        child: const Text(UiStrings.njHwSave, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
          ),
        ),
      ],
    );
  }
}

/// Pantalla de cambio explícito Lightning ↔ On-chain dentro de Naranjita 1.5 (`NjPage.swap`).
class SwapScreen extends StatefulWidget {
  const SwapScreen({
    super.key,
    required this.wallet,
    required this.a,
    required this.onBack,
    required this.onDone,
  });

  final NaranjitaState wallet;
  final NjV15Actions a;
  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  State<SwapScreen> createState() => _SwapScreenState();
}

class _SwapScreenState extends State<SwapScreen> {
  late String _direction;
  final _amount = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _direction = widget.a.suggestSwapDirection ?? 'ln_to_onchain';
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _sats => int.tryParse(_amount.text.trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final lnLocal = widget.wallet.channel?.local ?? 0;
    final lnRoom = widget.wallet.lightning.receivable;
    final ocBal = widget.wallet.balance;
    final lnToChain = _direction == 'ln_to_onchain';
    final available = lnToChain ? lnLocal : ocBal;
    final fits = lnToChain ? _sats <= lnLocal : (_sats <= ocBal && _sats <= lnRoom);

    return Column(
      key: const ValueKey('nj-swap-screen'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njSwapTitle, onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 92),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: NjColors.card, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lnToChain ? UiStrings.njSwapLnToChain : UiStrings.njSwapChainToLn,
                            key: const ValueKey('nj-swap-direction'),
                            style: const TextStyle(color: NjColors.text, fontSize: 15.5, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${lnToChain ? UiStrings.njLightning : UiStrings.njOnChain}: ${UiStrings.sats(available)}',
                            style: const TextStyle(color: NjColors.muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('nj-swap-flip'),
                      tooltip: UiStrings.njSwap,
                      onPressed: () => setState(() {
                        _direction = lnToChain ? 'onchain_to_ln' : 'ln_to_onchain';
                        _error = null;
                      }),
                      icon: const Icon(Icons.swap_horiz, color: DColors.orange),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SuggestField(
                fieldKey: const ValueKey('nj-swap-amount'),
                label: UiStrings.njOnchainAmount,
                controller: _amount,
                numeric: true,
                suggestion: widget.a.suggestSwapAmount?.toString(),
                shown: widget.a.suggestSwapAmount == null ? null : UiStrings.groupThousands(widget.a.suggestSwapAmount!),
                offerAlways: true,
                onChanged: () => setState(() => _error = null),
              ),
              const SizedBox(height: 12),
              Text(
                widget.a.swapNote ?? UiStrings.njSwapNote,
                style: const TextStyle(color: NjColors.muted, fontSize: 12.5, height: 1.35),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Color(0xFFD9897F), fontSize: 13)),
              ],
              const SizedBox(height: 18),
              GuideRing(
                color: NjColors.bandText,
                active: widget.a.guideSwap && _sats > 0 && fits,
                shape: BoxShape.rectangle,
                radius: 28,
                child: FilledButton(
                  key: const ValueKey('nj-swap-confirm'),
                  style: FilledButton.styleFrom(
                    backgroundColor: DColors.orange,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _sats <= 0
                      ? null
                      : () {
                          if (!fits) {
                            setState(() => _error = UiStrings.njSwapInsufficient);
                            return;
                          }
                          final ok = widget.a.onSwap?.call(direction: _direction, amount: _sats) ?? false;
                          if (ok) {
                            widget.onDone();
                          } else {
                            setState(() => _error = UiStrings.njSwapInsufficient);
                          }
                        },
                  child: const Text(UiStrings.njSwap, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
