# Spec: menú de inicio

> **APROBADA el 9 de diciembre de 2026.** Al aprobarla, la persona cerró las preguntas de la sección 10 con la recomendación: hueco gris sin texto al final de Historias, portada del Prólogo con la historia terminada e historias desconocidas desactivadas por defecto (opción b).
>
> Spec de funcionalidad (no de capítulo). Idea de la persona, aprobada el 9 de diciembre de 2026. **Segunda versión, del mismo día:** aplica la revisión y las decisiones de la persona (sección 11). Describe qué hace el menú, qué textos lleva y cómo se comporta; el código lo decide quien lo programa. Lo técnico que falta confirmar va marcado con `# REVISAR`.

## 1. Objetivo

Hoy la app abre directamente el teléfono del juego (tras el aviso de la primera vez) y "nueva partida" solo existe como botón de depuración. El menú de inicio da:

- **un sitio fijo y coherente** por el que se entra siempre, para **seguir** o **empezar de nuevo** sin perder la partida por error;
- acceso a lo que sirve **fuera de la historia**: el diccionario **Palabras**, las **Apps de verdad**, los **Ajustes** de la app y los **Créditos**;
- un sitio preparado para **varias historias** (hoy, una: *Despierta*).

## 2. Cómo arranca hoy (lo que hay que tener en cuenta)

- `main.dart` carga `GameController.load()` antes de pintar nada: lee todos los capítulos, el glosario y la partida, y **arranca el motor** (`engine.start()`). Después muestra `NoticeScreen` la primera vez (archivo `notice`) y luego `PhoneFrame` con el teléfono.
- La partida vive en la carpeta privada de la app, en tres archivos JSON: `save` (estado del capítulo en curso), `answers` (respuestas de las pruebas `kind: quiz`; hoy vacío, porque el juego ya no tiene prueba final: decisión de la persona, 10 de diciembre de 2026) y `notice` (aviso aceptado). Escritura atómica (temporal + renombrar), sin red. `SaveStore` solo sabe leer y escribir: **no sabe borrar**.
- Nombre y género se piden **dentro de la historia**: es la primera escena del Prólogo (`s0-configura`, `kind: setup`, "Configura tu teléfono"). El género se cambia luego en Ajustes del teléfono.
- `GameController.newGame()` vuelve al primer capítulo y borra el estado, pero **conserva `answers`**.
- Hay dos botones de depuración de "nueva partida": en Ajustes del teléfono (`phone/apps/settings.dart`) y en `phone/phone_shell.dart` (línea 413).
- El "i" de la barra de estado (fuera de las apps del teléfono) abre los Créditos con el aviso.
- Atrás de Android nunca cierra la app: el teléfono lo usa como su botón Atrás.

## 3. Pantallas

Todas **fuera del teléfono simulado**, con la interfaz del motor (como `NoticeScreen`): fondo oscuro (`DColors.ink`), letra del sistema, sin marco de teléfono. No usan apps, personajes ni voz de la historia.

### 3.1 Arranque

1. **Primera vez:** aviso (`NoticeScreen`, sin cambios) → **Entendido** → menú.
2. **Las demás veces:** directamente al menú. El menú sale **siempre** al abrir la app, haya partida o no: es la puerta fija del juego.
3. **El motor no arranca hasta que se elige Continuar o Nueva partida.** Abrir la app, mirar el menú, Palabras o Créditos, y cerrarla no escribe nada en `save`.

### 3.2 Qué es "hay partida"

**Hay partida** si existe `save` (de la historia elegida) **y** ya se pasó la configuración: el estado tiene `gender` (o hay alguna escena vista después de `s0-configura`). Así:

- Abrir y cerrar en el aviso no crea partida.
- Empezar una partida nueva y cerrar la app en "Configura tu teléfono" tampoco: la próxima vez no sale **Continuar**, y Nueva partida no pide confirmar.

Todo lo que depende de si hay partida (Continuar, la confirmación de 3.5, Borrar la partida, el género en Ajustes, Palabras, Apps de verdad) usa esta definición.

### 3.3 Menú

- **La portada del capítulo en curso**, a pantalla completa de fondo, oscurecida por abajo con un degradado del motor para que se lean el título y los botones. La imagen no lleva texto. El título **Despierta** va encima, con la interfaz del motor.
- Botones en columna sobre la parte baja, grandes (mínimo 48 dp de alto), en este orden:

