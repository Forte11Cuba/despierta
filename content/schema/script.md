# Esquema de los guiones (`script.yaml`)

Cada capítulo tendrá un `content/chapters/<NN-nombre>/script.yaml`. Es la fuente de verdad de escenas y diálogos: la app lo lee, `lint-content` lo valida y las personas lo revisan en Git.

Hay un ejemplo mínimo en [example.yaml](example.yaml), que también valida `lint-content`. **No es contenido del juego.** El Prólogo (`chapters/00-prologue/script.yaml`) es el ejemplo completo de los campos de las secciones 2 a 11.

Las pruebas (`kind: quiz`) tienen su propio formato: [questions.md](questions.md). Hoy ningún guion las usa: el juego no tiene prueba final (decisión de la persona, 10 de diciembre de 2026); la comprobación son las preguntas de Faro, o de quien guíe, dentro de cada capítulo.

> **El esquema crece con la historia.** Los capítulos se escriben paso a paso, y el esquema se amplía cuando una escena real lo necesite, no antes. Ampliaciones previstas: salidas de minijuegos que se pueden perder (`on_fail`), alias para las contrapartes de Mostro.
>
> **Capítulo 1 (8 de diciembre de 2026):** herencia entre capítulos (§13), imágenes de otro capítulo (§8), la app `naranjita` con `receive` y `confirm` (§2.5), `version` y copias en Apklisto que se instalan, se abren (escena de desvío, `detour`) y se desinstalan (§2.1), la animación de instalar (§2.1), las acciones `uninstall`, `copy_address`, `paste` y `send` (§6) y los minijuegos con datos en el guion (§12). Lo comprueba `lint-content`: ver "Capítulo 1" en las reglas.
>
> **Capítulo 2 (9 de diciembre de 2026):** actualizar una app desde Apklisto (§2.1, `await: {update: …}`), Naranjita 1.1 (§2.5: `whats_new`, `chain.confirmations`, `fallback`, la línea `block` y las acciones `tx_details`, `view_block` y `find_tx`, §6) y los minijuegos `type: ledger` (§12.5) y `type: dice` (§12.6). Lo comprueba `lint-content`: ver "Capítulo 2" en las reglas.
>
> **Capítulo 1, minijuegos rehechos (9 de diciembre de 2026):** el trueque pasa al teléfono (`view: chat` en `barter`, §12.3.1, y la acción `await: {barter: …}`), con mensajes con foto (`photo`, §7.1), la seña de cada vecino como avatar (`phone.contacts`, §2.1.1) y la mini viñeta de entrega (`handover`, §12.3.1). La subasta se ve como "la raya del precio" (`view: rope` en `auction`, §12.4.1). Lo comprueba `lint-content`: ver "Capítulo 1, minijuegos rehechos" en las reglas.
>
> **Capítulo 3 (9 de diciembre de 2026):** el efecto `crack` (§5), el teléfono nuevo dentro de la historia (`new_phone`, §2.6), Naranjita 1.2 (§2.5: `verify_words`, `thoughts`, `fallback.version`, la línea `seed_word` y las acciones `create_wallet`, `wipe_wallet` y `restore_wallet`, §6), el avatar de un contacto con icono de app (`phone.contacts[].icon`, §2.1.1) y el minijuego `type: backup` ("La hoja", §12.7). Lo comprueba `lint-content`: ver "Capítulo 3" en las reglas.
>
> **Capítulo 4 (9 de diciembre de 2026; rehecho el mismo día):** Naranjita 1.3 con Lightning y el canal como un cubo (§2.5: `lightning`, `fallback` con la 1.2 y `verified`, las líneas `receive_ln`, `receive_ln_fail` e `invoice`, la línea `block` que confirma la apertura del canal y las acciones `open_channel`, `create_invoice`, `scan`, `pay_invoice` y `ln_details`, §6), `paste` de una factura y en una conversación de `from` (§6) y los minijuegos `type: channel` ("Dos cubos", con caja fuerte y cubos de tamaños, §12.8) y `type: route` ("La ruta", con nodos, un tubo por canal, `layout` y el nivel `split` del pago dividido, §12.9). Lo comprueba `lint-content`: ver "Capítulo 4" en las reglas.
>
> **Capítulo 5 (9 de diciembre de 2026):** sin datos dentro de la historia (la línea `network`, §2.7), la wallet de fichas Marañón (app `maranon` y bloque `maranon` con mints y vales, la línea `mint_down`, §2.8), `naranjita.fallback` con la 1.3 y un canal (§2.5), el enlace de una mint en un mensaje (`mint_link`, §7.2), los vales dibujados en viñetas y fotos (`voucher`, §7.2 y §8.4), las acciones `try_pay`, `add_mint`, `mint_tokens`, `paste_invoice`, `melt_quote` y `melt` (§6) y los minijuegos `type: blackout` ("La cuadra a oscuras", §12.10) y `type: vouchers` ("Los vales", §12.11). Lo comprueba `lint-content` (ver "Capítulo 5" en las reglas).

> **Capítulo 6 (9 de diciembre de 2026):** la app P2P **Mostrón** (app `mostron` y bloque `mostron` con el libro, las órdenes del jugador y quien las toma, §2.9), las líneas `trade`, `counterpart_marks` y `receipt` (§2.9), TuZona que funciona y su Historial (bloque `tuzona`, `transfer.order`, las líneas `tuzona_income` y `tuzona_outgoing`, §2.3.1), los pagos retenidos de Naranjita (`naranjita.hold`) y `naranjita.fallback.local` (§2.5), `maranon.fallback` (§2.9.6), los comentarios de quien está al lado (`aside`, §7.3), los momentos del indicador con sufijo y el placeholder `{cup:<orden>}` (§4 y Placeholders), las acciones `open_order`, `take_order`, `submit_invoice`, `fiat_sent`, `rate`, `create_order`, `lock`, `release`, `release_attempt` y `tuzona_movements` (§6) y los minijuegos `type: escrow` ("La lata con candado", §12.12) y `type: dispute` ("Las pruebas", §12.13). Lo comprueba `lint-content` (9 dic 2026; ver "Capítulo 6" en las reglas).
>
> **Capítulo 6, E6b (10 de diciembre de 2026):** Naranjita 1.4 y la **dirección Lightning** (§2.5, "Naranjita 1.4": bloque `naranjita.ln_address`, la línea `receive_ln_address`, las acciones `create_ln_address` y `copy_ln_address`, Compartir, el placeholder `{ln_address}` y la herencia de la dirección), y la reputación completa de quien toma tu orden al bloquear, con **"Desconocido"** en lugar del alias (`my_orders[].taker.reviews` y `since_months`, §2.9.1). Lo comprueba `lint-content`: ver "Capítulo 6, E6b" en las reglas.

> **Citas y piezas superpuestas (10 de diciembre de 2026; decidido por la persona):** el canon de citas `content/canon/quotes.yaml`, la línea `quote` que dibuja una tarjeta con una cita y su firma (§8.5; también como paso de "El sobre", §12.11.1) y las piezas del kit superpuestas en una viñeta (`props`, §8.6). Lo comprueba `lint-content`: ver "Citas y piezas superpuestas" en las reglas.
>
> **Cuadritos tocables (10 de diciembre de 2026; decidido por la persona):** las citas salen como guiños que el jugador **puede** tocar si se fija (`hotspots`, §8.5; también en la vista `envelope` de "El sobre", §12.11.1). La historia no los anuncia ni los espera. La línea `quote` y el paso `quote` quedan **obsoletos**. Ya en el motor; pendiente en `lint-content`: ver "Cuadritos tocables" en las reglas.

> **Capítulo 7 (10 de diciembre de 2026; NUEVO, pendiente en `lint-content` y en el motor):** el navegador **Balsa** (app `browser` y `phone.web`, §2.10), el enlace **Sitio web** de una ficha de Apklisto (`phone.store[].website`, §2.10), Mensajes (SMS, §2.11), el aviso de Bluetooth (`bluetooth`, §2.12), el sello de una app (`seal`, §2.13), el bloqueo de pantalla (`pin_set`, §2.14), el Historial redeclarado y el comprobante fuera de Mostrón (§2.15), los contactos de los Agentes (`number`, `copy_of`, §2.16), la tarjeta de Disputas y `mostron.fallback` (§2.9.7), lo nuevo de TeVeoTodus (`forwarded`, `link`, `call`, `joined`, `screenshot` y bloquear, §7.4), las acciones `block`, `call`, `hang_up`, `bluetooth`, `settings`, `{app: mostron, screen: disputes}` (§6, "Capítulo 7") y los minijuegos `type: hooks` ("Los anzuelos", §12.14) y `type: apk_check` ("El sello", §12.15). Reglas propuestas: "Capítulo 7" en las reglas. Spec: `specs/07-the-hook.md` §7 y §13.

## 1. Estructura básica

```yaml
chapter: 0                 # Número del capítulo
id: despierta              # Identificador corto
title: Despierta
status: draft              # Informativo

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

- Las líneas se ejecutan en orden. **La historia no avanza sola por tiempo, salvo los mensajes de un chat que ya está a la vista** (punto siguiente).
- Un `notify` de mensajería sin `await` cuyo chat ya está abierto en pantalla entra directamente en ese chat, sin banner, y cuenta como mensaje a la vista. La historia no cambia de app por eso. Siguen pidiendo un toque o una acción los banners sin abrir, las líneas con `await`, los pensamientos, las decisiones, las viñetas, las señas `aside` y las pantallas que no son chat.
- **Mensajes de un chat a la vista.** Si la línea es un mensaje con `text` y su conversación está en pantalla (la conversación de la historia en una mensajería, el chat de esa operación en Mostrón o el chat abierto por un `notify` sin banner), el siguiente llega solo tras una pausa de lectura: 0,7 s más 30 ms por carácter, entre 0,9 y 3,5 s. Un toque la acorta. Vale para cualquier `speaker`, también `player`, y para los mensajes con `photo` (§7.1), que siempre llevan `text`. Una línea con `await` llega sola solo después de cumplida su acción.
- Cualquier otra línea con `text` espera a que el jugador toque para seguir (o a la acción de su `await`, ver §6). Así esperan los pensamientos, las decisiones, los banners sin abrir, las señas `aside`, las viñetas y las pantallas que no son chat.
- Una línea **sin** `text`, `choices` ni `await` no espera: aplica sus campos (`set`, `salary`, `effect`, `objective`, `goto`) y pasa a la siguiente cuando termina su animación, si tiene.
- Orden dentro de una línea: `if` (si es falso, la línea se salta entera) → `salary`, `effect`, `objective`, `receive`, `confirm` y `block` → `text` / `notify` → `await` → `set` → `goto`.
- Al acabar la última línea, la escena sigue por `next`.

### Decisiones (`choices`)

- Las opciones son **botones**. El texto de la opción no se envía como mensaje.
- Si el jugador tiene que "decir" algo en un chat, se escribe una línea con `speaker: player` en el destino del `goto`. Así un botón como "No contestar" o "Ignorar" no aparece como mensaje.

### Diálogos y raya

> Decidido por la persona el 10 de diciembre de 2026.

Los diálogos **no llevan raya (—) cuando ya se ve el nombre de quien habla**:

- **Viñetas** (`kind: comic`) y comentarios de quien está al lado (`aside`, §7.3): el nombre va delante, con dos puntos, y el texto sigue sin raya. `"Rolando: Para eso están los dados."`
- **Globos de los minijuegos** (`say`, `reply`, `wrong`, `refuse`, `not_yet`, `finish` y demás textos de un vecino, también los de `name: tu`): el motor pinta el nombre encima del globo, así que el texto va solo. `say: { name: mayra, text: "Antes de apuntar, mira si le alcanza." }`
- **Chats** (líneas con `from`): son mensajes, nunca llevan raya.
- **La raya se queda** solo cuando habla alguien sin nombre a la vista: el jugador en una viñeta (`"—Se me cayó el teléfono anoche."`) o una voz sin nombre (la cola del Prólogo, el funcionario de la aduana). También vale para un inciso de narrador dentro de una frase, si lo hay.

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

**Saltar una escena aplica el último `salary:` y el último `objective:` de la escena** (sin animación), y su `clock` y `battery` si los tiene. Desde el capítulo 5, también **el último `network:`** de la escena (§2.7), para que los datos queden como si se hubiera jugado. Así el indicador, el panel de objetivos y la barra de estado quedan como si se hubiera jugado. Si esas líneas llevan `if`, cuenta **la última cuyo `if` se cumple** (en el capítulo 1, el momento del indicador depende de `salto`).

## 2. Apps (`app`)

Valores: `lockscreen` · `home` · `apklisto` · `settings` · `messages` · `teveotodus` · `susurro` · `tuzona` · `map` · `notes` · `camera` · `naranjita` · `maranon` · `mostron` · `jade` · `browser`.

(`browser`: el navegador del juego, que en pantalla se llama **Balsa**, §2.10. Llegó en el capítulo 7; desde el 10 de diciembre de 2026 viene preinstalado desde el Prólogo, como `messages`.)

(`naranjita` sustituye a `wallet` desde el capítulo 1; ningún guion usaba `wallet`. `maranon`, la wallet de fichas del juego, sustituye a `cashu` desde el capítulo 5 (§2.8); ningún guion usaba `cashu`.)

(`mostron`, la app P2P del juego, sustituye a `mostro` desde el capítulo 6 (§2.9); ningún guion usaba `mostro`.)

El teléfono funciona como un Android: una **pantalla de inicio** con los iconos de las apps instaladas y un botón **Atrás** que retrocede una pantalla (§2.2). No hay barra inferior de apps.

- `app` es la app con la que **empieza** la escena. Dentro de la escena, la app en pantalla cambia al tocar una notificación (`await: notification`) o el icono de una app en la pantalla de inicio (`await: {app: …}`).
- `lockscreen`: la pantalla de bloqueo del teléfono: hora y batería (de `clock` y `battery`, §2.4) y notificaciones. **No narra:** el guion no pone ahí textos de `system` para contar la hora o el apagón; eso va en una viñeta antes.
- `home`: la pantalla de inicio, con los iconos de las apps instaladas (§2.1).
- `apklisto`: la tienda de apps del teléfono (parodia de la tienda cubana real). Desde ella se instalan las apps nuevas (`await: {install: …}`, §6).
- `settings`: Ajustes del teléfono (por ejemplo, la prueba que se dejó para luego).
- `teveotodus`: mensajería de todos los días, estatal (pide número, sin cifrado de punta a punta verificable). `susurro`: mensajería privada (alias, sin número). Ninguna copia una app real.
- `naranjita`: la wallet propia del juego. Se instala desde Apklisto y gana funciones con cada versión (§2.5).

Algunas apps tienen **propiedades** que el motor aplica siempre:

| App | Propiedad | Qué hace | Cómo se desactiva |
|---|---|---|---|
| `tuzona` | `loading` | Tras `await: pay` (el botón **ACEPTAR** del formulario, §2.3) o `await: retry`, la ruedita de carga gira **5 segundos y se para sola**; entonces se muestra la línea siguiente (el error "Servicio no disponible…"). **Excepción consciente** a "la historia no avanza sola por tiempo": es respuesta de la interfaz, no de la historia. | No se desactiva |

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
      - { name: Tía Carmen, preview: Avísame cuando tengas corriente. }
```

- `installed`: apps instaladas al empezar el capítulo. Cada capítulo declara las suyas (el capítulo 1 ya incluye `susurro`). `lockscreen` y `home` no son apps instaladas: siempre existen. **Desde el capítulo 1, `installed` es el mínimo:** el teléfono llega como lo dejó el capítulo anterior y el motor une las dos listas (§13). Sirve también para jugar el capítulo suelto.
- `store`: lo que se ve en Apklisto. `text` es la descripción corta de la app en la tienda (texto simple, sin variantes de género). `publisher` (opcional, texto simple) es quien publica la app; la ficha lo muestra como "Desarrollador". Solo se pueden instalar las apps de esta lista.
- `version` (opcional, texto simple entre comillas, por ejemplo `"1.0"`): la ficha lo muestra como "Versión 1.0".
- `copies` (opcional): **copias** de esa app que salen en la búsqueda junto a ella. Ver "Copias en Apklisto", más abajo.

- `chats`: conversaciones de ambiente por mensajería. `name` y `preview` (último mensaje) son texto simple. Se ven en la lista de chats para que la app parezca usada; no hacen avanzar la historia.
- `sender` (opcional, texto simple): en un chat de **grupo**, quién escribió el `preview` (un nombre de barrio: Mayra, Yoandri, Mercy…). La lista lo muestra como "Mayra: ¿A alguien le llegó…?" y, dentro del chat, encima del mensaje. En chats de una persona (Tía Carmen) o canales (Canal oficial) no se pone.
- **Las apps instaladas y los contactos añadidos por alias se conservan tras `lose`**, igual que el nombre y el género (Faro sigue en Susurro, ya con su nombre). Así, tras una derrota, la versión corta de una escena no tiene que repetir la instalación ni el alias.

**Instalar tarda un poco** (nota para el motor, 8 de diciembre de 2026; vale para toda app, también Susurro en el Prólogo): al tocar **Instalar**, la ficha muestra "Descargando…", una pausa, y después "Instalando…", **unos 3 segundos en total**; luego aparece **Abrir** y el icono en la pantalla de inicio. Excepción consciente a "la historia no avanza sola por tiempo", como la ruedita de TuZona: es respuesta de la interfaz. No cambia el guion.

#### Actualizar una app (`store` con una app instalada) — capítulo 2

> 9 de diciembre de 2026.

Una app de `phone.store` que **ya está instalada** (en `phone.installed` o heredada) y trae una `version` mayor que la instalada es una **actualización**: su ficha muestra **Actualizar** en lugar de Instalar, y debajo de la descripción, **Novedades**. En el capítulo 2, Naranjita pasa de la 1.0 a la 1.1.

```yaml
phone:
  installed: [teveotodus, tuzona, apklisto, settings, susurro, naranjita]
  store:
    - app: naranjita
      publisher: Equipo Naranjita
      version: "1.1"          # Mayor que la instalada: se ofrece como actualización
      text: Wallet de Bitcoin.
naranjita:
  version: "1.1"              # La versión a la que llega el capítulo (la misma que en store)
  whats_new: Ver en qué bloque está cada movimiento.   # Novedades (§2.5)
```

- **Excepción a "no está en `installed`":** una app de `store` puede estar en `installed` solo si lleva `version`. Hoy solo Naranjita tiene versiones con Novedades; para otras apps, `whats_new` se añadirá cuando haga falta.
- **Ficha:** icono, nombre, "Desarrollador" (`publisher`), "Versión 1.1", la descripción (`text`), **Novedades** (`naranjita.whats_new`) y el botón **Actualizar**.
- **Actualizar** tiene la misma animación que instalar ("Descargando…", "Instalando…", unos 3 s) y termina en **Abrir**. Cumple `await: {update: <app>}` (§6).
- **Actualizar no borra nada:** saldo, movimientos, semilla y dirección siguen igual.
- **Al abrirla la primera vez tras actualizar**, el motor muestra una pantalla **"Novedades de la versión 1.1"** con el texto de `whats_new` y el botón **Seguir**. `await: {app: naranjita}` se cumple al tocar **Seguir** (como **Empezar** en la bienvenida de la 1.0).
- **Cuándo aparece:** la actualización sale en Apklisto desde la primera línea que la espera (la del banner o la de `await: {update: …}`), igual que las apps nuevas (regla de "Cuándo aparece en la tienda", más abajo). El aviso lo pone el guion: una línea de `system` con `notify: apklisto` y su texto ("Naranjita: actualización disponible."). Tocar ese banner abre la ficha de la app en Apklisto.
- **Ya actualizada:** una línea `await: {update: X}` pasa sola si X ya está en la versión de `store`.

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
  - **Cuándo deja de aparecer la copia:** al instalar la app buena, Apklisto deja de ofrecer sus copias (ya no salen en la búsqueda). **Y una copia desinstalada no vuelve a salir** en ese capítulo (nota para el motor, 9 de diciembre de 2026): tras su escena de desvío (en el capítulo 1, `s6-copia`) o una vez contada a Faro (`copia` = 3), no se puede reinstalar.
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

#### 2.1.1 La seña de cada vecino (`phone.contacts`) — capítulo 1, rehecho

> 9 de diciembre de 2026.

A los vecinos no se les ve la cara: se les reconoce por **su seña** (un objeto propio y un detalle en la mano o la manga). En los chats, el avatar circular de cada vecino es su seña, dibujada como icono plano gris sobre un fondo de color apagado; en las entregas (§12.3.1) y en los minijuegos de mesa, sus manos llevan el mismo detalle.

```yaml
phone:
  contacts:
    - { name: Yunior, sign: yunior }     # Gorra de visera doblada · reloj de pulsera barato
    - { name: Mayra, sign: mayra }       # Libreta con elástico · pulsera de cuentas
    - { name: Rolando, sign: rolando }   # Taza de peltre desconchada · manga de cuadros remangada
    - { name: Mercy, sign: mercy }       # Jaba de malla · uñas pintadas de un color apagado
```

- `name`: texto simple; el mismo nombre que usan `from`, `sender` y los minijuegos.
- `sign`: id de la seña (minúsculas y guiones). El motor busca en el kit común `app/assets/images/kit/`: `sign-<sign>.webp` (avatar) y `hands-<sign>-<postura>.webp` (sus manos: `apoyadas`, `senala`, `escribe`, `tira`, `sujeta`, `entrega`, `recibe`). Las manos del jugador dependen del género que elige: `hands-jugador-<m|f|n>-<postura>.webp` (`m` chico, `f` chica, `n` prefiero no decirlo; posturas `apoyadas`, `senala`, `escribe`, `tira`, `sujeta`, `ofrece`). Si falta una variante, usa `n`. Si falta el archivo, usa el avatar genérico y unas manos grises sin detalle.
- Se aplica en todas las mensajerías: en la lista de chats, en el chat privado y encima de cada mensaje de grupo (junto al `sender`).
- Se hereda entre capítulos, como los contactos (§13); cada capítulo puede añadir vecinos nuevos.
- Faro no está en `contacts`: su avatar sigue siendo el faro naranja, el único avatar naranja.
- **`icon` en lugar de `sign`** (capítulo 3): para un contacto que no es un vecino y cuyo avatar es el icono de una app, por ejemplo un falso soporte que copia el logo de una wallet. El motor usa `app/assets/icons/<icon>.webp`. Cada contacto lleva `sign` o `icon`, nunca los dos.

```yaml
    - { name: Soporte Naranjita, icon: naranjita-max }   # Capítulo 3: la naranja copiada de Naranjita Max
```

### 2.2 Notas para el motor: pantalla de inicio, Atrás y chats

- **Pantalla de inicio:** iconos de `phone.installed` más los instalados durante el capítulo, en una cuadrícula. Sin contadores ni globos de "99+".
- **Desde la pantalla de inicio:** el icono de la app de la escena (o de la última app abierta) siempre la reabre donde estaba. Las demás apps instaladas se pueden abrir solo para mirar; no hacen avanzar la historia.
- **Atrás:** botón visible en las escenas `phone`, salvo en la pantalla de bloqueo, donde no hay Atrás. Retrocede **una pantalla**, como en Android:
  - En una mensajería (`teveotodus`, `susurro`): desde una conversación, vuelve a la **lista de chats** de esa app; desde la lista, vuelve a la **pantalla de inicio**.
  - En las demás apps, también TuZona: vuelve a la pantalla de inicio. Las pantallas interiores de TuZona tienen además su propia flecha en la barra de arriba, que retrocede dentro de la app (§2.3).
  - **Ningún texto del guion lo indica:** mientras una línea espera `await: {app: X}` y el jugador no está en la pantalla de inicio, el motor resalta el botón Atrás en cada pantalla hasta llegar a ella (desde un chat, dos toques: conversación → lista → inicio).
  - No hace avanzar la historia: la línea pendiente sigue esperando hasta que el jugador vuelva a la app y haga lo que pide.
- **El aro de las guías late:** el aro naranja con el que el motor resalta lo que hay que tocar (Atrás y cualquier otra guía) crece y se encoge suavemente, en un ciclo lento (por ejemplo, 1,2 s), para llamar la atención. Es un cambio de tamaño, no un parpadeo: no se enciende y apaga. Si el sistema pide reducir animaciones, el aro queda fijo. No cambia el guion.
- **Apklisto:** para encontrar una app, el jugador toca el buscador; después la tienda puede sugerir el nombre. La ficha muestra icono, nombre, "Desarrollador" (`publisher`, si lo hay), la descripción (`text`) y el botón **Instalar**.
- **Mensajerías con lista de chats** (`teveotodus`, `susurro`): al abrirlas desde su icono muestran la lista de conversaciones, la más reciente arriba. Al tocar una notificación o al empezar una escena en esa app, se abre directamente la conversación de quien habla.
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
   - **A un amigo**: **solo para contactos guardados** (decisión de la persona, 9 de diciembre de 2026, como en EnZona). Con `friends`, muestra la lista de amigos ("Transferir a un amigo"), con esos nombres; al tocar uno, abre el formulario. **Sin `friends`**, la lista sale **vacía**, con el texto del motor *"Todavía no tienes amigos guardados."*, y **no lleva al formulario**: se vuelve con la flecha. A alguien que no conoces (en el capítulo 6, quien te vende en Mostrón) solo se le paga por **A una tarjeta**.
   - **A una tarjeta**: con `card`, pide **escribir el número de tarjeta** ("Transferir a una tarjeta"; teclado numérico, se aceptan espacios). El motor compara solo las cifras:
     - Si coincide con `card`, el formulario sigue con el resto de datos.
     - Si no, muestra `card_error` como aviso breve y el jugador sigue en el mismo campo para volver a intentarlo. Sin límite de intentos. En el Prólogo, cualquier tarjeta que no sea la de `card` da este error. Con `transfer.order` (capítulo 6), el número va en el propio formulario (punto 3) y `card_error` sale al tocar **ACEPTAR**.
     - Sin `card`, abre directamente el formulario, como antes.
   - **A una cuenta** y **A una de mis tarjetas** son de decorado: muestran "Servicio no disponible." y el jugador se queda en Transferir.
3. **Formulario**, con el botón **ACEPTAR**. **Con `transfer.order` (capítulo 6) el formulario sale vacío y lo rellena el jugador** (decisión de la persona, 9 de diciembre de 2026, como en EnZona; ver "Formulario que rellena el jugador", abajo). Con `to` y `amount` (Prólogo), como hasta ahora:
   - Del bloque `transfer` de la escena, ya rellenos: **destinatario** (`to`), **importe** (`amount`) y **descripción** (`note`).
   - **Número de tarjeta del destinatario:** el que escribió el jugador; por la vía de amigos, `card`. **Completo**, con sus 16 cifras (cambio del 8 de diciembre de 2026: antes, solo los cuatro últimos). Sin `card`, uno ficticio y fijo del motor.
   - **Tarjeta de origen** (la del jugador, `tuzona.my_card` o la de por defecto, §2.3.1), también **completa**, con 16 cifras y Luhn inválido.
   - **Móvil a confirmar** (en el Prólogo, "Móvil del destinatario"): **opcional, como en EnZona** (decidido el 9 de diciembre de 2026). Sale **vacío**, con la indicación "(opcional)", salvo que el guion traiga `transfer.mobile`. El motor no inventa ningún móvil.
   - Al tocar **ACEPTAR** se cumple `await: pay` y empieza la ruedita (`loading`).
4. Tras el error, **Reintentar** (`await: retry`) vuelve a lanzar la ruedita desde el mismo formulario.

**Formulario que rellena el jugador (`transfer.order`, capítulo 6).** "Transferir a una tarjeta", con los campos de EnZona, **vacíos**:
- **Número de tarjeta:** con el botón **Pegar** (toma las cifras de lo copiado en el chat). Se compara con `card` al tocar **ACEPTAR**: si no coincide, sale `card_error` (en el capítulo 6, *"Ese número no coincide. Cópialo otra vez del chat de Mostrón."*), no se envía y el jugador corrige.
- **Importe:** lo escribe el jugador (teclado numérico). Tiene que ser **exacto**: el `cup` de la orden en el mes actual. Con otro importe, al tocar **ACEPTAR** sale un aviso breve del motor, *"Ese importe no coincide. Mira la cifra exacta en Mostrón."*, **no se envía** y el jugador puede seguir escribiendo. Con **`transfer.amount_error`** (opcional, texto simple, solo con `order`), el guion pone su propio aviso en lugar del del motor.
- **Móvil a confirmar (opcional):** vacío; el motor no inventa ninguno.
- **Descripción (opcional):** vacía; `note` sale dentro como sugerencia en gris. Si queda vacía, la transferencia va sin concepto. El texto lo escribe el jugador y no lo comprueba el lint: el manual y Mayra dicen que nunca lleve "sats" ni "bitcoin".
- **Tarjeta de origen:** el jugador la elige en un selector con **sus** tarjetas; solo tiene una, `tuzona.my_card` ("Banco Único (4821)").
- Pistas (`hint`, §6.1): `transfer` lleva a **A una tarjeta**; `friends`, si entra en la lista vacía, a volver; `card` y `form`, a pegar la tarjeta y escribir el importe. En el capítulo 6: *"Pega la tarjeta de tocororo-puntual, escribe {cup:tocororo} y toca ACEPTAR."*

**Números de tarjeta: una sola regla.** Todos los números de tarjeta del juego, los del motor (tarjeta de origen, tarjetas de decorado) y los de `transfer.card`, tienen **16 cifras y Luhn inválido**: así ninguno puede coincidir con una tarjeta real. El cálculo se anota en un comentario. **Formato decidido (9 de diciembre de 2026, segunda versión; sustituye al prefijo 9204 del 8 de diciembre y a `0000 XXXX XXXX 0000`):** todas las tarjetas del juego, en todos los capítulos, son **`0000 0000 0000` + cuatro cifras distintas por persona** (`0000 0000 0000 NNNN`), siempre con Luhn inválido. Ninguna tarjeta real empieza por `0000`. Como Recientes y el Historial muestran solo `Banco(últimos 4)`, las cuatro últimas distinguen a cada persona: **no se repiten** entre tarjetas distintas de un capítulo. Asignadas: el jugador `4821`, Yunior `3742` (Prólogo), Tocororo `2093`, la abuela `5086`, el comprobante falso `4281` (casi la del jugador) y `7315` (su origen). **La tarjeta del jugador** es `tuzona.my_card` (§2.3.1); en los capítulos sin bloque `tuzona`, el motor usa la misma por defecto: `0000 0000 0000 4821`.

**Bancos** (decidido el 9 de diciembre de 2026; `tone.md`): tres bancos ficticios, con nombres que suenan distintos pero son del mismo dueño: **Banco Único** (el del jugador), **Banco Unido** y **Banco Unánime**. Los usan el guion (`my_bank`, `bank`) y las filas de decorado del motor.

**Copiar y pegar la tarjeta** (decidido el 8 de diciembre de 2026). Solo motor; no cambia el guion:
- En las mensajerías, una **pulsación larga** sobre un mensaje copia su texto y muestra un aviso breve, "Copiado".
- El campo de tarjeta de "A una tarjeta" tiene un botón **Pegar**: toma lo copiado, se queda solo con las cifras y las pone en el campo. El motor lo compara igual que si se hubiera escrito.

**Pista de la tarjeta y flecha interior.** Mientras se muestra la pista `hint.card` (§6.1), **solo si la escena tiene `transfer.friends`**, el motor resalta con el aro naranja la **flecha interior** de TuZona (barra de arriba), que vuelve a Transferir para elegir "A un amigo". Sin `friends` (por ejemplo, en el capítulo 6) no resalta nada: no hay amigo al que volver. Al revés, **en la lista de amigos vacía** (sin `friends`), mientras se muestra `hint.friends`, resalta la flecha para volver y elegir "A una tarjeta".

```yaml
  - id: s3-tuzona
    kind: phone
    app: tuzona
    transfer:
      to: Yunior            # Destinatario (texto simple)
      amount: 3450          # Importe en CUP (entero). El motor añade "CUP".
      note: Paquete de pollo   # Descripción (texto simple)
      card: "0000 0000 0000 3742"   # Opcional. La única tarjeta que funciona. NO pasa Luhn.
      card_error: Tarjeta no válida. Revisa el número.   # Obligatorio si hay `card`
      friends: [Yunior]     # Opcional. Lista de "A un amigo"
```

- `transfer` va en la escena, solo con `app: tuzona` y solo si alguna línea espera `pay`. `to`, `amount` y `note` son obligatorios.
- `to` y `note` son texto simple (sin variantes de género) y pasan por la comprobación de términos prohibidos y placeholders.
- `amount` va **escrito**, como las cifras del indicador: si sale de un precio (por ejemplo, el del paquete de pollo por transferencia, guardado en `salary.sources.pollo`), se anota en un comentario y se cambia a mano cuando cambie el precio.
- `card` (opcional): texto entre comillas con 16 cifras, en grupos de 4 separados por espacios. **Nunca debe pasar la verificación de Luhn**: así no puede coincidir con una tarjeta real. Se anota el cálculo en un comentario. El número tiene que aparecer en algún mensaje del capítulo (por ejemplo, el vecino lo pasa por chat): si no, el jugador no puede saberlo.
- `card_error` (obligatorio si hay `card`): texto simple del aviso cuando el número no coincide. Corto.
- `friends` (opcional): lista de nombres (texto simple) de "A un amigo". Debe incluir `to`. **Sin `friends`**, "A un amigo" abre la lista vacía (*"Todavía no tienes amigos guardados."*) y **no lleva al formulario** (punto 2): el único camino es "A una tarjeta". En el Prólogo es solo `[Yunior]`, y siempre está: así, aunque el jugador no tenga la tarjeta (eligió la otra vía, saltó la escena o perdió los mensajes tras `lose`), siempre hay un camino.
- Sin `transfer`, el formulario sale vacío y el jugador no puede escribir en él: el motor no inventa destinatario, importe ni descripción (sí pone siempre los datos fijos de decorado del punto 3).
- El validador comprueba todo lo anterior y avisa si una escena tiene `transfer` sin línea `await: pay`, o una escena `tuzona` con `await: pay` sin `transfer`. Las de `card`, `card_error` y `friends` se detallan en "Reglas que comprueba `lint-content`".

### 2.3.1 TuZona que funciona y su Historial (`tuzona`, `transfer.order`, `tuzona_income`, `tuzona_outgoing`) — capítulo 6

> 9 de diciembre de 2026. Lo comprueba `lint-content` (9 dic 2026). Spec: `specs/06-the-plaza.md` §8.

En el capítulo 6, TuZona **funciona** (lenta): se paga a otra persona y se mira si ha llegado un pago. Un bloque opcional arriba del guion lo dice:

```yaml
tuzona:
  loading: 1                          # Segundos de la ruedita tras ACEPTAR (1–5). Con él, la transferencia SALE BIEN.
  my_card: "0000 0000 0000 4821"      # La tarjeta del jugador (0000 0000 0000 NNNN, NO pasa Luhn)
  my_bank: Banco Único                # Banco de esa tarjeta (ficticio, §2.3)
  movements:                          # Lo que ya había en el Historial al empezar el capítulo
    - { day: ayer, time: "18:02", amount: -250, label: Recarga de saldo móvil, op: "TZ7730B1182" }
```

- **Sin bloque `tuzona`**, todo sigue como en §2.3: la ruedita gira 5 s y sale el error del guion.
- **Con `loading`**, tras **ACEPTAR** la ruedita gira esos segundos (respuesta de interfaz, ≤ 5) y sale "Transferencia realizada" (motor; el guion puede repetirlo en una línea de `speaker: tuzona`). La transferencia se añade a **Recientes** y al **Historial** (con la hora del teléfono, el importe en negativo, el banco y la tarjeta de destino, y un número de operación del motor). **El saldo no lo cambia el motor:** lo cambia el guion con una línea `salary:` a un momento con su `cup` (§4), justo después.
- **`my_card`:** la tarjeta del jugador, la que sale como origen en el formulario y la que el jugador pasa por chat. `0000 0000 0000 NNNN`, sin pasar Luhn. Es la **única** fuente de la tarjeta del jugador (no se repite en `mostron`).
- **`my_bank`** (texto simple): el banco de esa tarjeta.
- **Sin `my_mobile`** (quitado el 9 de diciembre de 2026): el móvil a confirmar es opcional, como en EnZona; el jugador no lo da a nadie.
- **`movements`:** lista de `{day, time, amount, label, op}`. `day`: `ayer` u `hoy`; `time`: "H:MM" de 24 horas (es un dato del banco, no la barra de estado; la pantalla la muestra como "6:02 PM"); `amount`: entero en CUP, negativo si sale; `label`: texto simple (pagos de servicios, sin tarjeta); `op`: **No.Operación** ficticio, 11 caracteres alfanuméricos sin espacios (por ejemplo, `TZ7730B1182`), inventado.
- **Como EnZona** (referencia de la persona, 9 de diciembre de 2026; ningún dato real de sus capturas). Pantallas del motor:
  - **Recientes**, en Transferir (debajo de A un amigo / A una cuenta / A una tarjeta / A una de mis tarjetas). Cada fila de **lo que pagas tú**: `Banco(últimos 4)` de la tarjeta de destino; debajo, en gris, `Banco(últimos 4)` de tu tarjeta de origen; el importe con dos decimales y punto ("-770.00 CUP"; + en verde apagado, − en gris, nunca naranja), la fecha `dd/mm/aaaa`, la hora "10:45 PM" y la etiqueta verde **ACEPTADA**.
  - **Historial**, arriba a la derecha de Transferir: la misma lista con todo lo del día y de ayer, también los ingresos y los pagos de servicios. **`await: tuzona_movements`** se cumple al llegar aquí.
  - **Los ingresos** (decidido el 9 de diciembre de 2026, como EnZona): en tu Historial, **solo la transacción**: "Transferencia recibida" (texto del motor), debajo `Banco(últimos 4)` de **tu** tarjeta, el importe con + en verde apagado, fecha, hora y ACEPTADA. **Sin nombre ni tarjeta de quien paga.** Su detalle: "Transferencia recibida", importe, fecha y hora, **No.Operación** y tu tarjeta de destino. # REVISAR con una captura real de EnZona el texto exacto de la fila de un ingreso.
  - **Detalles de la transferencia** (de lo que pagas tú): **se abren solos justo después de "Transferencia realizada"** (decisión de la persona, 9 de diciembre de 2026, como en EnZona) y también al tocar una fila. Llevan: **logo del banco** de destino, **tarjeta de destino completa** (16 cifras en grupos de 4), **"Transferencia confirmada"**, importe, **fecha y hora**, **No.Operación** (`transfer.op`), **Móvil a confirmar** (con **"—"** si no se puso), **una fila con el titular y su banco** (la cuenta de origen: el titular que envía, el jugador, `{nombre}`, y su banco, `tuzona.my_bank`, con `(últimos 4) CUP`) y **un QR de decorado** que dibuja el motor. **Datos siempre inventados:** el QR no lleva nada que se pueda usar (como mucho, el No.Operación) y no imita el formato de ningún banco real. Se cierran con la flecha (vuelve al inicio de TuZona). El comprobante falso (`receipt`, §2.9.4) imita esta misma pantalla, también con su QR.
  - **En tu TuZona no sale nunca el nombre de la otra parte**, ni el alias de Mostrón: al pagar, solo su número de tarjeta; al cobrar, nada de quien paga. **El nombre de quien paga solo sale en la captura de su pantalla** que te comparte (su "Transferencia confirmada", con su nombre como titular que envía): el comprobante (`receipt`, §2.9.4).
  - La fecha de "hoy" es un día fijo del mes del indicador (el motor lo elige); "ayer", el anterior.

