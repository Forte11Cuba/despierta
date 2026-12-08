// Modelo de un capítulo, tal como lo describe content/schema/script.md y questions.md.
// Dart puro (sin Flutter) para que los tests del motor sean rápidos.

/// Género con el que el juego habla al jugador. Si aún no se eligió, se usa [n].
enum Gender { m, f, n }

/// Un texto simple o con las tres variantes `m`/`f`/`n` (variantes según el género del jugador).
class GText {
  const GText.plain(String this.plain) : variants = null;
  const GText.gendered(Map<Gender, String> this.variants) : plain = null;

  final String? plain;
  final Map<Gender, String>? variants;

  String resolve(Gender gender) => plain ?? variants![gender]!;

  @override
  String toString() => plain ?? variants.toString();
}

/// Texto de pantalla del YAML: cadena o mapa `m`/`f`/`n`. Null si falta.
GText? gtextOf(Object? raw) {
  if (raw == null) return null;
  if (raw is Map) return GText.gendered({for (final g in Gender.values) g: '${raw[g.name] ?? ''}'});
  return GText.plain('$raw');
}

/// `if: "<variable> <op> <entero>"`.
class Condition {
  const Condition(this.variable, this.op, this.value);

  final String variable;
  final String op;
  final int value;

  static final _re = RegExp(r'^\s*([A-Za-z_]\w*)\s*(==|!=|<=|>=|<|>)\s*(-?\d+)\s*$');

  static Condition? tryParse(String s) {
    final m = _re.firstMatch(s);
    if (m == null) return null;
    return Condition(m[1]!, m[2]!, int.parse(m[3]!));
  }

  bool eval(Map<String, int> vars) {
    final v = vars[variable] ?? 0;
    switch (op) {
      case '==':
        return v == value;
      case '!=':
        return v != value;
      case '<':
        return v < value;
      case '<=':
        return v <= value;
      case '>':
        return v > value;
      case '>=':
        return v >= value;
    }
    return false;
  }
}

enum AwaitKind { tap, notification, app, install, uninstall, alias, pay, retry, card, copyAddress, paste, send }

/// Nombre de cada acción en el guion (script.md §6).
const awaitNames = {AwaitKind.copyAddress: 'copy_address'};

extension AwaitKindName on AwaitKind {
  String get yamlName => awaitNames[this] ?? name;
}

class AwaitSpec {
  const AwaitSpec(this.kind, [this.value]);

  final AwaitKind kind;

  /// La app de `{app: …}` o `{install: …}`, o el alias de `{alias: …}`.
  final String? value;
}

class Choice {
  const Choice(this.text, this.goto);

  final GText text;
  final String goto;
}

class Line {
  Line({
    required this.id,
    this.speaker,
    this.text,
    this.choices,
    this.awaitSpec,
    this.set = const {},
    this.condition,
    this.goto,
    this.salary,
    this.effect,
    this.notify,
    this.from,
    this.sender,
    this.input,
    this.title,
    this.hint,
    this.hintScreens,
    this.options = const {},
    this.hasObjective = false,
    this.objective,
    this.thought = false,
    this.receive,
    this.confirm = false,
  });

  final String id;
  final String? speaker;
  final GText? text;
  final List<Choice>? choices;
  final AwaitSpec? awaitSpec;
  final Map<String, int> set;
  final Condition? condition;
  final String? goto;
  final String? salary;
  final String? effect;
  final String? notify;

  /// Conversación a la que va la línea (un vecino o un grupo), con o sin `notify` (script.md §2.2).
  final String? from;

  /// Quién escribe el mensaje dentro de un grupo (`sender`, con `from`).
  final String? sender;

  /// En `setup`, la nota pequeña debajo del campo. En las demás escenas, solo en líneas con
  /// `await`: la pista del globo de ayuda (script.md §6.1).
  final GText? hint;

  /// Con `await: pay`, una pista por pantalla de TuZona (`home`, `transfer`, `card`, `friends`,
  /// `form`). Si la hay, [hint] es null.
  final Map<String, GText>? hintScreens;

  /// La línea lleva `objective` (script.md §10). Con [objective] null, oculta el panel.
  final bool hasObjective;
  final GText? objective;

  /// Pensamiento del protagonista (`thought: true`, script.md §11): nube, no mensaje.
  final bool thought;

