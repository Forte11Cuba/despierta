// Estado del teléfono que se guarda con la partida: apps instaladas durante el capítulo y
// conversaciones de las mensajerías (content/schema/script.md §2.1 y §2.2).

import 'model.dart';

export 'model.dart' show ReceiptSpec, ForwardedSpec, ScreenshotSpec;

/// Apps con lista de chats.
const chatApps = {'teveotodus', 'susurro', 'messages'};

class ChatMessage {
  ChatMessage({
    required this.serial,
    required this.speaker,
    required this.speakerName,
    required this.text,
    this.sender,
    this.received = false,
    this.photo,
    this.surface,
    this.pending = false,
    this.mintLink,
    this.voucher,
    this.receipt,
    this.line,
    this.forwarded,
    this.link,
    this.screenshot,
    this.delivery,
  });

  /// Estado de entrega del capítulo 9 (`sent`: una sola palomita, sin leer).
  final String? delivery;

  /// La línea del guion de la que sale (`escena/línea`): el minijuego `hooks` parte sus trozos.
  final String? line;

  /// Capítulo 7 (script.md §7.4): reenviado, el enlace a Balsa y la captura de una app.
  final ForwardedSpec? forwarded;
  final String? link;
  final ScreenshotSpec? screenshot;

  /// Capítulo 6 (script.md §2.9.4): la foto del comprobante que manda la otra parte; [receiptAt],
  /// la hora que lleva ("H:MM", 24 h) y [receiptCup], el importe.
  final ReceiptSpec? receipt;
  String? receiptAt;
  int? receiptCup;

  final int serial;

  /// Sin datos (script.md §2.7): el mensaje del jugador espera con el reloj de "sin enviar" y sale
  /// solo al volver los datos.
  bool pending;

  /// Capítulo 5 (script.md §7.2): el enlace de una mint debajo del texto (id de `maranon.mints`) y
  /// el vale dibujado sobre la foto (id de `maranon.vouchers`).
  final String? mintLink;
  final String? voucher;

  /// Foto de un objeto del kit encima del texto (script.md §7.1) y su superficie, si la fuerza el
  /// guion.
  final String? photo;
  final String? surface;

  /// Línea gris de separación (tras empezar otra vez el trueque).
  bool get isSeparator => speaker == 'system' && !received && text.isEmpty;

  /// Id del personaje (`player`, `guide`, `system`…).
  final String speaker;
  final String speakerName;
  final String text;

  /// Quién lo escribe dentro de un grupo (`sender` del guion). Se muestra encima de la burbuja.
  final String? sender;

  /// Lo escribe alguien del chat aunque el `speaker` sea `system` (línea con `from`, script.md §7):
  /// se pinta como globo recibido, no como aviso gris.
  final bool received;

  /// Aviso del sistema: texto gris centrado, sin globo.
  bool get isSystem => speaker == 'system' && !received;

  Map<String, Object?> toJson() => {
    's': serial,
    'sp': speaker,
    'n': speakerName,
    't': text,
    'snd': ?sender,
    if (received) 'r': true,
    'ph': ?photo,
    'sf': ?surface,
    if (pending) 'pend': true,
    'ml': ?mintLink,
    'vc': ?voucher,
    'rc': ?receipt?.toJson(),
    'rca': ?receiptAt,
    'rcc': ?receiptCup,
    'ln': ?line,
    'fw': ?forwarded?.toJson(),
    'lk': ?link,
    'sh': ?screenshot?.toJson(),
    'dlv': ?delivery,
  };

  static ChatMessage fromJson(Map j) =>
      ChatMessage(
          serial: j['s'] as int,
          speaker: j['sp'] as String,
          speakerName: j['n'] as String,
          text: j['t'] as String,
          sender: j['snd'] as String?,
          received: (j['r'] as bool?) ?? false,
          photo: j['ph'] as String?,
          surface: j['sf'] as String?,
          pending: (j['pend'] as bool?) ?? false,
          mintLink: j['ml'] as String?,
          voucher: j['vc'] as String?,
          receipt: j['rc'] == null ? null : ReceiptSpec.fromJson(j['rc'] as Map),
          line: j['ln'] as String?,
          forwarded: j['fw'] == null ? null : ForwardedSpec.fromJson(j['fw'] as Map),
          link: j['lk'] as String?,
          screenshot: j['sh'] == null ? null : ScreenshotSpec.fromJson(j['sh'] as Map),
          delivery: j['dlv'] as String?,
        )
        ..receiptAt = j['rca'] as String?
        ..receiptCup = (j['rcc'] as num?)?.toInt();
}

