// Naranjita 1.4: la dirección Lightning (specs/06-the-plaza.md §7.12). Textos del motor en
// ui_strings.dart.
//
// - Recibir › Lightning: arriba, la tarjeta **Tu dirección Lightning** (o **Crear mi dirección**);
//   debajo, "O con una factura".
// - Crear mi dirección: su nombre o un apodo, con el dominio fijo. Sin teclado.
// - Tu dirección Lightning: la dirección entera (nunca recortada) con lo de después de la @ en
//   negrita, su QR, **Copiar**, **Compartir**, los dos avisos y **¿Cómo funciona?**.
//
// Los widgets no conocen el motor: avisan con [NjLnAddressActions].

import 'package:flutter/material.dart';

import '../../../phone/guide_ring.dart';
import '../../../phone/theme.dart';
import '../../../phone/ui_strings.dart';
import '../address_view.dart' show QrView;
import '../naranjita_app.dart' show NjBar, NjColors;
import 'ln_address.dart';

/// Lo que la dirección Lightning le pide al motor (`create_ln_address`, `copy_ln_address`, `share`).
class NjLnAddressActions {
  const NjLnAddressActions({
    required this.address,
    required this.domain,
    required this.create,
    required this.copy,
    required this.share,
    this.name,
    this.nameLabel,
    this.nickname,
    this.guideCreate = false,
    this.guideCopy = false,
    this.guideShare = false,
  });

  /// La dirección del jugador. Null: aún no la creó.
  final String? address;

  /// El dominio fijo (`naranjita.kvola`).
  final String domain;

  /// Las dos opciones: el nombre del jugador como nombre de dirección (null si queda vacío), cómo
  /// se llama el jugador (el título de esa opción) y el apodo que propone Naranjita.
  final String? name;
  final String? nameLabel;
  final String? nickname;

  /// **Crear**: con el apodo o con su nombre. Null: no se creó.
  final String? Function({required bool nickname}) create;

  /// **Copiar** la dirección.
  final VoidCallback copy;

  /// **Compartir**: la hoja del sistema con las mensajerías.
  final void Function(BuildContext context) share;

  /// Aros naranjas en lo que el guion espera.
  final bool guideCreate;
  final bool guideCopy;
  final bool guideShare;
}

/// La dirección entera, sin recortar nunca: el nombre normal y `@dominio` en negrita.
class LnAddressText extends StatelessWidget {
  const LnAddressText(this.address, {super.key, this.fontSize = 17, this.center = false});

  final String address;
  final double fontSize;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final (name, domain) = splitLnAddress(address);
    return Text.rich(
      TextSpan(
        style: TextStyle(color: NjColors.text, fontSize: fontSize, height: 1.3),
        children: [
          TextSpan(text: '$name@'),
          TextSpan(
            text: domain,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
      key: const ValueKey('nj-ln-address-text'),
      textAlign: center ? TextAlign.center : TextAlign.start,
      softWrap: true,
      // Sin `maxLines` ni elipsis: la dirección se ve siempre entera.
    );
  }
}

Widget _button(String key, String label, IconData icon, {required VoidCallback onPressed, bool guide = false}) =>
    GuideRing(
      color: NjColors.bandText,
      active: guide,
      shape: BoxShape.rectangle,
      radius: 28,
      child: OutlinedButton.icon(
        key: ValueKey(key),
        style: OutlinedButton.styleFrom(
          foregroundColor: DColors.orange,
          side: const BorderSide(color: DColors.orange, width: 1.4),
          minimumSize: const Size.fromHeight(46),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
      ),
    );

void _copied(BuildContext context) => ScaffoldMessenger.maybeOf(context)
  ?..hideCurrentSnackBar()
  ..showSnackBar(const SnackBar(duration: Duration(milliseconds: 1200), content: Text(UiStrings.njLnAddressCopied)));

/// Copiar y Compartir, uno al lado del otro.
class _CopyShare extends StatelessWidget {
  const _CopyShare({required this.a});

  final NjLnAddressActions a;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _button(
          'nj-ln-address-copy',
          UiStrings.njCopy,
          Icons.copy,
          guide: a.guideCopy,
          onPressed: () {
            a.copy();
            _copied(context);
          },
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _button(
          'nj-ln-address-share',
          UiStrings.njShare,
          Icons.share_outlined,
          guide: a.guideShare,
          onPressed: () => a.share(context),
        ),
      ),
    ],
  );
}

/// Arriba de Recibir › Lightning: la dirección (con Copiar y Compartir; al tocarla, la pantalla
/// entera) o **Crear mi dirección**.
class LnAddressCard extends StatelessWidget {
  const LnAddressCard({super.key, required this.a, required this.onCreate, required this.onOpen});