**Números de tarjeta:** como en todo el juego (§2.3), `0000 0000 0000 NNNN`, sin pasar Luhn. En los chats y en los Detalles se escriben **completos**; en Recientes y en el Historial, como `Banco(NNNN)`. Las cuatro últimas no se repiten entre personas, así que cada fila se distingue (el comprobante falso imita la del jugador cambiando el orden de dos de ellas: `4281` por `4821`).

**`transfer.order`:** en lugar de `amount`, el id de una orden de `mostron` (§2.9). El importe es el `cup` de esa orden para el mes del momento actual del indicador (el que da `{cup:<orden>}`). Así la cifra sigue escrita en el guion, una por mes. `amount` y `order` no van juntos; uno de los dos es obligatorio.

**Sin `to` cuando hay `order`** (decidido el 9 de diciembre de 2026): el banco no muestra el titular ni el alias de quien recibe; el formulario muestra como destinatario **su número de tarjeta** (`card`, obligatorio con `order`). Con `order` son además obligatorios **`bank`** (el banco de esa tarjeta, texto simple, para Recientes y el Historial) y **`op`** (el No.Operación de esa transferencia, 11 caracteres, inventado; así el guion lo fija y el capítulo 7 lo puede repetir). **`mobile`** es **opcional** (8 cifras que empiezan por `00`): sin él, "Móvil a confirmar" sale vacío, que es lo normal (en el capítulo 6, Mayra lo dice). **`note`** es el concepto: neutro (`Pago`); **nunca "sats" ni "bitcoin"** (error del lint), que es lo que hace que bloqueen cuentas. **`amount_error`** (opcional, texto simple): el aviso cuando el importe escrito no coincide; sin él, el del motor (§2.3, "Formulario que rellena el jugador").

**Línea `tuzona_income: {order, op}`:** añade al Historial un **ingreso** de hoy, con la hora del teléfono: importe = `cup` de `order` en el mes actual y No.Operación `op`. Sin datos de quien paga (ver "Los ingresos", arriba; `from_card` y `bank` ya no existen). Se aplica como `receive` (antes del `text`, sin esperar toque). No cambia el saldo (lo hace una línea `salary:`).

**Línea `tuzona_outgoing: {order, to_card, bank, note, op, mobile?}`:** lo mismo para una **salida** que el jugador hace fuera de cámara (en el capítulo 6, los pesos a la abuela): importe en negativo = `cup` de `order`; `to_card`, `bank`, `note` y `mobile` (opcional) como en `transfer.order`. No cambia el saldo (lo hace una línea `salary:`, justo después).

**`await: tuzona_movements`:** el jugador toca **Transferir** y después **Historial** en TuZona, y llega a la lista. Sin `text`.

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

- Bloque arriba del guion. Obligatorio si alguna escena usa `naranjita`. En la 1.0, solo `version`; cada versión nueva añade lo suyo (la 1.1, más abajo). Si `phone.store` ofrece `naranjita` con `version`, es la misma.
- **Pantallas de la versión 1.0** (motor):
  1. **Bienvenida** (solo la primera vez): icono, "Naranjita 1.0" y el botón **Empezar**.
  2. **Inicio:** saldo en sats en grande ("0 sats"), botón **Recibir** y lista de movimientos. **Sin equivalente en dólares ni en CUP**, y sin botón Enviar.
  3. **Recibir:** código QR de la dirección, la dirección completa debajo en grupos de 4 caracteres y el botón **Copiar** (aviso breve "Copiado").
  4. **Ajustes de la app:** "Versión 1.0 · Recibir. Llegarán más funciones con cada versión."
  - **Acerca de** (en Ajustes de la app; 9 de diciembre de 2026, sustituye a la banda fija "Simulador: estos sats no tienen valor real.", que se quita de todas las pantallas): texto corto del motor, "Naranjita es la wallet del juego Despierta. Sus sats son del Simulador y no tienen valor real. Sus palabras son solo para el juego. No escribas aquí las palabras de una wallet real." Ningún personaje lo nombra ni habla del Simulador; lo cuentan Acerca de y el manual.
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

#### Naranjita 1.1: ver bloques — capítulo 2

> 9 de diciembre de 2026.

```yaml
naranjita:
  version: "1.1"
  whats_new: Ver en qué bloque está cada movimiento.   # Novedades (ficha de Apklisto y pantalla tras actualizar)
  chain:
    confirmations: 197      # Confirmaciones del último movimiento confirmado al abrir su detalle
  fallback:
    receive: 21000          # Solo si se juega el capítulo suelto (ver abajo)
```

- **`whats_new`** (texto de pantalla, simple o `m`/`f`/`n`): lo que trae la versión. Sale en la ficha de Apklisto (Novedades) y en la pantalla "Novedades de la versión 1.1" al abrirla tras actualizar (§2.1). Obligatorio con `version` mayor que "1.0".
- **`chain.confirmations`** (entero positivo): cuántas confirmaciones tiene el último movimiento confirmado (en el capítulo 2, el pago del capítulo 1) cuando el jugador abre su detalle. Va **escrito**, con el cálculo en un comentario (los bloques de 10 minutos que caben entre el pago y la escena, más el del pago). El motor coloca la cadena para que cuadre; el **número de bloque** y el **id de la transacción** los genera el motor (o la regtest, en el Modo Simulador real) y no van en el guion.
- **`fallback`** (opcional): qué hace el motor si se juega el capítulo **suelto** y no hay Naranjita heredada (§13). `fallback.receive: <entero positivo>`: instala Naranjita **1.0** con una semilla y una dirección nuevas (como al instalarla, §2.5) y un movimiento entrante **Confirmado** de esa cantidad, con fecha del día anterior. Si hay Naranjita heredada, no hace nada. El guion no cambia.
- **Pantallas nuevas de la 1.1** (motor):
  1. **Inicio:** como la 1.0. Cada movimiento confirmado muestra debajo "En el bloque N".
  2. **Detalles del movimiento** (al tocarlo): "Recibido · 21 000 sats", "Estado: Confirmado", la fecha, **Bloque** (número), **Confirmaciones** (número), **Id de la transacción** (64 caracteres hexadecimales en grupos de 4, con **Copiar**) y la dirección que recibió. Botón **Ver el bloque**.
  3. **Ver el bloque:** la cadena como bloques apilados (el más nuevo arriba), con un contador "N bloques encima"; el bloque del movimiento, resaltado en naranja, y la vista se desplaza sola hasta él. Al tocarlo, su **lista de transacciones** (unas pocas, con importe y una dirección abreviada `bcrt1q…`, todas generadas por el motor), con la del jugador **resaltada**.
  4. **Ajustes de la app:** "Versión 1.1 · Recibir y ver bloques. Llegarán más funciones con cada versión."
  - Sin banda del Simulador (el aviso, en Ajustes › Acerca de). Sin equivalente en dólares ni en CUP; sin Enviar.
- **Confirmaciones:** cuentan el bloque del movimiento **y** todos los de encima (recién entrado en un bloque: 1 confirmación, como en las wallets reales). "N bloques encima" es confirmaciones − 1.

**Línea `block: <entero positivo>`:** añade ese número de bloques encima de la cadena. Arriba de la cadena aparece un bloque nuevo con una animación breve y las confirmaciones de los movimientos confirmados suben en esa cantidad. Se aplica como `receive` y `confirm` (antes del `text`, sin esperar toque ni tiempo: normalmente, tras el toque que cierra la línea anterior). Una línea con solo `block` es válida. Con animaciones reducidas, el bloque aparece sin animación.

```yaml
      - id: c1
        block: 1                     # Llega un bloque: 197 → 198 confirmaciones
        speaker: player
        thought: true
        text: Uno más encima. Cada vez más difícil de cambiar.
```

- Las acciones de la 1.1 (`tx_details`, `view_block`, `find_tx`) están en §6.
- Una escena con `await: {update: …}` o `block` lleva `skippable: false` (saltar no actualiza ni añade bloques).

#### Naranjita 1.2: copia de seguridad y recuperar — capítulo 3

> 9 de diciembre de 2026. Spec: `specs/03-twelve-words.md` §7.

```yaml
naranjita:
  version: "1.2"
  whats_new: Copia de seguridad con 12 palabras. Recuperar tu wallet en otro teléfono.
  verify_words: 3                 # Cuántas palabras pregunta "Comprueba tu copia" (1 a 12)
  thoughts:                       # Opcional: pensamientos que el motor muestra en ciertos botones
    later: Más tarde… Como anoche.
    restore_without_words: Recuperar, no. Hoy toca una wallet nueva.
    create_while_restoring: Crear otra no. Quiero la mía de vuelta.
  fallback:
    version: "1.1"                # Capítulo suelto: instala esta versión…
    receive: 21000                # …con este movimiento confirmado
```

- **`verify_words`** (entero de 1 a 12, obligatorio con la 1.2): las posiciones que pregunta **Comprueba tu copia**, elegidas al azar por el motor, cada una con cuatro opciones (la buena y tres palabras BIP-39 que no están en la semilla).
- **`thoughts`** (opcional; textos de pantalla, simples o `m`/`f`/`n`): `later`, al tocar **Más tarde** en "Antes de recibir, tu copia de seguridad" (la pantalla vuelve: la historia no sigue sin copia); `restore_without_words`, al tocar **Recuperar una wallet** mientras se espera `create_wallet` (el jugador vuelve con Atrás); `create_while_restoring`, al tocar **Crear una wallet nueva** mientras se espera `restore_wallet` (no se crea nada y se vuelve a la Bienvenida). Se muestran como pensamiento del jugador.
- **`fallback.version`** (opcional, `"1.0"` o `"1.1"`): la versión que instala el motor al jugar el capítulo suelto. Sin ella, `"1.0"`.
- **Instalación nueva:** tras `new_phone` (§2.6), `phone.store` ofrece Naranjita 1.2 como app **nueva** (Instalar, no Actualizar); se espera con `await: {install: naranjita}` y no hay pantalla de Novedades.
- **Pantallas nuevas de la 1.2** (motor):
  1. **Bienvenida:** icono, "Naranjita 1.2" y dos botones: **Crear una wallet nueva** y **Recuperar una wallet** ("Con tus 12 palabras"). `await: {app: naranjita}` se cumple al llegar a ella.
  2. **Antes de recibir, tu copia de seguridad** (tras Crear): "Vas a ver 12 palabras. Son tu wallet: quien las tenga puede llevarse tus sats." · "Escríbelas en papel, en orden. Sin fotos, sin capturas y sin enviarlas a nadie." · "Nadie de Naranjita te las pedirá nunca." · "Las palabras están en inglés: así funcionan en casi todas las wallets." Botones **Ver mis 12 palabras** y, pequeño, **Más tarde**.
  3. **Tus 12 palabras:** dentro del minijuego `backup` (§12.7), en el teléfono de la mesa. Al crear, el motor genera una semilla nueva (BIP-39, 12 palabras, lista inglesa, sin passphrase) y su primera dirección (`m/84'/1'/0'/0/0`).
  4. **Comprueba tu copia:** "Mira tu hoja, no la pantalla." Las posiciones de `verify_words`. Al terminar, "Copia comprobada."
  5. **Inicio:** como la 1.1. Si la copia no está comprobada, una franja arriba: "Sin copia de seguridad", con **Hacerla**.
  6. **Recibir:** cuando la dirección mostrada ya recibió un pago, muestra la **siguiente** de la misma semilla (`…/0/1`, `…/0/2`…): cada pago, a una dirección distinta.
  7. **Ajustes de la app:** "Versión 1.2 · Recibir, ver bloques y copia de seguridad. Llegarán más funciones con cada versión." · "Copia de seguridad: comprobada" (o "sin comprobar") con **Comprobar mi copia** · **Borrar la wallet de este teléfono** · **Acerca de**. No hay "Ver mis 12 palabras".
  8. **Borrar la wallet de este teléfono:** "Si borras la wallet, solo podrás recuperarla con tus 12 palabras. Sin ellas, tus sats se pierden para siempre." · "¿Tienes tu hoja a mano?" (**Sí, borrar** / **Cancelar**) · "¿Seguro? Esto no se puede deshacer." (**Borrar** / **Cancelar**). Vuelve a la Bienvenida. El botón de borrar no es naranja.
  9. **Recuperar una wallet:** "Escribe tus 12 palabras, en orden." Doce casillas numeradas; teclado con sugerencias de la lista BIP-39 (solo acepta palabras de la lista); cada casilla se corrige por separado. **"Tu hoja"** a la vista, fuera del marco del teléfono (abajo). Al recuperar la buena: "Buscando tus movimientos…" (unos 2 s, interfaz) y el inicio con saldo y movimientos, cada uno en su bloque.
- **"Tu hoja"** (motor): desde que termina el minijuego `backup`, en **Comprueba tu copia** y **Recuperar una wallet**, la hoja dibujada por el motor con las 12 palabras a mano está **fuera del marco del teléfono**, como un papel en la mesa: el teléfono se encoge un poco y la hoja ocupa el borde de la pantalla, visible mientras se escribe; se amplía con un toque. No sale con ninguna otra app. Tras una copia corta (`short: true`), solo muestra la nueva.

- **Recuperar una wallet solo acepta una semilla que generó el propio juego** en este teléfono (las que el motor creó al instalar o al crear una wallet, y que guarda para comprobarlo). Cualquier otra, aunque sea una semilla BIP-39 válida, da el aviso **"Esas palabras no son de esta wallet."**, y las 12 casillas se quedan como estaban para corregirlas. Así nadie puede escribir en el juego la semilla de una wallet real y recuperarla aquí.
- Una semilla con la suma de control mal da el aviso de semilla no válida de su spec (capítulo 3, §7.2).
- Junto con "No escribas aquí las palabras de una wallet real." en Ajustes › Acerca de (§2.5), es el aviso de seguridad de Naranjita. Ningún personaje lo dice.
- **Para comprobar la recuperación, el motor no guarda una copia de la semilla:** guarda solo una huella (la de la clave maestra BIP-32 o un hash), con las mismas protecciones que la semilla. Al borrar la wallet, la semilla desaparece; la huella basta para saber si la recuperada es la misma.

**Línea `seed_word: <1–12>`** (capítulo 3): el globo del jugador muestra **esa palabra de su semilla actual**, que pone el motor. El guion no conoce la palabra. Solo con `speaker: player`, en una mensajería (con `from` si es una conversación de `from`), sin `text` ni `thought`. Es para una **rama de error** (dar una palabra a quien la pide): una persona revisa que no salga en otro sitio.

```yaml
      - id: a1
        speaker: player
        from: Soporte Naranjita
        seed_word: 3
        set: { palabra3: 1 }
```

**Notas de seguridad para el motor (capítulo 3):**
- La semilla se genera con un generador aleatorio seguro del sistema (`Random.secure()` o equivalente), aunque no tenga valor.
- Las pantallas que muestran palabras (el teléfono del minijuego `backup`, "Tu hoja" y Recuperar) se protegen contra capturas y no salen en la vista de apps recientes (Android: `FLAG_SECURE`, con un `MethodChannel` pequeño, sin paquetes nuevos).
- La semilla y la huella se guardan solo en el almacenamiento privado de la app, **excluidas de la copia de seguridad automática de Android** (`android:allowBackup="false"` o reglas de exclusión de datos), y nunca se escriben en registros.
- Si se cierra la app a mitad del minijuego `backup`, se retoma al principio del minijuego con **la misma semilla**.

#### Naranjita 1.3: Lightning — capítulo 4

> 9 de diciembre de 2026 (rehecho el mismo día: el jugador abre su propio canal y el canal se ve como un cubo). Spec: `specs/04-the-lightning.md` §7 y §13.

```yaml
naranjita:
  version: "1.3"
  whats_new: "Lightning: abre un canal y paga al momento."
  verify_words: 3                 # Sigue siendo obligatorio desde la 1.2 (Comprobar mi copia, en Ajustes)
  lightning:
    peer: Nodo de Naranjita       # Con quién se abre el canal (texto simple)
    no_room: "No cabe: tu canal está lleno de tu lado."     # Opcional; sin uso en pantalla desde el 9 dic 2026
    fee_note: "Hoy, el nodo de Naranjita no cobra por pasar tus pagos. Normalmente se paga una comisión pequeña."
  fallback:
    version: "1.2"                # Capítulo suelto: instala la 1.2…
    receive: 10000                # …con este movimiento confirmado en la cadena…
    verified: true                # …y la copia de seguridad marcada como comprobada
```

- **`lightning`** (obligatorio con la 1.3 o mayor): `peer` (texto simple: el único nodo con el que se abren canales en la 1.3) y `fee_note` (texto de pantalla, opcional; sin "por ahora", que suena a oferta). **`no_room`** (opcional, **sin uso en pantalla**): hasta el 9 de diciembre de 2026 salía bajo una factura que no cabía; Naranjita ya no lo muestra (ver el punto 4 de abajo). Se deja en los guiones de los capítulos 4 a 6 por si vuelve a hacer falta. No hay apertura automática de canales ni comisión de apertura: el canal lo abre el jugador (`await: {open_channel: …}`, §6).
- **`fallback.version`** admite además `"1.2"`. **`fallback.verified`** (booleano, solo con `version` `"1.2"` o mayor): la copia queda como **comprobada** sin pasar por el minijuego `backup` (solo para jugar el capítulo suelto y para pruebas).
- **El cubo** (motor): cada canal se dibuja como **un cubo** del tamaño del canal. El **agua** (**azul**, como en los minijuegos; decidido el 9 de diciembre de 2026) es lo que está **de tu lado**, "Puedes enviar: N sats"; lo **vacío** es lo del otro lado, "Puedes recibir: M sats" y, debajo, en pequeño, "(lo tiene el nodo de Naranjita)": son sats del nodo, no del jugador. El tamaño del cubo no cambia: al pagar, el agua baja; al cobrar, sube, con una animación breve (con animaciones reducidas, cambia de nivel sin animar). Es la misma imagen que el minijuego `channel` (§12.8); en `route` (§12.9), el mismo cubo visto desde arriba, como gotas.
- **Pantallas nuevas de la 1.3** (motor; textos del motor salvo los de `lightning`):
  1. **Inicio:** **On-chain** (saldo; hasta el 9 de diciembre de 2026, "En la cadena") y **Lightning** (el cubo con "Puedes enviar" y "Puedes recibir"; sin canal, el cubo vacío y el botón **Abrir canal**). Botones **Recibir** y **Enviar** (hasta el 9 de diciembre de 2026, "Pagar"; el par estándar de las wallets). En los diálogos se sigue diciendo "por la cadena". Los movimientos de Lightning llevan un rayito gris y **no** dicen "En el bloque N".
  2. **Abrir canal:** "Con: `peer`" · **Importe** (lo escribe el jugador, con autocompletado, §6) · **Comisión de la cadena**: tres opciones, **Baja · Normal · Alta** (con su cifra y "más lento" / "lo normal" / "más rápido") · "El canal tendrá: importe − comisión" · **Abrir**. Al abrir, el movimiento **Abrir canal · 9 800 sats · comisión 200 · Pendiente** y el cubo dibujado con trazo discontinuo y "Esperando un bloque". Mientras está pendiente, no se puede pagar ni cobrar por Lightning.
  3. **Recibir:** dos opciones, **On-chain** (debajo, "Por la cadena, con tu dirección. Tarda al menos un bloque."; la dirección, como en la 1.2) o **Lightning** (debajo, "Con una factura. Llega al momento."): el cubo pequeño arriba, con "Puedes recibir: N sats" a la vista; importe y nota (los escribe el jugador, §6) → **Crear factura** → QR, la factura escrita en grupos de 4 (empieza por `lnbcrt` en regtest; el motor la genera), **Copiar** y "Caduca en 1 hora.".
  4. **Una factura que no cabe:** tras `receive_ln_fail` (abajo), **Naranjita no muestra nada**: ni tarjeta, ni estado, ni aviso. En la realidad, quien cobra no ve el fallo; lo ve quien paga (decidido el 9 de diciembre de 2026). El "no cabe" lo cuenta el guion: el mensaje de quien intentó pagar y un pensamiento del jugador. Al crearla tampoco hay aviso propio: el cubo lleno ya se veía en Recibir (las wallets reales suelen avisar antes; lo dice el manual). La factura **sigue valiendo** hasta que caduca: si después hay hueco, se puede cobrar (`receive_ln`).
  5. **Enviar:** las mismas dos opciones que Recibir, **On-chain** y **Lightning**. **Lightning** lleva el mismo texto que en Recibir ("Con una factura. Llega al momento."). **On-chain** se ve **en gris**, solo con "Llega en una versión próxima." debajo, y no se puede tocar (enviar por la cadena llega en el capítulo 8; entonces su texto será "Por la cadena, a una dirección."). **Lightning** → **Escanear** (cámara de Naranjita) o **Pegar factura** → **Resumen**: importe, nota de la factura y **comisión** (con 0, debajo, `lightning.fee_note`) → botón **Pagar** (el confirmar del Resumen sigue siendo "Pagar") → "Pagado" (animación de menos de un segundo; el agua del cubo baja).
  6. **Detalle de un pago Lightning:** importe, comisión, nota, fecha y "Lightning: este pago no está en ningún bloque.". **Abrir canal** sí es de la cadena: "Pendiente" y, cuando entra en un bloque (línea `block`), "En el bloque N".
  7. **Ajustes de la app:** "Versión 1.3 · Recibir, ver bloques, copia de seguridad y Lightning." · **Canales** (solo lectura: el canal con `peer`, como un cubo) · lo de la 1.2 · **Acerca de**.
  8. **Copia de seguridad:** debajo del estado de la copia, "Tus 12 palabras recuperan también tu saldo de Lightning." (en Naranjita es cierto porque su nodo guarda una copia cifrada del estado de los canales; el manual explica que no todas las wallets lo hacen).
  - Sin equivalente en dólares ni en CUP; Enviar › On-chain, desactivado (arriba, punto 5).
- **Actualizar** de la 1.2 a la 1.3 no borra nada (§2.1).

**`fallback` con la 1.3 y un canal** (capítulo 5): para jugar suelto un capítulo que empieza con el canal ya abierto.

```yaml
naranjita:
  version: "1.3"
  # … whats_new, verify_words, lightning, como en el capítulo 4
  fallback:
    version: "1.3"      # Capítulo suelto: instala la 1.3…
    channel: 9800       # …con un canal ya confirmado con `lightning.peer` de 9 800, todo de tu lado (cubo lleno)
    verified: true      # …y la copia comprobada
```

- **`fallback.version`** admite además `"1.3"`. **`fallback.channel`** (entero positivo, solo con `version` `"1.3"` o mayor): el motor crea un canal **ya confirmado** con `lightning.peer`, de esa capacidad, con todo el agua **de tu lado** (puedes mandar `channel`, puedes recibir 0), y el movimiento **Abrir canal** en un bloque del día anterior. Con `channel`, **`receive` es opcional**: sin él, la cadena queda en 0.
- Para el lint, un canal heredado o de `fallback.channel` cuenta como canal abierto: `pay_invoice` y `receive_ln` no necesitan un `open_channel` antes en el capítulo, y la cuenta del cubo empieza en `channel` de tu lado y 0 del otro.

**Línea `block` con la 1.3:** si hay un movimiento **Abrir canal** pendiente, entra en el **primero** de los bloques que añade la línea (pasa a "En el bloque N") y el canal queda abierto (el cubo, con trazo continuo). Los pagos de Lightning no entran nunca en un bloque. Vale también en una línea de escena `comic` ("Un rato después").

**Línea `receive_ln: <sats>`:** la última factura del jugador (`create_invoice`, §6) se cobra (también si antes tuvo un `receive_ln_fail`: la misma factura, otro intento): un movimiento entrante de Lightning, ya **Recibido** (sin Pendiente ni bloque); el agua del cubo sube. Lint: igual al `suggest.amount` del último `create_invoice` y cabe en "Puedes recibir". Se aplica como `receive` (antes del `text`, sin esperar toque); no muestra banner por sí solo (lo pone la misma línea con `notify: naranjita`).

**Línea `receive_ln_fail: <sats>`:** alguien intentó pagar la última factura y **no cabe** ("Puedes recibir" es menor que el importe): no entra nada y Naranjita no muestra nada (punto 4 de arriba). Lint: igual al `suggest.amount` del último `create_invoice` y **mayor** que "Puedes recibir" en ese momento. Se aplica como `receive`. El texto de la línea lo dice quien intentó pagar (en el capítulo 4, la tía por *Tía Carmen*).

```yaml
      - id: n1
        receive_ln_fail: 8000
        speaker: system
        notify: teveotodus
        from: Tía Carmen
        text: "Me dice que no se pudo. Que no encontró camino."
        await: notification
```

**Línea `invoice: {amount, note, from, fee, screen | screen_corners}`:** la **factura de otra persona** (en el capítulo 4, la de Tomás), para que el jugador la escanee (`await: scan`).
- `amount` (entero positivo, sats), `note` (texto simple: la nota que sale en el Resumen) y `from` (texto simple: quién cobra) son obligatorios. `fee` (entero desde 0, obligatorio): la **comisión de la ruta** que muestra el Resumen. No va dentro de la factura: la calcula la wallet de quien paga; el guion la escribe para que sea fija. Con `fee: 0`, el Resumen muestra `lightning.fee_note`.
- En una escena `comic`, el motor dibuja el **QR** sobre la pantalla en blanco de la imagen. Dónde está esa pantalla (opcional, **uno de los dos**, no ambos; con los dos, error):
  - `screen`: un rectángulo recto, como fracciones de la imagen `[x, y, ancho, alto]` (de 0 a 1, desde arriba a la izquierda). Tiene que caber dentro de la imagen (`x + ancho ≤ 1` e `y + alto ≤ 1`); si se sale, error.
  - `screen_corners` (9 de diciembre de 2026): las **4 esquinas** de la pantalla del dibujo, para cuando está en perspectiva: `[x0, y0, x1, y1, x2, y2, x3, y3]`, 8 fracciones de la imagen (de 0 a 1), en este orden: **arriba a la izquierda, arriba a la derecha, abajo a la derecha, abajo a la izquierda** (el sentido de las agujas del reloj). Tienen que formar un **cuadrilátero convexo**. El motor deforma la factura hasta encajarla en esas 4 esquinas.
  - Sin ninguno de los dos, el motor dibuja **el teléfono de quien cobra** (en el capítulo 4, el de Tomás), en vertical y centrado sobre la viñeta, con la factura en su pantalla. En los comentarios de los guiones y en las specs se llama así, "el teléfono de quien cobra" (no "tarjeta centrada").
- En una mensajería, la factura sale como globo de texto (`lnbcrt…`) con su QR pequeño.
- La línea lleva `speaker` y `text`. La factura la genera el motor (o el nodo regtest en el Modo Simulador real).

```yaml
      - id: l2
        speaker: system
        text: "Tomás: Pues aquí tienes mi factura."
        invoice: { amount: 8000, note: Rebobinar turbina, from: Tomás, fee: 0, screen: [0.44, 0.55, 0.21, 0.21] }
        # O, si la pantalla del dibujo está en perspectiva:
        # invoice: { amount: 8000, note: Rebobinar turbina, from: Tomás, fee: 0,
        #            screen_corners: [0.45, 0.54, 0.64, 0.56, 0.63, 0.77, 0.44, 0.75] }
```

- Una escena con `open_channel`, `receive_ln`, `receive_ln_fail`, `create_invoice`, `scan` o `pay_invoice` lleva `skippable: false` (saltar no abre, no recibe ni paga).

#### Naranjita 1.3: pagos retenidos y `fallback.local` — capítulo 6

> 9 de diciembre de 2026. Lo comprueba `lint-content` (9 dic 2026). Spec: `specs/06-the-plaza.md` §7.7.

La 1.3 **no cambia de versión**: las wallets reales no necesitan nada especial para pagar una factura retenida (*hold invoice*). El guion pone los textos:

```yaml
naranjita:
  # … lo de la 1.3
  hold:
    pending: Pendiente · retenido por Mostrón     # El movimiento mientras está bloqueado
    paid: Pagado · Mostrón                        # Tras liberar
    canceled: Cancelado · no salió de tu wallet   # Tras cancelar
    balance: Retenidos                            # Etiqueta aparte del saldo: "Retenidos: 4 869"
  fallback:
    version: "1.3"
    channel: 9800
    local: 7798          # Lo que queda de tu lado del canal (sin `local`, todo: el cubo lleno)
    verified: true
```

- **`hold`** (obligatorio si el capítulo usa `await: lock`, §6): cuatro textos de pantalla. Un pago retenido sale con un candado gris. Mientras dura, **lo retenido no se puede mandar**: "Puedes enviar" baja en esa cantidad y aparece "`balance`: N". El cubo no cambia de nivel hasta que se libera (entonces baja) o se cancela (vuelve a estar disponible).
- **`fallback.local`** (entero positivo, solo con `channel`, no mayor que `channel`): lo que hay **de tu lado** del canal al jugar el capítulo suelto; el resto, del otro lado ("Puedes recibir").

#### Naranjita 1.4: la dirección Lightning — capítulo 6 (E6b)

> 10 de diciembre de 2026. Spec: `specs/06-the-plaza.md` §4.6b y §7.12 (pantallas, textos del motor y la tabla de funciones).

La 1.4 llega por Apklisto, como actualización (§2.1), y añade **la dirección Lightning para cobrar** (`ln_address_receive`) y **pagar a una dirección Lightning** (`ln_address_send`, sin uso en los capítulos 6 y 7). En el código, `has(Feature.lnAddressReceive)` y `has(Feature.lnAddressSend)`; nunca se comparan versiones (spec 06 §7.12).

```yaml
phone:
  store:
    - app: naranjita
      publisher: Equipo Naranjita
      version: "1.4"                # Actualización: Naranjita llega en la 1.3
      text: Wallet de Bitcoin.
naranjita:
  version: "1.4"                    # La versión a la que llega el capítulo (la de `store`)
  whats_new: "Tu dirección Lightning: te pagan con un nombre, como un correo. Y paga a una dirección Lightning."
  # … verify_words, lightning, hold, como en la 1.3
  ln_address:
    domain: naranjita.kvola         # Fijo. Sin esquema (https://) ni barras. Acaba en .kvola (tone.md)
    nicknames: [mamey27, guayaba14, caimito08, mango52, zapote63, guanabana19]
  fallback:
    version: "1.3"                  # Capítulo suelto: llega en la 1.3 y actualiza en la historia
    channel: 9800
    local: 7798
    verified: true
```

- **`ln_address`** (obligatorio si `version` ≥ "1.4"; error con una versión menor): `domain` (texto simple: el servidor; sin esquema, sin `/`, termina en `.kvola`) y `nicknames` (lista no vacía de apodos: solo minúsculas y cifras, **sin guion** (decisión de la persona, 10 de diciembre de 2026: `mamey27`, no `mamey-27`); en el capítulo 6, una fruta y dos cifras pegadas; **sin animales**, que son de los alias de Mostrón, ni nombres de apps del juego). El **apodo que se ofrece** lo elige el motor de esa lista, siempre el mismo para la misma wallet (por ejemplo, con un número derivado de la semilla); en las pruebas y en el `fallback` de capítulos posteriores, el primero.
- **El nombre del jugador como dirección:** `{nombre}` en minúsculas; las tildes fuera (á→a…), ñ→n, ü→u; **sin espacios ni guiones** (los espacios se quitan: "José Martí" → `josemarti@naranjita.kvola`; decisión de la persona, 10 de diciembre de 2026); todo lo que no sea `a-z` o `0-9`, fuera. Si queda vacío, solo se ofrece el apodo. (LUD-16 admite también `-`, `_` y `.`; el juego no los usa.)
- **Pantallas** (motor; textos en la spec 06 §7.12): Recibir › Lightning con la tarjeta **Tu dirección Lightning** arriba (o **Crear mi dirección**) y, debajo, **O con una factura**; **Elige el nombre de tu dirección** (dos opciones y **Crear**; sin teclado); la tarjeta de la dirección (entera, **nunca recortada**, con lo de después de la @ en negrita, QR, **Copiar**, **Compartir** y el enlace **¿Cómo funciona?**); la hoja **¿Cómo funciona?**; la hoja **Compartir**; el movimiento *"Recibido · a tu dirección Lightning"*; **Enviar › Lightning** con **Pegar factura o dirección** y la pantalla **Pagar a una dirección Lightning**; Ajustes (*"Versión 1.4 · …"* y la entrada **Dirección Lightning**, sin borrar ni cambiar el nombre).
- **Compartir** (hoja del motor): las mensajerías instaladas y, al elegir una, sus chats; deja la dirección **escrita en la caja del chat elegido, sin enviar**. Cuenta como Copiar + abrir esa mensajería + Pegar: cumple `copy_ln_address` y deja cumplidas las líneas `await: {app: <esa mensajería>}` y `await: paste` que siguen (pasan solas si el chat es el que toca; si no, esperan como siempre).
- **Actualizar no borra nada** (§2.1). Los pagos retenidos de Mostrón siguen igual.

**Línea `receive_ln_address: <sats | {lock: <orden>}>`:** alguien paga **a la dirección Lightning** del jugador: el servidor le pide al teléfono una factura nueva (el jugador no hace nada) y entra un movimiento de Lightning ya **Recibido** (*"Recibido · a tu dirección Lightning"*); el agua del cubo sube. El importe es un entero positivo o `{lock: <orden>}` (lo que se bloqueó en esa orden de `my_orders` en el mes del indicador, como el placeholder `{lock:<orden>}`). Se aplica como `receive` (antes del `text`, sin esperar toque); no muestra banner por sí sola (lo pone la misma línea con `notify: naranjita`). Lint: después de un `create_ln_address` en el capítulo (o con la dirección heredada); con `naranjita.version` ≥ "1.4"; necesita `online`; **cabe en "Puedes recibir"** en todos los meses; la escena lleva `skippable: false`.

```yaml
      - id: k4
        receive_ln_address: { lock: venta2 }
        speaker: system
        notify: naranjita
        text: "Recibidos {lock:venta2} en tu dirección Lightning."
```

**Herencia** (§13): la versión 1.4 y **la dirección elegida** (nombre o apodo) pasan a los capítulos siguientes. Propuesta para el `fallback` de los capítulos 7 y siguientes (spec 08 §13): `fallback.ln_address: <dirección completa>` (por ejemplo, `mamey27@naranjita.kvola`, el primer apodo), solo con `fallback.version` ≥ "1.4".

### 2.6 Teléfono nuevo dentro de la historia (`new_phone`) — capítulo 3

> 9 de diciembre de 2026.

En el capítulo 3 el teléfono se rompe y el jugador sigue con uno viejo. La línea `new_phone` cambia el teléfono **de la historia**:

```yaml
      - id: l1
        new_phone:
          installed: [teveotodus, tuzona, apklisto, settings]
          look: old
        speaker: player
        thought: true
        text: Sin Susurro. Sin Naranjita. Sin nada.
```

- **`installed`:** las únicas apps que quedan, en orden. Las demás desaparecen del inicio.
- **`look`:** el aspecto del teléfono. De momento solo `old` (otro fondo de pantalla, más gris).
- **Se vacían:** todos los mensajes, los contactos añadidos por alias y Naranjita entera (versión, semilla, direcciones, saldo y movimientos). **La semilla vieja se borra de verdad**, sin huella. Después, `phone.chats` vuelve a rellenar los chats de ambiente que falten.
- **Se conserva:** nombre y género, variables, el indicador "Tu dinero", `phone.contacts` (señas y avatares).
- **Los datos del juego no se tocan nunca:** respuestas de las pruebas (si alguna vez las hay), progreso, capítulos jugados y accesibilidad.
- Se aplica como `receive` (antes del `text`, sin esperar toque). La escena lleva `skippable: false`.
- **`phone.store` en un capítulo con `new_phone`:** puede ofrecer apps que están en `phone.installed` aunque no lleven `version`, porque tras `new_phone` hay que instalarlas de nuevo (en el capítulo 3, Susurro). Con `version` mayor, la app se ofrece como instalación nueva si ya no está instalada.
- El nuevo teléfono se hereda al capítulo siguiente (§13).

### 2.7 Sin datos dentro de la historia (`network`) — capítulo 5

> 9 de diciembre de 2026. Lo comprueba `lint-content`. Spec: `specs/05-the-blackout.md` §8.

En el capítulo 5 se cae la corriente del país y, horas después, los datos. La línea `network` dice si el teléfono **de la historia** tiene datos. No tiene nada que ver con la conexión del teléfono real: todo es simulado.

```yaml
      - id: l1
        network: offline          # offline | online
        speaker: system
        text: Más tarde, en el portal de Rolando. Las antenas se quedaron sin batería. Ni datos.
```

- **`network: offline`:** la barra de estado, sin rayitas. **Susurro** y **TeVeoTodus** (y cualquier mensajería): los mensajes del jugador se quedan con el **reloj de "sin enviar"** y no llega nada. Por eso, sin datos, el guion no pone mensajes de nadie (tampoco de Faro). **Naranjita:** Enviar › Lightning y Recibir › Lightning dan "Sin conexión. Lightning necesita internet para pagar y para cobrar." (texto del motor). Recibir › On-chain sí muestra la dirección (se genera en el teléfono, sin datos); lo que no se ve es lo que entra, que no aparece hasta que vuelven los datos. **Apklisto:** "Sin conexión". **Marañón** (§2.8): solo **Enviar › Fichas**, **Recibir › Fichas** y **Escanear** (guardan lo que reciben, sin saber si ya se gastó); **Recibir › Lightning** y **Enviar › Lightning**, en gris con "Sin conexión".
- **`network: online`:** vuelven las rayitas. Los mensajes pendientes del jugador **se envían solos** (doble marca) y los que llegan son los que pone el guion. Marañón **no** canjea nada solo: lo hace el jugador.
- Se aplica como `receive` (antes del `text`, sin esperar toque). Una línea con solo `network` es válida (añadir `network` a `LINE_ACTIONS`). Vale en escenas `phone` y `comic`.
- **Al empezar cada capítulo hay datos** (`online`): no se hereda (§13). Saltar una escena aplica su último `network` (§1). Tras `lose`, vuelve a `online`.
- Una escena con `network` lleva `skippable: false` solo si además cambia estado; si no, saltarla aplica el `network` igual.

### 2.8 Marañón, la wallet de fichas (`maranon`, `mint_down`) — capítulo 5

> 9 de diciembre de 2026. Lo comprueba `lint-content`. Spec: `specs/05-the-blackout.md` §7 y §13.

**Marañón** es la wallet de ecash del juego (fichas de una mint). Sigue los flujos de una wallet Cashu real (en el manual se nombran Cashu y ElCaju), con nombre, icono y diseño propios. **Es aparte de Naranjita:** se instala desde Apklisto como cualquier app (`phone.store`, `await: {install: maranon}`). Su icono va **en color** (`assets/icons/maranon.webp`, decisión de la persona del 9 de diciembre de 2026), pero **la interfaz, las fichas y los vales nunca llevan el naranja de Bitcoin** (son promesas de la mint, no bitcoin en tu poder): el chip de la mint, el saldo y las fichas, en gris; el vale impreso es una fotocopia en blanco y negro, con la mascota en grises. Como en Naranjita, **las pantallas y sus textos son del motor**; el guion pone la mint, los vales y las fichas.

