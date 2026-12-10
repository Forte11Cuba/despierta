import 'package:flutter/material.dart';

/// Navegador propio del teléfono simulado: sus avisos, hojas de abajo, menús y pantallas que se
/// abren encima viven **dentro del marco** del teléfono, no en la ventana entera.
///
/// Sin él, `showDialog` usa el navegador de la app y centra el aviso en la ventana: con la
/// ventana ancha el panel se sale del marco del teléfono (y si la ventana es más ancha que el
/// marco, el texto se calcula con el ancho de la ventana y queda cortado por los dos lados).
///
/// Lo que va **fuera** del teléfono (créditos, "Tu hoja") sigue usando el navegador de la app.
class PhoneNavigator extends StatefulWidget {
  const PhoneNavigator({super.key, required this.child});

  final Widget child;

  @override
  State<PhoneNavigator> createState() => _PhoneNavigatorState();
}

class _PhoneNavigatorState extends State<PhoneNavigator> {
  final _nav = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // El botón Atrás de Android llega al navegador de la app: se pasa a este, que cierra el aviso
    // abierto o, si no hay ninguno, deja que el teléfono haga lo suyo (su PopScope).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _nav.currentState?.maybePop();
      },
      child: Navigator(
        key: _nav,
        pages: [MaterialPage<void>(key: const ValueKey('phone'), child: widget.child)],
        onDidRemovePage: (_) {},
      ),
    );
  }
}

/// `showDialog` dentro del marco del teléfono (ver [PhoneNavigator]). Fuera del teléfono (tests de
/// una app suelta) cae en el navegador que haya.
Future<T?> showPhoneDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) =>
    showDialog<T>(context: context, useRootNavigator: false, barrierDismissible: barrierDismissible, builder: builder);
