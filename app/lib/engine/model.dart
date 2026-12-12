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

/// `if: "<variable> <op> <entero | enum>"`.
class Condition {
  const Condition(this.variable, this.op, this.value, {this.strValue});

  final String variable;
  final String op;
  final int? value;
  final String? strValue;

  static final _re = RegExp(r'^\s*([A-Za-z_]\w*)\s*(==|!=|<=|>=|<|>)\s*(-?\d+)\s*$');
  static final _reEnum = RegExp(r'^\s*([A-Za-z_]\w*)\s*(==|!=)\s*([a-z][a-z0-9_]*)\s*$');

  static Condition? tryParse(String s) {
    final m = _re.firstMatch(s);
    if (m != null) return Condition(m[1]!, m[2]!, int.parse(m[3]!));
    final e = _reEnum.firstMatch(s);
    if (e != null) return Condition(e[1]!, e[2]!, null, strValue: e[3]!);
    return null;
  }

  bool eval(Map<String, int> vars, [Map<String, String> strVars = const {}]) {
    if (strValue != null) {
      final v = strVars[variable];
      return op == '==' ? v == strValue : v != strValue;
    }
    final v = vars[variable] ?? 0;
    final target = value!;
    switch (op) {
      case '==':
        return v == target;
      case '!=':
        return v != target;
      case '<':
        return v < target;
      case '<=':
        return v <= target;
      case '>':
        return v > target;
      case '>=':
        return v >= target;
    }
    return false;
  }
}

enum AwaitKind {
  tap,
  notification,
  app,
  install,
  uninstall,
  update,
  barter,
  alias,
  pay,
  retry,
  card,
  copyAddress,
  paste,
  send,
  txDetails,
  viewBlock,
  findTx,
  createWallet,
  wipeWallet,
  restoreWallet,
  // Naranjita 1.3: Lightning (script.md §6).
  openChannel,
  createInvoice,
  scan,
  payInvoice,
  lnDetails,
  // Capítulo 5: sin datos y Marañón (script.md §6).
  tryPay,
  pasteInvoice,
  addMint,
  mintTokens,
  meltQuote,
  melt,
  // Capítulo 6: Mostrón y TuZona que funciona (script.md §6).
  openOrder,
  takeOrder,
  submitInvoice,
  fiatSent,
  rate,
  createOrder,
  lock,
  release,
  releaseAttempt,
  tuzonaMovements,
  // Capítulo 6, E6b: Naranjita 1.4 y la dirección Lightning (specs/06-the-plaza.md §7.12).
  createLnAddress,
  copyLnAddress,
  // Capítulo 6: "Elige tu nodo" de Mostrón (script.md §2.9.1).
  chooseNode,
  // Capítulo 5: las fichas tienen que estar en Marañón antes de que se vayan los datos (script.md §6).
  haveTokens,
  // Capítulo 6: hueco en Naranjita para un cobro que llega sin que el jugador haga nada (script.md §6).
  haveRoom,
  // Capítulo 7 (script.md §6, "Capítulo 7"): bloquear un chat, llamar y colgar, aceptar un archivo
  // por Bluetooth, el bloqueo de pantalla y Balsa.
  block,
  call,
  hangUp,
  bluetooth,
  settings,
  browser,
  browserBar,
  // Capítulo 8 (specs/08-the-fortress.md §15): bloqueo con PIN, Buscar en Balsa, la cajita y
  // envíos on-chain.
  unlockPin,
  browserSearch,
  hwCable,
  hwPassphraseOn,
  hwAdd,
  hwPin,
  hwReceiveCheck,
  hwUnlock,
  hwReset,
  hwUnplug,
  sendOnchain,
  accelerate,
  sign,
  swap,
  // Capítulo 9 ("Faro", specs/09-the-lighthouse.md).
  hwPassphrase,
  hwTemporal,
  hwRemove,
}

/// Nombre de cada acción en el guion (script.md §6).
const awaitNames = {
  AwaitKind.copyAddress: 'copy_address',
  AwaitKind.txDetails: 'tx_details',
  AwaitKind.viewBlock: 'view_block',
  AwaitKind.findTx: 'find_tx',
  AwaitKind.createWallet: 'create_wallet',
  AwaitKind.wipeWallet: 'wipe_wallet',
  AwaitKind.restoreWallet: 'restore_wallet',
  AwaitKind.openChannel: 'open_channel',
  AwaitKind.createInvoice: 'create_invoice',
  AwaitKind.payInvoice: 'pay_invoice',
  AwaitKind.lnDetails: 'ln_details',
  AwaitKind.tryPay: 'try_pay',
  AwaitKind.pasteInvoice: 'paste_invoice',
  AwaitKind.addMint: 'add_mint',
  AwaitKind.mintTokens: 'mint_tokens',
  AwaitKind.meltQuote: 'melt_quote',
  AwaitKind.openOrder: 'open_order',
  AwaitKind.takeOrder: 'take_order',
  AwaitKind.submitInvoice: 'submit_invoice',
  AwaitKind.fiatSent: 'fiat_sent',
  AwaitKind.createOrder: 'create_order',
  AwaitKind.releaseAttempt: 'release_attempt',
  AwaitKind.tuzonaMovements: 'tuzona_movements',
  AwaitKind.createLnAddress: 'create_ln_address',
  AwaitKind.copyLnAddress: 'copy_ln_address',
  AwaitKind.chooseNode: 'choose_node',
  AwaitKind.haveTokens: 'have_tokens',
  AwaitKind.haveRoom: 'have_room',
  AwaitKind.hangUp: 'hang_up',
  AwaitKind.browserBar: 'browser_bar',
  AwaitKind.unlockPin: 'unlock_pin',
  AwaitKind.browserSearch: 'browser_search',
  AwaitKind.hwCable: 'hw_cable',
  AwaitKind.hwPassphraseOn: 'hw_passphrase_on',
  AwaitKind.hwAdd: 'hw_add',
  AwaitKind.hwPin: 'hw_pin',
  AwaitKind.hwReceiveCheck: 'hw_receive_check',
  AwaitKind.hwUnlock: 'hw_unlock',
  AwaitKind.hwReset: 'hw_reset',
  AwaitKind.hwUnplug: 'hw_unplug',
  AwaitKind.sendOnchain: 'send_onchain',
  AwaitKind.swap: 'swap',
  AwaitKind.hwPassphrase: 'hw_passphrase',
  AwaitKind.hwTemporal: 'hw_temporal',
  AwaitKind.hwRemove: 'hw_remove',
};