| Botón | Se ve | Hace |
|---|---|---|
| **Continuar** | Solo si hay partida (3.2) | Arranca el motor y abre el teléfono donde se dejó. Debajo, en pequeño: el capítulo ("Capítulo 4: Rayo"). |
| **Nueva partida** | Siempre | Sin partida: empieza el Prólogo. Con partida: pide confirmar (3.5). |
| **Historias** | Siempre | Lista de historias (3.6). |
| **Palabras** | Siempre | El diccionario (3.7). |
| **Apps de verdad** | Siempre | La sección de `apps.yaml` (3.8). |
| **Ajustes** | Siempre | Ajustes de la app (3.9). |
| **Créditos** | Siempre | El aviso, las licencias y Cuba Bitcoin (lo que hoy abre el "i"). |

- **Naranja, solo en el botón principal** (Continuar si hay partida; si no, Nueva partida), como el **Entendido** del aviso. El resto, en gris claro sobre oscuro. En el juego, el naranja marca lo que es Bitcoin; aquí marca solo "el camino": no se reparte por todo el menú.
- Sin animaciones pesadas ni sonido: debe abrir rápido en un Android de 2–3 GB.

### 3.4 La portada según el capítulo

Se reutilizan las portadas que ya están en el juego; **no se encarga ninguna imagen nueva**. Cada capítulo usa la viñeta que lo anuncia al final del anterior:

| Capítulo en curso | Portada |
|---|---|
| Sin partida o Prólogo | `00-prologue/IMG-008` (la ventana de luz naranja en el apagón) |
| 1. Lo que no alcanza | `00-prologue/IMG-010` |
| 2. El libro de todos | `01-melting-money/IMG-005` |
| 3. El poder de las palabras | `02-everyones-ledger/IMG-005` |
| 4. Rayo | `03-twelve-words/IMG-006` |
| 5. Apagón | `04-the-lightning/IMG-004` |
| 6. Timbiriche | `05-the-blackout/IMG-006` |
| 7. Anzuelo | `06-the-plaza/IMG-003` |
| Capítulos siguientes | La `image` de la escena de portada que cierra el capítulo anterior |

- Mejor leerla del guion que fijarla en el código: es la escena `comic` con `image` y el texto "Capítulo N: …" con la que termina el capítulo anterior. `# REVISAR` en el motor cómo localizarla (hoy no tiene una marca propia en el esquema).
- Con la historia **terminada**: vuelve la del Prólogo (`00-prologue/IMG-008`), que cierra el círculo (decidido).
- Las imágenes son **verticales** (941×1672, 9:16). En el menú van a pantalla completa (`cover`), así que en 360×640 casi no se recortan. **Comprobar en 360×640** que el degradado y los botones no tapan lo importante de cada portada (la ventana de IMG-008, el rayo de 03/IMG-006…). En pantallas anchas (Linux), la imagen se centra con bandas oscuras a los lados.
- En la tarjeta de Historias (3.6) la misma portada va recortada a una franja horizontal centrada. Comprobar también ese recorte.

### 3.5 Nueva partida con partida guardada

Diálogo del motor:

- Título: *"¿Empezar de nuevo?"*
- Texto: *"Se borra tu partida: el capítulo por el que vas, el teléfono del juego, sus mensajes y sus sats, y tus respuestas. No se puede deshacer."*
- Botones: **Cancelar** · **Empezar de nuevo** (el segundo a la derecha, sin naranja).

Al confirmar se borran `save` **y** `answers` de la historia elegida (con `SaveStore.delete`, sección 7). Después se abre el teléfono en `s0-configura`: **nombre y género se siguen pidiendo dentro de la historia**, como hoy (es parte de la ficción: estrenas teléfono). El menú no pide nada.

### 3.6 Historias

- Una **tarjeta por historia**: portada (la del capítulo en curso de esa historia, 3.4), título, una línea de qué es y el **progreso**.
- Hoy hay una sola: **Despierta**.
  - Línea: *"Aprende Bitcoin desde cero."*
  - Progreso: *"Sin empezar"*, *"Capítulo 4: Rayo"* o *"Terminada"*. **Sin el total ("de 10")**: el APK aún no trae todos los capítulos y el número total confundiría.
  - **"Terminada"** = se terminó el **capítulo final de la historia**, que se fija en la ficha de la historia (`final_chapter` en `content/story.yaml`; para *Despierta*, el capítulo 9, "Faro"; antes "Fuera del Simulador" y luego "El faro", títulos cambiados el 9 y el 10 de diciembre de 2026). **No** es "el último capítulo que trae el APK": quien termina el capítulo 6 de un APK que llega hasta el 6 ve *"Capítulo 6: Timbiriche"*, no *"Terminada"*.
