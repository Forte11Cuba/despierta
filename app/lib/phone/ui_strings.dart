// Textos de la interfaz del teléfono que no salen de un guion.
//
// Solo están aquí los que fija el esquema o la spec (content/schema/script.md, specs/00-prologue.md),
// los aprobados y los nombres de las apps del canon (content/canon/tone.md). Cualquier
// texto nuevo de interfaz requiere aprobación: no se inventa en el código.

abstract final class UiStrings {
  static const skip = 'Saltar'; // script.md §1 "skippable"
  static const retry = 'Reintentar'; // script.md §6
  static const back = 'Atrás'; // script.md §2 y §6
  static const install = 'Instalar'; // script.md §6, spec §3
  static const open = 'Abrir'; // script.md §6, spec §3
  static const developer = 'Desarrollador'; // script.md §2.1 (`publisher`)
  static const addByAlias = 'Añadir por alias'; // script.md §2.2 y §6, spec §4.1
  static const noSuchAlias = 'No hay nadie con ese alias.'; // Informe de revisión de interfaz, 8 dic 2026
  static const messageHint = 'Mensaje…'; // Aprobado (T-013): campo decorativo de TeVeoTodus
  static const settings = 'Ajustes'; // spec §3, §4.6 y §7.1

  /// Línea del dólar del indicador: el motor la compone con `rate` (script.md §4).
  static String usdRate(String rate) => '1 USD = $rate CUP';

  /// Batería de la barra de estado y de la pantalla de bloqueo (script.md §2.4).
  static String battery(int percent) => '$percent %';

  // TuZona con el aspecto de la app bancaria en la que se inspira. Aprobado (ajustes
  // tras jugar T-013): nombres genéricos propios, sin bancos, empresas ni logos reales.
  static const tzScan = 'Escanear';
  static const tzReceive = 'Recibir';
  static const tzTransfer = 'Transferir';
  static const tzBalance = 'Balance'; // script.md §2.3: muestra el mismo saldo
  static const tzServices = [
    tzTransfer,
    tzBalance,
    'Tienda',
    'Regalo',
    'Donar',
    'Electricidad',
    'Telefonía',
    'Impuestos',
    'Gas',
    'Correos',
    'Efectivo en tienda',
    'Mis compras',
  ];
  static const tzHistory = 'Historial';
  static const tzToFriend = 'A un amigo';
  static const tzToAccount = 'A una cuenta';
  static const tzToCard = 'A una tarjeta';
  static const tzToMyCard = 'A una de mis tarjetas';
  static const tzRecent = 'Recientes';
  static const tzAccepted = 'ACEPTADA';
  static const tzCardFormTitle = 'Transferir a una tarjeta';
  static const tzFriendFormTitle = 'Transferir a un amigo'; // Si se entra por "A un amigo".
  static const tzCardNumber = 'No. Tarjeta';
  static const tzAmount = 'Importe';
  // Móvil a confirmar: opcional y vacío, como en EnZona; el motor no inventa ningún móvil
  // (script.md §2.3, decidido el 9 dic 2026).
  static const tzRecipientPhone = 'Móvil a confirmar';
  static const tzOptional = '(opcional)';
  static const tzDescription = 'Descripción (opcional)';
  static const tzFromCard = 'Tarjeta de origen'; // Etiqueta del selector de tarjeta
  // Números de tarjeta ficticios del motor, de 16 cifras. El formulario los muestra completos
  // (script.md §2.3, cambio del 8 dic 2026); un test comprueba que **ninguno pasa Luhn**.
  // Formato `0000 0000 0000 NNNN` (script.md §2.3, 9 dic 2026). La del jugador, si el guion no
  // trae `tuzona.my_card`, y su banco.
  static const tzMyCardNumber = '0000000000004821';
  static const tzMyBank = 'Banco Único';
  // Datos ficticios fijos del destinatario: el formulario nunca tiene campos vacíos
  // (revisión de TuZona, 8 dic 2026). La tarjeta, solo si el guion no trae `transfer.card`.
  static const tzRecipientCardNumber = '0000000000008264';
  static const tzAccept = 'ACEPTAR';
  static const tzUnavailable = 'Servicio no disponible.'; // script.md §2.3: servicios que no son Transferir

  // Tarjeta, amigos, copiar y pegar, y pistas. Aprobados (8 dic 2026, spec §4.3).
  static const tzPaste = 'Pegar'; // Botón del campo de la tarjeta: pega las cifras copiadas
  static const close = 'Cerrar'; // Botón ✕ de la libreta (aprobado el 8 dic 2026)
  static const send = 'Enviar'; // script.md §6 (`send`)
  static const copied = 'Copiado'; // Aviso breve tras copiar un mensaje con pulsación larga
  static const hintButton = 'Pista'; // Nombre accesible del botón "?" de las pistas (script.md §6.1)
  static const tableNext = 'Seguir'; // Nombre accesible del botón de flecha que pasa un globo en la mesa. REVISAR

  // Pistas genéricas del botón "?", siempre visible en las escenas del teléfono (pedido por la
  // persona tras jugar el capítulo 1, 9 dic 2026). REVISAR: pendiente de aprobación.
  static const hintTap = 'Toca la pantalla para seguir.';
  static String hintGoTo(String app) => 'Vuelve a $app para seguir.';
  // Revisión del cap. 4, punto 19. REVISAR: pendiente de aprobación.
  static String hintOpen(String app) => 'Abre $app para seguir.';
  static String hintGoToChat(String name) => 'Vuelve al chat de $name para seguir.';
  static const hintGoToOtherChat = 'Vuelve a la otra conversación para seguir.'; // contacto sin nombre
  static const hintGoHome = 'Vuelve al inicio para seguir.';
  static const hintGoBack = 'Vuelve atrás para seguir.'; // app sin nombre conocido (no debería pasar)
  // La historia espera un pago, un bloqueo o un cobro y no alcanza porque los sats están en la
  // otra wallet (juego libre: se pasan sin límite entre Naranjita y Marañón; decidido el 10 dic
  // 2026). Sale en el "?" y en el globo de pista en lugar de la pista de la línea.
  static const hintSatsInMaranon = 'En Naranjita no te alcanza. Pasa sats de Marañón.';
  static const hintSatsInNaranjita = 'En Marañón no te alcanza. Pasa sats de Naranjita.';

  /// `have_room` y `create_invoice`: no cabe el cobro en Naranjita (revisión del 10 dic 2026).
  static const hintNoRoomInNaranjita =
      'Naranjita no tiene hueco para cobrar tanto. Pasa unos sats a Marañón y se abre sitio.';

  /// Movimientos de decorado de "Recientes": banco (los tres del mismo dueño, `tone.md`), tarjeta
  /// (`0000 0000 0000 NNNN`, cuatro últimas que no usa ningún guion; revisión del cap. 6, problema
  /// 2), importe en CUP y si fue ayer.
  static const tzRecents = [
    ('Banco Unido', '0000000000005309', -450, true),
    ('Banco Unánime', '0000000000002251', -1200, true),
    ('Banco Único', '0000000000006639', -280, true),
  ];

  /// Todos los números de tarjeta ficticios del motor (para el test de Luhn).
  static List<String> get tzFakeCards => [tzMyCardNumber, tzRecipientCardNumber, for (final r in tzRecents) r.$2];

  // TuZona que funciona, como EnZona (script.md §2.3.1; referencia de la persona, 9 dic 2026).
  static const tzDone = 'Transferencia realizada.';
  static const tzConfirmed = 'Transferencia confirmada';
  static const tzReceived = 'Transferencia recibida';
  static const tzDetailsTitle = 'Detalles de la transferencia';
  static const tzOp = 'No.Operación';
  static const tzDateTime = 'Fecha y hora';
  static const tzFromAccount = 'Cuenta de origen';
  static const tzToCardLabel = 'Tarjeta de destino';
  static const tzToBankLabel = 'Banco de destino';
  static const tzConcept = 'Concepto';
  static const tzEmpty = '—'; // Móvil a confirmar sin poner, en los Detalles
  // Revisión del cap. 6 (la persona, 9 dic 2026): el formulario lo rellena el jugador.
  static const tzAmountMismatch = 'Ese importe no coincide. Mira la cifra exacta en Mostrón.'; // Esquema §2.3
  static const tzCardMissing = 'Escribe o pega el número de tarjeta.'; // REVISAR
  static const tzAmountMissing = 'Escribe el importe.'; // REVISAR
  // "A un amigo" sin amigos guardados (esquema §2.3).
  static const tzNoFriends = 'Todavía no tienes amigos guardados.';
  static String tzBankShort(String bank, String digits) =>
      '$bank(${digits.length >= 4 ? digits.substring(digits.length - 4) : digits})';

  // Naranjita 1.0: textos del motor, como los de TuZona (specs/01-melting-money.md §7.1 y §7.4).
  // La banda "Simulador: estos sats no tienen valor real." se quitó el 9 dic 2026: lo cuenta
  // Ajustes › Acerca de (script.md §2.5).
  static const njAboutTitle = 'Acerca de';
  static const njAbout =
      'Naranjita es la wallet del juego Despierta. Sus sats son del Simulador y no tienen valor real. '
      'Sus palabras son solo para el juego. No escribas aquí las palabras de una wallet real.'; // script.md §2.5
  static const njCopied = 'Dirección copiada'; // Aviso al copiar en Recibir (aprobado el 8 dic 2026)
  static const njStart = 'Empezar'; // spec §7.1
  static const njReceive = 'Recibir'; // spec §7.1
  static const njCopy = 'Copiar'; // spec §7.1
  static const njReceived = 'Recibido'; // spec §7.1: "Recibido · 21 000 sats"
  static const njPending = 'Pendiente'; // spec §7.1
  static const njConfirmed = 'Confirmado'; // spec §7.1
  static const njSettingsNote = 'Llegarán más funciones con cada versión.'; // spec §7.1
  static const njSettings = settings; // Ajustes de la app (spec §7.1)