```yaml
maranon:
  version: "1.0"
  mints:
    - id: la-esquina                         # Minúsculas y guiones
      name: La Esquina                       # Texto simple
      url: https://mint.laesquina.kvola      # Siempre en la terminación .kvola del juego
      units: [sat, usd]                      # sat y/o usd ("dólares en fichas")
  vouchers:                                  # Vales de papel con QR
    - { id: vale-yunior, amount: 500, mint: la-esquina, spent_by_other: true }
    - { id: vale-vuelto, amount: 500, mint: la-esquina, spent_by_other: false, tokens: [256, 128, 64, 32, 16, 4] }
```

- **`version`** (texto entre comillas): la de `phone.store`.
- **`mints`:** las mints que existen en el capítulo. `url` siempre en la terminación `.kvola` del juego (inventada: fuera del juego no existe). `units`: `sat` y, si la mint los da, `usd` (en la historia, "dólares en fichas"; en el manual, *stable sats*).
- **`vouchers`:** cada vale tiene `id`, `amount` (sats), `mint` y `spent_by_other` (booleano: si alguien lo cobró antes, al escanearlo con datos sale "Esta ficha ya se gastó."). `tokens` (opcional): las fichas que da al canjearlo (potencias de 2 que suman `amount`). **El QR del vale lo dibuja el motor: un token `cashuB…` con formato válido pero falso, que no se puede canjear en ninguna mint. Nunca un token real**, ni en imágenes, ni en textos, ni en el guion. El mismo `id` dibuja siempre el mismo QR (en la viñeta, en la foto del grupo y en la mesa). Sobre papel, el motor usa el kit: `vale`, `vale-doblado`, `vale-arrugado`, y escribe la cifra a mano.
- **Las fichas las fija el guion**, no el motor: en `mint_tokens`, en los pagos y cobros de los minijuegos, en los vales y en `melt`. Cada ficha es una **potencia de 2** (1, 2, 4… 512, 1 024…), como en Cashu. Al cargar, lo realista es lo que pide una wallet como ElCaju: las menos fichas posibles (2 500 = 2 048 + 256 + 128 + 64 + 4). El motor lleva la cuenta de qué fichas tiene el teléfono.

**Pantallas** (motor; textos de la spec §7.2). **Disposición como ElCaju** (9 de diciembre de 2026; ElCaju es MIT: se imita la disposición, no el logo, los recursos, los textos ni el código): todo en **Recibir** y **Enviar**, y en cada uno, **Fichas** o **Lightning**, como Naranjita (Recibir/Enviar › On-chain/Lightning). **Lightning va siempre segundo.** "Cargar" y "pasar a tu wallet" son palabras de la historia y del manual, no botones.
1. **Bienvenida:** icono y "Marañón. Fichas de ecash." Botón **Añadir una mint**. `await: {app: maranon}` se cumple al llegar a "Añadir una mint" (desde un enlace o escaneando un QR).
2. **Ficha de la mint:** nombre, unidades (las de `units`: "sats" en el capítulo 5; con `usd`, "sats · dólares") y el aviso: "La mint guarda los sats de tus fichas. Si la mint desaparece, tus fichas no valen nada. Guarda aquí solo lo que vayas a gastar." Botón **Añadir**.
3. **Inicio:** arriba, el chip de la mint activa ("● La Esquina"; punto gris, nunca naranja) y el engranaje de Ajustes; en medio, el saldo ("2 500 sats") y debajo, pequeño, "En fichas"; abajo, la fila **Recibir · (Escanear) · Enviar**. Línea fija abajo: "Los sats de tus fichas los guarda la mint hasta que los pasas a tu wallet." Sin Historial en la 1.0.
4. **Recibir** › **Fichas** ("Pega o escanea fichas o un vale.": canjear con datos, guardar sin datos; en los minijuegos, §12.10 y §12.11) o › **Lightning** ("Carga fichas con una factura.": **cargar**, `mint_tokens`, §6). **Enviar** › **Fichas** ("Paga con un QR, también sin conexión."; en los minijuegos, §12.10) o › **Lightning** ("Paga una factura con tus fichas.": **pasar a tu wallet**, `melt_quote` y `melt`, §6). **Escanear**: con una factura abre Enviar › Lightning; con fichas o un vale, Recibir › Fichas. Sin datos, las dos opciones de Lightning salen en gris con "Sin conexión".
5. **Ajustes:** **Mints** (la lista, con "Mint activa" y **Añadir una mint**), "Versión 1.0" y **Acerca de** (como en Naranjita: wallet del juego, sats del Simulador, sin valor real). Sin semilla en la 1.0: lo cuenta el manual.

**Línea `mint_down: <id de mint>`:** desde esa línea, la mint **no responde**: **Recibir › Lightning**, **Recibir › Fichas** con datos y **Enviar › Lightning** dan "No se puede conectar con La Esquina."; el saldo sigue a la vista, **en gris**, con "Mint sin respuesta". No hay botón de recuperar. Si un minijuego tiene una luz con esa `mint` (§12.10), se apaga. Se aplica como `receive` (antes del `text`); no muestra banner por sí sola (lo pone la misma línea con `notify: maranon` y su texto). La escena lleva `skippable: false`. *El capítulo 5 ya no la usa (decidido el 9 de diciembre de 2026: la mint de Pedrito no desaparece); queda para capítulos posteriores.*

- Marañón (versión, mints añadidas, fichas, estado de cada mint) **se hereda** como Naranjita (§13).
### 2.9 Mostrón, la app P2P (`mostron`, `trade`, `counterpart_marks`, `receipt`) — capítulo 6

> 9 de diciembre de 2026. Lo comprueba `lint-content` (9 dic 2026). Spec: `specs/06-the-plaza.md` §7.

**Mostrón** es la app para comprar y vender sats entre personas. Imita los flujos, la disposición, la paleta y las etiquetas cortas de **Mostro** (cliente `MostroP2P/app`, v2) **con código y dibujos propios**, con permiso de su equipo para el diseño, y **sin su mascota**. Se instala desde Apklisto (`phone.store`, `await: {install: mostron}`). Icono: `ICON-mostron` (un troll verde fuertote, dibujo propio). **Nada naranja dentro de Mostrón:** lima `#92D64F` (te toca, éxito), salmón `#FF8B8B` (vender, disputa), ámbar (espera), gris (cerrado), sobre fondo `#12161F` (spec §7.10). Como en Naranjita, **las pantallas y sus textos cortos son del motor** (spec §7.9: Libro (pestañas **Comprar BTC** y **Vender BTC**, como en Mostro; decisión de la persona, 9 de diciembre de 2026) · Operaciones · Chat, Tomar orden, Recibir tus sats, Crear orden, Bloquear tus sats, Tu operación, Chat, Disputa, Calificar, Requieren tu acción / TE TOCA…); el guion pone las órdenes, quién las toma, las líneas de cada contraparte y los textos largos.

#### 2.9.1 El bloque `mostron`

```yaml
mostron:
  version: "1.0"
  node: Timbiriche                  # El nodo en uso (Ajustes). Su `name` está en `node_picker.nodes`
  fee_pct: 0.6                      # Comisión total del nodo, a medias (0,3 % cada parte)
  price: { usd_btc: 100000, date: "Cifra de referencia del juego, diciembre de 2026" }   # Única fuente de `usd_btc`
  welcome: [ … ]                    # Textos de la primera vez (pantalla de texto; en el capítulo 6, uno solo)
  node_note: "…"                    # Línea de Ajustes › Nodo
  node_picker:                      # "Elige tu nodo": la primera vez, tras la bienvenida (opcional)
    intro: "…"                      # Bajo el título
    trusted_note: "…"               # Línea gris bajo la lista: qué es "De confianza"
    nodes:
      - { id: timbiriche, name: Timbiriche, country: Cuba, trusted: true, currency: CUP, detail: 24 órdenes ahora · desde 2023, image: kit/timbiriche }
      - id: crater-rojo
        name: Cráter Rojo
        country: Marte
        trusted: true
        currency: Solo pesos marcianos   # Chip de moneda
        detail: Sin órdenes · desde 2087   # Línea gris (opcional)
        image: kit/nodo-marte
        refuse:                     # Si lo elige: pensamientos o líneas `aside`, y vuelve a la lista
          - { thought: true, text: "¿Pesos marcianos? …" }
    custom: { text: "…", warning: "…", thought: "…" }   # "Agregar nodo propio": solo explica
    stay_thought: "…"               # Ajustes › Nodo: si intenta cambiar de nodo
  lock_note: La factura caduca en unos minutos.   # Línea fija en Bloquear tus sats (opcional)
  locked_thoughts: { cancel: "…", dispute: "…" }   # Opcional: con los sats bloqueados, Cancelar y Abrir disputa
  orders:                           # El libro (pestaña Comprar BTC)
    - id: tocororo
      side: sell
      fixed_sats: 1500              # Monto fijo (sin prima) …
      method: TuZona
      rating: 4.8                   # Estrellas, una decimal
      reviews: 87                   # Calificaciones recibidas
      since_months: 10              # "desde {mes año}": meses antes del mes del indicador
      cup: { 2026-03: 770, 2026-06: 890, 2026-09: 1100 }
      takeable: true
      alias: tocororo-puntual       # Solo se ve desde que se toma (animal de Cuba + adjetivo)
      card: "0000 0000 0000 2093"   # La que pasa por el chat
    - id: barata
      side: sell
      premium: -6.0                 # … o precio de mercado con prima (%)
      min: 1000                     # Rango en sats
      max: 3000
      method: TuZona
      new: true                     # "★ Nuevo" (sin rating, reviews ni since_months)
      cup: { 2026-03: [480, 1450], … }   # Con rango: [mínimo, máximo]
      takeable: false
      refuse:                       # Lo que pasa al tocarla: líneas `aside` (§7.3), y vuelve al libro
        - { aside: mayra, text: "Mayra: …" }
  my_orders:                        # Las que publica el jugador (`create_order`)
    - id: venta1
      side: sell
      fixed_cup: 2500               # Pesos fijos (capítulo 6): los sats salen de la tasa del mes (nota "Órdenes en pesos")
      method: TuZona
      cup: { 2026-03: 2500, 2026-06: 2500, 2026-09: 2500 }
      prefill: venta0               # Opcional: el formulario sale relleno como esa orden
      cancel_thought: "…"           # Opcional: pensamiento si intenta cancelar antes del bloqueo
      cancel_set: { quiso_cancelar: 1 }   # Opcional: `set` que se aplica con ese pensamiento
      taker: { alias: sijú-amable, rating: 3.8, reviews: 2, since_months: 0 }   # Al bloquear: "Desconocido" y su reputación
      rate: false                   # Si al terminar sale Calificar
```

- **`version`**: la de `phone.store`. **`fee_pct`**: número; el lint comprueba las comisiones con él (abajo).
- **Órdenes:** `id` (minúsculas y guiones, único entre `orders` y `my_orders`), `side` (`sell` en el capítulo 6; `buy` se admite), `method` (texto simple), **o** `fixed_sats` (monto fijo, sin prima) **o** `premium` (número, %) con `min` y `max` (sats). Reputación: `rating` (1,0–5,0), `reviews` (entero ≥ 1) y `since_months` (entero ≥ 0), **o** `new: true`. `cup`: un mapa `mes → pesos` (entero, o `[mínimo, máximo]` si hay rango) con **los tres meses** del capítulo; las cifras se escriben, con la fórmula en un comentario. `takeable`: si se puede tomar (`take_order`); si no, `refuse` (lista no vacía de líneas `aside`). Con `takeable: true`, `alias` y `card` son obligatorios; `mobile` es opcional (8 cifras que empiezan por `00`) y en el capítulo 6 no se usa: el móvil a confirmar es opcional, como en EnZona.
- **El libro** (decisión de la persona, 9 de diciembre de 2026): pestañas **Comprar BTC** (las órdenes de venta, `side: sell`) y **Vender BTC** (las de compra), como en Mostro. **Una orden tomada desaparece del libro**. **Excepción:** la orden propia del jugador, una vez tomada, sigue arriba del libro como *"Tu orden · Tomada"* hasta que bloquea sus sats; después desaparece. El botón flotante **+** (*Crear orden*) se ve en las dos pestañas y deja publicar una orden de **compra o de venta**. Fuera de un `await: create_order`, el formulario se abre y se puede rellenar, pero **Publicar orden** no publica: aviso breve del motor *"Ahora no puedes publicar una orden."*
- **El alias** sale de cada operación, como en Mostro: **no aparece en el libro ni en Bloquear tus sats**; sale desde que los sats están bloqueados, en la operación y el chat (10 de diciembre de 2026). La tarjeta del libro: chip "CUP", "hace N min", los pesos, "Precio de mercado" con la prima o "Monto fijo · por N sats", el método y "★ 4,8 · 87 calificaciones · desde mar 2026" (o "★ Nuevo").
- **Órdenes en pesos (capítulo 6, decisión de la persona del 9 de diciembre de 2026; ya en el motor y en `lint-content`):** en `my_orders`, `fixed_cup: <pesos>` en lugar de `fixed_sats` (uno de los dos, o `premium`). Los pesos no cambian con el mes (`cup` lleva ese mismo número en todos los meses, o es error) y los sats salen de la tasa del mes: `round(fixed_cup / (usd_btc / 1e8 × tasa))`, mitades hacia arriba. Con 2 500 CUP: marzo 4 854, junio 4 237, septiembre 3 425; bloqueo (más la media comisión) 4 869, 4 250 y 3 435. El lint simula el saldo de Naranjita con los del primer mes y exige que quepa en "Puedes enviar" el bloqueo del mes más caro.
- **`my_orders[].taker`**: quien la toma: `alias`, `rating`, `reviews` (entero ≥ 1) y `since_months` (entero ≥ 0), con las mismas reglas que la reputación de `orders` (sin `card`: en tu Historial, un ingreso no dice de dónde viene, §2.3.1). **Bloquear tus sats muestra a quien toma como "Desconocido", con toda su reputación**, como en Mostro (decisión de la persona, 10 de diciembre de 2026; sustituye a "solo alias y ★" del 9 de diciembre): *"Comprador: Desconocido · ★ 3,8 · 2 calificaciones · desde mar 2026"*. **El alias aparece después de pagar la factura retenida**, con el chat (en la cabecera del chat, en *"Tus sats están bloqueados"* y en la operación). En Bloquear tus sats no hay alias que tocar: la hoja **Sobre este nombre** (spec 06 §7.11) solo se abre desde el chat.
- **`my_orders[].cancel_thought` y `cancel_set`**: si el jugador toca **Cancelar operación** antes de bloquear y confirma, el motor no cancela: muestra el pensamiento y aplica `cancel_set` (como `set`).
- **`locked_thoughts`** (`cancel`, `dispute`; textos de pensamiento): con los sats ya bloqueados, **Cancelar** (de mutuo acuerdo) y **Abrir disputa** muestran su hoja real; con "Sí", sale el pensamiento y no pasa nada más. Sin `locked_thoughts`, esos botones no se muestran.
- **Los datos de pago no van en la orden**: solo el método. La tarjeta se pasa por el chat cuando los sats están bloqueados, **en un mensaje sin otras cifras** (la pulsación larga copia el mensaje entero, y Pegar toma sus cifras). El móvil a confirmar no se pasa: es opcional.
- **Sin cuentas atrás:** el motor no muestra plazos (regla de ritmo); como mucho, `lock_note`, fija.
- **Sin "Palabras secretas"** en la 1.0 (las cuenta el manual).
- **`node_picker`** ("Elige tu nodo", cambio pedido por la persona el 10 de diciembre de 2026; spec 06 §7.2.1). Pantalla del motor que sale **una sola vez**, la primera vez que se abre Mostrón, después de **Empezar** y antes del libro; espera `await: {choose_node: <id>}` (§6). Si Mostrón ya tiene nodo (heredado o `fallback`), no sale. Textos cortos del motor: título *Elige tu nodo*, chip *De confianza* (el de moneda lo pone `currency`), botón *Usar este nodo* (apagado hasta elegir), enlace *Agregar nodo propio*, campos *Clave pública* y *Nombre*, *Cerrar*, *"Conectando con {nodo}…"* (≈ 1 s) y, en Ajustes, chip *En uso*.
  - `intro` y `trusted_note`: textos de pantalla.
  - `nodes`: lista de 2 a 8. Cada uno: `id` (minúsculas y guiones, único), `name`, `country`, `trusted` (booleano: chip *De confianza*), `currency` (texto corto: chip con la moneda que acepta, como el *"SIN {moneda}"* de Mostro; p. ej. *CUP*, *Solo oro*), `detail` (opcional, texto de pantalla: la línea gris bajo el nombre, p. ej. *"24 órdenes ahora · desde 2023"*), `image` (opcional: el logo del nodo, del kit; dos nodos pueden compartirlo; sin él o mientras no exista, un círculo liso) y `refuse` (lista de líneas: `aside`, como en `orders`, o pensamientos del jugador, `{thought: true, text}`). **Exactamente un nodo** tiene `name` igual a `mostron.node`: ese **no lleva** `refuse`, y todos los demás **sí**. Al elegir uno con `refuse` y tocar *Usar este nodo*, salen sus líneas, se quita la marca y vuelve a la lista (sin castigo).
  - `custom` (`text`, `warning`, `thought`): la hoja *Agregar nodo propio*. Los campos salen en gris y no se escriben; solo *Cerrar*. Al cerrar, `thought` como pensamiento.
  - `stay_thought`: en **Ajustes › Nodo** se abre la misma lista con el nodo en uso marcado *En uso*; si elige otro y toca *Usar este nodo*, sale este pensamiento y no cambia de nodo.
  - Todos los textos pasan por género, términos prohibidos y placeholders.

#### 2.9.2 Las operaciones y el chat (`trade`)

Una **operación** empieza al tomar una orden (`take_order`) o cuando alguien toma una del jugador (`counterpart_marks: take`). Su id es el de la orden. Estados (nombres del protocolo de Mostro): `pending`, `waiting-buyer-invoice`, `waiting-payment`, `active`, `fiat-sent`, `settled-hold-invoice`, `success`, `canceled`, `cooperatively-canceled`, `canceled-by-admin`, `settled-by-admin`, `dispute`, `expired`. El motor los avanza con las acciones del jugador y con `counterpart_marks`.

- **`trade: <orden>`** en una línea: la línea va al **chat de esa operación**. Con `speaker: counterpart`, globo recibido con el alias y el avatar de la contraparte (un animal geométrico de color que pinta el motor); con `speaker: player`, globo enviado. El chat solo existe desde que los sats están bloqueados (`active`): antes, error.
- Con `notify: mostron`, el banner muestra el alias y el texto; `await: notification` abre ese chat.
- En el chat, una pulsación larga copia el mensaje (como en las mensajerías, §2.3): así se lleva la tarjeta a TuZona.

#### 2.9.3 Lo que hace la otra parte (`counterpart_marks`)

Línea con `trade` y `counterpart_marks`, que se aplica como `receive` (antes del `text`, sin esperar toque):

| Valor | Qué pasa |
|---|---|
| `take` | Alguien toma la orden del jugador (`my_orders`): "Esperando la factura del comprador…" (≈ 1 s) y **Bloquear tus sats** con *"Comprador: Desconocido"* y la reputación de `taker` (★, calificaciones y "desde"). El alias, después de `lock`. |
| `lock` | La contraparte bloquea sus sats (compra del jugador): la operación pasa a `active`, chip **TE TOCA**, "Los sats están bloqueados. Ya puedes enviar el pago." |
| `fiat_sent` | La contraparte marca **Fiat enviado** (venta del jugador): "{alias} marcó: Fiat enviado.", chip TE TOCA, "Confirma que recibiste N CUP. Revisa tu cuenta de TuZona antes de liberar." |
| `release` | La contraparte libera (compra del jugador): "Operación completada." Mostrón paga la factura del jugador: va con una línea `receive_ln` en la misma línea (la comisión de ruta la paga el nodo). |
| `dispute` | La contraparte abre una disputa: chip **DISPUTA**, "Tus sats siguen bloqueados. Un árbitro revisará el caso." El minijuego `dispute` (§12.13) la resuelve. |

#### 2.9.4 El comprobante (`receipt`)

`receipt: {card, bank, from_name, from_card, time_offset_min, op}` en una línea de `speaker: counterpart` con `trade` y `text`: la contraparte manda **una foto de un comprobante de TuZona**: la captura de **su** pantalla, que **dibuja el motor** con el aspecto de **Detalles de la transferencia** (§2.3.1, "Transferencia confirmada"): el importe de la orden en el mes actual, el banco de destino `bank` (su logo y nombre), la tarjeta de destino `card` **completa** (casi la del jugador: cambia el orden de dos de las cuatro últimas), la fecha de hoy, la hora del teléfono **más** `time_offset_min` minutos, el No.Operación `op` y, como en EnZona, la **cuenta de origen con el nombre de quien paga** (`from_name`, texto simple, inventado) y `(últimos 4 de from_card) CUP`. Es el único sitio del juego donde se ve el nombre de quien paga (decidido el 9 de diciembre de 2026): en el Historial del jugador, los ingresos no lo llevan. Es falso a propósito: lint, abajo.

#### 2.9.5 Las comisiones y el cubo

- Compra (`take_order` de `fixed_sats` S): la factura del jugador es de **S − round(S × fee_pct / 200)** (1 500 → 1 495). Ese es el `suggest.amount` del `create_invoice` y el `receive_ln` de `counterpart_marks: release`.
- Venta: `lock` retiene **S + round(S × fee_pct / 200)** (5 000 → 5 015; en el capítulo 6, marzo, 4 854 → 4 869) del lado del jugador: no se puede gastar mientras dura. `release` lo paga (el cubo baja); `result: cancel` del minijuego `dispute` (§12.13) lo devuelve. Comisión de ruta del bloqueo: 0 (regla del nodo de Naranjita).
- Redondeo: a la unidad, las mitades hacia arriba (como Mostro).

#### 2.9.6 Marañón suelta (`maranon.fallback`)

Para jugar suelto un capítulo que empieza con fichas: `maranon.fallback: {mint, tokens}`. El motor instala Marañón con la mint `mint` añadida y esas fichas (potencias de 2). Solo si `maranon` está en `phone.installed`.

#### 2.9.7 Mostrón: la tarjeta de Disputas y `mostron.fallback` — capítulo 7 (NUEVO)

> 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §7.5. Pendiente en `lint-content` y en el motor.

- **La tarjeta de Disputas** (motor, sin campo): en **Chat › Disputas**, arriba de la lista, una tarjeta fija gris con un icono de escudo: *"Solo el árbitro de este chat resuelve tu disputa. No cobra, no te pide tus palabras y no te escribe por otra app. La clave del chat se da solo con el botón de la disputa. Si alguien te escribe sobre tu disputa por fuera de Mostrón, no es de Mostrón."* Sale en todos los capítulos desde que se programa (también en el 6, sin cambiar su guion).
- **`await: {app: mostron, screen: disputes}`**: el jugador abre Mostrón y llega a **Chat › Disputas**. Mientras espera, el motor resalta **Chat** y después **Disputas**. Sin `text`.
- **`mostron.fallback`** (opcional): para jugar suelto un capítulo que viene de una disputa. `disputes`: lista de `{alias, result}` (`result`: `cancel` o `settle`), que salen en Disputas como cerradas ("Cancelada por el árbitro" o "Resuelta por el árbitro"). Solo si `mostron` está en `phone.installed`. Con un `mostron` heredado no se usa.
- En un capítulo que solo abre Disputas, el bloque `mostron` lleva lo obligatorio (`version`, `node`, `fee_pct`, `price`, `welcome`, `node_note`) y puede ir **sin** `orders` ni `my_orders`.

### 2.10 Balsa, el navegador (`browser`, `phone.web`, `website`) — desde el Prólogo

> 10 de diciembre de 2026. Nombre decidido por la persona el 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §7.9. **Desde el Prólogo** (decisión de la persona, 10 de diciembre de 2026): preinstalada, como Mensajes, sin uso obligatorio hasta el **primer uso guiado del capítulo 3** (`s5-faro`). Las webs comunes van en un catálogo (§2.10.1).

**Balsa** es el navegador del juego (app `browser`). Viene **preinstalado desde el Prólogo**, como Mensajes. Al abrirla sin más, **página en blanco**. Es mínimo: una **barra de dirección** con **candado**, **Atrás** y la página. Al tocar la barra se ve **la dirección entera**, sin recortar. Ni pestañas, ni buscador, ni marcadores. **Solo abre las webs del catálogo común vigentes en el capítulo (§2.10.1) y las páginas que declara el capítulo**, sin cargar nunca una web real. Si alguien escribe a mano una dirección que no está en ninguno de los dos: *"No se puede abrir esta página."* (motor). Diseño propio, sin copiar el de ningún navegador real. Icono: `balsa` (`app/assets/icons/balsa.webp`, encargo de imagen; mientras, uno genérico).

```yaml
phone:
  store:
    - app: mostron
      publisher: Equipo Mostrón
      version: "1.0"
      text: …
      website: mostron.kvola             # Enlace "Sitio web" de la ficha: abre esa página en Balsa
  web:
    pages:
      - url: naranjita.regalos-app.kvola # Sin esquema (https://). Puede llevar ruta: mostron.kvola/descargas
        title: Naranjita · Regalo        # Texto de la pestaña de Atrás y del lector de pantalla
        blocks:
          - icon: naranjita              # Un icono de app/assets/icons/
          - heading: ¡Feliz aniversario, Naranjita!
          - text: Verifica tu wallet para recibir tu regalo.
          - fields: { count: 12, think: [ "…", "…" ] }   # Casillas que no dejan escribir
          - button: Recibir mi regalo    # No hace nada
          - link: { to: mostron.kvola/descargas, text: Descargas }   # A otra página declarada
          - seal: { label: Sello del archivo, value: KDMPBHAF }       # §2.13
```

- **`url`**: dominio inventado que acaba en **`.kvola`** (tone.md), con ruta opcional (`/descargas`). Única en el capítulo. **Nunca parecido a un dominio real.**
- **`blocks`**: en orden, cada uno con **una** clave: `icon`, `heading`, `text`, `fields`, `button`, `link`, `seal` o `version` (§2.10.1: la versión publicada de una app). Textos de pantalla (pasan por género, términos y placeholders).
- **`fields`**: `count` casillas numeradas (en el capítulo 7, 12). **No dejan escribir:** al tocar una, salen los pensamientos de `think` (lista de textos del jugador) y Balsa se cierra. Así se enseña sin que nadie teclee palabras de verdad.
- **El candado sale en todas las páginas**, también en las falsas: es justo lo que se enseña. No hay campo para quitarlo.
- **Cómo se llega:** tocando un `link` en un chat (§7.4), el **Sitio web** de una ficha de Apklisto (`website`, que es una `url` declarada, o la del catálogo, §2.10.1), un `link` de otra página o escribiendo la dirección en la barra. En el capítulo 7 no hace falta escribir direcciones.
- **`phone.store[].website`** (opcional): una `url` de `phone.web.pages` o del catálogo (§2.10.1). La ficha muestra el enlace **Sitio web** debajo de "Desarrollador". La ficha **no** muestra el sello.
- **Acciones** (§6, "Capítulo 7"): `{browser: <url>}` (Balsa está en esa página) y `{browser_bar: <url>}` (el jugador toca la barra y ve la dirección entera). Las usan los minijuegos; el guion también puede.
- **Las páginas del guion no se heredan:** cada capítulo declara las suyas. Las webs comunes, las de cada app, van en el catálogo (§2.10.1), que vale en todos los capítulos.
- **Sin conexión, sin webs** (NUEVO, 10 de diciembre de 2026): con `network: offline` (§2.7), Balsa muestra "Sin conexión." (texto del motor) en lugar de la página, también al tocar un enlace o el Sitio web.

#### 2.10.1 El catálogo común de webs (`content/web/sites.yaml`)

> 10 de diciembre de 2026. Decidido por la persona: un catálogo **solo para las páginas estables** (la casa de cada app). Las que dependen de una escena siguen en el `phone.web` de su guion. Ya lo leen el motor y `lint-content`.

Un único archivo, `content/web/sites.yaml`, que el motor carga en **todos los capítulos**:

```yaml
published:                                  # Versiones publicadas, por capítulo
  naranjita: { 1: "1.0", 2: "1.1", 3: "1.2", 4: "1.3", 6: "1.4" }
  naranjita-max: { 1: "6.6" }               # También las copias, por su id

sites:
  - url: naranjita.kvola
    chapter: 1                              # Existe desde el capítulo 1
    app: naranjita                          # Su ficha de Apklisto enlaza aquí ("Sitio web")
    title: Naranjita
    blocks:
      - icon: naranjita
      - heading: Naranjita
      - text: Wallet de Bitcoin para tu teléfono.
      - version: naranjita                  # "Versión 1.2" en el capítulo 3
      - text: Descárgala en Apklisto. La publica Equipo Naranjita.
      - link: { to: naranjita.kvola/ayuda, text: Ayuda }   # Solo se pinta desde el capítulo 3
  - url: naranjita.kvola/ayuda
    chapter: 3
    title: Ayuda · Naranjita
    blocks: [ … ]
  - url: superappsgratis.kvola
    chapter: 1
    copy: naranjita-max                     # La ficha de la copia enlaza aquí
    …
```

**Lo que lee el motor:**

1. **`sites[]`**: cada web con `url`, `chapter` (entero, 0 = Prólogo), `title`, `blocks` y, opcionales, `app` o `copy` (no los dos). `url`, `title` y `blocks` como en `phone.web.pages` (§2.10).
2. **Webs vigentes:** en el capítulo N, las de `chapter ≤ N`. Las demás no existen: escribirlas da *"No se puede abrir esta página."* y nada enlaza a ellas.
3. **Unión con el guion:** las páginas vigentes del catálogo se suman a `phone.web.pages`. **Una página del guion con la misma `url` sustituye a la del catálogo** en ese capítulo (el capítulo 7 redeclara `mostron.kvola` con el enlace Descargas).
4. **`app`:** la ficha de Apklisto de esa app muestra **Sitio web** con esta `url` si el `phone.store[]` del capítulo no pone otro `website`. Vale también para las fichas de las apps que **ya no están en `store`** (las de capítulos anteriores que se ven en Apklisto), y no se pinta si la app no tiene ficha.
5. **`copy`:** igual, para la ficha de esa copia (`phone.store[].copies[].id`) cuando la copia sale en Apklisto.
6. **Bloque `link`:** si su `to` no es una página vigente en el capítulo, **no se pinta** (sin error en el motor).
7. **Bloque `version: <id>`** (vale también en `phone.web.pages`): una línea "Versión 1.2" (texto del motor) con la versión **publicada**: el valor de `published[<id>]` del mayor capítulo que no pase del capítulo en curso. **Nunca la instalada.** Sin valor, el bloque no sale. `<id>` es el de una app o el de una copia. **Si la actualización llega a mitad del capítulo** (su entrada de `phone.store` aparece más tarde, por ejemplo Naranjita 1.4 desde `s6-direccion/u0` en el capítulo 6), la web enseña la versión publicada anterior hasta que Apklisto ofrece la nueva.
8. **Sin conexión:** como en §2.10, "Sin conexión." también para las webs del catálogo.

**Lo que comprueba `lint-content`:** las reglas de `phone.web.pages` (§2.10) para cada web del catálogo, con `url` única en el catálogo; `chapter` entero de 0 a 9; `app` es una app de §2 y `copy` el id de una copia declarada en algún guion; `link.to` es otra `url` del catálogo con `chapter` menor o igual, o mayor (entonces se avisa: no se pinta hasta ese capítulo); `version.<id>` tiene entrada en `published`; cada valor de `published` coincide con el `version` que ofrece Apklisto en ese capítulo (`phone.store[].version` o `copies[].version`); las urls del catálogo cuentan, en su capítulo, como urls válidas para `website`, `link`, `await: {browser}`, `await: {browser_bar}`, `browse` y `official.page`; ninguna web oficial usa un dominio de la lista `reserved` de `forbidden-terms.yaml` salvo la de la copia que lo reserva; aviso si una app de `phone.store` no tiene web en el catálogo (salvo las apps del sistema).

**Qué va en el catálogo y qué no:**
- **Sí:** la web de cada app desde su capítulo (TeVeoTodus, Susurro, TuZona, elTope, Apklisto y Balsa desde el Prólogo; Naranjita y la copia Naranjita Max desde el 1; la Ayuda de Naranjita desde el 3; Marañón desde el 5; Mostrón desde el 6).
- **No:** las páginas que dependen de una escena (la web falsa y la página con el sello del capítulo 7, las tiendas del capítulo 8), Happy Pay, los bancos (se nombran en la web de TuZona), Faro, el nodo Timbiriche ni las apps del sistema (Ajustes, Mensajes, Mis notas, la cámara y el mapa).
- **La mint** (`mint.laesquina.kvola`) es una dirección, no una web: no tiene página.

### 2.11 Mensajes, los SMS (`messages`) — capítulo 7 (NUEVO)

> 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §7.1. **Preinstalada desde el Prólogo** (decisión de la persona, 10 de diciembre de 2026), sin uso hasta el capítulo 7; antes, su lista está vacía.

La app de SMS del sistema (`messages`, preinstalada). Funciona como una mensajería de **solo lectura**: lista de conversaciones por número y el chat, sin caja para escribir. Una línea con `notify: messages` y `from: "<número>"` llega como SMS a esa conversación; el banner lleva el icono de Mensajes y el número. **Sin campos nuevos** (la spec proponía una línea `sms`; basta `notify` + `from`). El remitente es un número de 8 cifras que empieza por `00`.

### 2.12 Recibir un archivo por Bluetooth (`bluetooth`) — capítulo 7 (NUEVO)

> 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §7.3.

```yaml
      - id: b1
        bluetooth:
          from: Yosvany                                # Un contacto de phone.contacts
          file: { name: Mostrón.apk, size: 41 MB }     # Texto simple
          refuse:                                      # Opcional: si toca Rechazar
            - { aside: kiko, text: "Pedrito: Bien pensado. Pero hoy lo vamos a mirar juntos." }
        await: { bluetooth: accept }
        hint: Acepta el archivo de Yosvany y ábrelo.
```

- Hoja del sistema que imita la de Android sin copiar su diseño: *"Yosvany quiere enviarte un archivo: Mostrón.apk"* · **Aceptar** / **Rechazar**. Con **Rechazar**, las líneas `refuse` (`aside` o pensamientos) y vuelve a salir la hoja. Con **Aceptar**, una barra breve (interfaz, ≤ 1 s) y *"Archivo recibido: Mostrón.apk"*; se cumple `await: {bluetooth: accept}`. No gasta datos (vale con `network: offline`).
- El archivo queda en el teléfono hasta que un minijuego `apk_check` (§12.15) lo borra. **El juego nunca lo instala.**

### 2.13 El sello de una app (`seal`) — capítulo 7 (NUEVO)

El sello del capítulo 2, aplicado a un archivo: **ocho símbolos de colores** (la huella del archivo, simplificada). En el guion es una cadena de **8 letras de `A` a `P`**; cada letra es un símbolo de una paleta fija del motor de 16 (la de los sellos del capítulo 2, ampliada: forma y color, que se distingan sin color). El motor no calcula nada: dibuja lo que dice el guion. **Los sellos del juego son inventados**: no son la huella de ningún archivo real.

### 2.14 Ajustes: el bloqueo de pantalla (`pin_set`) — capítulo 7 (NUEVO)

> 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §7.6.

- Ajustes gana **Seguridad › Bloqueo de pantalla** (*Ninguno* / *PIN*). Con **PIN**: **seis puntos vacíos** y un teclado del motor **con las teclas en blanco**; cada toque rellena un punto y **no se ve ninguna cifra** (así nadie teclea un PIN real). *"Repítelo"*, otros seis toques, y la línea pasa a *"PIN"*. Sin huella dactilar.
- **`await: {settings: screen_lock}`**: se cumple al terminar el segundo relleno. Mientras espera, el motor resalta Seguridad, Bloqueo de pantalla y PIN.
- **`pin_set`**: variable del motor (no va en `state`), que se hereda. El motor **no guarda ningún PIN**, solo que hay PIN. Con `pin_set`, **al empezar cada capítulo** la pantalla de bloqueo pide el PIN: seis puntos que se rellenan con seis toques. Dentro del capítulo no se vuelve a pedir. Jugado suelto, sin `pin_set`.
- "Ocultar el contenido de las notificaciones" no existe en el juego (solo en el manual).

### 2.15 TuZona en el capítulo 7: el Historial de días anteriores y el comprobante fuera de Mostrón (NUEVO)

> 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §8.

- **`tuzona.movements[]`** admite además:
  - `day: anteayer` (antes, solo `ayer` u `hoy`).
  - `amount` como mapa por mes (`{2026-03: -770, 2026-06: -890, 2026-09: -1100}`), con un valor por cada mes de `salary.moments` sin sufijo; el motor usa el del mes del indicador.
  - **Transferencias tuyas:** `to_card` (16 cifras, `0000 0000 0000 NNNN`, sin Luhn) y `bank`; la fila sale como las de Recientes (`Banco(últimos 4)`). Con `to_card`, `label` es opcional (es la descripción).
  - **Ingresos:** `income: true` con `amount` positivo y sin `label`: "Transferencia recibida", como `tuzona_income` (sin datos de quien paga).
- **`receipt` fuera de Mostrón:** en una línea de mensajería con `from` (en el capítulo 7, `speaker: agent`), sin `trade`. Lleva además **`amount`** (entero, CUP; con `trade` sale de la orden) y, opcional, **`compare: true`**: al abrir la foto, el motor añade el botón **Comparar con mi Historial** (la vista la define el minijuego `hooks`, §12.14). Las demás claves, como en §2.9.4.

### 2.16 Los contactos de los Agentes (`number`, `copy_of`) — capítulo 7 (NUEVO)

`phone.contacts[]` admite:
- **`number`** (opcional): el número del contacto, 8 cifras que empiezan por `00`. Sale debajo del nombre en la cabecera del chat y en la llamada. **Sin `sign` ni `icon`**, el avatar es el genérico del motor (permitido solo con `number`).
- **`copy_of: <nombre>`**: el avatar es **el mismo** que el de ese contacto (su seña o su icono), con el `name` (normalmente un número) debajo. Así la tía falsa lleva la foto de Tía Marta. Sin `sign` ni `icon`.
- **El anzuelo de los Agentes:** cuando un minijuego `hooks` termina (`mark_agent`, §12.14), el avatar de ese contacto lleva **un anzuelo pequeño** (motor) en la lista de chats y en la cabecera, para el resto del juego (se hereda).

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

**Momentos con sufijo** (capítulo 6; lo comprueba `lint-content`, 9 dic 2026): un id de momento puede llevar un sufijo tras el mes (`2026-03-compra`, `2026-03-venta`), en minúsculas y guiones, para cambiar el saldo (`cup`) dentro del mismo mes. Las siete primeras letras (`2026-03`) dicen el mes: lo usan `{cup:<orden>}` y `transfer.order` (§2.3.1). En un capítulo con bloque `mostron`, un momento con sufijo lleva `cup` y sus `usd` y `units` recalculados con la regla de siempre. Sin `melt`: el saldo cambia porque el jugador paga o cobra, no porque se derrita. **Los momentos con sufijo del Prólogo** no llevan `cup` (tu dinero es fijo allí): el lint solo lo exige en capítulos con bloque `mostron`.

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

Solo cuatro:

