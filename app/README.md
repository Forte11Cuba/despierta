# App de *Despierta* (Flutter)

Teléfono ficticio del juego con el motor de historia. El formato principal es el APK para Android de gama baja (2–3 GB de RAM, 32 y 64 bits); Linux sirve para iterar. Decisiones del proyecto: [docs/architecture.md](../docs/architecture.md), sección 0.

```bash
flutter run -d linux                          # Jugar en el escritorio (Prólogo y, al terminarlo, capítulo 1)
flutter analyze && flutter test               # Antes de entregar
flutter build apk --split-per-abi --release   # APK por ABI
../tools/check-apk-size                       # Muestra el tamaño de los APK
```

La partida se guarda en `~/.local/share/despierta/` (Linux) o en la carpeta privada de la app (Android). Para empezar de cero en Linux, borra esa carpeta o usa *debug: nueva partida* en la app Ajustes del teléfono o en la pantalla final del capítulo (solo en modo depuración).

## Estructura

```
lib/
├── engine/        # Motor de historia (Dart puro): modelo, carga del YAML, ejecución, guardado
├── phone/         # Teléfono ficticio: bloqueo, inicio, Apklisto, Ajustes, Mis notas, mensajerías, TuZona, viñetas, indicador, libreta
├── bitcoin_apps/  # naranjita/: la wallet del juego (pantallas y wallet/: BIP39, BIP32, BIP84 regtest, bech32)
├── minigames/     # barter/ (el trueque) y press/ (la imprenta): reglas en Dart puro y su interfaz
└── simulator/     # Cliente del Modo Simulador real (fase 2). Vacío por ahora
```

## Cómo llega `content/` a la app

`assets/content` es un **enlace simbólico** a `../../content`. Git guarda el enlace, no una copia, así que los guiones existen una sola vez en el repositorio. `pubspec.yaml` declara solo lo que lee la app (el Prólogo y `canon/characters.yaml`), así que el esquema y los ejemplos no entran en el APK.

- No hace falta ningún paso previo: `flutter run`, `flutter test` y `flutter build apk` leen los guiones a través del enlace.
- En Windows, clona con `git config core.symlinks true` (y permiso para crear enlaces); si no, el enlace llega como un archivo de texto y la app no encuentra los guiones.
- Se descartó `../content` directo en `pubspec.yaml`: Flutter no lo empaqueta bien fuera de la carpeta del paquete.
- Para un capítulo nuevo, añade su carpeta de `content/chapters/` y la de `assets/images/` en la sección `assets` de `pubspec.yaml`. La app encuentra los capítulos por el manifiesto de assets y los ordena por carpeta (`00-…`, `01-…`).

## Capítulos encadenados

Al terminar un capítulo (`next: end`), un toque en la última pantalla empieza el siguiente con lo que hereda (script.md §13): nombre, género, apps instaladas, conversaciones, Naranjita, las variables de `inherit` y la libreta. El guardado lleva el id del capítulo: al abrir la app se retoma en el capítulo guardado.

Los tests del motor leen los mismos archivos (`test/engine/prologue_test.dart`), así que un cambio en el guion que rompa el recorrido se detecta con `flutter test`.

## Iconos de las apps

`assets/icons/<id>.webp` con `id` = `tuzona`, `teveotodus`, `susurro`, `apklisto`, `naranjita`, `faro` (avatar de Faro), `notas` (app "Mis notas", id `notes`) y el `icon` de cada copia de Apklisto (`naranjita-max`). Ajustes (`settings`) es un engranaje dibujado en el código, sin archivo. **Cuadrados, 192 × 192 px, WebP con fondo transparente.** Se muestran a 32–48 dp (192 px cubre pantallas de densidad 4x); el avatar de Faro se dibuja tal cual, así que el círculo oscuro va dentro de la imagen. Mientras falte un archivo, la app dibuja un marcador provisional (`lib/phone/app_icons.dart`). Sustituir un icono es solo poner el archivo.

## Imágenes

`assets/images/<carpeta-del-capítulo>/IMG-NNN.webp`. Un guion puede reutilizar la de otro capítulo con `image: 00-prologue/IMG-010` (no se duplica en el APK). Si falta una, se ve un marcador gris con su id. Se decodifican al ancho de la pantalla (máximo 1080 px) para no gastar memoria.

## Guardado

Un JSON en la carpeta privada de la app, escrito de forma atómica (archivo temporal y renombrado) por si hay un apagón. Se guarda al entrar en cada escena: al volver a abrir, se retoma al principio de la misma escena con el mismo salto. Las respuestas de las pruebas, si alguna vez las hay, van en otro archivo (`answers.json`), sin nombre ni identificador, y nunca salen del teléfono. Hoy no hay ninguna.

En Android, la carpeta la da `MainActivity.kt` por un `MethodChannel` (`despierta/storage`). Es el único código nativo: se evitó `path_provider` y `shared_preferences` porque sus versiones actuales añaden `jni` y bibliotecas nativas.

## Dependencias

| Paquete | Para qué | Peso |
|---|---|---|
| `yaml` | Leer los guiones | Dart puro; sus dependencias (`source_span`, `string_scanner`, `collection`) ya venían con Flutter. Unos cientos de KB de código fuente; en el APK, decenas de KB de código compilado. |
| `crypto` | SHA-256, SHA-512 y HMAC de la wallet de Naranjita | Paquete oficial de dart-lang, Dart puro (depende de `typed_data`, también Dart puro). ~90 KB de fuente. PBKDF2, RIPEMD-160, secp256k1, BIP32 y bech32 son código propio (`lib/bitcoin_apps/naranjita/wallet/`), probado con los vectores oficiales. |
| `qr` | Codificar el QR de Recibir | Dart puro, sin widgets ni imágenes (el QR lo pinta un `CustomPainter`). ~80 KB de fuente. |

Fuente empaquetada: **Patrick Hand** (SIL OFL 1.1, `assets/fonts/PatrickHand-OFL.txt`), solo para la libreta, reducida a latín básico y latín-1 (74 KB). El resto usa la fuente del sistema. Sin SVG (los marcadores se dibujan con `CustomPainter`), sin analítica, nada se descarga en tiempo de ejecución.

## Naranjita y la semilla

Al instalar Naranjita, el motor genera una semilla BIP39 de 12 palabras con `Random.secure()` y deriva la dirección de recibir BIP84 de regtest (`m/84'/1'/0'/0/0`, `bcrt1q…`) en otro isolate (`compute`), porque PBKDF2 tarda en un teléfono barato. La semilla se guarda en el JSON de la partida: **las semillas del juego se tratan como comprometidas** y solo sirven en regtest. El código no tiene forma de derivar una ruta de mainnet ni acepta direcciones `bc1`/`tb1` (`isGameAddress`). Los tests (`test/bitcoin_apps/naranjita_wallet_test.dart`) usan los vectores oficiales de BIP39, BIP32, BIP173 y BIP84; el vector de regtest de `abandon … about` en `m/84'/1'/0'/0/0` es `bcrt1q6rz28mcfaxtmd6v789l9rrlrusdprr9pz3cppk` (el mismo programa que la dirección de testnet conocida `tb1q6rz28mcfaxtmd6v789l9rrlrusdprr9pqcpvkl`).