  /// "Naranjita 1.0" (bienvenida) y "Versión 1.0 · Recibir" (Ajustes de la app), spec §7.1.
  /// Cada versión dice lo que trae (hoja de ruta, specs/02-everyones-ledger.md §7.2 y §15).
  static String njTitle(String version) => 'Naranjita $version';
  static String njVersion(String version) => 'Versión $version · ${njFeatures[version] ?? njReceive}.';
  static const njFeatures = {
    '1.0': njReceive,
    '1.1': 'Recibir y ver bloques',
    '1.2': 'Recibir, ver bloques y copia de seguridad',
    '1.3': 'Recibir, ver bloques, copia de seguridad y Lightning', // specs/04-the-lightning.md §7.6
    // Capítulo 6, E6b (specs/06-the-plaza.md §7.12, punto 9).
    '1.4': 'Recibir, ver bloques, copia de seguridad, Lightning y dirección Lightning',
    // Capítulo 8 (specs/08-the-fortress.md: "Versión 1.5 · …").
    '1.5':
        'Recibir, ver bloques, copia de seguridad, Lightning, dirección Lightning, enviar por la cadena y '
        'hardware wallet',
  };

  // Naranjita 1.4: la dirección Lightning (specs/06-the-plaza.md §7.12). Textos del motor.
  static const njLnAddress = 'Tu dirección Lightning'; // §7.12, punto 2
  static const njLnAddressCreate = 'Crear mi dirección'; // §7.12, punto 2
  static const njLnAddressChoose = 'Elige el nombre de tu dirección'; // §7.12, punto 3
  static const njLnAddressSeen = 'Lo verá quien tenga tu dirección.'; // §7.12, punto 3
  static const njLnAddressNickname = 'Un apodo'; // §7.12, punto 3 ("un apodo")
  static const njLnAddressCreateBtn = 'Crear'; // §7.12, punto 3
  static const njLnAddressAlways =
      'Sirve siempre. Cada vez que alguien te paga, el servidor hace una factura nueva.'; // §7.12, punto 4
  static const njLnAddressWho =
      'Quien la tenga puede pagarte. Y el servidor de Naranjita ve cuánto te pagan y cuándo.'; // §7.12, punto 4
  static const njLnAddressHow = '¿Cómo funciona?'; // §7.12, punto 4
  static const njLnAddressHowLines = [
    // §7.12, punto 5: una idea por línea.
    'Tu dirección es un nombre en el servidor de Naranjita.',
    'Cuando alguien te paga, el servidor hace una factura nueva, por el importe que eligió, y se la da.',
    'Los sats llegan a tu canal.',
    'Si el servidor de Naranjita dejara de funcionar, tu dirección también.',
  ];
  static const njShare = 'Compartir'; // §7.12, punto 4
  static const njLnAddressCopied = 'Dirección Lightning copiada'; // REVISAR (como njCopied)
  static const njOrInvoice = 'O con una factura'; // §7.12, punto 2
  static const njReceivedToAddress = 'Recibido · a tu dirección Lightning'; // §7.12, punto 7
  static const njToAddress = 'a tu dirección Lightning'; // REVISAR: subtítulo del movimiento
  static const njAddressNewInvoice = 'Naranjita hizo una factura nueva para este pago.'; // §7.12, punto 7
  static const njSettingsLnAddress = 'Dirección Lightning'; // §7.12, punto 9

  // Hoja "Compartir" del sistema (spec 06 §7.12, punto 6). REVISAR
  static const shareTitle = 'Compartir con';
  static const shareNoChats = 'Sin conversaciones.';

  // Naranjita 1.2: copia de seguridad, borrar y recuperar (specs/03-twelve-words.md §7.2 y §7.3,
  // script.md §2.5). Textos del motor.
  static const njCreate = 'Crear una wallet nueva';
  static const njRestore = 'Recuperar una wallet';
  static const njRestoreSub = 'Con tus 12 palabras';
  static const njBackupTitle = 'Antes de recibir, tu copia de seguridad';
  static const njBackupLines = [
    'Vas a ver 12 palabras. Son tu wallet. Quien las tenga puede llevarse tus sats.',
    'Escríbelas en papel, en orden. Sin fotos, sin capturas y sin enviarlas a nadie.',
    'Nadie de Naranjita te las pedirá nunca.',
    'Las palabras están en inglés, porque así funcionan en casi todas las wallets.',
  ];
  static const njShowWords = 'Ver mis 12 palabras';
  static const njLater = 'Más tarde';
  static const njVerifyTitle = 'Comprueba tu copia';
  static const njVerifyLook = 'Mira tu hoja, no la pantalla.';
  static String njVerifyAsk(int n) => '¿Cuál es la palabra $n?';
  static String njVerifyWrong(int n) => 'Esa no es la palabra $n. Mírala en tu hoja.';
  static const njVerified = 'Copia comprobada.';
  static const njNoBackup = 'Sin copia de seguridad';
  static const njDoBackup = 'Hacerla';
  static const njBackupOk = 'Copia de seguridad comprobada';
  static const njBackupNo = 'Copia de seguridad sin comprobar';
  static const njCheckBackup = 'Comprobar mi copia';
  static const njWipe = 'Borrar la wallet de este teléfono';
  // Ajustes de Naranjita por secciones (tras jugar el capítulo 3). REVISAR
  static const njSecBackup = 'Copia de seguridad'; // REVISAR
  static const njSecPhone = 'Este teléfono'; // REVISAR
  static const njSecApp = 'Aplicación'; // REVISAR
  static const njWipeNote = 'Sin tus 12 palabras no podrás recuperarla.'; // REVISAR
  static const njWipeWarn =
      'Si borras la wallet, solo podrás recuperarla con tus 12 palabras. Sin ellas, tus sats se pierden para siempre.';
  static const njWipeAsk = '¿Tienes tu hoja a mano?';
  static const njWipeYes = 'Sí, borrar';
  static const njWipeSure = '¿Seguro? Esto no se puede deshacer.';
  static const njWipeDo = 'Borrar';
  static const njRestoreAsk = 'Escribe tus 12 palabras, en orden.';
  static const njRestoreDo = 'Recuperar';
  static const njRestoreInvalid = 'Estas palabras no forman una semilla válida. Revisa cada palabra y su orden.';
  static const njRestoreNotThis = 'Esas palabras no son de esta wallet.';
  static const njRestoreSearching = 'Buscando tus movimientos…';
  static const yourSheet = 'Tu hoja'; // "Tu hoja", fuera del marco del teléfono (spec §7.5)

  // Naranjita 1.1: ver bloques (specs/02-everyones-ledger.md §7, script.md §2.1 y §2.5).
  static const update = 'Actualizar'; // script.md §2.1
  static const whatsNew = 'Novedades'; // script.md §2.1: ficha de Apklisto
  static String njWhatsNewTitle(String version) => 'Novedades de la versión $version'; // spec §7.1
  static const njContinue = 'Seguir'; // spec §7.1
  static String njInBlock(int n) => 'En el bloque ${groupThousands(n)}'; // spec §7.2
  static const njDetails = 'Detalles'; // spec §7.2
  static const njStatus = 'Estado'; // spec §7.2: "Estado: Confirmado"
  static const njDate = 'Fecha'; // spec §7.2
  static const njBlock = 'Bloque'; // spec §7.2
  static const njConfirmations = 'Confirmaciones'; // spec §7.2
  static const njTxid = 'Id de la transacción'; // spec §7.2
  static const njAddress = 'Dirección'; // spec §7.2 ("la dirección que recibió"). REVISAR: pendiente de aprobación
  static const njViewBlock = 'Ver el bloque'; // spec §7.2
  static const njYesterday =
      'Ayer'; // Fecha del pago del capítulo anterior (spec §7.2). REVISAR: pendiente de aprobación
  static const njToday = 'Hoy'; // REVISAR: pendiente de aprobación

  /// "N bloques encima" (spec §7.2): confirmaciones − 1.
  static String njBlocksAbove(int n) => n == 1 ? '1 bloque encima' : '${groupThousands(n)} bloques encima';

  /// Vista de la cadena (pedida por la persona, 9 dic 2026). REVISAR: pendiente de aprobación.
  static String njTxCount(int n) => n == 1 ? '1 transacción' : '${groupThousands(n)} transacciones';
  static String njAgo(int minutes) => minutes < 1
      ? 'ahora'
      : minutes < 60
      ? 'hace $minutes min'
      : (minutes < 60 * 48 ? 'hace ${minutes ~/ 60} h' : 'hace ${minutes ~/ (60 * 24)} días');

  // Ver el bloque como un explorador mínimo (aprobado por la persona, 9 dic 2026). REVISAR: todos los de este
  // bloque, pendientes de aprobación.
  static const njNewest = 'Al más nuevo'; // vuelve la tira al bloque más nuevo
  static const njNewer = 'Bloque siguiente'; // ‹ (más nuevo), lectores de pantalla
  static const njOlder = 'Bloque anterior'; // › (más antiguo), lectores de pantalla
  static const njHeight = 'Número';
  static const njMined = 'Salió'; // cuándo salió el bloque: "ahora", "hace 8 min"
  static const njSize = 'Tamaño';
  static const njReward = 'Premio';
  static const njRewardValue = '3,125 bitcoin nuevos + comisiones de los pagos';
  static const njCoinbase = 'Monedas nuevas (premio del minero)';
  static const njMedianFee = 'Comisión típica'; // 1.3
  static const njWaiting = 'En espera'; // 1.3: bloque que aún no ha salido
  static String njBlockSize(int tenths) => '${tenths ~/ 10},${tenths % 10} MB · lleno';
  static String njMyPayment(int sats) => 'Tu pago +${sats == 1 ? '1 sat' : '${groupThousands(sats)} sats'}';
  static String njAndMore(int n) => '… y ${groupThousands(n)} más';
  static String njFeeRate(int n) => '~$n sats por unidad de espacio'; // 1.3: en el detalle
  static String njFeeShort(int n) => '~$n'; // 1.3: en el cubo en espera (la unidad, en la leyenda)
  // 1.3: debajo de la tira, con bloques en espera. REVISAR (pendiente de aprobación).
  static const njPendingLegend = '~N es la comisión en sats por unidad de espacio. Sale antes quien paga más.';
  static String njPendingIn(int minutes) => 'En ~$minutes minutos'; // 1.3