| Efecto | Dónde | Qué hace |
|---|---|---|
| `glitch` | Línea | Destello naranja: la pantalla se parte un instante. Menos de medio segundo y no más de 3 parpadeos por segundo. Su tamaño crece con `salto`. |
| `melt` | Línea (con `salary`) | Goteo de los números del indicador y de las tarjetas de precio al cambiar de momento. En las tarjetas, el precio viejo se tacha y el nuevo sale destacado con una flecha hacia arriba (§8.2). |
| `grayscale` | Escena (`comic`) | Desatura la viñeta. Su intensidad crece con `salto`. |
| `crack` | Línea, solo en escenas `phone` (capítulo 3) | El teléfono se cae: la pantalla se inclina, se raja, parpadea y se apaga (unos 1,5 s). Sin texto. Con animaciones reducidas, corte directo a negro. Va al final de la escena: después, el teléfono ya no funciona. |

## 6. Acciones del jugador (`await`)

`await:` en una línea espera un toque concreto en lugar del toque genérico. Nada de gestos libres.

| Valor | Espera a que el jugador… |
|---|---|
| `tap` | Toque la pantalla (cuando la línea no tiene texto y hay que esperar igual) |
| `notification` | Toque el banner de la notificación de esa línea. Abre su app. |
| `{ app: <app> }` | Toque el icono de esa app en la pantalla de inicio (si está en otra app, primero toca **Atrás** las veces que haga falta, §2.2). Abre la app. Justo después de instalarla, también vale el botón **Abrir** de Apklisto. |
| `{ install: <app> }` | Busque esa app en Apklisto y toque **Instalar** (solo en `apklisto`). La instalación tiene una animación breve, sin esperas por tiempo; después, el icono aparece en la pantalla de inicio. |
| `{ alias: <alias> }` | Escriba o confirme ese alias en "Añadir por alias" (solo en `susurro`) |
| `pay` | En `tuzona`, vaya a **Transferir**, elija **A un amigo** (y al amigo, solo con `friends`) o **A una tarjeta** (y escriba o pegue la de `transfer.card`) y toque **ACEPTAR** en el formulario (§2.3). Con `transfer.order`, el formulario lo rellena el jugador y solo se cumple con la tarjeta y el importe exactos (§2.3, "Formulario que rellena el jugador"). |
| `retry` | Toque **Reintentar** (solo en `tuzona`) |
| `card` | Toque una tarjeta de precio (`overlays`, §8.2) |
| `{ uninstall: <copia> }` | Desinstale esa copia (`phone.store[].copies[].id`): mantener pulsado su icono en el inicio → **Desinstalar** → confirmar, o **Desinstalar** en su ficha de Apklisto (§2.1). Solo las copias se pueden desinstalar. |
| `{ barter: <id> }` | Termine el trueque en el teléfono: el `goal` del minijuego `barter` con `view: chat` está en su jaba (§12.3.1). *Capítulo 1 rehecho.* |
| `copy_address` | En `naranjita`, toque **Recibir** y después **Copiar** (§2.5). La dirección queda en el portapapeles del juego. |
| `paste` | En una mensajería, en la conversación del último personaje que escribió en esa app (en el capítulo 1, Faro), toque **Pegar**. Lo copiado pasa a la caja de texto, con el principio y el final destacados (§2.5). **No envía.** |
| `send` | Toque **Enviar** con lo pegado en la caja. El motor lo muestra como globo del jugador en esa conversación. La línea no lleva `text`: el texto es la dirección. |
| `{ update: <app> }` | En la ficha de esa app en Apklisto, toque **Actualizar** (§2.1). *Capítulo 2.* |
| `tx_details` | En `naranjita` 1.1, toque un movimiento confirmado y llegue a sus **Detalles** (§2.5). *Capítulo 2.* |
| `view_block` | En los Detalles, toque **Ver el bloque** (§2.5). *Capítulo 2.* |
| `find_tx` | En Ver el bloque, toque su bloque (resaltado) y después **su transacción**, resaltada, en la lista (§2.5). *Capítulo 2.* |
| `create_wallet` | En la Bienvenida de `naranjita` 1.2, toque **Crear una wallet nueva** y después **Ver mis 12 palabras** en el aviso de la copia (§2.5). Va justo antes de una escena con el minijuego `backup` (§12.7). *Capítulo 3.* |
| `wipe_wallet` | En Ajustes de `naranjita` 1.2, complete **Borrar la wallet de este teléfono** con las dos confirmaciones (§2.5). *Capítulo 3.* |
| `restore_wallet` | En **Recuperar una wallet**, recupere **la última semilla respaldada** en el teléfono. Otra semilla, aunque sea válida, da "Esas palabras no son de esta wallet." y no la cumple (§2.5). Mientras espera, **Crear una wallet nueva** no crea nada: muestra `naranjita.thoughts.create_while_restoring` (si existe) y vuelve a la Bienvenida. *Capítulo 3.* |
| `{ open_channel: {suggest: {amount}, fees: {low, normal, high}, expect, other_amount, thoughts} }` | En `naranjita` 1.3, toque **Abrir canal**, **escriba** el importe (al empezar, el motor sugiere `suggest.amount`, todo el saldo de la cadena, y basta tocarlo), elija la comisión de la cadena y toque **Abrir**. `fees`: las tres cifras en sats (enteros positivos, de menor a mayor). Solo la opción `expect` (`low`, `normal` o `high`) abre el canal; con las otras sale su pensamiento de `thoughts` (textos de pantalla, opcionales) y se vuelve a elegir. Con otro importe, **Abrir** no abre nada y sale `other_amount` (opcional, pensamiento del jugador; texto de pantalla). El canal tiene `amount` − la comisión elegida, todo **de tu lado**, y queda **Pendiente** hasta la siguiente línea `block`. *Capítulo 4.* |
| `{ create_invoice: {suggest: {amount, note}, other_amount} }` | En `naranjita` 1.3, toque **Recibir** › **Lightning**, **escriba** el importe y la nota, toque **Crear factura** y después **Copiar**. **Autocompletado:** al empezar a escribir en cada campo, el motor sugiere `suggest.amount` (con espacio de miles: "8 000") y `suggest.note`, y basta tocar la sugerencia. El importe tiene que ser `suggest.amount`: con otro, **Crear factura** no crea nada y sale `other_amount` (opcional, pensamiento del jugador; texto de pantalla). La nota es libre; si queda vacía, se usa `suggest.note`. La factura queda en el portapapeles del juego. *Capítulo 4.* |
| `scan` | En `naranjita` 1.3, toque **Enviar** › **Lightning** › **Escanear** y apunte a la última `invoice` del guion: llega al **Resumen** (importe, nota, comisión). *Capítulo 4.* |
| `pay_invoice` | En el Resumen, toque **Pagar**. Sale "Pagado"; el agua de tu lado del cubo baja en `amount` + `fee` de la factura. *Capítulo 4.* |
| `ln_details` | En `naranjita` 1.3, toque el último pago de Lightning y llegue a su **Detalle** ("Lightning: este pago no está en ningún bloque."). *Capítulo 4.* |
| `try_pay` | En `naranjita` 1.3 **sin datos** (`network: offline`, §2.7), toque **Enviar** › **Lightning**: sale "Sin conexión. Lightning necesita internet para pagar y para cobrar." (motor). Se cumple al cerrarlo. *Capítulo 5.* |
| `{ add_mint: <id> }` | Toque el **enlace de la mint** en un mensaje con `mint_link: <id>` (§7.2), o escanee su QR desde **Añadir una mint**, y toque **Añadir** en la ficha de la mint (§2.8). *Capítulo 5.* |
| `{ mint_tokens: {mint, suggest: {amount}, note, fee, tokens, other_amount} }` | En `maranon`, toque **Recibir** › **Lightning**, **escriba** el importe (el motor sugiere `suggest.amount`) y toque **Crear factura** y **Copiar**: la factura de la mint queda en el portapapeles del juego. Con otro importe no se crea nada y sale `other_amount` (pensamiento, opcional). `note`: la nota de la factura (la ve el Resumen de Naranjita). `fee`: la comisión de ruta que mostrará Naranjita al pagarla. `tokens`: las fichas que llegan, que suman `amount`. **Las fichas llegan al pagar la factura** (`pay_invoice` en Naranjita): al volver a Marañón, "Fichas recibidas: N sats" y, debajo, en gris, "Tus fichas: 2 048 · 256 · 128 · 64 · 4" (las de `tokens`). *Capítulo 5.* |
| `paste_invoice` | En `naranjita` 1.3, toque **Enviar** › **Lightning** › **Pegar factura** con una factura en el portapapeles (la de `mint_tokens`): llega al **Resumen** (importe, nota, comisión), como `scan`. *Capítulo 5.* |
| `{ melt_quote: {amount, fee} }` | En `maranon`, toque **Enviar** › **Lightning** y, en "¿Cuánto quieres pasar a tu wallet?" (un campo opcional encima de **Pegar factura** y **Escanear**, que se ven siempre), escriba `amount` (en fichas): sale "Para pasar 500 en fichas, la comisión será de unos 2: pide 498." (motor, con `amount`, `fee` y `amount − fee`; es una estimación: en Cashu la cotización se pide sobre una factura ya creada, NUT-05, y el manual cuenta el orden real). *Capítulo 5.* |
| `{ melt: {amount, fee, tokens} }` | En `maranon`, toque **Enviar** › **Lightning** › **Pegar factura** (la del último `create_invoice` de Naranjita) → Resumen ("498 sats · Comisión: 2 · Salen 500 en fichas") → **Pagar** → "Pagando por Lightning…" → "Pagado". `amount`: lo que llega (el de la factura); `fee`: la comisión, que sale de las fichas; `tokens`: las fichas que salen, que suman `amount + fee`. **No suma en Naranjita por sí sola:** lo hace la línea `receive_ln` siguiente, con su banner (como en el capítulo 4). *Capítulo 5.* |
| `{ open_order: <orden> }` | En `mostron`, toque en el **Libro** la tarjeta de esa orden (de `mostron.orders`, con `takeable: true`) y llegue a su detalle (**Tomar orden**, sin tocar el botón). Las tarjetas con `takeable: false` muestran sus líneas `refuse` y vuelven al libro (§2.9). Así el guion puede comentar el detalle antes de tomarla. *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `{ choose_node: <nodo> }` | En "Elige tu nodo" de `mostron` (la primera vez que se abre, tras **Empezar**), toque ese nodo (un `id` de `mostron.node_picker.nodes`, el que tiene `name` igual a `mostron.node`) y **Usar este nodo**. Con otro nodo salen sus líneas `refuse` y vuelve a la lista (§2.9.1). Va justo después del `await: {app: mostron}` que abre la app por primera vez (puede haber líneas `aside` o pensamientos entre medias, que salen con la lista en pantalla). *Capítulo 6, 10 dic 2026.* |
| `{ take_order: <orden> }` | Con el detalle de esa orden abierto, toque **Tomar orden**. Sin `open_order` antes, vale también desde el Libro (tarjeta y botón). *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `submit_invoice` | En **Recibir tus sats** de `mostron`, toque **Pegar** (la factura del último `create_invoice`) y **Enviar factura**. *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `fiat_sent` | En la operación de compra, toque **Fiat enviado** (nombre del botón decidido por la persona, como en Mostro, 9 de diciembre de 2026; antes "Ya envié el pago"). Si toca **Fiat enviado** antes de que el guion haya hecho el pago en TuZona, no se cumple y sale un aviso breve del motor: *"Primero envía los pesos desde tu banco."* *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `rate` | **La app lo pide:** al llegar a esta línea, Mostrón abre **Calificar** sola: *"Operación completada"* · *"Califica a {alias}"* · *"Tu calificación se suma a su reputación: así otras personas saben con quién tratan."* · estrellas de 1 a 5 · **Enviar calificación** (apagado hasta elegir estrellas). Mientras el guion espera `rate`, no hay **Cerrar**; si el jugador sale, la operación queda en **Requieren tu acción** con TE TOCA · *Calificar*. Se cumple al elegir de 1 a 5 y tocar **Enviar calificación**; cualquier número vale. Con pista y botón "?" (§6.1). *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `{ create_order: <orden> }` | En `mostron`, toque **+** (**Nueva orden**), elija **Vender BTC**, escriba en **Cuánto recibes** el `cup` del mes (modo **Mercado**, prima 0 %, como abre la pantalla; en el capítulo 6, *2 500*) y toque **Publicar orden**. El método (**TuZona**) ya viene marcado. Los sats los pone Mostrón y salen en el resumen (*"Vendes N sats por 2 500 CUP"*). También vale el modo **Fijo** con los sats exactos. Con `prefill`, el formulario sale ya relleno. *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `lock` | En **Bloquear tus sats**, toque **Copiar factura**, abra **Naranjita** › Enviar › Lightning › **Pegar factura** y toque **Pagar**. El pago queda como `naranjita.hold.pending`. *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `release` | En la operación de venta, toque **Confirmar y liberar sats** y **Sí, liberar** en la hoja. "Liberando…" → "Operación completada."; el pago retenido pasa a `hold.paid`. Si toca **Confirmar y liberar sats** antes de que el guion lo espere (sin haber mirado su Historial), no libera y sale un aviso breve del motor: *"Antes de liberar, comprueba en tu banco que te llegaron los pesos."* *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `release_attempt` | Lo mismo que `release`, pero **no libera**: al tocar **Sí, liberar** (o **Volver**) se cierra la hoja y se cumple. Para el intento que el guion frena con un pensamiento. *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `tuzona_movements` | En `tuzona`, toque **Transferir** y después **Historial** (§2.3.1). *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `{ create_ln_address: {thoughts: {name, nickname}} }` | En `naranjita` 1.4, toque **Recibir** › **Lightning** › **Crear mi dirección**, elija **su nombre** o **el apodo** y toque **Crear** (§2.5, "Naranjita 1.4"). Las dos opciones valen. Tras crearla, sale el pensamiento de la opción elegida (`thoughts.name` o `thoughts.nickname`, textos de pantalla, opcionales) y la tarjeta **Tu dirección Lightning**. Desde aquí existe `{ln_address}`. Si ya tiene dirección, pasa sola. *Capítulo 6, E6b.* |
| `copy_ln_address` | En la tarjeta **Tu dirección Lightning**, toque **Copiar** (la dirección queda en el portapapeles del juego) **o Compartir** (hoja del motor: elige mensajería y chat; deja la dirección en su caja sin enviar, §2.5). Después, `paste` la pega como texto, entera. *Capítulo 6, E6b.* |
| `{ have_tokens: {mint, amount} }` | **No es un gesto:** la historia espera a que haya al menos `amount` sats en fichas de `mint` en Marañón. En una partida normal ya están y la línea pasa sola. En juego libre los sats se pasan sin límite entre Naranjita y Marañón (decidido el 10 dic 2026): si el jugador pasó las fichas a Naranjita, la historia espera aquí y la pista dice "En Marañón no te alcanza. Pasa sats de Naranjita." hasta que vuelvan. También pasa sola si no hay forma de cumplirla (sin datos, mint caída, o ni con todo lo de Naranjita llegaría): la historia nunca se queda parada. Para antes de un `network: offline` cuando lo que viene después (un minijuego) cuenta con esas fichas. Lint: `mint` de `maranon.mints` añadida antes; `amount` entero positivo, no mayor que las fichas de una partida normal; necesita `online`; sin `text`. *Capítulo 5.* |
| `{ have_room: <sats \| {lock: <orden>}> }` | **No es un gesto:** la historia espera a que quepan esos sats en Naranjita ("Puedes recibir"), antes de un cobro que llega sin que el jugador haga nada (`receive_ln_address`). En una partida normal caben y la línea pasa sola. Si en juego libre el jugador llenó Naranjita con sats de Marañón, espera con la pista "Naranjita no tiene hueco para cobrar tanto. Pasa unos sats a Marañón y se abre sitio."; pasa sola si no hay forma de cumplirla. Con `{lock: <orden>}`, lo bloqueado en esa orden de `my_orders`, como el placeholder. Lint: necesita `online` y un canal; cabe en una partida normal; sin `text`. *Capítulo 6, E6b.* |

```yaml
      - id: l10
        await: { app: susurro }
```

**Naranjita 1.3** (capítulo 4): `open_channel`, `create_invoice`, `scan`, `pay_invoice` y `ln_details` no llevan `text`. `scan` va después de una línea con `invoice`; `pay_invoice`, después de un `scan`; `ln_details`, después de un `pay_invoice`. Mientras esperan, el motor resalta lo que hay que tocar.

**Marañón y sin datos** (capítulo 5): `try_pay`, `paste_invoice` y las de Marañón no llevan `text`; mientras esperan, el motor resalta lo que hay que tocar. **`pay_invoice` vale también después de `paste_invoice`** (paga la factura pegada: el agua de tu lado del cubo baja `amount` + `fee` de su `mint_tokens`). Orden en el capítulo: `mint_tokens` → `paste_invoice` → `pay_invoice`; `melt_quote` → `create_invoice` (con `suggest.amount` = `amount − fee`) → `melt` → línea `receive_ln`. Las que necesitan la mint (`add_mint`, `mint_tokens`, `melt_quote`, `melt`) y las de Lightning (`paste_invoice`, `pay_invoice`, `create_invoice`, `receive_ln`) necesitan `online`; `try_pay`, `offline`.

**`paste` y `send` de la dirección Lightning** (capítulo 6, E6b): `paste` vale también después de un `copy_ln_address` y pega la dirección entera (`{ln_address}`); `send` la envía como globo del jugador. Con **Compartir**, la dirección ya está en la caja: `await: {app: …}` y `paste` pasan solos. El motor no destaca principio ni final: la dirección es corta y se lee entera.

**`paste` de una factura y en una conversación de `from`** (capítulo 4): `paste` vale también después de un `create_invoice` (pega la factura). **Nota para el motor:** en una factura el principio no sirve para comprobar (todas las de 8 000 en regtest empiezan por `lnbcrt80u1p`): el motor destaca **el final** (los dos últimos grupos de 4, en Naranjita y en la caja tras `paste`), y el guion pide comprobar el final. Y la conversación donde se pega es la del **último mensaje de esa app**, sea de un personaje del canon o de una conversación de `from` (en el capítulo 4, *Tía Carmen*).

**`install` y `uninstall` ya cumplidos pasan solos:** si al llegar a una línea `await: {install: X}` la app X ya está instalada, o a `await: {uninstall: X}` la copia X ya no está, la línea se cumple sin esperar (regla de motor, 8 de diciembre de 2026). Lo mismo con `await: {update: X}` si X ya está en la versión de `store` (9 de diciembre de 2026).

**Naranjita 1.1** (capítulo 2): `tx_details`, `view_block` y `find_tx` van en ese orden y en líneas separadas, para que entre una y otra el guion ponga pensamientos. Mientras una espera, el motor resalta con el aro naranja lo que hay que tocar (el movimiento, **Ver el bloque**, el bloque y la transacción del jugador). Ninguna lleva `text`.

**Naranjita 1.2** (capítulo 3): `create_wallet`, `wipe_wallet` y `restore_wallet` no llevan `text`. Mientras esperan, el motor resalta lo que hay que tocar (Crear, Ajustes y Borrar, Recuperar).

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

**Capítulo 7 (NUEVO, 10 de diciembre de 2026; pendiente en `lint-content` y en el motor).** Acciones nuevas, todas sin `text` y con pista:

| Valor | Espera a que el jugador… |
|---|---|
| `{ block: <chat> }` | En una mensajería, en el chat `<chat>` (el `from` o el `name` del contacto), toque los tres puntos → **Bloquear** → confirme (*"¿Bloquear a Daylin? No podrá escribirte ni llamarte."* · Cancelar / Bloquear). El chat queda con *"Bloqueaste a este contacto."* y no llegan más mensajes de él (§7.4). |
| `{ call: <contacto> }` | En TeVeoTodus, abra ese contacto (de `phone.contacts`) y toque **Llamar**. Se abre la pantalla de llamada (§7.4). |
| `hang_up` | En la pantalla de llamada, toque **Colgar**. Solo después de un `{call: …}`. |
| `{ bluetooth: accept }` | En la hoja de Bluetooth de la misma línea, toque **Aceptar** (§2.12). |
| `{ settings: screen_lock }` | En Ajustes, ponga el bloqueo de pantalla con PIN (§2.14). |
| `{ app: mostron, screen: disputes }` | Abra Mostrón y llegue a **Chat › Disputas** (§2.9.7). Única forma de `app` con dos claves. |
| `{ browser: <url> }` · `{ browser_bar: <url> }` | Balsa abierta en esa página · toque la barra y vea la dirección entera (§2.10). |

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

- **Texto:** simple, corto, una acción. Tono de pista de juego, amable; no es la voz de Faro ni de ningún personaje, salvo con `hint_sign` (abajo). Si alguna vez necesita género, lleva bloque `m`/`f`/`n` como cualquier texto.
- **`hint_sign: <seña>`** (arriba del guion, opcional; capítulo 6, decisión de la persona del 9 de diciembre de 2026): las pistas del capítulo, **también las de los minijuegos**, las da un personaje, la **maestra del capítulo** (en el capítulo 6, Mayra, guía local). El globo y el botón "?" llevan su seña (`kit/sign-<seña>.webp`), como los `aside` (§7.3), sin raya ni nombre: el texto sigue siendo una pista corta, en tuteo. `lint-content` comprueba que la seña existe, como en `aside`.
- **Pistas sin seña (`hint_sign: none`)** (revisión del 9 de diciembre de 2026): una pista que no debe dar el personaje sale **neutra**, como en los demás capítulos (sin seña, globo de juego). Se pide así:
  - **En una línea:** `hint_sign: none` junto a su `hint` (lo admite `lint-content`).
  - **En un minijuego:** `hint_sign: none` en su bloque de `minigames`, para todas sus pistas.
  - **Siempre neutras, sin escribir nada:** las pistas de `type: dispute` (§12.13). Quien resuelve una disputa no le sopla a una parte. (En el capítulo 6 el árbitro es un desconocido del nodo, sin nombre: Mayra es una usuaria más; decisión de la persona, 9 de diciembre de 2026.)
  - **Regla de contenido:** una pista con la seña de un personaje **nunca empuja una acción arriesgada** (liberar sin haber comprobado, pagar antes del bloqueo, dar datos). Esas pistas llevan `hint_sign: none` (en el capítulo 6, `s4-tarde/x1`, el intento de liberar a Sijú).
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

### 7.1 Mensajes con foto (`photo`) — capítulo 1, rehecho

> 9 de diciembre de 2026. Lo comprueba `lint-content`.

Un mensaje de chat puede llevar **una foto de un objeto** encima del texto, como una publicación de compraventa.

```yaml
      - id: g1
        speaker: system
        from: Compra y venta del barrio
        sender: Rolando
        photo: huevos            # app/assets/images/kit/huevos.webp
        text: Cartón de huevos. Lo cambio por algo pa' los apagones.
```

- `photo: <objeto>`: id de un objeto del kit (minúsculas y guiones); el archivo es `app/assets/images/kit/<objeto>.webp`, un objeto visto desde arriba con fondo transparente. **No lleva texto ni cifras.**
- **La foto la compone el motor:** pone el objeto sobre una superficie de casa (un mantel de hule, un trozo de mesa o una losa del piso, elegida por el motor según el `sender` o el `from`, siempre la misma para cada vecino) con un leve viñeteado, para que parezca hecha con un móvil. Nunca hay caras.
- `surface` (opcional): `hule`, `mesa` o `losa`, para forzar la superficie.
- Va en líneas con `speaker` y `text` (el texto es el pie de la foto) y con `from`, o en el chat de un personaje del canon. No en pensamientos.
- Con `notify`, el banner muestra una miniatura de la foto.
- **Tocar un mensaje de grupo** cuyo `sender` es un vecino con chat privado en el capítulo (por ejemplo, un vecino del trueque, §12.3.1) abre ese chat privado, como "Escribir por privado" en una mensajería real.

### 7.2 El enlace de una mint y la foto de un vale (`mint_link`, `voucher`) — capítulo 5

> 9 de diciembre de 2026. Lo comprueba `lint-content`.

```yaml
      - id: g1
        speaker: system
        notify: teveotodus
        from: Grupo del barrio
        sender: Yunior
        text: "Al que quiera fichas: Marañón, en Apklisto. Mint La Esquina, la de Pedrito."
        mint_link: la-esquina        # Debajo del texto, el enlace de la mint (su `url`)

      - id: g5
        speaker: system
        from: Grupo del barrio
        sender: Mercy
        photo: vale                  # El papel del kit…
        voucher: vale-yunior         # …con el QR y la cifra de este vale, dibujados por el motor
        text: "¿Y esto cómo se canjea?"
```

- **`mint_link: <id>`:** id de `maranon.mints`. El mensaje muestra debajo, como enlace, la `url` de la mint. Al tocarlo, si Marañón está instalada, se abre la **ficha de la mint** (§2.8) para añadirla (`await: {add_mint: <id>}`); si no, un aviso breve del motor: "Instala Marañón para abrir este enlace." Solo en líneas de mensajería con `speaker` y `text`.
- **`voucher: <id>`** en una línea con `photo`: id de `maranon.vouchers`. El motor dibuja sobre la foto **el QR entero** y la cifra a mano de ese vale (el QR falso de §2.8). Así se ve el peligro: el QR de un vale es el vale. Solo con `photo`.

### 7.3 Quien está al lado (`aside`) — capítulo 6

> 9 de diciembre de 2026. Lo comprueba `lint-content` (9 dic 2026).

Cuando un vecino está **al lado** del jugador mientras usa el teléfono (Mayra en E3 del capítulo 6, como Tomás en el capítulo 4), su comentario sale como un **globo pequeño con su seña**, abajo, **justo encima de la barra de acciones de la app** (en Mostrón, la del botón principal; decidido el 9 de diciembre de 2026), sin taparla y sin abrir ningún chat:

```yaml
      - id: b3
        aside: mayra                 # La seña (kit/sign-mayra.webp)
        speaker: system
        text: "Mayra: Esa. Ochenta y siete calificaciones, y desde hace meses."
```

- `aside: <seña>`: minúsculas y guiones; aviso si no existe `kit/sign-<seña>.webp`. Solo en líneas de `speaker: system` con `text`, en escenas `phone`, sin `from`, `notify` ni `thought`. El texto empieza por el nombre, como en las viñetas, sin raya ("Mayra: Esa…"; ver "Diálogos y raya", §1).
- Se cierra al tocar, como cualquier línea. No se guarda en ningún chat.

### 7.4 TeVeoTodus en el capítulo 7: reenviados, enlaces, llamadas, grupos y capturas (NUEVO)

> 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §7.7. Pendiente en `lint-content` y en el motor. Valen en cualquier mensajería salvo donde se dice.

```yaml
      - id: f1
        speaker: agent
        from: Rolando                                   # El chat donde se ve (lo reenvía Rolando)
        forwarded: { from: Soporte Mostrón, avatar: mostron }
        text: Buenas tardes, Rolando. Somos el soporte de Mostrón. Vimos su disputa.

      - id: g5
        speaker: agent
        notify: teveotodus
        from: Grupo del barrio
        sender: Regalos Naranjita
        link: naranjita.regalos-app.kvola               # Una url de phone.web.pages
        text: "… Verifica tu wallet aquí: naranjita.regalos-app.kvola. Solo hoy."

      - id: g4
        joined: { group: Grupo del barrio, number: "00063310", via: invite_link }

      - id: k1
        call: { with: Tía Marta }                       # Subtítulo de la llamada en curso
        speaker: system
        text: "¿Yo? No, mi amor, el mismo de siempre."
```

- **`forwarded: {from, avatar}`**: el mensaje lleva la marca *"Reenviado"* y, encima, el nombre (`from`, texto simple) y el avatar (`avatar`, un icono de `app/assets/icons/` o el `name` de un contacto) de quien lo escribió primero. El globo es de quien lo reenvía (el `from` de la línea). Con `speaker: agent`, la línea sigue siendo del Agente para el lint.
- **`link: <url>`**: debajo del texto, el enlace, subrayado. Al tocarlo se abre esa página en Balsa (§2.10). La `url` está en `phone.web.pages` y aparece también en el `text`. Si un minijuego `hooks` está en curso, el enlace solo se abre con su opción `browse`.
- **`joined: {group, number, via: invite_link}`**: línea gris del motor en ese grupo, *"00063310 se unió con el enlace de invitación."* Sin banner y sin `text` (cuenta como acción de la línea).
- **La llamada:** `await: {call: <contacto>}` abre la pantalla de llamada del motor (avatar, nombre, el número si lo hay, el tiempo que corre y **Colgar**). Las líneas siguientes con **`call: {with: <contacto>}`** son los **subtítulos**: con `speaker: player`, lo que dice el jugador; con `speaker: system`, lo que dice el contacto (sin nombre delante: ya se ve en la pantalla). Avanzan con toques. Sin audio. Termina con `await: hang_up`. No se guarda en el chat (como mucho, una fila "Llamada de voz · 0:42" del motor).
- **`screenshot: {app: naranjita, sats: <entero>}`**: el mensaje lleva una captura de pantalla que dibuja el motor (la pantalla de inicio de esa app con ese saldo a la vista). Como `photo`, con `text` como pie. En el capítulo 7, solo `naranjita`.
- **Bloquear** (`await: {block: …}`, §6): menú de tres puntos del chat → **Bloquear** → confirmación. Después, *"Bloqueaste a este contacto."* y ninguna línea del guion puede llegar a ese chat.

## 8. Viñetas (`kind: comic`)

### 8.0 Imágenes de otro capítulo

`image: IMG-005` es una imagen del propio capítulo: `app/assets/images/<carpeta-del-capítulo>/IMG-005.webp`. Para **reutilizar** una imagen de otro capítulo sin duplicar el archivo en el APK, se pone delante la carpeta de ese capítulo:

```yaml
  - id: s4-imprenta
    kind: comic
    image: 00-prologue/IMG-010     # app/assets/images/00-prologue/IMG-010.webp
```

- Formato: `IMG-NNN` o `<carpeta>/IMG-NNN`, donde `<carpeta>` es una carpeta de `content/chapters/` (por ejemplo, `00-prologue`).
- **Variantes por género.** Si en una viñeta salen las manos del protagonista, la imagen puede tener una versión por género, sin cambiar nada en el guion: junto a `IMG-NNN.webp` (o en su lugar) se dejan `IMG-NNN-m.webp`, `IMG-NNN-f.webp` e `IMG-NNN-n.webp` en la misma carpeta de `app/assets/images/<capítulo>/`. El motor muestra la del género del jugador; si falta, `IMG-NNN-n.webp`; si no hay ninguna variante, `IMG-NNN.webp`. Vale igual para `<carpeta>/IMG-NNN`, para las viñetas con `invoice` o `voucher` y para los fondos de los minijuegos. Las tres variantes comparten encuadre: `screen` y `screen_corners` se miden una vez y sirven para las tres. Es la misma convención que las piezas del kit `hands-jugador-<m|f|n>-…` (9 de diciembre de 2026).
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

### 8.4 Un vale sobre la viñeta (`voucher`) — capítulo 5

> 9 de diciembre de 2026. Lo comprueba `lint-content`.

```yaml
      - id: y3
        voucher: { id: vale-yunior, screen: [0.40, 0.55, 0.22, 0.10] }
        speaker: system
        text: "Un papelito doblado. Con un cuadrito de puntos negros: un QR."
```

- En una línea de escena `comic`, `voucher` dibuja el vale (el papel del kit, `vale`, con su QR falso y su cifra) **sobre la imagen**, donde diga **uno de estos dos** (no ambos; con los dos, error), igual que en `invoice` (§2.5):
  - `screen`: fracciones de la imagen `[x, y, ancho, alto]`, dentro de la imagen.
  - `screen_corners`: las 4 esquinas del papel en el dibujo, en perspectiva: `[x0, y0, x1, y1, x2, y2, x3, y3]`, 8 fracciones de 0 a 1 en el orden arriba a la izquierda, arriba a la derecha, abajo a la derecha, abajo a la izquierda; cuadrilátero convexo.
  - Sin ninguno de los dos, el vale sale en una **tarjeta al 80 % del ancho** de la viñeta, centrada, **un poco girada y con sombra**, como un papel puesto encima. Entra doblado (`vale-doblado`) y se abre con una animación breve (con animaciones reducidas, ya abierto). Se queda en la viñeta hasta que cambia la escena.
- `id`: de `maranon.vouchers`. Va en líneas con `speaker` y `text`.

### 8.5 Cuadrito con una cita (`hotspots`)

> 10 de diciembre de 2026 (decidido por la persona; `specs/easter-eggs.md` §1). Sustituye a la línea `quote` del mismo día, que esperaba un toque en mitad de la escena: ahora la cita es un guiño que el jugador encuentra si se fija.

Una escena `comic` puede llevar **objetos tocables**: un cuadrito en una pared, la tarja de un busto. Están en la viñeta, quietos y sin resaltar. Si el jugador los toca, se abre una **placa con una cita** del canon `content/canon/quotes.yaml`: la frase y, debajo, la firma. Si no los toca, no pasa nada: la historia no los anuncia, no los espera y no cambia.

```yaml
  - id: s3-dados
    kind: comic
    image: IMG-003
    hotspots:
      - quote: marti-hacer                 # Un id de quotes.yaml (certainty: alta)
        rect: [0.19, 0.10, 0.08, 0.07]     # Fracciones de la imagen [x, y, ancho, alto]
        kit: cuadrito-pared                # Opcional: pieza del kit que se pinta en rect
        label: Un cuadrito en la pared     # Opcional: para el lector de pantalla
    lines:
      - id: l1
        …
```

- **Campos de cada objeto:**
  - `quote` (obligatorio): un `id` de `quotes.yaml` con `certainty: alta`. La frase sale del canon; nunca se escribe en el guion.
  - `rect` (obligatorio): fracciones de la **imagen** `[x, y, ancho, alto]`, como `props` (§8.6). Es donde está el objeto y la zona que se puede tocar. El motor puede ajustarlo a la imagen final.
  - `kit` (opcional): una pieza pequeña de `app/assets/images/kit/` (por ejemplo, `cuadrito-pared`: un marco viejo con el interior sin letras), pintada en `rect` como una pieza de `props`. Sin `kit`, el objeto ya está dibujado en la imagen (el busto del capítulo 9) y `rect` solo marca dónde se toca.
  - `label` (opcional): texto simple y corto para el lector de pantalla. Sin `label`, el motor dice "Un cuadrito en la pared".
  - `thought` (opcional): un pensamiento corto del jugador que sale **al cerrar la placa**, solo la primera vez en esa visita a la escena. Admite variantes de género (§3). Es la única forma de que el texto dependa de si el jugador leyó la cita.
- **Cuándo se puede tocar:** desde que aparece la imagen hasta que cambia la escena, en cualquier línea (también con un recuadro de texto en pantalla o mientras se espera una decisión). Se puede abrir las veces que quiera.
- **Cómo se ve (notas para el motor):**
  - **Sin resaltar:** sin brillo, sin pulso, sin pista, sin indicador ni sonido. Es un objeto más del dibujo, con la luz de la viñeta, y se oscurece con ella (§8.1). La zona tocable puede ser algo mayor que `rect` (al menos 48 dp) para que se acierte con el dedo; el dibujo no crece.
  - **La placa:** al tocar, sobre la viñeta oscurecida, una **placa sobria**, de piedra clara o bronce apagado (**nunca naranja**), centrada. La frase, en letra de imprenta, con sus comillas rectas y su puntuación tal cual. Debajo, a la derecha y más pequeña, la **firma**: `<author>, "<work>", <year>` (por ejemplo, *José Martí, "Propósitos", 1881*). Si la frase es larga (`marti-moneda`), la placa crece hacia abajo y, si no cabe en un teléfono de 5", se desplaza con el dedo; la letra no baja de la de los recuadros de texto. Sin animación de entrada (o un fundido corto; con animaciones reducidas, ninguno).
  - **Cerrar:** un toque cierra la placa y deja la escena **en la misma línea**: ese toque no avanza la historia. Un toque dentro de la zona del objeto tampoco avanza nunca: abre la placa.
  - **Lector de pantalla:** el objeto es un botón con su `label`, al final del orden de lectura de la viñeta (después del texto de la línea). La placa se lee con la frase y la firma, en ese orden.
- **Texto:** la frase **no lleva variantes de género** ni pasa por el glosario (es una cita: *"todo hombre"* se queda así). Los términos prohibidos se comprueban solo como aviso.
- **Estado (10 de diciembre de 2026):** el motor apunta qué citas ha abierto el jugador (`quotes_read`, la lista de ids de `quotes.yaml`), para un logro futuro. Se guarda al abrir la placa, pasa de un capítulo al siguiente y no se pierde al reiniciar un capítulo. No da puntos, no cuenta como fallo ni como acierto y no cambia la historia. **Saltar la escena** no cambia nada (la cita no cuenta como leída).
- En la variante de la imagen por género (§8.0), `rect` vale igual para las tres. Los objetos se pintan **encima** de `props`.
- **Dónde:** en escenas `comic` y en la vista `envelope` de `type: vouchers` (§12.11.1).

**Obsoleto (10 de diciembre de 2026): la línea `quote`.** Una línea con `quote: <id>` y `speaker: system` dibujaba la placa en mitad de la escena y esperaba un toque. Ya no se usa: ningún guion la lleva. Se documenta para que el motor y el lint la retiren (propuesta: error con "usa `hotspots`").

### 8.6 Piezas del kit sobre una viñeta (`props`)

> 10 de diciembre de 2026 (decidido por la persona).

Una escena `comic` puede llevar **piezas del kit pintadas encima de la imagen**, fijas, en un sitio de la imagen. Así una imagen se reutiliza en otro capítulo con o sin la pieza (la pieza va en la escena, no en la imagen), y la pieza puede llevar letras que pone el motor.

```yaml
  - id: s1-cocina
    kind: comic
    image: IMG-001
    props:
      - kit: calendario-pared              # app/assets/images/kit/calendario-pared.webp
        rect: [0.70, 0.12, 0.16, 0.20]     # Fracciones de la imagen [x, y, ancho, alto]
        calendar: { month: Marzo, first_column: 7, days: 31 }   # Opcional: solo para un calendario
```

- `kit`: id de una pieza de `app/assets/images/kit/`. `rect`: fracciones de la **imagen** (no de la pantalla), como `screen` en §8.4; la pieza se escala para caber en `rect` sin deformarse.
- `calendar` (opcional, para una hoja de calendario con la cuadrícula vacía): el motor escribe **arriba el nombre del mes** (`month`, texto simple, tal cual) y **los números del 1 a `days`** en una cuadrícula de 7 columnas, con el 1 en la columna `first_column` (1 = la primera columna de la hoja) y siguiendo por filas. Letra de imprenta pequeña, tinta gris oscura, sin año. Lo que traiga dibujado la pieza es parte del dibujo: el motor no lo mueve.
- La pieza está **desde que aparece la imagen**, antes del primer toque, y se oscurece con ella (§8.1). No es tocable (para un objeto tocable, `hotspots`, §8.5). Sin animación.
- Las piezas se pintan en el orden de la lista. En la variante de la imagen por género (§8.0), el `rect` vale igual para las tres.
- Si falta el archivo del kit, el motor no pinta nada (y el lint avisa).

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
  - id: s8-prueba
    kind: quiz
    quiz: final            # Id del conjunto en questions.yaml del capítulo
    next: s9-gracias       # Al terminar
    on_skip: s9-luego      # Con "Ahora no"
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

