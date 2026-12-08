# Esquema de los guiones (`script.yaml`)

Cada capítulo tendrá un `content/chapters/<NN-nombre>/script.yaml`. Es la fuente de verdad de escenas y diálogos: la app lo lee, `lint-content` lo valida y las personas lo revisan en Git.

Hay un ejemplo mínimo en [example.yaml](example.yaml), que también valida `lint-content`. **No es contenido del juego.** El Prólogo (`chapters/00-prologue/script.yaml`) es el ejemplo completo de los campos de las secciones 2 a 11.

Las preguntas (diagnóstico y prueba final) tienen su propio formato: [questions.md](questions.md).

> **El esquema crece con la historia.** Los capítulos se escriben paso a paso, y el esquema se amplía cuando una escena real lo necesite, no antes. Ampliaciones previstas: salidas de minijuegos que se pueden perder (`on_fail`), alias para las contrapartes de Mostro.
>
> **Capítulo 1 (8 de diciembre de 2026):** herencia entre capítulos (§13), imágenes de otro capítulo (§8), la app `naranjita` con `receive` y `confirm` (§2.5), `version` y copias en Apklisto que se instalan, se abren (escena de desvío, `detour`) y se desinstalan (§2.1), la animación de instalar (§2.1), las acciones `uninstall`, `copy_address`, `paste` y `send` (§6) y los minijuegos con datos en el guion (§12). Lo comprueba `lint-content`: ver "Capítulo 1" en las reglas.

## 1. Estructura básica

```yaml
chapter: 0                 # Número del capítulo
id: despierta              # Identificador corto
title: Despierta
status: draft              # Informativo; el estado de las tareas vive en el tablero

scenes:
  - id: s1-mensaje         # Único en el capítulo
    kind: phone            # phone | comic | minigame | setup | quiz
    app: teveotodus        # Solo en phone: app con la que empieza la escena (ver §2)
    image: IMG-001         # Solo en comic: id de la imagen (placeholder hasta que llegue)
    minigame: la-ruta-1    # Solo en minigame
    transfer: { to: Yunior, amount: 3450, note: Paquete de pollo }   # Solo en tuzona (ver §2.3)
    clock: "6:40"          # Solo en phone: hora de la barra de estado (ver §2.4)
    battery: 23            # Solo en phone: batería (ver §2.4)
    lines:
      - id: l1             # Único en la escena
        speaker: unknown   # Un id de content/canon/characters.yaml
        text: "Despierta, {nombre}."

      - id: l2
        speaker: guide
        text:              # Texto con género: siempre las tres variantes.
          m: "¿Estás despierto?"   # m/f/n dependen del género del JUGADOR, no de quien habla
          f: "¿Estás despierta?"
          n: "¿Sigues ahí?"

      - id: c1
        choices:           # Una línea es texto O decisión, nunca las dos
          - text: "¿Quién eres?"
            goto: l3       # Una línea de esta escena…
          - text: Ignorar
            goto: s2-cajero  # …o una escena del capítulo

    next: s2-cajero        # Escena siguiente al terminar (opcional en la última)
```

### Cómo avanza una escena

- Las líneas se ejecutan en orden. **Nada avanza solo por tiempo.**
- Una línea con `text` espera a que el jugador toque para seguir (o a la acción de su `await`, ver §6).
- Una línea **sin** `text`, `choices` ni `await` no espera: aplica sus campos (`set`, `salary`, `effect`, `objective`, `goto`) y pasa a la siguiente cuando termina su animación, si tiene.
- Orden dentro de una línea: `if` (si es falso, la línea se salta entera) → `salary`, `effect`, `objective`, `receive` y `confirm` → `text` / `notify` → `await` → `set` → `goto`.
- Al acabar la última línea, la escena sigue por `next`.

### Decisiones (`choices`)

- Las opciones son **botones**. El texto de la opción no se envía como mensaje.
- Si el jugador tiene que "decir" algo en un chat, se escribe una línea con `speaker: player` en el destino del `goto`. Así un botón como "No contestar" o "Ignorar" no aparece como mensaje.

### `goto` en líneas normales

Una línea con `text` (o sin él) puede llevar `goto`: después de mostrarse, salta a esa línea de la escena o a esa escena del capítulo. Sirve para cerrar ramas y volver al mismo hilo.

```yaml
      - id: l5b
        speaker: unknown
        text: "Buena pregunta. Pero no aquí."
        goto: l8
```

Una línea con `choices` no lleva `goto` propio: cada opción lleva el suyo.

### Fin del capítulo y derrota

`next` y `goto` aceptan dos valores reservados además de los ids:

- `end`: termina el capítulo y pasa al siguiente. **El motor no pone pantalla de cierre propia** (cambio del 8 de diciembre de 2026): si el capítulo quiere una, va en el guion, como escenas (en el Prólogo, la pantalla de título "Fin del Prólogo", §8.3, y la portada del capítulo 1 con IMG-010). El motor no inventa ningún texto de cierre.
- `lose`: derrota. Suma 1 a `derrotas`, devuelve el resto del estado a sus valores iniciales (ver §3), apaga y reinicia el indicador, y vuelve a la **primera escena que no sea `setup`**. Se conservan el nombre, el género y **las apps instaladas** (ver §2.1).

### Saltar escenas ya vistas (`skippable`)

El motor muestra un botón **Saltar** desde el primer segundo en toda escena que el jugador ya vio (en cualquier intento anterior). Saltar lleva a `next` con el mismo resultado que jugarla. Una escena con `skippable: false` no se puede saltar nunca.

```yaml
  - id: s5-eleccion
    kind: phone
    app: susurro
    skippable: false
```

Para que saltar no rompa el estado, los `set:` van en escenas con `skippable: false`.

**Saltar una escena aplica el último `salary:` y el último `objective:` de la escena** (sin animación), y su `clock` y `battery` si los tiene. Así el indicador, el panel de objetivos y la barra de estado quedan como si se hubiera jugado. Si esas líneas llevan `if`, cuenta **la última cuyo `if` se cumple** (en el capítulo 1, el momento del indicador depende de `salto`).

## 2. Apps (`app`)

Valores: `lockscreen` · `home` · `apklisto` · `settings` · `messages` · `teveotodus` · `quehay` · `susurro` · `tuzona` · `map` · `notes` · `camera` · `naranjita` · `mostro` · `cashu` · `jade`.

(`naranjita` sustituye a `wallet` desde el capítulo 1; ningún guion usaba `wallet`.)

El teléfono funciona como un Android: una **pantalla de inicio** con los iconos de las apps instaladas y un botón **Atrás** que retrocede una pantalla (§2.2). No hay barra inferior de apps.

- `app` es la app con la que **empieza** la escena. Dentro de la escena, la app en pantalla cambia al tocar una notificación (`await: notification`) o el icono de una app en la pantalla de inicio (`await: {app: …}`).
- `lockscreen`: la pantalla de bloqueo del teléfono: hora y batería (de `clock` y `battery`, §2.4) y notificaciones. **No narra:** el guion no pone ahí textos de `system` para contar la hora o el apagón; eso va en una viñeta antes.
- `home`: la pantalla de inicio, con los iconos de las apps instaladas (§2.1).
- `apklisto`: la tienda de apps del teléfono (parodia de la tienda cubana real). Desde ella se instalan las apps nuevas (`await: {install: …}`, §6).
- `settings`: Ajustes del teléfono (por ejemplo, el diagnóstico que se dejó para luego).
- `teveotodus`: mensajería de todos los días, estatal (pide número, sin cifrado de punta a punta verificable). `quehay`: mensajería común (pide número, cifra los mensajes, pero sabe con quién hablas). `susurro`: mensajería privada (alias, sin número). Ninguna copia una app real.
- `naranjita`: la wallet propia del juego. Se instala desde Apklisto y gana funciones con cada versión (§2.5).

Algunas apps tienen **propiedades** que el motor aplica siempre:

| App | Propiedad | Qué hace | Cómo se desactiva |
|---|---|---|---|
| `tuzona` | `loading` | Tras `await: pay` (el botón **ACEPTAR** del formulario, §2.3) o `await: retry`, la ruedita de carga gira **5 segundos y se para sola**; entonces se muestra la línea siguiente (el error "Servicio no disponible…"). **Excepción consciente** a "nada avanza por tiempo": es respuesta de la interfaz, no de la historia. | No se desactiva |

Los mensajes **se quedan** en todas las mensajerías, también en Susurro: no hay borrado automático.

### 2.1 El teléfono (`phone`)

Bloque opcional arriba del guion. Dice cómo está el teléfono al empezar el capítulo.

```yaml
phone:
  installed: [teveotodus, tuzona, apklisto, settings]   # Iconos de la pantalla de inicio, en orden
  store:                                                 # Apps que ofrece Apklisto en este capítulo
    - app: susurro
      publisher: Equipo Susurro
      text: Mensajería privada. Entras con un alias, sin número.
  chats:                                                 # Chats de ambiente de cada mensajería
    teveotodus:
      - { name: Grupo del barrio, preview: "¿A alguien le llegó la corriente?", sender: Mayra }
      - { name: Familia, preview: Avísame cuando tengas corriente. }
```

- `installed`: apps instaladas al empezar el capítulo. Cada capítulo declara las suyas (el capítulo 1 ya incluye `susurro`). `lockscreen` y `home` no son apps instaladas: siempre existen. **Desde el capítulo 1, `installed` es el mínimo:** el teléfono llega como lo dejó el capítulo anterior y el motor une las dos listas (§13). Sirve también para jugar el capítulo suelto.
- `store`: lo que se ve en Apklisto. `text` es la descripción corta de la app en la tienda (texto simple, sin variantes de género). `publisher` (opcional, texto simple) es quien publica la app; la ficha lo muestra como "Desarrollador". Solo se pueden instalar las apps de esta lista.
- `version` (opcional, texto simple entre comillas, por ejemplo `"1.0"`): la ficha lo muestra como "Versión 1.0".
- `copies` (opcional): **copias** de esa app que salen en la búsqueda junto a ella. Ver "Copias en Apklisto", más abajo.

