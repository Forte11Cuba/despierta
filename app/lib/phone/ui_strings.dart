// Textos de la interfaz del teléfono que no salen de un guion.
//
// Solo están aquí los que fija el esquema o la spec (content/schema/script.md, specs/00-prologue.md),
// los que pide el director y los nombres de las apps del canon (content/canon/tone.md). Cualquier
// texto nuevo se pide al director: no se inventa en el código.

abstract final class UiStrings {
  static const skip = 'Saltar'; // script.md §1 "skippable"
  static const retry = 'Reintentar'; // script.md §6
  static const back = 'Atrás'; // script.md §2 y §6
  static const install = 'Instalar'; // script.md §6, spec §3
  static const open = 'Abrir'; // script.md §6, spec §3
  static const developer = 'Desarrollador'; // script.md §2.1 (`publisher`)
  static const addByAlias = 'Añadir por alias'; // script.md §2.2 y §6, spec §4.1
  static const noSuchAlias = 'No hay nadie con ese alias.'; // Informe de revisión de interfaz, 8 dic 2026
  static const messageHint = 'Mensaje…'; // Pedido por el director (T-013): campo decorativo de TeVeoTodus
  static const settings = 'Ajustes'; // spec §3, §4.6 y §7.1

  /// Línea del dólar del indicador: el motor la compone con `rate` (script.md §4).
  static String usdRate(String rate) => '1 USD = $rate CUP';

  /// Batería de la barra de estado y de la pantalla de bloqueo (script.md §2.4).
  static String battery(int percent) => '$percent %';

  // TuZona con el aspecto de la app bancaria en la que se inspira. Pedido por el director (ajustes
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
  static const tzRecipientPhone = 'Móvil del destinatario';
  static const tzDescription = 'Descripción (opcional)';
  static const tzFromCard = 'Tarjeta de origen'; // Etiqueta del selector de tarjeta
  // Números de tarjeta ficticios del motor, de 16 cifras. El formulario los muestra completos
  // (script.md §2.3, cambio del 8 dic 2026); un test comprueba que **ninguno pasa Luhn**.
  static const tzMyCardNumber = '9226013579844417'; // Tarjeta propia del selector
  // Datos ficticios fijos del destinatario: el formulario nunca tiene campos vacíos
  // (revisión de TuZona, 8 dic 2026). La tarjeta, solo si el guion no trae `transfer.card`.
  static const tzRecipientCardNumber = '9218472630915108';
  static const tzRecipientPhoneValue = '5•••••84';
  static const tzAccept = 'ACEPTAR';
  static const tzUnavailable = 'Servicio no disponible.'; // script.md §2.3: servicios que no son Transferir

  // Tarjeta, amigos, copiar y pegar, y pistas. Pedidos por el director (8 dic 2026, spec §4.3).
  static const tzPaste = 'Pegar'; // Botón del campo de la tarjeta: pega las cifras copiadas
  static const close = 'Cerrar'; // Botón ✕ de la libreta (director, 8 dic 2026)
  static const send = 'Enviar'; // script.md §6 (`send`)
  static const copied = 'Copiado'; // Aviso breve tras copiar un mensaje con pulsación larga
  static const hintButton = 'Pista'; // Nombre accesible del botón "?" de las pistas (script.md §6.1)

  // Pistas genéricas del botón "?", siempre visible en las escenas del teléfono (pedido por la
  // persona tras jugar el capítulo 1, 9 dic 2026). REVISAR con el director.
  static const hintTap = 'Toca la pantalla para seguir.';
  static String hintGoTo(String app) => 'Vuelve a $app: la historia sigue ahí.';

  /// Movimientos ficticios de "Recientes": banco inventado, tarjeta (se muestra enmascarada, sin
  /// Luhn válido) e importe. Sin fechas: TuZona sale en marzo, junio y septiembre de 2026.
  static const tzRecents = [
    ('Banco del Malecón', '9205118473602093', '-450 CUP'),
    ('Banco La Ceiba', '9227640315887781', '-1200 CUP'),
    ('Caja Vecinal', '9240377162093350', '-280 CUP'),
    ('Banco del Malecón', '9213806654439012', '-2000 CUP'),
  ];

  /// Todos los números de tarjeta ficticios del motor (para el test de Luhn).
  static List<String> get tzFakeCards => [tzMyCardNumber, tzRecipientCardNumber, for (final r in tzRecents) r.$2];