Arriba del guion, un mapa `id → minijuego`. Cada minijuego tiene `type` (`barter` | `auction` | `ledger` | `dice` | `backup` | `channel` | `route` | `blackout` | `vouchers` | `escrow` | `dispute` | `hooks` | `apk_check`; `hooks` y `apk_check`, del capítulo 7 (NUEVOS); `blackout` y `vouchers` (con la vista `envelope`, §12.11.1), del capítulo 5; `escrow` y `dispute`, del capítulo 6; `channel` y `route`, del capítulo 4; `press` se retiró el 8 de diciembre de 2026) y los campos de su tipo. Todos los textos son texto de pantalla (simple o con `m`/`f`/`n`, porque dependen del género del jugador).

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
        ask: "Con estos apagones, lo que quiero es una lámpara."      # Al tocar Preguntar
        refuse: "Eso no. ¿No tendrás una lámpara?"                    # Si le ofreces otra cosa
        accept: "¡Una lámpara! Toma, el cartón entero."               # Al aceptar
        too_few: "…"               # Opcional (objeto divisible): ofreces menos de `qty`
        too_many: "…"              # Opcional (objeto divisible): ofreces más; toma `qty` y el resto se queda en la jaba
        offer:                      # Opcional: trato que hay que confirmar antes de cerrarlo
          text: "…"                # Lo que dice el vecino
          thought: "…"              # Pensamiento del jugador antes de decidir
          accept: Aceptar el trato  # Botón
          decline: Mejor no         # Botón
          declined: "…"            # Opcional: lo que dice si no aceptas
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

#### 12.3.1 El trueque en el teléfono (`view: chat`) — capítulo 1, rehecho

> 9 de diciembre de 2026. Sustituye en el capítulo 1 a la cuadrícula de tarjetas (que sigue siendo la vista por defecto, `view: cards`).

En Cuba el trueque se hace por el grupo de compraventa del barrio y por privado. Con `view: chat`, el trueque **no es una escena `minigame`**: vive en la mensajería, dentro de una escena `phone`. Los vecinos anuncian en el grupo (líneas normales con `photo`, §7.1); el jugador lee, abre el privado de cada uno, pregunta y ofrece. Cada cambio se cierra con una **mini viñeta de entrega** en el portal. Las reglas del cambio (doble coincidencia, `divisible`, `offer`, `dead_end`, una vez por vecino, `goal`) son las mismas de §12.3.

```yaml
minigames:
  barter:
    type: barter
    view: chat                      # El trueque vive en `app` (una mensajería), no en una escena minigame
    app: teveotodus
    group: Compra y venta del barrio   # El grupo donde se anuncian (ya existe o lo crean las líneas)
    labels:
      counter: Cambios              # "Cambios: 2", junto a la tira de la jaba
      bag: Tu jaba                  # Tira fija encima del campo de escribir, con iconos y cantidades
      ask: Preguntar                # Respuesta rápida en el privado
      ask_message: ¿Qué buscas a cambio?   # Lo que envía el jugador al tocar Preguntar
      offer: Ofrecer…               # Botón de adjuntar
      offer_title: ¿Qué le ofreces? # Título de la hoja de adjuntos ("Tu jaba")
      how_many: ¿Cuántos?           # Selector −/+ de un objeto divisible
      send: Enviar                  # Confirmar la oferta
      close: Cerrar
    items:                          # Cada id es también un objeto del kit: app/assets/images/kit/<id>.webp
      - { id: lampara, label: lámpara recargable, divisible: false }
      - { id: huevos, label: huevos, divisible: true }
    start: { lampara: 1 }
    goal: pollo
    handover:                       # La mini viñeta de entrega
      image: IMG-007                # Fondo: el umbral del portal visto desde arriba (§8.0)
    neighbors:
      - id: rolando
        name: Rolando               # Su chat privado y su seña (phone.contacts, §2.1.1)
        has: { item: huevos, qty: 10 }
        wants: { item: lampara, qty: 1 }
        ask: Con estos apagones, lo que quiero es una lámpara.   # Respuesta a ask_message
        refuse: Eso no. ¿No tendrás una lámpara?
        accept: ¡Una lámpara! Baja, que estoy en el portal.      # Antes de la entrega
        done: Ya te di los huevos.  # Opcional: si le vuelves a escribir después del cambio
    dead_end: { text: "…", button: Empezar el trueque otra vez }
    hints:                          # Según lo que hay en la jaba: cuenta la primera entrada cuyo `item` está en ella
      - item: cafe
        text: [Ya tienes café. Abre el chat de Yunior.]
      - item: lampara
        text:                       # Por niveles, dentro de la entrada
          - Toca el nombre de un vecino en el grupo y pregúntale qué busca.
          - Rolando quiere tu lámpara.
```

```yaml
  # La escena: una escena phone normal. Las publicaciones del grupo son líneas con `photo`;
  # el trueque se juega mientras espera `await: {barter: <id>}`.
  - id: s2-trueque
    kind: phone
    app: teveotodus
    skippable: false
    lines:
      - id: g1
        speaker: system
        from: Compra y venta del barrio
        sender: Rolando
        photo: huevos
        text: Cartón de huevos. Lo cambio por algo pa' los apagones.
      - id: g9
        await: { barter: barter }
        hint: Toca el nombre de un vecino en el grupo y pregúntale qué busca.
```

- **`await: {barter: <id>}`**: se cumple cuando el `goal` está en la jaba (después de su entrega). Mientras espera, el jugador se mueve libremente por los chats de `app`; las pistas son las de `hints`, no la del `hint` de la línea, que solo sale antes del primer cambio.
- **Pistas según la jaba** (con `view: chat`, `hints` es una lista de `{item, text}`): el motor usa la **primera entrada cuyo `item` está en la jaba**, y dentro de ella da los textos por niveles (cada vez el siguiente; al llegar al último, se repite). Al cambiar de entrada (porque cambió la jaba), vuelve al primer nivel. El globo sale tras **25–30 s sin tocar nada** (no 15, porque leer chats lleva su tiempo) o con "?". Si ninguna entrada coincide, no hay pista. Solo va donde la app en pantalla puede ser `app`, y solo con minijuegos `view: chat`.
- **Los privados:** cada vecino de `neighbors` tiene un chat privado con su `name` (si ya existe, por ejemplo el de Yunior, se usa ese, con sus mensajes). Se abre tocando una publicación suya en `group`, o desde la lista de chats. En el privado, encima del campo de escribir, la tira **Tu jaba** (iconos con cantidad) y el contador `counter`; dos botones: `ask` y `offer`.
  - **Preguntar:** el jugador envía `ask_message` y el vecino contesta con `ask`. No cuenta como cambio.
  - **Ofrecer…:** abre la hoja de adjuntos `offer_title`, con los objetos de la jaba (como elegir una foto de la galería). Con un objeto divisible, el selector `how_many`. Con `send`, el jugador envía un mensaje con **la foto del objeto** y, de pie, "6 huevos" (cantidad y `label`, compuestos por el motor). En un objeto indivisible, el pie es solo su `label`, sin cantidad ("paquete de café"). El vecino contesta `accept`, `refuse` (un texto que vale para cualquier objeto que no sea el que quiere), `too_few`, `too_many` **seguido de `accept`** (toma `wants.qty` y el resto se queda en la jaba) o, si tiene `offer`, primero `offer.text` (el `offer.thought` sale como nube y los botones `offer.accept` / `offer.decline` como respuestas rápidas).
  - **`done`** (opcional): si el jugador vuelve al privado de un vecino que ya cambió, los botones se apagan y el vecino contesta `done` la primera vez. Sin `done`, los botones se apagan sin más.
  - Todos los textos de los vecinos son **mensajes de chat**: sin raya de diálogo.
- **La entrega (`handover`):** tras `accept`, sale una mini viñeta de 1–2 segundos a pantalla completa: el fondo `handover.image` visto desde arriba, **las manos grises del jugador** entregan su objeto y **las manos del vecino, con su seña** (§2.1.1), le dan el suyo: dos traslaciones cruzadas de los objetos del kit. Se cierra con un toque y se vuelve al privado. El contador sube y la jaba cambia. Con animaciones reducidas, los objetos aparecen ya cambiados de mano. Sin texto.
- **Callejón sin salida:** `dead_end.text` sale como aviso del sistema (recuadro, no globo) con el botón `dead_end.button`, que devuelve jaba, vecinos y contador al estado inicial; los mensajes de los privados se quedan (es una conversación) y se añade una línea gris de separación.
- **No se pierde nunca** y no se puntúa, como en §12.3.
- `intro` y `labels.wants` no se usan con `view: chat`.
- **Notas para el motor:** las publicaciones de `group` tocables se señalan con el aro que late (§2.2) mientras no se ha abierto ningún privado. Atrás funciona como siempre (privado → lista → inicio). **El motor guarda el estado del trueque** (jaba, vecinos que ya cambiaron, contador, nivel de pista y mensajes): si se cierra la app a mitad, se retoma donde estaba.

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
      you: "{nombre}"               # Nombre de la columna del jugador: su nombre, nunca "Tú"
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

#### 12.4.1 "La raya del precio" (`view: rope`) — capítulo 1, rehecho

> 9 de diciembre de 2026. Mismas cifras, misma regla y mismos pasos que §12.4; cambia cómo se ve. Sin `view`, la vista es la de tarjetas (`view: cards`).

```yaml
minigames:
  press:
    type: auction
    view: rope
    images:                         # Piezas de la placita (opcional; sin ellas, el motor dibuja formas planas)
      stall: IMG-010                # Fondo: la tarima de la placita, de día, vista desde arriba
    labels: { … }                   # Las mismas claves de §12.4
    phases:
      - id: f1
        steps:
          - predict:
              text: "… ¿Dónde quedará la cuerda?"
              options:
                - { text: Más abajo., rope: down }
                - { text: Igual., rope: same }
                - { text: Más arriba., rope: up, correct: true }
          - auction:
              price: 200
              winners: [rolando, tu, mayra]
              remember:             # Opcional: la cifra de antes, tachada junto al fajo
                bidder: tu
                amount: 120
                text: Con 120 ya no llegas.
```

**Qué se ve (vertical, vista desde arriba):**
- **Arriba, la tarima:** las manos del vendedor con su **pizarrita** (el motor escribe en ella el precio, `labels.price`, y lo tacha al cambiar, como las tarjetas de §8.2) y **los pollos en fila** (`goods`, con el objeto `pollo` del kit).
- **Abajo, los fajos:** delante de cada `bidders`, **su fajo de billetes como una columna** que crece hacia arriba, con su nombre (`labels.you`, es decir, `{nombre}`, para el jugador) y la cifra (`labels.pocket` y `labels.money`) escritas por el motor. El nombre va en una sola línea: si no cabe en el ancho de su columna, el motor lo corta con "…". La altura es proporcional a `pocket`. La columna del jugador, con **Tu jaba** (`labels.bag`) si tiene pollos.
- **La cuerda:** una cuerda tensada en horizontal cruza todas las columnas a la altura del **precio**. Es la regla de §12.4, **vista**: con N pollos, la cuerda se queda a la altura del N-ésimo fajo más alto, y los fajos que llegan a la cuerda se llevan pollo (`won`); los de debajo, no (`lost`).
- **La imprenta:** al lado, con su palanca (botón `print`). Al imprimir, salen billetes que vuelan a las columnas y las hacen crecer.

**Cómo se mueve:**
- `print`: los billetes vuelan a las columnas cuyo `pocket` cambia; crecen hasta su cifra nueva.
- `auction`: los fajos que pujan se acercan al borde de la tarima; la cuerda sube o baja hasta `price`, despacio; el vendedor reescribe la pizarrita; los pollos van a los `winners`. Los que no pujan (`bidders` del paso), atenuados. La primera subasta del minijuego va más lenta, para que se entienda la cuerda.
- **`remember`** (opcional, en `auction`): **cuando la cuerda ya está en su sitio** (a la altura de `price`), junto a la columna de `bidder` aparece una marca a la altura de `amount`, con la cifra tachada y `text` al lado (por ejemplo, tus pesos de antes, que ya no llegan a la cuerda nueva). Se queda hasta el paso siguiente. Lint: `bidder` es de `bidders`, `amount` entero positivo **menor** que el `price` de esa subasta, `text` es texto de pantalla.
- `news` con `goods`: el vendedor retira o pone pollos; con `pocket`, los billetes vuelan de una columna a otras (de las que bajan a las que suben).
- `buy`: la columna del jugador baja en `price`; un pollo pasa a su jaba; la cuerda no se mueve (todavía está en el precio de ayer).
- **`predict` con `rope`:** cada opción lleva `rope` (`down`, `same` o `up`), y el motor dibuja tres **cuerdas fantasma** (más abajo, a la misma altura y más arriba de la actual); tocar una cuerda o su botón elige esa opción. Con `view: rope`, `rope` es obligatorio en cada opción, sin repetir.
- `images.stall` (opcional): fondo de la placita (§8.0). Los demás objetos (pollo, billete, imprenta, manos del vendedor) son piezas del kit en `app/assets/images/kit/` (`pollo`, `billete`, `imprenta`, `imprenta-palanca`, `manos-vendedor`, `pizarrita`); si falta alguna, el motor dibuja una forma plana.
- **Accesibilidad:** con animaciones reducidas, las columnas y la cuerda saltan a su sitio sin animación y los billetes no vuelan.

### 12.5 `type: ledger` (el libro de todos) — capítulo 2

> 9 de diciembre de 2026.

Cada vecino lleva un cuaderno igual. Se anuncian pagos de "puntos" y el jugador los anota en el suyo **si a quien paga le alcanza**. Al final, un **doble gasto**: el mismo dinero pagado a dos personas a la vez. Como en `auction`, el minijuego avanza por **pasos** con las cifras **escritas**, y el lint comprueba que cuadran.

```yaml
minigames:
  ledger:
    type: ledger
    labels:
      accounts: Cuentas               # Arriba del cuaderno: cada nombre con sus puntos
      payments: Pagos de esta noche   # Debajo: las líneas anotadas (las rechazadas no se escriben)
      you: "{nombre}"                 # Obligatorio. El motor no lo lee: pone {nombre} directamente
      points: puntos                  # Unidad. Nunca "sats", "bitcoin" ni "CUP"
      record: Anotar                  # Botones
      reject: No le alcanza
      finish: Terminar
    people:                           # Tu cuaderno y los de abajo, en orden. Exactamente uno con player: true
      - { id: tu, player: true }
      - { id: rolando, name: Rolando }
      - { id: mayra, name: Mayra }
    start: { tu: 0, rolando: 40, mayra: 30 }   # Puntos al empezar, de todos los `people`
    hints:
      payment:                        # Por niveles, en cada `payment`
        - Mira en tu cuaderno cuántos puntos tiene quien paga.
        - Si le alcanza, toca Anotar. Si no, No le alcanza.
      double_spend: "…"               # En el `double_spend`
      finish: Toca Terminar.
    steps:
      - say: { name: mayra, text: "Antes de apuntar, mira si le alcanza." }   # Globo de un vecino. Toque
      - payment:                      # Espera Anotar o No le alcanza
          from: rolando
          to: mayra
          amount: 10
          text: "Le paso 10 a Mayra."          # El anuncio, en el globo de `from`
          line: Rolando paga 10 a Mayra         # Lo que se escribe en los cuadernos
          valid: true                           # true: lo correcto es Anotar. false: No le alcanza
          balances: { rolando: 30, mayra: 40 }  # Solo con valid: true. Puntos tras anotarlo (los que cambian)
          wrong: { name: mayra, text: "Mira otra vez cuánto tiene." }   # Si elige el otro botón
      - double_spend:                 # Dos anuncios a la vez; el jugador elige qué anota
          question: Yosvany tiene 50. ¿Qué anotas?
          payments:                   # Exactamente dos
            - { id: a-mercy, from: yosvany, to: mercy, amount: 40, text: "Mercy, te paso 40.",
                line: Yosvany paga 40 a Mercy, option: Anotar el de Mercy, balances: { yosvany: 10, mercy: 70 } }
            - { id: a-rolando, … }
          both: Anotar los dos        # Tercera opción, que nunca se acepta
          both_wrong: "A Yosvany no le alcanza para los dos: tiene 50."   # Y se vuelve a elegir
          split: { mercy: a-mercy, rolando: a-rolando }   # Qué pago anotó cada cuaderno de abajo
      - finish: true                  # Espera Terminar: fin del minijuego
```

**Pantalla (vertical):**
- **Arriba, el anuncio:** el globo de quien paga, con su nombre (`people[].name`) y `text`. En el `double_spend`, dos globos a la vez, uno a cada lado.
- **Centro, tu cuaderno** (dibujado por el motor: papel cuadriculado y letra a mano): `accounts` con cada nombre y sus puntos (el jugador, con su nombre: el motor usa `{nombre}` directamente y no lee `you`), y debajo `payments` con las líneas anotadas.
- **Abajo, los cuadernos de los demás** (`people` sin `player`): pequeños. Cuando se anota un pago, cada uno muestra la misma línea con un ✓. Tras el `double_spend`, cada cuaderno muestra el pago de `split` que anotó: se ve que no coinciden.
- **Botones:** `record` y `reject` en cada `payment`; en el `double_spend`, las dos `option` y `both`.
- Los vecinos hablan en su globo (`say`, `wrong`). `both_wrong` sale en un recuadro sin nombre. No habla Faro.

**Pasos:** cada paso es un mapa con **una** de estas claves: `say`, `payment`, `double_spend` o `finish`.
- `say`: `{ name: <id de people>, text }`. Avanza con un toque.
- `payment`: elegir bien aplica `balances` (si `valid: true`) y escribe `line` en todos los cuadernos; si `valid: false`, no se escribe nada. Elegir mal muestra `wrong` y se vuelve a elegir. No se pierde nunca; nada se puntúa.
- `double_spend`: elegir una `option` aplica los `balances` de ese pago y escribe su `line` en tu cuaderno; `both` muestra `both_wrong` y se vuelve a elegir. Después se reparten los cuadernos de abajo según `split` y se espera un toque.
- `finish`: botón `finish`; fin del minijuego.
- En los textos, `{nombre}` es el nombre del jugador (por ejemplo, "Mayra paga 20 a {nombre}").

**Reglas que comprobará `lint-content`:**
- `labels` con todas las claves del ejemplo; `people` con ids únicos (minúsculas), `name` en todos menos el jugador y **exactamente uno** con `player: true`; `start` con todos los `people`, enteros desde 0; `hints` con `payment` (lista no vacía), `double_spend` y `finish`.
- Cada paso con una sola clave permitida; hay un `finish` y es el último.
- `payment`: `from` y `to` son ids distintos de `people`; `amount`, entero positivo; `text`, `line` y `valid` (booleano) obligatorios; `wrong` con `name` y `text`. **Las cifras cuadran paso a paso:** con `valid: true`, `from` tiene al menos `amount` y `balances` es exactamente el resultado (`from` − `amount`, `to` + `amount`); con `valid: false`, `from` tiene menos de `amount` y no hay `balances`.
- `double_spend`: dos `payments` con `id` único, el mismo `from`, y cada uno con `to`, `amount`, `text`, `line`, `option` y `balances`. **Cada pago cabe solo** (`from` tiene al menos su `amount`) **y los dos juntos no**; los `balances` de cada uno cuadran como en `payment`. `split`: claves de `people` sin el jugador, valores ids de los dos pagos, y cada pago lo anota al menos un cuaderno.
- Aviso si el `amount` no aparece escrito en `line`.
- Textos que pasan por género, términos prohibidos y placeholders: `labels`, `people[].name`, `hints`, `say.text`, `text`, `line`, `wrong.text`, `question`, `option`, `both` y `both_wrong`.

**Accesibilidad:** con animaciones reducidas, las líneas aparecen en los cuadernos sin animación.

### 12.6 `type: dice` (minar con dados) — capítulo 2

> 9 de diciembre de 2026.

Los vecinos compiten por escribir la página siguiente del libro tirando dos dados: gana quien saque `target` o menos. Quien gana escribe la página y cobra un premio; los demás la **comprueban** antes de copiarla. Cada página lleva el **sello** de la anterior, y el premio se parte a la mitad cada `halving_every` páginas, así que el total de puntos tiene un tope.

**Los dados van escritos** (decidido el 9 de diciembre de 2026): cada ronda dice cuántas tiradas hay y quién gana con qué. El motor rellena las tiradas perdedoras (las de todos los mineros, y las de los que no ganan en la tirada ganadora) con dados que suman **más** de `target`. Así los textos son fijos y el lint comprueba las cifras.

```yaml
minigames:
  dice:
    type: dice
    labels:
      rule: La regla                  # Título de la tarjeta fija de arriba
      you: "{nombre}"                 # Obligatorio. El motor no lo lee: pone {nombre} en la tarjeta y en las páginas
      points: puntos
      checker: Solo comprueba         # Tarjeta de quien no tira
      roll: Tirar                     # Botones
      check: Comprobar
      copy: Copiar la página
      reject: Rechazar
      tamper: A ver qué pasa
      schedule: Pasar páginas
      finish: Terminar
      page: Página                    # "Página 4"
      reward: Premio para             # "Premio para Rolando: 50"
      check_dice: Dados               # Lista de Comprobar: "Dados ✓ 1 + 2 = 3"
      check_payments: Pagos
      payments_ok: A cada uno le alcanza
      payments_bad: A alguien no le alcanza
      check_reward: Premio de quien escribe # Solo ✓ o ✗, sin cifra
      pages: Páginas                  # Tabla: "Páginas 1–4: 50"
      more: Y así, cada vez la mitad. # Debajo de las filas de la tabla
      limit: Nunca llega a            # Marca del tope en la barra: "Nunca llega a 400"
      total: Puntos que habrá en total
    rule:
      text: [Gana quien saque 3 o menos con dos dados., …]   # La tarjeta fija, una línea por regla
      target: 3                       # Gana quien saque esto o menos
      reward: 50                      # Premio de las primeras páginas
      halving_every: 4                # Cada tantas páginas, la mitad (sin redondear: 12,5, 6,25…)
      first_page: 4                   # Primera página que se juega; las anteriores ya están escritas
    miners:                           # Tarjetas con dados. Exactamente uno con player: true
      - { id: tu, player: true }
      - { id: rolando, name: Rolando }
    checkers:                         # Opcional: quien solo comprueba (un nodo que no mina)
      - { id: mercy, name: Mercy }
    start: { tu: 0, rolando: 40, mercy: 30 }   # Puntos tras las páginas anteriores, de miners y checkers
    hints: { roll: …, check: …, copy: …, reject: …, tamper: …, predict: …, schedule: …, finish: … }
    steps:
      - say: { name: mayra, text: "…" }       # Globo de un vecino (miners o checkers). Toque
      - round:                        # Una ronda: tiradas hasta que gana alguien
          rolls: 3                    # Veces que se toca Tirar; gana en la última
          winner: rolando             # Id de miners
          dice: [1, 2]                # Dados del ganador
          page:
            number: 4
            lines:                    # Pagos de la página, en orden
              - { from: rolando, to: mayra, amount: 10, text: Rolando paga 10 a Mayra }
            reward: 50                # El premio que se pone el ganador
          valid: true                 # true: Copiar la página. false: Rechazar
          auto: false                 # Opcional. true: los demás la comprueban y la copian sin botón
          strike: { from: yosvany, to: mercy, amount: 40, text: Yosvany paga 40 a Mercy }   # Opcional
          reason: Desde la página 5, el premio es 25.   # Con valid: false, al tocar el ✗
          wrong: "Mira la lista: todo tiene ✓."         # Si elige el botón equivocado
      - tamper:                       # Botón "A ver qué pasa": cambiar una página vieja
          page: 4
          remove: { from: yosvany, to: rolando, amount: 40 }
          broken: 5                   # Opcional: la página siguiente, que guardaba el sello viejo
      - predict:                      # Una por minijuego, con su `verdict` después
          name: mercy                 # Opcional: quién pregunta
          text: "¿…?"
          options: [{ text: Sí., correct: true }, { text: … }]
      - schedule:                     # Botón "Pasar páginas": tabla del premio y barra del total
          rows:                       # Unas cuantas filas; después, labels.more
            - { from: 1, to: 4, reward: 50 }
            - { from: 5, to: 8, reward: 25 }
            - { from: 9, to: 12, reward: 12.5 }
          limit: 400                  # El tope: halving_every × reward × 2. La barra se acerca y no llega
      - verdict: { right: "…", wrong: "…" }
      - finish: true
```

**Pantalla (vertical):**
- **Arriba, la regla:** tarjeta fija con `labels.rule` y las líneas de `rule.text`.
- **Centro, los mineros:** una tarjeta por `miners` con dos dados (la del jugador, con su nombre: el motor usa `{nombre}` directamente y no lee `you`), y el botón grande `roll`, que tira los dados de todos a la vez. Cada `checkers` tiene una tarjeta aparte, sin dados, con `labels.checker`.
- **Abajo, la cadena:** las páginas como hojas en fila, cada una con su número y su **sello** (cuatro símbolos de colores que el motor deriva del contenido de la página; no es texto). Cada hoja muestra, en pequeño, el sello de la anterior.
- **Al ganar alguien:** su página se abre en grande con sus `lines` y "`reward` `nombre`: N" (para el jugador, su nombre). Botón `check`: lista de tres puntos con ✓ o ✗: `check_dice` (los dados, "1 + 2 = 3"), `check_payments` (`payments_ok` o `payments_bad`) y `check_reward` (solo ✓ o ✗; al tocar un ✗, `reason`). Después, `copy` o `reject`.
- Los vecinos hablan en su globo (`say`, `predict` con `name`). `wrong` y `verdict` salen en un recuadro sin nombre.

**Pasos:** cada paso es un mapa con **una** de estas claves: `say`, `round`, `tamper`, `predict`, `schedule`, `verdict` o `finish`.
- `round`: espera `roll` `rolls` veces; en la última gana `winner` con `dice`. Se abre su página. Si `auto: true`, los demás la comprueban (✓ en sus tarjetas) y la copian sin botones. Si no, espera `check` y después `copy` (si `valid: true`) o `reject` (si `valid: false`); el botón equivocado muestra `wrong` y se vuelve a elegir. Una página copiada se une a la cadena con su sello y aplica sus pagos y su premio a las cuentas. Una rechazada se aparta, en gris, y no aplica nada. `strike` (opcional): al copiar, ese pago se tacha en los cuadernos (era el otro lado de un doble gasto).
- `tamper`: espera `labels.tamper`. Animación: la línea `remove` desaparece de la página `page`, su sello cambia y la página `broken` (si la hay), que guardaba el sello viejo, se marca en rojo. Al terminar los `say` que siguen, la página vuelve a como estaba (antes del siguiente paso que no sea `say`).
- `predict`: botones; una sola opción con `correct: true`.
- `schedule`: espera `labels.schedule`. Tabla animada con las filas de `rows` (los premios con decimales, en formato español: "12,5") y, debajo, `labels.more`. Una barra `labels.total` con una marca en `limit` ("`labels.limit` 400") que se va llenando con la suma de los premios, página a página, cada vez la mitad que la vez anterior: **se acerca a `limit` y no lo alcanza nunca** (el motor para la animación cuando la diferencia ya no se ve). *Cambio del 9 de diciembre de 2026: antes, `total` con redondeo hacia abajo (388).*
- `verdict`: `right` si acertó la predicción, `wrong` si no. Toque.
- `say` y `verdict` avanzan con un toque; `finish` espera `labels.finish`.

**Premio de una página** (la regla): `reward` dividido entre 2 tantas veces como tramos de `halving_every` páginas hayan pasado, **sin redondear** (decidido el 9 de diciembre de 2026: los puntos se parten, como un bitcoin en sats): con 50 y 4, las páginas 1–4 dan 50, las 5–8 dan 25, las 9–12 dan 12,5, después 6,25, 3,125… El total se acerca a `halving_every` × `reward` × 2 (con 4 y 50, **400**) sin llegar nunca. Los premios y cuentas pueden tener decimales: en YAML se escriben con punto (`12.5`); en pantalla, con coma.

**Reglas que comprobará `lint-content`:**
- `labels` con todas las claves del ejemplo; `rule` con `text` (lista no vacía), `target` (entero de 2 a 11), `reward`, `halving_every` y `first_page` (enteros positivos); `miners` con ids únicos (minúsculas), `name` en todos menos el jugador y **exactamente uno** con `player: true`; `checkers` opcional, con ids que no están en `miners`; `start` con todos los `miners` y `checkers`, enteros desde 0; `hints` con `roll`, `check`, `copy`, `reject`, `tamper`, `predict`, `schedule` y `finish`.
- **`start` cuadra con la regla:** su total es la suma de los premios de las páginas 1 a `first_page` − 1.
- Cada paso con una sola clave permitida; hay un `finish` y es el último. `say.name` y `predict.name` son ids de `miners` o `checkers`.
- `round`: `rolls` entero positivo; `winner`, id de `miners`; `dice`, dos enteros de 1 a 6 cuya suma es `target` o menos; `page.number` es la página siguiente a la última copiada (la primera, `first_page`); `page.lines` con `from` y `to` de `miners` o `checkers`, `amount` entero positivo y `text`; `valid` booleano. Con `valid: true`: cada pago cabe con las cuentas de ese momento (aplicando los pagos en orden), el `reward` es el que da la regla para ese número de página, y la página se aplica a las cuentas. Con `valid: false`: **al menos una** regla falla (algún pago no cabe o el `reward` no es el de la regla) y lleva `reason`. `auto: true` solo con `valid: true`; sin `auto`, `wrong` es obligatorio. `strike` (opcional): mismo formato que una línea; error si ese pago está en la página.
- `tamper`: `page` es una página ya copiada; `remove` coincide con una de sus `lines`; `broken` (opcional) es `page` + 1 y también está copiada.
- `predict`: una sola por minijuego, con una sola opción `correct: true`, y un `verdict` después.
- `schedule` (9 de diciembre de 2026): `rows` (lista no vacía) empieza en la página 1, los tramos son seguidos, de `halving_every` páginas y todos con `to`; cada `reward` es el de la regla, sin redondear (número, entero o decimal); `limit` es exactamente `halving_every` × `rule.reward` × 2 y el total de las cuentas nunca lo alcanza. `total` ya no se admite (error: "usa limit"). `labels` admite `more` y `limit` y ya no `from_page`.
- Aviso si el `amount` de una línea no aparece escrito en su `text`.
- Textos que pasan por género, términos prohibidos y placeholders: `labels`, `rule.text`, `miners[].name`, `checkers[].name`, `hints`, `say.text`, `page.lines[].text`, `strike.text`, `reason`, `wrong`, `predict.text`, `options[].text` y `verdict.*`.

**Accesibilidad:** con animaciones reducidas, los dados aparecen sin rodar, el sello cambia sin animación y la barra se llena de golpe.

### 12.7 `type: backup` ("La hoja") — capítulo 3

> 9 de diciembre de 2026. Spec: `specs/03-twelve-words.md` §5.

Copiar la semilla al papel, comprobar la copia y guardarla. Plano "mesa" (vista cenital), con las manos del jugador según su género. **Las palabras no van en el guion:** las genera el motor al crear la wallet (§2.5) y las muestra una por una en el teléfono de la mesa; el jugador toca **Escribir** y la mano las copia a la hoja, numeradas.

```yaml
minigames:
  hoja:
    type: backup
    images:
      background: IMG-004            # Opcional (formato de §8.0). Sin ella: kit/mesa-noche aclarada
    labels:
      look_away: Asegúrate de que nadie mira.
      show: Mostrar
      write: Escribir
      done_writing: Ya las escribí
      no_capture: Esta pantalla no permite capturas.
      verify_title: Mira tu hoja, no la pantalla.
      verify_ask: "¿Cuál es la palabra {n}?"
      verify_wrong: "Esa no es la palabra {n}. Mírala en tu hoja."
      verified: Copia comprobada.
    thoughts:
      start: La hoja de Mayra. Por fin.          # Al entrar
      first: En inglés. Letra a letra…           # Tras escribir la palabra 1
      last: Doce. En orden.                      # Tras escribir la 12
    screenshot:                                  # Opcional: la tentación de la captura
      after: 4                                   # Tras escribir esta palabra (1 a 11)
      thought: Sería más rápido hacerle una captura.
      choices: [Hacer una captura, Seguir escribiendo]
      blocked: Esta pantalla no permite capturas.
      after_capture: [Y una foto acaba en la galería…, Y si pierdo el teléfono, la pierdo con él.]
      after_continue: [Mejor no.]
    store:                                       # Dónde se guarda la hoja doblada
      thought: "¿Dónde la guardo?"
      options:
        - { item: funda, text: En la funda del teléfono, feedback: Si pierdo el teléfono… }
        - { item: jaba, text: En la jaba, feedback: La jaba sale conmigo a la calle… }
        - { item: libro, text: En un libro viejo, dentro de una bolsita, correct: true, feedback: Seca, lejos del teléfono… }
    hints:
      show: "¿Nadie mira? Entonces toca Mostrar."
      write: Toca Escribir para copiar la palabra a la hoja.
      screenshot: "Elige: ¿captura o papel?"
      verify: Busca en tu hoja la palabra con ese número.
      store: "¿Dónde no se pierde ni se moja, lejos del teléfono?"
```

**Cómo se juega:** aviso `look_away` y **Mostrar** (las palabras salen tapadas hasta tocarlo) → palabras 1 a 12, una por una, con **Escribir** (la tentación de `screenshot` tras la palabra `after`: **la captura nunca se hace**, sale `blocked` y los pensamientos de `after_capture`; con la otra opción, los de `after_continue`) → **Ya las escribí**: el teléfono muestra las 12 juntas y las tapa → **Comprobar**: `naranjita.verify_words` posiciones al azar, cuatro opciones cada una; fallo: `verify_wrong` y se vuelve a elegir; al terminar, `verified` y un brillo naranja tenue en el borde de la hoja (el único naranja del minijuego) → **Dónde la guardas**: la hoja se dobla; solo la opción `correct` cierra el minijuego; con las otras sale su `feedback` como pensamiento y se vuelve a elegir. Al terminar, la copia queda **comprobada** en Naranjita.

- **`{n}`**: placeholder local, solo en `labels.verify_ask` y `labels.verify_wrong`: el número de la posición que se pregunta.
- **`short: true`** (versión corta, para rehacer la copia): sin `screenshot` ni `store`. Se escribe sobre una **segunda hoja** en blanco; al terminar, la hoja anterior se rompe en pedacitos sobre la mesa (pensamiento `thoughts.torn`, obligatorio con `short`) y la nueva va al libro. Desde ahí, "Tu hoja" solo muestra la nueva.
- **Objetos:** `item` de `store` es un id del kit (`app/assets/images/kit/<item>.webp`). La hoja (`pagina`), el lápiz (`lapiz`) y el teléfono viejo (`telefono-viejo`) también salen del kit; lo escrito lo dibuja el motor.
- **La escena:** `kind: minigame`, justo después de una línea con `await: create_wallet`. No hay pistas en el código: salen de `hints`.
- **Accesibilidad:** con animaciones reducidas, la mano no se anima: la palabra aparece escrita.

**Reglas que comprobará `lint-content`:**
- `labels` con todas las claves del ejemplo; `thoughts` con `start`, `first` y `last` (y `torn` si `short: true`); `hints` con `show`, `write` y `verify` (y `screenshot` y `store` si existen esos bloques).
- `screenshot` (opcional, error con `short: true`): `after` entero de 1 a 11; `choices`, exactamente dos textos; `blocked`; `after_capture` y `after_continue`, listas no vacías.
- `store` (obligatorio sin `short`, error con `short: true`): `thought` y `options` (dos o más), cada una con `item`, `text` y `feedback`; **exactamente una** con `correct: true`. Aviso si no existe `app/assets/images/kit/<item>.webp`.
- **Nunca `seed`** ni ninguna palabra BIP-39 suelta en el bloque: error si aparece el campo `seed`.
- `{n}` solo en `labels.verify_ask` y `labels.verify_wrong`; en el resto, error de placeholder desconocido.
- La escena `minigame` que lo usa va después de una línea con `await: create_wallet` en el capítulo (aviso si no). El capítulo tiene `naranjita.version` ≥ "1.2".
- Todos los textos pasan por género, términos prohibidos y placeholders.

### 12.8 `type: channel` ("Dos cubos") — capítulo 4

> 9 de diciembre de 2026 (rehecho el mismo día: cubos de agua en lugar de frijoles; **rehecho otra vez tras jugarlo**: caja fuerte de dos llaves antes de los cubos, cubos de tamaños, agua azul y "La cadena" como hoja; **ajustado tras la revisión**: la hoja del reparto es `kit/hoja-doblada`, se firma antes de cerrar la caja y se ve junto a cada mano en los cubos; la caja vuelve al cerrar; "La cadena", página de cuaderno). Spec: `specs/04-the-lightning.md` §5.

Un canal de Lightning en tres momentos, sobre la mesa de Tomás:

1. **La caja fuerte** (vista `safe`, desde el principio hasta el paso `water`). Dos personas dejan su dinero en una caja con **dos cerraduras**: una llave cada uno; solo se abre con las dos (la multifirma 2 de 2 de la apertura). Guardar el dinero es **abrir el canal**. **Antes de que la caja se cierre** (o a la vez), los dos firman **una hoja** con el reparto; cada uno guarda su copia.
2. **Los cubos de tamaños** (paso `water`). Lo que hay en la caja pasa a ser agua. Salen recipientes de varios tamaños: **el tamaño del cubo es la capacidad del canal**. El jugador toca el que corresponde.
3. **Dos cubos unidos por un tubo** (vista `buckets`, desde el paso `water`). El del jugador y el del otro, iguales y del tamaño elegido: son lo que hay dentro de la caja. Pagar es pasar agua por el tubo y firmar una hoja nueva; cerrar es abrir la caja con las dos llaves y que cada uno se lleve su agua. El total no cambia y no se puede pasar más agua de la que hay en tu cubo.

**"La cadena"** es una **página de cuaderno**, como la del capítulo 2 (papel cuadriculado y letra a mano), que dibuja el motor (sin imagen del kit), arriba de la pantalla y visible en los tres momentos, con el título `labels.chain` arriba de la página. *(Provisional, pendiente de la persona, 9 de diciembre de 2026.)* Solo recibe **dos líneas**: `open.line` al abrir (la primera renglonada) y `close.line` al cerrar (la última). **Entre las dos se dejan renglones vacíos**: los pagos de en medio no se escriben ahí. El texto nunca pisa otro dibujo.

Las cifras van **escritas** paso a paso y el lint comprueba que cuadran.