- `chats`: conversaciones de ambiente por mensajería. `name` y `preview` (último mensaje) son texto simple. Se ven en la lista de chats para que la app parezca usada; no hacen avanzar la historia.
- `sender` (opcional, texto simple): en un chat de **grupo**, quién escribió el `preview` (un nombre de barrio: Mayra, Yoandri, Mercy…). La lista lo muestra como "Mayra: ¿A alguien le llegó…?" y, dentro del chat, encima del mensaje. En chats de una persona (Familia) o canales (Canal oficial) no se pone.
- **Las apps instaladas y los contactos añadidos por alias se conservan tras `lose`**, igual que el nombre y el género (Faro sigue en Susurro, ya con su nombre). Así, tras una derrota, la versión corta de una escena no tiene que repetir la instalación ni el alias.

**Instalar tarda un poco** (nota para el motor, 8 de diciembre de 2026; vale para toda app, también Susurro en el Prólogo): al tocar **Instalar**, la ficha muestra "Descargando…", una pausa, y después "Instalando…", **unos 3 segundos en total**; luego aparece **Abrir** y el icono en la pantalla de inicio. Excepción consciente a "nada avanza por tiempo", como la ruedita de TuZona: es respuesta de la interfaz. No cambia el guion.

#### Copias en Apklisto (`copies`) — capítulo 1

Una app de `store` puede tener **copias**: apps falsas que se parecen a la buena. **Se pueden instalar y abrir**, y el jugador tiene que darse cuenta y **desinstalarlas**.

```yaml
phone:
  installed: [teveotodus, tuzona, apklisto, settings, susurro]
  store:
    - app: naranjita
      publisher: Equipo Naranjita
      version: "1.0"
      text: Wallet de Bitcoin.
      copies:
        - id: naranjita-max                   # Id de la copia: `await: {uninstall: …}` y el icono
          name: Naranjita Max                 # Nombre en la búsqueda, la ficha y el inicio
          icon: naranjita-max                 # app/assets/icons/<icon>.webp
          publisher: Super Apps Gratis 2026
          version: "6.6"                      # Opcional
          text: ¡Duplica tus sats en 24 horas! Bono de bienvenida.
          screen:                             # Lo que se ve al abrirla
            text: Envía tus sats a esta dirección y te los duplicamos.
            button: ¡Duplica tus sats!
            address: true                     # Opcional: muestra la dirección del estafador (ver abajo)
          on_install: { copia: 1 }            # Opcional: `set` al instalarla
          on_uninstall: { copia: 2 }          # Opcional: `set` al desinstalarla
          on_open: s6-copia                   # Opcional: escena de desvío al abrirla (ver abajo)
```

- **En la búsqueda** salen la app y sus copias, cada una con icono, nombre y desarrollador. **Las copias salen arriba, como un anuncio** (con una etiqueta discreta "Anuncio" del motor), y después la app buena. Cada copia tiene ficha propia con su `text`, `version` y **Instalar**.
- **Instalar** una copia la instala de verdad en el teléfono del juego (con la misma animación), pone su icono en la pantalla de inicio y aplica `on_install`. **No cumple** `await: {install: <app>}` de la app buena.
- **Abrirla** (icono o **Abrir**) muestra una pantalla del motor, chillona, con `screen.text` y un botón grande `screen.button`. El botón no hace nada útil (como mucho, un aviso breve de carga) y **no copia nada** al portapapeles. Si hay `on_open`, al abrirla **la primera vez** empieza esa escena de desvío.
- **`screen.address: true`** (opcional, booleano; 8 de diciembre de 2026): la pantalla muestra, debajo de `screen.text`, una **dirección del estafador** en grupos de 4 caracteres, como en Recibir. La genera el motor, no va en el guion: formato `bcrt1q…` (regtest, P2WPKH, bech32 válido) y **distinta de la del jugador**. No sale de la semilla del jugador: el motor la deriva de una clave propia de la copia (por ejemplo, una semilla fija del motor que no se muestra nunca), así es la misma en cada partida y se puede comprobar en los tests. Se guarda por si la copia vuelve (capítulo 7). Como no tiene botón Copiar, no interfiere con `copy_address` ni con `paste`.
- **Desinstalar:** solo las copias se pueden desinstalar. Dos caminos: **mantener pulsado** su icono en la pantalla de inicio → **Desinstalar** → confirmación ("¿Desinstalar Naranjita Max?" · Cancelar / Desinstalar), o el botón **Desinstalar** de su ficha en Apklisto (con la misma confirmación). El icono desaparece y se aplica `on_uninstall`.
- `on_install` y `on_uninstall` son mapas como `set` (§3): variables de `state`, valores enteros. Como no están en una escena, no necesitan `skippable: false`.
- `id` usa minúsculas y guiones, y no coincide con ninguna app de §2. `name`, `publisher`, `version`, `text` y `screen.*` son texto simple. `icon` es el nombre de un archivo de `app/assets/icons/` sin extensión.
- Una copia instalada **se hereda** al capítulo siguiente como cualquier app (§13).
- **Reglas del motor** (8 de diciembre de 2026, tras la revisión del guion del capítulo 1):
  - **Cuándo aparece en la tienda:** las apps de `phone.store` (y sus copias) solo aparecen en Apklisto desde la primera línea que espera `await: {app: apklisto}` o `await: {install: …}` de esa app (en el capítulo 1, `s6-naranjita/l4`). Antes, buscarlas no da resultados.
  - **Cuándo deja de aparecer la copia:** al instalar la app buena, Apklisto deja de ofrecer sus copias (ya no salen en la búsqueda).
  - **Cuándo lanza el desvío:** `on_open` solo lanza la escena de desvío mientras el guion espera la instalación de la app buena (la línea con `await: {install: <app>}`; en el capítulo 1, `s6-naranjita/l5`) y solo la primera vez. Fuera de esa espera, abrir la copia solo muestra su `screen`.

**Escena de desvío (`detour: true`).** Una escena con `detour: true` no está en el hilo normal: solo se llega a ella desde `on_open`. Interrumpe la línea que estaba esperando (por ejemplo, `await: {install: naranjita}`), se juega entera y, **al terminar, el motor vuelve a esa línea**, que sigue esperando. Por eso no lleva `next` ni `goto` a otras escenas. Puede omitir `app`: empieza sobre la pantalla que haya (la de la copia). No se puede saltar.

```yaml
  - id: s6-copia
    kind: phone
    detour: true
    lines:
      - id: l1
        speaker: player
        thought: true
        text: ¿Duplicar los sats? Se lo cuento a Faro.
      # … el jugador escribe a Faro, Faro le llama la atención …
      - id: l9
        await: { uninstall: naranjita-max }
        hint: Mantén pulsado el icono de Naranjita Max en el inicio y toca Desinstalar.
```

### 2.2 Notas para el motor: pantalla de inicio, Atrás y chats

- **Pantalla de inicio:** iconos de `phone.installed` más los instalados durante el capítulo, en una cuadrícula. Sin contadores ni globos de "99+".
- **Desde la pantalla de inicio:** el icono de la app de la escena (o de la última app abierta) siempre la reabre donde estaba. Las demás apps instaladas se pueden abrir solo para mirar; no hacen avanzar la historia.
- **Atrás:** botón visible en las escenas `phone`, salvo en la pantalla de bloqueo, donde no hay Atrás. Retrocede **una pantalla**, como en Android:
  - En una mensajería (`teveotodus`, `quehay`, `susurro`): desde una conversación, vuelve a la **lista de chats** de esa app; desde la lista, vuelve a la **pantalla de inicio**.
  - En las demás apps, también TuZona: vuelve a la pantalla de inicio. Las pantallas interiores de TuZona tienen además su propia flecha en la barra de arriba, que retrocede dentro de la app (§2.3).
  - **Ningún texto del guion lo indica:** mientras una línea espera `await: {app: X}` y el jugador no está en la pantalla de inicio, el motor resalta el botón Atrás en cada pantalla hasta llegar a ella (desde un chat, dos toques: conversación → lista → inicio).
  - No hace avanzar la historia: la línea pendiente sigue esperando hasta que el jugador vuelva a la app y haga lo que pide.
- **El aro de las guías late:** el aro naranja con el que el motor resalta lo que hay que tocar (Atrás y cualquier otra guía) crece y se encoge suavemente, en un ciclo lento (por ejemplo, 1,2 s), para llamar la atención. Es un cambio de tamaño, no un parpadeo: no se enciende y apaga. Si el sistema pide reducir animaciones, el aro queda fijo. No cambia el guion.
- **Apklisto:** para encontrar una app, el jugador toca el buscador; después la tienda puede sugerir el nombre. La ficha muestra icono, nombre, "Desarrollador" (`publisher`, si lo hay), la descripción (`text`) y el botón **Instalar**.
- **Mensajerías con lista de chats** (`teveotodus`, `quehay`, `susurro`): al abrirlas desde su icono muestran la lista de conversaciones, la más reciente arriba. Al tocar una notificación o al empezar una escena en esa app, se abre directamente la conversación de quien habla.
- **A qué chat va cada línea:** las líneas de `unknown`, `guide`, `player` y demás personajes, **sin `from`**, van a la conversación abierta con ese contacto. En Susurro, el contacto añadido por alias es una sola conversación: primero sin nombre (habla `unknown`) y con nombre desde que habla `guide`.
- **Regla de `from`: personas que no son personajes del canon** (vecinos como Yunior, Yoandri, Mayra) y grupos. Una línea con `from` va a la conversación llamada como `from` (por ejemplo, "Grupo del barrio" o "Yunior"), que se crea o se actualiza:
  - Si el `speaker` **no** es `player`, se muestra como **globo recibido** en ese chat, **aunque el `speaker` sea `system`**. Si es un grupo, con `sender` encima del globo. El `speaker` solo sirve para el validador; el nombre visible sale de `from` (y de `sender`).
  - Si el `speaker` es `player`, se muestra como **globo enviado** en el chat `from`: es el jugador quien escribe a esa persona (por ejemplo, por privado a Yunior).
  - Si la línea no lleva `notify` y ese chat no está en pantalla, el motor lo abre (como al tocar "Escribir por privado" en un grupo). Con `notify`, el chat se abre al tocar el banner.
  - Una línea de `system` **sin** `from` sigue siendo texto de sistema: gris, centrado, sin globo (hora, contexto, "¿Lo viste?").
- **Chats de ambiente:** se pueden abrir, de solo lectura, y muestran solo su `preview` como único mensaje (por eso es corto).
- **Chats de grupo:** cada mensaje muestra quién lo escribe (`sender`, §2.1 y §7): el nombre, pequeño, encima del globo, como en cualquier mensajería. En la lista de chats, la vista previa va como "Nombre: mensaje". Si un mensaje de grupo no tiene `sender`, se muestra sin nombre.
- **Los mensajes se quedan** en su conversación entre escenas y tras un salto. Tras `lose` solo se vacían los mensajes: los contactos añadidos por alias se conservan, y los chats de ambiente vuelven a su `preview`.
- **Susurro recién instalada:** se abre sin pedir número, con la lista vacía y el botón "Añadir por alias".