  /// Naranjita (script.md §2.5): `receive` crea un movimiento Pendiente de tantos sats;
  /// `confirm` confirma el último pendiente.
  final int? receive;
  final bool confirm;

  // Solo en escenas `setup`.
  final String? input;
  final String? title;
  final Map<Gender, String> options;

  /// La línea detiene la historia hasta que el jugador haga algo.
  bool get waits => text != null || choices != null || awaitSpec != null;
}

class OverlayCard {
  const OverlayCard(this.product, this.text);

  final String product;
  final GText text;
}

class Overlays {
  const Overlays(this.zone, this.cards);

  final String zone; // top | bottom
  final List<OverlayCard> cards;
}

/// Datos de la transferencia de TuZona (`transfer` en una escena `tuzona`, script.md §2.3).
/// Rellenan el formulario. Todos opcionales.
class TransferSpec {
  const TransferSpec({this.to, this.amount, this.note, this.card, this.cardError, this.friends});

  final String? to;
  final String? amount;
  final String? note;

  /// La única tarjeta que funciona en "A una tarjeta", solo cifras (16). No pasa Luhn.
  final String? card;

  /// Aviso cuando el número escrito no coincide con [card].
  final String? cardError;

  /// Nombres de "A un amigo". Sin lista, "A un amigo" abre directamente el formulario.
  final List<String>? friends;
}

class Scene {
  Scene({
    required this.id,
    required this.kind,
    this.app,
    this.image,
    this.minigame,
    this.quiz,
    this.next,
    this.onSkip,
    this.skippable = true,
    this.hud,
    this.effect,
    this.overlays,
    this.transfer,
    this.clock,
    this.battery,
    this.titleCard = false,
    this.detour = false,
    this.lines = const [],
  }) : lineIndex = {for (var i = 0; i < lines.length; i++) lines[i].id: i};

  final String id;
  final String kind; // phone | comic | minigame | setup | quiz
  final String? app;
  final String? image;
  final String? minigame;
  final String? quiz;
  final String? next;
  final String? onSkip;
  final bool skippable;
  final String? hud; // salary | salary_center
  final String? effect; // grayscale
  final Overlays? overlays;
  final TransferSpec? transfer;

  /// Hora ("H:MM") y batería (0–100) de la barra de estado desde esta escena (script.md §2.4).
  final String? clock;
  final int? battery;

  /// Pantalla de título: `comic` sin imagen, texto centrado y grande (script.md §8.3).
  final bool titleCard;

  /// Escena de desvío (script.md §2.1): se llega por `on_open` y al terminar vuelve a la línea
  /// que esperaba.
  final bool detour;
  final List<Line> lines;
  final Map<String, int> lineIndex;
}

class Product {
  const Product(this.id, this.label);

  final String id;
  final GText label;
}

class Moment {
  const Moment({
    required this.id,
    this.label,
    required this.rate,
    this.cup,
    required this.usd,
    required this.prices,
    required this.units,
  });

  final String id;
  final GText? label;
  final num rate;
  final int? cup;
  final num usd;
  final Map<String, int> prices;
  final Map<String, int> units;
}

class SalaryBlock {
  SalaryBlock({
    required this.title,
    required this.rateLabel,
    this.usdLabel,
    this.buysLabel,
    this.sourceNote,
    required this.cup,
    required this.products,
    required this.moments,
  }) : momentIndex = {for (final m in moments) m.id: m};

  final GText title;
  final GText rateLabel;

  /// Ampliado: "En dólares: ≈ 13,73 USD" (script.md §4).
  final GText? usdLabel;

  /// "Alcanza para: 55 huevos · 22 lb de arroz". Sin ella, la línea sale sin etiqueta.
  final GText? buysLabel;
  final GText? sourceNote;
  final int cup;
  final List<Product> products;
  final List<Moment> moments;
  final Map<String, Moment> momentIndex;

  /// Tu dinero en CUP en el momento (o el de partida si aún no hay momento).
  int cupAt(String? momentId) => momentIndex[momentId]?.cup ?? cup;
}

/// Una app que ofrece Apklisto (`phone.store`).
class StoreItem {
  const StoreItem(this.app, this.text, {this.publisher, this.version, this.copies = const []});

  final String app;
  final String text;
  final String? publisher;

  /// "Versión 1.0" en la ficha (script.md §2.1).
  final String? version;

  /// Copias que salen en la búsqueda junto a la app y nunca se instalan.
  final List<StoreCopy> copies;
}

