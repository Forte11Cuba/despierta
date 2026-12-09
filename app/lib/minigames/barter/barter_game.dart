// El trueque (script.md §12.3, specs/01-melting-money.md §5): datos del guion y reglas.
// Dart puro: la interfaz está en barter_view.dart.

import '../../engine/model.dart';

class BarterItem {
  const BarterItem(this.id, this.label, {required this.divisible});

  final String id;
  final GText label;
  final bool divisible;
}

/// `has` y `wants` de un vecino.
class ItemQty {
  const ItemQty(this.item, this.qty);

  final String item;
  final int qty;
}

/// Trato que hay que confirmar antes de cerrarlo (`offer`).
class BarterOffer {
  const BarterOffer({
    required this.text,
    required this.thought,
    required this.accept,
    required this.decline,
    this.declined,
  });

  final GText text;
  final GText thought;
  final GText accept;
  final GText decline;
  final GText? declined;
}

class BarterNeighbor {
  const BarterNeighbor({
    required this.id,
    required this.name,
    required this.has,
    required this.wants,
    required this.ask,
    required this.refuse,
    required this.accept,
    this.tooFew,
    this.tooMany,
    this.offer,
    this.done,
  });

  final String id;
  final GText name;
  final ItemQty has;
  final ItemQty wants;
  final GText ask;
  final GText refuse;
  final GText accept;
  final GText? tooFew;
  final GText? tooMany;
  final BarterOffer? offer;

  /// `view: chat`: lo que dice si le vuelves a escribir después del cambio.
  final GText? done;
}

/// Pista del trueque en el teléfono (`view: chat`): vale mientras [item] está en la jaba.
class BarterHint {
  const BarterHint(this.item, this.levels);

  final String item;
  final List<GText> levels;
}

class BarterSpec {
  const BarterSpec({
    required this.labels,
    required this.items,
    required this.start,
    required this.goal,
    required this.neighbors,
    required this.deadEndText,
    required this.deadEndButton,
    required this.hints,
    this.intro,
    this.view = 'cards',
    this.app,
    this.group,
    this.handoverImage,
    this.chatHints = const [],
  });

  /// `cards` (tarjetas, escena `minigame`) o `chat` (en la mensajería, script.md §12.3.1).
  final String view;
  bool get chat => view == 'chat';

  /// `view: chat`: la mensajería, el grupo donde se anuncian y el fondo de la entrega.
  final String? app;
  final String? group;
  final String? handoverImage;

  /// `view: chat`: pistas según lo que hay en la jaba.
  final List<BarterHint> chatHints;

  BarterNeighbor? neighborNamed(String name) =>
      neighbors.where((n) => n.name.plain == name || n.name.toString() == name).firstOrNull;

  /// `counter`, `bag`, `wants`, `ask`, `offer`, `close`.
  final Map<String, GText> labels;
  final Map<String, BarterItem> items;
  final Map<String, int> start;
  final String goal;
  final List<BarterNeighbor> neighbors;
  final GText deadEndText;
  final GText deadEndButton;
  final List<GText> hints;
  final GText? intro;

  static BarterSpec parse(Map m) {
    ItemQty iq(Object? raw) {
      final r = raw as Map;
      return ItemQty('${r['item']}', (r['qty'] as num).toInt());
    }

    BarterOffer? offerOf(Map n) {
      final o = n['offer'] as Map?;
      if (o == null) return null;
      return BarterOffer(
        text: gtextOf(o['text'])!,
        thought: gtextOf(o['thought'])!,
        accept: gtextOf(o['accept'])!,
        decline: gtextOf(o['decline'])!,
        declined: gtextOf(o['declined']),
      );
    }

    final de = m['dead_end'] as Map;
    return BarterSpec(
      intro: gtextOf(m['intro']),
      labels: {for (final e in ((m['labels'] as Map?) ?? {}).entries) '${e.key}': gtextOf(e.value)!},
      items: {
        for (final i in (m['items'] as List).cast<Map>())
          '${i['id']}': BarterItem('${i['id']}', gtextOf(i['label'])!, divisible: (i['divisible'] as bool?) ?? false),
      },
      start: {for (final e in (m['start'] as Map).entries) '${e.key}': (e.value as num).toInt()},
      goal: '${m['goal']}',
      neighbors: [
        for (final n in (m['neighbors'] as List).cast<Map>())
          BarterNeighbor(
            id: '${n['id']}',
            name: gtextOf(n['name'])!,
            has: iq(n['has']),
            wants: iq(n['wants']),
            ask: gtextOf(n['ask'])!,
            refuse: gtextOf(n['refuse'])!,
            accept: gtextOf(n['accept'])!,
            tooFew: gtextOf(n['too_few']),
            tooMany: gtextOf(n['too_many']),
            offer: offerOf(n),
            done: gtextOf(n['done']),
          ),
      ],
      deadEndText: gtextOf(de['text'])!,
      deadEndButton: gtextOf(de['button'])!,
      hints: [
        for (final h in (m['hints'] as List))
          if (h is! Map || h.keys.every((k) => const {'m', 'f', 'n'}.contains('$k'))) gtextOf(h)!,
      ],
      view: '${m['view'] ?? 'cards'}',
      app: m['app']?.toString(),
      group: m['group']?.toString(),
      handoverImage: (m['handover'] as Map?)?['image']?.toString(),
      chatHints: [
        for (final h in (m['hints'] as List))
          if (h is Map && h.containsKey('item'))
            BarterHint('${h['item']}', [for (final t in (h['text'] as List)) gtextOf(t)!]),
      ],
    );
  }
}