  // Naranjita 1.3: Lightning (diseño de la persona del 9 dic 2026: el jugador abre el canal con el
  // nodo de Naranjita; el cubo de agua). Todos REVISAR (pendientes de aprobación): el guion del capítulo 4
  // aún se está escribiendo y puede fijar otros.
  static const njLightning = 'Lightning'; // REVISAR
  static const njOnChain = 'On-chain'; // spec 04 §7.2 y §16.40: el saldo de la cadena en el inicio
  static const njCanSend = 'Puedes enviar'; // REVISAR: el agua del cubo
  static const njCanReceive = 'Puedes recibir'; // REVISAR: lo vacío del cubo
  static const njNode = 'el nodo de Naranjita'; // spec §6 y §7.6
  static const njNodeTitle = 'El nodo de Naranjita'; // REVISAR: Ajustes › Canales
  static const njOpenChannel = 'Abrir canal'; // spec §7.5: nombre del movimiento
  static const njOpenIntro =
      'Pones sats de la cadena en un canal con el nodo de Naranjita. Abrirlo es una transacción en la '
      'cadena. Queda "Pendiente" hasta el próximo bloque.'; // REVISAR
  static const njOpenAmount = 'Importe'; // script.md §2.5
  static String njWith(String peer) => 'Con $peer'; // script.md §2.5
  static const njFeeNames = {'low': 'Baja', 'normal': 'Normal', 'high': 'Alta'}; // script.md §2.5
  static const njFeeSpeeds = {'low': 'más lento', 'normal': 'lo normal', 'high': 'más rápido'}; // script.md §2.5
  static const njChannelWillHave = 'El canal tendrá'; // script.md §2.5
  static const njWaitingBlock = 'Esperando un bloque'; // script.md §2.5
  /// Bajo "Puedes recibir" (script.md §2.5): "(lo tiene el nodo de Naranjita)".
  static String njHeldBy(String peer) =>
      '(lo tiene el ${peer.isEmpty ? peer : peer[0].toLowerCase() + peer.substring(1)})';
  static const njLnBackup = 'Tus 12 palabras recuperan también tu saldo de Lightning.'; // script.md §2.5
  static String njOpenFeeOf(int fee) => 'comisión ${groupThousands(fee)}'; // script.md §2.5
  static String njOpenAvailable(int n) => 'Tienes ${sats(n)} en la cadena'; // REVISAR
  // Abrir canal tras jugar el capítulo 4 (9 dic 2026: la persona no sabía qué importe poner).
  static const njOpenAmountHelp = 'Los sats de la cadena que pasan al canal. La comisión sale de ahí.'; // REVISAR
  static String njOpenAll(String n) => 'Todo ($n)'; // REVISAR (botón: todo lo de la cadena)
  static const njChannelWillHaveEmpty = '—'; // Sin importe todavía. REVISAR
  static const njOpenFee = 'Comisión de la cadena'; // REVISAR
  static const njCapacity = 'Capacidad del canal'; // REVISAR
  static const njAllYourSide = 'Todo de tu lado. Puedes enviar, aún no puedes recibir.'; // REVISAR
  static const njChannelOpen = 'Canal abierto'; // REVISAR
  static const njChannels = 'Canales'; // spec §7.6
  static const njPay = 'Pagar'; // spec §7.4: solo el confirmar del Resumen (§16.40)
  static const njSend = 'Enviar'; // spec 04 §16.40: el botón del inicio (antes "Pagar")
  static const njSendLater = 'Llega en una versión próxima.'; // spec 04 §7.2: Enviar › On-chain, en gris
  static const njReceiveLnTitle = 'Recibir por Lightning'; // spec 04 §16.40: título de Recibir › Lightning
  static const njSendLnTitle = 'Enviar por Lightning'; // spec 04 §16.40: título de Enviar › Lightning
  static const njByChain = 'On-chain'; // spec 04 §16.40
  static const njByLightning = 'Lightning'; // spec 04 §16.40
  static const njByChainSub = 'Por la cadena, con tu dirección. Tarda al menos un bloque.'; // spec 04 §16.40
  static const njByLightningSub = 'Con una factura. Llega al momento.'; // spec 04 §16.40
  static const njAmount = 'Importe (sats)'; // REVISAR
  static const njNote = 'Nota'; // spec §7.2
  static const njCreateInvoice = 'Crear factura'; // spec §7.2
  static const njInvoice = 'Factura'; // REVISAR: título de la factura creada
  static const njExpires = 'Caduca en 1 hora.'; // spec §7.2
  static const njInvoiceCopied = 'Factura copiada'; // REVISAR
  static const njCheckEnd = 'Al pegarla, comprueba que termina igual.'; // REVISAR (spec §7.7, paso 3)
  static const njScan = 'Escanear'; // spec §7.4
  static const njPasteInvoice = 'Pegar factura'; // spec §7.4
  // Prefijo regtest deliberado por seguridad: nunca una factura real (como .kvola y tarjetas 0000…).
  static const njPasteHint = 'lnbcrt…'; // REVISAR
  static const njScanAim = 'Apunta al código de la factura.'; // REVISAR
  static const njScanRead = 'Leer el código'; // REVISAR
  static const njScanNothing = 'No hay ningún código a la vista.'; // REVISAR
  static const njContinueBtn = 'Seguir'; // spec §7.1
  static const njSummary = 'Resumen'; // spec §7.4
  static const njFee = 'Comisión'; // spec §7.4
  static const njTo = 'Para'; // REVISAR
  static const njPaid = 'Pagado'; // spec §7.4
  static const njReceivedLn = 'Recibido por Lightning'; // REVISAR
  static const njPaidLn = 'Pagado por Lightning'; // REVISAR
  static const njDone = 'Listo'; // REVISAR
  static const njSeeDetails = 'Ver detalle'; // REVISAR
  static const njNoBlock = 'Es Lightning. Este pago no está en ningún bloque.'; // spec §7.5
  static const njNoRoomTitle = 'No cabe'; // decidido por la persona (9 dic 2026)
  static const njLnErrors = {
    'noChannel': 'Primero abre un canal.',
    'channelPending': 'El canal aún está "Pendiente". Espera al próximo bloque.',
    'channelExists': 'Ya tienes un canal con el nodo de Naranjita.',
    'notEnoughOnChain': 'No tienes tantos sats confirmados en la cadena.',
    'tooSmall': 'Eso no alcanza ni para la comisión de la cadena.',
    'notEnough': 'No tienes bastantes sats de tu lado del canal.',
    'noRoom': 'No cabe. No hay hueco de tu lado para recibir eso.',
    'alreadyPaid': 'Esta factura ya se pagó. Una factura sirve una vez.',
    'expired': 'Esta factura caducó. Pide otra.',
    'invalid': 'Esto no es una factura válida. ¿Se copió entera?',
    'otherNetwork': 'Esta factura no es de esta red.',
    'ownInvoice': 'Esta factura es tuya. No te puedes pagar a ti.',
  }; // REVISAR todos

  // Capítulo 5: sin datos (script.md §2.7) y Marañón (script.md §2.8, specs/05-the-blackout.md §7.2).
  // Los que cita la spec van tal cual; los demás, REVISAR: pendientes de aprobación.
  static const offlineLightning = 'Sin conexión. Lightning necesita internet para pagar y para cobrar.'; // §2.7
  static const offline = 'Sin conexión'; // §2.7 (Apklisto)
  static const mrTitle = 'Marañón. Fichas de ecash.'; // spec §7.2
  static const mrAddMint = 'Añadir una mint'; // spec §7.2
  static const mrAddMintHow = 'Desde un enlace o escaneando un QR.'; // spec §7.2 (REVISAR: redacción)
  static const mrAdd = 'Añadir'; // spec §7.2
  static const mrMintWarning =
      'La mint guarda los sats de tus fichas. Si la mint desaparece, tus fichas no valen nada. '
      'Guarda aquí solo lo que vayas a gastar.'; // spec §7.2
  static const mrUnits = {'sat': 'sats', 'usd': 'dólares'}; // spec §7.2
  static const mrReceive = 'Recibir'; // spec §7.2.3
  static const mrSend = 'Enviar'; // spec §7.2.3
  static const mrScan = 'Escanear'; // spec §7.2
  static const mrViaTokens = 'Fichas'; // spec §7.2.4–5
  static const mrViaLightning = 'Lightning'; // spec §7.2.4–5 (siempre segundo, como en Naranjita)
  static const mrReceiveTokensSub = 'Pega o escanea fichas o un vale.'; // spec §7.2.4
  static const mrReceiveLnSub = 'Carga fichas con una factura.'; // spec §7.2.4
  static const mrSendTokensSub = 'Paga con un QR, también sin conexión.'; // spec §7.2.5
  static const mrSendLnSub = 'Paga una factura con tus fichas.'; // spec §7.2.5
  static const mrNoConnection = 'Sin conexión'; // spec §7.2.6
  static const mrActiveMint = 'Mint activa'; // spec §7.2.8
  static const mrInTokens = 'En fichas'; // spec §7.2.3
  static const mrYourTokensLabel = 'Tus fichas'; // spec §7.2.4
  static String mrYourTokens(List<int> tokens) =>
      '$mrYourTokensLabel · ${tokens.map(groupThousands).join(' · ')}'; // spec §7.2.4
  static const mrOfflineOnlyOwn = 'Sin conexión. Solo puedes dar fichas que ya tienes.'; // spec §7.2.5
  static const mrMeltAsk = '¿Cuánto quieres pasar a tu wallet?'; // spec §7.2.5
  static const mrPayLn = 'Pagar'; // spec §7.2.5
  static String mrSendTokensTitle(int sats) => 'Enviar fichas · ${UiStrings.sats(sats)}'; // spec §7.2.5
  static const mrPaste = 'Pegar'; // spec §7.2.4
  static const mrFootnote = 'Los sats de tus fichas los guarda la mint hasta que los pasas a tu wallet.'; // spec §7.2
  static String mrBalance(String mint, int sats) => '$mint · ${UiStrings.sats(sats)}'; // spec §7.2
  static const mrAmount = 'Importe (sats)'; // REVISAR
  static const mrCreateInvoice = 'Crear factura'; // spec §7.2 (como en Naranjita)
  static const mrPayThis = 'Paga esta factura'; // spec §4.2, paso 10
  static String mrReceived(int sats) => 'Fichas recibidas · ${UiStrings.sats(sats)}'; // spec §7.2
  static String mrQuote(int amount, int fee) =>
      'Para pasar ${groupThousands(amount)} en fichas, la comisión será de unos ${groupThousands(fee)}. '
      'Pide ${groupThousands(amount - fee)}.'; // schema §6
  static const mrPasteInvoice = 'Pegar factura'; // spec §7.2
  static String mrMeltSummary(int amount, int fee, int out) =>
      '${UiStrings.sats(amount)} · Comisión ${groupThousands(fee)} · Salen ${groupThousands(out)} en fichas'; // spec §7.2.5
  static const mrPaying = 'Pagando por Lightning…'; // schema §6
  static const mrPaid = 'Pagado'; // schema §6
  static String mrNoExact(int amount, int give) =>
      'No tienes fichas para ${groupThousands(amount)} exactos. Puedes dar ${groupThousands(give)}.'; // spec §7.2
  static const mrOfflineWarning = 'Quien las recibe no puede saber si ya se gastaron hasta tener datos.'; // spec §7.2.5
  static String mrChecking(String mint) => 'Comprobando con $mint…'; // spec §7.2
  static String mrRedeemed(int sats) => '${groupThousands(sats)} sats canjeados.'; // schema §12.11
  static const mrSpent = 'Esta ficha ya se gastó.'; // spec §7.2
  static const mrStored = 'Guardada. Sin datos no se puede saber si ya se gastó.'; // spec §7.2
  static String mrNoConnect(String mint) => 'No se puede conectar con $mint.'; // spec §7.4
  static const mrMintDown = 'Mint sin respuesta'; // spec §7.4
  static const mrInstallFirst = 'Instala Marañón para abrir este enlace.'; // schema §7.2
  static const mrVersion = 'Versión 1.0'; // spec §7.2
  static const mrMints = 'Mints'; // REVISAR
  static const mrAbout =
      'Marañón es una wallet del juego Despierta. Sus sats son del Simulador y no tienen valor real.'; // spec §7.2 (REVISAR)
  static const mrFinish = 'Terminar'; // REVISAR (botón de los vales, como en los otros minijuegos)