  final NjLnAddressActions a;
  final VoidCallback onCreate;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final addr = a.address;
    return Container(
      key: const ValueKey('nj-ln-address-card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: NjColors.card, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.alternate_email, color: DColors.orange, size: 20),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  UiStrings.njLnAddress,
                  style: TextStyle(color: NjColors.text, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (addr == null)
            GuideRing(
              color: NjColors.bandText,
              active: a.guideCreate,
              shape: BoxShape.rectangle,
              radius: 28,
              child: FilledButton(
                key: const ValueKey('nj-ln-address-create'),
                style: FilledButton.styleFrom(
                  backgroundColor: DColors.orange,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: onCreate,
                child: const Text(
                  UiStrings.njLnAddressCreate,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            )
          else ...[
            InkWell(
              key: const ValueKey('nj-ln-address-open'),
              onTap: onOpen,
              child: Row(
                children: [
                  Expanded(child: LnAddressText(addr, fontSize: 16)),
                  const Icon(Icons.qr_code_2, color: NjColors.muted),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _CopyShare(a: a),
          ],
        ],
      ),
    );
  }
}

/// **Crear mi dirección**: su nombre o un apodo. El dominio va fijo; no se escribe a mano.
class CreateLnAddressScreen extends StatefulWidget {
  const CreateLnAddressScreen({super.key, required this.a, required this.onBack, required this.onCreated});

  final NjLnAddressActions a;
  final VoidCallback onBack;
  final VoidCallback onCreated;

  @override
  State<CreateLnAddressScreen> createState() => _CreateLnAddressScreenState();
}

class _CreateLnAddressScreenState extends State<CreateLnAddressScreen> {
  /// null: sin elegir; true: el apodo; false: su nombre.
  bool? _nickname;

  @override
  void initState() {
    super.initState();
    // Si el nombre queda vacío, solo sale el apodo (ya elegido).
    if (widget.a.name == null) _nickname = true;
  }

  Widget _option({required bool nickname, required String title, required String local}) {
    final selected = _nickname == nickname;
    return Card(
      color: NjColors.card,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? DColors.orange : Colors.transparent, width: 1.6),
      ),
      child: InkWell(
        key: ValueKey(nickname ? 'nj-ln-address-nickname' : 'nj-ln-address-name'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _nickname = nickname),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: selected ? DColors.orange : NjColors.muted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: NjColors.text, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    LnAddressText('$local@${widget.a.domain}', fontSize: 14.5),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.a;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njLnAddressCreate, onBack: widget.onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              const Text(
                UiStrings.njLnAddressChoose,
                style: TextStyle(color: NjColors.text, fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(UiStrings.njLnAddressSeen, style: TextStyle(color: NjColors.muted, fontSize: 14)),
              const SizedBox(height: 16),
              if (a.name != null) _option(nickname: false, title: a.nameLabel ?? a.name!, local: a.name!),
              if (a.nickname != null) _option(nickname: true, title: UiStrings.njLnAddressNickname, local: a.nickname!),
              const SizedBox(height: 12),
              GuideRing(
                color: NjColors.bandText,
                active: a.guideCreate && _nickname != null,
                shape: BoxShape.rectangle,
                radius: 28,
                child: FilledButton(
                  key: const ValueKey('nj-ln-address-confirm'),
                  style: FilledButton.styleFrom(
                    backgroundColor: DColors.orange,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: const Color(0xFF4A3A28),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _nickname == null
                      ? null
                      : () {
                          if (a.create(nickname: _nickname!) != null) widget.onCreated();
                        },
                  child: const Text(
                    UiStrings.njLnAddressCreateBtn,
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

/// **Tu dirección Lightning**: entera, con su QR, Copiar, Compartir, los avisos y ¿Cómo funciona?
class LnAddressScreen extends StatelessWidget {
  const LnAddressScreen({super.key, required this.a, required this.onBack});

  final NjLnAddressActions a;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final addr = a.address ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njLnAddress, onBack: onBack),
        Expanded(
          child: ListView(
            key: const ValueKey('nj-ln-address-screen'),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              Center(
                child: ClipRRect(borderRadius: BorderRadius.circular(8), child: QrView(addr, size: 180)),
              ),
              const SizedBox(height: 14),
              LnAddressText(addr, fontSize: 19, center: true),
              const SizedBox(height: 14),
              _CopyShare(a: a),
              const SizedBox(height: 16),
              const Text(
                UiStrings.njLnAddressAlways,
                style: TextStyle(color: NjColors.text, fontSize: 14.5, height: 1.35),
              ),
              const SizedBox(height: 8),
              const Text(UiStrings.njLnAddressWho, style: TextStyle(color: NjColors.muted, fontSize: 14, height: 1.35)),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('nj-ln-address-how'),
                  style: TextButton.styleFrom(foregroundColor: NjColors.bandText, padding: EdgeInsets.zero),
                  onPressed: () => showLnAddressHow(context),
                  child: const Text(UiStrings.njLnAddressHow, style: TextStyle(fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// La hoja **¿Cómo funciona?**: una idea por línea.
Future<void> showLnAddressHow(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: NjColors.card,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      key: const ValueKey('nj-ln-address-how-sheet'),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            UiStrings.njLnAddressHow,
            style: TextStyle(color: NjColors.text, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          for (final line in UiStrings.njLnAddressHowLines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(line, style: const TextStyle(color: NjColors.text, fontSize: 14.5, height: 1.35)),
            ),
          const SizedBox(height: 4),
          TextButton(
            key: const ValueKey('nj-ln-address-how-close'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(UiStrings.close, style: TextStyle(color: NjColors.bandText)),
          ),
        ],
      ),
    ),
  ),
);