  // Naranjita 1.0: textos del motor, como los de TuZona (specs/01-melting-money.md §7.1 y §7.4).
  // La banda "Simulador: estos sats no tienen valor real." se quitó el 9 dic 2026: lo cuenta
  // Ajustes › Acerca de (script.md §2.5).
  static const njAboutTitle = 'Acerca de';
  static const njAbout =
      'Naranjita es la wallet del juego Despierta. Sus sats son del Simulador y no tienen valor real. '
      'Sus palabras son solo para el juego. No escribas aquí las palabras de una wallet real.'; // script.md §2.5
  static const njCopied = 'Dirección copiada'; // Aviso al copiar en Recibir (director, 8 dic 2026)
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
  };

  // Naranjita 1.2: copia de seguridad, borrar y recuperar (specs/03-twelve-words.md §7.2 y §7.3,
  // script.md §2.5). Textos del motor.
  static const njCreate = 'Crear una wallet nueva';
  static const njRestore = 'Recuperar una wallet';
  static const njRestoreSub = 'Con tus 12 palabras';
  static const njBackupTitle = 'Antes de recibir, tu copia de seguridad';
  static const njBackupLines = [
    'Vas a ver 12 palabras. Son tu wallet: quien las tenga puede llevarse tus sats.',
    'Escríbelas en papel, en orden. Sin fotos, sin capturas y sin enviarlas a nadie.',
    'Nadie de Naranjita te las pedirá nunca.',
    'Las palabras están en inglés: así funcionan en casi todas las wallets.',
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
  static const njBackupOk = 'Copia de seguridad: comprobada';
  static const njBackupNo = 'Copia de seguridad: sin comprobar';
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
  static const njAddress = 'Dirección'; // spec §7.2 ("la dirección que recibió"). REVISAR con el director
  static const njViewBlock = 'Ver el bloque'; // spec §7.2
  static const njYesterday = 'Ayer'; // Fecha del pago del capítulo anterior (spec §7.2). REVISAR con el director
  static const njToday = 'Hoy'; // REVISAR con el director

  /// "N bloques encima" (spec §7.2): confirmaciones − 1.
  static String njBlocksAbove(int n) => n == 1 ? '1 bloque encima' : '${groupThousands(n)} bloques encima';

  /// Vista de la cadena (pedida por la persona, 9 dic 2026). REVISAR con el director.
  static String njTxCount(int n) => n == 1 ? '1 transacción' : '$n transacciones';
  static String njAgo(int minutes) => minutes < 60
      ? 'hace $minutes min'
      : (minutes < 60 * 48 ? 'hace ${minutes ~/ 60} h' : 'hace ${minutes ~/ (60 * 24)} días');

  /// "Bloque 2 345", título de un bloque en Ver el bloque.
  static String njBlockTitle(int n) => '$njBlock ${groupThousands(n)}';

  /// Saldo y movimientos: "21 000 sats" (spec §7.1 y §7.4).
  static String sats(int n) => n == 1 ? '1 sat' : '${groupThousands(n)} sats';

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

  // La libreta de objetivos y "Mis notas". Pedidos por el director (8 dic 2026).
  static const notebook = 'La libreta';

  // Aviso y créditos FUERA del teléfono simulado (decisión de la persona, 9 dic 2026): para quien
  // recibe el APK de mano en mano. Nunca dentro de las apps (regla de inmersión).
  static const outsideNotice =
      'Despierta es un curso. Los sats del juego no tienen valor real. '
      'Nunca escribas en el juego las palabras de una wallet de verdad.';
  static const understood = 'Entendido';
  static const credits = 'Créditos';
  static const creditsLicense = 'Código: licencia MIT. Contenido: CC BY-SA 4.0.';
  static const creditsBy = 'Cuba Bitcoin';
  static const appTitle = 'Despierta';

  /// Título de cada página: "Prólogo: Despierta", "Capítulo 1: El dinero que se derrite".
  static String chapterTitle(int number, String title) => number == 0 ? 'Prólogo: $title' : 'Capítulo $number: $title';

  static const appNames = {
    'teveotodus': 'TeVeoTodus',
    'quehay': 'QueHay',
    'susurro': 'Susurro',
    'tuzona': 'TuZona',
    'apklisto': 'Apklisto',
    'settings': settings,
    'naranjita': 'Naranjita',
    'notes': 'Mis notas', // Pedido por el director (8 dic 2026): la libreta de objetivos
  };
}