/// `await: {send_onchain: {to, amount, source, fee, fee_wrong_set?}}` (capítulo 8).
class SendOnchainAwait {
  const SendOnchainAwait({
    required this.to,
    required this.amount,
    required this.source,
    required this.fee,
    this.feeWrongSet = const {},
  });

  final String to;
  final int amount;
  final String source;
  final String fee;
  final Map<String, int> feeWrongSet;
}

/// `await: {accelerate: {fee, high_think?}}` (capítulo 8).
class AccelerateAwait {
  const AccelerateAwait({required this.fee, this.highThink});

  final String fee;
  final GText? highThink;
}

/// `await: {sign: {device}}` (capítulo 8).
class SignAwait {
  const SignAwait({required this.device});

  final String device;
}

/// `await: {hw_passphrase: {role: real | decoy, ...}}` (capítulo 9).
class SwapAwait {
  const SwapAwait({this.direction = 'ln_to_onchain', required this.amount});

  final String direction; // 'ln_to_onchain' | 'onchain_to_ln'
  final int amount;
}

class HwPassphraseAwait {
  const HwPassphraseAwait({
    required this.role,
    this.mismatchSet = const {},
    this.sameAsRealError,
    this.inSeedError,
    this.shortError,
    this.readyNaranjita,
  });

  final String role; // 'real' | 'decoy'
  final Map<String, int> mismatchSet;
  final String? sameAsRealError;
  final String? inSeedError;
  final String? shortError;
  final String? readyNaranjita;
}

/// `await: {hw_temporal: {minimal, skip_passphrase?, mismatch_set?}}` (capítulo 9).
class HwTemporalAwait {
  const HwTemporalAwait({this.minimal = true, this.skipPassphrase = false, this.mismatchSet = const {}});

  final bool minimal;
  final bool skipPassphrase;
  final Map<String, int> mismatchSet;
}

/// `await: {hw_add: {id, name}}` (capítulo 9).
class HwAddAwait {
  const HwAddAwait({required this.id, required this.name});

  final String id;
  final String name;
}

/// Botón de la tarjeta final (`kind: end_card`, capítulo 9).
class EndCardButton {
  const EndCardButton({required this.id, required this.label});

  final String id;
  final String label;
}

/// `await: {have_room: <sats | {lock: <orden>}>}`: la historia sigue cuando caben esos sats en
/// Naranjita ("Puedes recibir"). Uno de los dos campos.
class HaveRoomAwait {
  const HaveRoomAwait({this.sats, this.lock});

  final int? sats;
  final String? lock;
}

/// `await: {have_tokens: {mint, amount}}`: la historia sigue cuando hay al menos [amount] sats en
/// fichas de [mint] (el jugador pudo pasarlas a Naranjita en juego libre).
class HaveTokensAwait {
  const HaveTokensAwait({required this.mint, required this.amount});

  final String mint;
  final int amount;
}

/// `await: {create_ln_address: {thoughts: {name, nickname}}}` (o `await: create_ln_address`): el
/// pensamiento que sale tras elegir su nombre o el apodo.
class CreateLnAddressAwait {
  const CreateLnAddressAwait({this.thoughtName, this.thoughtNickname});

  final GText? thoughtName;
  final GText? thoughtNickname;
}

/// `naranjita.ln_address` (Naranjita 1.4, specs/06-the-plaza.md §7.12): el dominio fijo y los
/// apodos (fruta y dos cifras) que propone Naranjita.
class LnAddressSpec {
  const LnAddressSpec({required this.domain, this.nicknames = const [], this.fallback});

  final String domain;
  final List<String> nicknames;

  /// `fallback.ln_address` (opcional): la dirección del capítulo jugado suelto. Sin ella, el primer
  /// apodo de la lista.
  final String? fallback;

  /// La dirección del capítulo suelto (capítulos 7 y siguientes, sin dirección heredada).
  String? get fallbackAddress =>
      fallback ?? (nicknames.isEmpty || domain.isEmpty ? null : '${nicknames.first}@$domain');
}

/// Acciones del jugador que se hacen dentro de Mostrón (script.md §6).
const mostronAwaits = {
  AwaitKind.chooseNode,
  AwaitKind.openOrder,
  AwaitKind.takeOrder,
  AwaitKind.submitInvoice,
  AwaitKind.fiatSent,
  AwaitKind.rate,
  AwaitKind.createOrder,
  AwaitKind.release,
  AwaitKind.releaseAttempt,
};

/// `await: {open_channel: …}` (script.md §6): importe sugerido, las tres comisiones de la cadena,
/// la que abre el canal y los pensamientos de las otras.
class OpenChannelAwait {
  const OpenChannelAwait({
    required this.amount,
    required this.fees,
    required this.expect,
    this.otherAmount,
    this.thoughts = const {},
  });

  final int amount;

  /// `low`, `normal`, `high` → sats.
  final Map<String, int> fees;
  final String expect;
  final GText? otherAmount;
  final Map<String, GText> thoughts;
}

/// `await: {create_invoice: …}` (script.md §6).
class CreateInvoiceAwait {
  const CreateInvoiceAwait({required this.amount, required this.note, this.otherAmount});

  final int amount;
  final String note;
  final GText? otherAmount;
}

/// `await: {mint_tokens: …}` (script.md §6): cargar fichas pagando la factura de la mint.
class MintTokensAwait {
  const MintTokensAwait({
    required this.mint,
    required this.amount,
    required this.note,
    this.fee = 0,
    this.tokens = const [],
    this.otherAmount,
  });

  final String mint;
  final int amount;
  final String note;
  final int fee;
  final List<int> tokens;
  final GText? otherAmount;
}

/// `await: {melt_quote: …}` y `{melt: …}` (script.md §6): pasar fichas a una wallet.
class MeltAwait {
  const MeltAwait({required this.amount, required this.fee, this.tokens = const []});

  final int amount;
  final int fee;
  final List<int> tokens;
}