- Tocar la tarjeta la elige como historia del menú y vuelve al menú. Continuar, Nueva partida y Borrar la partida actúan siempre sobre la historia elegida. La app **recuerda la última historia elegida** (sección 7).
- Al final de la lista, el sitio de las historias descargables (sección 6): **un hueco gris, sin texto y que no se puede tocar** (decidido: no se promete nada que no tenga fecha).

### 3.7 Palabras

- **La misma página** que Mis notas › Palabras (mismos datos del glosario, mismo orden, búsqueda y dibujitos), abierta fuera del teléfono. Mis notas › Palabras se queda dentro del juego.
- **Solo lo aprendido**: se desbloquean igual que dentro, según la partida de la historia elegida. Sin partida, la lista vacía con *"Las palabras aparecen a medida que las aprendes."* Con la historia terminada, todas.
- Nota técnica: fuera del teléfono no hay motor arrancado. La página se calcula con la partida guardada (capítulo y escenas vistas); sin partida, con género `n`. Lleva su propio **Atrás** (`onBack`) que vuelve al menú, no el navegador del teléfono.

### 3.8 Apps de verdad

- Entrada propia del menú, **debajo de Palabras**.
- Muestra `content/canon/apps.yaml` tal como dice su cabecera: `intro`, después `tips` y después cada app con sus equivalentes reales, su custodia, sus capas y sus enlaces. La frase "Esto no es una recomendación" sale **una vez**, en `intro` (se quitó de `tips`).
- **Solo las apps con `chapter` menor o igual que el capítulo alcanzado** (sin partida: solo las del Prólogo). Así no se adelanta la historia.
- Los enlaces se muestran **enteros, sin cortar con "…"**, como texto que se puede copiar. **No se abren** desde la app: sin conexión no sirve, y el juego enseña a mirar la dirección entera antes de entrar.
- Es **la única pantalla de la app** donde se nombran las apps reales parodiadas (EnZona, WhatsApp, toDus, Apklis, elTOQUE): está fuera del teléfono. (Los manuales del alumno nombran algunas, pero no la tienda real: dicen "la tienda de aplicaciones"; decidido el 10 de diciembre de 2026.)

### 3.9 Ajustes (de la app, no del teléfono)

- **"¿Cómo quieres que te hablemos?"** con las tres opciones, leídas del guion como hace hoy Ajustes del teléfono. Solo si hay partida. Cambia lo mismo que el ajuste del teléfono (que se queda).
- **Ver el aviso otra vez**: abre el texto del aviso.
- **Borrar la partida**: **solo si hay partida**. Borra solo la de la historia elegida (`save` y `answers` de esa historia; `notice` no). Mismo diálogo que 3.5, con *"¿Borrar tu partida?"* y **Borrar**; vuelve al menú sin partida.
- En depuración (`kDebugMode`): **todos** los botones de depuración de hoy se mudan aquí: "nueva partida" e "ir a escena…" de Ajustes del teléfono y el "nueva partida" de `phone_shell.dart`. En el teléfono no queda ninguno.
- Una prueba que se dejó para luego **se queda dentro del teléfono** (Ajustes y Mis notas): es parte de la historia. Hoy no hay ninguna (sin diagnóstico ni prueba final, 10 de diciembre de 2026).

### 3.10 Volver al menú y botón Atrás

- El **"i"** de la barra de estado pasa a ser el botón de **menú**, con el icono de **tres rayas** (`# REVISAR` en el teléfono que no se confunda con nada del teléfono simulado). Sigue fuera de las apps, en el mismo sitio. Créditos ya está en el menú.
- Al volver al menú la partida ya está guardada (se guarda en cada paso); **Continuar** retoma en la misma escena.
- **Atrás de Android:**
  - en el **teléfono** sigue siendo del teléfono y **no lleva al menú** (en la historia hay momentos que piden "vuelve atrás");
  - en **Historias, Palabras, Apps de verdad, Ajustes y Créditos** vuelve al menú;
  - en el **menú**, cierra la app (como cualquier app de Android; la partida ya está guardada).

## 4. Inmersión y aviso

