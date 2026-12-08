# App de *Despierta* (Flutter)

Teléfono ficticio del juego con el motor de historia. El formato principal es el APK para Android de gama baja (2–3 GB de RAM, 32 y 64 bits); Linux sirve para iterar. Decisiones del proyecto: [docs/architecture.md](../docs/architecture.md), sección 0.

```bash
flutter run -d linux                          # Jugar el Prólogo en el escritorio
flutter analyze && flutter test               # Antes de entregar
flutter build apk --split-per-abi --release   # APK por ABI
../tools/check-apk-size                       # Presupuesto: 25 MB
```

La partida se guarda en `~/.local/share/despierta/` (Linux) o en la carpeta privada de la app (Android). Para empezar de cero en Linux, borra esa carpeta o usa *debug: nueva partida* en la app Ajustes del teléfono o en la pantalla final del capítulo (solo en modo depuración).

## Estructura

```
lib/
├── engine/        # Motor de historia (Dart puro): modelo, carga del YAML, ejecución, guardado
├── phone/         # Teléfono ficticio: bloqueo, inicio, Apklisto, Ajustes, TeVeoTodus, Susurro, TuZona, viñetas, indicador
├── bitcoin_apps/  # Apps simuladas (wallet, jade, cashu, mostro). Vacío por ahora
├── minigames/     # Minijuegos. Vacío por ahora
└── simulator/     # Cliente del Modo Simulador real (fase 2). Vacío por ahora
```

## Cómo llega `content/` a la app

`assets/content` es un **enlace simbólico** a `../../content`. Git guarda el enlace, no una copia, así que los guiones existen una sola vez en el repositorio. `pubspec.yaml` declara solo lo que lee la app (el Prólogo y `canon/characters.yaml`), así que el esquema y los ejemplos no entran en el APK.

- No hace falta ningún paso previo: `flutter run`, `flutter test` y `flutter build apk` leen los guiones a través del enlace.
- En Windows, clona con `git config core.symlinks true` (y permiso para crear enlaces); si no, el enlace llega como un archivo de texto y la app no encuentra los guiones.
- Se descartó `../content` directo en `pubspec.yaml`: Flutter no lo empaqueta bien fuera de la carpeta del paquete.
- Para un capítulo nuevo, añade su carpeta en la sección `assets` de `pubspec.yaml`.

Los tests del motor leen los mismos archivos (`test/engine/prologue_test.dart`), así que un cambio en el guion que rompa el recorrido se detecta con `flutter test`.

## Iconos de las apps

`assets/icons/<id>.webp` con `id` = `tuzona`, `teveotodus`, `susurro`, `apklisto` y `faro` (avatar de Faro). Ajustes (`settings`) es un engranaje dibujado en el código, sin archivo. **Cuadrados, 192 × 192 px, WebP con fondo transparente.** Se muestran a 32–48 dp (192 px cubre pantallas de densidad 4x); el avatar de Faro se dibuja tal cual, así que el círculo oscuro va dentro de la imagen. Mientras falte un archivo, la app dibuja un marcador provisional (`lib/phone/app_icons.dart`). Sustituir un icono es solo poner el archivo.

## Imágenes

`assets/images/IMG-NNN.webp`. Si falta una, se ve un marcador gris con su id. Se decodifican al ancho de la pantalla (máximo 1080 px) para no gastar memoria.

## Guardado

Un JSON en la carpeta privada de la app, escrito de forma atómica (archivo temporal y renombrado) por si hay un apagón. Se guarda al entrar en cada escena: al volver a abrir, se retoma al principio de la misma escena con el mismo salto. Las respuestas del diagnóstico van en otro archivo (`answers.json`), sin nombre ni identificador, y nunca salen del teléfono.

En Android, la carpeta la da `MainActivity.kt` por un `MethodChannel` (`despierta/storage`). Es el único código nativo: se evitó `path_provider` y `shared_preferences` porque sus versiones actuales añaden `jni` y bibliotecas nativas.

## Dependencias

| Paquete | Para qué | Peso |
|---|---|---|
| `yaml` | Leer los guiones | Dart puro; sus dependencias (`source_span`, `string_scanner`, `collection`) ya venían con Flutter. Unos cientos de KB de código fuente; en el APK, decenas de KB de código compilado. |

Sin fuentes descargadas (se usa la del sistema), sin SVG (los marcadores se dibujan con `CustomPainter`), sin analítica.