/// Una mint de `maranon.mints` (script.md §2.8).
class MintSpec {
  const MintSpec(this.id, this.name, this.url, this.units);

  final String id;
  final String name;
  final String url;
  final List<String> units;
}

/// Un vale de `maranon.vouchers`.
class VoucherSpec {
  const VoucherSpec(this.id, this.amount, this.mint, {this.spentByOther = false, this.tokens = const []});

  final String id;
  final int amount;
  final String mint;
  final bool spentByOther;
  final List<int> tokens;
}

/// Bloque `maranon` (script.md §2.8).
class MaranonSpec {
  const MaranonSpec({
    required this.version,
    this.mints = const [],
    this.vouchers = const [],
    this.fallbackMint,
    this.fallbackTokens = const [],
  });

  final String version;

  /// `fallback` (script.md §2.9.6): capítulo jugado suelto, Marañón con esa mint y esas fichas.
  final String? fallbackMint;
  final List<int> fallbackTokens;
  final List<MintSpec> mints;
  final List<VoucherSpec> vouchers;

  MintSpec? mint(String id) => mints.where((m) => m.id == id).firstOrNull;
  VoucherSpec? voucher(String id) => vouchers.where((v) => v.id == id).firstOrNull;
}

/// `voucher` de una línea (script.md §7.2 y §8.4): el vale y, en una viñeta, dónde se dibuja.
class VoucherLine {
  const VoucherLine(this.id, {this.screen, this.corners});

  final String id;
  final List<double>? screen;

  /// `screen_corners`: las 4 esquinas de la pantalla o el papel del dibujo, en perspectiva (8
  /// fracciones de la imagen). Si está, manda sobre [screen].
  final List<double>? corners;
}

/// Línea `invoice` (script.md §2.5): la factura de otra persona.
class InvoiceLine {
  const InvoiceLine({
    required this.amount,
    required this.note,
    required this.from,
    this.fee = 0,
    this.screen,
    this.corners,
  });

  final int amount;
  final String note;
  final String from;
  final int fee;

  /// Dónde está la pantalla del teléfono en la viñeta: `[x, y, ancho, alto]`, fracciones.
  final List<double>? screen;

  /// `screen_corners`, como en [VoucherLine.corners].
  final List<double>? corners;
}

/// `new_phone` (script.md §2.6): el teléfono de la historia cambia.
class NewPhone {
  const NewPhone(this.installed, {this.look});

  final List<String> installed;

  /// `old`: el teléfono viejo (otro fondo, más gris).
  final String? look;
}

extension AwaitKindName on AwaitKind {
  String get yamlName => awaitNames[this] ?? name;
}

class AwaitSpec {
  const AwaitSpec(this.kind, [this.value, this.data]);

  final AwaitKind kind;

  /// Datos de `open_channel` ([OpenChannelAwait]) y `create_invoice` ([CreateInvoiceAwait]).
  final Object? data;

  /// La app de `{app: …}`, `{install: …}` o `{update: …}`, o el alias de `{alias: …}`.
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
    this.setStr = const {},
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
    this.hintSign,
    this.options = const {},
    this.hasObjective = false,
    this.objective,
    this.thought = false,
    this.receive,
    this.confirm = false,
    this.block,
    this.photo,
    this.surface,
    this.quote,
    this.newPhone,
    this.seedWord,
    this.receiveLn,
    this.network,
    this.mintLink,
    this.voucher,
    this.mintDown,
    this.receiveLnFail,
    this.invoice,
    this.receiveLnAddress,
    this.receiveLnAddressLock,
    this.aside,
    this.trade,
    this.counterpartMarks,
    this.receipt,
    this.tuzonaIncome,
    this.tuzonaOutgoing,
    this.forwarded,
    this.link,
    this.joined,
    this.callWith,
    this.screenshot,
    this.bluetooth,
    this.mempool,
    this.cajitaServer,
    this.hud,
    this.checklistDone,
    this.paper,
    this.silent = false,
    this.delivery,
  });

  /// Capítulo 9 (specs/09-the-lighthouse.md): apagar HUD (`hud: none`), tachar lista de Mis notas
  /// (`checklist_done`), papelito de señuelo (`paper: decoy`), silencio de Faro (`silent`) y estado
  /// de entrega (`delivery: sent`).
  final String? hud;
  final String? checklistDone;
  final String? paper;
  final bool silent;
  final String? delivery;

  /// Capítulo 8 (specs/08-the-fortress.md §15): estado de la cola (`calm` | `full`) y del servidor
  /// de la cajita (`up` | `down`).
  final String? mempool;
  final String? cajitaServer;

  /// Capítulo 7 (script.md §7.4): el mensaje reenviado y quien lo escribió primero (`forwarded`),
  /// el enlace a una página de Balsa (`link`), la línea gris "se unió" de un grupo (`joined`), el
  /// subtítulo de una llamada (`call.with`), la captura de una app (`screenshot`) y el aviso de
  /// Bluetooth (`bluetooth`, §2.12).
  final ForwardedSpec? forwarded;
  final String? link;
  final JoinedSpec? joined;
  final String? callWith;
  final ScreenshotSpec? screenshot;
  final BluetoothSpec? bluetooth;

  /// Capítulo 6: la seña de quien está al lado (`aside`, script.md §7.3), la operación de Mostrón
  /// de la línea (`trade`), lo que hace la otra parte (`counterpart_marks`, §2.9.3), la foto de un
  /// comprobante (`receipt`, §2.9.4) y los movimientos de TuZona hechos fuera de cámara (§2.3.1).
  final String? aside;
  final String? trade;
  final String? counterpartMarks;
  final ReceiptSpec? receipt;
  final TzLineMove? tuzonaIncome;
  final TzLineMove? tuzonaOutgoing;

  final String id;
  final String? speaker;
  final GText? text;
  final List<Choice>? choices;
  final AwaitSpec? awaitSpec;
  final Map<String, int> set;
  final Map<String, String> setStr;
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

  /// `hint_sign` de la línea (script.md §6.1): otra seña para su pista, o `none` (sin seña).
  final String? hintSign;

  /// La línea lleva `objective` (script.md §10). Con [objective] null, oculta el panel.
  final bool hasObjective;
  final GText? objective;

  /// Pensamiento del protagonista (`thought: true`, script.md §11): nube, no mensaje.
  final bool thought;

  /// Naranjita (script.md §2.5): `receive` crea un movimiento Pendiente de tantos sats;
  /// `confirm` confirma el último pendiente.
  final int? receive;
  final bool confirm;

  /// Naranjita 1.1 (script.md §2.5): `block: N` añade N bloques encima de la cadena.
  final int? block;

  /// Foto de un objeto del kit encima del texto (script.md §7.1) y la superficie (`hule`, `mesa`,
  /// `losa`) sobre la que la compone el motor.
  final String? photo;
  final String? surface;

  /// `new_phone` (script.md §2.6).
  final NewPhone? newPhone;

  /// `seed_word: N` (script.md §2.5): el globo del jugador muestra esa palabra de su semilla.
  final int? seedWord;

  /// Naranjita 1.3 (script.md §2.5): se cobra la última factura del jugador (`receive_ln`), o no
  /// cabe (`receive_ln_fail`); y la factura de otra persona (`invoice`).
  final int? receiveLn;
  final int? receiveLnFail;
  final InvoiceLine? invoice;

  /// Naranjita 1.4: `receive_ln_address: <sats>` o `{lock: <orden>}` (lo bloqueado en esa orden,
  /// como `{lock:<orden>}`): un cobro a la dirección Lightning del jugador, sin factura previa.
  final int? receiveLnAddress;
  final String? receiveLnAddressLock;

  /// Capítulo 5: `network` (`offline` | `online`, script.md §2.7), el enlace de una mint en un
  /// mensaje (`mint_link`, §7.2), un vale en una foto o una viñeta (`voucher`, §7.2 y §8.4) y una
  /// mint que deja de responder (`mint_down`, §2.8).
  final String? network;
  final String? mintLink;
  final VoucherLine? voucher;
  final String? mintDown;

  // Solo en escenas `setup`.
  final String? input;
  final String? title;
  final Map<Gender, String> options;

  /// La línea detiene la historia hasta que el jugador haga algo.
  /// Id de una cita de `content/canon/quotes.yaml` (script.md §8.5): su tarjeta, que espera un toque.
  final String? quote;

  bool get waits => text != null || choices != null || awaitSpec != null || seedWord != null || quote != null;
}