  // "El sobre" (script.md §12.11.1; specs/05-the-blackout.md §17.5): nombres para el lector de
  // pantalla de las piezas de la mesa. Los avisos del banquero y el botón final salen del guion.
  static const enSlip = 'Papelito con tu secreto';
  static const enEnvelopeOpen = 'Sobre abierto'; // REVISAR: la spec no lo fija (el sobre antes de cerrarlo)
  static const enEnvelope = 'Sobre cerrado';
  static String enEnvelopeStamped(int amount) => 'Sobre sellado · ${groupThousands(amount)}';
  static const enBooth = 'Ventanilla de la caseta';
  static const enBook = 'Cuaderno del banquero';
  static const enPhoto = 'Foto del papelito';
  static const enForged = 'Papelito con un sello falso';

  /// Guiño (script.md §8.5): nombre para el lector de pantalla del cuadrito que se puede tocar.
  static const quoteSpot = 'Un cuadrito en la pared';

  /// Importe impreso en un vale de papel: "500 sats" (encargo IMG-009). REVISAR
  static String voucherAmount(int n) => sats(n);

  /// Nombre accesible de un vale de papel. REVISAR
  static String voucherLabel(String mint, int n) => 'Vale de $mint · ${sats(n)}';

  /// La factura cobrada, en el teléfono de quien cobra (viñeta del capítulo 4, encargo IMG-013). REVISAR
  static String njInvoiceReceived(int n) => 'Recibidos ${sats(n)}';

  /// "Bloque 2 345", título de un bloque en Ver el bloque.
  static String njBlockTitle(int n) => '$njBlock ${groupThousands(n)}';

  /// Saldo y movimientos: "21 000 sats" (spec §7.1 y §7.4).
  static String sats(int n) => n == 1 ? '1 sat' : '${groupThousands(n)} sats';

  /// Para filas estrechas (movimientos de Naranjita): la cifra y "sats" no se separan, así nunca
  /// queda "sats" solo en el renglón de abajo (recorrido de pantallas, 10 dic 2026).
  static String keepUnit(String s) => s.replaceAll(RegExp(r'(?<=\d) (?=sats?\b)'), '\u00A0');