```yaml
minigames:
  cubos:
    type: channel
    images:
      background: IMG-005           # Opcional (formato de §8.0): el banco de trabajo, vacío
    other: { id: tomas, name: Tomás }   # Quien está al otro lado. Sus manos, por su seña (phone.contacts)
    labels:
      you: "{nombre}"               # El nombre del jugador: bajo su cubo ("Ana: 7"), en la hoja y en la cadena
      chain: La cadena              # Título de la hoja de la cadena
      coins: monedas                # Unidad en la vista safe: "10 monedas"
      unit: litros                  # Unidad en los cubos. Nunca "sats"
      open: Guardar en la caja      # Botón de abrir
      pay: Pasar                    # El motor añade la cifra: "Pasar 3"
      close: Cerrar el canal
      finish: Terminar
    start: { tu: 10, tomas: 0 }     # Monedas de cada uno fuera del canal, antes de abrir
    hints: { open: …, pick: Toca el cubo donde caben 10 litros., pay: …, ask: …, close: …, finish: … }
    steps:
      - say: { name: tomas, text: "Mejor dejamos el dinero en una caja fuerte…" }
      - open: { amount: 10, line: "Abrir canal: 10", channel: { tu: 10, tomas: 0 } }
      - say: { name: tomas, text: "Ahora imagina que las monedas son agua…" }
      - water: { sizes: [1, 10, 20, 500], pick: 10, wrong: "Guardamos 10. Nuestro cubo es de 10 litros." }
      - pay: { from: tu, to: tomas, amount: 3, valid: true, channel: { tu: 7, tomas: 3 } }
      - ask:
          name: tomas
          text: "¿Cuánta agua hay en los dos cubos, sumando?"
          options: [{ text: "10", correct: true }, { text: "7" }, { text: "13" }]
          wrong: "La misma que guardamos: 10. Solo cambia de cubo."
      - pay: { from: tu, to: tomas, amount: 8, valid: false, refuse: "En tu cubo quedan 7. No me puedes pasar 8." }
      - pay: { from: tomas, to: tu, amount: 2, valid: true, channel: { tu: 9, tomas: 1 } }
      - close: { line: "Cerrar canal: {nombre} 9 · Tomás 1", hands: { tu: 9, tomas: 1 } }
      - finish: true
```

**El jugador va por su nombre** (9 de diciembre de 2026): `labels.you` es `"{nombre}"`, y el motor lo usa bajo su cubo, junto a sus monedas y en la hoja del reparto ("Ana 10 · Tomás 0"); en `close.line` se escribe `{nombre}`. Los globos que le hablan de "tú" no cambian. Si el nombre pasa de 10 caracteres, en la hoja y bajo el cubo se corta con "…"; en la cadena se escribe entero.

**Pantalla (vertical, vista desde arriba):** el fondo `images.background` (o una mesa plana); arriba, la hoja de la cadena; abajo, las manos del jugador (`hands-jugador-<m|f|n>-…`); arriba, las de `other` (`hands-<sign>-…`). Las manos se ven enteras y con contraste sobre la mesa.
- **Piezas del kit:** `kit/caja-cerrada`, `kit/caja-abierta`, `kit/llave-1` y `kit/llave-2` (lámina IMG-008 del capítulo 4); `kit/hoja-doblada` (pieza que ya existe, del capítulo 3); `kit/cubo-1…4` y `kit/cubo-1…4-lleno` (lámina IMG-009: 1, 10, 20 y 500 litros). Lo demás lo dibuja el motor.
- **La hoja del reparto** es `kit/hoja-doblada`, **un papel pequeño doblado**: el motor dibuja encima **las dos firmas** y el reparto ("{nombre} 10 · Tomás 0", con el nombre del jugador). *(Provisional, pendiente de la persona.)*
- **Vista `safe`:** en el centro, la caja (`kit/caja-abierta`; tras `open`, `kit/caja-cerrada`), con una llave junto a cada mano (`kit/llave-1` la del jugador, `kit/llave-2` la de `other`). Las monedas de `start`, junto a la mano de cada uno, las dibuja el motor: círculos **naranjas** (son sats) con su cifra y `labels.coins`.
- **Vista `buckets`:** **dos cubos iguales** (del tamaño `pick`, con la forma de la pieza elegida) unidos por un tubo, con el agua **azul** de cada lado y su cifra (`you` y el nombre de `other`). Lo vacío se ve vacío. **Las dos copias de la hoja siguen a la vista, una junto a cada mano**, con el reparto de ese momento: en cada `pay` con `valid: true`, se reescriben las dos con el nuevo reparto y las dos firmas (la anterior se retira).

**Pasos:** cada paso es un mapa con **una** de estas claves: `say`, `open`, `water`, `pay`, `ask`, `close` o `finish`.
- `say`: `{ name, text }`, globo de `other` o del jugador (`name: tu`), con el nombre encima y el texto sin raya. Avanza con un toque.
- `open`: espera **`labels.open`**. Las monedas del jugador (`amount`) entran en la caja; sale la hoja (`kit/hoja-doblada`) con el reparto de `channel` y **se firma con las dos firmas antes de que la caja se cierre**; luego la caja se cierra, las dos llaves giran, la cadena escribe `line` y la hoja se desdobla en dos copias, una hacia cada mano.
- `water`: cambia de la caja a los cubos. Las monedas de la caja se vuelven agua azul y caen en los cubos: se ve que **los cubos son lo que hay dentro de la caja**. Salen en fila los recipientes de `sizes` (litros, de menor a mayor; 3 a 5; piezas `kit/cubo-1…N`, vacías, con la cifra debajo: "10 litros"). El jugador toca uno: si es `pick`, ese se llena (`kit/cubo-N-lleno`), los demás se van y aparecen los dos cubos del canal con el agua de `open.channel`; si no, `other` dice `wrong` y se vuelve a tocar.
- `pay`: si `from` es el jugador, espera **Pasar** (con la cifra `amount`). Con `valid: true`, el agua corre por el tubo, los cubos quedan como dice `channel` y las dos copias de la hoja se reescriben con ese reparto; **la cadena no escribe nada**. Con `valid: false`, el botón tiembla, no corre nada y `other` dice `refuse`. Si `from` es `other`, sus manos inclinan su cubo tras un toque.
- `ask`: pregunta con botones; una sola opción `correct: true`; fallo: `wrong` y se vuelve a elegir.
- `close`: espera **`labels.close`**. **La caja vuelve un momento** (`kit/caja-cerrada`, con los cubos dentro): giran las dos llaves y se abre (`kit/caja-abierta`). Cada uno vacía su cubo junto a su mano, según la última hoja (`hands`: lo que tiene cada uno al final, en monedas), y la cadena escribe `line` en su último renglón.
- `finish`: espera **Terminar**.
- No se pierde nunca; nada se puntúa. Con animaciones reducidas, el agua cambia de nivel sin correr.

**Reglas que comprobará `lint-content`:**
- `labels` con todas las claves del ejemplo; `other` con `id` (minúsculas, distinto de `tu`) y `name`; `start` con `tu` y el id de `other`, enteros desde 0; `hints` con `open`, `pick`, `pay`, `ask`, `close` y `finish`; `images.background` opcional (formato de §8.0).
- Cada paso con una sola clave permitida; un solo `open`, antes de cualquier `pay`; un solo `water`, después de `open` y antes de cualquier `pay`; un solo `close`, después; hay un `finish` y es el último.
- **`water`:** `sizes`, lista de 3 a 5 enteros positivos, crecientes y sin repetir; `pick` está en `sizes` y es igual a `open.amount` (el total del canal); `wrong`, texto.
- **Las cifras cuadran paso a paso:** `open.amount` ≤ lo del jugador en `start` y `open.channel` es exactamente el resultado; en cada `pay` con `valid: true`, `from` tiene al menos `amount` en su cubo y `channel` es el resultado; con `valid: false`, `from` tiene **menos** de `amount`, lleva `refuse` y no lleva `channel`; **el total de agua no cambia** entre `open` y `close`; `close.hands` es lo de antes de abrir más el agua de su cubo. Aviso si una cifra no aparece escrita en `open.line` o `close.line`.
- Textos que pasan por género, términos prohibidos y placeholders: `labels`, `other.name`, `hints`, `say.text`, `ask.text`, `options[].text`, `wrong` (también el de `water`), `refuse` y `line`.

### 12.9 `type: route` ("La ruta") — capítulo 4

> 9 de diciembre de 2026 (rehecho el mismo día: el nivel "recibir" se resuelve haciendo hueco; **rehecho otra vez tras jugarlo: nodos y gotas**, sin cubos en la calle; **segunda vuelta tras jugarlo: dos carriles por canal, `layout`, el jugador por su nombre y el nivel `split`, el pago dividido**; **tercera vuelta tras ver el plano: plano limpio**, con rayas rectas a 90°, gotas en fila recta, carriles lejos de las casas, tu casa siempre abajo y `split.hint`). Todo lo de esta sección lo comprueba ya `lint-content` (`layout`, `mode: split`, `split`, `routes[].fits`, `labels.part` y `labels.of`, incluida la simulación del pago partido). **Cuarta vuelta (9 de diciembre de 2026):** una sola línea por canal (el carril no se dibuja) y la cifra de cada uno junto a su casa. **Quinta vuelta (9 de diciembre de 2026, solo visual):** gotas más grandes (11 dp), dos filas antes de pasar a barra y las gotas que se mueven de verdad: escalonadas, por la raya, con cifras que cuentan, el intermediario que paga con las suyas, el rebote del fallo y, en `split`, el latido de las que esperan. Spec: `specs/04-the-lightning.md` §6. **Sexta vuelta (10 de diciembre de 2026, aprobada por la persona tras jugarla): tubos.** Cada canal es un tubo con las gotas dentro, en una fila, como un ábaco; ya no hay raya con dos carriles ni "lados", sino **puntas**. La animación sigue a Lightning: hacia delante las gotas se apartan, y se liquidan del último tramo al primero. `edge` ya no se usa: todas las casas van enteras dentro del papel. Sustituye a la cuarta y la quinta vuelta en todo lo que se ve.

El barrio dibujado a bolígrafo sobre papel cuadriculado, visto desde arriba (lo dibuja todo el motor): cada casa es un **nodo**, un **círculo** con la seña de su dueño y su nombre; cada **canal** es **un tubo** entre dos círculos, con las gotas **dentro**, en una sola fila, como las cuentas de un ábaco. Las de cada dueño van en **su punta**, junto a su casa; entre los dos grupos queda un hueco, que se mueve al pagar. El total del tubo no cambia nunca. Así se ve de un vistazo lo que cada uno puede mandar por ese canal (las gotas de su punta) y lo que puede recibir (las de la otra punta). Es el tubo de "Dos cubos", visto desde arriba: tus gotas son tu agua; las de la otra punta, tu hueco. El jugador traza una ruta tocando círculo a círculo (sin arrastrar; solo se puede tocar un círculo unido por un canal al anterior; el círculo tocado se marca y su tubo hacia el anterior se remarca). Al pagar, en cada tubo las gotas de quien manda se apartan en el centro y, cuando el pago llega, pasan a la punta de quien recibe. La ruta que funciona se ilumina en naranja; el tramo donde no hay gotas bastantes en la punta del que manda se marca en gris, las apartadas vuelven a quien las mandó y se vuelve a intentar. Cada nivel, un concepto. **En el capítulo 4 no hay comisiones de ruta** (decidido el 9 de diciembre de 2026): las gotas que mandas son las que llegan; `fees` queda en el esquema para niveles posteriores.

```yaml
minigames:
  ruta:
    type: route
    labels:
      you: "{nombre}"               # Nombre del círculo del jugador: su nombre, nunca "Tú"
      unit: gotas
      pay: Pagar                    # Botón tras trazar la ruta: "Pagar 3 a Tomás" (lo compone el motor)
      receive: Recibir              # Nivel `receive`: "Recibir 5"
      clear: Borrar la ruta
      next: Siguiente
      finish: Terminar
      part: Mandar                  # Solo con `mode: split`: tras el primer fallo, el botón pasa a "Mandar 3"
      of: de                        # Solo con `mode: split`: "3 de 5", junto a quien cobra
      # sent, arrives, fee: solo si algún nivel tiene `fees` ("Mandas 4 · Llega 3 · Comisión 1")
    nodes:
      - { id: tu, player: true }
      - { id: tomas, name: Tomás, sign: tomas }      # Seña: la de phone.contacts (kit/sign-<sign>)
      - { id: nodo, name: Nodo de Naranjita, icon: naranjita, big: true }   # Casa grande, icono de app
      - { id: tia, name: Tía }                       # Fuera del barrio: arriba del todo, sin seña
    levels:
      - id: n2
        title: Un salto              # Opcional, cabecera pequeña
        say: [{ name: tomas, text: "…" }]   # Opcional: globos antes de jugar
        layout: { tu: [4, 11], tomas: [4, 6], mayra: [4, 1] }   # Dónde va cada casa: [columna, fila]
        channels:                    # Los canales de este nivel y las gotas de cada punta
          - { nodes: [tu, tomas], water: { tu: 6, tomas: 4 } }
          - { nodes: [tomas, mayra], water: { tomas: 4, mayra: 4 } }
        payment: { from: tu, to: mayra, amount: 3 }   # Lo que debe llegar
        # fees: { tomas: 1 }         # Opcional (no se usa en el capítulo 4)
        routes:                      # TODAS las rutas posibles (caminos simples por canales)
          - path: [tu, tomas, mayra]
            hops: [3, 3]             # Gotas que cruzan cada tramo
            valid: true
            text: "Pasó por mi casa. Tú me pasaste 3, y yo le pasé 3 de las mías a Mayra."
        after: [{ name: tomas, text: "…" }]   # Opcional: globos al acertar
        hint: No tienes canal con Mayra. ¿Quién sí lo tiene?
      - id: r
        mode: receive                # El jugador toca Recibir y el motor prueba la ruta
        layout: { … }
        channels: [ … ]
        payment: { from: tia, to: tu, amount: 5 }
        routes:
          - { path: [tia, nodo, tu], hops: [5, 5], valid: false, fails_at: 2, text: "…todas las gotas están en tu punta. No cabe." }
        make_room:                   # Solo en `receive`: el jugador paga primero y hace hueco
          say: [{ name: tomas, text: "Manda tú primero…" }]
          payment: { from: tu, to: tomas, amount: 5 }
          path: [tu, nodo, tomas]    # El jugador la traza como en un nivel normal
          hops: [5, 5]
        retry:                       # Recibir otra vez, ya con hueco
          hops: [5, 5]
          text: "Ahora sí."
      - id: d
        mode: split                  # Pago dividido: no cabe entero por ninguna ruta
        layout: { tu: [2, 11], nodo: [2, 6], tomas: [2, 1], yosvany: [7, 1], mayra: [7, 6] }
        channels: [ … ]
        payment: { from: tu, to: yosvany, amount: 5 }
        routes:                      # Todas, con el pago entero; ninguna válida
          - { path: [tu, nodo, tomas, yosvany], hops: [5, 5, 5], valid: false, fails_at: 3, fits: 3, text: "…Por aquí caben 3, no 5." }
          - { path: [tu, nodo, mayra, yosvany], hops: [5, 5, 5], valid: false, fails_at: 2, fits: 2, text: "…Por aquí caben 2, no 5." }
        split:                       # Solo en `split`
          say: [{ name: tomas, text: "…la wallet parte el pago y lo manda por varios caminos." }]
          held: "Esas gotas esperan en el camino…"   # Tras mandar la primera parte
          full: "Por ahí ya no cabe más…"            # Si se traza una ruta sin sitio
          done: "Ya estaban las 5, y Yosvany las cobró todas a la vez…"  # Cuando llega todo
          hint: Toca Mandar para mandar lo que cabe…  # Opcional: pista tras el primer fallo (sustituye a `hint`)
    finish: { name: tomas, text: "…" }   # Opcional: globo final antes de Terminar
```

**El plano (pantalla vertical).** Fondo: papel cuadriculado blanco roto con líneas azul grisáceo muy claras; trazo de bolígrafo azul oscuro (tinta), como la página del capítulo 2. La zona del plano va entre la cabecera (`title`) y los botones; los globos de Tomás salen encima, abajo, sin tapar las casas del trazo en curso.

- **`layout`** (obligatorio en cada nivel; en esta lista, "raya" es el tubo de un canal visto en la rejilla): `[columna, fila]` de cada casa, enteros, columnas 0–8 y filas 0–12. Es el centro del círculo. Solo se dibujan las casas que salen en `layout`, y cada casa de un canal o del pago tiene que estar. El motor estira la caja de los centros de las casas al papel (cada eje por separado, con margen para los círculos y los nombres) y ningún tubo pasa del 75 % del alto: la rejilla da el orden y las proporciones, no los dp exactos, y todas las casas quedan enteras y con su nombre dentro del papel, estén en la columna o la fila que estén. **Plano limpio** (tercera vuelta, 9 de diciembre de 2026):
  - **Rayas rectas:** cada canal, horizontal o vertical, de 5 o 6 celdas. Una diagonal a 45° solo si no hay otra forma (y entonces mide al menos 4 celdas en cada eje).
  - **Siempre en el mismo sentido:** tu casa, abajo (fila 11). Lo que pagas sube o va a la derecha, tramo a tramo; lo que te llega baja hacia ti. Quien está fuera del barrio (la tía), arriba del todo.
  - **Pocas rayas por casa:** ninguna casa con más de 3, salvo la casa grande (`big`, el nodo), que puede tener 4; siempre con 90° o más entre rayas de la misma casa (con rayas rectas, 90° o 180°).
- **Casas:** círculo de 40 dp (`big`: 56 dp), trazo de 2 dp, fondo del papel; dentro, la seña (`kit/sign-<sign>`) o el icono (`icons/<icon>`); la del jugador, sin seña, con un punto relleno de tinta. **El nombre**, en letra a mano de 12 sp, debajo del círculo; si alguna raya sale hacia abajo (a menos de 40° de la vertical), encima; si también, al lado con más sitio. **Si no cabe en una línea** en el lado elegido (sin salirse del papel ni pisar otra casa), se parte en dos líneas (por un espacio). El jugador se nombra con `labels.you` (`{nombre}`), cortado a 10 caracteres con "…".
- **El tubo** de cada canal (desde el 10 de diciembre de 2026; geometría en el motor, `route_pipe.dart`): dos paredes paralelas de tinta, con el trazo del aro de las casas, de la boca de un círculo a la del otro, rectas, horizontales o verticales. Al tocar casas, las paredes del tramo trazado engordan.
- **Las gotas**, dentro del tubo, en **una sola fila** sobre su eje, una por unidad: forma de gota, punta arriba, rellena. Tamaño por nivel: `clamp(D × f, 9, 14)` dp, con D el diámetro de la casa y f según cuántos tubos tenga el nivel (0,36 con uno; 0,30 con dos o tres; 0,27 con cuatro o más). Paso entre gotas, 1,35 gotas (entre 1,15 y lo que haga falta para que las gotas de un tubo lleno ocupen entre el 35 % y el 65 % de su largo). El tubo, 1,6 gotas de ancho por dentro, sin pasar de 0,55 × D por fuera. Si en una pantalla muy pequeña no caben, el motor achica la gota (hasta 9 dp) y después las aprieta: **nunca barra**.
- **Las puntas.** Las gotas de cada dueño, **en su punta**, contadas desde la boca de su casa; entre los dos grupos, **el hueco**, de al menos dos pasos. Al pagar, el hueco se corre hacia la punta de quien mandó. En reposo no hay gotas sueltas: cada una está en una punta.
- **Las cifras.** Las dos de un tubo van **del mismo lado** del tubo, cada una **junto a la casa de su dueño**, en negrita, del color de sus gotas (con 0, en gris). Cuentan al pagar: restan al salir y suman al llegar. La unidad (`unit`) no se escribe en el plano.
- **Colores:** el agua es **azul**. Las gotas del jugador y su cifra, en el azul fuerte del agua de "Dos cubos"; las de los demás y sus cifras, en el mismo azul al 55 %. Sin un color por canal. **La ruta que funciona:** las paredes de cada tramo en **naranja** y un aro naranja en sus casas; las gotas siguen azules. **El tramo que falla:** tiembla y queda **gris**, con una franja gris rayada sobre el tubo y sus gotas en gris, hasta que se traza otra ruta.
- **Al pagar** (fiel a Lightning; revisado el 9 de diciembre de 2026):
  - **Hacia delante, tramo a tramo:** en cada tubo, las gotas de quien manda se deslizan al centro y se quedan **apartadas** (huecas, un poco más grandes, latiendo). El intermediario da un pulso y aparta **las suyas** en el tubo siguiente: no reenvía las mismas gotas.
  - **Al llegar** (la liquidación), del último tramo al primero y **un tubo cada vez:** pulso de quien cobra y sus apartadas pasan a su punta; pulso de la casa anterior y las del tubo anterior pasan a la suya, y así hasta quien paga.
  - **Si un tramo no puede:** tiembla y queda gris, y las apartadas vuelven del centro a la punta de quien las mandó, del último tramo al primero. **Nunca entran en la punta del intermediario.** Si ni el primer tramo aguanta, no se mueve nada.
  - El globo del pago (`text`) sale cuando acaba la secuencia. Al cambiar de nivel se redibuja todo.
  - **Rendimiento** (teléfonos de 2–3 GB): todo en un solo lienzo, con una sola animación por secuencia; sin sombras ni capas.
- **Gotas en camino** (solo en `split`): cada parte se queda **apartada en el centro** de sus tubos, huecas y latiendo (un ciclo de 1,6 s, a pocos fotogramas por segundo), entre las gotas de quien manda y las de quien recibe. Junto a quien cobra, una etiqueta de contorno discontinuo con lo que ya espera, "3 `of` 5", en un sitio fijo que no pise casas, nombres ni tubos. **Al completarse el total**, se liquida como arriba: tubo a tubo hacia atrás desde quien cobra, los dos caminos a la vez (el tramo común, una sola vez).

**Cómo se juega:**
- **Nivel normal** (`mode: pay`, por defecto): salen los `say`; el jugador toca casas desde `payment.from` hasta `payment.to` y toca **Pagar**. El motor busca la ruta tocada en `routes`: si es `valid`, las gotas cruzan tramo a tramo (`hops`), la ruta se ilumina en naranja y sale el globo `text`; después, `after` y **Siguiente**. Si no es válida, las gotas avanzan hasta el tramo `fails_at`, que se marca en gris, las apartadas **vuelven, del último tramo al primero, a la punta de quien las mandó en cada tubo**, sale `text` y la ruta se borra para volver a intentarlo.
- **Nivel `receive`:** el jugador toca **Recibir**; el motor prueba la única ruta escrita, que falla en `fails_at` (en el último tramo: no hay gotas en la otra punta de tu tubo, no hay hueco) con su `text`. Después, `make_room`: salen sus `say`, el jugador traza `path` y toca **Pagar**; las gotas pasan y en tu tubo quedan gotas en la otra punta. Al tocar **Recibir** otra vez, el pago cruza con `retry.hops` y sale `retry.text`.
- **Nivel `split` (pago dividido):**
  1. Salen los `say`. El jugador traza una ruta y toca **Pagar** con el importe entero ("Pagar 5 a Yosvany"). Como en un nivel normal, falla en `fails_at` (gris), las gotas vuelven y sale el `text` de esa ruta ("Por aquí caben 3").
  2. **Solo la primera vez**, salen los `split.say`. La ruta **no se borra**: el botón pasa de "Pagar 5 a Yosvany" a **`part` N** ("Mandar 3"), con un destello para que se note, y la pista pasa a ser `split.hint` (si existe). **N = min(lo que falta, gotas libres en la punta del que manda en cada tramo de la ruta)**; gotas libres = las de su punta menos las que ya salieron de ella y están en camino. `fits` solo se usa para el texto del fallo y para el lint.
  3. Al tocarlo, en cada tramo salen N gotas de la punta del que manda y **se quedan en camino**, apartadas en el centro del tubo (huecas). Junto a quien cobra, "N `of` total". La primera vez sale `split.held`. La ruta se borra; las gotas en camino se quedan.
  4. El jugador traza otra ruta. Si en ella cabe algo (N > 0, con la misma regla), el botón ya sale como **`part` N** y se repite el paso 3. Si no cabe nada (un tramo sin gotas libres), ese tramo parpadea en gris, sale `split.full` y la ruta se borra.
  5. **Cuando lo que está en camino llega al total**, quien cobra lo cobra **todo a la vez**: las gotas en camino pasan a la punta de quien recibe, tubo a tubo hacia atrás desde quien cobra, las rutas usadas se iluminan en naranja y sale `split.done`. Después, `after` y **Siguiente**.
  - Trazar una ruta antes de intentarlo entero: si en ella no cabe el total, también se ve primero el fallo del paso 1 (así se aprende dónde no cabe). Borrar la ruta (`clear`) no deshace lo que ya está en camino.
- **Comisiones** (solo con `fees`): el último tramo lleva `payment.amount`; cada tramo anterior lleva lo del siguiente más la comisión del intermediario que está entre los dos (en Lightning, quien paga pone la comisión encima y quien cobra recibe el importe entero). Con `fees`, al acertar sale además "`sent` N · `arrives` M · `fee` F". No se combina con `split` en el capítulo 4.
- No se pierde nunca. Las pistas, `hint` de cada nivel (globo tras unos 15 s sin pagar, o con "?"). **Con animaciones reducidas**, nada de lo anterior: las gotas cambian de punta de golpe, con las cifras finales, sin pulsos ni temblor (el tramo que falla sale ya en gris), y en `split` aparecen huecas en el centro del tubo sin moverse ni latir.

**Reglas que comprobará `lint-content`:**
- `labels` con `you`, `unit`, `pay`, `receive`, `clear`, `next` y `finish` (y `sent`, `arrives` y `fee` si algún nivel tiene `fees`; `part` y `of` si alguno tiene `mode: split`). `nodes`: ids únicos (minúsculas), exactamente uno con `player: true`, `name` en los demás; cada uno con `sign` o `icon` como mucho (aviso si falta `kit/sign-<sign>.webp` o `icons/<icon>.webp`); `big`, booleano. (`edge`, obsoleto desde el 10 de diciembre de 2026: con tubos ninguna casa va cortada por el borde; el lint da error si aparece.)
- `levels`: lista no vacía, ids únicos; cada nivel con `layout`, `channels` (cada uno con dos `nodes` distintos de la lista y `water` de esos dos, enteros desde 0; sin canales repetidos), `payment` (`from` y `to` de `nodes`, distintos; `amount` entero positivo), `routes` y `hint`. `fees` (opcional): ids de `nodes`, enteros desde 0. `mode`: `pay`, `receive` o `split`.
- **`layout`:** claves de `nodes`, valores `[columna, fila]` enteros (0–8 y 0–12), sin dos casas en el mismo punto; están todas las casas de `channels` y de `payment`. **Error** si dos casas unidas por un canal están a menos de 5 celdas (centro a centro), si una raya no es horizontal, vertical o diagonal a 45°, si una casa tiene más de 3 rayas (4 la casa `big`), si dos rayas de la misma casa forman menos de 90°, si dos rayas se cruzan o si una raya pasa a menos de 1 celda del centro de otra casa. **Aviso** si una raya es diagonal, si mide más de 6 celdas, si la casa del jugador no está en la fila 11, si algún tramo de una ruta que paga el jugador (`routes` con `from` el jugador y `make_room.path`) baja o va a la izquierda, o si las gotas de algún tubo irían apretadas en un teléfono de 360 × 640 dp: el lint coloca las casas como el motor en un papel de referencia de 340 × 410 dp y comprueba que, con la gota de 9 dp, quepan con las reglas o como tubo compacto (gotas que se tocan como mucho, hasta el 85 % del tubo y con el hueco de dos pasos).
- **Rutas:** cada `path` empieza en `from`, termina en `to`, no repite casas y cada par seguido tiene canal; **están todas** las rutas posibles por los canales del nivel. `hops` tiene un número por tramo y cuadra con `fees` (sin `fees`, todos iguales a `amount`). Con `valid: true`, en cada tramo la punta del que manda tiene al menos su `hops`; con `valid: false`, `fails_at` (1 = primer tramo) es **el primer** tramo donde no cabe. En `pay`, al menos una ruta válida.
- **`receive`:** `payment.to` es el jugador; ninguna ruta es válida; `make_room` y `retry` obligatorios (y solo aquí). `make_room.payment.from` es el jugador; su `path` es una ruta válida con el agua del nivel; aplicada, la ruta de `routes` aguanta con `retry.hops`.
- **`split`:** `payment.from` es el jugador; ninguna ruta es válida (no cabe entero por ninguna); sin `fees`; cada ruta lleva `fits`, igual a la menor cantidad de gotas en la punta del que manda a lo largo de su camino; `split` obligatorio (y solo aquí) con `say` (lista no vacía), `held`, `full` y `done`, y `hint` opcional. **El pago cabe partido, en cualquier orden:** el lint simula al jugador eligiendo rutas en todos los órdenes posibles, mandando cada vez N = min(lo que falta, gotas libres en la punta del que manda en cada tramo), y comprueba que siempre se llega a `amount` y nunca con más de 3 partes. Aviso si alguna ruta tiene `fits: 0`.
- Textos que pasan por género, términos prohibidos y placeholders: `labels`, `nodes[].name`, `title`, `say[].text`, `routes[].text`, `after[].text`, `make_room.say[].text`, `retry.text`, `split.say[].text`, `split.held`, `split.full`, `split.done`, `split.hint`, `finish.text` y `hint`.