/// `forwarded: {from, avatar}` (script.md §7.4).
class ForwardedSpec {
  const ForwardedSpec(this.from, this.avatar);

  /// Quien lo escribió primero (texto simple).
  final String from;

  /// Un icono de `assets/icons/` o el `name` de un contacto.
  final String? avatar;

  Map<String, Object?> toJson() => {'from': from, 'avatar': ?avatar};
  static ForwardedSpec fromJson(Map j) => ForwardedSpec('${j['from']}', j['avatar'] as String?);
}

/// `joined: {group, number, via}` (script.md §7.4).
class JoinedSpec {
  const JoinedSpec(this.group, this.number);

  final String group;
  final String number;
}

/// `screenshot: {app, sats}` (script.md §7.4).
class ScreenshotSpec {
  const ScreenshotSpec(this.app, this.sats);

  final String app;
  final int sats;

  Map<String, Object?> toJson() => {'app': app, 'sats': sats};
  static ScreenshotSpec fromJson(Map j) => ScreenshotSpec('${j['app']}', (j['sats'] as num).toInt());
}

/// `bluetooth: {from, file: {name, size}, refuse}` (script.md §2.12).
class BluetoothSpec {
  const BluetoothSpec({required this.from, required this.fileName, required this.fileSize, this.refuse = const []});

  final String from;
  final String fileName;
  final String fileSize;

  /// Lo que sale al tocar Rechazar: líneas `aside` o pensamientos (seña vacía).
  final List<AsideLine> refuse;
}

/// Una página de Balsa (`phone.web.pages`, script.md §2.10).
class WebPage {
  const WebPage({
    required this.url,
    required this.title,
    required this.blocks,
    this.theme,
    this.accent,
    this.dark,
  });

  final String url;
  final String title;
  final List<WebBlock> blocks;
  final String? theme;
  final String? accent;
  final bool? dark;

  /// Tiene casillas (`fields`).
  WebBlock? get fields => blocks.where((b) => b.kind == WebBlockKind.fields).firstOrNull;

  /// El sello de la página, si lo tiene.
  WebBlock? get seal => blocks.where((b) => b.kind == WebBlockKind.seal).firstOrNull;
}

/// Una web del catálogo común (`content/web/sites.yaml`, script.md §2.10.1).
class WebSite {
  const WebSite({required this.chapter, required this.page, this.app, this.copy});

  /// Capítulo desde el que existe (0 = Prólogo).
  final int chapter;
  final WebPage page;

  /// La app o la copia cuya ficha de Apklisto enlaza aquí (**Sitio web**).
  final String? app;
  final String? copy;
}

/// El catálogo común de webs de Balsa (script.md §2.10.1): las webs estables de cada app y las
/// versiones publicadas por capítulo (bloque `version`).
class WebCatalog {
  const WebCatalog({this.sites = const [], this.published = const {}});

  static const empty = WebCatalog();

  final List<WebSite> sites;

  /// `published`: id de app o copia → capítulo → versión.
  final Map<String, Map<int, String>> published;

  /// La versión publicada de [id] en el capítulo [chapter]: la del mayor capítulo que no pase de
  /// él. Nunca la instalada. Null si no hay ninguna.
  String? publishedVersion(String id, int chapter) {
    final byChapter = published[id];
    if (byChapter == null) return null;
    int? best;
    for (final c in byChapter.keys) {
      if (c <= chapter && (best == null || c > best)) best = c;
    }
    return best == null ? null : byChapter[best];
  }

  /// La versión publicada antes de [publishedVersion] (la de su entrada anterior en `published`).
  String? previousVersion(String id, int chapter) {
    final byChapter = published[id];
    final now = publishedVersion(id, chapter);
    if (byChapter == null || now == null) return null;
    final at = byChapter.entries.where((e) => e.key <= chapter && e.value == now).map((e) => e.key);
    final from = at.isEmpty ? chapter : at.reduce((a, b) => a < b ? a : b);
    return publishedVersion(id, from - 1);
  }
}