extension PhoneSpecCopies on PhoneSpec {
  /// La copia con ese id, si la hay.
  StoreCopy? copy(String id) {
    for (final i in store) {
      for (final c in i.copies) {
        if (c.id == id) return c;
      }
    }
    return null;
  }
}

/// Una copia de una app en Apklisto (`phone.store[].copies`, script.md §2.1): se instala, se
/// abre (pantalla chillona del motor) y se desinstala.
class StoreCopy {
  const StoreCopy({
    required this.id,
    required this.name,
    required this.publisher,
    required this.text,
    required this.screenText,
    required this.screenButton,
    this.screenAddress = false,
    this.icon,
    this.version,
    this.onInstall = const {},
    this.onUninstall = const {},
    this.onOpen,
  });

  /// Id de la app en el teléfono (`await: {uninstall: …}`).
  final String id;
  final String name;
  final String publisher;
  final String text;
  final String screenText;
  final String screenButton;

  /// `screen.address: true`: la pantalla muestra la dirección del estafador (fija, del motor).
  final bool screenAddress;

  /// Archivo de `assets/icons/` sin extensión (por defecto, [id]).
  final String? icon;
  final String? version;
  final Map<String, int> onInstall;
  final Map<String, int> onUninstall;

  /// Escena de desvío (`detour: true`) que empieza al abrirla la primera vez.
  final String? onOpen;
}

/// Chat de ambiente (`phone.chats`).
class AmbientChat {
  const AmbientChat(this.name, this.preview, {this.sender});

  final String name;
  final String preview;

  /// Quién escribió el `preview`, si es un grupo.
  final String? sender;
}

/// Cómo está el teléfono al empezar el capítulo (`phone`, script.md §2.1).
class PhoneSpec {
  const PhoneSpec({this.installed = const [], this.store = const [], this.chats = const {}});

  final List<String> installed;
  final List<StoreItem> store;
  final Map<String, List<AmbientChat>> chats;
}

class Chapter {
  Chapter({
    required this.number,
    required this.id,
    required this.title,
    required this.initialState,
    this.phone = const PhoneSpec(),
    this.salary,
    required this.scenes,
    this.quizzes = const {},
    this.folder = '',
    this.inherit = const [],
    this.naranjitaVersion,
    this.minigames = const {},
  }) : sceneIndex = {for (final s in scenes) s.id: s};

  final int number;
  final String id;
  final String title;

  /// Carpeta del capítulo en `content/chapters/` y en `assets/images/` (`00-prologue`).
  final String folder;

  /// Variables que toman el valor final del capítulo anterior (script.md §13).
  final List<String> inherit;

  /// `naranjita.version` (script.md §2.5).
  final String? naranjitaVersion;

  /// Bloque `minigames` (script.md §12), ya leído: `BarterSpec` o `AuctionSpec`.
  final Map<String, Object> minigames;
  final Map<String, int> initialState;
  final PhoneSpec phone;
  final SalaryBlock? salary;
  final List<Scene> scenes;
  final Map<String, Scene> sceneIndex;
  final Map<String, QuizSet> quizzes;

  /// Primera escena que no es `setup`: donde vuelve la partida tras `lose`.
  Scene get restartScene => scenes.firstWhere((s) => s.kind != 'setup');

  /// Hora y batería al empezar y tras `lose`: las de la primera escena que las declare, o
  /// 6:40 y 23 % (script.md §2.4).
  String get initialClock => scenes.where((s) => s.clock != null).firstOrNull?.clock ?? '6:40';
  int get initialBattery => scenes.where((s) => s.battery != null).firstOrNull?.battery ?? 23;
}

// --- Preguntas (questions.yaml) ------------------------------------------------

class QuizOption {
  const QuizOption(this.id, this.text, {this.correct = false, this.dontKnow = false});

  final String id;
  final GText text;
  final bool correct;
  final bool dontKnow;
}

class Question {
  const Question(this.id, this.chapter, this.text, this.options);

  final String id;
  final int chapter;
  final GText text;
  final List<QuizOption> options;
}

class QuizSet {
  const QuizSet({
    required this.id,
    required this.title,
    this.subtitle,
    required this.start,
    required this.later,
    required this.done,
    this.showResults = false,
    required this.questions,
  });

  final String id;
  final GText title;
  final GText? subtitle;
  final GText start;
  final GText later;
  final GText done;
  final bool showResults;
  final List<Question> questions;
}
