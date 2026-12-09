// El trueque en el teléfono (`view: chat`, script.md §12.3.1, specs/01-melting-money.md §5): las
// mismas reglas que el de tarjetas (BarterGame), jugadas por los chats privados de los vecinos.
// Cada acción devuelve los mensajes que hay que poner en el privado; el motor los coloca en su
// conversación. El cambio se aplica al cerrar la mini viñeta de entrega. Dart puro.

import '../../engine/model.dart';
import 'barter_game.dart';

/// Un mensaje del trueque en un privado: del jugador o del vecino.
class BarterMsg {
  const BarterMsg({required this.player, this.text, this.caption, this.photo});

  final bool player;

  /// Texto del guion (respuestas del vecino, `ask_message`, botones del trato).
  final GText? text;

  /// Pie compuesto por el motor ("6 huevos", "paquete de café").
  final ({int qty, String item})? caption;

  /// Objeto del kit de la foto (lo que ofrece el jugador).
  final String? photo;
}

/// La entrega pendiente: el jugador da [give] × [giveQty] y recibe [get] × [getQty].
class BarterHandover {
  const BarterHandover(this.neighbor, this.give, this.giveQty, this.get, this.getQty);

  final String neighbor;
  final String give;
  final int giveQty;
  final String get;
  final int getQty;

  Map<String, Object?> toJson() => {'n': neighbor, 'g': give, 'gq': giveQty, 'r': get, 'rq': getQty};

  static BarterHandover fromJson(Map j) => BarterHandover(
    j['n'] as String,
    j['g'] as String,
    (j['gq'] as num).toInt(),
    j['r'] as String,
    (j['rq'] as num).toInt(),
  );
}

class BarterChat {
  BarterChat(this.spec) : game = BarterGame(spec);

  final BarterSpec spec;
  final BarterGame game;

  /// Vecinos que ya dijeron `done`.
  final Set<String> doneSaid = {};

  /// Trato con `offer` a la espera de Aceptar / Mejor no: (vecino, objeto, cantidad).
  ({String neighbor, String item, int qty})? confirming;

  /// Entrega a la vista (mini viñeta).
  BarterHandover? handover;

  /// Ya se abrió algún privado (el aro de las publicaciones se apaga).
  bool openedPrivate = false;

  /// Pista: entrada (por su `item`) y nivel que toca mostrar.
  String? hintItem;
  int hintLevel = 0;

  BarterNeighbor neighbor(String id) => spec.neighbors.firstWhere((n) => n.id == id);

  bool traded(String id) => game.traded.contains(id);

  /// Callejón sin salida (sin entrega pendiente).
  bool get deadEnd => handover == null && game.deadEnd;

  bool get won => game.won;

  // --- Pistas según la jaba ---

  BarterHint? get _hintEntry => spec.chatHints.where((h) => (game.bag[h.item] ?? 0) > 0).firstOrNull;

  /// La pista que toca ahora (null si ninguna entrada coincide con la jaba).
  GText? get hint {
    final h = _hintEntry;
    if (h == null) return null;
    if (h.item != hintItem) {
      hintItem = h.item;
      hintLevel = 0;
    }
    return h.levels[hintLevel.clamp(0, h.levels.length - 1)];
  }

  /// La pista se vio: la próxima vez, la siguiente (la última se repite).
  void hintSeen() {
    final h = _hintEntry;
    if (h == null) return;
    if (h.item != hintItem) {
      hintItem = h.item;
      hintLevel = 0;
    }
    if (hintLevel < h.levels.length - 1) hintLevel++;
  }

  // --- Acciones ---

  /// Al abrir el privado de un vecino que ya cambió, dice `done` la primera vez.
  List<BarterMsg> open(String id) {
    openedPrivate = true;
    final n = neighbor(id);
    if (traded(id) && n.done != null && doneSaid.add(id)) return [BarterMsg(player: false, text: n.done)];
    return const [];
  }

  /// **Preguntar**: el jugador envía `ask_message` y el vecino contesta `ask`.
  List<BarterMsg> ask(String id) {
    if (traded(id) || handover != null) return const [];
    game.ask(neighbor(id));
    return [
      BarterMsg(player: true, text: spec.labels['ask_message']),
      BarterMsg(player: false, text: neighbor(id).ask),
    ];
  }