enum WebBlockKind {
  icon,
  heading,
  text,
  fields,
  button,
  link,
  seal,
  version,
  // Capítulo 8 (specs/08-the-fortress.md §9.6, §9.7 y §15.8b).
  product,
  boards,
  limits,
  mempool,
  recentBlocks,
  yourTx,
}

/// Búsqueda declarada de Balsa (`phone.web.searches`, capítulo 8).
class WebSearch {
  const WebSearch({required this.id, required this.query, required this.results, this.summary});

  final String id;
  final String query;
  final List<String> results;
  final GText? summary;
}

/// Producto de tienda en Balsa (`product`, capítulo 8).
class WebProduct {
  const WebProduct({
    required this.name,
    required this.tagline,
    required this.priceUsd,
    required this.device,
    this.shipsToCuba = false,
  });

  final GText name;
  final GText tagline;
  final int priceUsd;
  final String device; // small | touch | metal
  final bool shipsToCuba;
}

/// Placa compatible en la web del programa libre (`boards[]`, capítulo 8).
class WebBoard {
  const WebBoard({required this.device, required this.label, required this.priceUsd});

  final String device; // small | large | camera
  final GText label;
  final int priceUsd;
}

/// Un bloque de una página: una sola clave (script.md §2.10).
class WebBlock {
  const WebBlock(
    this.kind, {
    this.value = '',
    this.text,
    this.count = 0,
    this.think = const [],
    this.to,
    this.product,
    this.boards = const [],
  });

  final WebBlockKind kind;

  /// `icon` (id), `seal.value` (8 letras de A a P) y `version` (la versión publicada ya resuelta
  /// para el capítulo, script.md §2.10.1: "1.2").
  final String value;

  /// `heading`, `text`, `button`, `link.text`, `seal.label`, `limits`.
  final GText? text;

  /// `fields.count` y `fields.think`.
  final int count;
  final List<GText> think;

  /// `link.to`: otra url declarada. En `version`, el id de la app o la copia.
  final String? to;

  /// `product` (capítulo 8).
  final WebProduct? product;

  /// `boards` (capítulo 8).
  final List<WebBoard> boards;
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
  const TransferSpec({
    this.to,
    this.amount,
    this.note,
    this.card,
    this.cardError,
    this.amountError,
    this.friends,
    this.order,
    this.bank,
    this.op,
    this.mobile,
    this.all = false,
  });

  /// Capítulo 9: transferir todo el saldo restante en TuZona (`transfer.all: true`).
  final bool all;

  /// Capítulo 6 (script.md §2.3.1): el importe sale de esta orden de Mostrón; el banco de la
  /// tarjeta de destino, el No.Operación y el móvil a confirmar (opcional).
  final String? order;
  final String? bank;
  final String? op;
  final String? mobile;

  final String? to;
  final String? amount;
  final String? note;

  /// La única tarjeta que funciona en "A una tarjeta", solo cifras (16). No pasa Luhn.
  final String? card;

  /// Aviso cuando el número escrito no coincide con [card].
  final String? cardError;

  /// Aviso del importe escrito que no coincide (`amount_error`, opcional; sin él, el del motor).
  final String? amountError;

  /// Nombres de "A un amigo". Sin lista, "A un amigo" sale vacía (contactos guardados, §2.3).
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
    this.props = const [],
    this.quoteSpots = const [],
    this.device,
    this.link,
    this.title,
    this.body = const [],
    this.buttons = const [],
    this.credits,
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

  /// Piezas del kit pintadas sobre la imagen de una viñeta (script.md §8.6).
  final List<ComicProp> props;

  /// `hotspots`: cuadritos con una cita que el jugador puede tocar si se fija (script.md §8.5): no
  /// paran la historia.
  final List<QuoteSpot> quoteSpots;

  /// Capítulo 8: aparato secundario junto al teléfono (`device: cajita`, `link: cable`).
  final String? device;
  final String? link;

  /// Capítulo 9 (`kind: end_card`): tarjeta final fuera de la historia.
  final String? title;
  final List<String> body;
  final List<EndCardButton> buttons;
  final String? credits;

  final List<Line> lines;
  final Map<String, int> lineIndex;
}

/// Un guiño: un sitio de la imagen (fracciones x, y, ancho, alto) que, al tocarlo, abre la tarjeta de
/// la cita [quote]. Con [kit], la pieza del cuadrito se pinta ahí (como `props`).
class QuoteSpot {
  const QuoteSpot(this.quote, this.rect, {this.kit, this.label, this.thought});

  final String quote;
  final List<double> rect;
  final String? kit;

  /// Para el lector de pantalla; sin él, el del motor.
  final String? label;

  /// Pensamiento al cerrar la placa, la primera vez en esa visita a la escena.
  final GText? thought;

  static QuoteSpot? parse(Object? v) {
    if (v is! Map || v['rect'] is! List || (v['rect'] as List).length != 4) return null;
    return QuoteSpot(
      '${v['quote']}',
      [for (final x in v['rect'] as List) (x as num).toDouble()],
      kit: v['kit']?.toString(),
      label: v['label']?.toString(),
      thought: gtextOf(v['thought']),
    );
  }
}

/// Una pieza del kit sobre una viñeta (`props`, script.md §8.6).
class ComicProp {
  const ComicProp(this.kit, this.rect, {this.calendar});

  final String kit;

  /// Fracciones de la imagen: x, y, ancho, alto.
  final List<double> rect;
  final PropCalendar? calendar;
}

/// Una hoja de calendario: el mes arriba y los días en 7 columnas, con el 1 en [firstColumn].
class PropCalendar {
  const PropCalendar(this.month, this.firstColumn, this.days);

  final String month;
  final int firstColumn;
  final int days;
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

  /// La tasa (CUP por USD) del momento [momentId] o, si no es de este bloque, la de su mes (`2026-06`);
  /// sin ninguno, la del primer momento.
  num? rateAt(String? momentId) {
    final month = momentId != null && momentId.length >= 7 ? momentId.substring(0, 7) : null;
    return (momentIndex[momentId] ?? momentIndex[month] ?? moments.firstOrNull)?.rate;
  }
}

/// Una app que ofrece Apklisto (`phone.store`).
class StoreItem {
  const StoreItem(this.app, this.text, {this.publisher, this.version, this.copies = const [], this.website});