**Exactitud del nivel `split`** (# REVISAR, simplificado a propósito): es un pago dividido (MPP). En la realidad la wallet elige sola las partes y los caminos y no ve las gotas de los canales de otros: prueba y aprende. Quien cobra no suelta el secreto hasta que han llegado todas las partes; si falta alguna, tras un plazo (un minuto o dos: BOLT 4 pide al menos 60 s; LND espera unos 120 s) las devuelve todas: o llega el pago entero, o nada. Las gotas en camino son sats apartados en cada tramo: siguen en el canal, apartados, y no son de nadie hasta que el pago se completa o vuelve.

### 12.10 `type: blackout` ("La cuadra a oscuras") — capítulo 5

> 9 de diciembre de 2026. Lo comprueba `lint-content`. Spec: `specs/05-the-blackout.md` §5.

Plano **"escena"**: un lugar en primera persona (en el capítulo 5, la cuadra de noche, IMG-003) que el motor oscurece casi del todo. El jugador mueve con el dedo **una linterna** (un círculo de luz blanca fría, **nunca naranja**: `CustomPainter` con degradado radial, sin desenfoque ni shaders) y toca lo que ilumina. Cada sitio tocable es una parada con sus pasos: globos, pensamientos, un pago sin conexión, un cobro. **Todo sin datos:** los pagos son de teléfono a teléfono con Marañón (§2.8).

```yaml
minigames:
  cuadra:
    type: blackout
    images:
      background: IMG-003                    # Formato de §8.0
      handover: 01-melting-money/IMG-007     # Fondo de la mini viñeta de entrega (§12.3.1), oscurecido
    torch: 140                               # Radio de la linterna, en dp
    mint: la-esquina                         # La mint de las fichas que se pagan
    labels:
      balance: En fichas                     # Arriba a la izquierda: "En fichas: 2 500 sats" (y la batería)
      bag: Tu jaba
      give: Dar                              # Botón del pago: "Dar 2 048" (también con importe exacto)
    intro: Sin luz, sin datos, y con la batería justa. Carbón y café, y a casa.   # Pensamiento al entrar
    lights:                                  # Lo que brilla solo (lo pinta el motor sobre la imagen)
      - { id: lampara, rect: [0.27, 0.38, 0.07, 0.08], color: cream }
      - { id: ventana-kiko, rect: [0.58, 0.37, 0.13, 0.06], color: cold, mint: la-esquina }
    spots:
      - id: yunior
        rect: [0.00, 0.50, 0.23, 0.33]       # Zona tocable: fracciones de la imagen [x, y, ancho, alto]
        name: Yunior                         # Opcional: nombre del globo
        sign: yunior                         # Opcional: su seña (globo y manos, §2.1.1)
        steps:
          - say: { name: yunior, text: "Un saquito, 1 000 sats en fichas." }
          - pay: { amount: 1000, give: 2048, tokens: [2048], thought: "¿2 048 por un saquito de 1 000?" }
          - receive: { tokens: [512, 32, 4], voucher: vale-vuelto, gets: carbon }   # El vuelto
          - think: Como Yosvany con los cuadernos.
      - id: mercy
        rect: [0.78, 0.42, 0.22, 0.18]
        name: Mercy
        sign: mercy
        after: yunior                        # Opcional: solo se juega después de esta parada
        not_yet: { name: mercy, text: "Trae carbón primero, que el fogón se me apaga." }   # Si se toca antes
        steps:
          - pay: { amount: 500, give: 512, tokens: [512], thought: La de 512 que me dio Yunior. }
          - receive: { tokens: [8, 4], gets: cafetera }
      - id: rolando
        rect: [0.23, 0.36, 0.19, 0.20]
        name: Rolando
        sign: rolando
        steps:
          - show: { name: Happy Pay, unit: HappyT, amount: 100, note: "1 HappyT = 1 dólar · Tu inversión se duplica cada mes" }   # La pantalla de su teléfono
          - choice:
              options:
                - { text: "¿Y quién te los guarda?", reply: { name: rolando, text: "Happy Pay. Una empresa grande." } }
                - { text: Qué bien., reply: { name: rolando, text: "Ya era hora de algo que no se derrita." } }
    required: [yunior, mercy]                # Paradas obligatorias; las demás son opcionales
    goal: [carbon, cafetera]                 # Objetos del kit que tienen que estar en la jaba
    end: [Comí caliente. Sin internet.]      # Pensamientos al terminar
    hints: [Mueve la luz con el dedo. Busca los sacos de carbón.]
```

**Pantalla (vertical):** el fondo oscurecido; la linterna, que sigue al dedo (arrastrar mueve la luz; tocar dentro de la luz un sitio lo activa); las `lights` brillan solas (`cream`: crema pálido; `cold`: blanco frío; **nunca ámbar ni naranja**); arriba a la izquierda, pequeño, `labels.balance` con las fichas del teléfono y la batería de la escena anterior; abajo, la tira `labels.bag` con los objetos de la jaba. Los globos salen desde el sitio de quien habla, con su nombre y su seña en miniatura; los pensamientos, en nube. **Con animaciones reducidas**, la máscara se aclara y los sitios se señalan con un contorno que respira (escala 1,00 → 1,04); el contorno sale siempre que la linterna pasa por encima de un sitio.

**Pasos de cada parada** (`steps`, en orden; cada paso es un mapa con **una** de estas claves):
- `say: {name, text}`: globo de esa persona (`name`: el `id` de una parada con `name`, o `tu` para el jugador, que sale como pensamiento). El globo lleva el nombre encima; el texto, sin raya. Avanza con un toque.
- `think: <texto>`: pensamiento del jugador.
- `pay: {amount, tokens, give, thought, gets}`: **pago sin conexión**. El teléfono sube desde abajo con Marañón (la escena, detrás y oscurecida) → **Enviar** › **Fichas** → `amount` (ya escrito) → "Sin conexión. Solo puedes dar fichas que ya tienes." y la lista "Tus fichas: …" con las de `tokens` marcadas (borde gris claro, nunca naranja). Si `tokens` suma `amount` (pago exacto), el botón "`labels.give` `amount`". Si no hay fichas para el importe exacto, lleva **`give`**: el motor dice "No tienes fichas para 500 exactos. Puedes dar 512.", sale `thought` (pensamiento, opcional) y el botón "`labels.give` 512"; `tokens` suma `give`. Debajo, el aviso fijo: "Quien las recibe no puede saber si ya se gastaron hasta tener datos." Al tocar el botón: QR grande → la entrega (`images.handover`: las manos del jugador según su género y las de quien cobra, con su teléfono, §12.3.1). Marañón **sugiere** las fichas (en ElCaju se eligen a mano: lo cuenta el manual). `gets` (opcional): objeto del kit que pasa a la jaba en la entrega.
- `receive: {tokens, voucher, gets}`: **cobro sin conexión**. La entrega al revés: las manos de la otra persona dan el vale (`voucher`, id de `maranon.vouchers`, en papel: pasa a la jaba con su QR) y `gets` (objeto del kit); su teléfono pasa `tokens` y Marañón (Recibir › Fichas, que el minijuego abre por el jugador), sin datos, dice "Guardada. Sin datos no se puede saber si ya se gastó." `tokens`, `voucher` y `gets`: al menos uno. Las fichas recibidas se pueden dar en una parada posterior sin canjearlas (el protocolo lo permite; ElCaju no: lo cuenta el manual).
- `show: {mint | name, unit, amount, note}`: el teléfono de esa persona, con una pantalla dibujada por el motor. Con `mint`, su pantalla de Marañón ("100,00 USD · La Esquina"); con `name` (texto simple), la de otra app que no está en el teléfono del jugador ("100,00 HappyT · Happy Pay"), con el logo que describa la spec del capítulo (lo dibuja el motor; nunca naranja). `note` (opcional, texto de pantalla): una línea pequeña debajo ("Tu inversión se duplica cada mes"). Solo para mirar: el motor **no** lleva su saldo como una wallet.
- `choice: {options: [{text, reply}]}`: botones; `reply` (opcional), un globo `{name, text}`. Todas las opciones valen; se sigue con el paso siguiente.

**Orden entre paradas (`after`, `not_yet`)** — 9 de diciembre de 2026: `after: <id de parada>` (opcional) hace que la parada solo se juegue cuando la otra ya está hecha. Si se toca antes, sale el globo `not_yet` (`{name, text}`, obligatorio con `after`) y la parada sigue sin hacer. En el capítulo 5, Mercy va después de Yunior: la ficha de 512 con la que se paga el café llega en el vuelto de Yunior; antes, solo se podría dar la de 2 048.

**Cómo termina:** cuando las paradas de `required` están hechas y los objetos de `goal` están en la jaba, salen los pensamientos de `end` y el minijuego termina. Las paradas opcionales se pueden visitar antes; cada parada se juega **una vez** (después, al tocarla, su último globo). No se pierde nunca y no hay cronómetro: **la linterna no gasta batería por tiempo**.

**Pistas:** `hints`, por niveles (globo tras unos 15 s sin progreso o con "?"; cada vez la siguiente; al llegar a la última, se repite).

**Notas para el motor:** si se cierra la app a mitad, se retoma al principio del minijuego con las mismas fichas. Versión mínima viable: sin máscara (imagen oscurecida y sitios con contorno), sin paradas opcionales, entrega sin animación.

**Reglas que comprobará `lint-content`:**
- `images.background` obligatorio y `images.handover` opcional (formato de §8.0); `torch` entero positivo; `mint` de `maranon.mints`; `labels` con `balance`, `bag` y `give`; `intro` (texto de pantalla); `hints`, lista no vacía.
- `lights`: ids únicos; `rect` con cuatro números de 0 a 1 (y `x + ancho` y `y + alto` ≤ 1); `color` `cream` o `cold`; `mint` opcional, de `maranon.mints`.
- `spots`: ids únicos (minúsculas, distintos de `tu`); `rect` como en `lights` (aviso si dos `rect` de `spots` se solapan); `after`, id de otra parada (no ella misma, sin ciclos), y entonces `not_yet` obligatorio, con `name` como `say.name`; `name` texto simple y `sign` en minúsculas y guiones, opcionales (aviso si falta `kit/sign-<sign>.webp`); `steps` lista no vacía; cada paso con una sola clave permitida. `say.name` es `tu` o el id de una parada con `name`.
- **Las fichas cuadran** (el lint lleva la cuenta, empezando por las fichas que hay al empezar la escena, de `mint_tokens` y de los minijuegos anteriores): cada ficha es potencia de 2; las de `pay.tokens` están en el teléfono en ese momento; sin `give`, suman `amount`; con `give`, **no** hay subconjunto de las fichas del teléfono que sume `amount`, `give` es la suma más pequeña de un subconjunto que pasa de `amount`, y `tokens` suma `give`. `receive.tokens` se suman al teléfono. Las paradas opcionales no pueden pagar ni cobrar (así las fichas no dependen del orden); el lint suma las de `required` en el orden en que aparecen, que debe respetar `after`. **Error** si dos paradas obligatorias que pagan o cobran pueden jugarse en otro orden (ninguna lleva `after` de la otra) y en ese orden no cuadra un `give` (sale un subconjunto exacto) o faltan fichas.
- `gets` y `goal`: ids del kit (aviso si no existe `kit/<id>.webp`); cada objeto de `goal` sale de algún `gets` de una parada de `required`. `voucher`, de `maranon.vouchers`. `show` lleva `mint` (de `maranon.mints`) o `name` (texto simple), no los dos; con `mint`, `show.unit` es una de sus `units`; con `name`, `unit` es `sat`, `usd` o un texto simple (la moneda de esa app, como "HappyT").
- `required`: ids de `spots`, no vacía.
- Textos que pasan por género, términos prohibidos y placeholders: `labels`, `intro`, `name`, `say.text`, `think`, `pay.thought`, `choice.options[].text`, `reply.text`, `not_yet.text`, `show.note`, `end` y `hints`.
- La escena `minigame` que lo usa va con `network: offline` (aviso si antes en el capítulo la última línea `network` es `online`).

### 12.11 `type: vouchers` ("Los vales") — capítulo 5

> 9 de diciembre de 2026. Lo comprueba `lint-content`. Spec: `specs/05-the-blackout.md` §6.

Plano **"mesa"** (cenital, de día): canjear un vale con datos, ver cómo a otra persona no le vale el suyo, y decidir cuánto dejar en fichas. Las manos del jugador según su género; las de los vecinos (`seats`), con su seña y su teléfono (`kit/telefono-vecino`). Tu teléfono (el del jugador, con Marañón dentro, dibujado por el motor) y los vales de `table` (`kit/vale`, con su QR y su cifra) delante de tus manos. **El naranja no sale**: las fichas y los vales son grises.

```yaml
minigames:
  vales:
    type: vouchers
    images:
      background: IMG-005           # Opcional (formato de §8.0). Sin ella: kit/mesa-noche aclarada
    mint: la-esquina
    labels:
      balance: En fichas
    seats:                          # Vecinos alrededor de la mesa, en orden (arriba y a los lados)
      - { id: mercy, name: Mercy, sign: mercy }
      - { id: yunior, name: Yunior, sign: yunior }
    table: [vale-vuelto]            # Vales delante de tus manos
    steps:
      - think: Todo el mundo canjeando a la vez.
      - scan: { voucher: vale-vuelto, check: [32, 4, 8, 4] }
      - other_scan: { seat: mercy, voucher: vale-yunior }
      - if: "aviso_mercy == 1"
        say: { name: mercy, text: "Y tú me avisaste. Lo leí tarde." }
      - pass: { from: yunior, to: mercy, amount: 500 }
      - ask:
          thought: "¿Por qué no le valió a Mercy?"
          options: [{ text: "Quien llevó primero el QR a la mint, cobró.", correct: true }, { text: "La mint se equivocó." }]
          wrong: { name: yunior, text: "El papel no es el dinero: el QR sí." }
      - keep:
          thought: Si mañana sigue el apagón, ¿cuánto dejo en fichas?
          balance: 1000
          options:
            - { text: "Todo, por si acaso.", amount: 1000, reply: { name: yunior, text: "…" } }
            - { text: "Lo del pan: 500.", amount: 500, correct: true, reply: { name: yunior, text: "Eso hago yo." } }
      - choice: { options: [{ text: Tú sabrás. }] }
      - finish: true
    hints: { scan: Toca el vale para escanearlo., ask: …, keep: …, choice: …, finish: Toca Terminar. }
```

**Pasos** (en orden; cada paso, un mapa con **una** de estas claves, más `if` opcional):
- `think`, `say` y `choice`: como en §12.10 (`say.name`: `tu` o un id de `seats`).
- `scan: {voucher, check}`: espera un toque en el vale. Tu teléfono lo escanea: "Comprobando con La Esquina…" (≈ 1 s, interfaz) → "500 sats canjeados." y las fichas de `maranon.vouchers[].tokens` entran en el teléfono. `check` (opcional): fichas que ya estaban en el teléfono, recibidas sin conexión, que Marañón canjea a la vez, **sin otro mensaje** (la pantalla dice solo "500 sats canjeados."; como el vale, se cambian por fichas nuevas, NUT-03). El vale se arruga (`kit/vale-arrugado`) y se aparta. Canjear cambia el vale por fichas nuevas que solo conoce tu wallet: ya nadie con una foto del vale puede cobrarlo.
- `other_scan: {seat, voucher}`: el teléfono de ese vecino escanea ese vale; si el vale tiene `spent_by_other: true`, su pantalla dice "Esta ficha ya se gastó." (motor). Avanza con un toque.
- `pass: {from, to, amount}`: un vecino le pasa fichas a otro, de teléfono a teléfono (animación breve entre sus sitios). No toca las fichas del jugador.
- `ask: {thought, options, wrong}`: pregunta como pensamiento, con botones; **una sola** opción `correct: true`; fallo: el globo `wrong` (`{name, text}`) y se vuelve a elegir.
- `keep: {thought, balance, options}`: el motor dibuja tres montones de fichas sobre la mesa y la pregunta (pensamiento). Cada opción con `text`, `amount` (fichas que dejarías) y `reply` (`{name, text}`); **una sola** `correct: true`. Con la correcta sale su `reply` y se sigue; con otra, su `reply` y se vuelve a elegir. `balance`: las fichas del teléfono en ese momento (el lint lo comprueba). **No mueve fichas:** pasar el resto a la wallet va después, en el teléfono (`melt`, §6).
- `finish: true`: espera **Terminar**. Es el último paso.
- `if`: como en las líneas (§3). Si es falso, el paso se salta.

**Reglas que comprobará `lint-content`:**
- `mint` de `maranon.mints`; `labels.balance`; `seats` con ids únicos (minúsculas, distintos de `tu`), `name` y `sign` (aviso si falta `kit/sign-<sign>.webp`); `table`, ids de `maranon.vouchers`; `images.background` opcional (formato de §8.0).
- Cada paso con una sola clave permitida (más `if`); un `finish` y es el último. `scan.voucher` está en `table`; `other_scan.seat` y `pass.from`/`pass.to` son de `seats`; `other_scan.voucher` existe; `check`, fichas que están en el teléfono. `keep.balance` es igual a las fichas del teléfono en ese paso; `keep.options[].amount` entre 0 y `balance`.
- `hints`: mapa con una pista por cada tipo de paso que espera al jugador (`scan`, `ask`, `keep`, `choice`, `finish`).
- La escena `minigame` que lo usa va con `network: online`.
- Textos que pasan por género, términos prohibidos y placeholders: `labels`, `seats[].name`, `think`, `say.text`, `ask.thought`, `options[].text`, `wrong.text`, `keep.thought`, `reply.text` y `hints`.

### 12.11.1 Vista `envelope` de `type: vouchers` ("El sobre") — capítulo 5

> 10 de diciembre de 2026 (decidido por la persona; spec `specs/05-the-blackout.md` §17).

La firma a ciegas y el cuaderno de la mint, con un sobre forrado de papel carbón. El jugador **se lo imagina** tras los mensajes de Faro: no toca Marañón ni sus fichas. Plano **"mesa"** (cenital): arriba, **la ventanilla de la caseta** con **la mano del banquero** (gris, sin seña; **nunca su cara**; no es un personaje del canon) que sujeta el sello, y su **cuaderno**; abajo, las manos del jugador según su género; a un lado, los `seats` (Yunior). **Sin naranja.** El papel carbón, negro azulado. El secreto del papelito y las líneas del cuaderno son **garabatos ilegibles** que dibuja el motor (sin letras ni números reales); la cifra del sello (`amount`) la pinta el motor.

```yaml
minigames:
  sobre:
    type: vouchers
    view: envelope                  # Esta vista. Sin `view`, la mesa de §12.11
    mint: la-esquina                # De maranon.mints (solo para el lint; no mueve fichas)
    amount: 512                     # Valor de la ficha: potencia de 2. El motor pinta la cifra del sello
    images:
      background: IMG-005           # Opcional (§8.0). Sin ella: kit/mesa-noche aclarada
      kit:                          # Piezas del kit (ids de app/assets/images/kit/)
        slip: tarjeta-anuncio       # El papelito
        envelope: sobre             # El sobre (abierto, con el forro de carbón; el motor lo cierra)
        stamp: sello-estrella       # El sello (sin marca: la cifra la pinta el motor)
        book: cuaderno-abierto      # El cuaderno del banquero
        booth: caseta               # La ventanilla de la caseta
        photo: telefono-vecino      # El teléfono con la foto del papelito
    labels:                         # Textos del motor al cobrar (avisos del banquero) y el botón final
      paid: "Sello del banquero: 512. No estaba en el cuaderno. Pagado: 512 sats."
      spent: Ya está en el cuaderno. Ya se cobró.
      forged: Este sello no es del banquero. No se cobra.
      finish: Terminar
    seats:
      - { id: yunior, name: Yunior, sign: yunior }
    steps:
      - think: A ver si lo entiendo.
      - write: { think: "Mi secreto. Al azar: en el teléfono, lo hace la wallet sola." }
      - seal: { think: Cerrado. Por dentro, el papel carbón. }
      - stamp: { think: Pido una ficha de 512. }
      - ask: { thought: …, options: [ … ], wrong: { name: tu, text: … } }
      - open: { think: [ …, … ] }
      - give: { to: yunior, say: { name: yunior, text: "…" } }
      - redeem: { by: yunior, result: paid, think: … }
      - redeem: { by: other, photo: true, result: spent, think: … }
      - redeem: { by: other, forged: true, result: forged, think: … }
      - finish: true
    hints: { write: …, seal: …, stamp: …, ask: …, open: …, give: …, redeem: …, finish: … }
```

**Campos de la vista** (además de `type`, `mint`, `images.background`, `seats` y `hints` de §12.11): `view: envelope`; `amount`; `images.kit` (`slip`, `envelope`, `stamp`, `book`, `booth`, `photo`); `labels` con `paid`, `spent`, `forged` y `finish` (en lugar de `balance`). **No lleva `table`** ni `labels.balance`.

**Objetos tocables** (`hotspots`, opcional; 10 de diciembre de 2026): una lista como la de §8.5 (`quote`, `rect`, `kit`, `label`, `thought`). `rect` va en fracciones del **lienzo de la mesa** (360 × 640). Se pueden tocar durante todo el minijuego, en cualquier paso. Un toque en el objeto abre la placa de la cita y, al cerrarla, el minijuego sigue en el mismo paso: no cuenta como fallo ni como acierto, no es destino de ningún arrastre y no pide pista.

```yaml
    hotspots:
      - quote: marti-conocer
        rect: [0.80, 0.01, 0.09, 0.05]   # En la pared de la caseta, detrás del banquero
        kit: cuadrito-pared
```

**Pasos** (en orden; cada uno, un mapa con **una** clave, más `if` opcional):
- `think`, `say`, `ask` y `finish`: como en §12.11. En `ask.wrong`, `name: tu` se dibuja como **pensamiento** del jugador.
- `quote: <id>`: **obsoleto** (10 de diciembre de 2026). Dibujaba la placa de una cita y esperaba un toque; ahora la cita va en `hotspots` (arriba). Ningún guion lo lleva.
- `write: {think}`: espera un toque en el papelito. Las manos escriben (`hands-jugador-<g>-escribe`) y el motor dibuja un garabato. Luego `think`.
- `seal: {think}`: espera arrastrar el papelito al sobre abierto (o dos toques: papelito y sobre). El sobre se cierra.
- `stamp: {think}`: espera arrastrar el sobre a la ventanilla. Junto al sobre sale "`amount` sats" y entra; la mano del banquero baja el sello y deja la marca de `amount` **por fuera**. Luego `think`.
- `open: {think}`: espera un toque en el sobre (`hands-jugador-<g>-tira`). Se rasga: sale el papelito con el garabato **y el sello de `amount` en gris carbón**; el sobre se arruga y se aparta. `think`, texto o lista.
- `give: {to, say}`: espera arrastrar el papelito a las manos de `to` (un id de `seats`; entrega, §12.3.1). Luego `say` (opcional).
- `redeem: {by, result, photo, forged, think}`: un cobro en la ventanilla; espera un toque en lo que se lleva. `by`: un id de `seats` (sus manos llevan el papelito) u `other` (una **mano anónima** gris, sin seña). `photo: true`: lo que se lleva es una **foto** del papelito en un teléfono (`images.kit.photo`). `forged: true`: un papelito con un **sello falso** dibujado a mano por el motor (torcido, borde irregular, la cifra mal hecha). El banquero **primero verifica su sello** (el motor superpone su sello al del papelito: coinciden o no) y **después mira su cuaderno** (pasa una página; si no está, apunta una línea; si está, la marca). `result`: `paid` (coincide y no estaba: aviso `labels.paid`), `spent` (coincide y ya estaba: `labels.spent`) o `forged` (no coincide: `labels.forged`, sin mirar el cuaderno). Luego `think`.

**Accesibilidad:** cada arrastre se puede hacer con dos toques (pieza y destino). **La foto y el sello falso no se distinguen solo por el color:** la foto va dentro de un teléfono (marco y esquinas redondeadas, el sello cortado por el borde); el sello falso, con el borde irregular y torcido. Todas las piezas llevan etiqueta para el lector de pantalla (`Semantics`): "Papelito con tu secreto", "Sobre cerrado", "Sobre sellado: 512", "Ventanilla de la caseta", "Cuaderno del banquero", "Foto del papelito", "Papelito con un sello falso". Con animaciones reducidas, el sello y el rasgado son cortes.

**Notas para el motor:** si se cierra la app a mitad, se retoma al principio. Versión mínima viable: con toques en lugar de arrastres, sin la animación del sello y sin el `redeem` con `forged`.

**Reglas que comprobará `lint-content`:**
- `view` solo `envelope` (o ausente); con `envelope`: `amount` entero potencia de 2; `images.kit` con las seis claves y cada id con su `kit/<id>.webp` (aviso si falta); `labels` con `paid`, `spent`, `forged` y `finish`; sin `table`.
- Pasos permitidos: `think`, `say`, `ask`, `write`, `seal`, `stamp`, `open`, `give`, `redeem`, `finish`. (`quote` se admitió el 10 de diciembre de 2026 y quedó obsoleto el mismo día: propuesta, error con "usa `hotspots`".) `write`, `seal`, `stamp` y `open`, una vez cada uno y en ese orden, antes de cualquier `give` o `redeem`; `finish`, el último.
- `give.to` y `redeem.by` (salvo `other`) son ids de `seats`; `say.name` es `tu` o un id de `seats`.
- `redeem`: el primero sin `forged` lleva `result: paid`; los siguientes sin `forged` (la copia o la foto del mismo papelito), `result: spent`; con `forged: true`, siempre `result: forged`. `photo` y `forged` no van juntos.
- `ask`: una sola opción `correct: true`.
- `hints`: una pista por cada tipo de paso que espera al jugador (`write`, `seal`, `stamp`, `ask`, `open`, `give`, `redeem`, `finish`).
- La escena `minigame` que la usa va con `network: online` (como §12.11).
- Textos que pasan por género, términos prohibidos y placeholders: `labels`, `seats[].name`, `think` (también en `write`, `seal`, `stamp`, `open`, `redeem`), `say.text`, `ask.thought`, `options[].text`, `wrong.text` y `hints`.

### 12.12 `type: escrow` ("La lata con candado") — capítulo 6

> 9 de diciembre de 2026. Lo comprueba `lint-content` (9 dic 2026). Spec: `specs/06-the-plaza.md` §5.

Plano **"mesa"** (cenital, de día): la garantía con una lata con candado. Tus manos abajo (según tu género) con los frijoles; arriba, el sitio de `side: there` (Rolando) con sus billetes, al otro lado de **una raya de tiza** (la pinta el motor, con `labels.here` y `labels.there`); a un lado, el sitio de `side: key` (Mayra) con la llave. En medio, de tu lado, la lata y el candado (`images.kit`). **El naranja:** solo cuando la lata se abre hacia el otro lado y los frijoles le llegan (brillo tenue). Es su propia metáfora: ningún texto dice que los frijoles sean como los de otro capítulo.

```yaml
minigames:
  lata:
    type: escrow
    images:
      background: 05-the-blackout/IMG-005      # Opcional (formato de §8.0)
      kit: { closed: lata-cerrada, open: lata-abierta, lock: candado, unlocked: candado-abierto, key: llave }
    labels: { here: Aquí, there: Santiago, lock: Bloquear, release: Liberar }
    seats:
      - { id: rolando, name: Rolando, sign: rolando, side: there }
      - { id: mayra, name: Mayra, sign: mayra, side: key }
    goods: { item: frijol, count: 5 }          # Delante de ti
    money: { item: billete, seat: rolando }     # Delante de `there`
    steps:
      - say: { name: mayra, text: "…" }
      - choose: { options: [{ text: …, play: money_crosses, reply: { name: mayra, text: "…" } }, …] }
      - lock: true
      - pay_fiat: { from: rolando }
      - ask: { options: [{ text: Contarlos, correct: true, reply: { name: tu, text: Todos. } }, { text: …, wrong: [ … ] }] }
      - release: { to: rolando }
      - reset: { goods: 5, lock: true }
      - cancel: true
      - finish: true
    hints: { choose: …, lock: …, ask: …, release: …, finish: … }
```

**Pasos** (en orden; cada paso, un mapa con **una** de estas claves, más `if` opcional):
- `say: {name, text}`: globo de `tu` (el jugador, que habla en la mesa) o de un id de `seats`, con el nombre encima y el texto sin raya. `think: <texto>`: nube del jugador.
- `choose: {options}`: botones donde **todas las opciones siguen** (no hay correcta). Cada opción: `text`, `reply` (`{name, text}`) y `play` opcional: `money_crosses` (los billetes cruzan la raya y vuelven solos) o `goods_cross` (los frijoles cruzan y vuelven).
- `ask: {options, hint}`: botones con **una sola** `correct: true` y su `reply`; las demás llevan `wrong` (lista de `{name, text}`) y se vuelve a elegir. `hint` (opcional, también en `choose`): la pista de **ese** paso; manda sobre `hints.ask` (o `hints.choose`). Útil cuando hay dos `ask` con preguntas distintas.
- **La llave es siempre del sitio `key`** (en el capítulo 6, Mayra, que en la mesa hace de mediadora; solo es el ejemplo de la mesa: en Mostrón la llave es del nodo, que no es suyo, decisión de la persona del 9 de diciembre de 2026): está junto a **su** mano desde el principio, y es **su** mano (pulsera de cuentas, `hands-mayra-*`, la de girar la llave) la que cierra el candado, abre hacia el otro lado y abre hacia ti. Nunca la toca otra mano. La lata no se abre sola.
- `lock: true`: con `goods` delante de ti, espera el botón `labels.lock`: los frijoles entran en la lata, el sitio `key` cierra el candado y se queda la llave. Dentro de un `reset`, lo hace sin botón.
- `pay_fiat: {from}`: los billetes de ese sitio cruzan la raya **directos a tu mano** (no pasan por la lata). Avanza con un toque.
- `release: {to}`: espera el botón `labels.release`: la mano del sitio `key` gira la llave y la lata se abre del lado de `to`; los frijoles le llegan con el brillo naranja.
- `reset: {goods, lock}`: los mismos frijoles (`goods`) regresan a la lata y vuelven a tu lado; con `lock: true`, el sitio `key` los cierra de nuevo en la lata.
- `cancel: true`: la mano del sitio `key` gira la llave hacia ti: los frijoles de la lata vuelven a tu lado.
- `finish: true`: espera **Terminar**. Es el último paso.

**Reglas que comprobará `lint-content`:** `labels` con `here`, `there`, `lock` y `release`; `seats` con ids únicos (minúsculas, distintos de `tu`), `name`, `sign` (aviso si falta `kit/sign-<sign>.webp`) y `side` (`there` o `key`, uno de cada); `goods.item` y `money.item` del kit (aviso si falta el `.webp`; con `goods.item: frijol` valen también `frijol-1.webp`, `frijol-2.webp` y `frijol-3.webp`); `images.kit` con las cinco piezas (aviso si falta alguna). Pasos: una sola clave permitida (más `if`); `release` y `cancel` solo con la lata cerrada y llena; `lock` solo con frijoles delante de ti; los contadores cuadran (los frijoles solo salen de la lata hacia uno de los dos). Un `finish` y es el último. `choose` sin `correct`; `ask` con una sola `correct`. `hints` con una pista por cada tipo de paso que espera al jugador (`choose`, `ask`, `lock`, `release`, `finish`). Textos que pasan por género, términos y placeholders: `labels`, `seats[].name`, `say.text`, `think`, `options[].text`, `reply.text`, `wrong[].text` y `hints`.

### 12.13 `type: dispute` ("Las pruebas") — capítulo 6

> 9 de diciembre de 2026. Lo comprueba `lint-content` (9 dic 2026). Spec: `specs/06-the-plaza.md` §6.

Plano **"teléfono"**: Mostrón › **Chat** › **Disputas**, con la interfaz del motor. Es **un chat aparte entre el jugador y el árbitro** (avatar: una balanza gris del motor); la otra parte tiene el suyo y no se ve.

**Árbitro con nombre (`arbiter`, opcional):** `arbiter: {name, sign}` en el bloque del minijuego: la cabecera y los globos de `name: arbitro` muestran ese nombre y su seña en lugar de la balanza. **El capítulo 6 no lo usa** (decisión de la persona, 9 de diciembre de 2026): el árbitro es un desconocido del nodo, anónimo, con la balanza y de usted; Mayra es una usuaria más. Sin `arbiter`, el árbitro es anónimo.

```yaml
minigames:
  pruebas:
    type: dispute
    trade: venta1                    # Una orden de `mostron.my_orders` en disputa
    labels: { header: "Disputa · …", waiting: Esperando a que se asigne un árbitro., taken: Un árbitro ha tomado tu disputa., attach: Adjuntar }
    steps:
      - wait_arbiter: true
      - say: { name: arbitro, text: … }
      - share_key: { title: …, body: …, confirm: Compartir, shared: …, refuse: { name: tu, thought: true, text: … } }   # NUEVO
      - attach: { options: [{ id: movimientos, text: …, correct: true }, { id: …, text: …, wrong: { name: arbitro, text: … } }] }
      - think: …
      - write: { text: … }
      - result: cancel
      - finish: true
    hints: { share_key: …, attach: …, write: …, finish: … }
```

**Pasos:**
- `wait_arbiter: true`: `labels.waiting` (≈ 1 s de interfaz, sin poder escribir) y después `labels.taken`.
- `say: {name: arbitro, text}`: globo del árbitro (corto; de usted si es anónimo; con `arbiter`, con la voz de esa persona). `think: <texto>`: nube del jugador.
- `attach: {options}`: la hoja **Adjuntar** con las opciones; **una sola** `correct: true` (se adjunta: en el chat sale su miniatura, dibujada por el motor). Las demás llevan `wrong`: `{name: arbitro, text}` (respuesta del árbitro) o `{name: tu, thought: true, text}` (el jugador se frena), y se vuelve a elegir. **Ninguna opción adjunta las palabras de la semilla:** si una opción las menciona, su `wrong` es un pensamiento del jugador.
- `share_key: {title, body, confirm, shared, refuse}` (**NUEVO**, 10 de diciembre de 2026; spec `specs/06-the-plaza.md` §6.2, paso 1b; en el motor y en `lint-content` desde el 10 de diciembre de 2026): **compartir la clave del chat** de la operación con el árbitro, como en Mostro. **A la derecha de la cabecera** del chat de la disputa hay un **botón con una llave** (icono del motor; el botón de la clave) que solo se ve **después** de `wait_arbiter` (antes no hay árbitro a quien dársela). Mientras el paso espera, el motor lo resalta. Al tocarlo, una hoja de confirmación con `title`, `body` y dos botones: **Cancelar** (texto del motor) y `confirm`. Con **Cancelar**: `refuse` (`{name: tu, thought: true, text}`, un pensamiento del jugador) y se vuelve a esperar el botón. Con `confirm`: en el chat sale, del lado del jugador, una tarjeta con el icono de la llave y `shared` (sin cifras ni letras de ninguna clave), el botón se queda **verde** (el verde lima de Mostrón) y su texto accesible pasa a `shared`; el paso termina. Se puede volver a tocar después y no pasa nada (en Mostro se reenvía). En el juego, la conversación entre el jugador y la contraparte que el árbitro lee es el chat de esa operación en Mostrón; el motor no la muestra aquí. Es opcional en el minijuego (no todos lo usan), pero si está, va antes del `attach`.
- `write: {text}`: el mensaje del jugador al árbitro, con autocompletado; se envía con un toque.
- `result: cancel | settle`: el árbitro decide. `cancel`: la operación pasa a `canceled-by-admin` ("Cancelada por el árbitro", "Disputa resuelta a tu favor.", "Tus sats siguen en tu wallet."); el pago retenido pasa a `naranjita.hold.canceled` y vuelve a estar disponible. `settle`: `settled-by-admin`, los sats van a quien compra. **La orden no vuelve al libro.**
- `finish: true`: espera **Terminar**. Es el último paso.

**Reglas que comprobará `lint-content`:** `trade` es un id de `mostron.my_orders`, y antes en el capítulo hay una línea `counterpart_marks: dispute` de esa orden; la escena `minigame` va justo después. `labels` con las cuatro claves. Un solo `result` y un solo `finish` (el último). `attach` con una sola `correct`. **Error** si un texto del minijuego pide las palabras de la semilla en boca del árbitro (aviso, para revisión humana, si aparece "palabras" en un `say` del árbitro). `hints` con `attach`, `write` y `finish`. Textos que pasan por género, términos y placeholders: `labels`, `say.text`, `think`, `options[].text`, `wrong.text`, `write.text` y `hints`.

**Reglas para `share_key`** (las comprueba `lint-content` desde el 10 de diciembre de 2026): como mucho un `share_key`, después de `wait_arbiter` y antes de `attach`; las cinco claves `title`, `body`, `confirm`, `shared` y `refuse`; `refuse` es `{name: tu, thought: true, text}`; con `share_key`, `hints` lleva también la pista `share_key`. **Error** si `title`, `body` o `shared` mencionan las palabras de la semilla (la clave del chat no es la semilla). Textos que pasan por género, términos y placeholders: `title`, `body`, `confirm`, `shared`, `refuse.text` y `hints.share_key`.

### 12.14 `type: hooks` ("Los anzuelos") — capítulo 7 (NUEVO)

> 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §5. Pendiente en `lint-content` y en el motor.

Plano **"teléfono"**: se juega **sobre el chat de verdad**, con la interfaz de la mensajería. Los mensajes del Agente ya están en el chat (líneas del guion); el minijuego los parte en **trozos** que se pueden tocar. Una ronda por escena `minigame`; en el capítulo 7, cuatro.

```yaml
minigames:
  anzuelos-daylin:
    type: hooks
    chat: { app: teveotodus, name: Daylin }           # La conversación sobre la que se juega
    labels: { intro: Marca los anzuelos., next: Seguir, compare: Abre el comprobante y compáralo con tu Historial., choose: "¿Qué haces?" }
    need: 2                                           # Anzuelos mínimos para seguir
    innocent: Eso es normal. Un estafador también saluda.   # Al tocar un trozo inocente
    messages:
      - line: s1-manana/d2                            # Una línea del guion: <escena>/<línea>
        spans:
          - { text: "Hace un rato te transferí 2 500 CUP por error. ", plain: true }   # No se toca
          - { text: "Me equivoqué en un número.", hook: doesnt_add_up, why: "…" }
          - { text: " Era para mi hermana.", plain: true }
    reached: Antes de devolver nada, miro mi banco.   # Pensamiento al llegar a `need`
    compare: { receipt: s1-manana/d3, card: […], time: …, op: …, name: …, same: …, done: …, exit: … }
    choices:
      - { text: Devolvérselos, think: "…", set: { devolver_tentado: 1 } }
      - { text: "…", correct: true, set: { daylin_respuesta: 1 } }
    mark_agent: Daylin
    hints: { mark: [ "…", "…" ], compare: …, choose: … }
```

**1. Marcar.** Arriba, una franja con `labels.intro`. Los mensajes de `messages` quedan partidos en sus `spans`, con un subrayado de puntos discreto en los que se pueden tocar.
- **`spans`**: unidos en orden, dan **exactamente** el `text` de la línea (con un bloque `m`/`f`/`n`, el `text` del trozo también puede serlo, y se compara variante a variante).
- **Trozo con `hook`**: al tocarlo, un aro de tinta lo rodea y sale **un anzuelo pequeño** con su etiqueta (texto del motor) y, debajo, `why` si lo hay (opcional, corto). `think` (opcional): un pensamiento del jugador al marcarlo. Las etiquetas: `rush` **Prisa** · `impersonates` **Se hace pasar por alguien** · `asks_payment` **Te pide pagar** · `asks_words` **Te pide tus palabras** · `link_or_file` **Enlace o archivo** · `promises_gift` **Promete regalos o ganancias** · `blocks_check` **No quiere que compruebes** · `knows_your_story` **Sabe lo que contaste** · `doesnt_add_up` **No cuadra**.
- **Trozo sin `hook`**: al tocarlo, `reply` si lo tiene o, si no, `innocent`. Sin penalización.
- **`plain: true`**: texto de unión, que no se toca.
- Con `need` anzuelos marcados aparece `labels.next`; se pueden marcar más. Al tocarlo, `reached` (pensamiento, opcional).
- **La franja de arriba en todas las etapas** (NUEVO, 10 de diciembre de 2026): se ve desde el primer momento con la instrucción de la etapa. En Marcar, `labels.intro` con el contador y `labels.next`; en Comparar, **`labels.compare`** (opcional, solo con `compare`); en Decidir, **`labels.choose`** (opcional). Sin ellas, el motor pone su texto ("Abre el comprobante y compáralo con tu Historial.", "¿Qué haces?"). Así el jugador nunca se queda sin saber qué hacer antes de que salga la pista.

**2. Comparar** (`compare`, opcional; ronda 1). El jugador abre la foto del comprobante (`receipt`, la línea con `receipt` y `compare: true`, §2.15) y toca **Comparar con mi Historial**. La pantalla se parte en dos: **arriba, el comprobante**; **abajo, el Historial de TuZona** (`tuzona.movements`), con la tarjeta del jugador completa en la cabecera (*"Tu tarjeta: 0000 0000 0000 4821"*) y la hora del teléfono en la barra. El jugador toca en el comprobante:
- la **tarjeta de destino**: el motor resalta los dígitos que no coinciden con la de la cabecera; después, los pensamientos de `card` (texto o lista);
- la **hora** (la del teléfono + `time_offset_min`): `time`;
- el **No.Operación**: `op`;
- el **nombre de origen**: `name` (opcional);
- el **importe, el banco o la fecha**: `same`.
Con tarjeta, hora y número tocados: `done`. Al cerrar la vista: `exit`. Todos son pensamientos del jugador.

**3. Decidir.** `choices`: botones. Una opción **sin** `correct` muestra `think` (pensamiento, texto o lista), aplica su `set` y se vuelve a elegir. Una con **`browse: <url>`** abre esa página en Balsa (§2.10): los pensamientos salen de sus `fields.think` al tocar una casilla; Balsa se cierra, aplica `set` y se vuelve a elegir. Una con **`correct: true`** aplica su `set` y **termina** la ronda: lo que pasa después lo cuenta el guion, con `if` sobre esas variables (en el capítulo 7, `daylin_respuesta` y `pregunta_tia`). El texto de la opción no se envía como mensaje.

**4. Marcar al Agente.** Al terminar, el contacto `mark_agent` (el `name` de un contacto o el `from` de un `forwarded`) queda con el anzuelo (§2.16).

**Notas para el motor:** sin cronómetro ni cuenta atrás. Sin derrota. Si se cierra la app a mitad, se retoma al principio de la ronda. Accesibilidad: cada trozo tocable es un botón con su texto; el anzuelo marcado se anuncia con su etiqueta.

**Reglas que comprobará `lint-content`:** `chat.app` es una mensajería; cada `messages[].line` existe, es anterior a la escena del minijuego y tiene `text`; los `spans` unidos dan su `text` (por variante); cada `hook` es una de las nueve etiquetas; `plain` y `hook` no van juntos; `need` ≥ 1 y ≤ el número de trozos con `hook`; `choices` con al menos una `correct: true`, y las que no lo son llevan `think` o `browse`; `browse` es una `url` de `phone.web.pages` con `fields`; `compare.receipt` es una línea con `receipt.compare: true`; `mark_agent` es un contacto o el `from` de un `forwarded`; `hints` con `mark` (lista) y `choose`, y `compare` si hay `compare`. `labels` con `intro` y `next`; `labels.compare` y `labels.choose` opcionales, y `labels.compare` solo si hay `compare` (NUEVO). Textos que pasan por género, términos y placeholders: `labels`, `innocent`, `spans[].why`, `spans[].reply`, `spans[].think`, `reached`, todo `compare`, `choices[].text`, `choices[].think` y `hints`. **Agentes:** las líneas de `messages` son de `speaker: agent`.

### 12.15 `type: apk_check` ("El sello") — capítulo 7 (NUEVO)

> 10 de diciembre de 2026. Spec: `specs/07-the-hook.md` §6. Pendiente en `lint-content` y en el motor.

Plano **"teléfono"**: el archivo recibido (§2.12), el instalador del sistema, Apklisto, Balsa (§2.10) y el **teléfono de pruebas** de quien guía. Quien guía habla en globos con su seña, abajo, sin nombre delante (el motor lo pinta). **El juego nunca instala el archivo** en el teléfono del jugador.

```yaml
minigames:
  sello:
    type: apk_check
    guide: { id: pedrito, name: Pedrito, sign: kiko }
    file: { name: Mostrón.apk, size: 41 MB, origin: bluetooth, from: Yosvany, publisher: null, seal: KDMEJCLN }
    official: { page: mostron.kvola/descargas }       # Una página de phone.web con un bloque `seal`
    store_app: mostron                                # La ficha de Apklisto con `website`
    test_phone:
      app_name: Mostrón
      requests:
        - { id: camera, text: "¿Permitir que Mostrón acceda a la cámara?" }
        - { id: sms, text: "¿Permitir que Mostrón lea tus SMS?", odd: true }
      normal: Esa sí puede necesitarla.
    need: 2                                           # Peticiones raras que hay que marcar
    steps: [ … ]
    hints: { open_file: …, try_install: …, … }
```

**Pantallas del motor:**
- **Detalles del archivo**: icono genérico de paquete, `file.name`, `file.size`, **De dónde viene** (*"Bluetooth · teléfono de Yosvany"*), **Publicado por** (`publisher`; con `null`, *"(no consta)"*), **Sello** (`file.seal`) y los botones **Instalar** y **Borrar**. (Simplificación: Android no calcula la huella de un archivo; lo cuenta el manual.)
- **El aviso de apps desconocidas**: *"Por tu seguridad, tu teléfono no puede instalar apps desconocidas de esta fuente."* · **Ajustes** / **Cancelar**. **Ajustes no activa nada.** No hay lista de permisos antes de instalar (como Android desde la versión 6).
- **Comparar sellos**: las dos filas, una encima de otra (la del archivo y la oficial).
- **El teléfono de pruebas**: una hoja con el marco de **otro teléfono**, más viejo y gastado (que no se confunda con el del jugador), con las peticiones de `test_phone.requests` una detrás de otra (diálogos tipo Android, sin copiar su diseño). El jugador **marca** las raras (no contesta Permitir ni No permitir).

**Pasos** (en orden; cada uno, un mapa con **una** clave):
- `say: {name, text}`: globo de quien guía (`name` = `guide.id`). `think: <texto>`: nube del jugador.
- `open_file: true`: espera que toque el archivo; se abre **Detalles del archivo**.
- `try_install: {settings, settings_set, cancel}`: espera **Instalar**; sale el aviso. Con **Ajustes**: los globos de `settings`, aplica `settings_set` y vuelve a Detalles. Con **Cancelar**: los de `cancel`. Los dos siguen al paso siguiente.
- `tap: {field: publisher | origin | seal}`: espera un toque en esa fila de Detalles.
- `ask: {options}`: como en `escrow` (§12.12): una sola `correct: true` con su `reply` opcional; las demás con `wrong` (lista de `{name, text}` o `{name: tu, thought: true, text}`) y `set` opcional, y se vuelve a elegir.
- `open_site: {url}`: espera que vaya a Apklisto, busque `store_app`, abra su ficha y toque **Sitio web**; Balsa se abre en `url` (la `website` de la ficha).
- `tap_bar: {url}`: espera que toque la barra de Balsa y vea la dirección entera.
- `open_page: {url}`: espera que llegue a esa página (por un `link`).
- `compare_seals: {options}`: con `official.page` abierta, espera **Comparar** junto al sello oficial; salen las dos filas y las opciones (como `ask`).
- `delete_file: true`: espera **Borrar** en Detalles y la confirmación (*"¿Borrar Mostrón.apk?"* · Cancelar / Borrar). El archivo desaparece.
- `test_phone: true`: el teléfono de pruebas. Al tocar una petición con `odd: true`, se marca; con otra, `test_phone.normal`. Sigue con `need` marcadas.
- `finish: true`: espera **Terminar**. Es el último paso.

**Reglas que comprobará `lint-content`:** `guide` con `id`, `name` y `sign` (aviso si falta `kit/sign-<sign>.webp`); `file.seal` y el `seal` de la página `official.page` tienen 8 letras de `A` a `P` y **son distintos** (aviso si no empiezan igual: la lección es que se compara entero); `official.page` existe en `phone.web.pages` y tiene un bloque `seal`; `store_app` está en `phone.store` con `website`; las peticiones con `odd: true` son al menos `need`; pasos con una sola clave; `delete_file` antes de `test_phone`; un `finish` y es el último; ninguna opción instala el archivo; `hints` con una pista por cada tipo de paso que espera al jugador. Textos que pasan por género, términos y placeholders: `say.text`, `think`, `options[].text`, `reply.text`, `wrong[].text`, `settings`, `cancel`, `test_phone.requests[].text`, `test_phone.normal` y `hints`.

## 13. Entre capítulos (`inherit`)

Desde el capítulo 1, cada capítulo **continúa** el anterior: el teléfono, la wallet y algunas variables llegan como quedaron.

```yaml
chapter: 1
id: el-dinero-que-se-derrite
title: Lo que no alcanza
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
  - **Naranjita**: versión instalada, semilla, dirección, saldo y movimientos (y, desde la 1.3, sus canales; desde la 1.4, la **dirección Lightning** elegida, §2.5);
  - **Marañón** (capítulo 5): versión, mints añadidas, fichas y el estado de cada mint (una mint caída con `mint_down` sigue caída);
  - la prueba que se dejó para luego en Ajustes, si quedó pendiente.
  - tras `new_phone` (§2.6), el teléfono nuevo: sus apps, sus mensajes y su Naranjita.
- **Capítulo jugado suelto** (sin el anterior): las apps son las de `phone.installed`, Naranjita no está instalada (salvo que el bloque `naranjita` traiga `fallback`, §2.5: entonces el motor la instala en la 1.0 con ese movimiento confirmado; capítulo 2), y la conversación de cada personaje (por ejemplo, Faro en Susurro, con su nombre) se crea al llegar su primer mensaje.
- **Se hereda también, desde el capítulo 7 (NUEVO):** `pin_set` (§2.14), los contactos bloqueados y el anzuelo de los Agentes marcados (§2.16), y lo que haya en Disputas de Mostrón.
- **No se hereda:** los datos (`network`, §2.7: cada capítulo empieza con datos), las páginas de Balsa que declara cada guion (§2.10; las del catálogo común no se heredan: valen en todos los capítulos desde el suyo, §2.10.1), el objetivo (empieza oculto), el momento del indicador (cada capítulo lo pone con `salary:`), `clock` y `battery` (los de la primera escena `phone`) y las variables que no estén en `inherit` (por ejemplo, `derrotas`).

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
- Placeholders desconocidos (los permitidos son los de la tabla "Placeholders", al final). `{fichas}` solo en un capítulo con bloque `maranon` y `{hueco}` solo con bloque `naranjita`.
- **Dominios del juego** (10 de diciembre de 2026; `tone.md`): todo enlace, dominio y dirección Lightning (`nombre@dominio`) que aparezca en **cualquier texto o campo del guion**, de cualquier personaje (no solo de `speaker: agent`), incluidos `from`, `forwarded`, `link`, `url`, las páginas del navegador y los textos de los minijuegos, debe terminar en `.kvola`. Error si no. No cuentan las extensiones de archivo (`.apk`) ni las abreviaturas (`EE.UU.`).
- Términos de `forbidden-terms.yaml` con `severity: error` **en los guiones**.
- Semillas con palabras fuera de la lista BIP-39 en inglés o con un checksum no válido.

**Campos ampliados (Prólogo):**
- `kind` admite `setup` y `quiz`; `app` admite `lockscreen`, `teveotodus` y `susurro`.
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
- **`phone`:** si existe, es un mapa con `installed` (lista de apps válidas, sin repetir, sin `lockscreen` ni `home`), `store` opcional (lista de `{app, text}` con `publisher` opcional, con app válida que no esté en `installed`) y `chats` opcional (claves `teveotodus` o `susurro`; cada chat con `name` y `preview`).
- Los textos de `phone.store[].text`, `phone.store[].publisher`, `phone.chats.*[].name`, `phone.chats.*[].preview` y `phone.chats.*[].sender` son texto simple y pasan por la comprobación de términos prohibidos y placeholders.
- `keep` ya no existe: es error ("Susurro ya no borra mensajes").

**Grupos y transferencias** (8 de diciembre de 2026):
- **`sender`:** admitido en `phone.chats.*[]` y en líneas. Texto simple. En líneas, solo con `from`.
- **`transfer`:** solo en escenas `phone` con `app: tuzona`; es un mapa con `to`, `amount` y `note` (más `card`, `card_error` y `friends`, opcionales: ver abajo); `to` y `note`, texto simple; `amount`, entero positivo. Aviso si una escena tiene `transfer` y ninguna línea con `await: pay`, o al revés (una escena `tuzona` con `await: pay` sin `transfer`).

**Tarjeta, amigos y pistas** (8 de diciembre de 2026):
- **`transfer`** admite además `card`, `card_error` y `friends` (todos opcionales), sin otras claves (más las de `order` del capítulo 6, abajo).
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
- **`await`:** admite `copy_address`, `paste` y `send`. `copy_address` solo donde la app en pantalla puede ser `naranjita`; `paste` solo donde puede ser una mensajería (`teveotodus`, `susurro`) y después de un `copy_address` en el capítulo; `send` solo después de un `paste` en la misma escena. Ninguna de las tres lleva `text`.
- **`receive`** (línea): entero positivo. **`confirm`** (línea): `true`; error si no hay un `receive` antes en el capítulo. Las dos se añaden a `LINE_ACTIONS`. Error si el capítulo usa cualquiera y no tiene bloque `naranjita`.
- **Escenas que no se pueden saltar:** aviso si una escena con `await: {install: …}`, `receive` o `confirm` no lleva `skippable: false` (saltarla no instala ni recibe, §2.5).
- **`minigames`:** mapa `id → minijuego` con `type` `barter` o `auction` (§12.4; `press` se retiró y es error). El `minigame` de cada escena existe en el bloque. Aviso si un minijuego no lo usa ninguna escena. Una escena `minigame` no lleva `lines`, `app`, `clock`, `battery`, `hud` ni `overlays`.
  - `barter`: `labels`, `items` (ids únicos; `label` y `divisible` booleano), `start` (ids de `items`, enteros positivos), `goal` (id de `items`), `neighbors` (ids únicos; `name`, `has`, `wants` con `item` de `items` y `qty` entero positivo; `ask`, `refuse` y `accept` obligatorios; `too_few` y `too_many` solo si `wants.item` es divisible; `offer` con `text`, `thought`, `accept` y `decline`), `dead_end` (`text` y `button`) y `hints` (lista no vacía). **El `goal` se puede alcanzar:** desde `start`, una cadena de cambios lleva a él (búsqueda simple, cada vecino una vez).
  - `auction`: las reglas de §12.4 ("Reglas que comprueba `lint-content`").
  - Todos los textos (`intro`, `labels`, `label`, `one`, `many`, `name`, `ask`, `refuse`, `accept`, `too_few`, `too_many`, `offer.*`, `dead_end.*`, `hints`, `title`, `say`, `predict.text`, `options[].text`, `prices.text`, `verdict.*`, `market.text`) pasan por las comprobaciones de género, términos prohibidos y placeholders.

**Capítulo 2** (9 de diciembre de 2026). Lo comprueba `lint-content`.
- **`phone.store[]` de una app instalada:** se admite una app que está en `phone.installed` si lleva `version` (es una actualización, §2.1). Error si no lleva `version`.
- **`await: {update: <app>}`:** la app está en `phone.store` con `version` y en `phone.installed` (o se heredaría del capítulo anterior). Solo va donde la app en pantalla puede ser `apklisto`: la inicial de la escena, abierta antes con `await: {app: apklisto}` **o con un banner `notify: apklisto` + `await: notification`** antes en la escena. Añadir `update` a `AWAIT_KEYED`. Tras ella, la app cuenta como instalada para `await: {app: …}`.
- **Bloque `naranjita`:** admite `version`, `whats_new`, `chain` y `fallback`, sin otras claves. `whats_new`: texto de pantalla (pasa por género, términos y placeholders); obligatorio si `version` no es "1.0". `chain`: mapa con solo `confirmations`, entero positivo. `fallback`: mapa con solo `receive`, entero positivo.
- **`await` `tx_details`, `view_block` y `find_tx`:** añadir a `AWAIT_SIMPLE` y a `AWAIT_NO_TEXT`. Solo donde la app en pantalla puede ser `naranjita`, y solo con `naranjita.version` ≥ "1.1". `view_block` después de un `tx_details` y `find_tx` después de un `view_block`, en el capítulo.
- **`block`** (línea): entero positivo. Añadir a `LINE_ACTIONS`. Solo con `naranjita.version` ≥ "1.1" y si hay un movimiento confirmado (un `confirm` antes en el capítulo, o `naranjita.fallback`, o Naranjita heredada).
- **Escenas que no se pueden saltar:** aviso si una escena con `await: {update: …}` o `block` no lleva `skippable: false`.
- **`minigames`:** `type` admite `ledger` (§12.5) y `dice` (§12.6), con sus reglas ("Reglas que comprobará `lint-content`" de cada uno).

**Capítulo 1, minijuegos rehechos** (9 de diciembre de 2026). Lo comprueba `lint-content`:
- **`phone.contacts`:** lista de `{name, sign}`; `name` texto simple sin repetir; `sign` en minúsculas y guiones. Aviso si no existe `app/assets/images/kit/sign-<sign>.webp`.
- **`photo`** (línea): id en minúsculas y guiones; aviso si no existe `app/assets/images/kit/<photo>.webp`. Solo en líneas con `speaker` y `text`, que no sean pensamientos. `surface` (opcional): `hule`, `mesa` o `losa`, y solo con `photo`.
- **`barter` con `view`:** `view` vale `cards` (por defecto) o `chat`. Con `view: chat`, `hints` es una lista no vacía de `{item, text}` (`item` de `items`, sin repetir; `text`, lista no vacía de textos) y cada vecino admite `done` (texto de pantalla, opcional). Con `view: chat`: `app` (una mensajería: `teveotodus` o `susurro`), `group` (texto simple), `handover` con `image` (formato de §8.0) y `labels` con `counter`, `bag`, `ask`, `ask_message`, `offer`, `offer_title`, `how_many`, `send` y `close` (sin `wants`); sin `intro`. Cada `neighbors[].name` está en `phone.contacts` (aviso si no). Aviso si un `items[].id` no tiene `app/assets/images/kit/<id>.webp`. Las demás reglas de `barter` (§12.3 y "Capítulo 1") siguen igual, también la búsqueda de que el `goal` se puede alcanzar.
- **`await: {barter: <id>}`:** el id es un minijuego `barter` con `view: chat`; solo donde la app en pantalla puede ser su `app`. Un minijuego `view: chat` no lo usa ninguna escena `minigame` (error si una lo usa) y se cuenta como usado por esta línea. Aviso si la escena no lleva `skippable: false` (saltarla no da el pollo).
- **`auction` con `view`:** `view` vale `cards` (por defecto) o `rope`. Con `view: rope`, cada opción de `predict` lleva `rope` (`down`, `same` o `up`, sin repetir); `images.stall` opcional (formato de §8.0). `auction.remember` (en cualquier vista, pero solo se dibuja en `rope`): `bidder` de `bidders`, `amount` entero positivo menor que el `price` de ese paso y `text`, que pasa por género, términos y placeholders. Las demás reglas de §12.4 no cambian.

**Capítulo 3** (9 de diciembre de 2026). Lo comprueba `lint-content`.
- **`effect: crack`:** solo en líneas de escenas `phone`. Aviso si la escena sigue con más líneas después.
- **`new_phone`** (línea): mapa con `installed` (lista de apps válidas, sin repetir, sin `lockscreen` ni `home`) y `look` (`old`). Una sola vez por capítulo. Añadir a `LINE_ACTIONS`. Aviso si la escena no lleva `skippable: false`. Después de ella, el conjunto de apps instaladas es el de `installed` (más las que se instalen después): `await: {app: X}` con otra X da el aviso de siempre.
- **`phone.store` con `new_phone`:** si el capítulo usa `new_phone`, se admite en `store` una app de `phone.installed` sin `version`, y `await: {install: X}` vale para ella después del `new_phone`.
- **Bloque `naranjita`:** admite además `verify_words` (entero de 1 a 12; obligatorio con `version` "1.2" o mayor) y `thoughts` (mapa con `later`, `restore_without_words` y `create_while_restoring`, opcionales; textos de pantalla que pasan por género, términos y placeholders). `fallback` admite `version` (`"1.0"` o `"1.1"`).
- **`await` `create_wallet`, `wipe_wallet` y `restore_wallet`:** añadir a `AWAIT_SIMPLE` y a `AWAIT_NO_TEXT`. Solo donde la app en pantalla puede ser `naranjita` y con `naranjita.version` ≥ "1.2". `wipe_wallet` después de un `create_wallet` en el capítulo (o con una 1.2 heredada); `restore_wallet` después de un `wipe_wallet`. Aviso si la escena no lleva `skippable: false`.
- **`seed_word`** (línea): entero de 1 a 12; solo con `speaker: player`, sin `text` ni `thought`, en una escena de mensajería; con `from` se admite sin `text`. Solo con `naranjita.version` ≥ "1.2" y después de un `create_wallet` en el capítulo. Añadir a `LINE_ACTIONS`. **Aviso siempre**, para que una persona revise que solo sale en una rama de error.
- **`phone.contacts[]`:** admite `icon` en lugar de `sign` (uno de los dos, no ambos); error si no existe `app/assets/icons/<icon>.webp`.
- **`minigames`:** `type` admite `backup` (§12.7), con sus reglas.

**Capítulo 4** (9 de diciembre de 2026; rehecho el mismo día). Lo comprueba `lint-content`.
- **Bloque `naranjita`:** admite `lightning` (mapa con `peer`, obligatorio, y `no_room` y `fee_note`, opcionales; `peer` texto simple, los otros textos de pantalla; obligatorio con `version` "1.3" o mayor; error con una versión menor). `fallback.version` admite `"1.2"`; `fallback.verified` (booleano) solo con `fallback.version` "1.2" o mayor.
- **`await` `{open_channel: {suggest: {amount}, fees: {low, normal, high}, expect, thoughts}}`** (añadir a `AWAIT_KEYED`): `suggest.amount` entero positivo, no mayor que el saldo en la cadena (`fallback.receive`, `receive` confirmados o Naranjita heredada); `fees`, tres enteros positivos crecientes, menores que `amount`; `expect` uno de `low`, `normal`, `high`; `other_amount` texto de pantalla opcional; `thoughts` con esas claves, opcionales, textos de pantalla. Solo donde la app puede ser `naranjita`, con `naranjita.version` ≥ "1.3". Aviso si no hay una línea `block` después en el capítulo (el canal se quedaría pendiente).
- **`receive_ln`** y **`receive_ln_fail`** (líneas): enteros positivos, iguales al `suggest.amount` del último `create_invoice` antes en el capítulo (un `receive_ln` puede cobrar la misma factura que antes tuvo un `receive_ln_fail`; dos `receive_ln` seguidos sobre la misma factura, error: se paga una vez). Añadir a `LINE_ACTIONS`. Solo con `naranjita.version` ≥ "1.3". **El lint lleva la cuenta del cubo** (canal = importe − comisión `expect` de `open_channel`, todo de tu lado; `pay_invoice` resta `amount` + `fee` de tu lado; `receive_ln` suma): `receive_ln` debe caber en "Puedes recibir" y `receive_ln_fail` **no** debe caber; `pay_invoice` debe caber en "Puedes enviar". Error si se usan antes del `block` que confirma el canal.
- **`invoice`** (línea): mapa con `amount` (entero positivo), `note` y `from` (texto simple, pasan por términos y placeholders), `fee` (entero desde 0) y `screen` o `screen_corners` opcionales, como en `voucher` (los dos a la vez, error; `screen` que se sale de la imagen, error). Solo en líneas con `speaker` y `text`, que no sean pensamientos. Solo con `naranjita.version` ≥ "1.3".
- **`await` `{create_invoice: {suggest: {amount, note}, other_amount}}`** (añadir a `AWAIT_KEYED`; `suggest.amount` entero positivo, `suggest.note` texto simple, `other_amount` texto de pantalla opcional) y **`scan`, `pay_invoice` y `ln_details`** (añadir a `AWAIT_SIMPLE` y a `AWAIT_NO_TEXT`): solo donde la app en pantalla puede ser `naranjita` y con `naranjita.version` ≥ "1.3". `scan` después de una línea con `invoice`; `pay_invoice` después de un `scan`; `ln_details` después de un `pay_invoice`, en el capítulo. Aviso si la escena con `open_channel`, `create_invoice`, `scan`, `pay_invoice`, `receive_ln` o `receive_ln_fail` no lleva `skippable: false`.
- **`paste`:** vale también después de un `create_invoice` en el capítulo. Donde la app puede ser una mensajería, aunque el último mensaje de esa app sea de una conversación de `from`.
- **`block`:** se admite en líneas de escenas `comic`. Con la 1.3 no cambia la regla (hace falta un movimiento confirmado: un `confirm`, `fallback` o Naranjita heredada).
- **`minigames`:** `type` admite `channel` (§12.8) y `route` (§12.9), con sus reglas. También (9 de diciembre de 2026), en `route`, `layout` en cada nivel con sus reglas de distancia, ángulo y cruce, `mode: split` (`split`, `routes[].fits` y la simulación del pago partido) y `labels.part` y `labels.of`.
- **Rediseño de "Dos cubos" (9 de diciembre de 2026, tras jugarlo):** en `type: channel`, `labels.coins` (obligatorio), `hints.pick` (obligatorio) y el paso `water` (`{sizes, pick, wrong}`, uno solo, entre `open` y el primer `pay`; `sizes` de 3 a 5 enteros positivos crecientes; `pick` en `sizes` e igual a `open.amount`; `wrong` pasa por género, términos y placeholders).

**Capítulo 5** (9 de diciembre de 2026). Lo comprueba `lint-content` (desde el 9 de diciembre de 2026).
- **`APPS`:** añadir `maranon` y quitar `cashu` (ningún guion lo usaba). Vale en `app`, `await: {app: …}`, `await: {install: …}`, `notify` y `phone.store`.
- **`network`** (línea): `offline` u `online`. Añadir a `LINE_ACTIONS`. Alterna: error si dos líneas `network` seguidas en el capítulo tienen el mismo valor, o si la primera es `online` (el capítulo empieza con datos). Error si una acción que necesita datos (`install`, `update`, `add_mint`, `mint_tokens`, `melt_quote`, `melt`, `paste_invoice`, `pay_invoice`, `scan`, `create_invoice`, `open_channel`) o una línea `receive_ln`, `receive_ln_fail` o con `notify` de una mensajería que no sea del jugador va mientras el último `network` es `offline`. Error si `try_pay` va con `online`. Aviso si una escena con `network` se puede saltar y además lleva `set`.
- **Bloque `maranon`:** mapa con `version` (texto), `mints` y `vouchers` (opcional), sin otras claves. Obligatorio si algo usa `maranon`. Cada mint: `id` (minúsculas y guiones, único), `name` (texto simple), `url` (error si el dominio no termina en `.kvola`) y `units` (lista no vacía de `sat` y `usd`). Cada vale: `id` único, `amount` entero positivo, `mint` de `mints`, `spent_by_other` booleano y `tokens` opcional (potencias de 2 que suman `amount`). Si `phone.store` ofrece `maranon` con `version`, coinciden. **Error si aparece algo con forma de token real** (`cashuA` o `cashuB` seguido de más de 20 caracteres) en cualquier texto o campo del guion.
- **`naranjita.fallback`:** `version` admite `"1.3"`; `channel` (entero positivo) solo con `version` `"1.3"` o mayor; con `channel`, `receive` es opcional. Un canal heredado (capítulo anterior con `open_channel`) o de `fallback.channel` cuenta como canal abierto para `pay_invoice` y `receive_ln`, y la cuenta del cubo empieza en `channel` de tu lado.
- **`mint_down`** (línea): id de `maranon.mints`; después de algún `mint_tokens` de esa mint. Añadir a `LINE_ACTIONS`. Después, error si un `add_mint`, `mint_tokens`, `melt_quote` o `melt` de esa mint, o un minijuego con esa `mint`, va más adelante. Aviso si la escena no lleva `skippable: false`.
- **`mint_link`** (línea): id de `maranon.mints`; solo en líneas con `speaker` y `text` de una mensajería (con `from` o de un personaje). **`voucher`** (línea): con `photo`, un id de `maranon.vouchers`; en una escena `comic`, un mapa `{id, screen}` o `{id, screen_corners}` (opcionales; los dos a la vez, error; `screen`, cuatro números de 0 a 1 dentro de la imagen; `screen_corners`, ocho números de 0 a 1 que forman un cuadrilátero convexo en el sentido de las agujas del reloj desde arriba a la izquierda). Solo en líneas con `speaker` y `text`, que no sean pensamientos.
- **`await`:** añadir `try_pay` y `paste_invoice` a `AWAIT_SIMPLE` y a `AWAIT_NO_TEXT`; `add_mint`, `mint_tokens`, `melt_quote` y `melt` a `AWAIT_KEYED` (sin `text`). `try_pay` y `paste_invoice`, donde la app puede ser `naranjita` y con `naranjita.version` ≥ "1.3"; `paste_invoice` después de un `mint_tokens`. `add_mint`: id de `maranon.mints`, después de `install: maranon` (o Marañón heredada), donde la app puede ser una mensajería o `maranon`; aviso si no hay antes en el capítulo una línea con `mint_link` de esa mint. `mint_tokens`: después de `add_mint` de su `mint`, donde la app puede ser `maranon`; `suggest.amount` entero positivo; `tokens` potencias de 2 que suman `suggest.amount`; `fee` entero desde 0; `note` texto simple; `other_amount` texto de pantalla opcional. `melt_quote`: `amount` y `fee` enteros, `fee` < `amount`. `melt`: `amount` + `fee` = la suma de `tokens`, que están en Marañón; `amount` igual al `suggest.amount` del último `create_invoice`; `fee` igual al del último `melt_quote` y `amount + fee` igual a su `amount`; la siguiente línea con efecto en Naranjita es `receive_ln` con `amount`. Aviso si la escena no lleva `skippable: false`.
- **`pay_invoice`:** vale también después de un `paste_invoice`; resta del cubo `suggest.amount` + `fee` del `mint_tokens`, que debe caber en "Puedes enviar".
- **`minigames`:** `type` admite `blackout` (§12.10) y `vouchers` (§12.11), con sus reglas. El lint lleva la cuenta de las fichas del jugador de un extremo a otro del capítulo (`mint_tokens`, `pay`, `receive`, `scan`, `melt`).
- **`phone.contacts`:** sin cambios (Pedrito usa `sign: kiko`).

**Capítulo 6** (9 de diciembre de 2026). Lo comprueba `lint-content` (9 dic 2026).
- **`APPS`:** `mostron` sustituye a `mostro` (ya hecho en el lint). Vale en `app`, `await: {app: …}`, `await: {install: …}`, `notify` y `phone.store`.
- **Bloque `mostron`** (§2.9): obligatorio si algo usa `mostron`. Claves `version`, `node`, `fee_pct`, `price` (`usd_btc` entero, `date` texto), `welcome` (lista de textos de pantalla), `node_note`, `node_picker` (opcional; 10 de diciembre de 2026; reglas en §2.9.1; si hay `node_picker`, el capítulo tiene exactamente un `await: {choose_node: …}` y apunta al nodo de `mostron.node`; si hay `choose_node`, hay `node_picker`), `lock_note` (opcional), `locked_thoughts` (opcional: `cancel`, `dispute`), `orders` y `my_orders`; sin otras (`my_card` ya no: es `tuzona.my_card`). `taker`: `alias` y `rating`, sin `card` (desde el 10 de diciembre de 2026, también `reviews` y `since_months`: ver "Capítulo 6, E6b"). `cancel_set`: como `set`, con variables de `state`. Las reglas de cada orden de §2.9.1 (ids únicos entre las dos listas; `fixed_sats` **o** `premium` con `min` < `max`; reputación **o** `new: true`; `cup` con un valor por cada mes de `salary.moments` sin sufijo; `takeable: false` con `refuse`; `takeable: true` con `alias` y `card`). **Tarjetas** (`card`, `receipt.card`, `receipt.from_card`, `tuzona_outgoing.to_card`, `tuzona.my_card`, y `transfer.card` en todos los capítulos): 16 cifras en grupos de 4, que **no pasen Luhn** y que **empiecen por `0000 0000 0000`**; aviso si dos tarjetas distintas del capítulo acaban en las mismas cuatro cifras. **Móviles** (`mobile`, opcional donde se admite): 8 cifras que empiezan por `00`. Aviso si `cup` no cuadra con `price.usd_btc`, la tasa del momento y la prima (redondeo a la decena).
- **Bloque `tuzona`** (§2.3.1): `loading` (entero 1–5), `my_card`, `my_bank` y `movements` (cada uno con `day` `ayer`/`hoy`, `time` "H:MM" de 0 a 23, `amount` entero distinto de 0, `label` texto simple y `op` de 11 caracteres alfanuméricos; `my_mobile` ya no existe: error). **`transfer.order`**: id de una orden con `cup`; excluye `amount` y `to`; exige `card`, `bank` y `op` (11 caracteres alfanuméricos, que no esté en `tuzona.movements`); `mobile`, opcional. **`transfer.amount_error`**: texto simple, opcional; error si está sin `order`; pasa por términos prohibidos y placeholders. **`transfer.note`**: error si contiene "sats", "sat" o "bitcoin" (en cualquier capítulo).
- **Líneas nuevas** (añadir a `LINE_ACTIONS`): `trade` (id de orden de `mostron`; solo después de su `take_order` o su `counterpart_marks: take`; con `speaker: counterpart` o `player`, solo desde que la operación está `active`), `counterpart_marks` (`take` en `my_orders`; `lock` y `release` en `orders` tomadas; `fiat_sent` y `dispute` en `my_orders`, después de `lock`; en ese orden), `receipt` (solo con `speaker: counterpart`, `trade` y `text`; `card`, `bank`, `from_name` (texto simple), `from_card`, `time_offset_min` y `op`, todos obligatorios; `time_offset_min` entero ≥ 1; `card` distinta de `my_card`; `op` que no está en `tuzona.movements`: **el comprobante no coincide con ningún movimiento en al menos dos campos**), `tuzona_income` (`order` con `cup` y `op`; sin otras claves), `tuzona_outgoing` (`order` con `cup`, `to_card`, `bank`, `note`, `op` y `mobile` opcional) y `aside` (§7.3).
- **`await`** (añadir): `open_order`, `take_order` y `create_order` a `AWAIT_KEYED` (ids de `orders` con `takeable: true` y de `my_orders`; `take_order` después de su `open_order` si lo hay); `submit_invoice` (después de un `create_invoice` cuyo `suggest.amount` = `fixed_sats` − media comisión), `fiat_sent`, `rate` (aviso si la orden tiene `rate: false`), `lock` (después de `counterpart_marks: take`; necesita `naranjita.hold`; lo retenido, `fixed_sats` + media comisión, **cabe en "Puedes enviar"**), `release`, `release_attempt` (solo con `fiat-sent`) y `tuzona_movements` a `AWAIT_SIMPLE` y `AWAIT_NO_TEXT`. Solo donde la app en pantalla puede ser `mostron` (o `naranjita` en `lock`, `tuzona` en `tuzona_movements`). Aviso si la escena no lleva `skippable: false`.
- **La cuenta del cubo** (§2.9.5): `lock` resta de "Puedes enviar" sin mover el cubo; `release` lo paga; `result: cancel` del minijuego `dispute` lo devuelve. `receive_ln` de `counterpart_marks: release` debe caber en "Puedes recibir". El lint lleva la cuenta desde `naranjita.fallback.local` (o lo heredado).
- **Bloque `naranjita`:** admite `hold` (`pending`, `paid`, `canceled`, `balance`: textos de pantalla). `fallback.local` (entero positivo, ≤ `channel`).
- **Bloque `maranon`:** admite `fallback` (`mint` de `mints`, `tokens` potencias de 2).
- **Momentos con sufijo** (§4): id `AAAA-MM-<sufijo>` con `cup`; el mes (`AAAA-MM`) existe también sin sufijo. Solo se exige `cup` en capítulos con bloque `mostron`: los momentos con sufijo del Prólogo no lo llevan (su dinero es fijo).
- **Placeholder** `{cup:<orden>}`: id de una orden con `cup`. `{sats:<orden>}` (los sats del mes, "4 854 sats") y `{lock:<orden>}` (lo que se bloquea, con la media comisión, "4 869 sats"): id de una orden de monto fijo (`fixed_sats` o `fixed_cup`).
- **`minigames`:** `type` admite `escrow` (§12.12, con `hint` opcional en los pasos `ask` y `choose`) y `dispute` (§12.13), con sus reglas.
- **`goods.item: frijol`** (minijuego `escrow`): el aviso de imagen del kit acepta `kit/frijol.webp` o sus variantes `kit/frijol-1.webp`, `kit/frijol-2.webp` y `kit/frijol-3.webp`.

**Capítulo 6, E6b** (10 de diciembre de 2026). Lo comprueba `lint-content`.
- **Bloque `naranjita`:** admite `ln_address` (`domain`, `nicknames`; §2.5, "Naranjita 1.4"), obligatorio si `version` ≥ "1.4" y error si es menor. `domain`: sin `://` ni `/`, acaba en `.kvola`. `nicknames`: lista no vacía, cada uno con `^[a-z0-9]+$` (sin guion, 10 de diciembre de 2026; antes se admitía `-`), sin repetir. `fallback.ln_address` (propuesta, capítulos 7 y siguientes): dirección completa `nombre@domain`, solo con `fallback.version` ≥ "1.4".
- **`await`:** `create_ln_address` a `AWAIT_KEYED` (solo `thoughts`, con `name` y `nickname` opcionales, textos de pantalla) y `copy_ln_address` a `AWAIT_SIMPLE` y `AWAIT_NO_TEXT`. Las dos, donde la app puede ser `naranjita`, después del `update: naranjita` a la 1.4 (o con la 1.4 heredada). `copy_ln_address`, después de un `create_ln_address` en el capítulo (o con la dirección heredada). `paste` vale también después de un `copy_ln_address`. `create_ln_address` necesita `online`. Aviso si la escena no lleva `skippable: false`.
- **Línea `receive_ln_address`** (añadir a `LINE_ACTIONS`): entero positivo o `{lock: <orden>}` con un id de `my_orders`; después de `create_ln_address`; con la 1.4; necesita `online`; cabe en "Puedes recibir" (con `{lock: …}`, en cada mes); sube el cubo como `receive_ln`.
- **Placeholder `{ln_address}`:** error si se usa antes de un `create_ln_address` en el capítulo (salvo con la dirección heredada en un capítulo cuyo `fallback` la declara) o si el capítulo no llega a la 1.4.
- **`mostron.my_orders[].taker`:** admite `reviews` (entero ≥ 1) y `since_months` (entero ≥ 0), además de `alias` y `rating`; los dos obligatorios desde el 10 de diciembre de 2026 (sustituye a "sin `reviews` ni `since_months`"). Aviso si `rating` no cuadra con `reviews` (con 2 calificaciones de 5, ★ 3,8).
- **Dominios del juego:** la regla de `.kvola` alcanza a `naranjita.ln_address.domain` y a `fallback.ln_address`.

**Citas y piezas superpuestas** (10 de diciembre de 2026; §8.5, §8.6 y §12.11.1). Lo comprueba `lint-content`.
- **Canon `content/canon/quotes.yaml`:** lista `quotes`; cada cita con `id` (minúsculas, cifras y guiones; único), `text`, `author`, `work` y `source` (texto simple, no vacíos), `year` (entero) y `certainty`. Error si falta alguno. **`text` de una cita no pasa** por las variantes de género, por el glosario ni por los placeholders (es literal); los términos prohibidos, solo como **aviso**. Error si `text` lleva comillas angulares.
- **Línea `quote` (obsoleta; ver "Cuadritos tocables"):** el `id` existe en `quotes.yaml` (error si no) y su `certainty` es `alta` (error si no). La línea lleva `speaker: system` y **no** lleva `text`, `choices`, `notify`, `from`, `thought` ni `await` (error). Solo en escenas `comic` (error en otras). Cuenta como contenido de la línea (la regla "una línea necesita al menos uno de…" admite `quote`).
- **Paso `quote` (obsoleto; ver "Cuadritos tocables")** en `steps` de `type: vouchers` con `view: envelope`: mismo `id` válido; no necesita entrada en `hints`.
- **Cita literal:** una cita solo entra por `quote`. **Error** si el `text` de una línea, un paso o cualquier texto de pantalla del guion contiene el `text` de una cita de `quotes.yaml` (comparando sin distinguir espacios repetidos). En `student-manual.md`, **aviso** si una frase que empieza como una cita del canon (sus primeras cinco palabras) no coincide letra por letra con su `text`.
- **`props`:** solo en escenas `comic` (error en otras); lista no vacía; cada pieza con `kit` (aviso si falta `app/assets/images/kit/<kit>.webp`) y `rect` (cuatro números de 0 a 1, con `x + ancho ≤ 1` e `y + alto ≤ 1`). `calendar`, opcional: `month` texto simple no vacío (pasa por los términos prohibidos), `first_column` entero de 1 a 7, `days` entero de 28 a 31. Campos desconocidos en una pieza: error.

**Cuadritos tocables** (10 de diciembre de 2026; §8.5 y §12.11.1). **Propuesta, pendiente en `lint-content`:**
- **`hotspots`:** solo en escenas `comic` y en minijuegos `type: vouchers` con `view: envelope` (error en otros sitios); lista no vacía. Cada objeto con `quote` (el `id` existe en `quotes.yaml` y su `certainty` es `alta`; error si no) y `rect` (cuatro números de 0 a 1, con `x + ancho ≤ 1` e `y + alto ≤ 1`). `kit`, opcional: aviso si falta `app/assets/images/kit/<kit>.webp`. `label`, opcional: texto simple de hasta 40 caracteres, pasa por los términos prohibidos. `thought`, opcional: pasa por género, términos prohibidos y placeholders, como un `text`. Campos desconocidos en un objeto: error.
- **Obsoletos:** error si una línea lleva `quote` o un paso de `steps` es `quote`, con el mensaje "usa `hotspots` (§8.5)". Sustituye a las reglas "Línea `quote`" y "Paso `quote`" de arriba.
- **Cita literal:** la regla de arriba sigue igual: ninguna cita se escribe a mano en un `text`, `thought` ni `label`.
- **Anuncio:** aviso si, en una escena con `hotspots`, el `text` de una línea dice "cuadrito", "placa" o "tarja" (la historia no anuncia el guiño).

**Capítulo 7** (10 de diciembre de 2026). **Propuesta, pendiente en `lint-content`:**
- **`APPS`:** añadir `browser` (Balsa). Vale en `phone.installed`, `app`, `await: {app: …}` y `notify`.
- **`phone`:** admite `web` (§2.10): `pages`, lista no vacía; cada página con `url` (sin esquema; dominio que acaba en `.kvola`, ruta opcional; única), `title` (texto simple) y `blocks` (lista no vacía; cada bloque con una sola clave de `icon`, `heading`, `text`, `fields`, `button`, `link`, `seal`). `icon`: existe `app/assets/icons/<icon>.webp`. `fields`: `count` entero de 1 a 24 y `think` lista no vacía de textos. `link`: `to` es otra `url` declarada; `text`. `seal`: `label` y `value` (8 letras de `A` a `P`). **Error** si una `url` coincide con un dominio real conocido (lista en `forbidden-terms.yaml`, con dominios completos como `mostro.network` o `github.com`, **nunca** una palabra suelta como "mostro", que tumbaría `mostron.kvola`).
- **`phone.store[]`:** admite `website` (una `url` de `phone.web.pages`; con el catálogo, también una suya vigente en el capítulo, §2.10.1).
- **Catálogo común de webs** (10 de diciembre de 2026): las reglas de §2.10.1. **`domains`** de `forbidden-terms.yaml`: raíces de dominios reales (ya la lee el lint); **`reserved`**: dominios `.kvola` de las webs falsas, que ninguna web oficial usa.
- **`phone.contacts[]`:** admite `number` (8 cifras que empiezan por `00`) y `copy_of` (el `name` de otro contacto con `sign` o `icon`). Sin `sign` ni `icon`, vale si lleva `number` o `copy_of`. `copy_of` no va con `sign` ni `icon`.
- **`tuzona.movements[]`:** `day` admite `anteayer`; `amount` admite un mapa por mes (los meses de `salary.moments` sin sufijo, enteros distintos de 0, todos del mismo signo); `to_card` (tarjeta del juego) y `bank` van juntos; `income: true` exige `amount` positivo y no lleva `to_card`; `label` es obligatorio solo sin `to_card` ni `income`. Las tarjetas entran en la regla de las cuatro últimas cifras.
- **`receipt`** sin `trade`: en una línea de mensajería con `from`; exige `amount` (entero positivo); `compare` booleano opcional. Las demás reglas de §2.9.4 (no coincide con ningún movimiento en al menos dos campos; `op` no está en `tuzona.movements`).
- **`mostron`:** admite `fallback` (`disputes`, lista de `{alias, result}` con `result` `cancel` o `settle`). `orders` y `my_orders`, opcionales.
- **Líneas nuevas** (añadir a `LINE_KEYS`; `joined` también a `LINE_ACTIONS`): `forwarded` (`from` texto simple, `avatar` icono o contacto; solo con `from` y `text`), `link` (una `url` de `phone.web.pages` que aparece en el `text`; solo en mensajería con `text`), `joined` (`group`, `number` de 8 cifras que empieza por `00`, `via: invite_link`; sin `text`), `call` (`with`: un contacto; solo entre un `await: {call: X}` con el mismo X y su `await: hang_up`; con `speaker` `player` o `system` y `text`), `screenshot` (`app: naranjita` y `sats` entero positivo; con `from` y `text`) y `bluetooth` (`from` contacto, `file` con `name` y `size`, `refuse` opcional como lista de líneas `aside` o pensamientos; solo con `await: {bluetooth: accept}`).
- **`await`** (añadir a `AWAIT_KEYED` o `AWAIT_SIMPLE`, y a `AWAIT_NO_TEXT`): `block` (un chat que existe en el capítulo; después, ninguna línea con ese `from`), `call` (un contacto de `phone.contacts`), `hang_up` (después de un `call`), `bluetooth: accept` (en la misma línea que `bluetooth`), `settings: screen_lock`, `{app: mostron, screen: disputes}` (la única `app` con `screen`), `browser` y `browser_bar` (una `url` declarada).
- **Mensajes (`messages`):** una línea con `notify: messages` lleva `from` con un número de 8 cifras que empieza por `00`. Nadie escribe SMS: error si `speaker: player` con `from` en una escena o banner de `messages`.
- **Agentes:** error si una línea de `speaker: agent` no lleva `from`. En sus textos, todo número de 8 cifras empieza por `00`, toda tarjeta por `0000 0000 0000` y todo enlace o dirección Lightning acaba en `.kvola` (la regla general de dominios ya lo pide).
- **`minigames`:** `type` admite `hooks` (§12.14) y `apk_check` (§12.15), con sus reglas.
- **Escenas que no se pueden saltar:** aviso si una escena con `block`, `call`, `settings` o `bluetooth` no lleva `skippable: false`.

**Campos desconocidos y otras comprobaciones** (10 de diciembre de 2026): error ante un campo que no está en este esquema en el guion, las escenas, las líneas, las opciones de `choices` y `overlays` (por ejemplo, `awiat:`), con la lista de campos válidos; error si un `set` cambia `derrotas` (solo la cambia `lose`); y en `questions.yaml`, la opción con `dont_know: true` dice literalmente "No lo sé".

**Propuestas pendientes en lint-content** (no implementadas):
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

**Decisión: lista BIP-39 en inglés**, aunque el juego esté en español, porque es la que usan casi todas las wallets reales. Nunca se usa la semilla de una wallet con fondos.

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
| `{cup:<orden>}` | Los pesos de esa orden de `mostron` (`orders` o `my_orders`) en el mes del momento actual del indicador, con su moneda: "770 CUP". Con un rango, "480 – 1450 CUP". *Capítulo 6. Lo comprueba `lint-content` (9 dic 2026).* |
| `{sats:<orden>}` | Los sats de esa orden de monto fijo (`fixed_sats` o `fixed_cup`) en el mes del indicador, **con la unidad**: "4 854 sats". *Capítulo 6.* |
| `{lock:<orden>}` | Lo que se bloquea en esa orden (sats + media comisión) en el mes del indicador, **con la unidad**: "4 869 sats". No se escribe "sats" detrás. *Capítulo 6.* |
| `{ln_address}` | La dirección Lightning del jugador, entera: "mamey27@naranjita.kvola" o "carmen@naranjita.kvola". Desde `create_ln_address` (o heredada). *Capítulo 6, E6b.* |
| `{fichas}` | Los sats que hay **de verdad** en fichas de Marañón (todas las mints), sin unidad y con espacio de miles: "500", "2 500". Para que una cifra del guion no mienta si el jugador pasó sats entre Naranjita y Marañón en juego libre. Lint: el capítulo tiene bloque `maranon`. *Capítulo 5.* |
| `{hueco}` | Lo que cabe ahora en Naranjita (**Puedes recibir** del canal), sin unidad y con espacio de miles: "2 002". Lint: el capítulo tiene bloque `naranjita`. *Capítulo 6.* |