  /// **Ofrecer…** → **Enviar**: la foto del objeto con su pie, y la respuesta del vecino.
  List<BarterMsg> offer(String id, String item, int qty) {
    final have = game.bag[item] ?? 0;
    if (traded(id) || handover != null || confirming != null || have <= 0) return const [];
    final it = spec.items[item];
    final q = it == null || !it.divisible ? 1 : qty.clamp(1, have);
    final n = neighbor(id);
    final out = <BarterMsg>[BarterMsg(player: true, photo: item, caption: (qty: q, item: item))];
    if (item != n.wants.item) {
      out.add(BarterMsg(player: false, text: n.refuse));
    } else if (q < n.wants.qty) {
      out.add(BarterMsg(player: false, text: n.tooFew ?? n.refuse));
    } else if (n.offer != null) {
      confirming = (neighbor: id, item: item, qty: n.wants.qty);
      out.add(BarterMsg(player: false, text: n.offer!.text));
    } else {
      if (q > n.wants.qty && n.tooMany != null) out.add(BarterMsg(player: false, text: n.tooMany));
      out.add(BarterMsg(player: false, text: n.accept));
      handover = BarterHandover(id, item, n.wants.qty, n.has.item, n.has.qty);
    }
    return out;
  }

  /// Respuesta rápida al trato con `offer`: aceptar o no.
  List<BarterMsg> confirm(bool accept) {
    final c = confirming;
    if (c == null) return const [];
    confirming = null;
    final n = neighbor(c.neighbor);
    final o = n.offer!;
    if (!accept) {
      return [
        BarterMsg(player: true, text: o.decline),
        if (o.declined != null) BarterMsg(player: false, text: o.declined),
      ];
    }
    handover = BarterHandover(c.neighbor, c.item, c.qty, n.has.item, n.has.qty);
    return [BarterMsg(player: true, text: o.accept), BarterMsg(player: false, text: n.accept)];
  }

  /// Fin de la entrega: el cambio se aplica (jaba, vecino hecho, contador).
  void handoverDone() {
    final h = handover;
    if (h == null) return;
    handover = null;
    game.offer(neighbor(h.neighbor), h.give, h.giveQty, confirmed: true);
  }

  /// **Empezar el trueque otra vez** tras el callejón sin salida.
  void restart() {
    game.reset();
    doneSaid.clear();
    confirming = null;
    handover = null;
    hintItem = null;
    hintLevel = 0;
  }

  // --- Guardado ---

  Map<String, Object?> toJson() => {
    'bag': game.bag,
    'traded': game.traded.toList(),
    'asked': game.asked.toList(),
    'trades': game.trades,
    'done': doneSaid.toList(),
    'opened': openedPrivate,
    if (hintItem != null) 'hint_item': hintItem,
    'hint_level': hintLevel,
    if (confirming != null) 'confirm': {'n': confirming!.neighbor, 'i': confirming!.item, 'q': confirming!.qty},
    if (handover != null) 'handover': handover!.toJson(),
  };

  static BarterChat fromJson(BarterSpec spec, Map j) {
    final b = BarterChat(spec);
    b.game.bag
      ..clear()
      ..addAll({for (final e in (j['bag'] as Map).entries) '${e.key}': (e.value as num).toInt()});
    b.game.traded.addAll((j['traded'] as List).cast<String>());
    b.game.asked.addAll((j['asked'] as List? ?? const []).cast<String>());
    b.game.trades = (j['trades'] as num?)?.toInt() ?? 0;
    b.doneSaid.addAll((j['done'] as List? ?? const []).cast<String>());
    b.openedPrivate = (j['opened'] as bool?) ?? false;
    b.hintItem = j['hint_item'] as String?;
    b.hintLevel = (j['hint_level'] as num?)?.toInt() ?? 0;
    final c = j['confirm'] as Map?;
    if (c != null) b.confirming = (neighbor: c['n'] as String, item: c['i'] as String, qty: (c['q'] as num).toInt());
    final h = j['handover'] as Map?;
    if (h != null) b.handover = BarterHandover.fromJson(h);
    return b;
  }
}