- El menú está **fuera de la ficción**, como el aviso y los créditos: aquí sí se puede decir "juego", "partida" y "curso". **Nada** de esto entra en el teléfono: ninguna app, personaje ni pantalla del teléfono menciona el menú.
- **No se repite el aviso** en el menú: ya sale la primera vez, en Créditos y en Ajustes › Ver el aviso. El texto de 3.5 ("el teléfono del juego, sus mensajes y sus sats") basta para quien borra.
- La palabra **Simulador** no hace falta en el menú. Si un día se añade el "Modo Simulador real" (apps reales contra regtest, `architecture.md` §5), sería otra entrada del menú, fuera de la historia.
- Al pasar del menú al teléfono, la historia sigue igual que hoy: la pantalla de bloqueo y, desde el capítulo 7, el PIN al empezar cada capítulo (no al volver del menú dentro del mismo capítulo).

## 5. Textos de pantalla (`ui_strings.dart`)

Todos sin género del jugador. Propuesta (revisada):

| Clave (propuesta) | Texto |
|---|---|
| `menuContinue` | Continuar |
| `menuNewGame` | Nueva partida |
| `menuStories` | Historias |
| `words` (ya existe) | Palabras |
| `menuRealApps` | Apps de verdad |
| `settings` (ya existe) | Ajustes |
| `credits` (ya existe) | Créditos |
| `menuButton` | Menú (nombre accesible del botón de la barra de estado) |
| `newGameTitle` | ¿Empezar de nuevo? |
| `newGameBody` | Se borra tu partida: el capítulo por el que vas, el teléfono del juego, sus mensajes y sus sats, y tus respuestas. No se puede deshacer. |
| `newGameYes` | Empezar de nuevo |
| `cancel` (ya existe) | Cancelar |
| `deleteGameTitle` | ¿Borrar tu partida? |
| `deleteGameYes` | Borrar |
| `seeNotice` | Ver el aviso otra vez |
| `deleteGame` | Borrar la partida |
| `storyNotStarted` | Sin empezar |
| `storyFinished` | Terminada |
| `wordsEmpty` | Las palabras aparecen a medida que las aprendes. |

La línea de la tarjeta ("Aprende Bitcoin desde cero.") no está en `ui_strings.dart`: es la clave `tagline` de la ficha de la historia, `content/story.yaml` (decidido el 10 de diciembre de 2026), para que cada historia traiga la suya.

El progreso usa `UiStrings.chapterTitle` (ya existe: "Prólogo: Despierta", "Capítulo 4: Rayo"). El hueco de historias futuras no lleva texto.

## 6. Historias descargables (más adelante, fuera de alcance)

Idea: cargar una historia nueva **desde un archivo** (por ejemplo, un `.zip` con guiones YAML, imágenes y una ficha) que llega por Zapya, Bluetooth o una tienda, **sin conexión**. La app **comprueba la firma sola** antes de cargarla, contra **las claves de las fuentes confiables, que van dentro del APK** (6.1): el jugador no compara nada a mano. Es la misma idea del capítulo 7 (de dónde viene, quién la publica, el sello entero), hecha por la app. Formato fijo y versión del esquema.

**Qué dice la firma y qué no:** "firmada" quiere decir **"sabemos quién la hizo y que nadie la cambió por el camino"**, no "es segura" ni "enseña bien". Ningún texto de la app dice que una historia firmada sea segura.

### 6.1 Dos categorías: confiables y desconocidas

Añadido por la persona (9 de diciembre de 2026).

- **Confiables:** firmadas por una fuente de la **lista de fuentes confiables** que va dentro del APK. Al principio la lista tiene **una sola fuente: `https://github.com/Forte11Cuba/despierta`**, el repositorio del juego. La **clave pública** con la que se firman sus historias se publica en ese repositorio y va también dentro del APK. Solo la persona amplía la lista, en versiones futuras de la app (con un repositorio que ella indique y su clave). La app no deja añadir fuentes desde el teléfono.
- **Desconocidas:** cualquier historia que **no** esté firmada por una fuente de la lista: sin firma, o firmada por alguien que no está en la lista.
- **No es una tercera categoría, es un rechazo:** si el paquete **dice** venir de una fuente confiable y su firma **no coincide**, o si falla cualquiera de las comprobaciones de abajo (archivos fuera de la ficha, rutas raras, tamaños, versión anterior), **no se carga**. Nunca se rebaja a "desconocida": una firma que no coincide es la señal de una copia cambiada, lo mismo que el sello distinto del capítulo 7.