/// Una conversación de una mensajería.
///
/// - Con un personaje: [contact] es su id (el nombre sale de characters.yaml).
/// - Con nombre fijo: [name] (un remitente `from` o un chat de ambiente de `phone.chats`).
class Conversation {
  Conversation({
    required this.app,
    required this.key,
    this.contact,
    this.name,
    this.preview,
    this.previewSender,
    this.alias = false,
    this.updated = 0,
    List<ChatMessage>? messages,
  }) : messages = messages ?? [];

  final String app;
  final String key;
  String? contact;
  final String? name;

  /// Último mensaje de un chat de ambiente (solo lectura).
  final String? preview;

  /// Quién escribió el `preview` (grupos).
  final String? previewSender;

  /// Contacto añadido por alias: se conserva tras `lose`.
  final bool alias;

  /// Para ordenar la lista: la más reciente arriba.
  int updated;
  final List<ChatMessage> messages;

  bool get ambient => preview != null;

  /// Chat de grupo: alguien firma sus mensajes (`sender`, script.md §2.1 y §7). Los chats con una
  /// persona (un personaje o un `from` como Yunior) y los canales no llevan `sender`.
  bool get isGroup => previewSender != null || messages.any((m) => m.sender != null);

  Conversation copy() => Conversation(
    app: app,
    key: key,
    contact: contact,
    name: name,
    preview: preview,
    previewSender: previewSender,
    alias: alias,
    updated: updated,
    messages: List.of(messages),
  );

  Map<String, Object?> toJson() => {
    'app': app,
    'key': key,
    'contact': contact,
    'name': name,
    'preview': preview,
    'previewSender': ?previewSender,
    'alias': alias,
    'updated': updated,
    'messages': [for (final m in messages) m.toJson()],
  };

  static Conversation fromJson(Map j) => Conversation(
    app: j['app'] as String,
    key: j['key'] as String,
    contact: j['contact'] as String?,
    name: j['name'] as String?,
    preview: j['preview'] as String?,
    previewSender: j['previewSender'] as String?,
    alias: (j['alias'] as bool?) ?? false,
    updated: j['updated'] as int,
    messages: [for (final m in (j['messages'] as List)) ChatMessage.fromJson(m as Map)],
  );
}

class PhoneState {
  PhoneState({
    List<String>? installedExtra,
    List<Conversation>? chats,
    this.serial = 1,
    List<String>? inherited,
    List<String>? removed,
    Map<String, String>? signs,
    Map<String, String>? icons,
    Map<String, String>? numbers,
    Map<String, String>? copies,
    Set<String>? blocked,
    Set<String>? hooked,
    this.pinSet = false,
    List<String>? files,
  }) : signs = signs ?? {},
       icons = icons ?? {},
       numbers = numbers ?? {},
       copies = copies ?? {},
       blocked = blocked ?? {},
       hooked = hooked ?? {},
       files = files ?? [],
       installedExtra = installedExtra ?? [],
       chats = chats ?? [],
       inherited = inherited ?? [],
       removed = removed ?? [];

  /// Apps instaladas durante el capítulo (además de `phone.installed`). Se conservan tras `lose`.
  final List<String> installedExtra;

  /// Apps que ya estaban al terminar el capítulo anterior, en su orden (script.md §13).
  final List<String> inherited;

  /// Apps desinstaladas durante el capítulo.
  final List<String> removed;
  final List<Conversation> chats;
  int serial;

  /// La seña de cada vecino (nombre → seña): `phone.contacts` de este capítulo y de los
  /// anteriores (script.md §2.1.1). Se hereda.
  final Map<String, String> signs;

  /// Avatares que son el icono de una app (`phone.contacts[].icon`): nombre → icono.
  final Map<String, String> icons;

  /// Capítulo 7 (script.md §2.16): el número de cada contacto y de quién copia el avatar. Se heredan.
  final Map<String, String> numbers;
  final Map<String, String> copies;

  /// Chats bloqueados (por nombre) y contactos marcados con el anzuelo (script.md §7.4 y §2.16).
  /// Se heredan.
  final Set<String> blocked;
  final Set<String> hooked;

  /// Hay bloqueo de pantalla con PIN (script.md §2.14). No se guarda ningún PIN. Se hereda.
  bool pinSet;

  /// Archivos recibidos por Bluetooth que siguen en el teléfono (script.md §2.12).
  final List<String> files;

  factory PhoneState.initial(PhoneSpec spec) => PhoneState(
    chats: ambientChats(spec),
    signs: Map.of(spec.contacts),
    icons: Map.of(spec.contactIcons),
    numbers: Map.of(spec.contactNumbers),
    copies: Map.of(spec.contactCopies),
  );