### 2.3 TuZona: transferir (`transfer`)

TuZona imita una app bancaria real, con nombre, logo y colores propios. **Los textos de sus pantallas son del motor** (no van en el guion): nombres de servicios, opciones, etiquetas del formulario y el aviso de decorado. Lo único que pone el guion son los mensajes de `speaker: tuzona` (saldo, errores) y el bloque `transfer`.

1. **Inicio:** el saldo arriba (el mismo que "Tu dinero" del indicador, §4); en la cabecera, **Escanear** y **Recibir**; debajo, una cuadrícula de servicios: Transferir, Balance, Tienda, Regalo, Donar, Electricidad, Telefonía, Impuestos, Gas, Correos, Efectivo en tienda y Mis compras.
   - Solo **Transferir** hace avanzar la historia.
   - **Balance** muestra el mismo saldo (pantalla simple del motor, con flecha para volver); no hace avanzar la historia.
   - Los demás iconos, también Escanear y Recibir, son **de decorado**: al tocarlos, el motor muestra un aviso breve, **"Servicio no disponible."**, y el jugador **se queda donde está** (no vuelve al inicio ni cambia de pantalla).
2. **Transferir:** cuatro opciones: **A un amigo**, **A una cuenta**, **A una tarjeta** y **A una de mis tarjetas**.
   - **A un amigo**: con `friends`, muestra la lista de amigos ("Transferir a un amigo"), con esos nombres. Al tocar uno, abre el formulario. Sin `friends`, abre directamente el formulario.
   - **A una tarjeta**: con `card`, pide **escribir el número de tarjeta** ("Transferir a una tarjeta"; teclado numérico, se aceptan espacios). El motor compara solo las cifras:
     - Si coincide con `card`, el formulario sigue con el resto de datos.
     - Si no, muestra `card_error` como aviso breve y el jugador sigue en el mismo campo para volver a intentarlo. Sin límite de intentos. En el Prólogo, cualquier tarjeta que no sea la de `card` da este error.
     - Sin `card`, abre directamente el formulario, como antes.
   - **A una cuenta** y **A una de mis tarjetas** son de decorado: muestran "Servicio no disponible." y el jugador se queda en Transferir.
3. **Formulario**, con el botón **ACEPTAR**:
   - Del bloque `transfer` de la escena, ya rellenos: **destinatario** (`to`), **importe** (`amount`) y **descripción** (`note`).
   - **Número de tarjeta del destinatario:** el que escribió el jugador; por la vía de amigos, `card`. **Completo**, con sus 16 cifras (cambio del 8 de diciembre de 2026: antes, solo los cuatro últimos). Sin `card`, uno ficticio y fijo del motor.
   - Del motor, ficticios y fijos: **móvil del destinatario** y **tarjeta de origen** (la del jugador), también **completa**, con 16 cifras y Luhn inválido.
   - Al tocar **ACEPTAR** se cumple `await: pay` y empieza la ruedita (`loading`).
4. Tras el error, **Reintentar** (`await: retry`) vuelve a lanzar la ruedita desde el mismo formulario.

**Números de tarjeta: una sola regla.** Todos los números de tarjeta del juego, los del motor (tarjeta de origen, tarjetas de decorado) y los de `transfer.card`, tienen **16 cifras y Luhn inválido**: así ninguno puede coincidir con una tarjeta real. El cálculo se anota en un comentario. Prefijo decidido (8 de diciembre de 2026): 9204, siempre con Luhn inválido.

**Copiar y pegar la tarjeta** (decidido el 8 de diciembre de 2026). Solo motor; no cambia el guion:
- En las mensajerías, una **pulsación larga** sobre un mensaje copia su texto y muestra un aviso breve, "Copiado".
- El campo de tarjeta de "A una tarjeta" tiene un botón **Pegar**: toma lo copiado, se queda solo con las cifras y las pone en el campo. El motor lo compara igual que si se hubiera escrito.

**Pista de la tarjeta y flecha interior.** Mientras se muestra la pista `hint.card` (§6.1), el motor resalta con el aro naranja la **flecha interior** de TuZona (barra de arriba), que vuelve a Transferir para elegir "A un amigo".

```yaml
  - id: s3-tuzona
    kind: phone
    app: tuzona
    transfer:
      to: Yunior            # Destinatario (texto simple)
      amount: 3450          # Importe en CUP (entero). El motor añade "CUP".
      note: Paquete de pollo   # Descripción (texto simple)
      card: "9204 9598 1234 5679"   # Opcional. La única tarjeta que funciona. NO pasa Luhn.
      card_error: Tarjeta no válida. Revisa el número.   # Obligatorio si hay `card`
      friends: [Yunior]     # Opcional. Lista de "A un amigo"
```

- `transfer` va en la escena, solo con `app: tuzona` y solo si alguna línea espera `pay`. `to`, `amount` y `note` son obligatorios.
- `to` y `note` son texto simple (sin variantes de género) y pasan por la comprobación de términos prohibidos y placeholders.
- `amount` va **escrito**, como las cifras del indicador: si sale de un precio (por ejemplo, el del paquete de pollo por transferencia, guardado en `salary.sources.pollo`), se anota en un comentario y se cambia a mano cuando cambie el precio.
- `card` (opcional): texto entre comillas con 16 cifras, en grupos de 4 separados por espacios. **Nunca debe pasar la verificación de Luhn**: así no puede coincidir con una tarjeta real. Se anota el cálculo en un comentario. El número tiene que aparecer en algún mensaje del capítulo (por ejemplo, el vecino lo pasa por chat): si no, el jugador no puede saberlo.
- `card_error` (obligatorio si hay `card`): texto simple del aviso cuando el número no coincide. Corto.
- `friends` (opcional): lista de nombres (texto simple) de "A un amigo". Debe incluir `to`. En el Prólogo es solo `[Yunior]`, y siempre está: así, aunque el jugador no tenga la tarjeta (eligió la otra vía, saltó la escena o perdió los mensajes tras `lose`), siempre hay un camino.
- Sin `transfer`, el formulario sale vacío y el jugador no puede escribir en él: el motor no inventa destinatario, importe ni descripción (sí pone siempre los datos fijos de decorado del punto 3).
- El validador comprueba todo lo anterior y avisa si una escena tiene `transfer` sin línea `await: pay`, o una escena `tuzona` con `await: pay` sin `transfer`. Las de `card`, `card_error` y `friends` se detallan en "Reglas que comprueba `lint-content`".

### 2.4 Barra de estado y pantalla de bloqueo (`clock`, `battery`)

Campos de escena, solo en `kind: phone`. Dicen qué hora y qué batería muestra el teléfono.

```yaml
  - id: s1-telefono
    kind: phone
    app: lockscreen
    clock: "6:40"     # Texto "H:MM", reloj de 12 horas sin a. m./p. m., como la barra de Android
    battery: 23       # Entero de 0 a 100 (por ciento)
```

- Se aplican **al empezar la escena** y se mantienen en las escenas siguientes hasta que otra los cambie. Si la primera escena `phone` no los lleva, el motor usa 6:40 y 23 %.
- La **barra de estado** (siempre visible en las escenas `phone`) y la **pantalla de bloqueo** (en grande) los leen de aquí. La pantalla de bloqueo muestra solo hora, batería y notificaciones: no narra (§2).
- La hora **no corre sola**: cambia solo cuando una escena trae otro `clock`.
- Tras `lose`, vuelven a los de la primera escena que los declare. Saltar una escena los aplica igual (§1).
- No son texto de pantalla con género ni pasan por la comprobación de términos.

### 2.5 Naranjita (`naranjita`, `receive`, `confirm`)

La wallet propia del juego. Como en TuZona, **las pantallas y sus textos son del motor**; el guion pone la versión, los movimientos y lo que dicen los personajes.

```yaml
naranjita:
  version: "1.0"      # Versión instalada en este capítulo (texto entre comillas)
```

- Bloque arriba del guion. Obligatorio si alguna escena usa `naranjita`. Por ahora solo `version`; cada versión nueva añadirá lo suyo. Si `phone.store` ofrece `naranjita` con `version`, es la misma.
- **Pantallas de la versión 1.0** (motor):
  1. **Bienvenida** (solo la primera vez): icono, "Naranjita 1.0" y el botón **Empezar**.
  2. **Inicio:** saldo en sats en grande ("0 sats"), botón **Recibir** y lista de movimientos. **Sin equivalente en dólares ni en CUP**, y sin botón Enviar.
  3. **Recibir:** código QR de la dirección, la dirección completa debajo en grupos de 4 caracteres y el botón **Copiar** (aviso breve "Copiado").
  4. **Ajustes de la app:** "Versión 1.0 · Recibir. Llegarán más funciones con cada versión."
  - En **todas** las pantallas, una banda fija, **pequeña y discreta, abajo**: "Simulador: estos sats no tienen valor real." (Decidido el 8 de diciembre de 2026: la banda se queda, pero ningún personaje la nombra ni habla del Simulador; lo cuentan la banda y el manual.)
  - Las cifras de sats llevan espacio de miles: "21 000 sats".
- **Abrirla la primera vez:** `await: {app: naranjita}` se cumple cuando el jugador toca **Empezar** en la bienvenida y llega al inicio de la app.
- **La semilla y la dirección no van en el guion.** Al instalar Naranjita (`await: {install: naranjita}`), el motor genera **en el teléfono** una semilla BIP-39 nueva (12 palabras, lista inglesa, sin passphrase) y deriva la primera dirección de recibir: BIP84, ruta `m/84'/1'/0'/0/0`, red regtest, formato `bcrt1q…` (P2WPKH, bech32). Se guarda solo en el teléfono. En el capítulo 1 la semilla **no se muestra ni se nombra**. El formato se comprueba en los tests del motor (prefijo `bcrt1q`, checksum bech32 válido, derivación correcta con un vector de prueba conocido), no en `lint-content`.
- **Comprobar el principio y el final:** en Recibir y en la caja de texto tras `paste` (§6), el motor destaca los mismos caracteres del principio y del final de la dirección (recomendado: los tres primeros grupos de 4 y los dos últimos), para que el jugador pueda compararlos.
- En la versión 1.0 todo es **local**: sin red. El motor simula el envío y la confirmación con `receive` y `confirm`.