**Cómo se ve al cargarla** (pantalla del motor, fuera del teléfono, antes de confirmar):

| | Confiable | Desconocida |
|---|---|---|
| Etiqueta | **"Confiable · Forte11Cuba/despierta"** (la fuente que la firma, tal cual está en la lista) | **"Desconocida"** |
| Color | Gris claro con un borde discreto. **Sin verde ni candado**: no dice "segura". Sin naranja. | Fondo ámbar apagado o gris con un icono de aviso. Sin rojo de alarma: no es una amenaza segura, es algo sin comprobar. |
| Texto | *"La firma es de Forte11Cuba/despierta. Sabemos quién la hizo y que nadie la cambió por el camino."* | *"Nadie ha comprobado esta historia. No sabemos quién la hizo ni si la cambiaron por el camino. Puede enseñar cosas que no son verdad. Nunca escribas en ella las palabras de una wallet de verdad."* |
| Además | Versión y el sello de la firma (los símbolos de colores del capítulo 7), como información. | Versión y el sello de su huella, como información. Botones **Cancelar** (a la derecha, el principal) y **Cargar de todos modos**. |

- **La etiqueta se queda** en la tarjeta de la historia en **Historias** y en el menú cuando está elegida: una desconocida se distingue siempre de las confiables, no solo al cargarla.
- "Confiable" quiere decir **que sabemos quién la firmó y que esa fuente está en la lista**, no que la historia sea segura ni que enseñe bien. Ningún texto de la app dice "segura" ni "verificada" a secas.
- Ninguno de estos textos entra en el teléfono ni en la historia (regla de inmersión): son pantallas del menú.
- **Las desconocidas están desactivadas por defecto** (decidido, opción b de la sección 10). Ajustes del menú tiene **"Permitir historias desconocidas"**, apagado; al encenderlo sale el aviso de arriba. Con el ajuste encendido, **cada** carga de una desconocida vuelve a mostrar el aviso fuerte, de una en una. Con el ajuste apagado, una desconocida no se carga y se dice por qué.

Ya decidido como principio, para **las dos** categorías (detalles por fijar):


- **La firma (si la hay) y la huella de la ficha se comprueban antes de descomprimir nada.**
- Se rechaza cualquier archivo del paquete **que no esté en la ficha**, y cualquier ruta con `..` o absoluta.
- **Límites de tamaño**, del paquete y también **descomprimido** (contra archivos que se inflan al abrirlos).
- **No se aceptan versiones anteriores** de una historia ya cargada (nada de "volver" a una versión vieja).

Lo que habrá que decidir (no se diseña aquí):

1. **Formato del paquete:** estructura de carpetas, nombre de la ficha (`story.yaml`: id, título, línea, versión, `schema_version`, idioma, autoría, licencia, capítulo final, portadas, lista de archivos con su huella SHA-256) y extensión del archivo (`.zip` u otra propia, para que el teléfono no lo abra con otra app).
2. **Solo datos, nunca código:** una historia trae YAML, imágenes WebP y su glosario y personajes; los minijuegos, las apps del teléfono y los efectos son **solo los que ya trae el motor**. Qué pasa si un guion pide un minijuego o una app que esta versión no tiene.
3. **Versión del esquema:** qué hace la app con un paquete de un esquema más nuevo (rechazarlo con un aviso claro) o más viejo (cargarlo o no).
4. **Firma:** cómo se firma (sobre la ficha con las huellas de todos los archivos), cómo se publica la clave en el repositorio de cada fuente confiable, algoritmo (`# REVISAR`: Ed25519, lo normal para firmar archivos, frente a Schnorr de BIP-340, que enlazaría con el curso) y cómo se cambia una clave perdida o robada.
5. **Textos finales de la carga** (6.1) y del rechazo: si falla, no se carga, y se dice por qué sin tecnicismos.
6. **Actualizar una historia:** mismo id, versión mayor y **misma clave**; qué pasa con la partida guardada de la versión anterior.
7. **Partidas y borrado:** una partida por historia (`save-<id>`, `answers-<id>`); cómo se borra una historia y su partida; tamaño máximo en teléfonos de 2–3 GB.
8. **Elegir el archivo** con el selector del sistema, sin pedir permiso de almacenamiento. `# REVISAR` en Android viejo.
9. **Herramienta para hacer paquetes:** `lint-content` sobre el paquete antes de firmar y una herramienta que empaquete y firme.
10. **Contenido de terceros:** una historia firmada por otra persona puede enseñar mal (por ejemplo, pedir que se escriba una semilla). Para que la persona añada una fuente a la lista: quién revisa sus historias y qué reglas del canon (tono, seguridad, género) son obligatorias. Las desconocidas no pasan por nadie: por eso su aviso.
11. **Canal oficial y huella del certificado de *Despierta*:** siguen sin decidir (spec del capítulo 7). La primera fuente confiable de historias ya es el repositorio `Forte11Cuba/despierta` (6.1); falta decidir si ese repositorio es también el canal oficial del APK y dónde se publica su clave (archivo y formato).

