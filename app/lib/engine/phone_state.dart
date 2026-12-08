// Estado del teléfono que se guarda con la partida: apps instaladas durante el capítulo y
// conversaciones de las mensajerías (content/schema/script.md §2.1 y §2.2).

import 'model.dart';

/// Apps con lista de chats.
const chatApps = {'teveotodus', 'quehay', 'susurro', 'messages'};

class ChatMessage {
  ChatMessage({
    required this.serial,
    required this.speaker,
    required this.speakerName,
    required this.text,
    this.sender,
    this.received = false,
  });

  final int serial;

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
  };

  static ChatMessage fromJson(Map j) => ChatMessage(
    serial: j['s'] as int,
    speaker: j['sp'] as String,
    speakerName: j['n'] as String,
    text: j['t'] as String,
    sender: j['snd'] as String?,
    received: (j['r'] as bool?) ?? false,
  );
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
  PhoneState({List<String>? installedExtra, List<Conversation>? chats, this.serial = 1})
    : installedExtra = installedExtra ?? [],
      chats = chats ?? [];

  /// Apps instaladas durante el capítulo (además de `phone.installed`). Se conservan tras `lose`.
  final List<String> installedExtra;
  final List<Conversation> chats;
  int serial;

  factory PhoneState.initial(PhoneSpec spec) => PhoneState(chats: ambientChats(spec));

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

  List<String> installed(PhoneSpec spec) => [
    ...spec.installed,
    ...installedExtra.where((a) => !spec.installed.contains(a)),
  ];

  /// Tras `lose`: se vacían los mensajes. Se conservan los contactos añadidos por alias
  /// y los chats de ambiente vuelven a su `preview`.
  void resetChats(PhoneSpec spec) {
    final kept = [for (final c in chats.where((c) => c.alias)) c..messages.clear()];
    chats
      ..clear()
      ..addAll(ambientChats(spec))
      ..addAll(kept);
  }

  PhoneState copy() =>
      PhoneState(installedExtra: List.of(installedExtra), chats: [for (final c in chats) c.copy()], serial: serial);

  Map<String, Object?> toJson() => {
    'installed': installedExtra,
    'chats': [for (final c in chats) c.toJson()],
    'serial': serial,
  };

  static PhoneState fromJson(Map j) => PhoneState(
    installedExtra: (j['installed'] as List).cast<String>(),
    chats: [for (final c in (j['chats'] as List)) Conversation.fromJson(c as Map)],
    serial: j['serial'] as int,
  );
}