  /// El teléfono como lo dejó el capítulo anterior (script.md §13): sus apps y todas sus
  /// conversaciones; `phone.chats` del capítulo nuevo solo añade los chats que faltan.
  factory PhoneState.continued(PhoneState prev, List<String> prevInstalled, PhoneSpec spec) {
    final chats = [for (final c in prev.chats) c.copy()];
    var serial = prev.serial;
    for (final c in ambientChats(spec)) {
      if (!chats.any((o) => o.app == c.app && o.name == c.name)) chats.add(c);
    }
    return PhoneState(
      chats: chats,
      serial: serial,
      inherited: List.of(prevInstalled),
      signs: {...prev.signs, ...spec.contacts},
      icons: {...prev.icons, ...spec.contactIcons},
      numbers: {...prev.numbers, ...spec.contactNumbers},
      copies: {...prev.copies, ...spec.contactCopies},
      blocked: Set.of(prev.blocked),
      hooked: Set.of(prev.hooked),
      pinSet: prev.pinSet,
      files: List.of(prev.files),
    );
  }

  /// Chats de ambiente: el primero de la lista es el más reciente.
  static List<Conversation> ambientChats(PhoneSpec spec) => [
    for (final e in spec.chats.entries)
      for (var i = 0; i < e.value.length; i++)
        Conversation(
          app: e.key,
          key: 'n:${e.value[i].name}',
          name: e.value[i].name,
          preview: e.value[i].preview,
          previewSender: e.value[i].sender,
          updated: -i,
        ),
  ];

  /// Primero las heredadas, en su orden; después las de `phone.installed` que falten y las
  /// instaladas durante el capítulo. Sin las desinstaladas.
  List<String> installed(PhoneSpec spec) {
    final out = <String>[];
    for (final a in [...inherited, ...spec.installed, ...installedExtra]) {
      if (!out.contains(a) && !removed.contains(a)) out.add(a);
    }
    return out;
  }

  /// Tras `lose`: se vacían los mensajes. Se conservan los contactos añadidos por alias
  /// y los chats de ambiente vuelven a su `preview`.
  void resetChats(PhoneSpec spec) {
    final kept = [for (final c in chats.where((c) => c.alias)) c..messages.clear()];
    chats
      ..clear()
      ..addAll(ambientChats(spec))
      ..addAll(kept);
  }

  PhoneState copy() => PhoneState(
    installedExtra: List.of(installedExtra),
    chats: [for (final c in chats) c.copy()],
    serial: serial,
    inherited: List.of(inherited),
    removed: List.of(removed),
    signs: Map.of(signs),
    icons: Map.of(icons),
    numbers: Map.of(numbers),
    copies: Map.of(copies),
    blocked: Set.of(blocked),
    hooked: Set.of(hooked),
    pinSet: pinSet,
    files: List.of(files),
  );

  Map<String, Object?> toJson() => {
    'installed': installedExtra,
    'inherited': inherited,
    'removed': removed,
    'chats': [for (final c in chats) c.toJson()],
    'serial': serial,
    'signs': signs,
    if (icons.isNotEmpty) 'icons': icons,
    if (numbers.isNotEmpty) 'numbers': numbers,
    if (copies.isNotEmpty) 'copies': copies,
    if (blocked.isNotEmpty) 'blocked': blocked.toList()..sort(),
    if (hooked.isNotEmpty) 'hooked': hooked.toList()..sort(),
    if (pinSet) 'pin': true,
    if (files.isNotEmpty) 'files': files,
  };

  static PhoneState fromJson(Map j) => PhoneState(
    installedExtra: (j['installed'] as List).cast<String>(),
    chats: [for (final c in (j['chats'] as List)) Conversation.fromJson(c as Map)],
    serial: j['serial'] as int,
    inherited: (j['inherited'] as List? ?? const []).cast<String>(),
    removed: (j['removed'] as List? ?? const []).cast<String>(),
    signs: ((j['signs'] as Map?) ?? const {}).cast<String, String>(),
    icons: ((j['icons'] as Map?) ?? const {}).cast<String, String>(),
    numbers: ((j['numbers'] as Map?) ?? const {}).cast<String, String>(),
    copies: ((j['copies'] as Map?) ?? const {}).cast<String, String>(),
    blocked: {...((j['blocked'] as List?) ?? const []).cast<String>()},
    hooked: {...((j['hooked'] as List?) ?? const []).cast<String>()},
    pinSet: j['pin'] == true,
    files: ((j['files'] as List?) ?? const []).cast<String>(),
  );
}
