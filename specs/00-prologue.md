# Spec del capítulo 0: Prólogo "Despierta"

> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/00-prologue/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final.

## 1. Resumen

Una mañana sin corriente de marzo de 2026, un número desconocido te escribe: *"Despierta, {nombre}."* Tienes hambre y la nevera está vacía. Durante un día normal, buscando qué comer, descubres que tu dinero existe pero no puedes usarlo (el cajero no tiene efectivo, TuZona está caída, y pagar por transferencia sale más caro) y que cada vez compra menos (la placita se derrite). Al final del día, con el barrio a oscuras por el apagón, el número te pide que vayas hacia una luz naranja.

- **Si lo sigues:** Faro se despide hasta mañana, se ve el faro y empieza el capítulo 1.
- **Si lo ignoras:** pasan unos tres meses y el día se repite, más caro. El indicador "Tu dinero" recorre los meses con el precio del dólar de cada mes (cifras aproximadas, basadas en elTOQUE: siempre sube): tus pesos son los mismos, pero el dólar pasa de 515 a 975 CUP y compran cada vez menos. Tras tres saltos llegas a diciembre de 2026: tu dinero vale casi la mitad, y un salario medio valía unos 7,5 USD (aproximado, con datos de la ONEI y elTOQUE). Esa es la derrota, y el capítulo vuelve a empezar.

**Duración:** unos 5–8 minutos la primera vez. **La duración es solo una referencia** (decidido por la persona el 9 de diciembre de 2026, para todos los capítulos): no hay máximo y no se recorta nada por tiempo.

**Regla de ritmo:** la historia no avanza sola por tiempo. Las animaciones (glitch, goteo, instalación) duran lo que duran, y lo demás espera un toque o una acción del jugador. "No contestar" o "Ignorar" son siempre botones. **Una excepción de historia:** en un chat que ya está a la vista, los mensajes llegan solos tras una pausa de lectura, y un toque la acorta (esquema, "Cómo avanza una escena"). Los pensamientos, las decisiones, los banners sin abrir y las viñetas siguen esperando un toque. **Una excepción de interfaz:** la ruedita de TuZona se para sola a los 5 segundos y muestra "Servicio no disponible" (esquema §2).

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *reconocer cómo pierde valor tu dinero y por qué depender de un solo banco o una sola app es un riesgo.*

Al terminar el Prólogo, el jugador:

1. **Nota que sus pesos compran menos cada mes.** Tiene los mismos pesos, pero el dólar sube y lo que compran baja: "son los mismos pesos y compran menos".
2. **Mide su dinero en algo que no se derrite tan rápido:** dólares y productos (huevos, arroz), no solo CUP.
3. **Ve que tener dinero no es lo mismo que poder usarlo.** El saldo está en TuZona, pero el cajero no da efectivo, la app no paga, y el vendedor cobra más por transferencia que en efectivo. Si todo pasa por un solo intermediario, ese intermediario decide.
4. **Se queda con una pregunta abierta:** ¿quién decide cuánto vale tu dinero? El Prólogo no la responde; la responde el capítulo 1.

**Semilla para más adelante (no se evalúa):** la privacidad. Una app pide tu número, sabe con quién hablas y puede leer lo que dices; otra no. El Prólogo solo lo deja ver con el paso de TeVeoTodus a Susurro; se trabaja en el capítulo de privacidad y estafas.

**Fuera del alcance:** el Prólogo no explica cómo funciona el dinero ni usa la palabra "inflación" como lección (puede aparecer de pasada; se explica en el capítulo 1). El naranja insinúa, no explica. **La palabra "Bitcoin" no aparece en el Prólogo:** llega en el capítulo 1.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el Prólogo |
|---|---|
| `player` | Habla con respuestas elegidas y, a veces, **piensa** (nube de pensamiento, `thought: true`: tiene hambre, decide escribirle a Yunior). Nunca se dibuja. |
| `unknown` | El número desconocido, en TeVeoTodus y en Susurro hasta que dice "Ya viste el alias". |
| `guide` | Faro, desde que tiene nombre. |
| `tuzona` | Mensajes de la app: carga, errores, saldo. |
| `system` | Narración de las viñetas, voces de la cola (con raya de diálogo), glitches. La hora y la batería ya no las narra: van en `clock`/`battery`. Con `from`, presta la voz a los vecinos (Yoandri, Yunior): sus mensajes salen como globos en su chat, no como texto de sistema. |

No hay guía local en el Prólogo ni en el capítulo 1: en el capítulo 1 guía Faro (decidido el 8 de diciembre de 2026). Por eso Faro cierra con *"Mañana seguimos."* y no anuncia a nadie.

**Voz de Faro:** mensajes cortos, una idea por mensaje, humor seco, pregunta más de lo que responde. **Nunca habla de sí con género:** nada de "estoy cansado/a", "soy tu amigo/a". Usa formas como "Te escribo porque…", "Llevo tiempo mirando…".

**Faro es de fiar.** No se le pone bajo sospecha en ningún momento del juego. Su lección es "no me creas, compruébalo".

### Las dos apps de mensajería

Ninguna copia nombre, logo ni diseño de una app real. Tienen icono, colores y tipografía propios.

| | **TeVeoTodus** (la de todos los días) | **Susurro** (app privada) |
|---|---|---|
| Quién la gestiona | Un servicio estatal | Quien la hace no puede leer tus mensajes |
| Para entrar | Número de teléfono | Un alias, sin número |
| Qué sabe quien la gestiona | Tu número, tus contactos, con quién hablas y cuándo | Casi nada: ni tu número |
| Contenido de los mensajes | No ofrece cifrado de punta a punta verificable: quien la gestiona podría leerlos | Cifrado de punta a punta |
| Estética | Saturada: grupos, cadenas, avisos, "reenviado muchas veces" | Sobria, oscura, sin ruido |

La diferencia que enseña el Prólogo es de **contenido y de metadatos**: TeVeoTodus podría leer lo que dices y sabe con quién hablas; Susurro, ninguna de las dos cosas. Es una semilla: no se explica, solo se nota.