**Movimientos (`receive`, `confirm`, en una línea):**

```yaml
      - id: l20
        receive: 21000                    # Crea un movimiento entrante Pendiente de 21 000 sats
        speaker: system
        notify: naranjita                 # El banner lo pone el guion, con su texto
        text: Recibiendo 21 000 sats · Pendiente
        await: notification
        hint: Toca el aviso de Naranjita, arriba.

      - id: l22
        confirm: true                     # El último pendiente pasa a Confirmado y suma al saldo
        speaker: guide
        notify: susurro
        text: "Confirmado: ya está apuntado."
```

- `receive: <entero positivo>`: crea un movimiento entrante "Recibido · 21 000 sats" en estado **Pendiente**. No suma al saldo. **No muestra banner por sí solo**: si hace falta, la misma línea lleva `notify: naranjita` y su `text` (así el texto queda en el guion). Tocar ese banner abre Naranjita con el movimiento a la vista.
- `confirm: true`: el último movimiento pendiente pasa a **Confirmado** con una animación breve, y el saldo sube. Sin espera por tiempo: se aplica al llegar a la línea (normalmente, tras el toque que cierra la línea anterior).
- Se aplican como `salary` (antes del `text`, sin esperar toque). Una línea con solo `receive` o `confirm` es válida.
- El saldo y los movimientos de Naranjita se heredan entre capítulos (§13). **El indicador "Tu dinero" no los cuenta**: solo muestra pesos.
- **Saltar no instala ni recibe:** saltar una escena solo aplica `salary`, `objective`, `clock` y `battery` (§1). Por eso una escena con `await: {install: …}`, `receive` o `confirm` lleva `skippable: false`.

## 3. Estado (`state`, `set`, `if`)

Variables enteras del capítulo, declaradas arriba con su valor inicial:

```yaml
state:
  salto: 0       # 0–3
  derrotas: 0    # Solo la cambia `lose`
```

- `set:` en una línea pone valores **absolutos**: `set: { salto: 1 }`.
- `if:` en una línea: `"<variable> <op> <entero>"`, con `op` = `==`, `!=`, `<`, `<=`, `>`, `>=`. Una sola comparación. Si es falsa, la línea se salta entera.

```yaml
      - id: l8
        if: "salto == 0"
        set: { salto: 1 }
        goto: j1-despierta
```

## 4. El indicador "Tu dinero" (`salary`, `hud`)

> **Cambio de enfoque (8 de diciembre de 2026, tras jugar el Prólogo).** El indicador ya no muestra el salario (subía un poco y la pérdida no se notaba): muestra **tu dinero** (el saldo del protagonista, el mismo que en TuZona), el **precio del dólar**, destacado, y lo que alcanza a comprar. El bloque sigue llamándose `salary` y `{salario}` sigue siendo el placeholder, para no romper el motor ni el lint; renombrarlos queda propuesto.

### Bloque de datos

El capítulo que usa el indicador lleva un bloque `salary` arriba del guion. Las cifras se guardan **con su fuente y su fecha de referencia**.

```yaml
salary:
  title: Tu dinero
  rate_label: Tasa informal en elTope  # Ampliado: pie de la línea del dólar
  usd_label: En dólares                # Ampliado: "En dólares: ≈ 13,73 USD"
  buys_label: Alcanza para             # "Alcanza para: 55 huevos · 22 lb de arroz"
  source_note: "Fuente: …"             # Opcional. Ampliado, línea discreta con la fuente, sin marcas
  cup: 7074                            # Tu dinero (saldo) en CUP
  products:
    - { id: huevo, label: huevos }      # "55 huevos"
    - { id: arroz, label: lb de arroz } # "22 lb de arroz"
  sources:                             # Metadatos para quien revisa: no se muestran en el juego
    cup:   { value: 7074, unit: CUP, source: "…", date: "…" }
    rate:  { value: 515, unit: CUP por 1 USD, source: "…", date: "…" }
    huevo: { value: 127, unit: CUP la unidad, source: "…", date: "…" }
    arroz: { value: 319, unit: CUP la libra, source: "…", date: "…" }
    points: [ … ]                      # Opcional: datos reales de partida, con fecha y fuente
    months: { … }                      # Opcional: de dónde sale cada momento (dato, interpolado…)
    pollo: { … }                       # Opcional: precios que solo usa el guion (chat, transfer)
  moments:                             # Una fila por momento
    - id: 2026-03
      label: Marzo de 2026             # Opcional: fecha que muestra el indicador (texto simple)
      rate: 515                        # CUP por 1 USD
      cup: 7074                        # Opcional: saldo en ese momento (si falta, salary.cup)
      usd: 13.73                       # Lo que vale tu dinero en USD
      prices: { huevo: 127, arroz: 319 }   # CUP por unidad
      units:  { huevo: 55, arroz: 22 }     # Lo que compra tu dinero
```

### Cómo se ve

Compacto, en una esquina:

```
Tu dinero · Marzo de 2026
7074 CUP
1 USD = 515 CUP
Alcanza para: 55 huevos · 22 lb de arroz
```

- **La línea del dólar va destacada** (más grande o en negrita que las demás). La forma "1 USD = 515 CUP" la compone el motor con `rate`, como compone "CUP" en el importe de TuZona.
- **Cuando sube el dólar** (un `salary:` con `rate` mayor), la línea muestra un instante una flecha hacia arriba junto a la cifra nueva. Igual que en las tarjetas de precio (§8.2).
- Ampliado (al tocarlo) añade debajo: `rate_label` como pie de la línea del dólar, "`usd_label`: ≈ 13,73 USD" y `source_note`.
- Sin `buys_label`, la línea de productos sale sin etiqueta.

Reglas de las cifras:

- Las cifras de cada momento van **escritas**, no calculadas por el motor: así se revisan en Git.
- **Una sola regla de redondeo:** `usd` = saldo del momento / `rate`, hacia abajo al céntimo; `units`, hacia abajo (no se compra medio huevo); `prices`, al peso más cercano.
- `title`, `rate_label`, `usd_label`, `buys_label` y `source_note` son texto de pantalla. `source_note` dice de dónde salen las cifras **sin nombres de marcas** (por ejemplo, "Fuente: tasa informal publicada. Saldo y precios: estimación del juego."); los nombres reales van en el manual.
- `label` es la fecha que muestra el indicador ("Junio de 2026"). Si varios momentos seguidos tienen `salary:` en líneas sin texto, el indicador los recorre uno a uno, como un contador.
- `cup` en un momento permite que el saldo cambie. **En el Prólogo no se usa:** tu dinero es fijo (7074 CUP) para que se vea que los mismos pesos compran menos.
- En `sources` se puede citar la fuente real (por ejemplo, el medio que publica la tasa), porque no es texto de pantalla. Además de las claves obligatorias, admite claves libres (`points`, `months`, `pollo`) para guardar los datos de partida, qué cifras son interpoladas y precios que solo usa el guion.

### `hud` en la escena

`hud:` muestra el indicador encima de la app o la viñeta **durante esa escena**. Se pone en cada escena donde se ve.

- `hud: salary`: en una esquina; se puede tocar para ampliarlo.
- `hud: salary_center`: en el centro de la pantalla (la derrota).

### `salary` en la línea

`salary: <id de momento>` cambia el indicador (y las tarjetas de precio, §8.2, y `{salario}`) a esa fila. Con `effect: melt`, el cambio se anima con goteo. El momento se mantiene entre escenas hasta el siguiente `salary:` o hasta `lose`.

```yaml
      - id: l3
        salary: 2026-03-sube1
        effect: melt
```

## 5. Efectos (`effect`)

Solo tres:

| Efecto | Dónde | Qué hace |
|---|---|---|
| `glitch` | Línea | Destello naranja: la pantalla se parte un instante. Menos de medio segundo y no más de 3 parpadeos por segundo. Su tamaño crece con `salto`. |
| `melt` | Línea (con `salary`) | Goteo de los números del indicador y de las tarjetas de precio al cambiar de momento. En las tarjetas, el precio viejo se tacha y el nuevo sale destacado con una flecha hacia arriba (§8.2). |
| `grayscale` | Escena (`comic`) | Desatura la viñeta. Su intensidad crece con `salto`. |

## 6. Acciones del jugador (`await`)

`await:` en una línea espera un toque concreto en lugar del toque genérico. Nada de gestos libres.

| Valor | Espera a que el jugador… |
|---|---|
| `tap` | Toque la pantalla (cuando la línea no tiene texto y hay que esperar igual) |
| `notification` | Toque el banner de la notificación de esa línea. Abre su app. |
| `{ app: <app> }` | Toque el icono de esa app en la pantalla de inicio (si está en otra app, primero toca **Atrás** las veces que haga falta, §2.2). Abre la app. Justo después de instalarla, también vale el botón **Abrir** de Apklisto. |
| `{ install: <app> }` | Busque esa app en Apklisto y toque **Instalar** (solo en `apklisto`). La instalación tiene una animación breve, sin esperas por tiempo; después, el icono aparece en la pantalla de inicio. |
| `{ alias: <alias> }` | Escriba o confirme ese alias en "Añadir por alias" (solo en `susurro`) |
| `pay` | En `tuzona`, vaya a **Transferir**, elija **A un amigo** (y al amigo) o **A una tarjeta** (y escriba la de `transfer.card`) y toque **ACEPTAR** en el formulario (§2.3) |
| `retry` | Toque **Reintentar** (solo en `tuzona`) |
| `card` | Toque una tarjeta de precio (`overlays`, §8.2) |
| `{ uninstall: <copia> }` | Desinstale esa copia (`phone.store[].copies[].id`): mantener pulsado su icono en el inicio → **Desinstalar** → confirmar, o **Desinstalar** en su ficha de Apklisto (§2.1). Solo las copias se pueden desinstalar. |
| `copy_address` | En `naranjita`, toque **Recibir** y después **Copiar** (§2.5). La dirección queda en el portapapeles del juego. |
| `paste` | En una mensajería, en la conversación del último personaje que escribió en esa app (en el capítulo 1, Faro), toque **Pegar**. Lo copiado pasa a la caja de texto, con el principio y el final destacados (§2.5). **No envía.** |
| `send` | Toque **Enviar** con lo pegado en la caja. El motor lo muestra como globo del jugador en esa conversación. La línea no lleva `text`: el texto es la dirección. |

```yaml
      - id: l10
        await: { app: susurro }
```

