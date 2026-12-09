// Un vale de papel (script.md §2.8): el papel del kit (`vale`), su QR y la cifra escrita a mano. El
// QR es el token FALSO `cashuB…` que genera el motor (maranon_state.dart): nunca uno real. Las
// fichas y los vales nunca son naranjas.

import 'package:flutter/material.dart';

import '../../minigames/table/table_stage.dart';
import '../../phone/ui_strings.dart';
import '../naranjita/address_view.dart' show QrView;

class VoucherPaper extends StatelessWidget {
  const VoucherPaper({super.key, required this.voucher, this.size = 140, this.kit = 'vale'});

  final ({String id, String token, int amount, List<double>? screen}) voucher;
  final double size;

  /// `vale`, `vale-doblado` o `vale-arrugado`.
  final String kit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.15,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: TableInk.paper,
                borderRadius: BorderRadius.circular(4),
                boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 4, offset: Offset(1, 2))],
              ),
            ),
          ),
          if (tableKit.contains(kit))
            Positioned.fill(
              child: KitObject(kit, width: size, fit: BoxFit.fill),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ColoredBox(
                color: Colors.white,
                child: QrView(voucher.token, size: size * 0.72),
              ),
              Text(
                UiStrings.groupThousands(voucher.amount),
                key: ValueKey('voucher-amount-${voucher.id}'),
                style: hand(size * 0.17),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