  /// Separador de miles con un espacio que no parte la línea, como en la spec ("21 000").
  static String groupThousands(int n) {
    final s = n.abs().toString();
    final b = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('\u00A0');
      b.write(s[i]);
    }
    return b.toString();
  }

  // Instalar y desinstalar (script.md §2.1, decisión de la persona del 8 dic 2026).
  static const downloading = 'Descargando…';
  static const installingNow = 'Instalando…';
  static const uninstall = 'Desinstalar';
  static const cancel = 'Cancelar';
  static const storeShelf =
      'Apps del barrio'; // Lista de inicio de Apklisto (pedido por la persona, 9 dic 2026). REVISAR
  static const sponsored = 'Anuncio'; // Decisión de la persona (8 dic 2026): la copia sale arriba como anuncio. REVISAR
  static String uninstallQuestion(String app) => '¿Desinstalar $app?';

  /// Versión de una app en la ficha de Apklisto (`phone.store[].version`, spec §13 punto 3).
  static String storeVersion(String v) => 'Versión $v';

  // La libreta de objetivos y "Mis notas". Aprobados (8 dic 2026).
  static const notebook = 'La libreta';

  // El diccionario "Palabras" de Mis notas (T-050, decidido por la persona el 9 dic 2026). Las
  // fichas salen de content/canon/glossary.yaml; aquí solo los textos de la pantalla.
  static const words = 'Palabras';
  static String wordsCount(int n) => n == 1 ? '1 palabra' : '$n palabras';
  static const wordsSearch = 'Buscar una palabra';
  static const wordsClearSearch = 'Limpiar búsqueda';
  static String wordsNone(String q) => 'Ninguna palabra con "$q".';
  static const wordLearnedIn = 'La aprendiste en'; // T-097: ficha de una palabra
  static const wordRelated = 'Palabras relacionadas'; // T-097

  // Aviso y créditos FUERA del teléfono simulado (decisión de la persona, 9 dic 2026): para quien
  // recibe el APK de mano en mano. Nunca dentro de las apps (regla de inmersión).
  /// El aviso (decidido por la persona el 10 dic 2026): como la notificación del Prólogo,
  /// "Despierta, {nombre}."; sin nombre todavía, "Despierta.".
  static String outsideNotice([String? name]) {
    final n = name?.trim() ?? '';
    return n.isEmpty ? 'Despierta.' : 'Despierta, $n.';
  }

  static const understood = 'Entendido';
  static const credits = 'Créditos';
  static const creditsLicense = 'Código con licencia MIT. Contenido bajo CC BY-SA 4.0.';
  static const creditsBy = 'Cuba Bitcoin';
  static const appTitle = 'Despierta';

  /// Título de cada página: "Prólogo: Despierta", "Capítulo 1: Lo que no alcanza".
  static String chapterTitle(int number, String title) => number == 0 ? 'Prólogo: $title' : 'Capítulo $number: $title';

  // Menú de inicio, FUERA del teléfono (specs/menu.md §5, aprobada el 9 dic 2026). Sin género del
  // jugador. Aquí sí se dice "juego" y "partida". Nada de esto entra en el teléfono.
  static const menuContinue = 'Continuar';
  static const menuNewGame = 'Nueva partida';
  static const menuStories = 'Historias';
  static const menuRealApps = 'Apps';
  static const menuButton = 'Menú'; // Nombre accesible del botón de tres rayas de la barra de estado
  static const newGameTitle = '¿Empezar de nuevo?';
  static const newGameBody =
      'Se borra tu partida. Pierdes el capítulo por el que vas, el teléfono del juego, sus mensajes, '
      'sus sats y tus respuestas. No se puede deshacer.';
  static const newGameYes = 'Empezar de nuevo';
  static const deleteGameTitle = '¿Borrar tu partida?';
  static const deleteGameYes = 'Borrar';
  static const seeNotice = 'Ver el aviso otra vez';
  static const deleteGame = 'Borrar la partida';
  // Reiniciar el capítulo (pedido por la persona, 10 dic 2026). REVISAR: pendiente de aprobación.
  static const restartChapter = 'Reiniciar el capítulo';
  static const restartChapterTitle = '¿Reiniciar el capítulo?';
  static const restartChapterBody =
      'Vuelves al principio del capítulo en el que estás. Se pierde lo que hiciste en este capítulo; '
      'lo de los capítulos anteriores se queda.';
  static const restartChapterYes = 'Reiniciar';
  static const storyNotStarted = 'Sin empezar';
  static const storyFinished = 'Terminada';
  static const wordsEmpty = 'Las palabras aparecen a medida que las aprendes.';

  // Etiquetas de Apps de verdad (specs/menu.md §3.8). Términos del glosario: autocustodia,
  // custodia, on-chain, Lightning, ecash.
  static const realAppsDisclaimer =
      'Apps del juego y sus equivalentes reales. No son recomendaciones. Investiga y empieza con poco.';
  static const realAppsTipsTitle = 'Antes de instalar';
  static String realAppsTipsSub(int n) => n == 1 ? '1 consejo de seguridad' : '$n consejos de seguridad';
  static const realAppsGroupBitcoin = 'Bitcoin';
  static const realAppsGroupOther = 'El teléfono';
  static const realAppsInRealLife = 'En la vida real';
  static String realParodies(String app) => 'Parodia de $app';
  static const realLinkFailed = 'No se pudo abrir el enlace.'; // REVISAR: pendiente de aprobación
  static String realInspiredBy(String app) => 'Inspirada en $app';
  static const realCustody = {
    'self': 'Autocustodia',
    'custodial': 'Custodia',
    'noncustodial': 'Sin custodia',
    'depends': 'Custodia · depende',
  };
  static const realLayers = {'onchain': 'On-chain', 'lightning': 'Lightning', 'ecash': 'Ecash'};

  // Mostrón 1.0 (specs/06-the-plaza.md §7.2–§7.9, script.md §2.9): etiquetas cortas como las de la
  // app real de Mostro (capturas del 9 dic 2026, con permiso de su equipo para el diseño) y frases
  // de la spec. Vocabulario del canon: sats, wallet, árbitro.
  static const moStart = 'Empezar';
  static const moTagline = 'Compra y vende sats entre personas.';
  static const moBook = 'Libro';
  static const moTrades = 'Operaciones';
  static const moChat = 'Chat';
  // Pestañas del libro como en Mostro (decisión de la persona, 9 dic 2026; esquema §2.9).
  static const moBuySats = 'Comprar BTC';
  static const moSellSats = 'Vender BTC';
  static String moOrdersCount(int n) => n == 1 ? '1 orden' : '$n órdenes';
  static String moAgo(int min) => 'hace $min min';
  static const moMarketPrice = 'Precio de mercado';
  static const moPremium = 'prima';
  static String moFixed(int sats) => 'Monto fijo · por ${groupThousands(sats)} sats';
  static String moPct(num p) =>
      '${p > 0
          ? '+'
          : p < 0
          ? '−'
          : ''}${p.abs().toStringAsFixed(1).replaceAll('.', ',')} %';

  /// La nota sin la estrella: la estrella la pinta el icono de Material (`star_rounded`).
  static String moStars(num r) => r.toStringAsFixed(1).replaceAll('.', ',');
  static String moReviews(int n) => n == 1 ? '1 calificación' : '$n calificaciones';
  static String moSince(String monthYear) => 'desde $monthYear';
  static const moNew = 'Nuevo';
  static const moNoReviews = 'sin calificaciones';
  static const moMonths = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sept', 'oct', 'nov', 'dic'];
  static const moCreateOrder = 'Crear orden';
  static const moNewOrder = 'Nueva orden';
  static const moHowMuchReceive = 'Cuánto recibes';
  static const moHowMuchPay = 'Cuánto pagas';
  static const moAmountSingle = 'Único';
  static const moAmountRange = 'Rango';
  static const moRangeFixedUnavailable = 'El precio fijo no está disponible para órdenes por rango.';
  static const moRangeHint = 'Usa "Único" para fijar el monto de esta orden.';
  static const moPaymentMethods = 'Métodos de pago';
  static String moSelectedCount(int n) => n == 1 ? '1 seleccionado' : '$n seleccionados';
  static const moPrice = 'Precio';
  static const moPriceMarket = 'Mercado';
  static const moPriceFixed = 'Fijo';
  static const moPremiumTitle = 'Prima';
  static const moExactMarketPrice = '0 % · Precio de mercado exacto';
  static String moPremiumSigned(int pct) => pct > 0
      ? '+$pct %'
      : pct < 0
      ? '−${pct.abs()} %'
      : '0 %';
  static String moPremiumOver(int pct, {required bool sell}) =>
      '${sell ? 'Vendes' : 'Compras'} $pct % sobre el precio de mercado';
  static String moPremiumUnder(int pct, {required bool sell}) =>
      '${sell ? 'Vendes' : 'Compras'} $pct % bajo el precio de mercado';
  static const moSatsYouSell = 'SATS QUE VENDES';
  static const moSatsYouBuy = 'SATS QUE COMPRAS';
  static const moFixedNote = 'A precio fijo la orden no sigue al mercado. El monto en sats queda tal cual lo escribes.';
  static String moCreateSummary({
    required bool sell,
    required int sats,
    required String cup,
    required String method,
    int? premium,
  }) {
    final verb = sell ? 'Vendes' : 'Compras';
    final asset = sats > 0 ? UiStrings.sats(sats) : 'BTC';
    final prem = premium != null && premium != 0 ? ' (${moPremiumSigned(premium)})' : '';
    return '$verb $asset por $cup$prem · $method · activa 24\u00A0h';
  }

  static const moCreateSummaryEmpty = 'Escribe un monto y verás aquí cómo queda la orden.';
  // La tarjeta de la orden propia en el Libro: publicada (`pending`) y tomada (`waiting-payment`).
  static const moYourOrderWaiting = 'Tu orden · Esperando';
  static const moYourOrderTaken = 'Tu orden · Tomada';
  static const moCopyInvoice = 'Copiar factura';
  static const moInvoiceCopied = '✓ Factura copiada';
  static const njHoldNote =
      'Es una factura retenida. Los sats quedan retenidos en tu wallet hasta que liberes en Mostrón o se cancele la operación.';
  // "+" fuera de `create_order`: el formulario funciona, pero la orden no se publica (esquema §2.9,
  // "propuesta"). REVISAR
  static const moPublishNotNow = 'Ahora no puedes publicar una orden.';
  static const moYouBuy = 'Compras sats';
  static const moYouSell = 'Vendes sats';
  static const moYouPay = 'Pagas';
  static const moYouGet = 'Recibes';
  static const moYouGive = 'Entregas';
  static const moPayWith = 'Pagas con';
  static const moPaidWith = 'Te pagan con';
  static const moSeller = 'Vendedor';
  static const moBuyer = 'Comprador';
  // Bloquear tus sats: el alias llega después de pagar la factura retenida, con el chat, como en
  // Mostro (spec 06 §16, aprobado el 10 dic 2026).
  static const moUnknown = 'Desconocido';
  // "Elige tu nodo" (guion del cap. 6, `mostron.node_picker`; como la app real de Mostro v2).
  static const moNodesTitle = 'Elige tu nodo';
  static const moTrusted = 'De confianza';
  static const moUseNode = 'Usar este nodo';
  static const moAddNode = 'Agregar nodo propio';
  static const moPubKey = 'Clave pública';
  static const moNodeName = 'Nombre';
  static String moConnecting(String node) => 'Conectando con $node…';
  static const moInUse = 'En uso';
  static const moTakeNote = 'Al tomarla, quien vende bloquea los sats. Solo pagas cuando estén bloqueados.';
  static const moTake = 'Tomar orden';
  static const moReceiveTitle = 'Recibir tus sats';
  static String moReceive(int sats, int fee) =>
      'Vas a recibir ${groupThousands(sats)} sats (${groupThousands(sats + fee)} menos $fee de comisión). '
      'Pega una factura por ese importe.';
  static String moReceiveWithAddress(int sats, int fee) =>
      'Vas a recibir ${groupThousands(sats)} sats (${groupThousands(sats + fee)} menos $fee de comisión). '
      'Pega una factura o tu dirección Lightning.';
  static const moPasteHere = 'PEGA TU FACTURA AQUÍ';
  static const moPasteHereOrAddress = 'Pega una factura o tu dirección Lightning.';
  static const moPaste = 'Pegar';
  static String moInvoiceOk(int sats) => '✓ Factura válida · ${groupThousands(sats)} sats';
  static const moSendInvoice = 'Enviar factura';
  static const moCancelTrade = 'Cancelar operación';
  static const moWaitSellerLock = 'Esperando a que quien vende bloquee los sats…';
  static const moNoChatYet = 'Todavía no hay chat. Se abre cuando los sats estén bloqueados.';
  static String moSendFiat(String cup) => 'Envía $cup a quien vende';
  static const moLockedBuy = 'Los sats están bloqueados. Ya puedes enviar el pago.';
  static const moFiatSent = 'Fiat enviado'; // Como en Mostro (esquema §6, `fiat_sent`)
  static const moWaitRelease = 'Esperando a que quien vende libere tus sats.';
  static const moCompleted = 'Operación completada.';
  // Calificar (esquema §6, `rate`).
  static String moRateTitle(String alias) => 'Califica a $alias';
  static const moRateWhy = 'Tu calificación se suma a su reputación. Así otras personas saben con quién tratan.';
  static const moSendRating = 'Enviar calificación';
  static String moRated(String alias, int n) => 'Calificaste a $alias con $n';
  static const moSell = 'Vender';
  static const moBuy = 'Comprar';
  static const moFixedSats = 'Monto fijo en sats';
  static String moYouReceive(String cup) => 'Recibes $cup';
  static const moMethod = 'Método de pago';
  static const moPublish = 'Publicar orden';
  static const moYourSellOrder = 'Tu orden de venta';
  static const moWaitTaker = 'Esperando a que alguien tome tu orden.';
  static const moWaitBuyerInvoice = 'Esperando la factura de quien compra…';
  static const moLockTitle = 'Bloquear tus sats';
  static const moToPay = 'A pagar';
  static String moFeeIncluded(int fee) => 'Incluye $fee sats de comisión.';
  static const moLockNote = 'Los sats quedan retenidos en tu wallet hasta que liberes o se cancele la operación.';
  static String moWaitBuyerFiat(String cup) => 'Esperando a que quien compra envíe $cup.';
  static const moPassData = 'Pásale tus datos de TuZona por el chat.';
  static const moLockedSell = 'Tus sats están bloqueados.';
  static String moConfirmFiat(String cup) => 'Confirma que recibiste $cup.';
  // Confirmar y liberar (o Fiat enviado) antes de que el guion lo pida: Mostrón no lo hace y avisa.
  // Propuesta del motor. REVISAR
  static const moReleaseNotYet = 'Antes de liberar, comprueba en tu banco que te llegaron los pesos.';
  static const moFiatSentNotYet = 'Primero envía los pesos desde tu banco.';
  static const moCheckBank = 'Revisa tu cuenta de TuZona antes de liberar. Liberar no se puede deshacer.';
  static const moRelease = 'Confirmar y liberar sats';
  static const moReleaseTitle = '¿Liberar los sats?';
  static const moReleaseBody = 'No se puede deshacer. Libera solo si el dinero ya está en tu cuenta.';
  static const moReleaseYes = 'Sí, liberar';
  static const moBackBtn = 'Volver';
  static const moReleasing = 'Liberando…';
  static const moCancel = 'Cancelar';
  static const moOpenDispute = 'Abrir disputa';
  static const moCancelTitle = '¿Cancelar operación?';
  static const moCancelBody = 'La operación aún no ha comenzado. Se cancela sin que la otra parte lo acepte.';
  static const moCancelYes = 'Sí, cancelar';
  static const moCancelLockedBody = 'Los sats ya están bloqueados. Para cancelar, la otra parte tiene que aceptarlo.';
  // Como la app real ("¿Seguro que quieres abrir una disputa?…"), con árbitro. REVISAR: pendiente de aprobación.
  static const moDisputeTitle = '¿Abrir una disputa?';
  static const moDisputeBody =
      'Un árbitro del nodo decidirá a quién van los sats bloqueados. Una vez abierta, la disputa no se puede retirar.';
  static const moYes = 'Sí';
  static const moNo = 'No';
  // La espera de la disputa (`labels.waiting`, script.md §12.13), si el guion no la trae.
  static const moWaitArbiter = 'Esperando a que se asigne un árbitro.';
  static const moInDispute = 'Los sats siguen bloqueados. Un árbitro revisará el caso.';
  static const moCanceledAdmin = 'Cancelada por el árbitro';
  static const moDisputeWon = 'Disputa resuelta a tu favor.';
  static const moSatsStay = 'Tus sats siguen en tu wallet.';
  static String moMarked(String alias) => '$alias marcó "Fiat enviado".';
  static const moYourTrade = 'Tu operación';
  static const moNeedAction = 'Requieren tu acción';
  static const moInProgress = 'En curso';
  static const moClosed = 'Cerradas';
  static const moMessages = 'Mensajes';
  static const moDisputes = 'Disputas';
  static const moWriteHint = 'Escribe un mensaje…';
  static const moChatEmpty =
      'Aún no hay chats. Cada operación tiene el suyo, y se abre cuando los sats están bloqueados.';
  static const moViewTrade = 'Ver operación';
  static String moChatWith(String alias) => 'Estás chateando con $alias';
  static String moBuyingCtx(int sats) => 'Le compras ${groupThousands(sats)} sats';
  static String moSellingCtx(int sats) => 'Le vendes ${groupThousands(sats)} sats';
  static const moNode = 'Nodo';
  static const moAbout = 'Acerca de';
  static const moAboutText =
      'Mostrón es una app del juego Despierta que imita a Mostro, una app real de código abierto para '
      'comprar y vender bitcoin entre personas, con permiso de su equipo. No usa su código ni sus dibujos. '
      'Sus sats son del Simulador y no tienen valor real.'; // spec §7.9 (texto del motor)
  static const moVersion = 'Versión 1.0';
  // Chips de estado (spec §7.5).
  static const moChipYourTurn = 'TE TOCA';
  static const moChipWaiting = 'ESPERANDO';
  static const moChipActive = 'ACTIVA';
  static const moChipDispute = 'DISPUTA';
  static const moChipClosed = 'CERRADA';
  // Verbos de "Requieren tu acción" (spec §7.5).
  static const moVerbInvoice = 'Agregar factura';
  static const moVerbLock = 'Bloquear sats';
  static const moVerbPay = 'Enviar pago';
  static const moVerbRelease = 'Liberar sats';
  static const moVerbRate = 'Calificar';
  // Estados en pantalla (spec §7.5).
  static const moStatus = {
    'pending': 'Publicada',
    'waiting-buyer-invoice': 'Esperando factura',
    'waiting-payment': 'Esperando bloqueo',
    'active': 'Activa',
    'fiat-sent': 'Pago enviado',
    'settled-hold-invoice': 'Pago en camino',
    'success': 'Completada',
    'canceled': 'Cancelada',
    'cooperatively-canceled': 'Cancelada de mutuo acuerdo',
    'canceled-by-admin': 'Cancelada por el árbitro',
    'settled-by-admin': 'Resuelta por el árbitro',
    'dispute': 'En disputa',
    'expired': 'Expirada',
  };
  // Línea de tiempo (spec §7.5).
  static const moStepsBuy = [
    'Orden tomada',
    'Quien vende bloquea los sats',
    'Envías el pago',
    'Quien vende libera tus sats',
    'Recibes tus sats',
    'Calificas',
  ];
  static const moStepsSell = [
    'Orden tomada',
    'Bloqueas los sats',
    'Quien compra envía el pago',
    'Confirmas y liberas',
    'Calificas',
  ];
  // Los alias (spec §7.11, decidido el 9 dic 2026).
  static const moAliasLine = 'Mostrón pone este nombre al azar en cada operación. No es el nombre de nadie.';
  static const moAliasTitle = 'Sobre este nombre';
  static const moAliasBody =
      'Este nombre lo genera Mostrón automáticamente para esta operación. No es el nombre de nadie ni dice '
      'quién es. En la siguiente, la misma persona tendrá otro. Lo que sí la acompaña es su reputación. '
      'Mírala para saber con quién tratas.';
  static const moArbiter = 'Árbitro';
  static const moAttach = 'Adjuntar';
  // Botón (icono de una llave) en la cabecera de la disputa, antes de compartir la clave del chat (script.md §12.13).
  static const moShareKey = 'Compartir la clave del chat con el árbitro';
  static const moSendMsg = 'Enviar';

  static const appNames = {
    'teveotodus': 'TeVeoTodus',
    'susurro': 'Susurro',
    'tuzona': 'TuZona',
    'apklisto': 'Apklisto',
    'settings': settings,
    'naranjita': 'Naranjita',
    'maranon': 'Marañón',
    'mostron': 'Mostrón', // specs/06-the-plaza.md §7
    'notes': 'Mis notas', // Aprobado (8 dic 2026): la libreta de objetivos
    'messages': 'Mensajes', // script.md §2.11
    'browser': 'Balsa', // script.md §2.10 (nombre decidido el 10 dic 2026)
  };

  // --- Capítulo 7 (script.md §2.9.7 a §2.16, §7.4, §12.14 y §12.15) ---------------------------
  // Los que fija el esquema van tal cual; los demás son etiquetas cortas de interfaz, pendientes
  // de revisión.

  // Balsa (§2.10).
  static const webNotFound = 'No se puede abrir esta página.'; // §2.10
  static const webSecure = 'Conexión cifrada'; // REVISAR: lector de pantalla del candado
  static const webAddressHint = 'Escribe una dirección'; // REVISAR
  static const webField = 'Palabra'; // REVISAR: lector de pantalla de cada casilla
  static const chatsEmpty = 'Sin mensajes'; // REVISAR: lista vacía de Mensajes (§2.11, antes del capítulo 7)
  static const webOffline = 'Sin conexión.'; // §2.10: Balsa sin datos (network: offline)
  static String webVersion(String v) => 'Versión $v'; // §2.10.1: bloque `version`, la publicada
  static const website = 'Sitio web'; // §2.10

  // Mensajes (§2.11): de solo lectura.

  // Bluetooth (§2.12).
  static String btOffer(String from, String file) => '$from quiere enviarte el archivo $file'; // §2.12
  static const btAccept = 'Aceptar'; // §2.12
  static const btRefuse = 'Rechazar'; // §2.12
  static const btReceiving = 'Recibiendo…'; // REVISAR
  static String btReceived(String file) => 'Archivo recibido · $file'; // §2.12

  // Ajustes › Seguridad › Bloqueo de pantalla (§2.14).
  static const security = 'Seguridad'; // §2.14
  static const screenLock = 'Bloqueo de pantalla'; // §2.14
  static const lockNone = 'Ninguno'; // §2.14
  static const lockPin = 'PIN'; // §2.14
  static const pinRepeat = 'Repítelo'; // §2.14
  static const pinNew = 'Elige un PIN'; // REVISAR
  static const pinEnter = 'Escribe tu PIN'; // REVISAR: al empezar un capítulo
  static const pinKey = 'Tecla'; // REVISAR: lector de pantalla de las teclas en blanco

  // TeVeoTodus (§6 y §7.4).
  static const forwarded = 'Reenviado'; // §7.4
  static String joinedViaLink(String number) => '$number se unió con el enlace de invitación.'; // §7.4
  static String voiceCall(int seconds) =>
      'Llamada de voz · ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}'; // §7.4
  static const blockMenu = 'Bloquear'; // §6
  static String blockAsk(String name) => '¿Bloquear a $name? No podrá escribirte ni llamarte.'; // §6
  static const blocked = 'Bloqueaste a este contacto.'; // §6
  static const call = 'Llamar'; // §6
  static const hangUp = 'Colgar'; // §6
  static const callNow = 'No contesta.'; // REVISAR: Llamar cuando la historia no lo pide
  static const contacts = 'Contactos'; // REVISAR
  static const message = 'Mensaje'; // REVISAR: botón de la ficha de un contacto
  static const moreOptions = 'Más opciones'; // REVISAR: lector de pantalla de los tres puntos
  static const hookMark = 'Marcado con un anzuelo'; // Lector de pantalla del anzuelo en el avatar
  static const screenshotOf = 'Captura de pantalla'; // REVISAR

  // Mostrón › Chat › Disputas (§2.9.7).
  static const moDisputesCard =
      'Solo el árbitro de este chat resuelve tu disputa. No cobra, no te pide tus palabras y no te '
      'escribe por otra app. La clave del chat se da solo con el botón de la disputa. Si alguien te '
      'escribe sobre tu disputa por fuera de Mostrón, no es de Mostrón.'; // §2.9.7

  // "Los anzuelos" (§12.14).
  static const hookLabels = {
    'rush': 'Prisa',
    'impersonates': 'Se hace pasar por alguien',
    'asks_payment': 'Te pide pagar',
    'asks_words': 'Te pide tus palabras',
    'link_or_file': 'Enlace o archivo',
    'promises_gift': 'Promete regalos o ganancias',
    'blocks_check': 'No quiere que compruebes',
    'knows_your_story': 'Sabe lo que contaste',
    'doesnt_add_up': 'No cuadra',
  };
  static const compareHistory = 'Comparar con mi Historial'; // §2.15
  static const tzDate = 'Fecha'; // REVISAR: Comparar
  static const tzTime = 'Hora'; // REVISAR: la hora del comprobante, aparte de la fecha, en Comparar
  static String yourCard(String card) => 'Tu tarjeta · $card'; // §12.14
  static const closePhoto = 'Cerrar'; // REVISAR
  static String hooksCount(int n, int need) => '$n de $need';
  static String hooksCountSpoken(int n, int need) => '$n anzuelos de $need';
  // La franja de "Los anzuelos" en Comparar y en Decidir, si el guion no trae `labels.compare`/`labels.choose`.
  static const hooksStripCompare = 'Abre el comprobante y compáralo con tu Historial.';
  static const hooksStripChoose = '¿Qué haces?';
  static const hooksCloseHint = 'Toca la X para volver.'; // En la foto del comprobante, con Comparar hecho

  // "El sello" (§12.15).
  static const fileDetails = 'Detalles del archivo'; // §12.15
  static const fileOrigin = 'De dónde viene'; // §12.15
  static String fileOriginBluetooth(String from) => 'Bluetooth · teléfono de $from'; // §12.15
  static const filePublisher = 'Publicado por'; // §12.15
  static const fileNoPublisher = '(no consta)'; // §12.15
  static const fileSeal = 'Sello'; // §12.15
  static const fileInstall = 'Instalar'; // §12.15
  static const fileDelete = 'Borrar'; // §12.15
  static String fileDeleteAsk(String file) => '¿Borrar $file?'; // §12.15
  static const unknownApps =
      'Por tu seguridad, tu teléfono no puede instalar apps desconocidas de esta fuente. Puedes cambiarlo en Ajustes.'; // §12.15
  static const files = 'Archivos'; // REVISAR
  static const filesEmpty = 'No hay archivos.'; // REVISAR
  static const compareSeals = 'Comparar'; // §12.15
  static String testPhoneOf(String guide) => 'El teléfono viejo de $guide';
  static const homeScreen = 'Inicio'; // REVISAR
  static const finish = 'Terminar'; // §12.15

  // --- Capítulo 8 (specs/08-the-fortress.md §9.6, §9.7 y §15) ----------------------------------

  // Balsa: Buscar y nuevos bloques web (§9.6 y §9.7).
  static const webSearchHint = 'Buscar en Balsa'; // REVISAR
  static const webSearchButton = 'Buscar'; // §9.7
  static const webSearchResults = 'Resultados'; // REVISAR
  static String webPriceUsd(int usd) => '$usd USD'; // §9.7
  static String webApproxCup(int cup) => '≈ ${groupThousands(cup)} CUP al cambio de hoy'; // §9.7
  static const webShipping = 'Envío'; // §9.7
  static const webShippingPick = 'Envío: elige tu país'; // §4.1
  static const webShippingCountryCuba = 'Cuba'; // §4.1
  static const webShippingNoCuba = 'No enviamos a tu país.'; // §4.1 y §9.7
  static const webBuy = 'Comprar'; // §9.7
  static const webBoardsTitle = 'Placas que sirven'; // §9.7
  static String webBoardPrice(int usd) => 'unos $usd USD'; // §4.2 y §9.7
  static const webLimitsTitle = 'Lo que no hace'; // §9.7

  // La Cola, explorador de bloques y mempool (§9.6).
  static const webMempoolTitle = 'La cola'; // §9.6
  static String webMempoolNextBlock(int satVb) => 'Para entrar en el próximo bloque: desde $satVb sat/vB.'; // §9.6
  static const webMempoolWaitingFew = 'Pagos esperando: pocos'; // §9.6
  static const webMempoolWaitingMany = 'Pagos esperando: muchos'; // §9.6
  static const webMempoolCutoff = 'Próximo bloque'; // REVISAR: raya de corte en La Cola
  static const webRecentBlocksTitle = 'Últimos bloques'; // §9.6
  static String webBlockNumber(int height) => 'Bloque ${groupThousands(height)}'; // REVISAR
  static const webBlockWithoutTx = 'Sin tu pago'; // REVISAR
  static const webBlockWithTx = 'Con tu pago'; // REVISAR
  static const webYourTxTitle = 'Tu pago'; // §9.6
  static String webYourTxPending(int satVb, bool manyAhead) => manyAhead
      ? 'En la cola · ofrece $satVb sat/vB · Delante tiene muchos que ofrecen más.'
      : 'En la cola · ofrece $satVb sat/vB · Entra pronto.'; // §9.6
  static String webYourTxConfirmed(int block, int confs) => confs == 1
      ? 'En el bloque ${groupThousands(block)} · 1 confirmación'
      : 'En el bloque ${groupThousands(block)} · $confs confirmaciones'; // §9.6

  // Naranjita 1.5: enviar por la cadena, comisiones dinámicas, Acelerar y hardware wallet
  // (specs/08-the-fortress.md §9).
  static const njSendChainSub = 'Por la cadena, a una dirección.'; // §9.2
  static const njOnchainTo = 'A quién'; // §9.2
  static const njOnchainAmount = 'Importe (sats)'; // §9.2
  static const njOnchainSource = 'Sale de'; // §9.2
  static const njOnchainFee = 'Comisión'; // §9.2
  static const njOnchainSwapLine = 'El nodo de Naranjita lo manda por la cadena. Tú se lo pagas por Lightning.'; // §9.2
  static const njOnchainViewQueue = 'Ver la cola'; // §9.2
  static const njOnchainViewInQueue = 'Ver en La Cola'; // §9.3
  static const njOnchainSummary = 'Resumen'; // §9.2
  static const njOnchainTotal = 'Total'; // §9.2
  static const njOnchainChange = 'Cambio (vuelve a tu cajita)'; // §7.1 y §9.3
  static const njOnchainSent = 'Enviado'; // §9.2
  static const njOnchainReceiving = 'Recibiendo'; // §9.3
  static String njOnchainFeeLine(int feeSats) => 'comisión ${groupThousands(feeSats)}'; // §9.2
  static String njOnchainFeeDetail(int rate, int sats) => '$rate sat/vB (${groupThousands(sats)} sats)'; // §9.3
  static String njSatVb(int rate) => '$rate sat/vB'; // §9.2
  static const njPendingWaitBlock = 'Pendiente · esperando un bloque'; // §9.3
  static const njAccelerate = 'Acelerar'; // §9.3
  static const njAccelerateTitle = 'Acelerar el pago'; // §9.3
  static const njAccelerateReplaces = 'Sustituye a tu pago pendiente.'; // §9.3
  static const njAccelerateNodeNote = 'Este pago lo manda el nodo de Naranjita.'; // §9.3
  static const njFeeLabelCalm = {
    'low': 'hoy hay poca cola, entra pronto',
    'normal': 'entra pronto',
    'high': 'en el próximo bloque',
  };
  static const njFeeLabelFull = {
    'low': 'puede tardar horas',
    'normal': 'en el próximo bloque o el siguiente',
    'high': 'en el próximo bloque',
  };

  // Hardware wallet en Naranjita 1.5 (§9.4 y §9.5).
  static const njHwSection = 'Hardware wallet'; // §9.5
  static const njHwAdd = 'Añadir'; // §9.4
  static const njHwRemove = 'Quitar'; // §9.5
  static const njHwWatchOnly = 'firma externa'; // §9.4
  static String njHwPendingCount(int n) => n == 1 ? '1 pago pendiente' : '$n pagos pendientes'; // §9.4
  static const njHwConnectCable = 'Conecta tu hardware wallet con el cable.'; // §9.4
  static const njHwNameAsk = '¿Cómo la llamas?'; // §9.4
  static const njHwSave = 'Guardar'; // §9.4
  static const njHwCheckAlso = 'Compruébala también en la cajita.'; // §9.4
  static const njHwViewOnDevice = 'Ver en la cajita'; // §9.4
  static const njHwSignWithDevice = 'Firmar con la cajita'; // §9.3 y §9.4
  static const njHwLookAtDevice = 'Mira tu hardware wallet.'; // §7.1
  static const njHwSigReceived = 'Firma recibida.'; // §7.1
  static const njHwAskingServer = 'Preguntando al servidor de la cajita…'; // §9.4
  static const njHwServerDown = 'El servidor de la cajita no contesta.'; // §9.4
  static const njHwMatchOk = 'Es tu Cajita.'; // §9.4
  static const njHwMatchWrong = 'Esta no es tu Cajita. 0 sats. ¿Escribiste bien la contraseña extra?'; // §9.4
  static const njHwVerified = 'Dirección comprobada en la cajita.'; // §4.3
  static const njHwNoMoves = 'Sin movimientos todavía.';
  static const njHwDiyTitle = 'Placa casera';
  static const njHwDiyBody =
      'Esta cajita no trae sello de fábrica. Solo sigue si tú o alguien de confianza instaló su programa.';
  static const njHwDiyContinue = 'Seguir como placa casera';

  // La cajita: pantallas, menús y botones (specs/08-the-fortress.md §8.1 y §8.2).
  static const cjBrand = 'Llavecita'; // §8.1 (solo al encender)
  static const cjVersion = 'v1.0'; // §8.1
  static const cjCableConnect = 'Conectar el cable'; // §5.1
  static const cjCableUnplug = 'Desenchufar el cable'; // §4.7
  static const cjBtnUp = 'Arriba'; // §8.1
  static const cjBtnDown = 'Abajo'; // §8.1
  static const cjBtnBoth = 'Los dos'; // §8.1
  static const cjConfigure = 'Configurar'; // §8.2
  static const cjOptions = 'Opciones'; // §8.2
  static const cjConnect = 'Conectar'; // §8.2
  static const cjSession = 'Sesión'; // §8.2
  static const cjExit = 'Salir'; // §8.2
  static const cjPowerOff = 'Apagar'; // §8.2
  static const cjConnectPrompt = 'Abre tu app de wallet. Si hace falta, te pedirá conectar por el cable.'; // §8.2
  static const cjTemporary = 'Sin guardar'; // §8.2
  static const cjPassphrase = 'Contraseña extra'; // §8.2
  static const cjDevice = 'Dispositivo'; // §8.2
  static const cjWallet = 'Wallet'; // §8.2
  static const cjSecurity = 'Seguridad'; // §8.2
  static const cjSettings = 'Ajustes'; // §8.2
  static const cjReset = 'Restablecer'; // §8.2
  static const cjInfo = 'Información'; // §8.2
  static const cjInfoBody =
      'Aparato del juego. No escribas aquí las palabras ni la contraseña extra de una wallet real.'; // §8.2
  static const cjFrequency = 'Frecuencia'; // §8.2
  static const cjMethod = 'Método'; // §8.2
  static const cjDisabled = 'Desactivada'; // §8.2
  static const cjAlways = 'Siempre'; // §8.2
  static const cjManual = 'A mano'; // §8.2
  static const cjBegin = 'Empezar'; // §8.2
  static const cjAdvanced = 'Avanzado'; // §8.2
  static const cjCreateNew = 'Crear wallet nueva'; // §8.2
  static const cjRecover = 'Recuperar wallet'; // §8.2
  static const cjWords12 = '12 palabras'; // §8.2
  static const cjWords24 = '24 palabras'; // §8.2
  static const cjWordsNotice = 'Estas palabras son tu wallet. Guárdalas protegidas y sin conexión.'; // §8.2
  static const cjPrevious = 'Anterior'; // §8.2
  static const cjNext = 'Siguiente'; // §8.2
  static const cjCheck = 'Comprobar'; // §8.2
  static String cjWordsRange(int from, int to) => 'Palabras $from a $to'; // §8.2
  static String cjConfirmWord(int n) => 'Confirma la palabra $n'; // §8.2
  static const cjVerifyWrong = 'Incorrecto. Mira tus palabras y vuelve a intentarlo.'; // §5.1
  static String cjWriteWord(int n) => 'Escribe la palabra $n'; // §8.2
  static String cjPickWord(int n) => 'Elige la palabra $n'; // §8.2
  static const cjDelete = 'Borrar'; // §8.2
  static const cjPassphraseWrite = 'Escribe tu contraseña extra'; // §8.2
  static const cjPassphraseConfirm = 'Confirma la contraseña extra'; // §8.2
  static const cjPassphraseMin = 'Mínimo 8 letras.'; // §8.3
  static const cjPassphraseInSeed = 'Esa ya está en tu chapa. Inventa otra.'; // §8.3
  static const cjPinNew = 'PIN nuevo'; // §8.2
  static const cjPinRepeat = 'Repite el PIN'; // §8.2
  static const cjPinUnlock = 'Abrir la cajita'; // §8.2
  static const cjPinSaving = 'Guardando el PIN…'; // §8.2
  static const cjPinChecking = 'Comprobando…'; // §8.2
  static const cjPinRetrying = 'Reintentando…'; // §4.7
  static const cjServerErrorAsk = 'Error de red. No se pudo hablar con el servidor. ¿Reintentar?'; // §8.2
  static const cjServerFailed = 'Error de red o del servidor.'; // §8.2
  static const cjTempAsk = '¿Entrar sin guardar, con tus palabras?'; // §8.2
  static const cjHowToWrite = 'Cómo escribirlas'; // §8.2
  static const cjByWord = 'Palabra'; // §8.2
  static const cjByNumber = 'Número'; // §8.2
  static const cjCheckAddress = 'Comprueba la dirección'; // §8.2
  static String cjSendingTo(int sats) => 'Envías ${groupThousands(sats)} sats a'; // §8.2
  static const cjSignOutputCount = 'Salida 1/1';
  static const cjNoUnplugBeforePin =
      'Todavía no está guardada. No quites el cable hasta poner el PIN en Naranjita.';
  static const cjSignPayment = 'Firmar el pago'; // §8.2
  static String cjFeeSats(int sats) => 'Comisión ${groupThousands(sats)} sats'; // §8.2
  static const cjResetWarn = '¿Borrar el PIN y la wallet de esta cajita? No se puede deshacer.'; // §8.2
  static String cjResetConfirmCode(String code) => 'Para confirmar, escribe $code'; // §8.2
  static const cjActiveNotToday = 'Eso no hace falta hoy.'; // §8.2

  // Minijuegos del capítulo 8 ("Fortaleza", specs/08-the-fortress.md §5–7 y §14).
  static const cjPhoneFaceDown = 'Teléfono boca abajo'; // §5.1
  static const signYourAddress = 'Tu dirección de Naranjita'; // §7.1
  static const signTrapAddress = 'Dirección en la cajita de pruebas'; // §7.1
  static const signVerb = 'Firmar'; // §7.1
  static const signLookAtPaper = 'Miro el papel'; // §7.2
  static String cjPlateWordRef(int n) => 'Tu chapa · palabra $n';
  static const cjPaperRef = 'Tu papel';
  static const cjTouchWordHint = 'Escribe las primeras letras y elige la palabra.';
  static const signWrongPassphrase =
      'Esa contraseña abre otra cuenta (otra huella). Mira tu papel e inténtalo de nuevo.';
  static const signRetryUnlock = 'Intentar de nuevo';

  // Chuleta rápida de la cajita en Mis notas (disponible desde el capítulo 8).
  static const notesCajitaGuideTitle = 'Guía rápida de la cajita';
  static const notesCajitaGuideSubtitle = '6 pasos para usar almacenamiento en frío';
  static const notesCajitaGuideIntro =
      'La idea de la cajita es muy sencilla: que tus 12 palabras nazcan dentro y nunca toquen internet. Así tus bitcoin están seguros. A eso se le llama almacenamiento en frío.';
  static const notesCajitaGuideFlow = 'App (prepara y envía)  ← cable →  Cajita (verifica y firma)';
  static const notesCajitaGuideSteps = <(String, String)>[
    (
      '1. Encender y crear',
      'Conecta la cajita por cable USB-C a tu teléfono o computadora. Anota tus 12 palabras de 4 en 4 en papel o metal. No quites el cable ni toques el botón de reiniciar hasta poner el PIN.',
    ),
    (
      '2. Conectar y poner PIN',
      'Abre tu app y conecta por cable. Si avisa que es una placa casera, sigue solo si tú comprobaste su programa. Crea un PIN de 6 cifras. Tres fallos borran lo guardado, pero no rompen la cajita.',
    ),
    (
      '3. Recibir',
      'Pide una dirección nueva cada vez y compruébala en la pantalla de la cajita antes de compartirla.',
    ),
    (
      '4. Enviar',
      'Revisa cada salida (por ejemplo, Salida 1/1), la dirección, el importe y la comisión en la pantalla de la cajita antes de aprobar. Nunca firmes sin mirar su pantalla.',
    ),
    (
      '5. Solo mirar',
      'Sin el cable puedes ver tu saldo y crear direcciones para recibir, pero nunca gastar.',
    ),
    (
      '6. Sin internet o al recuperar',
      'Si no hay conexión para el PIN, entra en Sin guardar con tus 12 palabras y tu contraseña extra. Al desenchufar, lo olvida todo.',
    ),
  ];
  static const tempRetryPassphrase = 'Volver a escribirla'; // §7.2
  static String mempoolLines(int used, int total) => 'Líneas $used de $total'; // §14
  static String mempoolReward(int got, int goal) => 'Premio $got / $goal'; // §14
  static String mempoolPerLine(String who, double rate) =>
      '$who · ${rate == rate.roundToDouble() ? '${rate.round()}' : rate.toStringAsFixed(1).replaceAll('.', ',')} por línea'; // §14
  static String mempoolSlipMeta(int lines, int offer, String perLine) =>
      '${lines == 1 ? '1 línea' : '$lines líneas'} · ofrece $offer ($perLine por línea)'; // §14
  static String mempoolOfferChoice(int offer) => 'Ofrecer $offer por línea'; // §14
  static const mempoolR2Ok = 'Entraste en la próxima página.'; // §14
  static String mempoolYourSlip(int offer) => 'Tu pago · 1 línea · ofrece $offer ($offer por línea)'; // §14
  static const mempoolBumpOffer = 'Subir la oferta'; // §14
  static const mempoolHintButton = 'Pista';
  static String mempoolFullLowGoal(int lines, int got) =>
      'Llenaste las $lines líneas con $got sats. Toca alguno que pague poco por línea para sacarlo y mete uno que pague más.';
  static String mempoolHintLowest(String who, String perLine) =>
      'Elige los que más pagan por línea, no los que mandan más sats. Ahora $who solo paga $perLine por línea: tócalo para sacarlo.';
  static const mempoolHintGeneral = 'Elige los que más pagan por línea, no los que mandan más sats.';
  static const mempoolTapToRemove = 'Sacar';
  static const mempoolBlockReady = '¡Bloque listo!';
  static String mempoolRateBadge(String rate) => '$rate / línea';
  static const njHwSignNote = 'Para enviar desde aquí hace falta firmar con la cajita.';
  static const njViewMempool = 'Ver la cola (mempool)';
  static const webMempoolNextBlockLabel = 'Próximo bloque';
  static const njSwap = 'Cambiar';
  static const njSwapTitle = 'Cambiar sats';
  static const njSwapLnToChain = 'Lightning → On-chain';
  static const njSwapChainToLn = 'On-chain → Lightning';
  static const njSwapNote =
      'El nodo de Naranjita cambia tus sats entre Lightning y la cadena. Hoy no cobra comisión por el cambio.';
  static const njSwapNeedMoreOnchain =
      'No te alcanza el saldo On-chain. Cambia primero sats desde Lightning en Cambiar.';
  static const njSwapInsufficient = 'No te alcanza el saldo para ese cambio.';

  // Capítulo 9 ("Faro", specs/09-the-lighthouse.md §6–7).
  static String restoreWordProgress(int n, int total) => 'Palabra $n de $total';
  static String restoreWordRetry(int n) => 'Esa no es la palabra $n. Intenta otra vez.';
  static const restoreRecallHint = 'Hacer memoria';
}