**`install` y `uninstall` ya cumplidos pasan solos:** si al llegar a una línea `await: {install: X}` la app X ya está instalada, o a `await: {uninstall: X}` la copia X ya no está, la línea se cumple sin esperar (regla de motor, 8 de diciembre de 2026).

**Copiar, pegar y enviar** van en ese orden y en líneas separadas, para que entre `paste` y `send` el guion pueda pedir que se compruebe lo pegado:

```yaml
      - id: l12
        await: copy_address
        hint: Toca Recibir y después Copiar.
      - id: l13
        await: { app: susurro }
        hint: Vuelve al inicio con Atrás y abre Susurro.
      - id: l14
        await: paste
        hint: Abre el chat de Faro y toca Pegar.
      - id: l15
        speaker: guide
        text: "¿Empieza y termina igual?"
      - id: l16
        await: send
        hint: Mira el principio y el final, y toca Enviar.
```

- Mientras una línea espera `paste`, en la lista de chats el motor resalta la conversación que toca, y en ella, el botón **Pegar**. Mientras espera `send`, resalta **Enviar**.
- Entre `paste` y `send`, el jugador no puede borrar ni editar lo pegado (la caja es de solo lectura) ni enviar otra cosa.

### 6.1 Pistas (`hint`)

Una línea con `await` puede llevar `hint:`: un **globo de ayuda** para que el jugador no se trabe. Es ayuda opcional: no avanza la historia ni cambia el guion.

```yaml
      - id: l14
        await: { app: apklisto }
        hint: Vuelve al inicio con Atrás y abre Apklisto.

      - id: l2
        speaker: tuzona
        text: "Saldo disponible: {salario}"
        await: pay
        hint:                        # Con `pay`: una pista por pantalla de TuZona
          home: Toca Transferir.
          transfer: Elige A un amigo o A una tarjeta.
          card: "La tarjeta de Yunior está en su chat. Si no la tienes, vuelve con la flecha y elige A un amigo."
          friends: Toca a Yunior.
          form: Revisa los datos y toca ACEPTAR.
```

- **Texto:** simple, corto, una acción. Tono de pista de juego, amable; no es la voz de Faro ni de ningún personaje. Si alguna vez necesita género, lleva bloque `m`/`f`/`n` como cualquier texto.
- **Con `await: pay`**, `hint` puede ser un mapa con una pista por pantalla de TuZona: `home` (inicio), `transfer` (las cuatro opciones), `card` (escribir el número), `friends` (lista de amigos) y `form` (formulario). El motor muestra la de la pantalla en la que está el jugador; si falta, no hay pista en esa pantalla. Con las demás acciones, `hint` es un solo texto.
- En las escenas `setup`, `hint` sigue siendo la nota pequeña debajo del campo (§9), siempre visible. No es un globo.

**Notas para el motor:**
- El globo aparece cuando la línea lleva **unos 15 segundos sin progreso** (el jugador no ha cumplido el `await`), o antes si toca el botón **"?"**, discreto, que se ve mientras haya una pista disponible.
- Va encima de la pantalla, sin taparla entera ni bloquear los toques. Se cierra al tocarlo o al cumplir el `await`.
- Si el jugador sigue parado, el globo puede volver a salir; no se acumulan.
- Con un `hint` por pantalla, el contador se reinicia al cambiar de pantalla.
- No hay texto de pista en el código: si una línea no tiene `hint`, no hay globo ni botón "?".

## 7. Notificaciones (`notify`)

`notify: <app>` muestra la línea como un banner arriba de la pantalla, con el icono de la app, el nombre del `speaker` y el texto.

- `from:` (opcional): texto simple con el nombre de la **conversación** a la que va la línea: un grupo de chat o un vecino que no está en `characters.yaml` (por ejemplo, `from: Yunior`). Con `notify`, el banner lo muestra como remitente **en lugar del** nombre del `speaker`. Con o sin `notify`, la línea es un **globo** en ese chat, recibido o, si habla `player`, enviado; nunca texto de sistema, aunque el `speaker` sea `system` (regla completa en §2.2). Sin variantes de género.
- `sender:` (opcional, solo con `from` cuando `from` es un grupo): texto simple con el nombre de quien escribe dentro del grupo. El banner muestra `from` como título y "Yoandri: texto" debajo; en el chat, el nombre va encima del globo (§2.2). Sin variantes de género.

- Con `await: notification`, tocar el banner abre la app y el mensaje aparece también en el chat.
- Sin `await`, el banner se puede ignorar: el jugador toca para seguir y tocar el banner solo lo cierra.

```yaml
      - id: l3
        speaker: unknown
        notify: teveotodus
        text: "Despierta, {nombre}."
        await: notification

      - id: l2
        speaker: system
        notify: teveotodus
        from: Grupo del barrio
        sender: Yoandri
        text: "¿Alguien sabe si el de la esquina tiene dinero?"

      # Sin `notify`: el jugador escribe por privado a un vecino, y el vecino contesta.
      - id: l3
        speaker: player
        from: Yunior            # El chat al que escribe el jugador
        text: Hola. ¿A cuánto el paquete de pollo?
      - id: l4
        speaker: system         # Globo recibido de Yunior, no texto de sistema
        from: Yunior
        text: 3000 en efectivo.
```

## 8. Viñetas (`kind: comic`)

### 8.0 Imágenes de otro capítulo

`image: IMG-005` es una imagen del propio capítulo: `app/assets/images/<carpeta-del-capítulo>/IMG-005.webp`. Para **reutilizar** una imagen de otro capítulo sin duplicar el archivo en el APK, se pone delante la carpeta de ese capítulo:

```yaml
  - id: s4-imprenta
    kind: comic
    image: 00-prologue/IMG-010     # app/assets/images/00-prologue/IMG-010.webp
```

- Formato: `IMG-NNN` o `<carpeta>/IMG-NNN`, donde `<carpeta>` es una carpeta de `content/chapters/` (por ejemplo, `00-prologue`).
- Vale igual en escenas `comic` y en el fondo de un minijuego (§12).

### 8.1 Notas para el motor: cómo se lee una viñeta

Como un cómic, en dos tiempos:

1. **Primero, la imagen sola**, a pantalla completa y sin texto encima, para mirarla.
2. **Al tocar**, la imagen se oscurece y el `text` de la primera línea aparece **encima, en la parte de abajo**, en un recuadro de cómic. Cada toque siguiente cambia al texto de la línea siguiente; la imagen sigue oscurecida.

- Las líneas sin `text` (por ejemplo, `salary` con `melt`) no oscurecen ni muestran recuadro: hacen su animación sobre lo que haya en pantalla.
- Los banners (`notify`) salen arriba, como en el teléfono, y no cambian el oscurecido.
- Con `overlays` en `zone: bottom`, el recuadro de texto va justo encima de la zona de tarjetas, sin taparlas.
- Con `hud`, el indicador queda por encima del oscurecido, siempre legible.
- El oscurecido no es `grayscale`: los dos se suman en los saltos.
- **Banda oscura para el texto:** el recuadro de abajo va siempre sobre una banda oscura semitransparente del motor, a lo ancho, para que el texto se lea aunque la imagen esté llena hasta abajo (por ejemplo, la portada del capítulo 1, IMG-010, la imprenta).
- No cambia el guion: ningún campo nuevo.

### 8.2 Viñetas con tarjetas (`overlays`)

Una escena `comic` puede llevar tarjetas de interfaz en una zona fija de la pantalla, fuera de la imagen. El precio de cada tarjeta sale del momento actual del indicador (§4).

```yaml
    overlays:
      zone: bottom            # top | bottom
      cards:
        - product: huevo      # Un id de salary.products
          text: Huevo, la unidad
        - product: arroz
          text: Arroz, la libra
```

**Notas para el motor: el precio que sube** (8 de diciembre de 2026, tras jugar). Al cambiar de momento con `melt`, en cada tarjeta cuyo precio sube:

- el **precio viejo** se queda visible, más pequeño y **tachado**;
- el **precio nuevo** aparece al lado, **destacado** (más grande o en negrita), con una **flecha hacia arriba**;
- se queda así hasta el siguiente cambio de momento, que vuelve a hacer lo mismo con la cifra de ese momento.

Así se entiende que el precio subió, no que cambió sin más. Si hace falta, el guion añade una línea breve que lo cuente (en el Prólogo: "El vendedor subió el precio mientras mirabas."). Sin campos nuevos.

### 8.3 Pantalla de título (`title_card`)

Una escena `comic` con `title_card: true` y **sin `image`** es una pantalla de título: fondo oscuro liso, el `text` de cada línea **centrado y grande**, sin recuadro de cómic y sin oscurecido (no hay imagen). Cada toque pasa a la línea siguiente. Sirve para "Fin del Prólogo" y similares.

```yaml
  - id: s7-fin
    kind: comic
    title_card: true
    lines:
      - id: l1
        speaker: system
        text: Fin del Prólogo
    next: s7-capitulo1
```

- Sin `hud`, sin `overlays` y sin panel de objetivos.
- La portada de un capítulo es una viñeta normal (con `image`); el título va en el guion y el motor lo pone sobre la banda oscura de §8.1, así la imagen no necesita zona libre.

## 9. Creación del personaje y pruebas

### `kind: setup`

Pantallas de configuración del teléfono. Cada línea con `input:` es una pantalla. Sus textos no llevan variantes de género (aún no se sabe).

```yaml
  - id: s0-configura
    kind: setup
    lines:
      - id: nombre
        speaker: system
        input: name                  # 1–20 caracteres
        title: Configura tu teléfono
        text: "¿Cómo te llamas?"
        hint: Puede ser un apodo. No hace falta tu nombre real.
      - id: genero
        speaker: system
        input: gender
        text: "¿Cómo quieres que te hablemos?"
        options: { m: Chico, f: Chica, n: Prefiero no decirlo }
        hint: Solo cambia cómo te habla el juego. Puedes cambiarlo después en Ajustes.
```

### `kind: quiz`

Abre un conjunto de preguntas de `questions.yaml` (ver [questions.md](questions.md)). El motor muestra los botones de empezar y dejarlo para luego; con el primero hace un `glitch` y abre la prueba.

```yaml
  - id: s6-diagnostico
    kind: quiz
    quiz: diagnostic       # Id del conjunto en questions.yaml del capítulo
    next: s7-gracias       # Al terminar
    on_skip: s7-luego      # Con "Ahora no"
```

## 10. Objetivos (`objective`)