  final String app;
  final String text;
  final String? publisher;

  /// Capítulo 7 (script.md §2.10): el enlace **Sitio web** de la ficha, una url de `phone.web`.
  final String? website;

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

/// Bloque `naranjita` del guion (script.md §2.5).
class NaranjitaSpec {
  const NaranjitaSpec({
    required this.version,
    this.whatsNew,
    this.confirmations,
    this.fallbackReceive,
    this.fallbackVersion,
    this.verifyWords,
    this.thoughtLater,
    this.thoughtRestoreWithoutWords,
    this.thoughtCreateWhileRestoring,
    this.lnPeer,
    this.lnNoRoom,
    this.lnFeeNote,
    this.fallbackVerified = false,
    this.fallbackChannel,
    this.fallbackLocal,
    this.hold,
    this.lnAddress,
    this.onchainVsize,
    this.onchainSwapNote,
    this.hwName,
    this.hwAllowMultiple = false,
    this.hwRemoveNote,
    this.thoughtFeeTooHigh,
    this.thoughtWrongSource,
    this.thoughtFeeTooLow,
    this.thoughtDecoyWrongSource,
    this.thoughtDecoyFeeTooHigh,
    this.fallbackOnchain,
    this.fallbackHwBalance = const {},
    this.fallbackCajitaPassphraseOn = false,
  });

  /// 1.5 (capítulos 8 y 9): tamaño fijo de pago on-chain (140 vB), nota del cambio atómico,
  /// hardware wallet múltiple y pensamientos nuevos.
  final int? onchainVsize;
  final GText? onchainSwapNote;
  final String? hwName;
  final bool hwAllowMultiple;
  final GText? hwRemoveNote;
  final GText? thoughtFeeTooHigh;
  final GText? thoughtWrongSource;
  final GText? thoughtFeeTooLow;
  final GText? thoughtDecoyWrongSource;
  final GText? thoughtDecoyFeeTooHigh;
  final int? fallbackOnchain;
  final Map<String, int> fallbackHwBalance;
  final bool fallbackCajitaPassphraseOn;

  /// `ln_address` (1.4): dominio y apodos de la dirección Lightning.
  final LnAddressSpec? lnAddress;

  /// `fallback.local` (capítulo 6): lo que queda de tu lado del canal al jugar suelto.
  final int? fallbackLocal;

  /// `hold` (capítulo 6, script.md §2.5): textos de los pagos retenidos.
  final HoldTexts? hold;

  /// 1.3, `lightning` (script.md §2.5): con quién se abre el canal, el aviso bajo una factura que
  /// no cabe y la nota bajo una comisión 0.
  final String? lnPeer;

  /// `lightning.no_room`: ya no se muestra (sin tarjeta "Sin cobrar", 9 dic 2026). Se sigue
  /// leyendo porque el esquema lo pide.
  final GText? lnNoRoom;
  final GText? lnFeeNote;

  /// `fallback.verified`: la copia, comprobada en el capítulo suelto.
  final bool fallbackVerified;

  /// `fallback.channel` (1.3): un canal ya confirmado de esa capacidad, todo de tu lado.
  final int? fallbackChannel;

  /// `fallback.version`: la versión del capítulo suelto ("1.0" por defecto).
  final String? fallbackVersion;

  /// 1.2: cuántas palabras pregunta "Comprueba tu copia".
  final int? verifyWords;

  /// 1.2: `thoughts.later` y `thoughts.restore_without_words`.
  final GText? thoughtLater;
  final GText? thoughtRestoreWithoutWords;

  /// `thoughts.create_while_restoring`: Crear mientras se espera `restore_wallet` (no crea nada).
  final GText? thoughtCreateWhileRestoring;

  /// Versión a la que llega el capítulo ("1.1").
  final String version;

  /// Novedades de la versión (ficha de Apklisto y pantalla tras actualizar).
  final GText? whatsNew;

  /// `chain.confirmations`: las del último movimiento confirmado al abrir su detalle.
  final int? confirmations;

