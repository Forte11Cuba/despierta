# Esquema de los guiones (`script.yaml`)

Cada capítulo tendrá un `content/chapters/<NN-nombre>/script.yaml`. Es la fuente de verdad de escenas y diálogos: la app lo lee, `lint-content` lo valida y las personas lo revisan en Git.

Hay un ejemplo mínimo en [example.yaml](example.yaml), que también valida `lint-content`. **No es contenido del juego.** El Prólogo (`chapters/00-prologue/script.yaml`) es el ejemplo completo de los campos de las secciones 2 a 11.

Las preguntas (diagnóstico y prueba final) tienen su propio formato: [questions.md](questions.md).

> **El esquema crece con la historia.** Los capítulos se escriben paso a paso, y el esquema se amplía cuando una escena real lo necesite, no antes. Ampliaciones previstas: entradas y salidas de minijuegos (`on_complete`, `on_fail`), alias para las contrapartes de Mostro.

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
- Orden dentro de una línea: `if` (si es falso, la línea se salta entera) → `salary`, `effect` y `objective` → `text` / `notify` → `await` → `set` → `goto`.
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

**Saltar una escena aplica el último `salary:` y el último `objective:` de la escena** (sin animación), y su `clock` y `battery` si los tiene. Así el indicador, el panel de objetivos y la barra de estado quedan como si se hubiera jugado.

## 2. Apps (`app`)

Valores: `lockscreen` · `home` · `apklisto` · `settings` · `messages` · `teveotodus` · `quehay` · `susurro` · `tuzona` · `map` · `notes` · `camera` · `wallet` · `mostro` · `cashu` · `jade`.

El teléfono funciona como un Android: una **pantalla de inicio** con los iconos de las apps instaladas y un botón **Atrás** que retrocede una pantalla (§2.2). No hay barra inferior de apps.

- `app` es la app con la que **empieza** la escena. Dentro de la escena, la app en pantalla cambia al tocar una notificación (`await: notification`) o el icono de una app en la pantalla de inicio (`await: {app: …}`).
- `lockscreen`: la pantalla de bloqueo del teléfono: hora y batería (de `clock` y `battery`, §2.4) y notificaciones. **No narra:** el guion no pone ahí textos de `system` para contar la hora o el apagón; eso va en una viñeta antes.
- `home`: la pantalla de inicio, con los iconos de las apps instaladas (§2.1).
- `apklisto`: la tienda de apps del teléfono (parodia de la tienda cubana real). Desde ella se instalan las apps nuevas (`await: {install: …}`, §6).
- `settings`: Ajustes del teléfono (por ejemplo, el diagnóstico que se dejó para luego).
- `teveotodus`: mensajería de todos los días, estatal (pide número, sin cifrado de punta a punta verificable). `quehay`: mensajería común (pide número, cifra los mensajes, pero sabe con quién hablas). `susurro`: mensajería privada (alias, sin número). Ninguna copia una app real.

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

- `installed`: apps instaladas al empezar el capítulo. Cada capítulo declara las suyas (el capítulo 1 ya incluirá `susurro`). `lockscreen` y `home` no son apps instaladas: siempre existen.
- `store`: lo que se ve en Apklisto. `text` es la descripción corta de la app en la tienda (texto simple, sin variantes de género). `publisher` (opcional, texto simple) es quien publica la app; la ficha lo muestra como "Desarrollador". Solo se pueden instalar las apps de esta lista.
- `chats`: conversaciones de ambiente por mensajería. `name` y `preview` (último mensaje) son texto simple. Se ven en la lista de chats para que la app parezca usada; no hacen avanzar la historia.
- `sender` (opcional, texto simple): en un chat de **grupo**, quién escribió el `preview` (un nombre de barrio: Mayra, Yoandri, Mercy…). La lista lo muestra como "Mayra: ¿A alguien le llegó…?" y, dentro del chat, encima del mensaje. En chats de una persona (Familia) o canales (Canal oficial) no se pone.
- **Las apps instaladas y los contactos añadidos por alias se conservan tras `lose`**, igual que el nombre y el género (Faro sigue en Susurro, ya con su nombre). Así, tras una derrota, la versión corta de una escena no tiene que repetir la instalación ni el alias.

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

```yaml
      - id: l10
        await: { app: susurro }
```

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

## Reglas que comprueba `lint-content`

**Errores (el lint falla):**
- Faltan campos obligatorios (`chapter`, `id`, `title`, `scenes`; `id` y `kind` en cada escena; `id` en cada línea).
- Ids repetidos (escenas en el capítulo, líneas en la escena).
- `kind` o `app` con un valor no permitido.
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