Un **panel pequeño** con el objetivo del momento: una línea, en imperativo y sin punto final ("Saca efectivo en el cajero"). Da estructura al día y le dice al jugador para qué hace lo que hace.

```yaml
      - id: l7
        speaker: system
        from: Yunior
        text: Te lo guardo hasta el mediodía.
        objective: Saca efectivo en el cajero

      - id: l1
        speaker: guide
        text: Antes de enseñarte nada, déjame ver qué sabes.
        objective: null       # Oculta el panel
```

- `objective` va en una **línea**. Se aplica al llegar a ella (junto a `salary` y `effect`, §1) y se mantiene en las escenas siguientes hasta otro `objective`.
- Es texto de pantalla (simple o con `m`/`f`/`n`): corto, una acción.
- `objective: null` oculta el panel. Al empezar el capítulo y tras `lose` no hay objetivo.
- Saltar una escena aplica su último `objective` (§1).

**Notas para el motor:**
- El panel va arriba, debajo de la barra de estado, con un icono discreto de objetivo y el texto; no tapa el indicador, ni las tarjetas de precio, ni el recuadro de las viñetas. Se ve en las escenas `phone` y `comic`; no en `setup`, `quiz` ni en las pantallas de título (§8.3).
- Al cambiar, el objetivo anterior se tacha un instante y entra el nuevo, con una animación breve (sin sonido de logro). No es naranja: el naranja es de Faro y de las guías.
- No es una pista: no lleva globo ni "?".

## 11. Pensamientos (`thought`)

Una línea de `speaker: player` con `thought: true` es un **pensamiento** del protagonista, no un mensaje.

```yaml
      - id: l2
        speaker: player
        thought: true
        text: Tremenda hambre. Déjame escribirle a Yunior a ver a cuánto lo tiene.
```

- En una escena `phone`, sale como **nube de pensamiento** encima de la pantalla (no es un globo del chat ni se guarda en ninguna conversación). Se cierra al tocar, como cualquier línea.
- En una escena `comic`, el recuadro de texto tiene forma de nube en lugar de rectángulo.
- Solo con `speaker: player` y con `text`. No lleva `from`, `sender` ni `notify`.
- Si el texto tiene género, lleva `m`/`f`/`n` como cualquier otro.

## 12. Minijuegos (`minigames`, `kind: minigame`)

Las cifras y los textos de los minijuegos **viven en el guion**, no en el código: así se revisan en Git y pasan por las comprobaciones de género, términos prohibidos y placeholders. El motor pone la mecánica, los dibujos y las animaciones.

### 12.1 La escena

```yaml
  - id: s2-trueque
    kind: minigame
    minigame: barter          # Id de un minijuego del bloque `minigames`
    image: IMG-002            # Opcional: fondo (el motor lo oscurece). Admite <carpeta>/IMG-NNN (§8.0)
    next: s2-cazuela
```

- No lleva `lines`, `app`, `clock`, `battery`, `hud` ni `overlays`. No se ve el panel de objetivos.
- **Al completarse, sigue por `next`.** Los minijuegos de este tipo no se pierden: no hay `on_fail`.
- Si se cierra la app a mitad, se retoma al principio del minijuego (o en su estado, si el motor lo guarda).
- Como cualquier escena ya vista, se puede saltar (§1): lleva a `next`.

### 12.2 El bloque `minigames`

Arriba del guion, un mapa `id → minijuego`. Cada minijuego tiene `type` (`barter` | `auction`; `press` se retiró el 8 de diciembre de 2026) y los campos de su tipo. Todos los textos son texto de pantalla (simple o con `m`/`f`/`n`, porque dependen del género del jugador).

### 12.3 `type: barter` (el trueque)

Una cuadrícula de vecinos; cada uno **tiene** algo y **quiere** algo. El jugador pregunta y ofrece hasta tener el objeto `goal`.

```yaml
minigames:
  barter:
    type: barter
    intro: Tu jaba tiene una lámpara. El pollo lo tiene Yunior.   # Opcional, recuadro al empezar
    labels:                         # Textos de la interfaz
      counter: Cambios              # "Cambios: 3"
      bag: Tu jaba
      wants: Quiere                 # "Quiere: ?" hasta preguntar; luego "Quiere: café"
      ask: Preguntar
      offer: Ofrecer
      close: Cerrar
    items:                          # Objetos del minijuego. Iconos planos del motor, por id
      - { id: lampara, label: lámpara recargable, divisible: false }
      - { id: huevos, label: huevos, divisible: true }
    start: { lampara: 1 }           # Jaba al empezar: id → cantidad
    goal: pollo                     # Se gana al tener este objeto en la jaba
    neighbors:
      - id: rolando
        name: Rolando
        has: { item: huevos, qty: 30 }      # Lo que da, entero
        wants: { item: lampara, qty: 1 }    # Lo que pide a cambio
        ask: "—Con estos apagones, lo que quiero es una lámpara."      # Al tocar Preguntar
        refuse: "—Eso no. ¿No tendrás una lámpara?"                    # Si le ofreces otra cosa
        accept: "—¡Una lámpara! Toma, el cartón entero."               # Al aceptar
        too_few: "—…"               # Opcional (objeto divisible): ofreces menos de `qty`
        too_many: "—…"              # Opcional (objeto divisible): ofreces más; toma `qty` y el resto se queda en la jaba
        offer:                      # Opcional: trato que hay que confirmar antes de cerrarlo
          text: "—…"                # Lo que dice el vecino
          thought: "…"              # Pensamiento del jugador antes de decidir
          accept: Aceptar el trato  # Botón
          decline: Mejor no         # Botón
          declined: "—…"            # Opcional: lo que dice si no aceptas
    dead_end:                       # Callejón sin salida
      text: "…"
      button: Empezar el trueque otra vez
    hints:                          # Pistas por niveles, en orden
      - Toca a un vecino y pregúntale qué quiere.
```

- **Un cambio:** el jugador ofrece un objeto de su jaba (con un selector −/+ si es `divisible`). Si es el `wants.item` del vecino y la cantidad llega a `wants.qty`, el vecino dice `accept`, se lleva `wants.qty` y da todo su `has`; el contador sube. Si no, dice `refuse` (o `too_few`). Cada vecino cambia **una sola vez**; después, su tarjeta queda marcada como hecha.
- **`offer`:** si el vecino lo tiene, al ofrecerle lo que quiere el motor muestra primero `offer.text` y `offer.thought`, con los botones `accept` y `decline`. Solo con `accept` se hace el cambio.
- **Callejón sin salida:** si el `goal` no está en la jaba y **ningún vecino que queda quiere nada de lo que hay en ella**, el motor muestra `dead_end.text` y el botón `dead_end.button`, que devuelve todo (jaba, vecinos y contador) al estado inicial.
- **Pistas:** globo tras unos 15 s sin un cambio nuevo, o al tocar "?". Cada vez la siguiente de la lista; al llegar a la última, se repite esa.
- Los objetos no divisibles se ofrecen enteros (cantidad 1 de una vez).

### 12.4 `type: auction` (la imprenta y la subasta)

> 8 de diciembre de 2026, tras jugar el capítulo 1. Sustituye a `type: press`, que se retiró: `lint-content` da error si un minijuego lo usa.

En la placita hay **pocos pollos** y **más vecinos que pollos**. Cada vecino puja con sus pesos; se llevan los pollos las pujas más altas. Una imprenta cambia cuántos pesos tiene cada uno. El minijuego avanza por **pasos**, cada uno con sus cifras **escritas** (como `salary.moments`). **Nada se calcula en el motor:** el lint comprueba que las cifras cuadran.

**Regla de la subasta** (la misma en todo el minijuego): cada vecino que puja ofrece **todo lo que tiene para el pollo** (`pocket`). Se llevan un pollo las **N pujas más altas**, con N = pollos en la placita. **Todos pagan lo mismo:** la puja más baja de las que se llevan pollo. Esa cifra es el precio.

```yaml
minigames:
  press:                            # Id del minijuego (la imprenta)
    type: auction
    labels:                         # Textos de la interfaz
      goods: Pollos en la placita   # "Pollos en la placita: 3", con iconos
      price: Precio del pollo       # "Precio del pollo: 100 pesos"
      pocket: Para el pollo         # En cada tarjeta: "Para el pollo: 150 pesos"
      money: pesos                  # Unidad. Nunca "CUP": no son las cifras del indicador
      you: Tú                       # Nombre de la tarjeta del jugador
      won: Se lleva uno             # Marca en la tarjeta tras una subasta
      lost: Sin pollo
      bag: Tu jaba                  # "Tu jaba: 1 pollo" (solo si `bag` > 0)
      print: Imprimir               # Botones
      bid: Pujar
      watch: Mirar la subasta
      buy: Ir a la placita
      finish: Terminar
    item: { one: pollo, many: pollos }
    bidders:                        # Tarjetas de bolsillo, en orden. Exactamente una con player: true
      - { id: tu, player: true }
      - { id: rolando, name: Rolando }
      - { id: mayra, name: Mayra }
    hints:                          # Una pista por cada botón que se espera
      predict: Elige lo que crees que va a pasar.
      print: Toca Imprimir.
      bid: Toca Pujar.
      watch: Toca Mirar la subasta.
      buy: Toca Ir a la placita.
      finish: Toca Terminar.
    phases:
      - id: f1
        title: Pesos para todos     # Opcional, cabecera pequeña
        start:                      # Estado al empezar la fase (reinicia todo; jaba a 0)
          goods: 3
          price: 100
          pocket: { tu: 120, rolando: 150, mayra: 100 }
        steps:
          - say: "…"                # Globo de Faro. Avanza con un toque
          - predict:                # Pregunta con botones (una por minijuego)
              text: "¿Qué pasa con el precio?"
              options:
                - { text: Sube., correct: true }
                - { text: Se queda igual. }
          - print:                  # Espera "Imprimir". Cambian los bolsillos escritos
              pocket: { tu: 240, rolando: 300, mayra: 200 }
          - auction:                # Espera "Pujar" (o "Mirar la subasta" si el jugador no puja)
              text: "Al día siguiente, en la placita…"
              bidders: [rolando, mayra] # Opcional: quién puja. Por defecto, todos
              price: 200            # Con 3 pollos y 2 pujas, las dos se llevan uno; la más baja, 200
              winners: [rolando, mayra]
          - verdict:                # Respuesta a la predicción
              right: "Eso. …"
              wrong: "Mira la placita. …"
          - news:                   # Narración, recuadro. Avanza con un toque
              text: "Esta semana llegaron menos pollos."
              goods: 2              # Opcional: cambia los pollos
              pocket: { mayra: 90 } # Opcional: cambia bolsillos
          - buy:                    # Espera "Ir a la placita": el jugador compra sin subasta
              text: "…"
              price: 100            # Lo que paga por cada pollo
              goods: 2              # Pollos que quedan
              pocket: { tu: 320 }   # Lo que le queda
              bag: 1                # Pollos en su jaba
          - finish: true            # Espera "Terminar": fin del minijuego
```