  /// `fallback.receive`: capítulo jugado suelto, sin Naranjita heredada.
  final int? fallbackReceive;
}

/// Compara versiones "1.0" < "1.1" < "1.10". Lo que no es número cuenta como 0.
int compareVersions(String a, String b) {
  final x = a.split('.').map((e) => int.tryParse(e.trim()) ?? 0).toList();
  final y = b.split('.').map((e) => int.tryParse(e.trim()) ?? 0).toList();
  for (var i = 0; i < x.length || i < y.length; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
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
  const PhoneSpec({
    this.installed = const [],
    this.store = const [],
    this.chats = const {},
    this.contacts = const {},
    this.contactIcons = const {},
    this.contactNumbers = const {},
    this.contactCopies = const {},
    this.contactOrder = const [],
    this.web = const [],
    this.webSearches = const [],
    this.websites = const {},
    this.previousVersions = const {},
  });

  /// Capítulo 7 (script.md §2.16): el número de un contacto (`number`) y el contacto cuyo avatar
  /// copia (`copy_of`), por nombre; y los nombres de `phone.contacts` en orden.
  final Map<String, String> contactNumbers;
  final Map<String, String> contactCopies;
  final List<String> contactOrder;

  /// Las páginas de Balsa (`phone.web.pages`, script.md §2.10). No se heredan.
  final List<WebPage> web;

  /// Las búsquedas declaradas de Balsa (`phone.web.searches`, capítulo 8).
  final List<WebSearch> webSearches;

  WebPage? page(String? url) => url == null ? null : web.where((p) => p.url == url).firstOrNull;
  WebSearch? search(String? id) => id == null ? null : webSearches.where((s) => s.id == id).firstOrNull;

  /// El **Sitio web** de cada app o copia según el catálogo común (`app`/`copy` de
  /// `content/web/sites.yaml`, script.md §2.10.1), solo con las webs vigentes en el capítulo.
  final Map<String, String> websites;

  /// La versión publicada antes de la del capítulo, por id (script.md §2.10.1): la que enseña la web
  /// mientras Apklisto aún no ofrece la nueva (una actualización que llega a mitad de capítulo).
  final Map<String, String> previousVersions;

  /// `phone.contacts[].icon`: el avatar de un contacto que es el icono de una app (nombre → icono).
  final Map<String, String> contactIcons;

  final List<String> installed;

  /// La seña de cada vecino (`phone.contacts`, script.md §2.1.1): nombre → seña.
  final Map<String, String> contacts;
  final List<StoreItem> store;
  final Map<String, List<AmbientChat>> chats;
}

class Chapter {
  Chapter({
    required this.number,
    required this.id,
    required this.title,
    required this.initialState,
    this.initialStrState = const {},
    this.phone = const PhoneSpec(),
    this.salary,
    required this.scenes,
    this.quizzes = const {},
    this.folder = '',
    this.inherit = const [],
    this.naranjita,
    this.maranon,
    this.mostron,
    this.tuzona,
    this.hintSign,
    this.minigameHintSigns = const {},
    this.minigames = const {},
  }) : sceneIndex = {for (final s in scenes) s.id: s};

  final int number;
  final String id;
  final String title;

  /// Carpeta del capítulo en `content/chapters/` y en `assets/images/` (`00-prologue`).
  final String folder;

  /// Variables que toman el valor final del capítulo anterior (script.md §13).
  final List<String> inherit;

  /// Bloque `naranjita` (script.md §2.5).
  final NaranjitaSpec? naranjita;

  /// Bloque `maranon` (script.md §2.8).
  final MaranonSpec? maranon;

  /// Bloque `mostron` (script.md §2.9) y `tuzona` (§2.3.1), capítulo 6.
  final MostronSpec? mostron;
  final TuzonaSpec? tuzona;

  /// `hint_sign` (script.md §6.1): la seña de quien da las pistas del capítulo (la maestra; en el
  /// capítulo 6, Mayra). El globo de pista y el "?" la llevan, también en los minijuegos.
  final String? hintSign;

  /// `hint_sign` del bloque de cada minijuego (id → seña o `none`), si lo lleva.
  final Map<String, String> minigameHintSigns;

  /// `naranjita.version` (script.md §2.5).
  String? get naranjitaVersion => naranjita?.version;

  /// Bloque `minigames` (script.md §12), ya leído: `BarterSpec` o `AuctionSpec`.
  final Map<String, Object> minigames;
  final Map<String, int> initialState;
  final Map<String, String> initialStrState;

  bool hasVar(String name) => initialState.containsKey(name) || initialStrState.containsKey(name);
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

// --- Capítulo 6: Mostrón y TuZona que funciona ----------------------------------------

/// `naranjita.hold`: los textos de un pago retenido (script.md §2.5).
class HoldTexts {
  const HoldTexts({required this.pending, required this.paid, required this.canceled, required this.balance});

  final GText pending;
  final GText paid;
  final GText canceled;
  final GText balance;
}

/// Una línea `aside` de `refuse` (script.md §2.9.1 y §7.3).
class AsideLine {
  const AsideLine(this.sign, this.text);

  final String sign;
  final GText text;
}

/// Una orden de Mostrón: del libro (`orders`) o del jugador (`my_orders`), script.md §2.9.1.
class MostronOrder {
  const MostronOrder({
    required this.id,
    required this.side,
    required this.method,
    required this.cup,
    this.mine = false,
    this.fixedSats,
    this.fixedCup,
    this.premium,
    this.min,
    this.max,
    this.rating,
    this.reviews,
    this.sinceMonths,
    this.isNew = false,
    this.takeable = false,
    this.alias,
    this.card,
    this.refuse = const [],
    this.prefill,
    this.cancelThought,
    this.cancelSet = const {},
    this.takerAlias,
    this.takerRating,
    this.takerReviews,
    this.takerSinceMonths,
    this.rate = true,
  });

  final String id;

  /// `sell` o `buy`, visto desde quien publica la orden.
  final String side;
  final String method;

  /// Pesos por mes (`2026-03` → `[770]` o `[480, 1450]` si hay rango).
  final Map<String, List<int>> cup;

  /// De `my_orders`.
  final bool mine;

  /// Sats fijos (`fixed_sats`), los mismos todos los meses.
  final int? fixedSats;

  /// Pesos fijos (`fixed_cup`, script.md §2.9.1 "Órdenes en pesos"): los sats salen de la tasa del mes.
  final int? fixedCup;
  final num? premium;
  final int? min;
  final int? max;
  final num? rating;
  final int? reviews;
  final int? sinceMonths;
  final bool isNew;
  final bool takeable;
  final String? alias;

  /// Solo cifras.
  final String? card;
  final List<AsideLine> refuse;
  final String? prefill;
  final GText? cancelThought;
  final Map<String, int> cancelSet;
  final String? takerAlias;
  final num? takerRating;

  /// `taker.reviews` y `taker.since_months`: la reputación de quien toma, que se ve en Bloquear tus
  /// sats (con el alias aún "Desconocido", como en Mostro).
  final int? takerReviews;
  final int? takerSinceMonths;
  final bool rate;

  /// El alias de la otra parte en la operación de esta orden.
  String? get counterpartAlias => mine ? takerAlias : alias;

  /// Monto fijo (en sats o en pesos), sin prima ni rango.
  bool get fixed => fixedSats != null || fixedCup != null;

  /// Pesos del mes [month] (`2026-03`); si falta, los del primer mes (o los fijos).
  List<int> cupAt(String? month) =>
      cup[month] ?? cup.values.firstOrNull ?? (fixedCup != null ? [fixedCup!] : const [0]);

  /// Los sats de una orden de monto fijo con el precio [usdBtc] y la tasa del mes [rate]: `fixed_sats`, o
  /// round(fixed_cup / (usd_btc / 1e8 × tasa)) (como `sats_for` de `lint-content`). Null si no es fija.
  int? satsAt(int usdBtc, num? rate) {
    if (fixedSats != null) return fixedSats;
    final c = fixedCup;
    if (c == null || usdBtc <= 0 || rate == null || rate <= 0) return null;
    return (c * 1e8 / (usdBtc * rate)).round();
  }
}

/// Bloque `mostron` (script.md §2.9.1).
class MostronSpec {
  MostronSpec({
    required this.version,
    required this.node,
    required this.feePct,
    required this.usdBtc,
    this.priceDate = '',
    this.welcome = const [],
    this.nodeNote,
    this.lockNote,
    this.lockedCancel,
    this.lockedDispute,
    this.orders = const [],
    this.myOrders = const [],
    this.nodePicker,
    this.fallbackDisputes = const [],
  });

  /// `mostron.fallback.disputes` (script.md §2.9.7): disputas cerradas para jugar el capítulo
  /// suelto, `(alias, result)` con `result` `cancel` o `settle`.
  final List<(String, String)> fallbackDisputes;

  /// `node_picker` ("Elige tu nodo"): la lista de nodos de la primera vez y de Ajustes.
  final NodePickerSpec? nodePicker;

  final String version;
  final String node;
  final num feePct;
  final int usdBtc;
  final String priceDate;
  final List<GText> welcome;
  final GText? nodeNote;
  final GText? lockNote;

  /// `locked_thoughts`: sin ellos, Cancelar y Abrir disputa no salen con los sats bloqueados.
  final GText? lockedCancel;
  final GText? lockedDispute;
  final List<MostronOrder> orders;
  final List<MostronOrder> myOrders;

  MostronOrder? order(String? id) =>
      orders.where((o) => o.id == id).firstOrNull ?? myOrders.where((o) => o.id == id).firstOrNull;

  /// Media comisión del nodo (script.md §2.9.5): redondeo a la unidad, mitades hacia arriba.
  int halfFee(int sats) => (sats * feePct / 200).round();
}

/// Un nodo de `mostron.node_picker.nodes`.
class MostronNodeSpec {
  const MostronNodeSpec({
    required this.id,
    required this.name,
    this.country = '',
    this.trusted = false,
    this.currency,
    this.image,
    this.detail,
    this.refuse = const [],
  });

  final String id;
  final String name;
  final String country;

  /// La línea gris bajo el nombre ("24 órdenes ahora · desde 2023").
  final GText? detail;

  /// Etiqueta "De confianza".
  final bool trusted;

  /// Chip con la moneda que acepta (`currency`: "CUP", "Solo oro"), como el "SIN {moneda}" de Mostro.
  final String? currency;

  /// Pieza del kit para su avatar (`kit/timbiriche`). Sin ella o mientras no exista, un círculo liso.
  final String? image;

  /// Lo que pasa si se elige este nodo (y se vuelve a la lista): líneas `aside` o, con la seña
  /// vacía, un pensamiento del jugador (`{thought: true, text}`).
  final List<AsideLine> refuse;
}

/// `mostron.node_picker` ("Elige tu nodo", script.md §2.9.1).
class NodePickerSpec {
  const NodePickerSpec({
    this.intro,
    this.trustedNote,
    this.nodes = const [],
    this.customText,
    this.customWarning,
    this.customThought,
    this.stayThought,
  });

  final GText? intro;
  final GText? trustedNote;
  final List<MostronNodeSpec> nodes;

  /// "Agregar nodo propio": texto, aviso y el pensamiento al cerrarlo (no se usa).
  final GText? customText;
  final GText? customWarning;
  final GText? customThought;

  /// Ajustes › Nodo: elegir otro deja este pensamiento y sigue en el mismo.
  final GText? stayThought;

  MostronNodeSpec? node(String? id) => nodes.where((n) => n.id == id).firstOrNull;
}

/// Un movimiento fijo de `tuzona.movements`.
class TzMovementSpec {
  const TzMovementSpec({
    required this.day,
    required this.time,
    required this.amount,
    required this.label,
    required this.op,
    this.amounts = const {},
    this.toCard,
    this.bank,
    this.income = false,
  });

  /// `hoy`, `ayer` o `anteayer` (capítulo 7).
  final String day;
  final String time;

  /// El importe fijo. Con [amounts] (capítulo 7, un importe por mes), el del primer mes.
  final int amount;
  final Map<String, int> amounts;
  final String label;
  final String op;

  /// Capítulo 7 (script.md §2.15): una transferencia tuya (`to_card`, solo cifras, y `bank`) o un
  /// ingreso (`income`).
  final String? toCard;
  final String? bank;
  final bool income;

  /// El importe en el mes [month] (`2026-03`).
  int amountAt(String? month) => amounts[month] ?? amount;
}

/// Bloque `tuzona` (script.md §2.3.1).
class TuzonaSpec {
  const TuzonaSpec({this.loading, this.myCard, this.myBank, this.movements = const []});

  /// Segundos de la ruedita; con él, la transferencia sale bien.
  final int? loading;

  /// Solo cifras.
  final String? myCard;
  final String? myBank;
  final List<TzMovementSpec> movements;
}

/// `receipt` de una línea (script.md §2.9.4): la captura del comprobante de la otra parte.
class ReceiptSpec {
  const ReceiptSpec({
    required this.card,
    required this.bank,
    required this.fromName,
    required this.fromCard,
    required this.timeOffsetMin,
    required this.op,
    this.amount,
    this.compare = false,
  });

  /// Capítulo 7 (script.md §2.15): fuera de Mostrón, el importe va en el comprobante; con
  /// [compare], la foto lleva el botón "Comparar con mi Historial" (minijuego `hooks`).
  final int? amount;
  final bool compare;

  final String card;
  final String bank;
  final String fromName;
  final String fromCard;
  final int timeOffsetMin;
  final String op;

  Map<String, Object?> toJson() => {
    'card': card,
    'bank': bank,
    'from_name': fromName,
    'from_card': fromCard,
    'offset': timeOffsetMin,
    'op': op,
    'amount': ?amount,
    if (compare) 'compare': true,
  };

  static ReceiptSpec fromJson(Map j) => ReceiptSpec(
    card: '${j['card']}',
    bank: '${j['bank']}',
    fromName: '${j['from_name']}',
    fromCard: '${j['from_card']}',
    timeOffsetMin: (j['offset'] as num?)?.toInt() ?? 0,
    op: '${j['op']}',
    amount: (j['amount'] as num?)?.toInt(),
    compare: j['compare'] == true,
  );
}

/// `tuzona_income` y `tuzona_outgoing` (script.md §2.3.1).
class TzLineMove {
  const TzLineMove({required this.order, required this.op, this.toCard, this.bank, this.note, this.mobile});

  final String order;
  final String op;
  final String? toCard;
  final String? bank;
  final String? note;
  final String? mobile;
}