## 7. Comportamiento técnico (orientativo)

- **Guardado por historia** (decidido): *Despierta* sigue usando `save` y `answers` (compatibles con las partidas de hoy); cada historia futura usará `save-<id>` y `answers-<id>`. `notice` es común a todas. Un archivo pequeño guarda la última historia elegida.
- **`SaveStore.delete(name)`**: hace falta para Nueva partida y Borrar la partida (hoy solo hay `read` y `write`). En el archivo, borrar también el `.tmp` si quedó alguno.
- **El motor arranca solo con Continuar o Nueva partida.** Para pintar el menú basta con leer la partida guardada (capítulo, `gender`, escenas vistas, si terminó) sin crear el `StoryEngine`. Cargar los capítulos puede seguir haciéndose al arrancar; si tarda en un teléfono barato, el menú se pinta primero y la historia se carga detrás. `# REVISAR` midiendo en el Android de prueba.
- **Palabras fuera del teléfono:** se calcula con la partida guardada; sin partida, género `n`. Atrás propio (`onBack`), no el `PhoneNavigator`.
- Sin red en ningún momento. Sin fuentes descargadas.
- El menú no cambia el formato de `save` ni de `answers`: una partida de antes del menú sale como **Continuar** (si cumple 3.2).

## 8. Criterios de aceptación

- [ ] La primera vez sale el aviso y, tras **Entendido**, el menú. Las demás veces, el menú directamente, haya partida o no.
- [ ] **Abrir y cerrar la app en el aviso o en "Configura tu teléfono" no crea Continuar.**
- [ ] Abrir el menú, Palabras o Créditos y cerrar la app no escribe `save`.
- [ ] Sin partida no se ve **Continuar** y **Nueva partida** es el botón naranja.
- [ ] Con partida, **Continuar** muestra el capítulo y retoma en la misma escena.
- [ ] La portada del menú es la del capítulo en curso (tabla de 3.4); sin partida, `00-prologue/IMG-008`. Ninguna queda tapada en lo importante en 360×640.
- [ ] **Nueva partida** con partida pide confirmar; **Cancelar** no borra nada. Tras confirmar, `save` y `answers` ya no existen y el teléfono empieza en "Configura tu teléfono".
- [ ] **Historias** muestra la tarjeta de *Despierta* con portada, título, línea y progreso. "Terminada" solo tras el capítulo final de la historia, no tras el último del APK.
- [ ] **Palabras** enseña las mismas palabras que Mis notas › Palabras con la misma partida; sin partida, el texto de lista vacía.
- [ ] **Apps de verdad** muestra `apps.yaml` filtrado por el capítulo alcanzado, con los enlaces enteros, y no abre ninguno.
- [ ] **Ajustes** cambia el género (si hay partida), enseña el aviso y borra la partida con confirmación. **Borrar la partida solo sale si hay partida.** Los botones de depuración solo salen en depuración, aquí, y ya no están en el teléfono (ni en Ajustes ni en `phone_shell.dart`).
- [ ] **Créditos** enseña lo mismo que el "i" de hoy.
- [ ] Desde el juego, el botón de tres rayas lleva al menú sin perder nada.
- [ ] **Atrás de Android**: en el teléfono no lleva al menú; en Historias, Palabras, Apps de verdad, Ajustes y Créditos vuelve al menú; en el menú cierra la app.
- [ ] Ningún texto del teléfono menciona el menú; todos los textos nuevos están en `ui_strings.dart` y no tienen género del jugador.
- [ ] Naranja solo en el botón principal (y en lo que traiga la portada).
- [ ] Funciona en modo avión y en una pantalla de 360×640 sin desbordes.
- [ ] Una partida guardada con la versión anterior sale como **Continuar**.