**Pantalla (vertical):**
- **Arriba, la placita:** "Pollos en la placita: N" con N iconos de pollo, y la tarjeta **Precio del pollo**, que cambia como los precios del Prólogo (precio viejo tachado, nuevo destacado con flecha, goteo).
- **Centro, la imprenta:** dibujada por el motor, en la línea de `00-prologue/IMG-010`, con el botón grande **Imprimir** (la palanca). Encima, el globo de Faro con los `say`.
- **Abajo, las tarjetas de bolsillo** (`bidders`): nombre y "Para el pollo: 150 pesos". Al cambiar un bolsillo, el número viejo se tacha. En una `auction`, cada tarjeta que puja muestra su puja (igual a su bolsillo); después, las ganadoras se marcan con `won` y las demás con `lost`. Las que no pujan, atenuadas. La del jugador, destacada, con su jaba si tiene pollos.

**Pasos:** cada paso es un mapa con **una** de estas claves: `say`, `predict`, `print`, `auction`, `verdict`, `news`, `buy` o `finish`. Esperan un botón (y muestran su pista de `hints`): `predict`, `print` (Imprimir), `auction` (Pujar si el jugador está en `bidders`; si no, Mirar la subasta), `buy` (Ir a la placita) y `finish` (Terminar). `say`, `verdict` y `news` avanzan con un toque.

**Cifras:** solo cambian los campos que se escriben; el resto sigue como estaba. Una `auction` **no descuenta** pesos ni pollos: muestra quién se lo llevaría ese día al precio que sale. La única compra que descuenta es `buy`, que escribe lo que queda.

**Reglas que comprueba `lint-content`:**
- `type: auction` admitido; `type: press` es error ("press se retiró: usa auction").
- `labels` con todas las claves del ejemplo; `item` con `one` y `many`; `bidders` lista no vacía con ids únicos (minúsculas), `name` en todos menos en el jugador, y **exactamente uno** con `player: true`; `hints` con `predict`, `print`, `bid`, `watch`, `buy` y `finish`.
- `phases`: lista no vacía; cada fase con `id` único, `start` (`goods`, `price` y `pocket` de **todos** los `bidders`) y `steps`. Cada paso con exactamente una clave permitida. Hay un `finish` en la última fase.
- Cifras: `goods` y `price`, enteros positivos; `pocket` y `bag`, enteros desde 0, con ids de `bidders`.
- `auction`: `price` y `winners` obligatorios; `bidders` opcional, ids de `bidders`. Con los bolsillos vigentes en ese paso: **error** si `winners` no son exactamente las N pujas más altas (N = `goods` vigente; si pujan N o menos, todos), si `price` no es la puja más baja de `winners`, o si hay **empate en el corte** (la N-ésima puja igual a la siguiente).
- `buy`: `price`, `goods`, `pocket` y `bag` obligatorios. **Aviso** si `goods` no es el anterior menos lo comprado, o si el bolsillo del jugador no baja en `price` × pollos comprados (aviso, no error: en el capítulo 1 es exacto).
- `predict`: una sola por minijuego, con una sola opción `correct: true`, y un `verdict` después.
- Textos que pasan por género, términos prohibidos y placeholders: `labels`, `item.*`, `bidders[].name`, `hints`, `title`, `say`, `predict.text`, `options[].text`, `auction.text`, `verdict.*`, `news.text` y `buy.text`.

**Accesibilidad:** el goteo del precio dura lo mismo que en la placita (§8.2); con animaciones reducidas, el precio cambia sin goteo y con la flecha. Las pujas aparecen a la vez, sin subasta animada.

## 13. Entre capítulos (`inherit`)

Desde el capítulo 1, cada capítulo **continúa** el anterior: el teléfono, la wallet y algunas variables llegan como quedaron.

```yaml
chapter: 1
id: el-dinero-que-se-derrite
title: El dinero que se derrite
inherit: [salto]        # Variables que toman el valor final del capítulo anterior
state:
  salto: 0              # Valor si no hay capítulo anterior (capítulo jugado suelto, pruebas)
  copia: 0             # Naranjita Max: 0 = no instalada, 1 = instalada, 2 = desinstalada
```

- **`inherit`** (arriba del guion, opcional): lista de variables. Cada una toma el valor que tenía **al terminar el capítulo anterior** (el de `chapter` − 1). Si no hay valor, usa el de `state`. Las variables que no están en `inherit` empiezan con su valor de `state`.
- Tras `lose` en un capítulo con `inherit`, esas variables vuelven al valor **heredado**, no al de `state`.
- **Se hereda siempre, sin campo:**
  - el nombre y el género;
  - las **apps instaladas**: el motor une las que ya había con `phone.installed` del capítulo (primero las heredadas, en su orden; después las nuevas de `installed`);
  - los **contactos** añadidos por alias y los **mensajes** de todas las conversaciones. Si `phone.chats` declara un chat que ya existe (mismo `name`), se conservan sus mensajes y su `preview` no lo cambia: `phone.chats` solo rellena los chats que faltan;
  - **Naranjita**: versión instalada, semilla, dirección, saldo y movimientos;
  - el diagnóstico aplazado en Ajustes, si quedó pendiente.
- **Capítulo jugado suelto** (sin el anterior): las apps son las de `phone.installed`, Naranjita no está instalada, y la conversación de cada personaje (por ejemplo, Faro en Susurro, con su nombre) se crea al llegar su primer mensaje.
- **No se hereda:** el objetivo (empieza oculto), el momento del indicador (cada capítulo lo pone con `salary:`), `clock` y `battery` (los de la primera escena `phone`) y las variables que no estén en `inherit` (por ejemplo, `derrotas`).

## Reglas que comprueba `lint-content`

**Errores (el lint falla):**
- Faltan campos obligatorios (`chapter`, `id`, `title`, `scenes`; `id` y `kind` en cada escena; `id` en cada línea).
- Ids repetidos (escenas en el capítulo, líneas en la escena).
- `kind` o `app` con un valor no permitido.
- (Ver también "Capítulo 1", más abajo: herencia, Naranjita y minijuegos.)
- `speaker` que no existe en `characters.yaml`.
- `choices` vacío.
- Escena `comic` con `image` que no sigue el formato `IMG-NNN`; escena `minigame` sin `minigame`.
- Texto con género al que le falta alguna de las variantes `m`, `f`, `n`, o con alguna vacía.
- `goto`, `next` u `on_skip` que apuntan a algo que no existe.
- Placeholders desconocidos (los permitidos son `{nombre}` y `{salario}`).
- Términos de `forbidden-terms.yaml` con `severity: error` **en los guiones**.
- Semillas con palabras fuera de la lista BIP-39 en inglés o con un checksum no válido.

**Campos ampliados (Prólogo):**
- `kind` admite `setup` y `quiz`; `app` admite `lockscreen`, `teveotodus`, `quehay` y `susurro`.
- **Líneas:** una línea necesita al menos uno de `text`, `choices`, `await`, `salary`, `effect`, `set`, `goto` (sustituye a la regla "text o choices"). `text` y `choices` nunca juntos; `choices` nunca con `await` ni con `goto` de línea. Si hay `text`, hace falta `speaker`.
- `goto` de línea y de opción, y `next`, aceptan ids de la escena o del capítulo, o los valores reservados `end` y `lose`.
- **Estado:** `set` e `if` solo usan variables declaradas en `state`; los valores de `state` y de `set` son enteros; `if` sigue la forma `"<variable> <op> <entero>"` con un operador válido.
- **Indicador:** `hud` vale `salary` o `salary_center`, y el capítulo tiene bloque `salary`. Cada `salary:` de línea apunta a un `moments[].id` que existe. Cada momento tiene `rate`, `usd`, `prices` y `units`, con una entrada por cada producto de `salary.products`. `salary.sources` tiene `cup`, `rate` y cada producto, cada uno con `value`, `source` y `date`; `sources.cup.value` es igual a `cup`.
- **Efectos:** `effect` de línea vale `glitch` o `melt`; `effect` de escena vale `grayscale` y solo en escenas `comic`. `melt` solo en líneas con `salary`.
- **`await`:** `tap`, `notification`, `pay`, `retry`, `card`, `{app: <app válida>}`, `{install: <app>}` o `{alias: <texto>}`. `pay` y `retry` solo en escenas `tuzona`; `alias` solo si la app en pantalla puede ser `susurro`; `card` solo en escenas con `overlays`; `notification` solo en líneas con `notify`.
- **`notify`:** vale una app válida y la línea tiene `speaker` y `text`.
- **`overlays`:** solo en `comic`; `zone` es `top` o `bottom`; cada tarjeta tiene `text` y un `product` que existe en `salary.products`.
- **`setup`:** cada `input` vale `name` o `gender`; `input: gender` lleva `options` con `m`, `f` y `n`; los textos de `setup` (`title`, `text`, `hint`, `options`) son texto simple, sin bloque m/f/n.
- **`quiz`:** lleva `quiz`, `next` y `on_skip`; el id existe como conjunto en el `questions.yaml` del mismo capítulo.
- `skippable` es booleano.
- `from` es texto simple y va en líneas con `speaker` y `text` (con o sin `notify`, ver §2.2); `moments[].label` es texto simple y `moments[].cup` es un número. `salary.sources` admite claves libres (`points`, `months`) sin comprobarlas.
- Los términos prohibidos, los placeholders y las variantes de género se comprueban también en `notify`, `title`, `hint`, `options`, `from`, `overlays.cards[].text`, `salary.title`, `salary.rate_label`, `salary.source_note`, `salary.products[].label` y `salary.moments[].label`. **No** en `salary.sources` (metadatos que pueden citar fuentes reales).