> **Fuente:** no hay ninguna auditoría pública que confirme cifrado de punta a punta en toDus. La desarrollan la UCI y ETECSA. El Grupo ToDus declaró en prensa que "cualquier país puede pedir tener acceso a cualquier plataforma, en caso de afectar su seguridad nacional" ([Diario de Cuba](https://diariodecuba.com/cuba/1775086400_66218.html)). Por eso el juego dice "podría" y "te pueden leer", no "te leen".

> **Decidido (10 de diciembre de 2026):** el juego no tiene otra mensajería común. TeVeoTodus es la de todos los días en todos los capítulos.

> **Nota para el manual del alumno:** Susurro es ficticia. Si el manual la compara con Signal, no debe decir que Signal no pide número: lo pide al registrarse, aunque se puede ocultar a los demás con un nombre de usuario.

**Susurro no viene instalada.** El número desconocido pide instalarla, y en el mismo momento enseña el hábito correcto: búscala tú en la tienda del teléfono (Apklisto), nunca instales una APK que te pase un desconocido, y en la tienda fíjate en quién la publica. Ver 4.1.1.

**Vocabulario:** "app" en general; "APK" solo cuando se habla del archivo que se pasa de un teléfono a otro, como se dice en Cuba.

En las dos mensajerías **los mensajes se quedan**: no hay borrado automático.

### Otras apps y elementos del teléfono

- **TuZona** (banco ficticio): imita una app bancaria real, con nombre, logo y colores propios. Ver esquema §2.3.
  - **Inicio:** el saldo, el mismo que "Tu dinero" del indicador; **Escanear** y **Recibir** en la cabecera; y una cuadrícula de servicios: Transferir, Balance, Tienda, Regalo, Donar, Electricidad, Telefonía, Impuestos, Gas, Correos, Efectivo en tienda y Mis compras. Estos textos son del motor, no del guion.
  - Solo **Transferir** avanza. **Balance** muestra el mismo saldo, sin avanzar. Los demás iconos son de decorado: muestran "Servicio no disponible." y el jugador se queda donde está.
  - **Transferir** tiene cuatro opciones: **A un amigo**, **A una cuenta**, **A una tarjeta** y **A una de mis tarjetas**. Solo "A un amigo" y "A una tarjeta" sirven; las otras dos dan "Servicio no disponible.".
  - **A un amigo** muestra la lista de amigos, con Yunior (`transfer.friends`). Al elegirlo, el formulario.
  - **A una tarjeta** pide **escribir el número de tarjeta**. Si es la de Yunior (`transfer.card`, la que él pasa por chat), sigue el formulario. Con cualquier otro número, aviso breve *"Tarjeta no válida. Revisa el número."* (`transfer.card_error`) y se puede volver a intentar. En el Prólogo, cualquier otra tarjeta da error.
  - **Formulario:** destinatario, importe y descripción ya rellenos (bloque `transfer` del guion); la tarjeta del destinatario (la escrita, o la de Yunior por la vía de amigos), **con sus 16 cifras completas**; tarjeta de origen ficticia, que pone el motor (la del jugador, `0000 0000 0000 4821`, también completa y con Luhn inválido); **móvil del destinatario vacío**, con "(opcional)", como en EnZona (decidido el 9 de diciembre de 2026: el motor no inventa móviles). Botón **ACEPTAR**, que lanza la ruedita de carga; **a los 5 segundos se para sola** y sale el error, con **Reintentar**.
- **Apklisto** (tienda de apps, parodia de Apklis, la tienda cubana real): buscador, ficha de la app con su desarrollador, una descripción corta y botón **Instalar**, y después **Abrir**. En el Prólogo solo ofrece Susurro.
- **Ajustes:** para cambiar cómo te habla el juego. En el Prólogo no hace falta abrirlo.
- **Configuración inicial** del teléfono: para la creación del personaje.
- **Barra de estado** siempre visible: hora y batería, que pone cada escena con `clock` y `battery` (empieza en 6:40 y 23 %), sin datos o datos intermitentes. La hora no corre sola.
- **Pantalla de bloqueo:** muestra solo la hora y la batería (en grande) y las notificaciones. **No narra:** "Sin corriente" y el amanecer van en la viñeta de antes (IMG-001).
- **Panel de objetivos:** una línea arriba con lo que el protagonista quiere hacer ahora ("Saca efectivo en el cajero"). Cambia a lo largo del día. Ver 4.8 y esquema §10.
- **Pantalla de inicio**, como en Android: los iconos de las apps instaladas. Al empezar el juego vienen instaladas **TeVeoTodus, TuZona, Apklisto, Ajustes, Mensajes y Balsa** (el navegador; Mensajes y Balsa añadidas por decisión de la persona el 10 de diciembre de 2026, como en cualquier Android). En el Prólogo no se usan Mensajes ni Balsa; si el jugador abre Balsa, sale en blanco, y si escribe una dirección del catálogo común de webs (por ejemplo `tuzona.kvola`), la abre (esquema §2.10.1). No hay barra inferior de apps.
- **Botón Atrás:** retrocede una pantalla, como en Android. En TeVeoTodus y Susurro, desde una conversación vuelve a la lista de chats de esa app, y desde la lista, a la pantalla de inicio. En las demás apps vuelve a la pantalla de inicio. No hace avanzar la historia. No hay texto que lo indique: cuando el guion espera que el jugador vuelva al inicio, el motor resalta el botón en cada pantalla hasta llegar (desde un chat, dos toques). En la pantalla de bloqueo no hay Atrás.
- **El aro naranja de las guías late:** crece y se encoge suavemente para llamar la atención; no parpadea. Si el sistema pide reducir animaciones, queda fijo. Solo motor (esquema §2.2).
- **Pistas:** si el jugador se queda parado en una acción, aparece un globo de ayuda breve. Ver 4.7.
- **Notificaciones:** un banner simple arriba de la pantalla, que se toca o se ignora.

**El teléfono es el mapa del progreso.** Cada app nueva se instala desde Apklisto cuando la historia la necesita: Susurro en el Prólogo; la wallet, Cashu, Mostro… en capítulos futuros. Mirar la pantalla de inicio dice cuánto has avanzado.

**Mensajerías con lista de chats.** Al abrir TeVeoTodus o Susurro desde su icono se ve la lista de conversaciones; tocar una notificación abre directamente la conversación.

- **TeVeoTodus:** el número desconocido (cuando escribe), y chats de ambiente que la hacen parecer saturada sin ruido visual: *Grupo del barrio* ("¿A alguien le llegó la corriente?", de Mayra, y en E2 el aviso del cajero, de Yoandri), *Compra y venta del barrio* ("Vendo ventilador recargable. Poco uso.", de Mercy; en E2 llega ahí el anuncio del pollo de Yunior), *Tía Carmen* ("Avísame cuando tengas corriente."; la tía que vive fuera; se llamaba *Familia* hasta el 9 de diciembre de 2026) y *Canal oficial* ("📢 ¡Ya puedes pagar la electricidad desde tu teléfono! 💡 Más cómodo, sin colas. Leer más"), un anuncio institucional y entusiasta. Los chats de ambiente se pueden abrir, solo para leer, y muestran solo ese mensaje. **Nada de contadores tipo "99+"** en la cabecera ni globos en los iconos. **En los grupos, cada mensaje muestra quién lo escribe** (campo `sender`), con nombres de barrio: el nombre encima del globo y, en la lista de chats, "Mayra: ¿A alguien le llegó la corriente?".
- **Susurro:** vacía al instalarla, con el botón "Añadir por alias". Después, solo Faro.

Los iconos de TuZona, TeVeoTodus y Susurro y el avatar de Faro (un recorte de El Morro, la linterna con el haz naranja, en un círculo oscuro) ya están en la app como imágenes de 192 px en `app/assets/icons/` (ver §8).

## 4. Flujo completo

```
Creación del personaje
  → E1 Amanece (IMG-001, dos tiempos) → 6:40 (TeVeoTodus → Susurro) → hambre → la nevera vacía (IMG-002)
  → E2 El pollo de Yunior (TeVeoTodus: en efectivo es más barato) → la cola del cajero (cómic) → SIN EFECTIVO
  → E3 Se lo dices a Yunior ("De madre…") → TuZona caída (teléfono)
  → E4 La placita se derrite (cómic + indicador)
  → E5 La elección
       ├─ Seguir la luz → Faro se despide → Cierre: el faro (IMG-009) → "Fin del Prólogo" → Portada del capítulo 1 (IMG-010)
       └─ Ignorar → Tres meses después (junio: el mismo arco, corto) → E5 otra vez
                    → Tres meses después (septiembre) → E5 otra vez
                    … al tercer ignorar → diciembre de 2026 → Derrota → vuelve a E1 sin repetir la creación
```

Duración orientativa: creación 0:30 · E1 2:15 · E2 1:30 · E3 1:00 · E4 1:30 · E5 0:30. Total ≈ 7 minutos.

### 4.0 Creación del personaje (dentro del teléfono)

Se hace como la configuración de un teléfono nuevo, no como un formulario fuera del juego.

- **Pantalla 1 — "Configura tu teléfono":** campo "¿Cómo te llamas?". Nota pequeña debajo: *"Puede ser un apodo. No hace falta tu nombre real."* Límite: 1–20 caracteres. No se valida si es un nombre real.
- **Pantalla 2 — "¿Cómo quieres que te hablemos?":** tres botones: **Chico**, **Chica**, **Prefiero no decirlo**. Debajo: *"Solo cambia cómo te hablan. Puedes cambiarlo después en Ajustes."*
- Al confirmar, empieza E1: primero la viñeta del amanecer y después el teléfono, en la pantalla de bloqueo (6:40, 23 %).
- Los textos de estas pantallas son neutros por diseño (aún no se sabe el género).
- El nombre y el género se guardan en el teléfono. En el modo sin conexión no salen de él.

### 4.1 Escena 1 — Amanece sin corriente

**Qué ve:** primero una viñeta (IMG-001), **en dos tiempos**: el cuarto a oscuras al amanecer, manos sosteniendo el móvil. Texto: *"Amanece…"* y, al tocar, *"El ventilador no se mueve… Sin corriente."* Luego el teléfono.

**App en pantalla:** pantalla de bloqueo → **TeVeoTodus** → pantalla de inicio → **Apklisto** → **Susurro**.

1. Pantalla de bloqueo: **solo la hora (6:40) y la batería (23 %)**, de `clock` y `battery`; no narra. Banner (`notify`) de TeVeoTodus: un número desconocido. El jugador lo toca para abrir TeVeoTodus.
2. En TeVeoTodus, `unknown`: *"Despierta, {nombre}."* Después: *"Tu dinero se está derritiendo. ¿No lo notas?"*
3. **Decisión** (no cambia la historia, cambia una respuesta; las tres vuelven al mismo hilo):
   - *"¿Quién eres?"* → `unknown`: *"Buena pregunta. Pero no aquí."*
   - *"¿Qué dices?"* → `unknown`: *"Mira cuánto costaba el arroz el mes pasado."*
   - **No contestar** (botón) → `unknown`, con género: *"Sé que estás despierto."* / *"Sé que estás despierta."* / *"Sé que ya lo leíste."*
4. `unknown`: *"Aquí no. Aquí te pueden leer."* · *"Instala Susurro. Búscala tú en Apklisto."* · *"Nunca instales una APK que te pase un desconocido. Ni por Zapya, ni por un chat, ni con un enlace."* · *"Y en la tienda también hay copias. Fíjate en quién la publica."* · *"Luego añade a: faro"*
5. **Interacción, instalar:** el jugador toca **Atrás** (del chat a la lista de chats y de la lista al inicio; el motor lo resalta, ningún texto lo pide), vuelve a la pantalla de inicio y abre **Apklisto**. Toca el buscador y busca Susurro (la tienda puede sugerir el nombre al escribir), ve su ficha (Desarrollador: *Equipo Susurro*; *"Mensajería privada. Entras con un alias, sin número."*) y toca **Instalar**. Una animación breve, y el icono de Susurro aparece en la pantalla de inicio.
6. **Interacción, abrir:** el jugador abre Susurro desde su icono (o con **Abrir** en Apklisto). Susurro abre sin pedir número, con la lista vacía y el botón "Añadir por alias". El jugador escribe **faro** (o toca un botón que confirma el alias ya sugerido) y confirma. **No hay enlace que tocar ni archivo que abrir** (ver 4.1.1).
7. `system`, pequeño: *"Susurro no pidió tu número."* El contacto no tiene nombre, solo el avatar del faro con su haz naranja.
8. **Decisión** (dos opciones, misma respuesta): *"¿Cómo te llamo?"* / *"¿Quién eres?"* → `unknown`: *"Como quieras. Ya viste el alias."* Desde aquí habla `guide` y el contacto se llama Faro.
9. `guide`: *"Si un desconocido te pide cambiar de app, desconfía."* · *"De mí también. No me creas, compruébalo."*
10. `guide`: *"Hoy fíjate en tu dinero. Solo eso."* · *"¿Y quién decide cuánto vale?"*
11. **El hambre.** Pensamiento del protagonista (nube): *"Tengo hambre. A ver qué hay para desayunar."*
12. **La nevera vacía** (`s1-nevera`, viñeta IMG-002): `system`: *"La nevera está vacía."* · pensamiento: *"Nada. Ni un huevo."* Aparece el primer objetivo: **Consigue algo de comer**.

**Tras una derrota** (`derrotas >= 1`), E1 es más corta: viñeta del amanecer, pantalla de bloqueo, banner de **Susurro** (no de TeVeoTodus) y `guide`: *"Despierta, {nombre}. Otra vez."* · *"Hoy fíjate en tu dinero. Solo eso."*; después, el hambre y la nevera (pasos 11–12), igual. Se saltan los pasos 2–10 (TeVeoTodus, la instalación, el alias y la advertencia), porque ya se vieron: Susurro sigue instalada y Faro sigue como contacto, ya con su nombre (las apps instaladas y los contactos se conservan tras la derrota; solo se vacían los mensajes).

#### 4.1.1 Instalar una app sin caer en una estafa

Un desconocido que te pide instalar una app es una señal de estafa, y un enlace o un archivo que te pasan es el patrón número uno (capítulo 7). El juego no enseña a tocar un enlace ni a instalar lo que te pasen. Enseña el hábito contrario, en el momento exacto en que se pide:

- **Búscala tú en la tienda del teléfono.** El número desconocido no manda ni enlace ni archivo: da el nombre de la app y el jugador la busca en Apklisto.
- **Nunca instales una APK que te pase un desconocido**, ni por Zapya, ni por un chat, ni con un enlace. Se dice en TeVeoTodus, antes de instalar.
- **En la tienda también hay copias: fíjate en quién la publica.** La ficha de Apklisto muestra el desarrollador (*Equipo Susurro*).
- **Desconfía de quien te pide cambiar de app, también de Faro.** Se dice en Susurro, ya instalada: *"No me creas, compruébalo."*

En el juego, Faro es de fiar; la lección es que el jugador no lo sabe todavía y hace bien en comprobarlo. El capítulo 7 trabaja las APK falsas y cómo comprobar que una app es auténtica.

### 4.2 Escena 2 — El pollo de Yunior y la cola del cajero

**Por qué vas al cajero:** tienes hambre y la nevera está vacía. Yunior vende un paquete de pollo y en efectivo te sale más barato que por transferencia. Así que vas a sacar efectivo.

**El pollo de Yunior** (`s2-pollo`, teléfono; empieza en la pantalla de inicio, 7:05, 22 %):

1. Banner de TeVeoTodus del grupo **Compra y venta del barrio**, escrito por **Yunior**: *"Se vende paquete de pollo. Precio por privado."* El jugador lo toca y ve el anuncio en el grupo, como globo recibido con "Yunior" encima.
2. Pensamiento (nube): *"Tremenda hambre. Déjame escribirle a Yunior a ver a cuánto lo tiene."* Objetivo: **Consigue el paquete de pollo**.
3. Se abre el chat privado con Yunior. El jugador: *"Hola. ¿A cuánto el paquete de pollo?"* · Yunior: *"3000 en efectivo."* · *"Por transferencia es más caro. Te sale en 3450."*
4. El jugador: *"Dale. Voy al cajero y te lo pago en efectivo."* · Yunior: *"Te lo guardo hasta el mediodía."* Objetivo: **Saca efectivo en el cajero**.

- Yunior no es personaje del canon: habla como `system` con `from: Yunior`. Por la regla de `from` (esquema §2.2), sus mensajes son globos en su chat, no texto de sistema. Las líneas del jugador también llevan `from: Yunior`.
- **Precio del pollo:** estimación del juego (ver §5, "El pollo de Yunior"). Por transferencia, un 15 % más, redondeado a 50: en Cuba es habitual que pagar por transferencia cueste más que en efectivo.

**La cola** (solo viñetas y mensajes, **sin minijuego**; el jugador avanza tocando):

| Viñeta | Imagen | Texto (en el guion, no en la imagen) |
|---|---|---|
| 1 | IMG-003: la cola desde el final | `system`: *"El cajero de la esquina. Tienes a 23 personas delante."* |
| 2 | IMG-004: la misma cola, una hora después | `system`: *"Una hora después."* Al tocar, una voz de la cola: *"—Quedan 6, ya casi me toca."* Banner (`notify`) de TeVeoTodus con remitente **"Grupo del barrio"** (`from:`), escrito por **Yoandri** (`sender:`): *"¿Alguien sabe si el de la esquina tiene dinero?"* (humor: nadie sabe). El banner se puede ignorar. |
| 3 | IMG-005: tu turno, la pantalla del cajero | `system`: *"La pantalla dice: SIN EFECTIVO."* |
| 4 | (misma IMG-005) | `system`: *"Detrás de ti, alguien suspira."* Al tocar, otra persona de la cola: *"—Ya lo sabía. Casi cuando me tocaba se acabó el dinero."* Objetivo: **Consigue el paquete de pollo**. |

Cierre: un mensaje de Faro en Susurro (9:10, 19 %): *"Tu dinero está ahí. ¿Pero es tuyo si no lo puedes sacar?"*

**Cómo se leen las viñetas** (en todo el juego): primero se ve la imagen sola; al tocar, la imagen se oscurece y el texto aparece encima, en la parte de abajo, como en un cómic. Cada toque pasa al texto siguiente. En la placita, el recuadro va justo encima de las tarjetas de precio, sin taparlas, y el indicador queda siempre legible. Es comportamiento del motor: no cambia el guion (esquema §8.1).

### 4.3 Escena 3 — TuZona caída

**Qué intentas pagar:** el paquete de pollo de Yunior. Sin efectivo, decides pagárselo por TuZona aunque sea más caro.

**App en pantalla:** TeVeoTodus (chat de Yunior) → pantalla de inicio → **TuZona**.

0. **Se lo dices a Yunior** (`s3-yunior`). El jugador: *"Por TuZona, que fui al cajero y no hay efectivo."* · Yunior: *"De madre…"* · *"Entonces son 3450. ¿Cómo me lo pasas?"*
   - **Decisión** (botones):
     - *"¿Me pasas tu tarjeta?"* → Yunior: *"Dale. Apunta."* · *"0000 0000 0000 3742"*.
     - *"¿Te lo paso por amigos?"* → Yunior: *"Dale, búscame como Yunior."*
   - Después, el jugador vuelve con **Atrás** (chat → lista de chats → inicio) y abre **TuZona**. Objetivo: **Paga el pollo por TuZona**.
   - **El número de tarjeta es imposible:** no pasa la verificación de Luhn (el cálculo está en un comentario del guion, `s3-yunior/l6`), así que no puede coincidir con ninguna tarjeta real. Es `0000 0000 0000` + cuatro cifras propias, como todas las del juego (decidido el 9 de diciembre de 2026).
   - 3450 CUP = precio del paquete de pollo por transferencia en marzo (§5).

Después, en TuZona (`s3-tuzona`). Contexto (`system`): *"Sin efectivo. Le pagas a Yunior por transferencia."*

1. TuZona abre en su inicio y muestra el saldo: **{salario}** (tu dinero, el mismo del indicador). El dinero se ve. (Clave del objetivo 3.)
2. El jugador toca **Transferir** y elige (**A una cuenta** y **A una de mis tarjetas** dicen "Servicio no disponible."):
   - **A un amigo** → lista de amigos → **Yunior** → formulario.
   - **A una tarjeta** → escribe el número. Si es el de Yunior, formulario. Si no, *"Tarjeta no válida. Revisa el número."* y vuelve a intentarlo. Si eligió la vía de amigos, o no se acuerda, no tiene la tarjeta: la pista de esa pantalla le lleva a su chat o a "A un amigo".

   El formulario trae destinatario *Yunior*, importe *3450 CUP* y descripción *Paquete de pollo* (bloque `transfer`), la tarjeta de Yunior completa, la tarjeta de origen, ficticia, que pone el motor, y el móvil del destinatario vacío (es opcional). El jugador toca **ACEPTAR**. Aparece la ruedita de carga, que **se para sola a los 5 segundos**.
3. `tuzona`: *"Servicio no disponible. Intente más tarde."* Botón **Reintentar**.
4. El jugador toca **Reintentar**: otra vez la ruedita. Al segundo reintento, **glitch naranja**: la pantalla se parte un instante y se ve un destello naranja (como el haz de un faro). Dura menos de medio segundo.
5. La app vuelve a su error, como si nada. `system`: *"¿Lo viste?"* (sin respuesta).
6. Banner de Yunior, que se puede ignorar: *"Bueno, cuando puedas me avisas."* (cierra el hilo; solo en marzo, en los saltos no, para no alargarlos).
7. `system`: *"Te quedan unos billetes de la semana pasada. Para el pollo no alcanzan. Para huevos y arroz, a lo mejor."* Objetivo: **Compra huevos y arroz en la placita**. (Explica de dónde salen los billetes de E4: la transferencia no salió, así que vas a la placita con efectivo.)

**En los saltos y tras una derrota.** En junio y septiembre no se repite el chat: Yunior manda un mensaje corto con los precios del momento y la escena de TuZona trae el mismo formulario, a Yunior, con el pollo a precio de transferencia del momento: **4900 CUP** en junio y **6500 CUP** en septiembre, casi todo tu dinero. El importe que crece en el formulario es parte de la lección. Las dos vías funcionan en los saltos: los mensajes se quedan, así que la tarjeta sigue en el chat de Yunior, y "A un amigo" siempre muestra a Yunior. Tras una derrota se vuelve a marzo: los mensajes se vacían y `s2-pollo` y `s3-yunior` se juegan enteras, **con la pregunta otra vez** (lo más simple: no se guarda qué eligió). Si el jugador salta `s3-yunior` y no tiene la tarjeta, "A un amigo" sigue funcionando.

No hace falta imagen: todo es interfaz. El glitch es un efecto de la app.

### 4.4 Escena 4 — La placita se derrite

**Qué ve:** viñeta del mercado (IMG-006, la placita) como **fondo limpio**, sin precios ni tablillas. Los precios van en **tarjetas de interfaz** (arroz, huevos) en una zona fija de la pantalla (arriba o abajo), no encajadas sobre la imagen, para que no se desalineen con las distintas relaciones de aspecto de Android. Después, viñeta de los billetes en la mano (IMG-007).

**Aparece el indicador "Tu dinero"** (sección 5) y ya no se va en todo el Prólogo.

1. `system`: *"Por la tarde, cuando abre la placita, vas por arroz y huevos."* El indicador muestra marzo de 2026: 7074 CUP · 1 USD = 515 CUP · alcanza para 55 huevos · 22 lb de arroz.
2. **Primera subida:** al tocar para seguir, los precios de las tarjetas suben con goteo (fila "1.ª subida" de §5). **En cada tarjeta, el precio viejo se queda tachado y el nuevo sale destacado con una flecha hacia arriba** (esquema §8.2). `system`: *"El vendedor subió el precio mientras mirabas."* **El dólar no cambia en una hora; lo que baja es lo que compra:** de 55 a 52 huevos y de 22 a 20 libras de arroz.
3. **Segunda subida, con interacción ligera:** el jugador toca la tarjeta de un producto para "comprar". Al tocar, el precio ya subió (fila "2.ª subida" de §5: 50 huevos, 19 lb), otra vez tachado y con flecha. `system`: *"Ya no es ese precio."* (Una vez, no más: no es un minijuego.)
4. Viñeta IMG-007. `system`: *"Son los mismos pesos. Lo que compran, no."*
5. Faro en Susurro (5:20, 12 %): *"¿Viste? Tu dinero te alcanza para menos."* · *"Son los mismos pesos. ¿Por qué compran menos?"* **Faro no dice cuánto dinero tienes** (sonaría a vigilancia): la cifra la ve el jugador en el indicador.

Las dos subidas de la placita son **del puesto**, no de la tasa. Abril sigue subiendo desde la segunda, para que el contador del primer salto no vuelva atrás. La caída grande la enseñan los saltos: el dólar con datos reales y los precios, a saltos.

### 4.5 Escena 5 — La elección

**Qué ve:** al salir de la placita ya oscurece y el barrio está a oscuras por el apagón. Viñeta IMG-008: al fondo de la calle, una sola ventana (o una puerta entreabierta) con luz cálida naranja.

`system`: *"Al salir de la placita ya oscurece. El barrio sigue sin corriente."* (objetivo: **Vuelve a casa**) · *"Al fondo de la calle, una sola ventana tiene luz. Naranja."*

Faro escribe a las 7:50, con la batería al 9 %.

Faro en Susurro: *"¿Quieres ver por qué pasa esto?"* · *"¿Ves esa luz? Ve hacia ella."*

Es una **luz en el apagón**, no un rayo: en Cuba un rayo pintado se lee como electricidad o "peligro, alta tensión". El rayo se reserva para el capítulo 4 (Lightning).

**Decisión:**
- **Seguir la luz** → 4.6 Fin del Prólogo.
- **Ignorar** → `system`: *"Te vas a casa. Ya lo mirarás otro día."* → 6. El bucle de "ignorar".

No se juzga la decisión en el momento. Ignorar es una opción válida del juego.

### 4.6 Fin del Prólogo

"Seguir la luz" lleva directo a `s7-cierre`, el chat de Faro en Susurro. Ya no hay diagnóstico (sección 7).

- Al seguir la luz se oculta el panel de objetivos (`objective: null` en `s7-cierre/l0`).
- `system`: *"Vas hacia la luz."* (`s7-cierre/l0b`, decidido el 10 de diciembre de 2026). Sale siempre, en cualquier mes. Se lee bien después de *"¿Ves esa luz? Ve hacia ella."*, de *"La luz sigue ahí."* (tras un salto), de *"Cada vez queda menos que derretir."* (tras dos) y de *"Esta vez, síguela."* (tras dos derrotas). Va antes de la nota de honestidad y de *"Mañana seguimos."*.
- **Si el jugador llegó aquí tras uno o dos saltos** (`salto >= 1`): `guide`: *"Ese dólar que viste subir mes a mes no es un cuento."* · *"Míralo en elTope. No me creas, compruébalo."* Así quien sigue la luz tras ignorarla sabe que la subida del dólar es real y se puede comprobar. Faro habla de la tendencia, no de cifras exactas (son aproximadas), y nunca nombra el juego (regla de inmersión, 9 de diciembre de 2026).
- `guide`: *"Mañana seguimos."* · *"Trae tus preguntas. Yo traigo las mías."* (último mensaje de Faro en Susurro, justo antes de la viñeta). La despedida "Duerme, {nombre}…" se quitó: repetía la noche de tormenta de la viñeta siguiente.
- **Cierre: el faro** (`s7-faro`). Viñeta IMG-009: el faro de El Morro en una noche de tormenta, con el haz naranja. Es la recompensa por seguir la luz: por fin se ve quién escribe y que hay alguien guiando. Sin `grayscale` y **sin indicador** (`hud`): la viñeta se ve limpia. Solo se llega por este camino, nunca desde la derrota.
  - `system`: *"Esa noche hay tormenta. El barrio sigue a oscuras."* · *"Pero sobre el mar gira una luz naranja."* · *"Ahora ves quién te escribe. Alguien alumbra el camino."*
- **"Fin del Prólogo"** (`s7-fin`): pantalla de título (`title_card`, esquema §8.3): fondo oscuro, el texto centrado y grande, sin imagen.
- **Portada del capítulo 1** (`s7-capitulo1`): viñeta IMG-010 (la imprenta que no para de sacar billetes) con el texto *"Capítulo 1: Lo que no alcanza"* abajo, **sobre una banda oscura del motor** (la imagen está llena hasta abajo; esquema §8.1). Sin indicador ni objetivo.
- Fin del capítulo (`next: end`) y paso al capítulo 1. **El motor ya no pone pantalla de cierre propia**: las dos pantallas finales están en el guion.

### 4.7 Pistas para no trabarse

Cada acción concreta que espera el guion (`await`) lleva una pista (`hint`): un globo de ayuda breve que aparece si el jugador lleva **unos 15 segundos sin avanzar**, o antes si toca un botón **"?"** discreto. Es ayuda opcional: no avanza la historia, no es la voz de Faro y no cambia el guion. En TuZona hay una pista por pantalla. Ver esquema §6.1.

| Dónde | Acción | Pista |
|---|---|---|
| E1 (`s1-telefono/l3`) | Tocar la notificación | *"Toca el aviso de arriba para leer el mensaje."* |
| E1 (`l14`) | Abrir Apklisto | *"Vuelve al inicio con Atrás y abre Apklisto."* |
| E1 (`l15`) | Instalar Susurro | *"Toca el buscador y escribe Susurro. Mira quién la publica y toca Instalar."* |
| E1 (`l16`) | Abrir Susurro | *"Toca Abrir, o el icono de Susurro en el inicio."* |
| E1 (`l17`) | Añadir el alias | *"Toca Añadir por alias y escribe: faro"* |
| E1 tras derrota (`l30`) | Tocar la notificación | *"Toca el aviso de arriba para leer el mensaje."* |
| E2 (`s2-pollo/l1`) | Tocar el anuncio | *"Toca el aviso de arriba para ver el anuncio."* |
| E3 (`s3-yunior/l9`) | Abrir TuZona | *"Vuelve al inicio con Atrás y abre TuZona."* |
| E3 y saltos (`await: pay`), inicio de TuZona | Elegir Transferir | *"Toca Transferir."* |
| … Transferir | Elegir la vía | *"Elige A un amigo o A una tarjeta."* |
| … escribir la tarjeta | Escribir la de Yunior | *"La tarjeta de Yunior está en su chat. Si no la tienes, vuelve con la flecha y elige A un amigo."* |
| … lista de amigos | Elegir a Yunior | *"Toca a Yunior."* |
| … formulario | Aceptar | *"Revisa los datos y toca ACEPTAR."* |
| E3 (`s3-tuzona/l3`, `l4`) | Reintentar | *"Toca Reintentar."* |
| E4 (`s4-mercado/l4`) | Tocar un precio | *"Toca el precio del arroz o el de los huevos."* |
| Saltos (`j1-despierta/l1` y `l3`, `j2-despierta/l1` y `l3`) | Tocar la notificación (Faro y Yunior) | *"Toca el aviso de arriba para leer el mensaje."* |

### 4.8 Objetivos visibles

Un **panel pequeño** arriba muestra en una línea lo que el protagonista quiere hacer ahora. Da estructura al día: el jugador sabe para qué va al cajero, a TuZona o a la placita. Campo `objective` en una línea; `null` oculta el panel (esquema §10). No es naranja (el naranja es de Faro) y no es una pista.

| Cuándo aparece | Objetivo |
|---|---|
| E1, la nevera vacía (`s1-nevera/l2`) | Consigue algo de comer |
| E2, al leer el anuncio de Yunior (`s2-pollo/l2`) | Consigue el paquete de pollo |
| E2, al quedar con Yunior en pagar en efectivo (`s2-pollo/l7`) | Saca efectivo en el cajero |
| E2, al salir del cajero sin efectivo (`s2-cajero/l3`) | Consigue el paquete de pollo |
| E3, al ir a TuZona (`s3-yunior/l9`) | Paga el pollo por TuZona |
| E3, tras el fallo (`s3-tuzona/l8`) | Compra huevos y arroz en la placita |
| E5, al anochecer (`s5-luz/l1`) | Vuelve a casa |
| Seguir la luz (`s7-cierre/l0`) | (se oculta) |
| Saltos: al empezar (`j*-amanecer/l1`) | (se oculta) |
| Saltos: mensaje de Yunior (`j*-despierta/l3`) | Saca efectivo en el cajero |
| Saltos: TuZona (`j*-tuzona/l1`) | Paga el pollo por TuZona |
| Saltos: placita (`j*-mercado/l1`) | Compra huevos y arroz en la placita |
| Derrota (`s8-derrota/l1`) | (se oculta) |

"Vuelve a casa" choca a propósito con la luz naranja: el objetivo dice una cosa y Faro, otra.

## 5. El indicador "Tu dinero"

Indicador fijo en una esquina de la pantalla, encima de cualquier app o viñeta, desde E4 hasta el final del Prólogo, salvo en la viñeta del faro y las dos pantallas finales, que se ven limpias. Se puede tocar para ampliarlo.

**Cambio de enfoque (8 de diciembre de 2026, tras jugar).** Antes mostraba "Tu salario": el salario subía un poco en pesos y la pérdida no se notaba. Ahora muestra **tu dinero** (el saldo en TuZona, el mismo que se ve en su inicio y en Balance), que **no cambia**, y el **precio del dólar**, destacado, que sube. Lo que baja, a la vista, es lo que alcanza a comprar.

**Contenido (compacto):**
```
Tu dinero · Marzo de 2026
7074 CUP
1 USD = 515 CUP          ← destacado
Alcanza para: 55 huevos · 22 lb de arroz
```

- **El dólar, destacado:** la línea "1 USD = 515 CUP" va más grande o en negrita. Cuando sube, muestra un instante una flecha hacia arriba. 515 → 590 → 730 → 975 en marzo, junio, septiembre y diciembre.
- **Ampliado** añade: *"Tasa informal en elTope"* (pie de la línea del dólar), *"En dólares: ≈ 13,73 USD"* y una línea discreta con la fuente (`salary.source_note`): *"Cifras aproximadas, basadas en la tasa informal publicada y en la ONEI."* (9 de diciembre de 2026: tasas y precios son estimaciones; elTOQUE no se nombra en pantalla.) Sin nombres de marcas: los nombres reales (elTOQUE, ONEI) van en el manual del alumno.

**Regla de diseño:** tu dinero en CUP **no se mueve** (7074 CUP, del salario medio de abril de 2026). El dólar sube y los precios suben más. Esa es la lección: *son los mismos pesos y cada vez compran menos.* Que el saldo no cambie también encaja con la historia: el dinero está en TuZona y no hay forma de sacarlo ni de gastarlo.

**Línea temporal.** El primer día es **marzo de 2026**. Cada "ignorar" salta unos tres meses: **junio**, **septiembre** y **diciembre de 2026**, que es la derrota. **Fecha fija, nunca "hoy":** los textos deben seguir siendo verdad en 2027 y después. El manual del alumno explicará cómo consultar la tasa actual en su fuente real. En cada salto, el indicador recorre los meses **uno a uno, como un contador** (por ejemplo: abril, mayo, junio), cada uno con su dólar.

**Valores por mes** (tu dinero: 7074 CUP fijos; tasa informal **estimada**, basada en elTOQUE, que **siempre sube**: 515 → 590 → 730 → 975; precios de productos, estimaciones con saltos grandes; decidido el 9 de diciembre de 2026: son cifras aproximadas, no datos exactos):

| Momento | 1 USD = … CUP | Tu dinero en USD | Huevo (CUP/unidad) | Arroz (CUP/lb) | Huevos | Arroz |
|---|---|---|---|---|---|---|
| Marzo, al entrar en E4 | 515 *(i)* | 13,73 | 127 | 319 | 55 | 22 lb |
| Marzo, E4, 1.ª subida del puesto | 515 | 13,73 | 135 | 340 | 52 | 20 lb |
| Marzo, E4, 2.ª subida del puesto | 515 | 13,73 | 140 | 355 | 50 | 19 lb |
| Abril | 530 *(i)* | 13,34 | 150 | 380 | 47 | 18 lb |
| Mayo | 545 **(d)** | 12,97 | 165 | 420 | 42 | 16 lb |
| **Junio (1.er salto)** | 590 *(i)* | 11,98 | 180 | 460 | 39 | 15 lb |
| Julio | 640 *(i)* | 11,05 | 200 | 510 | 35 | 13 lb |
| Agosto | 685 *(i)* | 10,32 | 220 | 560 | 32 | 12 lb |
| **Septiembre (2.º salto)** | 730 *(i)* | 9,69 | 240 | 620 | 29 | 11 lb |
| Octubre | 800 *(i)* | 8,84 | 270 | 690 | 26 | 10 lb |
| Noviembre | 955 **(d≈)** | 7,40 | 300 | 760 | 23 | 9 lb |
| **Diciembre (derrota)** | 975 **(d)** | **7,25** | 330 | 840 | **21** | 8 lb |

**(d)** dato real · **(d≈)** dato aproximado · *(i)* interpolado en línea recta entre datos reales (a mediados de mes). Los precios de productos y el saldo no llevan marca: son estimaciones del juego.

- **Una sola regla de redondeo:** USD = 7074 / tasa, **hacia abajo al céntimo**. Unidades hacia abajo (no se compra medio huevo). Precios en CUP al peso más cercano; en caso de empate (,5), hacia arriba.
- **Productos: estimaciones del juego, no datos.** Se usa el huevo por unidad porque se entiende mejor que "1 cartón". El punto de partida de marzo es el cartón de 30 a unos 3800 CUP (fuente de 2026), que da 127 CUP el huevo; el arroz parte de una estimación sin dato fiable (0,62 USD la libra a la tasa de marzo). Desde ahí, los precios **suben a saltos cada mes, más que la tasa**: en diciembre el huevo cuesta 2,6 veces lo de marzo y el dólar, 1,9 veces. Precios redondos, que nunca bajan. En marzo tu dinero compra casi dos cartones (55 huevos); en diciembre, menos de uno (21).
- La derrota **no cae a 0**: tu dinero termina valiendo unos 7,25 USD, casi la mitad que en marzo.

**El pollo de Yunior** (solo en el guion: chat y formulario de TuZona; no sale en el indicador para no llenarlo). Estimación del juego: un paquete de pollo, que sube como el huevo (×1,42 en junio, ×1,89 en septiembre), redondeado a 50 CUP. Por transferencia, un 15 % más, redondeado a 50. Guardado en `salary.sources.pollo`.

| Momento | En efectivo | Por transferencia (`transfer.amount`) |
|---|---|---|
| Marzo | 3000 CUP | 3450 CUP |
| Junio | 4250 CUP | 4900 CUP |
| Septiembre | 5650 CUP | 6500 CUP (casi todo tu dinero) |

**Datos guardados con su referencia.** El bloque `salary.sources` del guion guarda la fuente y la fecha de cada cifra base, los datos reales de partida (`points`, también el salario medio de la ONEI que cita Faro en la derrota), de dónde sale cada mes (`months`) y los precios del pollo (`pollo`).

| Dato | Valor | Fuente | Fecha |
|---|---|---|---|
| Tasa informal | 500 · 545 · > 750 (promedios) · 850 · 900 · ~955 · 975 | elTOQUE, TRMI (en el juego, elTope) | 10 feb · 13 may · finales de sep · finales de oct · 2 nov · mediados de nov · 7 dic de 2026 |
| Salario medio (solo en la derrota y como origen del saldo) | 7074 · 7354 CUP | ONEI | abril · agosto de 2026 |
| Huevo | ~3800 CUP el cartón de 30 | Fuente de 2026 | Sin fecha exacta |
| Arroz | 319 CUP la libra (estimación) | Sin dato fiable | — |
| Paquete de pollo | 3000 CUP en efectivo (estimación) | Sin dato | — |

> **Se puede publicar con meses estimados.** La tasa es **un valor de referencia del juego** (elTope, ficticio) y no depende de datos reales (decidido el 9 de diciembre de 2026); `salary.sources` guarda de qué datos reales se inspiró, como nota histórica. Pendiente sin prisa (REVISAR): fijar la fuente y la fecha del cartón de huevos, buscar un dato real del arroz y del paquete de pollo (y su peso) para el punto de partida. El manual del alumno cita elTOQUE y la ONEI como fuentes reales.

> **Nota de honestidad** (9 de diciembre de 2026): la tasa es una **estimación** basada en elTOQUE (algunos meses son dato, otros interpolados; siempre sube) y el salario medio sale de la ONEI. El saldo, los precios de los productos y del pollo, y las dos subidas del puesto en E4 son estimaciones. La pantalla lo dice: *"Cifras aproximadas, basadas en la tasa informal publicada y en la ONEI."* Cuando Faro dice que algo "no es un cuento" o "no me lo invento", habla **solo de la subida del dólar y del salario medio**, nunca de cifras exactas ni de los huevos, el arroz o el pollo: en la derrota (§6.2), *"No me lo invento."*; al seguir la luz tras un salto (§4.6), *"Ese dólar que viste subir mes a mes no es un cuento."* Faro nunca nombra el juego.

## 6. El bucle de "ignorar"

### 6.1 Los saltos de tres meses

Cada vez que el jugador ignora la luz, pasan unos tres meses y vuelve a empezar un día igual, más corto y peor. Es **el mismo arco en versión corta**: amanece (IMG-001 en gris, en dos tiempos: *"Tres meses después."* y, tras el contador, *"Junio. Amanece… Sin corriente otra vez."*), pantalla de bloqueo sin narrar (6:40 y la batería del salto), Faro, la nevera vacía (pensamiento), el mensaje de Yunior con los precios, el cajero sin efectivo, TuZona y la placita.

- **Duración:** unos 60–90 segundos. Cada escena se reduce a una pantalla o una viñeta.
- **El indicador** ya está desde el principio. En la viñeta del amanecer corre como un contador mes a mes con goteo (por ejemplo, abril → mayo → junio): tu dinero sigue igual, el dólar sube con su flecha y lo que alcanza a comprar baja delante del jugador.
- **Objetivos:** se ocultan al empezar y vuelven con el mismo orden: Saca efectivo en el cajero → Paga el pollo por TuZona → Compra huevos y arroz en la placita → Vuelve a casa (§4.8).
- **Lo que cambia en cada salto:**

| | 1.er salto: junio de 2026 | 2.º salto: septiembre de 2026 |
|---|---|---|
| Amanecer (IMG-001 en gris) | *"Tres meses después."* · contador abril → junio · *"Junio. Amanece… Sin corriente otra vez."* | *"Tres meses después."* · contador julio → septiembre · *"Septiembre. Amanece… Sin corriente otra vez."* |
| Pantalla de bloqueo (sin narrar) | 6:40 · 17 % | 6:40 · 11 % |
| Mensaje de Faro (ya en Susurro) | *"¿Notas algo en tu dinero? ¿Alcanza para más?"* | *"¿Notas que se repite?"* |
| La nevera (pensamiento) | *"La nevera, vacía otra vez."* | *"La nevera, vacía otra vez."* |
| Yunior (TeVeoTodus) | *"¿Te guardo pollo? 4250 en efectivo. Por transferencia, 4900."* | *"¿Te guardo pollo? 5650 en efectivo. Por transferencia, 6500."* |
| Cola | *"Tienes a 40 personas delante."* · *"Llegas al cajero. Otra vez: SIN EFECTIVO."* | *"Ya ni hay cola. Nadie espera que tenga."* |
| TuZona | Pollo a Yunior por 4900 CUP; mismo error; el glitch naranja se ve más grande | Pollo a Yunior por 6500 CUP; el glitch tapa media pantalla |
| Placita | *"La placita. Todo cuesta más que en marzo. Tu dinero sigue igual."* | *"Un puesto ya no abrió. Los demás cambiaron los precios otra vez."* |
| Faro, al final | *"La luz sigue ahí."* | *"Cada vez queda menos que derretir."* |

- Las viñetas se reutilizan con un filtro más gris en cada salto (no hacen falta imágenes nuevas; la nevera no se repite como viñeta, solo como pensamiento, para no alargar el salto). El naranja de los glitches, en cambio, se hace más visible: el fallo se nota más. Cada glitch sigue durando menos de medio segundo.
- Al final de cada salto, la misma elección de E5.

### 6.2 La derrota

Ocurre si el jugador ignora la luz en septiembre (tercera vez que lo ignora).

**Cómo se ve (sin humillar):**
1. `system`: *"Tres meses después."* Viñeta IMG-011: el cuarto de IMG-001, todo gris; el móvil apagado sobre la mesa.
2. El indicador ocupa el centro de la pantalla y corre octubre → noviembre → diciembre. Se para en diciembre de 2026: **7074 CUP · 1 USD = 975 CUP · alcanza para 21 huevos · 8 lb de arroz** (≈ 7,25 USD, casi la mitad que en marzo). No cae a 0. Los mismos pesos del primer día, y lo que menos compran.
3. `system`: *"Diciembre de 2026."* La pantalla se queda quieta hasta que el jugador toca. Nada de "GAME OVER", sonidos de error ni rojo.

**Qué mensaje deja.** Faro en Susurro, sin dramatismo:

- *"En diciembre de 2026, el dólar estaba a unos 975 pesos en la calle. En marzo, a unos 515."*
- *"Un salario medio valía unos siete dólares y medio."* (7354 CUP de la ONEI / 975.)
- *"No me lo invento. No me creas, compruébalo."* (Se refiere al dólar y al salario medio, no al saldo ni a los precios. Sin nombrar el juego.)
- *"Tienes los mismos pesos que en marzo. Valen casi la mitad."* (13,73 → 7,25 USD.)
- *"No se fue de golpe. Se fue mes a mes."*
- *"No es culpa tuya que el dinero se derrita."* · *"Pero mirar a otro lado tampoco lo para."*
- *"Te vuelvo a escribir. Esta vez, mira."*

Botón: **Empezar otra vez**.

### 6.3 Reiniciar

- Se vuelve a **marzo de 2026, escena 1**, con todos los valores de la tabla reiniciados.
- **Se conservan** el nombre y el género. No se repite la creación del personaje.
- **Saltar escenas ya vistas:** cada escena ya vista muestra un botón **Saltar** visible desde el primer segundo. Saltar lleva a la escena siguiente con el mismo estado que si se hubiera jugado (por ejemplo, Faro ya se llama Faro en Susurro). La elección de E5 **no se puede saltar**.
- Si se salta todo, el camino hasta E5 dura menos de 30 segundos.
- El panel de objetivos se vacía, y la hora y la batería vuelven a 6:40 y 23 %.
- **Se conservan las apps instaladas** (Susurro) **y los contactos** (Faro, ya con su nombre); solo se vacían los mensajes. Tras una derrota, E1 empieza ya en Susurro con *"Despierta, {nombre}. Otra vez."* y se salta el paso de TeVeoTodus a Susurro, la instalación y la advertencia, ya vistos (ver final de §4.1).
- **Tras dos derrotas** (`derrotas >= 2`), en el siguiente intento Faro da una pista más clara en cada E5, antes de la elección: *"Ya lo viste antes. Mirar a otro lado no lo para."* · *"Esta vez, síguela."*
- No hay límite de reinicios ni otro castigo acumulado.

## 7. Banco de preguntas (sin uso)

**Decidido (10 de diciembre de 2026), tras jugar:** el Prólogo ya no tiene diagnóstico. La pantalla "Diagnóstico del fallo" (con "Empezar" y "Ahora no") cortaba la historia justo después de seguir la luz y se sentía forzada. Tampoco pasa al chat de Faro: se quita. Seguir la luz lleva directo al cierre (§4.6).

**Y el capítulo 9 tampoco tiene prueba final** (decisión de la persona, 10 de diciembre de 2026: sin una prueba pesada, porque ese capítulo tiene mucha emoción y Faro ya se va despidiendo en capítulos anteriores). Las 8 preguntas se conservan en `content/chapters/00-prologue/questions.yaml` (conjunto `diagnostic`) como **banco sin uso**: ningún guion lo abre. Puede servir más adelante (talleres, repaso).

### 7.1 Las preguntas

**8 preguntas, una por capítulo del 1 al 8.** Unos 2–3 minutos. Se describen aquí porque viven en el `questions.yaml` del Prólogo.

- Formato: opción múltiple con 3 o 4 respuestas, **más siempre "No lo sé"**. "No lo sé" se cuenta aparte, para no confundir adivinar con saber.
- Se pregunta por situaciones, no por definiciones. **Los términos se nombran pero no se explican** (semilla, Lightning, mint, hardware wallet, on-chain); "No lo sé" cubre a quien no los conoce.
- ~~**No se usa la palabra "Bitcoin"** (llega en el capítulo 1).~~ **Regla quitada** (decisión de la persona, 10 de diciembre de 2026): las preguntas ya no se hacen antes del capítulo 1. Hoy dicen "un dinero digital"; se puede cambiar si el banco se usa.

| # | Capítulo | Qué mide |
|---|---|---|
| 1 | 1 Lo que no alcanza | Por qué suben los precios cuando se imprime mucho dinero |
| 2 | 2 El libro de todos | Enunciado: *"Existe un dinero digital del que solo habrá 21 millones de monedas. ¿Quién puede decidir crear más?"* Opciones: el gobierno · quien lo creó · los mineros · nadie por su cuenta: haría falta que casi todos los que usan la red aceptaran cambiar las reglas (correcta) · No lo sé |
| 3 | 3 El poder de las palabras | Qué hacer si alguien te pide tu semilla (las 12 palabras de tu wallet) o una palabra de ella |
| 4 | 4 Rayo | Para qué sirve Lightning (pagos pequeños, rápidos y baratos) |
| 5 | 5 Apagón | Qué riesgo tiene guardar dinero en una mint de Cashu |
| 6 | 6 Timbiriche | A quién protege la garantía en un intercambio entre personas (sobre todo a quien compra: lo que compra queda bloqueado antes de que pague) |
| 7 | 7 Anzuelo | Reconocer una señal de estafa (urgencia, enlace, pedir la semilla) |
| 8 | 8 Fortaleza | Por qué una transacción on-chain paga comisión |

El Prólogo y el capítulo 9 no tienen pregunta propia. La prueba mide lo aprendido del capítulo 1 al 8.

## 8. Imágenes necesarias

Reglas para todas: ilustración plana o cómic; **primera persona**; el protagonista **nunca se dibuja** (como mucho, sus manos, sin rasgos que marquen género); **sin texto** (ni letreros, ni números, ni marcas legibles); el mundo fiat desaturado y lo que anuncia el cambio, naranja; barrio ficticio inspirado en Cuba; WebP ligero; formato vertical para teléfono.

| Id | Escena | Qué muestra |
|---|---|---|
| IMG-001 | E1 | Amanecer durante un apagón. Cuarto pequeño a oscuras, luz azul gris por una persiana, un ventilador parado. En primer plano, dos manos sostienen un móvil cuya pantalla ilumina un poco la escena (la pantalla, vacía o borrosa). |
| IMG-003 | E2 | La cola del cajero vista desde el final: una fila larga de gente en la acera de una calle de barrio, sol de mañana, el cajero al fondo, lejos. Gente con jabas, una persona mayor con sombrilla. Cansancio, no caricatura. |
| IMG-004 | E2 | La misma cola, una hora después y más cerca del cajero. Sol más alto, sombras cortas; gente sentada en el contén, alguien se abanica con la mano. |
| IMG-005 | E2 | Primer plano en primera persona frente al cajero. La pantalla en gris con un icono sencillo de billete tachado (sin letras). Una mano a punto de tocar el teclado. |
| IMG-006 | E4 | Fondo de un mercado de barrio **con desabastecimiento**: puestos casi vacíos, tablas desnudas, cajas y sacos vacíos; lo poco que hay es un saco de arroz a medias, uno o dos cartones de huevo y unas pocas viandas; un vendedor sentado esperando. **Sin precios ni tablillas**: la app pone los precios en tarjetas en una zona fija de la pantalla, fuera de la imagen. Dejar el tercio superior o inferior tranquilo (poco detalle) para que las tarjetas no tapen nada importante. Ligeramente desaturado. |
| IMG-007 | E4 | En primera persona, en el puesto de IMG-006: una mano entrega al vendedor un fajo grueso de billetes contados y recibe a cambio un solo cartón de huevos **y una bolsita de arroz pequeña** (que se vean las dos compras del objetivo "Compra huevos y arroz en la placita", y lo poco que alcanza). Billetes estilizados, sin cifras, rostros ni textos legibles (no reproducir billetes reales). Desaturado. |
| IMG-008 | E5 | La calle del barrio al salir del mercado, al anochecer y en apagón: casas y postes a oscuras, cielo azul gris apagado. Al fondo de la calle, una sola ventana (o una puerta entreabierta) con luz cálida naranja que se derrama un poco sobre la acera. Es el único color vivo de la viñeta. Nada de rayos, chispas ni cables con corriente. Sin panel solar ni planta a la vista: no se explica de dónde sale la luz. |
| IMG-002 | E1 (`s1-nevera`) | La nevera vacía, en primera persona: la puerta abierta de un refrigerador viejo, apagado por el apagón (sin luz interior), con las baldas vacías; como mucho, una jarra de agua o un pomo vacío. Una mano sujeta la puerta, sin rasgos que marquen género. Luz de amanecer azul gris, como IMG-001. Sin texto ni marcas legibles. |
| IMG-011 | Derrota | El mismo cuarto de IMG-001, en gris total. El móvil apagado sobre una mesa. Una ventana con luz de mañana. Tranquilo, no dramático. |
| IMG-009 | Cierre (`s7-faro`) | El faro de El Morro de La Habana en una noche de tormenta, con el haz naranja atravesando la lluvia y las olas rompiendo contra la fortaleza. El haz y los bordes iluminados son el único naranja: es la luz de Faro. Vertical 9:16. **Excepción consciente** a "sin monumentos reconocibles": Faro es un símbolo. Ya está en la app (`assets/images/IMG-009.webp`). |
| IMG-010 | Portada del capítulo 1 (`s7-capitulo1`) | **La imprenta:** una vieja imprenta que escupe una tira de billetes sin parar; los billetes se amontonan por el suelo y un hombre los barre con una escoba como si fueran basura; fajos apilados al fondo. Billetes estilizados, sin cifras, rostros ni textos legibles. Sin naranja. El título "Capítulo 1: El dinero que se derrite" va en el guion y el motor lo pone sobre una banda oscura abajo. **Aceptada** (hecha por la persona). |

**Iconos y avatar, ya en la app:** la persona los hizo con ChatGPT; están como imágenes de 192 px en `app/assets/icons/` (`tuzona`, `teveotodus`, `susurro`, `faro`), y los originales se guardan fuera del repositorio. El avatar de Faro es un recorte de IMG-009 (la linterna de El Morro con el haz naranja) en un círculo oscuro. TeVeoTodus es un pájaro rojo con cara de sospecha y pico negro; Susurro, una silueta blanca que susurra tapándose la boca, sobre violeta oscuro; TuZona, un círculo azul con "TZ". Ninguno se parece a un banco ni a una mensajería real. **Falta el icono de Apklisto** (una oruga; lo hace la persona, sin copiar el logo de Apklis). Ajustes puede usar un icono genérico de engranaje del propio motor. Los saltos y la pantalla de derrota reutilizan imágenes con filtros: no piden imágenes nuevas.

## 9. Cambios necesarios en el esquema

El Prólogo no cabe del todo en el esquema actual de [script.md](../content/schema/script.md). Esto es lo imprescindible:

1. **Apps:** añadir `teveotodus` y `susurro` a los valores de `app:`, y también `home` (pantalla de inicio), `apklisto` (tienda) y `settings` (Ajustes). `tuzona` tiene una **propiedad** que el motor aplica siempre: la acción de pagar muestra la ruedita de carga (`loading`) hasta el siguiente toque. Susurro **no** borra mensajes.
2. **Estado y condiciones** (`set:` / `if:`, ya previstos): `salto` (0 = marzo, 1 = junio, 2 = septiembre, 3 = diciembre) y `derrotas` (0, 1, 2 o más). Con eso se resuelven los saltos, el "Otra vez." del reinicio, la pista tras dos derrotas y la línea de honestidad de §4.6.
3. **Datos del indicador y `hud`:** un bloque de datos por momento (tasa, precios, saldo, con fecha de referencia y fuente) en el propio `script.yaml`, y un campo de escena `hud: salary` que enciende el indicador desde E4. Cada momento lleva además `label` (el mes que muestra el indicador) y puede llevar `cup` (el saldo de ese mes); en el Prólogo no lo lleva: el saldo es fijo (`salary.cup`, 7074 CUP). `{salario}` muestra ese saldo. **Sin placeholders nuevos.** Ver punto 26.
4. **Efectos:** `effect:` en líneas o escenas, solo tres: `glitch`, `melt` (goteo de precios y del indicador, también el contador de meses) y `grayscale` (saltos).
5. **Acciones del jugador:** `await:` en una línea, para esperar a que el jugador toque un botón concreto: abrir una notificación, abrir una app desde la pantalla de inicio (`{app: …}`), instalar una app en Apklisto (`{install: …}`), confirmar el alias, **Pagar**, **Reintentar** o la tarjeta de un producto. Nada de gestos libres.
6. **Notificaciones:** `notify:` en una línea: banner simple arriba de la pantalla con la app, el remitente y el texto. Con `from:`, el banner muestra ese remitente (texto simple, por ejemplo "Grupo del barrio") en lugar del nombre del `speaker`.
   - **Regla de `from`** (8 de diciembre de 2026, tras jugar): una línea con `from` es un globo en el chat de ese nombre, recibido (aunque hable `system`) o enviado (si habla `player`), con `sender` encima si es un grupo. Va con o sin `notify`. Ver esquema §2.2.
7. **Creación del personaje:** `kind: setup` con un `input:` en la línea (nombre y género).
8. **Prueba:** `kind: quiz` que apunte a un conjunto de `questions.yaml`, sin mostrar resultados y con la opción "Ahora no". El Prólogo ya no lo usa (diagnóstico quitado el 10 de diciembre de 2026) y el capítulo 9 tampoco (sin prueba final, 10 de diciembre de 2026): queda en el esquema, sin uso.
9. **El mercado:** `kind: comic` con `overlays:` (las tarjetas de precio en una zona fija). Los textos viven en el YAML, no en el código.
10. **Fin del capítulo y derrota:** `next: end` y `next: lose`, que reinicia el capítulo.
11. **Saltar escenas vistas:** comportamiento del motor, con `skippable: false` para la elección de E5.
12. **`goto` en líneas normales** (ya previsto), para que las respuestas de E1 vuelvan al mismo hilo.
13. **El teléfono (`phone:`):** bloque arriba del guion con las apps instaladas al empezar (`installed`), lo que ofrece Apklisto (`store`) y los chats de ambiente de cada mensajería (`chats`). Las apps instaladas y los contactos añadidos por alias se conservan tras `lose`; solo se vacían los mensajes. Lo comprueba `lint-content` (ver [script.md](../content/schema/script.md) §2.1).
14. **Pantalla de cierre:** sustituido por el punto 25: `next: end` ya no muestra pantalla propia; "Fin del Prólogo" y la portada del capítulo 1 van en el guion.
15. **TuZona, transferir** (8 de diciembre de 2026): bloque de escena `transfer: {to, amount, note}` con los datos del formulario. `await: pay` pasa a ser "tocar **ACEPTAR**" en el formulario. Ver esquema §2.3.
16. **Grupos con nombres** (8 de diciembre de 2026): campo `sender:` (texto simple) en las líneas con `notify` + `from` de un grupo y en `phone.chats.*[]`. Ver esquema §2.1 y §7.
17. **Viñetas como cómic** (8 de diciembre de 2026): imagen sola, y al tocar se oscurece y el texto sale abajo. Solo motor; sin campo nuevo. Ver esquema §8.1.
18. **Tarjeta y amigos en TuZona** (8 de diciembre de 2026): en `transfer`, `card` (la única tarjeta que funciona; nunca pasa Luhn), `card_error` (aviso con otro número) y `friends` (lista de "A un amigo"). Ver esquema §2.3.
19. **Pistas** (8 de diciembre de 2026): `hint:` en las líneas con `await`; con `await: pay`, un mapa por pantalla de TuZona (`home`, `transfer`, `card`, `friends`, `form`). El globo sale tras unos 15 s sin progreso o al tocar "?". Ver esquema §6.1.
20. **El aro naranja de las guías late** (8 de diciembre de 2026): crece y se encoge suavemente. Solo motor; sin campo nuevo. Ver esquema §2.2.
21. **Barra de estado y pantalla de bloqueo** (8 de diciembre de 2026, tras jugar): campos de escena `clock` ("6:40") y `battery` (23). La pantalla de bloqueo no narra. Ver esquema §2.4. Pendiente en lint-content.
22. **Objetivos visibles:** campo de línea `objective` (una línea de texto; `null` oculta el panel). Ver esquema §10 y §4.8. Pendiente en lint-content.
23. **Pensamientos:** `thought: true` en una línea de `player`: nube de pensamiento, no mensaje. Ver esquema §11. Pendiente en lint-content.
24. **Pantalla de título:** `title_card: true` en una escena `comic` sin imagen ("Fin del Prólogo"). Ver esquema §8.3. Pendiente en lint-content (hoy avisa de cómic sin imagen).
25. **Fin del capítulo:** `next: end` ya no muestra pantalla de cierre del motor; las pantallas finales van en el guion. Ver esquema §1.
26. **Indicador "Tu dinero":** el bloque `salary` (mismo nombre) muestra el saldo fijo, el dólar destacado ("1 USD = 515 CUP", el motor compone la línea) y "Alcanza para". Campos nuevos `usd_label` y `buys_label`; `sources.pollo` como clave libre. Ver esquema §4. Pendiente en lint-content (`usd_label`, `buys_label`).
27. **Solo motor, sin campo nuevo:** en la placita, el precio viejo se tacha y el nuevo sale destacado con flecha hacia arriba (esquema §8.2); la ruedita de TuZona se para sola a los 5 s (esquema §2); Balance muestra el saldo; las tarjetas del formulario se ven completas (esquema §2.3).

No hace falta tocar el esquema para el nombre del contacto: habla `unknown` hasta "Ya viste el alias" y `guide` desde ahí; el motor muestra el nombre de cada personaje según `characters.yaml`. **No hay `timeout:`.** Solo llegan solos los mensajes de un chat a la vista, con la pausa de lectura que pone el motor.

## 10. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona que lee a ritmo normal en las cinco escenas y el cierre (tres personas, en un Android de gama baja); la estimación es de 5–8 minutos (referencia; no es un límite).
- [ ] Desde cualquier escena se llega a E5; desde E5, a los dos finales.
- [ ] La cola del cajero no tiene minijuego: solo viñetas y mensajes.
- [ ] Queda claro por qué se va al cajero: hambre, nevera vacía y el pollo de Yunior, más barato en efectivo.
- [ ] En E3 queda claro qué se intenta pagar: el paquete de pollo de Yunior, por transferencia en TuZona y más caro que en efectivo. En junio y septiembre el formulario muestra el importe por transferencia de ese momento (4900 y 6500 CUP).
- [ ] El panel de objetivos cambia en el orden de §4.8, también en los saltos, y nunca tapa el indicador, las tarjetas ni el recuadro de las viñetas.
- [ ] Los pensamientos del protagonista salen como nube y no aparecen como mensajes en ningún chat.
- [ ] La pantalla de bloqueo solo muestra hora, batería y notificaciones; la barra de estado cambia de hora y batería entre escenas.
- [ ] La ruedita de TuZona se para sola a los 5 segundos y muestra el error.
- [ ] TuZona se navega como una app bancaria: inicio con cuadrícula → Transferir (cuatro opciones) → A un amigo (lista con Yunior) / A una tarjeta (escribir el número) → formulario → ACEPTAR → ruedita.
- [ ] En el chat de Yunior, el jugador elige entre pedir la tarjeta o pagar por amigos, y las dos vías llevan al mismo fallo.
- [ ] En "A una tarjeta", solo funciona la tarjeta de Yunior; cualquier otro número muestra "Tarjeta no válida. Revisa el número." y deja volver a intentarlo.
- [ ] El número de tarjeta de Yunior no pasa la verificación de Luhn.
- [ ] Sin la tarjeta (otra vía, escena saltada o tras una derrota), "A un amigo" siempre lleva a Yunior: nadie se queda sin salida.
- [ ] Cada acción que espera el guion tiene pista; el globo aparece tras unos 15 s sin progreso o al tocar "?", y no avanza la historia.
- [ ] El aro naranja que resalta Atrás late suavemente, sin parpadear.
- [ ] Los servicios de decorado de TuZona, y "A una cuenta" y "A una de mis tarjetas", muestran "Servicio no disponible." y no sacan al jugador de la pantalla en la que está.
- [ ] En el formulario de TuZona, la tarjeta del destinatario es la de Yunior, completa, y la de origen sale con datos ficticios, completa; el móvil del destinatario, opcional, sale vacío.
- [ ] Los mensajes de vecinos (Yoandri, Yunior) salen como globos recibidos en su chat, con el nombre encima en los grupos; nunca como texto gris de sistema.
- [ ] En E2, el jugador escribe a Yunior por privado ("Hola. ¿A cuánto el paquete de pollo?") antes de que Yunior conteste; en E3 le dice que fue al cajero y no hay efectivo.
- [ ] En una mensajería, Atrás va de la conversación a la lista de chats y de la lista a la pantalla de inicio; el resaltado guía en los dos pasos.
- [ ] Las viñetas se ven primero solas; al tocar, se oscurecen y el texto aparece abajo, sin tapar las tarjetas ni el indicador.
- [ ] En los grupos de TeVeoTodus cada mensaje muestra quién lo escribe.
- [ ] La historia solo avanza sola en un chat a la vista: sus mensajes llegan tras una pausa de lectura y un toque la acorta. Los pensamientos, las decisiones, los banners sin abrir y las viñetas esperan un toque. "No contestar" e "Ignorar" son botones, y la instalación de Susurro solo tiene una animación breve.
- [ ] El teléfono tiene pantalla de inicio y botón Atrás; no hay barra inferior. Al empezar están TeVeoTodus, TuZona, Apklisto y Ajustes, y Susurro aparece al instalarla.
- [ ] TeVeoTodus y Susurro abren en su lista de chats; los mensajes se quedan. TeVeoTodus no muestra contadores tipo "99+".

**Contenido**
- [ ] Todo texto con género tiene `m`, `f` y `n`, y la `n` es neutra de verdad.
- [ ] Faro nunca habla de sí con género.
- [ ] No aparece ningún nombre, frase ni imagen de la película. "Matrix" y "déjà vu" los detecta `lint-content` (están en forbidden-terms.yaml).
- [ ] **Revisión manual:** la palabra "Bitcoin" no aparece en el guion del Prólogo (el lint no lo comprueba por capítulo). `questions.yaml` ya no tiene esa regla (10 de diciembre de 2026).
- [ ] No aparece ningún banco ni mensajería real: solo TuZona, TeVeoTodus, Susurro, Apklisto y elTope. (Zapya se nombra como canal por el que no instalar apps.)
- [ ] `lint-content` pasa sin errores con `script.yaml` y `questions.yaml`.

**Seguridad del alumno**
- [ ] Ningún personaje pide tocar un enlace. Faro da un alias y el jugador abre la app.
- [ ] Solo se instalan apps desde Apklisto, buscadas por el jugador. Antes de instalar se advierte de no instalar nunca una APK que te pase un desconocido (por Zapya, por un chat o con un enlace) y de fijarse en quién publica la app, porque en la tienda también hay copias. La ficha de Apklisto muestra el desarrollador.
- [ ] "App" se usa en general; "APK", solo para el archivo que se pasa de un teléfono a otro.
- [ ] En el Prólogo, Faro no pide dinero, datos personales, códigos, fotos ni ninguna palabra de la semilla.
- [ ] Faro avisa en Susurro: *"Si un desconocido te pide cambiar de app, desconfía."* · *"De mí también. No me creas, compruébalo."*

**Imágenes**
- [ ] Ninguna imagen tiene texto ni muestra al protagonista.
- [ ] Las tarjetas de precio del mercado están en una zona fija de la interfaz y se ven bien en pantallas 16:9, 18:9 y 20:9.
- [ ] La viñeta del faro (IMG-009) sale solo al final del camino de seguir la luz, después de `s7-cierre`, sin indicador encima, y nunca en la derrota ni al empezar.
- [ ] Tras el faro salen "Fin del Prólogo" (pantalla de título) y la portada "Capítulo 1: Lo que no alcanza" con IMG-010, los dos textos leídos del guion.

**Indicador**
- [ ] Aparece en E4 y se queda fijo hasta el final del Prólogo, salvo en la viñeta del faro y las dos pantallas finales.
- [ ] Dice "Tu dinero"; la cifra en CUP no cambia; el dólar, destacado, sube con flecha; lo que alcanza a comprar baja, siguiendo la tabla de la sección 5, también dentro de E4.
- [ ] En la placita, el precio viejo se ve tachado y el nuevo destacado con flecha hacia arriba.
- [ ] TuZona (inicio y Balance) muestra el mismo saldo que el indicador.
- [ ] Faro nunca dice cuánto dinero tiene el protagonista.
- [ ] En cada salto, el indicador muestra los meses uno a uno, cada uno con su dólar.
- [ ] La derrota termina en diciembre de 2026 (1 USD = 975 CUP, tu dinero ≈ 7,25 USD), no en 0.
- [ ] Todos los USD siguen la misma regla (hacia abajo al céntimo).
- [ ] Las cifras están guardadas con su fecha de referencia y su fuente, los meses interpolados están marcados y los precios de productos figuran como estimaciones del juego.
- [ ] Los precios de productos suben más que la tasa en el acumulado desde marzo y nunca bajan; las unidades nunca suben.
- [ ] Cuando Faro dice que algo no se lo inventa, se refiere solo al dólar y al salario medio. Ningún personaje nombra el juego, el Simulador ni la práctica.
- [ ] Ninguna pantalla ni frase dice que las tasas o los precios son datos reales exactos: son cifras aproximadas.

**Bucle de ignorar**
- [ ] Ignorar tres veces lleva a la derrota; seguir la luz en cualquier salto lleva al cierre con Faro.
- [ ] Cada salto dura 90 segundos o menos. (Regla de ritmo, no de duración: se mantiene aunque la duración del capítulo sea solo una referencia; decidido por la persona el 9 de diciembre de 2026.)
- [ ] La derrota no usa "GAME OVER", rojo ni sonidos de error, y deja el mensaje de Faro de la sección 6.2.
- [ ] Al reiniciar se conservan el nombre y el género, y cada escena vista se puede saltar menos la elección.
- [ ] Tras dos derrotas, Faro da la pista más clara en el siguiente intento.
- [ ] Si se sigue la luz tras un salto, Faro dice que la subida del dólar no es un cuento y que se puede comprobar en elTope.
- [ ] Ningún texto de pantalla dice "hoy" refiriéndose a diciembre de 2026: la fecha va fija.
- [ ] Al ampliar el indicador se ve la línea de fuente, sin nombres de marcas.

**Sin diagnóstico**
- [ ] Seguir la luz lleva directo a `s7-cierre`: no sale la pantalla "Diagnóstico del fallo" y no se guardan respuestas.
- [ ] Ajustes, "Mis notas" y la libreta no ofrecen ningún diagnóstico pendiente.

**Técnica y accesibilidad**
- [ ] Los glitches duran menos de medio segundo y no parpadean más de 3 veces por segundo.
- [ ] Las animaciones (goteo, glitch, instalación) van fluidas en un Android de 2–3 GB de RAM.
- [ ] Si se cierra la app a mitad, se retoma en la misma escena y el mismo salto.
- [ ] Todo funciona sin conexión.

## 11. Preguntas abiertas para la persona

1. **Decidido (7 de diciembre de 2026):** el indicador "Tu salario" se ve en todo el juego, por ahora. (Desde el 8 de diciembre de 2026 se llama "Tu dinero": ver abajo.)

~~**Decidido:** las preguntas del diagnóstico tampoco usan la palabra "Bitcoin".~~ Quitado (decisión de la persona, 10 de diciembre de 2026): el banco de preguntas ya no se usa antes del capítulo 1.

**Decidido (8 de diciembre de 2026):** cada "ignorar" salta unos tres meses (marzo → junio → septiembre → diciembre de 2026); el salario sube un poco (sustituido tras jugar: ahora el saldo es fijo y destaca el dólar); la derrota termina en la cifra aproximada de diciembre de 2026 (≈ 7,5 USD), no en 0. (9 de diciembre de 2026: tasas estimadas que siempre suben, 515 → 590 → 730 → 975, y precios estimados con saltos grandes; ya no se presentan como datos reales exactos.) El aviso del grupo del barrio llega por TeVeoTodus con `from: Grupo del barrio`. Todos los USD se redondean hacia abajo al céntimo.

**Decidido (8 de diciembre de 2026):** los precios de productos son estimaciones del juego y suben a saltos cada mes, más que la tasa. Se puede publicar con meses interpolados de tasa y salario, siempre marcados.

**Decidido (8 de diciembre de 2026):** fecha fija en lugar de "hoy" (la derrota habla de diciembre de 2026 en pasado; el manual explica cómo consultar la cifra actual). El indicador ampliado muestra una línea de fuente sin marcas. La ventana con luz de IMG-008 va sin panel solar.

**Decidido (8 de diciembre de 2026):** en el Prólogo, la mensajería de todos los días y por la que Faro escribe primero es **TeVeoTodus**. Desde el 10 de diciembre de 2026 es también la única mensajería común del juego.

**Decidido (8 de diciembre de 2026), tras jugar la primera versión:** el teléfono funciona como un Android (pantalla de inicio con iconos y botón Atrás, sin barra inferior). Al empezar vienen instaladas TeVeoTodus, TuZona, Apklisto y Ajustes (y, desde el 10 de diciembre de 2026, Mensajes y Balsa). Susurro se instala desde **Apklisto** (parodia de Apklis; su icono es una oruga). Las apps se irán instalando así en todo el juego: el teléfono es el mapa del progreso. TeVeoTodus y Susurro abren en su lista de chats y los mensajes se quedan: Susurro ya no borra mensajes. TeVeoTodus, sin contadores "99+".

**Decidido (8 de diciembre de 2026), cierre:** "Trae tus preguntas. Yo traigo las mías." pasa a ser el último mensaje de Faro en Susurro (final de `s7-cierre`). La viñeta del faro termina con "Capítulo 1: Lo que no alcanza" (título cambiado el 10 de diciembre de 2026; antes "El dinero que se derrite"), que es también el texto de la pantalla de cierre, leído del guion. La viñeta del faro va sin indicador.

**Decidido (8 de diciembre de 2026), E3:** lo que se intenta pagar en TuZona es un cartón de huevos (después, tras jugar, un paquete de pollo) que anuncia Yunior en *Compra y venta del barrio*; sin efectivo, se le transfiere por TuZona y falla, y por eso en E4 vas al mercado con los billetes de la semana pasada. TuZona imita una app bancaria real (cuadrícula → Transferir → A una tarjeta / A un amigo → formulario → ACEPTAR). Las viñetas se leen como un cómic: imagen sola y, al tocar, oscurecida con el texto abajo. Los mensajes de grupo muestran quién los escribe (Mayra, Yoandri, Mercy, Yunior).

**Decidido (8 de diciembre de 2026), tras jugar E3:**
- Los mensajes de personas (vecinos y grupos) son globos, no texto de sistema: regla de `from` (esquema §2.2). No se añade un personaje nuevo al canon.
- "Le escribes por privado." se sustituye por un mensaje del jugador en el chat privado de Yunior: *"Hola. ¿A cuánto el cartón?"* (ahora, el paquete de pollo).
- Atrás dentro de una mensajería: de la conversación a la lista de chats, y de la lista al inicio.
- Los servicios de decorado de TuZona dicen "Servicio no disponible." y el jugador se queda donde está.
- Transferir tiene cuatro opciones; solo "A un amigo" y "A una tarjeta" llevan al formulario.
- Pagar por adelantado a Yunior se queda así en el Prólogo (la transferencia falla). Ver el gancho de abajo.

**Decidido (8 de diciembre de 2026), tarjeta y pistas:**
- En el chat de Yunior, el jugador elige: *"¿Me pasas tu tarjeta?"* (Yunior pasa el número y en "A una tarjeta" hay que escribirlo) o *"¿Te lo paso por amigos?"* (Yunior está en "A un amigo"). Las dos vías llevan al mismo fallo. Otra tarjeta da *"Tarjeta no válida. Revisa el número."*.
- El número de Yunior es `0000 0000 0000 3742` (regla de todo el juego desde el 9 de diciembre de 2026: `0000 0000 0000` + cuatro cifras distintas por persona; antes, 9204 9598 y después 0000 9598 1234 0000) y no pasa la verificación de Luhn: no puede ser una tarjeta real.
- Tras una derrota se repite la pregunta. "A un amigo" muestra siempre a Yunior, para que nadie se quede sin salida.
- Pistas en todas las acciones del capítulo: globo tras unos 15 s sin progreso o con el botón "?". El aro naranja de las guías late.

**Decidido (8 de diciembre de 2026), tras jugar el Prólogo completo:**
- Inicio en dos tiempos (IMG-001): *"Amanece…"* y *"El ventilador no se mueve… Sin corriente."* La pantalla de bloqueo no narra: hora y batería con `clock`/`battery`. Igual en los saltos.
- Orden del día: hambre → nevera vacía (IMG-002) → el pollo de Yunior (más barato en efectivo) → cajero sin efectivo → se lo dices a Yunior ("De madre…") → TuZona falla → placita. Yunior vende **pollo**, no huevos; los huevos y el arroz se compran en la placita.
- Objetivos visibles (`objective`) y pensamientos (`thought`).
- Voces de la cola: *"—Quedan 6, ya casi me toca."* y *"—Ya lo sabía. Casi cuando me tocaba se acabó el dinero."*
- Faro no dice cuánto dinero tiene el protagonista.
- El indicador pasa a "Tu dinero": saldo fijo, dólar destacado (515 → 590 → 730 → 975) y lo que alcanza a comprar. TuZona muestra el mismo saldo.
- En la placita, el precio viejo se tacha y el nuevo sale con flecha, más la línea *"El vendedor subió el precio mientras mirabas."*
- Final: faro → "Fin del Prólogo" → portada del capítulo 1 con IMG-010.
- Motor: la ruedita de TuZona se para sola a los 5 s (excepción de interfaz a la regla de ritmo); las tarjetas del formulario se ven completas.

**Decidido (8 de diciembre de 2026), tras la revisión:**
- Saldo fijo (7074 CUP) en todo el Prólogo: los mismos pesos compran menos.
- En la derrota, Faro habla primero del dólar (975 frente a 515) y mantiene el dato del salario medio (≈ 7,5 USD). Se quitó *"Te subieron el sueldo. Y aun así compra menos."* y entra *"Tienes los mismos pesos que en marzo. Valen casi la mitad."* (REVISAR antes de publicar: fuente cerrada del salario medio de la ONEI.)
- El hambre va después de los primeros mensajes de Faro.
- Los billetes de la semana pasada no alcanzan para el pollo, sí quizá para huevos y arroz. Yunior cierra el hilo tras el fallo de TuZona (*"Bueno, cuando puedas me avisas."*, solo en marzo).
- IMG-010 es la imprenta; el título va sobre una banda oscura del motor.

**Por decidir:** nada pendiente de esta ronda.

## 12. Ganchos para capítulos futuros

- **Capítulo 7 (estafas): pagar por adelantado en un grupo de compraventa.** En E3, el jugador intenta pagar el paquete de pollo a Yunior, un vendedor de *Compra y venta del barrio*, por transferencia y antes de recibir nada. En el Prólogo no pasa nada porque TuZona falla, y no se comenta: no es la lección del capítulo. En el capítulo 7 se puede volver a esa escena: pagar por adelantado a alguien de un grupo, sin conocerle ni ver el producto, es una forma común de estafa. Posible giro: Faro o la guía local pregunta "¿Y si TuZona hubiera funcionado?". No se cambia el guion del Prólogo.