## 9. Fuera de alcance

- Historias descargables y firmadas (sección 6): solo el hueco.
- Varias partidas por historia o ranuras de guardado.
- Sonido, música y animaciones de la portada.
- Imágenes nuevas: solo se reutilizan portadas.
- Tamaño de letra, idioma u otros ajustes nuevos.
- Modo Simulador real.
- Cambiar cómo se piden nombre y género.

## 10. Preguntas (cerradas el 9 de diciembre de 2026)

Las tres se cerraron con la recomendación. Se dejan como registro.

1. **Decidido: hueco gris sin texto.** El hueco de historias futuras en la lista de Historias: ¿con texto ("Más historias, pronto.") o sin texto?** **Recomendación:** un hueco gris, sin texto y sin poder tocarlo, para no prometer algo que aún no tiene fecha. Alternativa: con el texto.
2. **Decidido: la del Prólogo.** Portada con la historia terminada. **Recomendación:** la del Prólogo (`00-prologue/IMG-008`), que cierra el círculo. Alternativa: la última portada del juego.
3. **Decidido: opción (b).** ¿Se pueden cargar historias desconocidas (6.1)? Opciones: (a) sí, con aviso fuerte y de una en una; (b) desactivadas por defecto, con un ajuste para permitirlas; (c) nunca. **Recomendación: (b)**, y cuando el ajuste está activado, además el aviso fuerte de (a) en cada carga. Ajustes del menú tendría **"Permitir historias desconocidas"**, apagado, y al encenderlo el aviso de 6.1. Por qué:
   - Es **lo que hace Android con las apps desconocidas** y lo que enseña el capítulo 7: el aviso no dice que sea mala, dice "compruébalo tú". El juego practica lo que predica.
   - El público empieza de cero y recibe archivos por Zapya. Con (a), un paquete pasado de mano en mano con el nombre "Despierta 2" se carga con dos toques; con (b) hace falta una decisión consciente, una vez, en Ajustes.
   - Que solo traigan datos protege el teléfono, **no a la persona**: el riesgo de una historia desconocida no es un virus, es que **enseñe mal o engañe** (por ejemplo, un personaje que pida "practicar" con las palabras de tu wallet real). Eso es lo que el curso combate.
   - Deja la puerta abierta a quien quiera escribir historias: puede probarlas activando el ajuste sin esperar a estar en la lista.

   (c) cierra el camino a la comunidad; (a) es más cómodo, pero confía demasiado en que se lea un aviso.

## 11. Decisiones (9 de diciembre de 2026)

Decididas por la persona tras la revisión de la primera versión:

1. El menú sale **siempre** al abrir la app: un sitio fijo y coherente por el que se entra.
2. **Apps de verdad** tiene entrada propia en el menú, debajo de Palabras (cabecera de `apps.yaml` actualizada).
3. **La portada cambia según el capítulo en curso**, reutilizando las portadas del juego; sin partida, la del Prólogo (`00-prologue/IMG-008`).
4. **Nueva partida borra también `answers`.**
5. **Palabras** en el menú, solo con lo aprendido.
6. **Atrás de Android no lleva al menú** desde el teléfono.
7. Guardado: `save` y `answers` para *Despierta*, `save-<id>` y `answers-<id>` para las futuras, `notice` común; Borrar la partida borra solo la de la historia elegida; la app recuerda la última historia elegida.
8. El botón se llama **"Apps de verdad"**.
9. Al aprobar la spec: hueco gris sin texto ni toque al final de Historias; portada del Prólogo con la historia terminada; historias desconocidas desactivadas por defecto, con el ajuste "Permitir historias desconocidas" y aviso fuerte en cada carga.

Añadido después por la persona: las dos categorías de historias descargables, confiables (lista dentro del APK; al principio, solo `https://github.com/Forte11Cuba/despierta`) y desconocidas (6.1).

Aplicado de la revisión: definición de "hay partida" y motor parado hasta Continuar o Nueva partida (3.1, 3.2, 7); "Terminada" según el capítulo final de la historia (3.6); texto de borrado (3.5); firma comprobada por la app y qué significa "firmada" (6); el botón de depuración de `phone_shell.dart` (3.9); "Esto no es una recomendación" una sola vez, "única pantalla de la app" y enlaces enteros (3.8); Borrar la partida solo con partida (3.9); Atrás en el menú y sus pantallas (3.10); Palabras fuera del teléfono (3.7, 7).