**El teléfono como Android** (8 de diciembre de 2026):
- `app` admite `home`, `apklisto` y `settings`.
- `await` admite `{install: <app>}`. La app es válida, está en `phone.store` y no es `lockscreen`, `home` ni `apklisto`. Solo va donde la app en pantalla puede ser `apklisto` (la inicial de la escena o abierta antes con `await: {app: apklisto}`).
- `await: {app: <app>}` no admite `lockscreen` ni `home`.
- **`phone`:** si existe, es un mapa con `installed` (lista de apps válidas, sin repetir, sin `lockscreen` ni `home`), `store` opcional (lista de `{app, text}` con `publisher` opcional, con app válida que no esté en `installed`) y `chats` opcional (claves `teveotodus`, `quehay` o `susurro`; cada chat con `name` y `preview`).
- Los textos de `phone.store[].text`, `phone.store[].publisher`, `phone.chats.*[].name`, `phone.chats.*[].preview` y `phone.chats.*[].sender` son texto simple y pasan por la comprobación de términos prohibidos y placeholders.
- `keep` ya no existe: es error ("Susurro ya no borra mensajes").

**Grupos y transferencias** (8 de diciembre de 2026):
- **`sender`:** admitido en `phone.chats.*[]` y en líneas. Texto simple. En líneas, solo con `from`.
- **`transfer`:** solo en escenas `phone` con `app: tuzona`; es un mapa con `to`, `amount` y `note` (más `card`, `card_error` y `friends`, opcionales: ver abajo); `to` y `note`, texto simple; `amount`, entero positivo. Aviso si una escena tiene `transfer` y ninguna línea con `await: pay`, o al revés (una escena `tuzona` con `await: pay` sin `transfer`).

**Tarjeta, amigos y pistas** (8 de diciembre de 2026):
- **`transfer`** admite además `card`, `card_error` y `friends` (todos opcionales), sin otras claves.
  - `card`: texto con exactamente 16 cifras (se admiten espacios); **error si pasa la verificación de Luhn**.
  - `card_error`: texto simple; obligatorio si hay `card`; error si está sin `card`.
  - `friends`: lista no vacía de textos simples, sin repetir, que incluye `to`.
  - Aviso si las cifras de `card` no aparecen en ningún `text` del capítulo (el jugador no podría saberlas).
  - `card_error` y cada nombre de `friends` pasan por la comprobación de términos prohibidos y placeholders.
- **`hint`** se admite también fuera de `setup`, **solo en líneas con `await`**. Es texto (simple o con `m`/`f`/`n`). Con `await: pay` puede ser un mapa cuyas claves son `home`, `transfer`, `card`, `friends` o `form`, cada una con un texto. Pasa por las comprobaciones de términos prohibidos, placeholders y género.
- Aviso si una línea con `await` no tiene `hint` (salvo en `setup`).

**Reloj, objetivos, pensamientos y pantallas de título** (8 de diciembre de 2026, tras jugar el Prólogo):
- **`clock`** (escena): solo en `kind: phone`; texto con forma `H:MM` (hora de 1 a 12, minutos de 00 a 59). **`battery`** (escena): solo en `kind: phone`; entero de 0 a 100.
- **`objective`** (línea): texto (simple o `m`/`f`/`n`) o `null`. Añadirlo a las acciones de línea (`LINE_ACTIONS`), para que una línea con solo `objective` sea válida. Pasa por las comprobaciones de términos prohibidos, placeholders y género. Aviso si el texto pasa de unos 40 caracteres.
- **`thought`** (línea): booleano; si es `true`, la línea tiene `speaker: player` y `text`, y no lleva `from`, `sender` ni `notify`.
- **`title_card`** (escena): booleano; solo en `kind: comic`; con `title_card: true` no se avisa de "escena de cómic sin 'image'", y es error si lleva `image`, `hud` u `overlays`.
- **`salary.usd_label`** y **`salary.buys_label`**: texto de pantalla opcional; pasan por las comprobaciones de términos y placeholders, como `title` y `rate_label`.

**Capítulo 1** (8 de diciembre de 2026). Lo comprueba `lint-content`:
- **`inherit`:** lista de nombres; cada variable está en el `state` del capítulo y en el del capítulo anterior (`chapter` − 1). Error si el capítulo 0 lleva `inherit`.
- **`image`:** admite `IMG-NNN` o `<carpeta>/IMG-NNN`; la carpeta existe en `content/chapters/`. Aviso si la carpeta es la del propio capítulo. Vale en escenas `comic` y `minigame`.
- **`app`:** `naranjita` sustituye a `wallet` en `APPS`. Vale en `app`, `await: {app: …}`, `await: {install: …}`, `notify` y `phone.store`.
- **Bloque `naranjita`:** mapa con solo `version` (texto). Obligatorio si alguna escena o `await` usa `naranjita`. Si `phone.store` ofrece `naranjita` con `version`, coinciden.
- **`phone.store[]`:** admite `version` (texto simple) y `copies` (lista). Cada copia: `id`, `name`, `publisher`, `text` y `screen` (`text` y `button`; `address` opcional, booleano) obligatorios; `icon`, `version`, `on_install`, `on_uninstall` y `on_open` opcionales; sin otros campos. `id`: minúsculas y guiones, único, distinto de las apps de `APPS`. Textos simples; pasan por términos prohibidos y placeholders. `icon`: existe `app/assets/icons/<icon>.webp`. `on_install` y `on_uninstall`: variables de `state`, valores enteros. `on_open`: una escena del capítulo con `detour: true`.
- **`detour`** (escena): booleano. Una escena con `detour: true` es `phone`, no lleva `next` ni `goto` a otras escenas, puede omitir `app`, no se puede saltar y solo se llega a ella por `on_open` (aviso si ninguna copia la usa). Error si un `next` o `goto` apunta a ella.
- **`await: {uninstall: <id>}`:** el id es el de una copia de `phone.store[].copies`. Aviso si no hay antes en el capítulo un modo de instalarla (es decir, si la copia no está en el `store`).
- **`await`:** admite `copy_address`, `paste` y `send`. `copy_address` solo donde la app en pantalla puede ser `naranjita`; `paste` solo donde puede ser una mensajería (`teveotodus`, `quehay`, `susurro`) y después de un `copy_address` en el capítulo; `send` solo después de un `paste` en la misma escena. Ninguna de las tres lleva `text`.
- **`receive`** (línea): entero positivo. **`confirm`** (línea): `true`; error si no hay un `receive` antes en el capítulo. Las dos se añaden a `LINE_ACTIONS`. Error si el capítulo usa cualquiera y no tiene bloque `naranjita`.
- **Escenas que no se pueden saltar:** aviso si una escena con `await: {install: …}`, `receive` o `confirm` no lleva `skippable: false` (saltarla no instala ni recibe, §2.5).
- **`minigames`:** mapa `id → minijuego` con `type` `barter` o `auction` (§12.4; `press` se retiró y es error). El `minigame` de cada escena existe en el bloque. Aviso si un minijuego no lo usa ninguna escena. Una escena `minigame` no lleva `lines`, `app`, `clock`, `battery`, `hud` ni `overlays`.
  - `barter`: `labels`, `items` (ids únicos; `label` y `divisible` booleano), `start` (ids de `items`, enteros positivos), `goal` (id de `items`), `neighbors` (ids únicos; `name`, `has`, `wants` con `item` de `items` y `qty` entero positivo; `ask`, `refuse` y `accept` obligatorios; `too_few` y `too_many` solo si `wants.item` es divisible; `offer` con `text`, `thought`, `accept` y `decline`), `dead_end` (`text` y `button`) y `hints` (lista no vacía). **El `goal` se puede alcanzar:** desde `start`, una cadena de cambios lleva a él (búsqueda simple, cada vecino una vez).
  - `auction`: las reglas de §12.4 ("Reglas que comprueba `lint-content`").
  - Todos los textos (`intro`, `labels`, `label`, `one`, `many`, `name`, `ask`, `refuse`, `accept`, `too_few`, `too_many`, `offer.*`, `dead_end.*`, `hints`, `title`, `say`, `predict.text`, `options[].text`, `prices.text`, `verdict.*`, `market.text`) pasan por las comprobaciones de género, términos prohibidos y placeholders.

**Propuestas pendientes en lint-content** (no implementadas):
- **Campos desconocidos** en escenas y líneas: hoy se ignoran. Propuesta: error con la lista de campos válidos, como ya se hace en `phone` y `transfer`.
- Propuesta (no urgente): renombrar el placeholder `{salario}` a `{saldo}` y el bloque `salary` a `money`, con `hud: money`. Hoy se mantienen para no romper el motor.

**Avisos (el lint pasa, pero hay que revisarlos):**
- Una línea con `await: {app: X}` cuando X no está en `phone.installed` ni se instala antes en el capítulo con `await: {install: X}`.
- Variantes del glosario que se evitan (por ejemplo, "billetera" en vez de "wallet").
- Términos de `forbidden-terms.yaml` con `severity: warning`.
- En manuales y preguntas, **todos** los términos prohibidos son avisos: ahí se puede nombrar una marca para advertir ("nunca envíes tu semilla por WhatsApp").
- Una escena que puede terminar sin salida: su última línea no tiene `goto` (o lo tiene con `if`) y la escena no tiene `next`. No se avisa en la última escena del archivo ni en las `quiz` (ahí falta `next` ya es error).
- Un `set:` en una escena que se puede saltar (sin `skippable: false`).

**Lo que el validador no comprueba:** si un texto simple debería tener variantes de género, si un término está bien usado en su contexto, o si las cifras de `salary.moments` son coherentes entre sí. Eso se revisa a mano.

## Semillas

Si una escena muestra una semilla de ejemplo, va en un campo `seed:` de la línea, como lista de 12 o 24 palabras con un checksum BIP-39 válido.

**Decisión: lista BIP-39 en inglés**, aunque el juego esté en español, porque es la que usan casi todas las wallets reales; con otra lista, el alumno no podría recuperar su semilla en una wallet de verdad. Nunca se usa la semilla de una wallet con fondos.

```yaml
      - id: l7
        speaker: system
        text: Estas son tus 12 palabras. Anótalas en papel.
        seed: [abandon, abandon, abandon, abandon, abandon, abandon, abandon, abandon, abandon, abandon, abandon, about]
```

## Placeholders

| Placeholder | Se sustituye por |
|---|---|
| `{nombre}` | El nombre que eligió el jugador |
| `{salario}` | **Tu dinero** (el saldo del indicador) en CUP del momento actual (`moments[].cup`, o `salary.cup` si falta o si aún no hay momento), con su moneda: por ejemplo, "7074 CUP". El nombre es histórico (antes era el salario); renombrarlo a `{saldo}` está pendiente. |