/// Qué contesta un vecino a una oferta.
enum OfferResult { accepted, refused, tooFew, needsConfirm, done }

/// Partida del trueque. Sin tiempo ni derrota: solo jaba, vecinos y contador.
class BarterGame {
  BarterGame(this.spec) {
    reset();
  }

  final BarterSpec spec;

  /// Jaba: id → cantidad (sin ceros).
  final Map<String, int> bag = {};

  /// Vecinos que ya cambiaron (una sola vez cada uno).
  final Set<String> traded = {};

  /// Vecinos a los que ya se preguntó: su tarjeta muestra lo que quieren.
  final Set<String> asked = {};
  int trades = 0;

  void reset() {
    bag
      ..clear()
      ..addAll(spec.start);
    traded.clear();
    asked.clear();
    trades = 0;
  }

  bool get won => (bag[spec.goal] ?? 0) > 0;

  /// Callejón sin salida (script.md §12.3): sin el `goal` y ningún vecino que queda quiere nada
  /// de lo que hay en la jaba.
  bool get deadEnd => !won && !spec.neighbors.any((n) => !traded.contains(n.id) && (bag[n.wants.item] ?? 0) > 0);

  void ask(BarterNeighbor n) => asked.add(n.id);

  /// Ofrece [qty] de [item] a [n]. Con `offer`, devuelve [OfferResult.needsConfirm] y no cambia
  /// nada: hay que llamar a [confirm].
  OfferResult offer(BarterNeighbor n, String item, int qty, {bool confirmed = false}) {
    if (traded.contains(n.id)) return OfferResult.done;
    final have = bag[item] ?? 0;
    if (have <= 0 || qty <= 0 || qty > have) return OfferResult.refused;
    if (item != n.wants.item) return OfferResult.refused;
    if (qty < n.wants.qty) return OfferResult.tooFew;
    if (n.offer != null && !confirmed) return OfferResult.needsConfirm;
    _take(item, n.wants.qty);
    bag[n.has.item] = (bag[n.has.item] ?? 0) + n.has.qty;
    traded.add(n.id);
    trades++;
    return OfferResult.accepted;
  }

  void _take(String item, int qty) {
    final left = (bag[item] ?? 0) - qty;
    if (left <= 0) {
      bag.remove(item);
    } else {
      bag[item] = left;
    }
  }
}

/// El `goal` se puede alcanzar desde `start` (búsqueda simple, cada vecino una vez). La usan los
/// tests y la misma regla está en lint-content.
bool barterGoalReachable(BarterSpec spec) {
  bool search(Map<String, int> bag, Set<String> used) {
    if ((bag[spec.goal] ?? 0) > 0) return true;
    for (final n in spec.neighbors) {
      if (used.contains(n.id) || (bag[n.wants.item] ?? 0) < n.wants.qty) continue;
      final next = Map.of(bag)..[n.wants.item] = bag[n.wants.item]! - n.wants.qty;
      next[n.has.item] = (next[n.has.item] ?? 0) + n.has.qty;
      if (search(next, {...used, n.id})) return true;
    }
    return false;
  }

  return search(Map.of(spec.start), {});
}
