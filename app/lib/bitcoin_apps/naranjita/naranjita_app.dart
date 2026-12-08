// Naranjita 1.0: la wallet propia del juego, solo recibir (specs/01-melting-money.md §7).
//
// Pantallas: bienvenida (la primera vez), inicio (saldo en sats, Recibir, movimientos), Recibir
// (QR, dirección en grupos de 4 y Copiar) y Ajustes de la app (la versión). La banda del Simulador
// va abajo en todas, pequeña y discreta (script.md §2.5). Sin equivalente en dólares ni en CUP: los sats del Simulador no tienen precio.
//
// El widget no conoce el motor: recibe el estado de la wallet y avisa de lo que toca el jugador.

import 'package:flutter/material.dart';

import '../../phone/app_icons.dart';
import '../../phone/guide_ring.dart';
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'address_view.dart';
import 'naranjita_state.dart';

/// Colores de Naranjita: fondo oscuro y el naranja de la marca (es la única app naranja).
abstract final class NjColors {
  static const bg = Color(0xFF17130F);
  static const card = Color(0xFF241D16);
  static const text = Color(0xFFF2ECE6);
  static const muted = Color(0xFFA89C90);
  static const bandText = Color(0xFFFFD9A8);
  static const ok = Color(0xFF7BC67E);
}

enum NjPage { home, receive, settings }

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
  });

  final NaranjitaState wallet;

  /// `naranjita.version` del guion ("1.0").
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

  @override
  State<NaranjitaApp> createState() => _NaranjitaAppState();
}

class _NaranjitaAppState extends State<NaranjitaApp> {
  NjPage _page = NjPage.home;

  void _go(NjPage p) {
    setState(() => _page = p);
    widget.onPage?.call(p);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.wallet;
    final Widget body;
    if (!w.welcomed) {
      body = _Welcome(version: widget.version, onStart: widget.onStart);
    } else {
      body = switch (_page) {
        NjPage.home => _Home(
          wallet: w,
          guide: widget.guideReceive,
          onReceive: () => _go(NjPage.receive),
          onSettings: () => _go(NjPage.settings),
        ),
        NjPage.receive => _Receive(
          address: w.address,
          guide: widget.guideCopy,
          onBack: () => _go(NjPage.home),
          onCopy: widget.onCopy,
        ),
        NjPage.settings => _Settings(version: widget.version, onBack: () => _go(NjPage.home)),
      };
    }
    return Material(
      key: const ValueKey('naranjita'),
      color: NjColors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: body),
          const SimulatorBand(text: UiStrings.njBand),
        ],
      ),
    );
  }
}

/// Banda fija "Simulador: estos sats no tienen valor real.", abajo, pequeña y discreta: no compite con
/// el contenido de la pantalla (script.md §2.5, decidido el 8 de diciembre de 2026).
class SimulatorBand extends StatelessWidget {
  const SimulatorBand({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('naranjita-band'),
      color: NjColors.card,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.science_outlined, size: 12, color: NjColors.muted),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: NjColors.muted, fontSize: 11),
            ),
          ),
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
  const _Home({required this.wallet, required this.guide, required this.onReceive, required this.onSettings});

  final NaranjitaState wallet;
  final bool guide;
  final VoidCallback onReceive;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final moves = wallet.movements.reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
              IconButton(
                key: const ValueKey('naranjita-settings'),
                tooltip: UiStrings.njSettings,
                icon: const Icon(Icons.settings_outlined, color: NjColors.muted),
                onPressed: onSettings,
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
            children: [for (final m in moves) _MovementRow(m)],
          ),
        ),
      ],
    );
  }
}

class _MovementRow extends StatelessWidget {
  const _MovementRow(this.m);

  final NaranjitaMovement m;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: NjColors.card,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.south_west, color: DColors.orange),
        title: Text(
          '${UiStrings.njReceived} · ${UiStrings.sats(m.sats)}',
          style: const TextStyle(color: NjColors.text, fontSize: 15),
        ),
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
        _Bar(title: UiStrings.njReceive, onBack: onBack),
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
  const _Settings({required this.version, required this.onBack});

  final String version;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Bar(title: UiStrings.njSettings, onBack: onBack),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            '${UiStrings.njVersion(version)} ${UiStrings.njSettingsNote}',
            key: const ValueKey('naranjita-version'),
            style: const TextStyle(color: NjColors.text, fontSize: 15.5, height: 1.4),
          ),
        ),
      ],
    );
  }
}

/// Barra con la flecha de volver dentro de la app (como la de TuZona).
class _Bar extends StatelessWidget {
  const _Bar({required this.title, required this.onBack});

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
        Text(
          title,
          style: const TextStyle(color: NjColors.text, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
