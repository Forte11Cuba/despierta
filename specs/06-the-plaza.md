# Spec del capítulo 6: "La plaza"

> **APROBADA el 9 de diciembre de 2026** (tercera versión del borrador, revisada en sus dos primeras versiones). Al aprobarla, la persona decidió: el icono de Mostrón es **un troll verde fuertote**, dibujo propio; la vista "Comparar" **pasa al capítulo 7**; los números de tarjeta del chat son **completos, ficticios y empiezan por 0000**; y el resto de preguntas abiertas se cierran con la recomendación de la spec, salvo la cifra `usd_btc`, que queda con `# REVISAR`. Antes, el mismo día: Rolando abrió un canal con lo que le sobró de la turbina y se lo gastó antes del apagón; el permiso del equipo de Mostro cubre también el diseño; se quitó la libreta del minijuego 1; el precio de Crear orden lo rellena el juego; el capítulo 7 se sigue llamando "Los Agentes" por ahora; la app se llama **Mostrón**; Mayra cambia sats "desde hace unos meses"; se acepta que se pueda deducir el precio de bitcoin; el canal se cuenta con **cubos de agua**; el falso soporte pasa al capítulo 7; la duración no pasa de 16 minutos (sustituido el 9 de diciembre de 2026: la duración es solo una referencia). Continuidad con el capítulo 5 aprobado: **Rolando no puede sacar sus dólares de Happy Pay**, la mint de Pedrito sigue funcionando y el jugador llega con 7 798 en Naranjita y 500 en fichas. La sección 16 queda como registro de decisiones.
>
> **Guion APROBADO el 9 de diciembre de 2026.** Al aprobarlo, la persona decidió: el pagador del comprobante falso es *Raidel Pérez Castillo*; *"Hoy sí."* se queda como pensamiento; los nombres de los bancos son **provisionales** (sección 8); y se añade **el mensaje de Tía Marta en el Grupo del barrio** (sección 4.7, paso 0), de donde el capítulo 7 saca el número del jugador.
>
> **Sincronizada con el guion** (9 de diciembre de 2026, tras su segunda revisión). Decisiones de la persona que cambian esta spec: las tarjetas son `0000 0000 0000` + cuatro cifras distintas por persona; la lista de TuZona se llama **Historial**; en tu Historial los ingresos **no llevan el nombre** de quien paga (el nombre sale solo en la captura de su comprobante); el **móvil a confirmar es opcional** y nadie lo da; los bancos tienen nombres cómicos (**Banco Único**, **Banco Unido**, **Banco Unánime**: los tres, del mismo dueño; nombres provisionales); al bloquear se ven solo el alias y las ★; y quien dirige el juego es del equipo de Mostro, así que el nombre Mostrón y su icono no necesitan otro permiso. Detalle en la sección 16.
>
> **Cambio después de aprobar el guion: Faro ya no aparece en este capítulo** (decisión de la persona, 9 de diciembre de 2026). El protagonista toma protagonismo y aprende con la gente del barrio: es el principio de la retirada de Faro, que se despide en el capítulo 9 (*"Ya no me necesitas."*). El gancho del capítulo 5 (*"Entre personas. Sin dejarle tus sats guardados a nadie."* · *"Mañana, la plaza."*) basta. La pregunta de quién paga primero pasa a **Mayra en el portal** (E2); el cierre lo hacen **Rolando, que pregunta, y el jugador, que explica** (E7, escena `s7-noche`, antes `s7-faro`); el gancho del capítulo 7 lo da **Mayra**. Guion cambiado el mismo día; **pendiente de revisión y de nueva aprobación**. Detalle en la sección 16.
>
> **Cambios tras jugar el capítulo** (la persona, 9 de diciembre de 2026): **Mayra es la maestra del capítulo** (lecciones, pistas y `aside`) y, en la lata, **la mediadora y el árbitro** con la llave en su mano; **Mayra es también el árbitro de la disputa real** (el nodo La Plaza es suyo); el botón de quien compra se llama **«Fiat enviado»**; las pestañas del libro, **Comprar BTC / Vender BTC**; la bienvenida de Mostrón, una sola tarjeta; nuevo chat con grunch-tocororo; en TuZona, a un desconocido solo **A una tarjeta**, con el formulario que **rellena el jugador**, importe exacto y **Detalles de la transferencia**; y la app **pide calificar**. Guion cambiado el mismo día; **pendiente de revisión y de nueva aprobación**. Detalle en la sección 16, "Tras jugar el capítulo".
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/06-the-plaza/script.yaml`, pregunta 13) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 5; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Referencia técnica:** **Mostrón** imita los flujos, las etiquetas cortas y el aspecto de **Mostro** (cliente `MostroP2P/app`, v2.1) **con código propio**, sin copiar código, archivos de textos ni piezas gráficas (su licencia es AGPL-3.0 y Despierta es MIT) y **sin la mascota de Mostro**. El diseño (paleta, disposición y etiquetas cortas) lo cubre el permiso del equipo de Mostro (sección 7.10). Los estados siguen los nombres del protocolo de Mostro. Fuentes: el manual en español de Mostro (`MostroP2P/docs-spanish`), el protocolo (mostro.network/protocol), el demonio (`MostroP2P/mostro`, `settings.tpl.toml`) y la app v2.

## 1. Resumen

El capítulo 5 cerró con Rolando, que no puede sacar de **Happy Pay** los 100 dólares que le mandó su hijo: *"Se acabó la HappyCoin. ¿Dónde se compran sats sin dejárselos a nadie guardados?"* Faro: *"Entre personas. Sin dejarle tus sats guardados a nadie."* · *"Mañana, la plaza."*

1. **La mañana.** Rolando le escribe al jugador: quiere sats suyos, tiene hueco en su canal y **Mayra** (guía local, pregunta 5) lo ha citado en su portal, porque ella compra y vende sats por pesos. El jugador contesta que va. Faro no escribe: el jugador solo recuerda su *"Mañana, la plaza."*
2. **La pregunta de siempre y la lata con candado** (minijuego 1, plano "mesa"). Mayra cambia sats por pesos **desde hace unos meses**, con gente de toda Cuba, por **Mostrón**. Antes de la app, el problema: Rolando pregunta *"¿Y quién paga primero?"* y Mayra contesta que el que paga primero se arriesga, y que para eso hay quien se pone en medio y lo guarda todo (Rolando: *"Como Happy Pay."*). Con frijoles, billetes y una lata enseña **la garantía**: quien vende mete sus sats en la lata **antes** de que le paguen; siguen siendo suyos, pero ya no los puede gastar. **Mayra hace de mediadora y de árbitro: la llave está en su mano.** Cuando llegan los pesos y quien vende dice "libera", ella abre la lata hacia quien compra. Si no pagan, la abre hacia quien vende. En Mostrón, la llave la tiene el nodo, y **La Plaza es el nodo de Mayra**: decide las peleas y podría abrir la lata hacia su lado.
3. **Comprar.** El jugador instala Mostrón y compra **1 500 sats** a un desconocido con muchas calificaciones: toma la orden, da una factura de Naranjita, ve que **los sats ya están bloqueados**, paga los pesos por **TuZona** (**A una tarjeta**, rellenando él mismo el formulario) a la tarjeta que le pasan **por el chat**, toca **«Fiat enviado»**, avisa por el chat y recibe 1 495. La app le pide calificar.
4. **Vender.** Por la tarde, Tía Carmen (la de fuera, la del capítulo 4) escribe: la abuela necesita pesos hoy; que venda 5 000 sats y ella se los repone (pregunta 8). El jugador **publica una orden de venta** y, cuando la toman, **bloquea sus sats** con Naranjita. Quien la toma, **sijú-amable**, tiene **★ 3,8**: al bloquear solo se ven su alias y sus estrellas, y en el libro nadie bajaba de cuatro y medio. Pide **seguir por QueHay**, marca *«Fiat enviado»* y manda **un comprobante de TuZona** con prisa. En el Historial de TuZona **no ha llegado nada**.
5. **La disputa** (jefe final, minijuego 2, plano "teléfono"). El jugador no libera. Sijú **abre una disputa**. El **árbitro** del nodo, **Mayra** (La Plaza es su nodo), pide pruebas. El jugador manda **una captura de su Historial** (la prueba que sale de su banco) y entiende que, aunque el comprobante estuviera perfecto, una foto no es un pago. Sijú no manda la confirmación de su banco. El árbitro **cancela**: los 5 015 sats **nunca salieron** de Naranjita.
6. **La venta buena.** La orden cancelada no vuelve al libro: el jugador publica otra. La toma alguien con **★ 4,9**. Los pesos aparecen **en su Historial**, no en una foto. El jugador libera.
7. **Rolando pregunta y cierre.** De noche, Rolando le pregunta al jugador por su venta, y **el jugador explica** lo que aprendió: una foto no es un pago; Mostrón no guarda los sats, pero si hay pelea decide el árbitro del nodo (hoy, Mayra); y la regla: primero se bloquea, después se paga, y solo se libera lo que ves en tu banco. Rolando, con sus sats: *"Los primeros que compro yo. Con mis pesos."* Gancho del capítulo 7, de Mayra, sin hablar de la disputa fuera de la app: en la plaza, el tramposo de hoy vuelve mañana con otro nombre.

**Duración:** contada paso a paso, **≈ 15:45** (sección 4.0; el guion, tras los cambios de la persona, ≈ 17:13). **La duración es solo una referencia** (decidido por la persona el 9 de diciembre de 2026, para todos los capítulos): no hay máximo y no se recorta nada por tiempo.

**El mes se hereda** (`salto`). Cambia el indicador y **los pesos de cada orden** (sección 10).

**Regla de ritmo:** la del Prólogo. Nada avanza solo por tiempo; los minijuegos no tienen cronómetro. Las contrapartes contestan cuando el guion lo dice, tras una acción del jugador. Las únicas esperas son de interfaz (≤ 1 s): "Bloqueando…", "Liberando…". **Mostrón no muestra cuentas atrás** aunque la app real las tenga (sección 7.6, pregunta 9).

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. Los pesos, los sats y las estafas son de verdad dentro de la historia. **Mostro** se nombra solo en Mostrón › Ajustes › Acerca de y en el manual; dentro de la historia, la app es Mostrón.

**Faro no aparece** (decisión de la persona, 9 de diciembre de 2026). Es el primer capítulo sin Faro: el jugador aprende con la gente del barrio (Mayra enseña, Rolando pregunta) y, al final, **es el jugador quien explica**. Susurro no se abre. El único rastro de Faro es un pensamiento del jugador en E1 que recuerda el gancho del capítulo 5. Por eso Faro no sabe nada de Mostrón, de Sijú ni de Mayra: si el capítulo 7 lo necesita, se lo cuenta el jugador allí.

**Se comercia a distancia** (la portada, `05-the-blackout/IMG-006`): las contrapartes no son del barrio y **nunca se dibujan**. Solo existen en la pantalla, por su alias y su reputación. Lo que pasa en el barrio (Mayra, Rolando) es lo que enseña; lo que pasa en Mostrón, con desconocidos, es lo que se practica.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *comprar y vender bitcoin entre personas con Mostro, sin KYC, y saber qué hacer si hay una disputa.*

Al terminar el capítulo, el jugador:

1. **Sabe el problema del P2P:** entre desconocidos, quien paga primero se arriesga. *Se comprueba:* P1 (el paso 2 del minijuego 1, después de que Mayra lo plantee en la viñeta).
2. **Explica la garantía:** quien vende bloquea sus sats **antes** de que quien compra pague; no salen de su wallet mientras están bloqueados, pero no los puede gastar; si la operación se cancela, se desbloquean; si se completa, van a quien compra. Protege sobre todo a quien compra; a quien vende le basta con no liberar hasta ver los pesos. *Se comprueba:* P2 (qué pasa si no pagan) en el minijuego 1, la compra de E3 (paga solo cuando ve los sats bloqueados) y la pregunta 6 del diagnóstico en la prueba final (a quién protege).
3. **Compra sats a otra persona:** toma una orden, da una factura de su wallet, espera a que los sats estén bloqueados, paga los pesos con los datos que le pasan por el chat, marca «Fiat enviado» y recibe. *Se comprueba:* E3.
4. **Vende sats a otra persona:** publica una orden, bloquea sus sats, pasa sus datos de pago por el chat y **solo libera cuando ve los pesos en su propio banco**. *Se comprueba:* E4 y E6.
5. **Lee la reputación:** estrellas, **número de calificaciones** y **desde cuándo**; desconfía de las cuentas nuevas con precios demasiado buenos; sabe que el alias cambia en cada operación, así que el nombre no vale. *Se comprueba:* elige vendedor en E3 (la tarjeta barata no se puede tomar); lo ve con Sijú y Zunzún.
6. **Sabe qué hacer si el otro no cumple:** no liberar sin ver el pago; atender una disputa dentro de la app; aportar pruebas que salen de su banco, nunca las 12 palabras. Quien resuelve la disputa decide a quién van los sats bloqueados. *Se comprueba:* minijuego 2.
7. **Reconoce las estafas típicas del P2P:** el **comprobante falso** (una foto no es un pago, aunque esté perfecta), **pedir salir de la app** (fuera no hay garantía ni árbitro) y **la prisa**. *Se comprueba:* E4 y P3.
8. **Sabe por qué esto no es custodia y dónde sí confía:** Mostrón no guarda saldo de nadie ni pide nombre ni teléfono; pero el nodo tiene la llave: decide las disputas y, en teoría, podría quedarse lo bloqueado. Por eso se elige un nodo de confianza. *Se comprueba:* minijuego 1 (la llave); P4.

**Fuera del alcance:** montar un nodo, elegir nodos y relays, Nostr (solo el manual); la fianza antiabuso; operar como vendedor habitual (curso "P2P avanzado y Mostro"); el falso soporte, las apps falsas y las estafas fuera del P2P (capítulo 7); comprar o vender por la cadena (capítulo 8); **comprar liquidez o ampliar canales** (no se habla de ello); fijar uno mismo el precio de una orden (lo rellena el juego; el manual lo cuenta). **El precio de bitcoin** se puede deducir de las órdenes (decidido), pero **nadie lo comenta** ni dice que vaya a subir; el manual dice que sube y baja cada día y de qué fecha es la cifra del juego (sección 10).

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 6 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja. |
| `counterpart` | Las contrapartes de Mostrón, con el alias de **cada operación**: **grunch-tocororo** (E3), **sijú-amable** (E4–E5), **catrya-zunzún** (E6). Solo escriben en el chat de la operación. |
| `system` | Narración de viñetas, avisos y voces con raya (*"Mayra: —…"*). Con `from`, los vecinos y la familia en TeVeoTodus (Rolando en E1 y E7; Mayra en el gancho de E7). **El árbitro** habla en el chat de la disputa (minijuego 2, `name: arbitro`): **es Mayra** (sección 6). |
| `guide` | **Faro no aparece** en este capítulo (decisión de la persona, 9 de diciembre de 2026). |

**Mayra** (**guía local**, pregunta 5): la de la libreta con elástico. En el capítulo 2 llevaba las cuentas; ahora, **desde hace unos meses**, cambia sats por pesos con gente de toda Cuba sin moverse de su portal. Ordenada, desconfiada con método: *"Yo no me fío de nadie. Por eso uso la lata."* Nunca pide las palabras ni toca el teléfono de nadie. **Es la maestra del capítulo** (decisión de la persona, 9 de diciembre de 2026): da las lecciones, **las pistas** (todas llevan su seña, `hint_sign: mayra`, esquema §6.1, también en casa) y los comentarios al lado (`aside`). **Lleva un nodo de Mostrón, La Plaza:** en la lata hace de **mediadora y árbitro** (la llave está en su mano) y en la disputa real **es el árbitro** (sección 6). Fuera de Mostrón no habla de la disputa: el árbitro solo habla dentro de la app. Seña: **libreta con elástico** (avatar `sign-mayra`, ya en el kit; la libreta no sale en el minijuego), **pulsera de cuentas** y **moño**. De espaldas o de perfil. Habla en la viñeta y en el minijuego 1 (`system` con raya) y en banners durante E3.

**Rolando** (decidido el 9 de diciembre de 2026): en el capítulo 4 pagó a Tomás por la cadena; **con lo que le sobró de la turbina abrió un canal con el nodo de Naranjita, como el jugador, y se lo gastó en el mercado antes del apagón**, así que su cubo tiene hueco para recibir lo que compre. Sus ahorros, los 100 dólares del hijo, estaban en Happy Pay (capítulo 5: *"Yo, lo mío, en dólares"*), y no los puede sacar. Ahora quiere sats **suyos** y los compra **con pesos**. Lo cuenta él, en una línea: *"Con lo que me sobró de la turbina abrí un canal, como tú. Se me fue en el mercado antes del apagón: el cubo tiene hueco."* Hace de comprador en la mesa y compra los suyos con Mayra al lado, fuera de cámara. En el portal hace **la pregunta del capítulo** (*"¿Y quién paga primero?"*) y recuerda Happy Pay. **En E7 pregunta él y el jugador le explica** (P3 y P4): Rolando es quien aprende al lado del jugador, y aquí el jugador empieza a enseñar, como hará al final del capítulo 9. Cuando el jugador falla, Rolando repregunta con lo que vivió (Happy Pay, la disputa que le acaban de contar) y el jugador se corrige. Seña: taza de peltre; manga de cuadros.

**Las tías** y **la abuela** (no sale, no habla). Dos tías con nombre (decidido el 9 de diciembre de 2026): **Tía Carmen**, la que vive fuera (la del capítulo 4), escribe en E4 por su chat, *Tía Carmen* (antes *Familia*): pidió la venta (E4) y repondrá los sats en el capítulo 7. **Tía Marta** vive en el barrio, cerca de la abuela, y escribe en E7 en el *Grupo del barrio* (`sender: Tía Marta`): presume de que el jugador vendió sats. Su foto de perfil del grupo es la que copia la tía falsa del capítulo 7.

**Las contrapartes** (`counterpart`, nunca se dibujan; avatar de color con un animal geométrico que pinta el motor). **El alias sale de cada operación**, como en Mostro: en minúsculas y con guion, un animal de Cuba con un adjetivo (*sijú-amable*) o un guiño al equipo de Mostro (*catrya-zunzún*; formato y lista en la sección 7.11); **cambia en cada operación, también para la gente honrada**, y **no aparece en las tarjetas del libro**: solo al tomar o ser tomado, en el chat y en la operación. Lo que se ve en el libro es la reputación.

| Alias (solo en su operación) | Operación | Reputación | Qué hace |
|---|---|---|---|
| **grunch-tocororo** (guiño) | Le vende al jugador (E3) | ★ 4,8 · 87 calificaciones · desde hace unos 10 meses | Honrado y escueto. Bloquea, pasa su tarjeta por el chat, libera en cuanto ve los pesos. |
| *(sin alias: no se llega a tomar)* | Orden de venta en el libro (E3, cebo) | ★ Nuevo · **−6 %** | La tarjeta barata de una cuenta sin calificaciones (sección 7.3). |
| **sijú-amable** (al azar) | Toma la orden de venta del jugador (E4–E5) | **★ 3,8** (al bloquear solo se ven el alias y las estrellas; por dentro, 2 calificaciones y desde este mes) | Simpático, con prisa. Pide QueHay, manda un comprobante falso y abre una disputa. Contraparte de la historia, no un Agente (pregunta 12). |
| **catrya-zunzún** (guiño) | Toma la orden de venta del jugador (E6) | ★ 4,9 (solo alias y estrellas al bloquear) | Paga por TuZona y espera sin apurar. |

> **Exactitud:** en Mostro el primer voto cuenta la mitad, así que **dos votos de 5 dan ★ 3,8** (no ★ 5,0): una sola reseña no puede anclar una reputación perfecta. La tarjeta del libro muestra estrellas, **calificaciones recibidas** (no operaciones) y **"desde {mes año}"**; con cero calificaciones, **"★ Nuevo"**. Mostrón usa ese formato: *"★ 4,8 · 87 calificaciones · desde mar 2026"*, con el mes que calcula el motor a partir del mes heredado. **Bloquear tus sats** muestra de quien toma la orden **solo el alias y las estrellas**, como en Mostro (decidido el 9 de diciembre de 2026, pregunta 18): la lección de E4 se apoya en *"★ 3,8"* frente a las del libro.

**El árbitro** (en la app real, *resolutor*, pregunta 4): quien resuelve las disputas en el nodo. **En este capítulo es Mayra**, porque La Plaza es su nodo (decisión de la persona, 9 de diciembre de 2026). Habla con cada parte **por un chat aparte**, corto, con su voz (tutea) y dejando claro que conocer al jugador no cambia nada: decide con pruebas. **Nunca pide las 12 palabras ni escribe fuera de Mostrón** (por eso su gancho de E7 no habla de la disputa).

**Faro:** no aparece. Su papel se reparte: Mayra es la maestra (plantea el problema en E2, enseña en la lata, comenta en E3, da las pistas, resuelve la disputa y da el aviso del gancho en E7); Rolando hace las preguntas (E2 y E7); el jugador ordena lo aprendido (E7).

**Variantes de género:** Sijú trata al jugador con confianza: *"Dale, amigo, libera ya, que me voy."* (`m`) / *"Dale, amiga, libera ya, que me voy."* (`f`) / *"Dale, libera ya, por favor, que me voy."* (`n`). Lo mismo en todo texto que se refiera al jugador.

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Susurro | Instalada | No se abre (Faro no aparece). |
| TeVeoTodus | Instalada | Privado de Rolando (E1 y E7), *Tía Carmen* (E4), *Grupo del barrio* (E7, Tía Marta), privado de Mayra (E7, gancho). |
| Apklisto | Instalada | E3: instalar **Mostrón**. |
| **Naranjita** | Heredada **1.3** (Lightning), sin versión nueva (pregunta 16) | E3: la factura para recibir. E4 y E6: pagar el bloqueo de Mostrón, que se ve como **"Pendiente · retenido por Mostrón"** hasta que se libera o se cancela (sección 7.7). |
| **Mostrón** (nueva) | Se instala en E3 | La app P2P: libro (Comprar BTC / Vender BTC), tomar y crear órdenes, bloquear, chat, «Fiat enviado», liberar, calificar, disputa. Sección 7. |
| **TuZona** | Instalada | **Hoy funciona** (lenta, con su ruedita de un segundo): transferir pesos **A una tarjeta**, con el formulario que rellena el jugador y los **Detalles de la transferencia** (E3), y **Historial** (E4, E5, E6). |
| Marañón | Instalada (capítulo 5), **500 sats en fichas de La Esquina** | Sin uso. |
| QueHay | **No se instala** | Solo se nombra: Sijú pide seguir por ahí. |

## 4. Flujo completo

```
E1 La mañana: Rolando quiere sats suyos (su cubo tiene hueco); Mayra lo ha citado → "Voy" → pensamiento: "Mañana, la plaza"
E2 El portal de Mayra (IMG-001): "¿Y quién paga primero?" (Rolando), el riesgo y Happy Pay (Mayra, Rolando) → minijuego 1 "La lata con candado" (mesa; Mayra, mediadora y árbitro, con la llave): quién paga primero (P1), bloquear, pagar, contar, liberar, si no paga (P2), la llave (La Plaza es su nodo)
E3 Comprar: instalar Mostrón → libro, Comprar BTC (Mayra: orden y libro; la tarjeta "Nuevo −6 %" no; la de 87 calificaciones sí) → tomar orden → factura de Naranjita → "Los sats están bloqueados" → tarjeta por el chat → TuZona, A una tarjeta (rellenar, ACEPTAR, Detalles) → «Fiat enviado» y aviso por el chat → recibido 1 495 → "Listo, gracias." → la app pide calificar
E4 Vender: la tía y la abuela → crear orden de 5 000 → la toma Sijú (★ 3,8) → bloquear (Naranjita: pendiente) → "¿por QueHay?" → tu tarjeta por el chat → «Fiat enviado» + comprobante + prisa → TuZona › Historial: nada de él → no liberar → Sijú abre una disputa
E5 La disputa: minijuego 2 "Las pruebas" (teléfono; el árbitro es Mayra): tu Historial como prueba, "aunque estuviera perfecto, la foto no es el pago" → Sijú no prueba nada → cancelada: los sats nunca salieron
E6 La venta buena: publicar otra orden → catrya-zunzún (★ 4,9) → bloquear → tu tarjeta → pesos en el Historial → liberar → pesos a la abuela (pensamiento y salida en el Historial)
E7 Tía Marta en el grupo → Rolando pregunta y el jugador explica (P3, P4, la regla) → Rolando con sus sats (IMG-002) → gancho del capítulo 7 (Mayra) → "Fin del capítulo 6" → portada del capítulo 7 (IMG-003)
```

### 4.0 Duración, contada paso a paso

**Regla:** 5 s por mensaje, línea o pensamiento; 6 s por toque o paso en una app (abrir, elegir un campo, confirmar); 8 s por decisión con opciones. Los fallos se suman aparte; la navegación ya va incluida en los toques.

| Escena | Pasos (segundos) | Total |
|---|---|---|
| E1 | Inicio e indicador 5 · Rolando, 3 mensajes 15 · jugador 1 mensaje 5 · pensamiento y objetivo 5 | **0:30** |
| E2 | Viñeta, 7 líneas 35 · cierre: 1 línea y objetivo 10 | **0:45** |
| Minijuego 1 | Entrada 5 · quién paga primero 18 · bloquear 16 · Rolando paga y contar 18 · liberar 11 · si no paga y P2 18 · la llave 15 · fin 5 | **1:46** |
| E3 | Apklisto: abrir, buscar, instalar 18 · abrir Mostrón y primera vez 11 · mirar el libro 8 · elegir tarjeta y Mayra 11 · detalle, pensamiento, Tomar orden 16 · Naranjita: abrir, Recibir, Lightning, importe, Crear, Copiar 36 · Mostrón: volver, Pegar, Enviar 18 · bloqueado y Mayra 10 · chat 11 · TuZona: abrir, transferir, confirmar 18 · Mostrón: volver, Fiat enviado 12 · Tocororo, completada, Naranjita 15 · calificar 8 · pensamiento 5 | **3:17** |
| E4 | Transición 5 · *Tía Carmen*: abrir, tía, jugador 16 · pensamiento y objetivo 5 · crear orden: abrir, +, Vender, 5 000, Publicar 30 · tomada: banner, leer, pensamiento 16 · bloquear: Abrir en mi wallet, Pagar, volver, línea 23 · chat: abrir, Sijú 2 mensajes 16 · QueHay: elegir 8 · mandar tarjeta 6 · Sijú: marca, comprobante, prisa 15 · pensamiento y objetivo 5 · TuZona: abrir, Historial, pensamiento 17 · Mostrón: volver, Sijú 1 mensaje 11 · esperar: elegir 8 · disputa abierta 10 · pensamiento y objetivo 5 | **3:16** |
| Minijuego 2 | Chat, Disputas, árbitro 2 líneas 22 · adjuntar: abrir, elegir 14 · pensamiento 5 · mensaje del jugador 6 · árbitro 2 líneas, pensamiento 15 · fallo: Mostrón, Naranjita, pensamiento 15 · pensamiento de Sijú 5 | **1:22** |
| E6 | Pensamiento 5 · +, Publicar 12 · tomada: banner, pensamiento 11 · bloquear: Abrir, Pagar, volver 18 · mandar tarjeta 6 · Zunzún y marca 10 · pensamiento 5 · TuZona: abrir, Historial 12 · Mostrón: volver, Confirmar, Sí, completada 23 · pensamiento 5 · pensamiento de la abuela 5 | **1:52** |
| E7 | Banner de Tía Marta en el grupo 5 · Rolando 1 banner y abrir 11 · jugador 2 mensajes 10 · Rolando y P3 13 · respuesta y Rolando 10 · Rolando y P4 13 · respuesta y Rolando 10 · jugador y Rolando 10 · viñeta de Rolando 15 · Mayra 2 banners 10 · pensamiento 5 · fin y portada 5 | **1:57** |
| **Suma** | | **14:45** |
| Fallos probables (≈ 6 de: quién paga primero (P1), contar, la tarjeta barata, QueHay, cancelar, intentar liberar, prueba equivocada, P2–P4) | ≈ 6 × 10 s | **+1:00** |
| **Total realista** | | **≈ 15:45** |

El guion, contado con la misma regla, da **15:11 + fallos ≈ 16:11** (recontado al quitar a Faro, 9 de diciembre de 2026; detalle en su cabecera): E3 suma el pensamiento del libro, el toque de Tomar orden aparte, el aviso de Mayra sobre el móvil a confirmar y el pensamiento *"Hoy sí."*. Es una referencia.

**Recortado ya** respecto a la segunda versión: la libreta del minijuego 1 (decidido), la vista "Comparar" del minijuego 2 (pasa al capítulo 7; queda el comprobante en la foto y el pensamiento *"Aunque estuviera perfecto…"*, pregunta 19), la pregunta de Faro sobre la reputación (se comprueba al elegir vendedor en E3), el grupo del barrio de E1 (Mayra cita a Rolando y él lo cuenta), calificar en E6 y el mensaje de la tía en E6 (vuelve al aprobar el guion, ya en E7 y en el grupo del barrio, para el capítulo 7). Del primer borrador ya se habían quitado el falso soporte, la cocina de E4 y la rama "si hay pelea".

**Sin recortes por tiempo** (decisión de la persona, 9 de diciembre de 2026): la duración es solo una referencia. (Antes había un orden de recorte si las pruebas pasaban de 16; ya no se aplica.)

No hay derrota ni bucle. Los minijuegos no se pierden. **El jugador no puede liberar a Sijú** (pregunta 10): si lo intenta, Mostrón pide confirmar y el pensamiento lo frena.

### 4.1 E1 — La mañana

Sin Faro (decisión de la persona, 9 de diciembre de 2026): el jugador lee a Rolando y va.

1. **Pantalla de inicio** (8:30, 78 %: hay corriente y datos). Indicador (`hud: salary`). Banner de TeVeoTodus, privado de **Rolando**:
   - *"Quiero sats. Míos. Que no me los guarde nadie."*
   - *"Con lo que me sobró de la turbina abrí un canal, como tú. Se me fue en el mercado antes del apagón: el cubo tiene hueco."*
   - *"Mayra compra y vende sats por pesos. Me citó a las diez en su portal. ¿Vienes?"*
2. Jugador, en el privado de Rolando: *"Voy. A las diez, allí."*
3. Pensamiento: *"Faro dijo: «Mañana, la plaza». Será esto."* (el único rastro de Faro en el capítulo; se puede quitar sin que cambie nada, sección 16).
4. Objetivo: **Ve al portal de Mayra**.

### 4.2 E2 — El portal de Mayra

1. **Viñeta IMG-001:** el portal de Mayra por la mañana. `system`. **La pregunta del capítulo** (antes, de Faro en E1) la hace Rolando y la contesta Mayra; Rolando pone Happy Pay como ejemplo de "quien se pone en medio":
   - *"Mayra: —Desde hace unos meses cambio sats por pesos. Con gente de toda Cuba, sin moverme de aquí."*
   - *"Mayra: —Pero lo primero no es la app; es el problema. Uno vende, otro compra, y no se conocen. Uno aquí y el otro en Santiago."*
   - *"Rolando: —¿Y quién paga primero?"*
   - *"Mayra: —Ese es el problema. Si pagas tú, te arriesgas tú. Si te manda él primero, se arriesga él."*
   - *"Mayra: —Para eso hay quien se pone en medio y lo guarda todo."*
   - *"Rolando: —Como Happy Pay. Y ahí se quedó lo mío."*
   - *"Mayra: —Hay otra forma: sin que nadie te guarde nada y sin fiarse del otro. A la mesa."*
2. → **Minijuego 1** (sección 5). Su paso 2 (*¿Quién paga primero?*, con los dos riesgos jugados en la mesa) es la comprobación **P1**; la viñeta no lleva decisión, para no repetirla.
3. Al terminar: *"Mayra: —Eso es Mostrón. Lo demás son botones. Bájala de Apklisto y, la primera vez, poquito."* Objetivo: **Compra tus primeros sats en Mostrón**.

### 4.3 E3 — Comprar

Entero en la sección 7.3. En el portal de Mayra (10:20, 74 %): el jugador usa su teléfono con Mayra al lado. Mayra comenta en banners del motor con su seña (*"Mayra: —…"*, sin salir del teléfono), como Tomás en el capítulo 4. Al final, pensamiento: *"Ahora Rolando compra los suyos. Con Mayra al lado."*

### 4.4 E4 — Vender

1. Pantalla de inicio (16:10, 61 %). Pensamiento: *"Por la tarde, ya en casa."*
2. **TeVeoTodus, *Tía Carmen*.** Tía Carmen: *"La abuela necesita pesos hoy y no tengo cómo mandárselos. ¿Vendes 5 000 sats y se los pasas? Yo te los repongo."* · Jugador: *"Dale. Hoy aprendí cómo."*
3. Pensamiento: *"Ahora me toca vender. A un desconocido. La lata la cierro yo."* Objetivo: **Vende 5 000 sats en Mostrón**.
4. **Mostrón** → **+** → **Crear orden** (sección 7.4): **Vender** · **5 000 sats** · *"Recibes {cup} CUP"* (lo rellena el juego) · TuZona (único método, ya marcado) → **Publicar orden**. *"Esperando a que alguien tome tu orden."*
5. Banner de Mostrón: *"Tomaron tu orden."* → *"Esperando la factura del comprador…"* (≈ 1 s) → **Bloquear tus sats**, con *"Comprador: sijú-amable · ★ 3,8"* (solo alias y estrellas, como en Mostro; pregunta 18). Pensamiento: *"Tres coma ocho. En el libro, nadie bajaba de cuatro y medio. Ojo."*
   - **Cancelar operación** está disponible, y cancelar ahora **no es un error**: todavía no ha bloqueado, se cancela sin que la otra parte lo acepte y no pasa nada. Si lo toca: *"¿Cancelar operación? La operación aún no ha comenzado: se cancela sin que la otra parte lo acepte."* → **Volver** / **Sí, cancelar** → con Sí, pensamiento: *"Podría cancelar, y estaría en mi derecho. Pero hasta que yo libere, no se lleva nada. Sigo, con cuidado."* y vuelve (variable `quiso_cancelar`). El guion no completa la cancelación para no perder la lección; el manual dice que es una opción buena.
6. **Abrir en mi wallet** → Naranjita con la factura ya puesta: *"5 015 sats · Mostrón"* → **Pagar** → movimiento *"Pendiente · retenido por Mostrón"* (sección 7.7) → vuelta a Mostrón: *"Tus sats están bloqueados. Pásale tus datos de TuZona por el chat."*
7. **Chat de la operación** (cabecera *"sijú-amable · Le vendes 5 000 sats"*). Sijú:
   - *"Hola!! Ya vi que bloqueaste, gracias."*
   - *"¿Seguimos por QueHay? Aquí los mensajes se demoran. Mi número es el 5…"* (el motor corta el final)
8. Opciones: **"Mejor seguimos por aquí."** ✔ · **"Dale, te escribo."** → pensamiento: *"Espera. Fuera de Mostrón no hay lata ni árbitro."* → vuelve (variable `quehay_tentado`). Jugador (autocompletado): *"Mejor seguimos por aquí. Mi tarjeta de TuZona: 0000 0000 0000 4821"* (número completo y ficticio, sección 8). **Solo la tarjeta:** el móvil a confirmar es opcional y no se da.
9. Mostrón: **"sijú-amable marcó: Fiat enviado."** · Sijú: *"Listo! Te mando el comprobante."* con la **foto** de un comprobante de TuZona (la captura de su pantalla, dibujada por el motor, sección 7.8) · *"Dale, amigo, libera ya, que me voy de viaje y me quedo sin datos."* (`m`/`f`/`n`, sección 3)
10. Mostrón, fijo en la operación: *"Confirma que recibiste {cup} CUP. Revisa tu cuenta de TuZona antes de liberar."* Pensamiento: *"La foto no es el pago. El pago es lo que llega a mi banco."* Objetivo: **Comprueba si te llegaron los pesos**.
11. **TuZona** → **Historial** (`await: tuzona_movements`): el último movimiento es **el pago a Tocororo de esta mañana**. **Ningún ingreso.** Pensamiento: *"Lo que pagué esta mañana. De él, nada."*
12. Vuelta a Mostrón. Sijú: *"TuZona está lentísima hoy. Libera, que yo pagué. Mira el comprobante."*
13. Opciones (**la prisa**):
    - **"No me ha llegado nada. Espero a verlo en mi banco."** ✔
    - **Confirmar y liberar sats** → hoja: *"¿Liberar los sats? No se puede deshacer. Libera solo si el dinero ya está en tu cuenta."* · **Sí, liberar** / **Volver** → con Sí, pensamiento: *"No. No lo veo en mi banco. Y si libero, ya no hay lata."* → vuelve (variable `casi_libera`). Con Sijú, liberar no se completa nunca (pregunta 10).
14. Sijú: *"Pues abro una disputa. Me estás robando."* · Mostrón: **"sijú-amable abrió una disputa."** La operación pasa a **En disputa** (chip `DISPUTA`): *"Tus sats siguen bloqueados. Un árbitro revisará el caso."*
15. Pensamiento: *"¿Que yo le robo a él?"* Objetivo: **Resuelve la disputa**.

> **Exactitud:** en Mostro, quien vende paga una *hold invoice* (factura retenida): el pago queda detenido por el camino de Lightning hasta que quien vende libera (el nodo la cobra y paga la factura de quien compra) o se cancela (el pago se deshace y los sats nunca salieron). "No salen de tu wallet" es lo que dicen la app y el manual de Mostro; técnicamente es un pago pendiente del canal, y mientras dura esa cantidad no se puede gastar. **Comisión:** cada nodo pone la suya; con **0,6 % a medias**, quien vende bloquea 5 000 + 15 = **5 015** y quien compra recibe 5 000 − 15. **Cancelar sin la otra parte solo se puede antes del bloqueo**; después, solo de mutuo acuerdo o con disputa. **Liberar** solo se puede después de «Fiat enviado» o en disputa. **La disputa** la puede abrir cualquiera de las dos partes con los sats bloqueados. No existe "rechazar a quien toma". El chat se abre cuando los sats están bloqueados, y **los datos de pago van por el chat**, nunca en la orden pública.

### 4.5 E5 — La disputa

Entera en la sección 6.

### 4.6 E6 — La venta buena

1. Mostrón, tras el fallo: tarjeta **"Cancelada por el árbitro"** · *"Tus sats siguen en tu wallet."* Pensamiento: *"La orden no vuelve sola. Publico otra."* Objetivo: **Vende 5 000 sats en Mostrón** (vuelve).
2. **+** → **Crear orden**: el formulario recuerda los datos de la última (simplificación del juego, pregunta 17) → **Publicar orden**.
3. Banner: *"Tomaron tu orden."* → **Bloquear tus sats**: *"Comprador: catrya-zunzún · ★ 4,9"* (solo alias y estrellas). Pensamiento: *"Cuatro coma nueve. Esto es otra cosa."*
4. **Abrir en mi wallet** → **Pagar** → vuelta a Mostrón. Naranjita: *"Pendiente · retenido por Mostrón"*.
5. Chat: el jugador manda su tarjeta, sin móvil (autocompletado): *"Buenas. Mi tarjeta de TuZona: 0000 0000 0000 4821"*. Zunzún: *"Buenas. Ya transferí por TuZona. Cuando lo veas en tu banco, liberas. Sin apuro."* · Mostrón: *"catrya-zunzún marcó: Fiat enviado."*
6. Pensamiento: *"Sin foto. Sin prisa."* → **TuZona** → **Historial** (`await: tuzona_movements`): el ingreso, **solo la transacción**: *"Transferencia recibida"* · **+{cup} CUP** · fecha, hora de hace un momento y No.Operación. Como en EnZona, **sin el nombre ni la tarjeta de quien paga** (decidido el 9 de diciembre de 2026).
7. **Mostrón** → **Confirmar y liberar sats** → hoja → **Sí, liberar** (`await: release`) → *"Liberando…"* → *"Operación completada."* Naranjita: el pendiente pasa a *"Pagado · 5 015 sats · Mostrón"*. Pensamiento: *"Lo vi en mi banco y abrí la lata."*
8. La pantalla de calificar no sale en esta operación (ya se calificó en E3; simplificación). Pensamiento: *"Y los pesos, a la abuela."* La transferencia a la abuela se hace fuera de cámara, pero queda en el Historial (a su tarjeta `0000 0000 0000 5086`, Banco Unánime, concepto *"Para la abuela"*), y el saldo vuelve al de después de la compra.

### 4.7 E7 — Rolando pregunta y cierre

Sin Faro (decisión de la persona, 9 de diciembre de 2026). **Rolando pregunta y el jugador explica:** el alumno empieza a enseñar, como al final del capítulo 9 (*"Ahora te toca a ti despertar a alguien."*). Escena `s7-noche` (antes `s7-faro`).

Inicio (19:30, 55 %). Indicador.

0. **Banner de TeVeoTodus, *Grupo del barrio*, Tía Marta** (sin `await`, sin pensamiento; nadie lo comenta, tampoco Rolando): *"Mi sobrino {nombre} vendió sats y la abuela ya tiene sus pesos. ¡Ya sabe de eso! Qué orgullo."* (`m`) / *"Mi sobrina {nombre}…"* (`f`) / *"Orgullo de tía: {nombre} vendió sats y la abuela ya tiene sus pesos. ¡Ya sabe de eso!"* (`n`). Añadido al aprobar el guion (9 de diciembre de 2026): es de donde el capítulo 7 saca el número del jugador y lo de los sats. Tía Marta vive en el barrio, cerca de la abuela.
1. **Banner de TeVeoTodus, privado de Rolando** (`await: notification`): *"Llevo toda la tarde mirando mis sats. ¿Y tú, qué hiciste?"* Rolando no sabe de la venta ni de Sijú: por la tarde compraba los suyos con Mayra.
2. Jugador:
   - *"Vendí 5 000 sats en Mostrón, para mandarle pesos a mi abuela."*
   - *"El primero, «sijú-amable», quería seguir por QueHay, me mandó un comprobante falso y me metió prisa. Abrió una disputa y la perdió: los sats nunca salieron de mi wallet."*
   - *"La disputa la resolvió Mayra. La Plaza es su nodo."* (Rolando no lo sabía.)
3. Rolando: *"¿Y cómo supiste que el comprobante era falso? Yo me lo habría creído."* → **P3** (sección 9). Todas las ramas acaban en Rolando: *"O sea, que miro mi banco, no su foto."*
4. Rolando: *"¿Y Mostrón no es otro Happy Pay? ¿No te guarda los sats, como a mí los dólares?"* → **P4**. Todas acaban en Rolando: *"O sea, que la llave la tiene Mayra. Por eso hay que conocer a quien lleva el nodo."*
5. Jugador: *"Primero se bloquea. Después se paga. Y solo se libera lo que ves en tu banco."* · Rolando: *"Eso me lo apunto en el cuaderno."*
6. **Viñeta IMG-002:** de noche, el portal de Rolando. `system`: *"Rolando: —Los primeros que compro yo. Con mis pesos."* · *"Rolando: —Estos no me los guarda nadie."*
7. Banners de TeVeoTodus, privado de **Mayra** (gancho del capítulo 7). Mayra fue el árbitro, así que **fuera de Mostrón no habla de la disputa** (el árbitro solo habla dentro de la app; en el capítulo 7, quien te escribe por fuera sobre tu disputa puede ser un impostor): *"En la plaza, el tramposo de hoy vuelve mañana con otro nombre. Y no es el único."* · *"Para engañarte no necesitan romper nada. Les basta con que tengas prisa."*
8. Pensamiento: *"La plaza es de todos. También de ellos."* Objetivo oculto (`objective: null`).
9. **"Fin del capítulo 6"** (`title_card`) → **portada del capítulo 7** (IMG-003) con *"Capítulo 7: El anzuelo"* (título decidido con el capítulo 7). `next: end`.

### 4.8 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, al final | Ve al portal de Mayra |
| E2, al final | Compra tus primeros sats en Mostrón |
| E4, tras la tía | Vende 5 000 sats en Mostrón |
| E4, tras el comprobante | Comprueba si te llegaron los pesos |
| E4, tras la disputa | Resuelve la disputa |
| E6, al empezar | Vende 5 000 sats en Mostrón (vuelve) |
| E7, tras el último pensamiento | (se oculta) |

### 4.9 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E3 | Instalar Mostrón | *"Abre Apklisto, busca Mostrón, mira quién la publica y toca Instalar."* |
| E3 | Elegir vendedor | *"Mira las estrellas, cuántas calificaciones tiene y desde cuándo."* |
| E3 | Factura | *"En Naranjita: Recibir, Lightning, 1 495, y copia la factura."* |
| E3 | Pagar los pesos | *"Mantén pulsada la tarjeta para copiarla. Después, vuelve al inicio y abre TuZona."* · en Transferir: *"Elige A una tarjeta. A un amigo es solo para tus contactos guardados."* · en la lista de amigos (vacía): *"Aquí solo salen tus contactos guardados. Vuelve con la flecha y elige A una tarjeta."* · en el número: *"Toca Pegar. La tarjeta de grunch-tocororo está en el chat de Mostrón."* · en el formulario: *"Pega la tarjeta de grunch-tocororo, escribe {cup} y toca ACEPTAR."* · *"Toca Fiat enviado."* |
| E3 | Calificar | *"Toca las estrellas, de 1 a 5, y después Enviar calificación."* |
| E4 | Bloquear | *"Toca Abrir en mi wallet y paga con Naranjita."* |
| E4 | Comprobar | *"Toca Transferir y después Historial, arriba."* |
| E6 | Liberar | *"Toca Confirmar y liberar sats."* |

**Las pistas del capítulo las da Mayra** (decisión de la persona, 9 de diciembre de 2026): llevan su seña en el globo y en el botón "?" (`hint_sign: mayra`, esquema §6.1), también las de la lata y las de E4–E6, en casa. **Excepciones, neutras y sin seña** (revisión del 9 de diciembre de 2026, `hint_sign: none`): las del minijuego "Las pruebas", donde Mayra es el árbitro y no puede soplarle a una parte, y la del intento de liberar a Sijú (`s4-tarde/x1`). **Una pista con la seña de Mayra nunca empuja una acción arriesgada.**

Las acciones pendientes también se ven en Mostrón › **Operaciones** › **Requieren tu acción**, con el chip **TE TOCA** (sección 7.5).

## 5. Minijuego 1: "La lata con candado"

**Qué enseña:** que entre desconocidos nadie quiere pagar primero; que la garantía lo resuelve porque quien vende bloquea antes de cobrar; que lo bloqueado sigue siendo de quien vende, pero no lo puede gastar; que quien vende no abre hasta contar los pesos; que si no pagan, vuelve; y que la llave la tiene el nodo, que decide las peleas y podría abrir la lata hacia su lado. (La reputación se enseña en E3, con las tarjetas del libro.)

**Es su propia metáfora** (decidido el 9 de diciembre de 2026): una lata con candado sobre una mesa. Los frijoles son **"tus sats"** en esta mesa, nada más; **no se dice que sean como los de otro capítulo**. El canal y su hueco se siguen contando con **cubos de agua** (capítulo 4), pero aquí no salen.

**Mayra es la mediadora y el árbitro** (decisión de la persona, 9 de diciembre de 2026: *"Mayra es el mediador"*). **La llave está en su mano** desde el principio y solo su mano la usa: cierra el candado, abre hacia Rolando cuando el jugador libera y abre hacia el jugador si se cancela. La lata no se abre sola: la abre quien tiene la llave. Es el papel del nodo en Mostrón, y **La Plaza es el nodo de Mayra**.

**Plano "mesa"**, de día: la mesa del portal de Mayra, cenital, con luz gris de mañana (`05-the-blackout/IMG-005` si se hizo, o `kit/mesa-noche` aclarada por el motor). Tres sitios: **tus manos** abajo (según tu género), **las de Rolando** arriba (manga de cuadros) y **las de Mayra** a un lado (pulsera de cuentas).

### 5.1 Pantalla (vertical)

- **Delante de ti:** 5 frijoles (kit `frijol-*`).
- **Delante de Rolando:** un fajo de billetes (kit `billete`).
- **En medio, de tu lado:** **la lata** (`lata-abierta` / `lata-cerrada`) y el **candado**; la **llave**, **en la mano de Mayra** (IMG-004 y las manos de IMG-005: girando la llave). Ninguna otra mano la toca.
- **Una raya de tiza** (la pinta el motor) separa *"Aquí"* y *"Santiago"*.
- **Globos** desde cada sitio. Botones grandes abajo, con aspecto de papel.
- **El naranja:** los frijoles no son naranjas. Solo brillan en naranja tenue cuando la lata se abre hacia Rolando y le llegan: sats que pasan a ser suyos.

### 5.2 Pasos

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Entrada | *"Mayra: —Estos cinco frijoles son tus sats. Rolando paga con billetes. Él en Santiago, tú aquí."* |
| 2 | **¿Quién paga primero?** | Opciones: **Rolando paga primero** · **Yo mando primero** · **Ninguno de los dos**. Las dos primeras se juegan: los billetes (o los frijoles) cruzan la raya y Mayra pregunta *"—¿Y si el otro ahora no manda nada?"*; vuelven solos. La tercera: *"Mayra: —Eso. Ninguno. Para eso está la lata. Y para eso estoy yo."* Las tres acaban en el paso 3. |
| 3 | **Bloquear** | *"Mayra: —Tus frijoles, a la lata. La lata se queda de tu lado; la llave, conmigo."* El jugador toca **Bloquear**: los frijoles entran, Mayra cierra el candado y se queda la llave. *"Mayra: —Siguen siendo tuyos, pero ya no los puedes gastar. Y Rolando ve desde Santiago que están ahí."* · *"Mayra: —Yo hago de mediadora. Abro hacia Rolando cuando tú me lo digas. Y si ustedes se pelean, decido yo."* |
| 4 | **Rolando paga** | *"Mayra: —Ahora Rolando puede pagar tranquilo: lo que compra ya está en la lata."* Rolando empuja los billetes; cruzan la raya **directos a tu mano** (no pasan por la lata). *"Mayra: —Los pesos van de él a ti, por TuZona. ¿Te llegaron?"* Opciones: **Contarlos** ✔ (el motor los cuenta: *"Todos."*) · **Rolando dice que sí**. Con la segunda: *"Mayra: —Rolando dice muchas cosas."* · *"Rolando: —¡Oye!"* y se vuelve a elegir. |
| 5 | **Liberar** | El jugador toca **Liberar**: **Mayra gira la llave** y la lata se abre **del lado de Rolando**; los frijoles le llegan con el brillo naranja. *"Mayra: —Tú dices «libera» y yo abro hacia él. Es lo único que haces al final. Y solo cuando has contado."* |
| 6 | **P2: si no paga** | Mayra pone otros cinco frijoles delante de ti y los cierra en la lata. *"Mayra: —Otra vez. Pero ahora Rolando no paga. ¿Qué hago yo con tus frijoles?"* → **P2** (sección 9). Después, **Mayra gira la llave hacia ti** y los frijoles vuelven: *"Mayra: —Se cancela y abro hacia ti. Nunca salieron de tu lado."* |
| 7 | **La llave** | *"—¿Y la llave? ¿Por qué la tiene usted?"* · *"Mayra: —Porque aquí la mediadora soy yo. En Mostrón, la llave la tiene el nodo: el que junta las órdenes de todos. Yo llevo uno: La Plaza."* · *"Mayra: —El nodo no te guarda los sats: la lata está de tu lado. Pero con la llave decide las peleas, y podría abrirla hacia el suyo."* · *"Mayra: —Y a mí tampoco me creas porque me conozcas: mira cuánto lleva el nodo y cómo decide."* |
| 8 | Fin | *"Mayra: —Yo no me fío de nadie. Por eso uso la lata."* Fin del minijuego. |

- Los contadores los pinta el motor. Se dice "frijoles" y "billetes"; Mayra dice una vez *"tus sats"*.
- **Quitada** (decidido el 9 de diciembre de 2026): la parada de la libreta de Mayra. La reputación se enseña en E3.
- **Duración:** 1:45–2:00. **Versión mínima:** pasos 1, 3, 4, 5, 6, **7 (la llave, con "podría abrir la lata hacia su lado")** y 8. El paso 2 se puede reducir a la opción buena.
- **Pistas** (con la seña de Mayra): *"Toca Bloquear."* · *"Cuenta los billetes que tienes en la mano."* · *"Toca Liberar."* · P2: *"Rolando no pagó. ¿Hacia qué lado abre Mayra la lata?"*
- **Exactitud:** en Mostro, si quien compra no paga, el nodo cancela la factura retenida y los sats nunca salieron de la wallet de quien vende; si hay pelea, decide el árbitro del nodo. La lata (de tu lado) y la llave (del nodo) lo cuentan así.

## 6. Minijuego 2: "Las pruebas" (la disputa, jefe final)

**Qué enseña:** que una disputa se resuelve con pruebas que salen de tu banco; que un comprobante es una imagen que cualquiera puede hacer, **y que aunque estuviera perfecto no sería un pago**; que el árbitro solo habla dentro de la app y nunca pide las 12 palabras; y que, si se cancela, los sats bloqueados vuelven sin haber salido.

**Plano "teléfono"**: todo pasa en Mostrón › **Chat** › **Disputas**, con la interfaz del motor.

**El árbitro es Mayra** (decisión de la persona, 9 de diciembre de 2026: el nodo La Plaza es suyo). **Regla: Mayra nunca arbitra una operación en la que ella es parte** (revisión del 9 de diciembre de 2026); si un día compra o vende en su propio nodo y hay pelea, la resuelve otra persona. **Las pistas de este minijuego son neutras**, sin su seña (esquema §6.1). Sale con su nombre y su seña en lugar de la balanza (campo `arbiter` del esquema §12.13, pendiente en `lint-content`; mientras, comentado en el guion, y `labels.taken` la nombra). Habla con su voz (tutea), corta, solo por este chat, y deja claro que conocer al jugador no cambia nada. La lección se mantiene: el árbitro es del nodo, habla solo dentro de la app, decide con pruebas y nunca pide las 12 palabras; y por eso Mayra no habla de la disputa fuera de Mostrón.

### 6.1 Pantalla

- **Chat de la disputa:** cabecera *"Disputa · Le vendes 5 000 sats · 5 015 sats bloqueados"*; avatar del árbitro: la seña de Mayra (sin `arbiter`, una balanza gris que pinta el motor). Es **un chat aparte entre tú y el árbitro**: Sijú tiene el suyo y no ves lo que dice.
- **Adjuntar prueba:** la hoja de adjuntos del chat, con tres opciones (paso 2).

### 6.2 Pasos

| # | Paso | Qué pasa |
|---|---|---|
| 1 | El árbitro entra | *"Esperando a que se asigne un árbitro."* (≈ 1 s) → *"Mayra, de La Plaza, ha tomado tu disputa."* · *"Mayra: Buenas tardes. Esta disputa la llevo yo: La Plaza es mi nodo. Aquí hago de árbitro y hablo solo por este chat."* · *"Mayra: Que nos conozcamos no cambia nada: decido con pruebas. La otra parte dice que pagó. ¿Qué pruebas tienes?"* |
| 2 | **Adjuntar prueba** | Opciones: **Captura de mi Historial de TuZona** ✔ · **El comprobante que me mandó** (*"Mayra: Ese comprobante lo hizo la otra parte. Necesito lo que tú ves en tu banco."* y se vuelve a elegir) · **Mis 12 palabras, para que vea mi wallet** (pensamiento: *"No. Las 12 palabras no se dan. Ni a un árbitro, ni a Mayra. Quien te las pide, te quiere robar."* y se vuelve a elegir). |
| 3 | Pensamiento | *"Aunque su foto estuviera perfecta, la foto no es el pago. Solo vale lo que veo en mi Historial."* |
| 4 | Mensaje del jugador | Con autocompletado: *"No me llegó nada. En mi Historial de TuZona no hay ningún ingreso suyo."* |
| 5 | El árbitro pide a la otra parte | *"Mayra: Gracias. Le he pedido a la otra parte el detalle de su transferencia en el banco, con el número de operación."* · pensamiento: *"Sijú no ha vuelto a escribir."* · *"Mayra: La otra parte no ha enviado el detalle de su banco. Cancelo la operación."* |
| 6 | **El fallo** | Mostrón: *"Disputa resuelta a tu favor."* · tarjeta **"Cancelada por el árbitro"** · *"Tus sats siguen en tu wallet."* → banner de Naranjita: el pendiente pasa a *"Cancelado · no salió de tu wallet"*. Saldo Lightning sin cambios. Pensamiento: *"Nunca salieron."* |
| 7 | Sijú | Pensamiento: *"Mañana se hará otra cuenta. «Nuevo», otra vez."* Fin del minijuego. |

- **No hay derrota.** Ninguna elección deja perder los sats.
- **Pasa al capítulo 7** (decidido al aprobar, pregunta 19): la vista **Comparar** (tocar en el comprobante la tarjeta que no es la tuya, la hora que no ha llegado y el número que no está en tu banco). El comprobante falso sigue teniendo esos fallos (sección 7.8), por si alguien lo mira de cerca, pero la lección no depende de encontrarlos.
- **Duración:** 1:20–1:35.
- **Pistas:** *"¿Qué prueba sale de tu banco y no de su foto?"*

> **Exactitud:** en Mostro, la disputa la toma un **resolutor** (el operador del nodo o alguien que él designa). Hasta entonces no se puede escribir. Habla con **cada parte por un chat aparte**, cifrado, y la app **descarta los mensajes de cualquier otra clave**. Se adjuntan fotos o PDF; cada parte puede además compartir con el resolutor la clave del chat de la operación (solo lectura). Decide **`admin-cancel`** (los sats vuelven a quien vende sin haber salido; orden `canceled-by-admin`) o **`admin-settle`** (van a quien compra). Tras una cancelación la orden **no vuelve al libro**. La disputa no tiene coste; quien la pierde no recibe calificación (solo se califica tras completar), puede perder la fianza si el nodo la usa y el operador puede bloquearlo. En la realidad una disputa tarda horas, no minutos (lo dice el manual). # REVISAR con alguien que haya resuelto disputas (Bosstro) qué le pide el resolutor a quien dice haber pagado.

## 7. Mostrón: la app P2P

**Nombre** (decidido el 9 de diciembre de 2026): **Mostrón**, una parodia que recuerda a Mostro. Lema: *"Compra y vende sats entre personas."* **Icono propio** (ICON-mostron, sección 12, decidido al aprobar): **un troll verde fuertote**, guiño a Mostro con dibujo propio, **sin copiar su mascota** (el rayo verde con cara de duende) ni nada que se le parezca.

### 7.1 Instalarla

Desde Apklisto. Ficha: **Desarrollador: Equipo Mostrón** · *"Compra y vende sats por pesos con otras personas. Sin cuentas. Sin custodia."* Mismos hábitos: buscarla y mirar quién la publica. **No hay copia falsa** (las apps falsas son del capítulo 7). **Ojo, fuera del juego:** la Mostro real **no está en Apklis**; el manual lo dice claro y da los enlaces oficiales (sección 11).

### 7.2 Primera vez

Una pantalla, sin mascota:
- *"Mostrón no te pide nombre, ni teléfono, ni carné. No guarda tus sats: quien vende los bloquea en su propia wallet hasta que se completa la operación."*
- **Empezar**.

**Una sola tarjeta** (decisión de la persona, 9 de diciembre de 2026): se quitó la segunda (*"Una orden es un anuncio… El libro es la lista de todas…"*). Lo de orden y libro lo cuenta **Mayra** al abrir el libro (*"Mayra: —Cada tarjeta es una orden: alguien que vende sats por pesos. El libro es la lista de todas."*); lo del nodo ya lo contó en la lata.

Sin elegir nodo (Ajustes, solo lectura: *"Nodo: La Plaza"*). **Sin "Palabras secretas"** de la cuenta: la app real las tiene (12 palabras que guardan tu reputación, no sats, y tampoco se dan a nadie); el juego no las pide y lo cuenta el manual.

### 7.3 Comprar (E3)

**Pantallas 1, 2, 3, 6, 7 y 9** (sección 7.9).

1. **Libro** › **Comprar BTC**: *"4 órdenes"*. Mayra, al lado: *"Mayra: —Cada tarjeta es una orden: alguien que vende sats por pesos. El libro es la lista de todas."* Tarjetas **sin alias** (sección 7.9). Entre ellas:
   - **La buena:** *"{cup} CUP · Monto fijo · por 1 500 sats"* (sin prima) · TuZona · *"★ 4,8 · 87 calificaciones · desde {mes −10}"*.
   - **La barata:** *"{cup_min} – {cup_max} CUP · Precio de mercado · −6,0 % prima"* · TuZona · *"★ Nuevo"*.
   - Dos de relleno: una solo **Efectivo**; otra con mínimo de 50 000 sats.
2. **Elegir.** Con **la barata**, dos banners y vuelve al libro (no se puede tomar): *"Mayra: —¿Sin una sola calificación y más barato que nadie? Puede ser honrado. O puede ser pesca."* · *"Mayra: —Y si algo sale mal, es tu palabra contra la de alguien sin historia. La primera vez, con quien tenga calificaciones."* Con las de relleno: *"Mayra: —Esa es en efectivo, en persona."* / *"Mayra: —Esa vende mínimo 50 000."* Con **la buena**: *"Mayra: —Esa. Ochenta y siete calificaciones, y desde hace meses. Poquito, la primera vez."*
3. **Tomar orden** (detalle): *"Compras sats"* · *Pagas* {cup} CUP · *Recibes* 1 500 sats · *Pagas con* TuZona · vendedor ★ 4,8 · 87 calificaciones · nota: *"Al tomarla, quien vende bloquea los sats. Solo pagas cuando estén bloqueados."* Pensamiento: *"Mi cubo tiene hueco para 2 002. Caben."* → **Tomar orden**.
4. **Recibir tus sats:** *"Vas a recibir 1 495 sats (1 500 menos 5 de comisión). Pega una factura por ese importe."* → **Naranjita** → Recibir → Lightning → **1 495** (autocompletado) → Crear factura → **Copiar** → **Mostrón** → **Pegar** → **Enviar factura**.
5. *"Esperando a que el vendedor bloquee los sats…"* (≈ 1 s) → la operación pasa a **Activa**, chip **TE TOCA**: *"Envía {cup} CUP al vendedor."* · tarjeta con candado *"Los sats están bloqueados. Ya puedes enviar el pago."* El alias aparece ahora: **grunch-tocororo**, con la línea gris del motor sobre el alias arriba del chat (sección 7.11). Banner: *"Mayra: —¿Ves? Sus sats ya están en la lata. Ahora pagas tú, tranquilo."* (`m`) / *"…tranquila."* (`f`) / *"…sin miedo."* (`n`). **Desde que se toma, la orden desaparece del libro** (decisión de la persona, 9 de diciembre de 2026; como en Mostro): el libro queda con 3 órdenes.
6. **Chat** (Tocororo), textos de la persona (9 de diciembre de 2026), cada dato en su mensaje para que la pulsación larga copie solo la tarjeta: *"Buenas. Mi tarjeta TuZona: 0000 0000 0000 2093"* · *"Móvil a confirmar: no hace falta."* · *"Cuando haga la transferencia, dele en Mostrón a «Fiat enviado». En cuanto lo vea en mi banco, libero."* (Ya no dice *"me marcas"*; de usted, como el resto del chat; y deja claro que libera al verlo en su banco, revisión del 9 de diciembre de 2026.)
7. **TuZona.** Mayra, al lado: *"Mayra: —A quien no conoces, por «A una tarjeta». «A un amigo» es para tus contactos guardados."* · *"Mayra: —Y en la descripción, nada de sats ni bitcoin. «Pago», o nada."* → **Transferir** → **A una tarjeta** (a un desconocido solo se le paga así; **A un amigo** es solo para contactos guardados y, sin ellos, sale vacía: *"Todavía no tienes amigos guardados."*) → **el jugador rellena el formulario** (decisión de la persona, 9 de diciembre de 2026, como en EnZona): **pega** la tarjeta copiada del chat, **escribe** {cup}, deja vacío el móvil a confirmar, la descripción es opcional (sugerencia gris *"Pago"*) y **elige su tarjeta de origen** (solo tiene una) → **ACEPTAR**.
   - **Tarjeta que no coincide** (`card_error`): *"Ese número no coincide. Cópialo otra vez del chat de Mostrón."* No se envía.
   - **Importe distinto** de {cup}: aviso del motor *"Ese importe no coincide. Mira la cifra exacta en Mostrón."* No se envía y deja seguir escribiendo.
   - → ruedita de 1 s → *"Transferencia realizada."* → se abren los **Detalles de la transferencia**, como en EnZona (esquema §2.3.1): logo del banco (Banco Unido), tarjeta de destino `0000 0000 0000 2093`, *"Transferencia confirmada"*, importe, fecha y hora, No.Operación `TZ8790A5512`, *"Móvil a confirmar: —"*, la fila del titular y su banco (la cuenta de origen: `{nombre}`, Banco Único, `(4821) CUP`) y un QR de decorado. **Datos siempre inventados.** → pensamiento: *"Hoy sí."* (TuZona, que en el Prólogo no funcionaba).
8. **Mostrón** → **«Fiat enviado»** (`await: fiat_sent`; nombre del botón decidido por la persona, del equipo de Mostro) → el jugador, en el chat: *"Hola, ya envié el dinero y le di a «Fiat enviado». Cuando pueda, revise."* → *"Esperando a que el vendedor libere tus sats."* → Tocororo: *"Me llegó. Libero."* → *"Operación completada."* → banner de Naranjita: *"Recibidos 1 495 sats por Lightning."* → jugador: *"Listo, gracias."* · Tocororo: *"Gracias a usted. 5 estrellas."*
9. **Calificar: la app lo pide** (`await: rate`). Mayra, al lado: *"Mayra: —Ahora tú. Califica: así el siguiente sabe con quién trata."* Mostrón abre sola **Calificar** (textos del motor): *"Operación completada"* · *"Califica a grunch-tocororo"* · *"Tu calificación se suma a su reputación: así otras personas saben con quién tratan."* · estrellas de 1 a 5 · **Enviar calificación** (apagado hasta elegir). Sin **Cerrar** mientras el guion lo espera; si sale, queda en **Requieren tu acción** con *Calificar*. Pista y botón "?": *"Toca las estrellas, de 1 a 5, y después Enviar calificación."* Con cualquier número sigue.

### 7.4 Vender (E4 y E6)

1. **+** → **Crear orden** (pantalla 4): **Comprar / Vender** (Vender en salmón) → **Monto fijo en sats: 5 000** (autocompletado) → **el juego rellena el precio**: *"Recibes {cup} CUP"*, sin "≈" y **sin prima** (en una orden de monto fijo no hay prima; decidido el 9 de diciembre de 2026; en la app real ese precio lo pones tú, y lo cuenta el manual) → método **TuZona** (único método del jugador, ya marcado) → **Publicar orden**. La orden pública lleva **solo el método**, nunca la tarjeta.
2. **Tu orden de venta:** *"Esperando a que alguien tome tu orden."* En E6, el formulario recuerda la última orden (pregunta 17).
3. Cuando alguien la toma: *"Esperando la factura del comprador…"* (≈ 1 s) → **Bloquear tus sats** (pantalla 5): *"A pagar: 5 015 sats"* · *"Incluye 15 sats de comisión."* · QR · nota con candado: *"Los sats quedan retenidos: no salen de tu wallet hasta que confirmes el pago."* · *Comprador* {alias} con su reputación (pregunta 18) · *Recibes* {cup} CUP · TuZona · botón **Abrir en mi wallet** · enlace **Cancelar operación**.
4. Tras pagar en Naranjita, la operación pasa a **Activa**: *"Esperando a que el comprador envíe {cup} CUP."* · *"Pásale tus datos de TuZona por el chat."* · tarjeta *"Tus sats están bloqueados."* Secundarios: **Cancelar** (de mutuo acuerdo) y **Abrir disputa**.
5. Cuando la contraparte marca **«Fiat enviado»** (*"{alias} marcó: Fiat enviado."*): chip **TE TOCA** · *"Confirma que recibiste {cup} CUP."* · *"Revisa tu cuenta de TuZona antes de liberar. Liberar no se puede deshacer."* · botón principal **Confirmar y liberar sats**; secundarios **Cancelar** y **Abrir disputa** (nunca dos botones salmón iguales).
6. **Confirmar y liberar sats** abre la hoja: *"¿Liberar los sats? No se puede deshacer. Libera solo si el dinero ya está en tu cuenta."* · **Sí, liberar** / **Volver**.

### 7.5 Operaciones y estados

- **Operaciones** (pantalla 10): **Requieren tu acción** (chip **TE TOCA** + verbo: *Agregar factura*, *Bloquear sats*, *Enviar pago*, *Liberar sats*, *Calificar*) · **En curso** · **Cerradas**.
- **Línea de tiempo** en cada operación. Comprador: *Orden tomada → El vendedor bloquea los sats → Envías el pago → El vendedor libera tus sats → Recibes tus sats → Calificas.* Vendedor: *Orden tomada → Bloqueas los sats → El comprador envía el pago → Confirmas y liberas → Calificas.*
- **Estados** (en pantalla · protocolo): Publicada · `pending` — Esperando factura · `waiting-buyer-invoice` — Esperando bloqueo · `waiting-payment` — Activa · `active` — Pago enviado · `fiat-sent` — Pago en camino · `settled-hold-invoice` — Completada · `success` — Cancelada · `canceled` — Cancelada de mutuo acuerdo · `cooperatively-canceled` — Cancelada por el árbitro · `canceled-by-admin` — Resuelta por el árbitro · `settled-by-admin` — En disputa · `dispute` — Expirada · `expired` (no se usa en el guion).
- **Chips:** punto de 6 px + etiqueta en mayúsculas: `TE TOCA` (lima), `ESPERANDO` (ámbar), `ACTIVA`, `DISPUTA` (salmón), `CERRADA` (gris).

### 7.6 Plazos

La app real da un plazo a cada paso: la orden dura en el libro unas 24 horas; tras tomarla, cada parte tiene unos 15 minutos para su paso; desde el bloqueo hasta liberar, alrededor de un día (según el nodo), y al final Mostro cancela o abre una disputa sola. Cada nodo pone los suyos. **Mostrón no muestra cuentas atrás** (regla de ritmo). Decidido (pregunta 9): una sola línea fija, sin número, en Bloquear tus sats: *"La factura vence en unos minutos."* El manual cuenta los plazos.

### 7.7 Naranjita: el pago bloqueado

Naranjita 1.3 **no cambia de versión**. Un pago a una factura retenida se ve en los movimientos como **"Pendiente · retenido por Mostrón"** con un candado gris, y el saldo Lightning muestra aparte *"Retenidos: 5 015"*; lo disponible para mandar baja en esa cantidad. Si se libera: *"Pagado · 5 015 sats · Mostrón"*. Si se cancela: *"Cancelado · no salió de tu wallet"* y lo disponible vuelve. (Las wallets reales lo muestran como "pendiente", "en espera", "congelado" o "en tránsito", según la wallet.) **Comisión de ruta** del pago de bloqueo: **0**, como en los capítulos 4 y 5 (el nodo de Naranjita no cobra por pasar pagos). La comisión de ruta del pago a quien compra **la paga el nodo de Mostrón**: quien compra recibe exactamente 1 495.

### 7.8 El comprobante falso

Es la **captura de su pantalla**: imagen que **dibuja el motor** con el aspecto de los Detalles de TuZona ("Transferencia confirmada"): el importe exacto de la orden, el banco de destino (Banco Único, el tuyo), una tarjeta de destino completa que acaba casi como la tuya (`0000 0000 0000 4281` en vez de `…4821`), fecha de hoy, **hora futura** (hora del teléfono + 12 min), un número de operación que no existe en tu Historial (`TZ8821D3467`) y, como en EnZona, **la cuenta de origen con el nombre de quien paga** (*Raidel Pérez Castillo*, inventado, y su tarjeta `…7315`). **Es el único sitio donde se ve el nombre de quien paga:** en tu Historial, los ingresos no lo llevan. Ningún dato real; TuZona es ficticia. Aunque nadie lo comprueba en el guion, los fallos están ahí para quien mire de cerca.

### 7.9 Las diez pantallas y sus textos

Etiquetas cortas y funcionales como las de la app real (lo cubre el permiso, sección 7.10), para que el alumno la reconozca después; **las frases largas, reescritas con nuestra voz**. Vocabulario: **sats**, **wallet** y **árbitro** (canon); la app real dice BTC, billetera y resolutor (pregunta 4).

| # | Pantalla | Qué lleva |
|---|---|---|
| 1 | **Libro** | Barra inferior **Libro · Operaciones · Chat**. Arriba, segmento **Comprar BTC / Vender BTC** (como en Mostro; decisión de la persona, 9 de diciembre de 2026) y *"N órdenes"*. Tarjetas: chip *"CUP"*, *"hace N min"*, importe en CUP grande, *"Precio de mercado"* con su prima (`+x,x %` ámbar, `−x,x %` lima) o *"Monto fijo · por N sats"* (sin prima), fila de método (icono de tarjeta + *"TuZona"*), franja *"★ 4,8 · 87 calificaciones · desde mar 2026"* o *"★ Nuevo"* (estrella gris). **Sin alias.** Una orden tomada **desaparece del libro**. Botón flotante lima **+** (*Crear orden*), en las dos pestañas: publica una orden de **compra o de venta** (la persona quiere poder publicar una orden para vender desde el libro). Fuera de un `create_order` del guion, el formulario se abre pero **Publicar orden** no publica: aviso breve *"Ahora no puedes publicar otra orden."* (propuesta). |
| 2 | **Tomar orden** | Chip *"Compras sats"*, *Pagas* / *Recibes*, *Pagas con*, vendedor y reputación, nota *"Al tomarla, quien vende bloquea los sats. Solo pagas cuando estén bloqueados."*, botón **Tomar orden**. |
| 3 | **Recibir tus sats** | *"Vas a recibir N sats"*, campo para pegar la factura, **Enviar factura**, enlace *"Cancelar operación"*. |
| 4 | **Crear orden** | Comprar / Vender (salmón), monto fijo en sats, *"Recibes N CUP"* (lo rellena el juego), método, **Publicar orden**. |
| 5 | **Bloquear tus sats** | *"A pagar"* con la cifra grande, *"Incluye N sats de comisión"*, QR, nota del candado, *Comprador* {alias} y reputación, *Recibes* N CUP · TuZona, **Abrir en mi wallet**, *"Cancelar operación"*. |
| 6 | **Tu operación** | Chip, titular (*"Envía N CUP al vendedor"*, *"Confirma que recibiste N CUP"*…), línea de tiempo, tarjeta del chat y barra de acciones con un solo botón principal (**Fiat enviado** / **Confirmar y liberar sats**) y los secundarios **Cancelar** y **Abrir disputa**. En las esperas, ningún botón principal. |
| 7 | **Chat de la operación** | Cabecera con avatar, alias y contexto (*"Le vendes 5 000 sats · te toca liberar"*). Arriba del chat, una línea gris fija sobre el alias; al tocar el alias o el avatar, la hoja **Sobre este nombre** (sección 7.11). Antes del bloqueo: *"Todavía no hay chat: se abre cuando los sats estén bloqueados."* Fotos: solo las que manda el guion. |
| 8 | **Disputa** | Chat › pestañas **Mensajes · Disputas**. *"Esperando a que se asigne un árbitro"* → *"Un árbitro ha tomado tu disputa."* → chat aparte con el árbitro, **Adjuntar** → resultado. |
| 9 | **Calificar** | Se abre sola al completarse una compra (la app lo pide): *"Operación completada"* · *"Califica a {alias}"* · *"Tu calificación se suma a su reputación: así otras personas saben con quién tratan."* · estrellas de 1 a 5 · **Enviar calificación** (y **Cerrar**, solo si el guion no espera `rate`). |
| 10 | **Operaciones** | **Requieren tu acción** · **En curso** · **Cerradas**, con chips. |

**Ajustes** (sin número): *"Nodo: La Plaza"* y una línea: *"El nodo no guarda tus sats, pero sus árbitros deciden las disputas. Elige un nodo de confianza."* **Acerca de** (texto del motor): que Mostrón es una app del juego que imita a **Mostro**, una app real de código abierto, con permiso de su equipo; que no usa su código ni sus dibujos; que los sats son del Simulador y no tienen valor real.

### 7.10 Diseño

**Permiso** (según la persona, 9 de diciembre de 2026): el permiso del equipo de Mostro **cubre también el diseño**: la paleta, la disposición y las etiquetas cortas. Mostrón los imita (su `DESIGN_SYSTEM.md` y sus capturas) **con código y dibujos propios**. No cubre ni se usa: el código (AGPL), el archivo de textos (`app_es.arb`), la mascota ni ninguna otra pieza gráfica. **Las frases largas se reescriben igualmente con voz propia.** Quien dirige el juego es del equipo de Mostro: el nombre Mostrón y su icono propio no necesitan otro permiso (pregunta 2).

- **Color (tema oscuro):** fondo `#12161F` · tarjetas y modales `#1A2030` · barras `#151A24` · **lima** `#92D64F` con tinta `#12161F` (te toca, éxito, botón principal) · lima suave `#C6F09A` (chips) · **salmón** `#FF8B8B` con tinta `#2A1015` (vender, error, disputa) · **ámbar** `#F7DE72` / punto `#F2D14B` (espera) · gris `#A6B0C2` (cerrado) · texto `#EEF1F6` / `#D6DCE8` / `#8B97AD`. **Nada naranja** dentro de Mostrón: el naranja del teléfono es solo de Naranjita y de lo que es Bitcoin en tu poder.
- **Tipografía:** **Outfit** para la interfaz y **Manrope** (cifras tabulares) para importes, sats, primas y estrellas. Las dos con licencia OFL: se incluyen en subconjunto, con su `OFL.txt`, vigilando el peso del APK.
- **Forma:** tarjetas con radio **18**, modales 24, botón principal 16, chips en píldora; superficies planas, sin sombras; márgenes laterales de 18; sin transiciones entre pantallas.
- **Iconos:** solo **Material** (`_rounded`), que ya trae Flutter.
- **Sin mascota** en ninguna pantalla: donde la app real la pone (barra superior, primera vez, esperas), Mostrón pone su icono pequeño o nada.

> **Modo Simulador real** (más adelante): Mostro móvil o la web de Mostro contra un `mostrod` y un relay propios en regtest, con contrapartes del taller. # REVISAR cuando exista.

### 7.11 Los alias: formato, guiños y aviso

**Decidido por la persona el 9 de diciembre de 2026** (también en `tone.md`): guiños al equipo de Mostro en los alias, con su handle de GitHub, y un aviso de que el alias sale al azar.

**Formato: en español, en minúsculas y con guion**, como los de Mostro (*crisp-hippo*, *amber-ox*), pero con **un animal de Cuba y un adjetivo** (*majá-dormido*, *bijirita-curiosa*). Por qué en español: quien juega lee español y no tiene por qué saber inglés; los animales de Cuba le dan voz propia a la parodia; y el guion y la minúscula bastan para que se reconozca la forma de Mostro y para que se lea como un nombre generado, no como el de una persona. El adjetivo concuerda con el animal (*catey-paciente*, *caguama-lenta*). El alias puede empezar una frase en minúscula (*"sijú-amable abrió una disputa."*), como en Mostro.

**Los guiños al equipo de Mostro:** algunos alias son **siempre el handle público de GitHub, tal cual y en minúsculas, + un animal de la fauna cubana** (*grunch-tocororo*). Nunca van solos. Equipo autorizado por la persona (9 de diciembre de 2026): grunch, catrya, arkanoider, andreadiazcorreia, matobi98 y forte11cuba (quien dirige el juego). Ningún otro handle ni nombre. Es un guiño autorizado por la persona, que es del equipo. **No dice nada de nadie:** en Mostrón, como en Mostro, el alias sale al azar y le puede tocar a cualquiera, honrado o no.

**El alias del estafador, reservado:** **sijú-amable** (animal + adjetivo, sin guiño) es **solo** de quien estafa en E4–E5, y en el capítulo 7 se le sigue llamando "Sijú". **Queda reservado:** no está en la lista de decorado, **no lo usará el minijuego permanente de Mostrón** y ningún otro alias lleva *sijú*. Así, ni un guiño ni un alias de práctica sale con el nombre del estafador.

| Operación | Alias | Tipo |
|---|---|---|
| E3, te vende | **grunch-tocororo** | Guiño (grunch, fundador de Mostro) |
| E4–E5, toma tu orden y abre la disputa | **sijú-amable** | Reservado para el estafador |
| E6, toma tu orden | **catrya-zunzún** | Guiño (catrya) |

**Alias de decorado** (para el motor, donde haga falta un alias sin guion: operaciones de otros, capturas, pruebas; el libro **no** los muestra, decisión 6): con guiño, *grunch-cocodrilo*, *catrya-almiquí*, *arkanoider-caimán*, *andreadiazcorreia-manatí*, *matobi98-jutía*, *forte11cuba-tomeguín*; al azar, *majá-dormido*, *bijirita-curiosa*, *catey-paciente*, *carpintero-madrugador*, *caguama-lenta*, *cartacuba-tranquila*, *cotorra-parlanchina*, *polimita-brillante*. Es la misma lista que usará el minijuego permanente de Mostrón. Regla de la persona (9 de diciembre de 2026). Ningún animal se repite entre ellos ni con los de la tabla, y ninguno es *sijú*.

**El aviso** (lo pide la persona: que se sepa que el nombre no es de nadie). Textos del motor (`ui_strings.dart`), en dos sitios:
1. **Arriba del chat de cada operación**, una línea gris fija, centrada, como las del sistema: *"Mostrón pone este nombre al azar en cada operación. No es el nombre de nadie."* Así sale la primera vez que aparece un alias (E3) y en cada chat nuevo.
2. **Al tocar el alias o el avatar** (en la cabecera del chat y en Bloquear tus sats), una hoja inferior **Sobre este nombre**: el avatar, el alias, las estrellas y *"Este nombre lo genera Mostrón automáticamente para esta operación. No es el nombre de nadie ni dice quién es: en la siguiente, la misma persona tendrá otro. Lo que sí la acompaña es su reputación: mírala para saber con quién tratas."* · botón **Cerrar**.

No va en la bienvenida (el alias aún no se ha visto) ni en el detalle de la orden (no lleva alias). Ningún personaje lo comenta.

> **Exactitud:** en Mostro el alias cambia, pero la reputación sí acompaña a la persona (en modo reputación). Por eso el aviso dice que el nombre no es de nadie, no que no esté conectado con nada.

## 8. TuZona en este capítulo

- **Funciona**, lenta: la ruedita de siempre dura un segundo y sale bien.
- **Como EnZona** (esquema §2.3.1): Transferir con **Recientes** y, arriba a la derecha, **Historial**.
- **Transferir** (`transfer`): a la tarjeta de Tocororo (E3), **por "A una tarjeta"**: a alguien que no conoces solo se le paga así; **"A un amigo" es solo para contactos guardados** (sin ellos, lista vacía). **El jugador rellena el formulario** (tarjeta pegada, importe exacto escrito, móvil vacío, descripción opcional, tarjeta de origen elegida); con otra tarjeta o con otro importe no se envía (sección 7.3). El destino es **su número de tarjeta**, nunca su nombre ni su alias. El concepto es neutro (*"Pago"*, o ninguno): nunca "sats" ni "bitcoin" (lo dice Mayra). **"Móvil a confirmar" es opcional** y se deja vacío (lo dice Tocororo).
- **Detalles de la transferencia** (nuevo, decisión de la persona, 9 de diciembre de 2026): se abren solos tras *"Transferencia realizada"*, como en EnZona: logo del banco, tarjeta de destino, *"Transferencia confirmada"*, importe, fecha y hora, No.Operación, Móvil a confirmar (*"—"*), la fila del titular y su banco y un QR de decorado. Datos siempre inventados (esquema §2.3.1).
- **Historial** (nuevo; antes "Movimientos"): lo que pagas tú, con `Banco(últimos 4)` de destino, importe, fecha, hora, ACEPTADA y número de operación; **los ingresos, solo la transacción** (importe, fecha, hora, número de operación), **sin nombre ni tarjeta de quien paga**. El guion fija qué hay en cada momento: en E4 y E5, **el pago a Tocororo de esta mañana** y ningún ingreso; en E6, el ingreso de Zunzún y, después, la salida a la abuela.
- **El nombre de quien paga** solo sale en la captura de su comprobante que te comparte (sección 7.8).
- **Números de tarjeta:** en el chat se pasan **completos**, como en la realidad; en Recientes y el Historial, `Banco(últimos 4)`; en los Detalles y los comprobantes, completos. Son ficticios: **`0000 0000 0000` + cuatro cifras distintas por persona**, sin pasar Luhn (decidido el 9 de diciembre de 2026, sustituye a la pregunta 20; ninguna tarjeta real empieza así). Tuya `…4821`, Tocororo `…2093`, la abuela `…5086`, comprobante falso `…4281` (destino) y `…7315` (origen).
- **Bancos:** **Banco Único** (el tuyo), **Banco Unido** (Tocororo) y **Banco Unánime** (la abuela): tres nombres, el mismo dueño (`tone.md`). **Nombres provisionales** (9 de diciembre de 2026): se quedan hasta que la persona elija otros.

## 9. Preguntas de la mesa y de Rolando (comprobación dentro de la historia)

Decisiones en el chat o en la mesa (`choices`), sin nota, como en los capítulos 1–5. No hay `questions.yaml` (pregunta 14): la prueba final usa la pregunta 6 del diagnóstico (a quién protege la garantía), que estas no copian.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | Minijuego 1, paso 2 (Mayra) | *"¿Quién paga primero?"* (lo pregunta Rolando en la viñeta y lo plantea Mayra) | Ninguno de los dos ✔ · Rolando paga primero · Yo mando primero | Se juega en la mesa (los billetes o los frijoles cruzan la raya) y *"Mayra: —¿Y si el otro ahora no manda nada?"*; vuelven solos. |
| P2 | Minijuego 1 (Mayra, mediadora y árbitro) | *"¿Qué hago yo con tus frijoles?"* | Me los devuelve: nunca salieron de mi lado ✔ (*"—Eso. Sin pago, no abro hacia él."*) · Se los da a Rolando igual, porque ya estaban en la lata · Se pierden | *Se los da a Rolando:* *"Mayra: —¿Sin que pague? La llave la tengo yo, y sin pago no abro hacia él."* · *Se pierden:* *"Mayra: —Aquí no se pierde nada. Si no hay trato, abro hacia ti."* |
| P3 | E7 (Rolando) | *"¿Y cómo supiste que el comprobante era falso? Yo me lo habría creído."* | En mi Historial no había nada: una foto no es un pago ✔ · Porque tenía un error en la tarjeta · No lo sabía: si llega la foto, se libera | *Un error en la tarjeta:* Rolando: *"¿Y si no llega a tener ni uno?"* → jugador: *"Daría igual. La foto no es el pago. El pago es lo que llega a mi banco."* · *No lo sabía:* Rolando: *"¿Y entonces por qué no se los liberaste?"* → jugador: *"Porque en mi Historial no había nada. La foto no es el pago: el pago es lo que llega a mi banco."* |
| P4 | E7 (Rolando) | *"¿Y Mostrón no es otro Happy Pay? ¿No te guarda los sats, como a mí los dólares?"* | No: siguen en mi wallet hasta que libero, pero si hay pelea decide el árbitro del nodo ✔ · Sí, como Happy Pay guardaba tus dólares · No, y nadie decide nada nunca | *Happy Pay:* Rolando repregunta con lo que vivió, sin dar la respuesta: *"¿Seguro? En Happy Pay yo veía un saldo. Y esta tarde, ¿dónde estaban los tuyos mientras esperabas?"* → jugador: *"En mi wallet. Mostrón no guarda nada: quien vende los tiene en su wallet hasta que libera. Pero si hay pelea, decide el árbitro del nodo."* · *Nadie decide:* Rolando: *"¿Y tu disputa de hoy? Alguien la decidió."* → jugador: *"Mayra, que hizo de árbitro. El nodo no me guarda los sats, pero si hay pelea, decide."* |

- **Respuesta correcta:** en la mesa, Mayra: *"—Eso."*; en E7, Rolando lo repite con sus palabras (*"O sea, que miro mi banco, no su foto."* · *"O sea, que la llave la tiene Mayra. Por eso hay que conocer a quien lleva el nodo."*). Las ramas de error acaban en la misma línea.
- **En E7, quien falla se corrige a sí mismo:** Rolando no da la respuesta; repregunta con lo que vivió y el jugador la dice. Así es el jugador quien explica.
- **El orden de las opciones** varía.
- P2 no pregunta "a quién protege" (lo cuenta Mayra en el paso 4 y lo mide la pregunta 6 del diagnóstico): pregunta qué pasa si no pagan.
- **Quitada** (tercera versión): la pregunta de Faro sobre cómo eligió vendedor. La reputación se comprueba al elegir en el libro de E3.
- **P1 ya no es una decisión aparte** (9 de diciembre de 2026, al quitar a Faro): la viñeta de E2 plantea el problema y el paso 2 del minijuego lo comprueba, sin repetirlo.

## 10. El mes, el indicador y los pesos de las órdenes

- `inherit: [salto]`, mismo mes que los capítulos 1–5. `hud: salary` en E1 y E7.
- **Los pesos de cada orden los calcula el motor** con una fórmula del guion: `CUP = sats × usd_btc / 100 000 000 × tasa_del_mes × (1 + prima)`, redondeado a la decena. En las órdenes de **monto fijo** (la de Tocororo y las del jugador) la prima es **0**. `usd_btc` es **una cifra fija del guion**, aproximada y con fecha: **100 000 dólares por bitcoin**, *"cifra de referencia del juego, diciembre de 2026"* (decidido, pregunta 7); la tasa es la del mes heredado (la del indicador). Es la misma fórmula que usa Mostro para el CUP (tasa informal × precio en dólares). El mismo número de sats cuesta más pesos en septiembre que en marzo: el peso se derrite también en la plaza.
- **El precio de la orden del jugador lo rellena el juego** (decidido el 9 de diciembre de 2026): *"Recibes {cup} CUP"*, sin "≈". El manual dice que en la app real ese precio lo pones tú (a precio de mercado con prima, o un importe fijo).
- **Se puede deducir el precio de bitcoin** de las órdenes (decidido). **Nadie lo comenta** ni lo presenta como dato; Mostrón no muestra precio por bitcoin, solo *"Precio de mercado"* y la prima, o el monto fijo. El manual dice que el precio sube y baja cada día y de qué fecha es la cifra del juego.
- Las transferencias de TuZona y el Historial usan las mismas cifras (`{cup:<orden>}`).
- **Ejemplo:** con 100 000 dólares por bitcoin y la tasa de septiembre (730 pesos por dólar), 1 500 sats son 1 100 CUP y 5 000 sats, 3 650 CUP.

### 10.1 Sats del jugador

Canal de 9 800 (capítulo 4). "Hueco" = lo que puede recibir. Las fichas de Marañón no cambian en todo el capítulo.

| Momento | Lightning | Disponible para mandar | Hueco para recibir | Retenido | Fichas (Marañón) |
|---|---|---|---|---|---|
| Al empezar | **7 798** | 7 798 | 2 002 | — | **500** |
| Compra 1 500 (recibe 1 495; comisión 5) | 9 293 | 9 293 | 507 | — | 500 |
| Bloquea para Sijú | 9 293 | 4 278 | 507 | 5 015 | 500 |
| Disputa cancelada | 9 293 | 9 293 | 507 | — | 500 |
| Bloquea para Zunzún y libera | **4 278** | 4 278 | 5 522 | — | **500** |

On-chain: 0 todo el capítulo. Tocororo bloquea 1 505 (1 500 + 5); Zunzún recibe 4 985 (5 000 − 15); el jugador no ve esas cifras.

## 11. Lo que cuenta el manual del alumno (no la historia)

- **Mostro** es una app real, de código abierto, para comprar y vender bitcoin entre personas sin dar tus datos (sin KYC). Funciona sobre **Nostr** y **Lightning**; cualquiera puede llevar un nodo. **Mostrón** es la versión del juego: imita sus pasos y su aspecto, con permiso de su equipo, con código y dibujos propios.
- **Dónde se consigue la real** (seguridad): **la Mostro real no está en Apklis.** Si la ves ahí, en un grupo o te la pasan por Zapya, desconfía. Se descarga de las *releases* oficiales del proyecto en GitHub (`github.com/MostroP2P/app/releases`) y se comprueba antes de instalar, como se enseña en el capítulo 7. La web `mostro.network/app` funciona en el navegador, con aviso: escribir uno mismo la dirección, y sus 12 palabras son solo de la cuenta de Mostro, nunca las de la wallet (decidido por la persona, 9 de diciembre de 2026: sin Zapstore, `SHA256SUMS.txt` ni versión mínima de Android, que no están comprobados).
- **Vocabulario de la app real:** *resolutor* (árbitro), *billetera* (wallet), *Confirmar y liberar sats*. Dentro de Mostrón ya se usan, como en Mostro, las pestañas *Comprar BTC / Vender BTC* y el botón *Fiat enviado* (decisión de la persona, 9 de diciembre de 2026).
- **Qué es cada cosa:** una **orden** es un anuncio de compra o venta; el **libro** es la lista de órdenes; el **nodo** las junta, cobra la comisión y resuelve las disputas.
- **La garantía con *hold invoices*:** quien vende paga una factura retenida; se cobra al liberar o se deshace al cancelar. Las wallets lo muestran como "pendiente", "en espera", "congelado" o "en tránsito". A quién protege y por qué. El nodo tiene el secreto que completa el pago (custodia de unos segundos): por eso se elige un nodo de confianza. **Liberar se ve instantáneo** para quien usa la app; por dentro son dos pagos y, si el segundo falla, el nodo lo reintenta (decidido por la persona, 9 de diciembre de 2026).
- **El precio:** en la app real **lo pones tú** al crear la orden: a precio de mercado con una prima (más o menos que el mercado) o un importe fijo. En el juego lo rellena la app.
- **Comisiones:** cada nodo pone la suya, normalmente entre el 0,5 % y el 1 % en total, a medias entre quien compra y quien vende. La comisión de ruta del pago a quien compra la paga el nodo.
- **Plazos** (típicos; cada nodo pone los suyos): unas 24 horas en el libro; unos 15 minutos por paso al tomar; alrededor de un día (hasta dos en algunos nodos) desde el bloqueo hasta liberar; al agotarse, se cancela o se abre una disputa sola.
- **Cancelar:** sin la otra parte, solo antes del bloqueo, y **es una opción buena** si no te fías de quien tomó tu orden; después, solo de mutuo acuerdo o con disputa.
- **Reputación:** estrellas, calificaciones y "desde"; el primer voto cuenta la mitad; con cero, "Nuevo". El alias cambia en cada operación. **Los alias de Mostrón** (sección 7.11): los pone la app al azar y no dicen quién es nadie; algunos son un guiño al equipo que hace Mostro (*grunch-tocororo*, *catrya-zunzún*…), y aun así no dicen nada de esas personas: el nombre le puede tocar a cualquiera. En Mostro son en inglés (*crisp-hippo*). **Modo reputación** y **modo privacidad total**. Las **Palabras secretas** de la cuenta (12 palabras que guardan tu reputación, no sats; tampoco se dan, "ni siquiera al soporte de Mostro"). Quien estafa puede tirar su cuenta y volver como "Nuevo": por eso pesan las calificaciones y el tiempo. Con alguien sin historia, si algo sale mal, es tu palabra contra la suya. Se puede importar reputación de **@lnp2pBot**, que sigue funcionando.
- **Sin KYC no es anonimato:** tu tarjeta de banco y lo que escribes en el chat sí dicen quién eres. Y si compartes la captura de una transferencia tuya, compartes tu nombre: en EnZona sale el titular que envía.
- **El banco, como EnZona:** al transferir, el destino es un número de tarjeta; en tu historial, un ingreso solo dice importe, fecha, hora y número de operación, no quién te pagó. El **móvil a confirmar** es opcional: no hace falta darlo ni pedirlo. El **concepto**, neutro (*"Pago"*): nunca "sats", "bitcoin" ni "cripto", porque es lo que hace que bloqueen cuentas. # REVISAR con la comunidad cubana el texto exacto de un ingreso en EnZona.
- **Disputas:** cuándo abrirlas, qué pruebas sirven (lo que sale de tu banco, no capturas que manda el otro; y ojo: **una captura tuya también se puede falsificar**, por eso el resolutor habla con las dos partes, les pide pruebas y decide a quién libera los sats; lo normal es que quien compra le mande la captura a quien vende, tapando su nombre, y que quien vende lo compruebe en su propio historial antes de liberar), quién decide, chat aparte con cada parte, compartir el chat de la operación. El resolutor nunca pide las 12 palabras; *"cualquier otra persona que te escriba sobre la disputa puede ser un impostor"* (manual de Mostro; se trabaja en el capítulo 7). En la realidad tardan horas. Perder una disputa no deja una mala calificación (solo se califica al completar), pero el nodo puede bloquear a quien estafa. Sin tokens ni códigos de verificación del resolutor: la defensa es que el resolutor habla dentro de la app, nunca por fuera (decidido por la persona, 9 de diciembre de 2026). **Bosstro**, la app de quienes resuelven (curso avanzado).
- **Estafas típicas del P2P en Cuba:** el comprobante o el SMS falso (mirar de cerca: la tarjeta, la hora, el número de operación; y aun así, solo vale lo que llega a tu banco); pedir seguir por otra mensajería; la prisa y las historias tristes; pagar desde la tarjeta de otra persona (**triangulación**: el dueño de la tarjeta reclama y el problema es tuyo; Mostro la documenta); la cuenta nueva demasiado barata; el que pierde y vuelve con otro nombre. # REVISAR con la comunidad cubana.
- **La tasa:** el precio en pesos sale de la tasa del dólar en la calle × el precio de bitcoin en dólares. En la vida real, **elTOQUE es una de las fuentes de precio de Mostro para el CUP**; el juego usa su fuente ficticia, **elTope**, con valores fijos de referencia (decidido el 9 de diciembre de 2026: no depende de datos reales). El precio de bitcoin sube y baja cada día; el juego usa una cifra fija con fecha.
- **Lo que el juego simplificó:** un solo nodo, sin plazos ni cuentas atrás, contrapartes con guion, una disputa que se resuelve en minutos, el precio que rellena el juego, que el formulario recuerde la última orden, que no se pueda cancelar a Sijú antes del bloqueo ni liberarle, calificar solo una vez, sin Palabras secretas en Mostrón, comisión de ruta 0 y precio de bitcoin fijo.

## 12. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja** (como mucho, sus manos; en los minijuegos, según su género, del kit), **sin texto** (ni letreros, ni números, ni marcas, ni pantallas con contenido), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente** (de perfil vale); los vecinos se reconocen por su seña. **Las contrapartes de Mostrón nunca se dibujan.** Luz de lámparas crema pálida, nunca ámbar. Numeración propia del capítulo (`art/requests/06-the-plaza/`, pregunta 13), desde IMG-001 en orden de aparición. Los objetos del minijuego siguen el lenguaje del kit: cenitales, en lámina, fondo transparente, misma escala y luz.

**Portada de este capítulo (ya hecha, sin encargo):** `05-the-blackout/IMG-006`.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E2 · el portal de Mayra | De día, mañana gris. El portal de Mayra (distinto del de Rolando: otra reja, plantas en latas, un sillón de balance). A la mesa, **Mayra de perfil**, reconocible por su **moño** y su **pulsera de cuentas**, con su **libreta con elástico** cerrada y un teléfono boca abajo; enfrente, **Rolando de espaldas** (camisa de cuadros remangada, su taza de peltre). Espacio libre en el centro de la mesa. Nadie de frente. | Ninguno |
| IMG-002 | E7 · Rolando con sus sats | De noche. El portal de Rolando con **su lámpara recargable** (halo crema pálido). **Rolando de espaldas o de perfil**, camisa de cuadros remangada, mira su **teléfono**, cuya pantalla da **un brillo naranja tenue** (sus sats, suyos). En la mesa, su taza de peltre. Calma; un poco de orgullo en la postura. | El brillo de la pantalla |
| IMG-003 | E7 · portada del capítulo 7 | Una mesa de noche, desde arriba en diagonal; un teléfono boca arriba con la pantalla encendida en **blanco frío** (sin contenido). Desde arriba, fuera del encuadre, **baja un hilo de pescar con un anzuelo** que casi toca la pantalla. Sombras largas. Inquietante, sin dramatismo ni figuras. | Ninguno |
| IMG-004 *(kit)* | Minijuego 1 · piezas | **Lámina "la lata"**, cenital, fondo transparente: **una lata de galletas redonda, cerrada**, gastada, sin dibujos ni letras (`lata-cerrada`); **la misma lata abierta**, con la tapa al lado (`lata-abierta`); **un candado pequeño cerrado** (`candado`) y **abierto** (`candado-abierto`); **una llave pequeña** (`llave`). Misma escala y luz que `billete` y `frijol-*`. | Ninguno |
| IMG-005 *(kit común)* | Minijuego 1 · manos de Mayra | **Manos de Mayra** en su gris del kit, con su **pulsera de cuentas**, en las posturas que le faltan: **girando una llave** (entre dos dedos), **entregando un objeto** y **recibiendo un objeto** (palma arriba, vacía). Cenitales, antebrazos cortados por el marco. | Ninguno |
| ICON-mostron *(icono de app)* | Apklisto, inicio, banners, cabecera de Mostrón | **Icono de Mostrón** (decidido al aprobar): **un troll verde fuertote**, de busto y **de tres cuartos** (no de frente), ancho de hombros y de cuello, brazos gruesos cruzados, nariz grande y redonda, orejas cortas y redondeadas, gesto serio pero bonachón, como un portero de confianza que guarda la puerta. Cuerpo en verde lima `#92D64F` con sombras planas en un verde más oscuro; fondo gris azulado muy oscuro `#12161F`. **Dibujo propio, que no se parezca a la mascota de Mostro:** sin forma de rayo, sin ojo amarillo, sin orejas puntiagudas, sin sonrisa pícara de duende, sin el contorno negro grueso de su pegatina. Plano, pocas formas, que se lea a 48 px (silueta reconocible: hombros anchos y brazos cruzados). Círculo de 192 px, como los demás iconos. **Sin texto. Sin naranja.** | Ninguno (lima, no naranja) |

**Reutilizadas (sin encargo):** `05-the-blackout/IMG-005` (mesa de día) como fondo del minijuego 1, o `kit/mesa-noche` aclarada si no existe; `05-the-blackout/IMG-006` como portada de este capítulo.

**Del kit, sin encargo:** `hands-jugador-<m|f|n>-*` (necesita `ofrece` en `m`, ya encargada en `02-everyones-ledger/KIT-mano-jugador-m-ofrece`), `hands-rolando-*` (entrega, recibe, apoyadas), `hands-mayra-apoyadas`, `-senala`, `frijol-*`, `billete`, `sign-mayra`, `sign-rolando`.

**No se encargan (lo hace el motor):** las pantallas de Mostrón, TuZona y Naranjita; los avatares de las contrapartes y la balanza del árbitro; el comprobante falso; la raya de tiza y los contadores.

**Cambios** respecto a la segunda versión: la lámina IMG-004 ya **no lleva la libreta de Mayra** (se quitó del minijuego). **Presupuesto:** 2 viñetas y la portada ≈ 450–600 KB, más la lámina, las manos y el icono ≈ 100–150 KB.

## 13. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Ya escrito en el esquema** (§2.3.1, §2.5, §2.9, §7.3, §12.12 y §12.13), que manda si hay diferencias con esta lista (por ejemplo, la tarjeta del jugador está en `tuzona.my_card`, no en `mostron`). **Sin personajes nuevos en el canon** si se acepta la pregunta 11: las contrapartes usan `counterpart` con `alias`, y el árbitro, `system` con `from`.

1. **App `mostron`** (el lint ya admite una app `mostro`: renombrarla) con su bloque arriba del guion: `version: "1.0"`, `node` (nombre), `my_card` (tarjeta ficticia del jugador, sección 8), `price` (`usd_btc` fijo con `date`, y `fee_pct: 0.6`), `orders` (el libro: `id`, `side: buy|sell`, `rating`, `reviews`, `since_months` o `new: true`, `premium` (solo a precio de mercado) o `fixed_sats` (prima 0), `min`, `max`, `method`, `takeable: true|false` y las líneas de Mayra si no se puede) y `fallback` para jugar suelto: Naranjita 1.3 con canal de 9 800 y 7 798 de tu lado, y **Marañón con 500 sats en fichas de La Esquina**.
2. **Operaciones con guion:** `trade` (`id`, `order`, `amount`, `counterpart` con su `alias` y su reputación, `card` de la contraparte si vende, `script` con las líneas de la contraparte en cada estado, `rate: true|false`). El alias se muestra solo desde que se toma la orden. El motor avanza los estados con los nombres del protocolo (sección 7.5).
3. **Acciones nuevas (`await`):** `take_order: <id>`, `submit_invoice`, `create_order: { side, sats, method }` (el precio lo pone el motor), `lock` (pagar el bloqueo con Naranjita), `fiat_sent`, `release` (con la hoja), `rate` y `attach_proof: <id>`. En TuZona, `tuzona_movements`. Intentos que no se completan: `cancel_attempt` y `release_attempt` (pensamiento y vuelta).
4. **Líneas nuevas:** `counterpart_marks: fiat_sent | dispute`, `dispute_result: cancel | settle`, `photo: receipt` (`receipt: { amount, card, time_offset_min, op }`).
5. **Naranjita, pagos retenidos:** `hold_invoice` (pagar deja un movimiento **Pendiente · retenido**), y el motor lo pasa a **Pagado** con `release` o a **Cancelado** con `dispute_result: cancel`. Lint: lo retenido no pasa de lo disponible para mandar.
6. **TuZona, movimientos:** `tuzona.movements` (lista fija) y la línea `tuzona_income` para el ingreso de E6. Lint: el comprobante falso no coincide con ningún movimiento en al menos dos campos; los números de tarjeta usan el prefijo ficticio.
7. **Minijuego `type: escrow`** ("La lata con candado"): `seats`, `items`, `steps` (`say`, `ask`, `lock`, `pay_fiat`, `count`, `release`, `cancel`), `hints`. Lint: los contadores cuadran; los frijoles solo salen de la lata hacia uno de los dos.
8. **Minijuego `type: dispute`** ("Las pruebas"): `receipt`, `movements`, `proofs` (una `correct`), `result`. Lint: una sola prueba `correct`.
9. **Variables:** `quehay_tentado`, `casi_libera`, `quiso_cancelar` (0/1), locales.
10. **Cifras calculadas:** `{cup:<orden>}`, `{since:<meses>}` (mes y año relativos al mes heredado), `{mi_tarjeta}` y `{tarjeta_<orden>}` (con el id de la orden, p. ej. `{tarjeta_tocororo}`, no con el alias). Lint: cada orden tiene `amount` y la fórmula da un número.

**Notas para el canon (no se añade sin decisión, pregunta 21):**
- `characters.yaml`: la nota de `counterpart` dice *"Contrapartes de Mostro"*; proponer *"de Mostrón (la app P2P del juego, que imita a Mostro)"*.
- `glossary.yaml`: las entradas **orden**, **garantía** y **disputa** nombran "Trato": cambiar a Mostrón. En **garantía**, que en la wallet se ve como *"Pendiente · retenido"*. En **reputación**: estrellas, **calificaciones** y **desde cuándo** (no "operaciones y días"). Añadir **calificación** (de 1 a 5 estrellas, al terminar; la primera cuenta la mitad) y **alias** (el nombre que la app da a cada operación; cambia cada vez). Añadir **libro** (la lista de órdenes) y **nodo** en su sentido de Mostrón.
- ~~`tone.md`: anotar que el permiso del equipo de Mostro cubre el diseño de Mostrón, y aclarar qué significa que los Agentes estén "siempre marcados" desde la decisión de inmersión (pregunta 12).~~ **Hecho** (9 de diciembre de 2026): `tone.md` recoge el permiso de Mostro (apartado "Mostro y Mostrón") y cómo se distinguen los Agentes (spec del capítulo 7, sección 3).
- `docs/curriculum.md`: cambiar "Tasa USD/CUP con tasaK" (tasaK no aparece en ninguna fuente de Mostro). En la vida real, elTOQUE es una de las fuentes de Mostro; en el juego, elTope con valores fijos de referencia (9 de diciembre de 2026).

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona a ritmo normal (tres personas, Android de gama baja); la estimación es de unos 15:45 (referencia; no es un límite).
- [ ] Nada avanza solo por tiempo; Mostrón no muestra cuentas atrás.
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue §4.8.

**P2P y garantía**
- [ ] Antes de pagar los pesos, el jugador ve que los sats ya están bloqueados.
- [ ] Al vender, el jugador bloquea antes de que le paguen, y Naranjita lo muestra como pendiente y retenido.
- [ ] Los datos de pago van siempre por el chat, después del bloqueo; nunca en la orden.
- [ ] El jugador solo libera después de ver el ingreso en TuZona › Historial.
- [ ] El jugador no puede liberar a Sijú; si lo intenta, la hoja de Mostrón y el pensamiento lo frenan.
- [ ] Cancelar antes del bloqueo se presenta como una opción legítima, no como un error.
- [ ] Sijú pide salir a QueHay, manda un comprobante falso y mete prisa; las tres cosas se nombran en E7 (el jugador se lo cuenta a Rolando).
- [ ] La disputa se resuelve con el Historial del jugador y la falta de prueba de Sijú; queda dicho que aunque el comprobante estuviera perfecto no sería un pago; el árbitro habla solo dentro de Mostrón y nadie da las 12 palabras.
- [ ] Al cancelarse, los sats retenidos vuelven sin haber salido; la orden no vuelve al libro; la tabla de §10.1 cuadra.
- [ ] Las tarjetas del libro no llevan alias; la reputación sigue el formato de Mostro (★ x,x · N calificaciones · desde …, o ★ Nuevo); en monto fijo no hay prima.
- [ ] La llave del nodo (decide las disputas y podría abrir la lata hacia su lado) está también en la versión mínima del minijuego 1.

**Contenido y seguridad**
- [ ] Se explican la primera vez: P2P (entre personas), orden, libro, nodo, garantía, bloquear, liberar, disputa, árbitro, reputación.
- [ ] Nadie comenta el precio de bitcoin ni promete ganancias; los pesos los calcula el motor.
- [ ] No se habla de comprar liquidez; el canal se cuenta con cubos de agua.
- [ ] La continuidad con el capítulo 5 se respeta: Rolando perdió sus dólares en Happy Pay; nadie dice que la mint de Pedrito desapareciera; el jugador conserva sus 500 fichas.
- [ ] El naranja solo para lo que es Bitcoin en tu poder (los frijoles que llegan a Rolando, su pantalla); Mostrón es lima, nunca naranja.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad.
- [ ] Faro no aparece (ni escribe ni se abre Susurro); solo lo recuerda un pensamiento en E1. En E7 es el jugador quien explica, y Rolando no da las respuestas.
- [ ] Nadie nombra el juego, el Simulador ni la práctica; Mostro se nombra solo en Acerca de y en el manual.
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco ni mensajería real; ningún código, archivo de textos ni pieza gráfica de Mostro, y **ningún rastro de su mascota**; las etiquetas cortas sí, las frases largas con voz propia; tarjetas ficticias que no empiezan como ninguna real.
- [ ] El manual dice que la Mostro real no está en Apklis y que se descarga de las *releases* oficiales del proyecto en GitHub.
- [ ] Las contrapartes nunca se dibujan; ninguna cara de frente.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

**Técnica**
- [ ] Funciona sin conexión (todo es simulado).
- [ ] Jugado suelto, instala Naranjita 1.3 con 7 798 en Lightning y 2 002 de hueco, y Marañón con 500 en fichas (`fallback`).
- [ ] La máquina de estados de Mostrón usa los nombres del protocolo de Mostro y es Dart puro, sin dependencias nuevas (las fuentes Outfit y Manrope, en subconjunto).
- [ ] Si se cierra la app a mitad de una operación, se retoma en el mismo estado.

## 15. Ganchos para capítulos futuros

- **Capítulo 7:** el que quiso engañar *"sigue por ahí, con otro nombre"*; **el falso soporte** que escribe por fuera durante una disputa (con la frase real del manual de Mostro: *"cualquier otra persona que te escriba sobre la disputa puede ser un impostor"*); apps P2P falsas (y que la Mostro real no está en Apklis); comprobantes y SMS falsos fuera del P2P; **la vista "Comparar"** del comprobante (decidido: tocar en un comprobante falso la tarjeta que no es la tuya, la hora que no ha llegado y el número que no está en tu banco).
- **Capítulo 8 (La fortaleza):** Rolando guarda sus sats y pregunta por algo más fuerte que el teléfono. (Mostro solo funciona por Lightning: en el capítulo 8 no se vende ni se compra por la cadena; lo comprado se pasa después a la cadena.)
- **Curso "P2P avanzado y Mostro":** operar como vendedor habitual, fijar el precio y la prima, elegir nodo, resolver disputas con Bosstro.
- **Tía Carmen repone los sats:** llegan con el hueco de 5 522 ya libre.
- **Tía Marta presume en el grupo** (E7, paso 0): en el capítulo 7, de ahí salen el número del jugador y lo de los sats (la tía falsa y P1).
- **Las 500 fichas** de Marañón siguen ahí para cuando haga falta (el pan, otro apagón).
- **Hoja de ruta de Naranjita:** sin versión nueva (1.3). Mostrón 1.0 es aparte.

## 16. Decisiones

### Ya decididas (9 de diciembre de 2026)

- La app se llama **Mostrón**, con icono propio y sin la mascota de Mostro.
- **El permiso del equipo de Mostro cubre también el diseño** (paleta, disposición y etiquetas cortas), según la persona. Las frases largas se reescriben con voz propia. Sin código, sin archivo de textos, sin mascota ni piezas gráficas.
- **Rolando** abrió un canal con lo que le sobró de la turbina y se lo gastó en el mercado antes del apagón: *"Con lo que me sobró de la turbina abrí un canal, como tú. Se me fue en el mercado antes del apagón: el cubo tiene hueco."* Al final: *"Los primeros que compro yo. Con mis pesos."*
- Mayra cambia sats por pesos **desde hace unos meses**.
- Se acepta que se pueda deducir el precio de bitcoin; nadie lo comenta; el manual dice que sube y baja cada día y la fecha.
- **El precio de Crear orden lo rellena el juego**, sin "≈" y con prima 0 en monto fijo; el manual dice que en la app real lo pones tú.
- Sin hablar de comprar liquidez. El canal, con **cubos de agua**; el minijuego 1 es su propia metáfora (la lata con candado).
- **Se quita la libreta** del minijuego 1 (recorte preventivo); la llave sigue en la versión mínima.
- El **falso soporte** pasa al capítulo 7.
- El capítulo 7 se sigue llamando **"Los Agentes"** por ahora; se decide con el capítulo 7. (Decidido después, con el capítulo 7: **"El anzuelo"**.)
- Duración realista ≤ 16 minutos. (Desde el 9 de diciembre de 2026, solo una referencia.)

### Decididas al aprobar (9 de diciembre de 2026)

Los números son los que citan las demás secciones ("pregunta N"). Las que tenían recomendación se cierran con ella, por defecto; lo que queda pendiente lleva `# REVISAR`.

1. **Icono ICON-mostron:** **decidido por la persona:** un troll verde fuertote, dibujo propio que no copia la mascota de Mostro, legible a 48 px, sin texto ni naranja, con el lima `#92D64F` y el fondo `#12161F` (sección 12).
2. **Permiso de Mostro.** **Decidido** (9 de diciembre de 2026, al revisar el guion): quien dirige el juego es del equipo de Mostro; **no hace falta pedir permiso** por el nombre Mostrón ni por su icono propio. Pregunta cerrada.
3. **Imitar con código propio:** **confirmado** por la persona (9 de diciembre de 2026).
4. **Vocabulario dentro de Mostrón:** canon (**sats**, **wallet**, **árbitro**) o el de la app real (*BTC*, *billetera*, *resolutor*). **Decidido:** canon dentro del juego y una tabla de equivalencias en el manual.
5. **Guía local: Mayra.** **Decidido:** Mayra (ya es del barrio y desconfía con método).
6. **Alias fieles a Mostro:** sin nombre en el libro; el alias aparece al tomar o ser tomado y cambia en cada operación. **Decidido:** así (aplicado); hace verdadera la frase *"Mañana, con otro nombre."*
7. **`usd_btc` y su fecha:** **decidido** (9 de diciembre de 2026): 100 000 dólares por bitcoin, *"cifra de referencia del juego, diciembre de 2026"* (`mostron.price`); el manual la cita así.
8. **Por qué vende el jugador:** la abuela necesita pesos y Tía Carmen se los repone. **Decidido:** mantener.
9. **Plazos en pantalla:** ninguno, o una sola línea fija sin número en Bloquear tus sats (*"La factura vence en unos minutos."*). **Decidido:** la línea fija; los plazos, en el manual.
10. **¿Se puede perder con Sijú?** **Decidido:** no; la hoja y el pensamiento lo frenan (sin derrota, como el resto).
11. **El árbitro en el canon:** `system` con `from: Árbitro`. **Decidido:** así, sin personaje nuevo.
12. **Sijú: ¿contraparte o Agente?** El canon dice que los Agentes están "siempre marcados como parte del juego", y la inmersión prohíbe marcarlos dentro de la historia. **Decidido:** Sijú es `counterpart`, sin marca; el manual dice que es un personaje; aclarar en `tone.md` qué significa "marcados".
13. **Nombre de la carpeta:** existe `content/chapters/06-p2p-market/` (vacía). **Decidido:** renombrarla a `06-the-plaza` y usar ese nombre en `art/requests/`.
14. **Sin `questions.yaml`**, como en los capítulos 4 y 5. **Decidido:** sí.
15. **La tarjeta barata ("★ Nuevo · −6 %"):** se queda (solo cuesta tiempo si se toca, y enseña lo de "Nuevo" y "tu palabra contra la suya") o se quita. **Decidido:** que se quede; es el primer recorte si pasa de 16. (Sustituido el 9 de diciembre de 2026: la duración es solo una referencia y no se recorta nada por tiempo.)
16. **Naranjita sin versión nueva** para pagar el bloqueo. **Decidido:** sí, la 1.3.
17. **Publicar otra orden tras la disputa:** la orden no vuelve al libro (como en Mostro); el formulario recuerda la última orden (simplificación del juego). **Decidido:** así.
18. **Reputación en la pantalla de bloqueo:** **decidido** (9 de diciembre de 2026): solo alias y estrellas, como en Mostro. Pensamiento de E4: *"Tres coma ocho. En el libro, nadie bajaba de cuatro y medio. Ojo."*
19. **La vista "Comparar":** **decidido por la persona:** pasa al capítulo 7 (estafas con comprobantes y SMS falsos). Aquí basta con *"aunque estuviera perfecto, la foto no es el pago"*.
20. **Números de tarjeta:** **decidido por la persona:** en el chat, completos y ficticios, de 16 cifras, empezando por `0000`. (Concretado el 9 de diciembre de 2026: `0000 0000 0000` + cuatro cifras distintas por persona; ver abajo.)
21. **Canon:** aplicar las notas de la sección 13 (`characters.yaml`, `glossary.yaml`, `tone.md`, `docs/curriculum.md`). **Decidido:** hacerlo al aprobar la spec.

### Decididas al revisar el guion (9 de diciembre de 2026)

1. **Tarjetas:** `0000 0000 0000` + cuatro cifras distintas por persona, sin pasar Luhn, en todo el juego (también el Prólogo: Yunior `…3742`). Así se distinguen en Recientes y en el Historial.
2. **"Historial"** en lugar de "Movimientos", como en EnZona.
3. **"Hoy sí."**: pensamiento tras la primera transferencia que funciona.
4. **TuZona como EnZona:** al transferir tú, el destino es el número de tarjeta; en tu Historial, los ingresos solo muestran la transacción, **sin el nombre** de quien paga; el nombre sale en la captura de su comprobante (el falso de Sijú lo lleva).
5. **Móvil a confirmar:** opcional; el jugador no lo da a nadie y Tocororo tampoco. En TuZona, Mayra dice que se deje vacío.
6. **Bancos:** tres nombres cómicos del mismo dueño (`tone.md`): Banco Único (jugador y destino del comprobante falso), Banco Unido (Tocororo) y Banco Unánime (la abuela). Del de Zunzún no se ve nada (su ingreso no lleva origen).
7. **Imitar Mostro con código propio**, confirmado; sin preguntas abiertas sobre el permiso.

### Decididas al aprobar el guion (9 de diciembre de 2026)

1. **Pagador del comprobante falso:** *Raidel Pérez Castillo* (inventado). Se queda.
2. **"Hoy sí."** se queda como pensamiento.
3. **Bancos:** Banco Único, Banco Unido y Banco Unánime son **provisionales** hasta que la persona elija otros (también en `tone.md` y en un comentario del guion).
4. **Mensaje de Tía Marta en el Grupo del barrio** (E7, paso 0, línea `s7-noche/t1`, antes `s7-faro/t1`): presume de que el jugador vendió sats, para que en el capítulo 7 cuadre que el número sale del grupo. Banner sin `await` ni comentario.

5. **Dos tías con nombre** (9 de diciembre de 2026, después de aprobar el guion): **Tía Carmen** vive fuera (capítulo 4; su chat, *Tía Carmen*, antes *Familia*) y **Tía Marta** vive en el barrio (E7, *Grupo del barrio*). Sección 3.
6. **Alias de Mostrón** (9 de diciembre de 2026, después de aprobar el guion): guiños al equipo de Mostro y aviso del motor de que el alias sale al azar (petición de la persona). **Decidido** por la persona: español, minúsculas y guion; guiños con el handle de GitHub tal cual; *grunch-tocororo* (E3), *sijú-amable*, reservado para el estafador (E4–E5) y *catrya-zunzún* (E6). Sección 7.11.

### Decidido después de aprobar el guion: Faro no aparece (9 de diciembre de 2026)

**Decisión de la persona:** en el capítulo 6 Faro ya no aparece. El protagonista toma protagonismo y aprende con la gente del barrio. Es el principio de la retirada de Faro, que se despide en el capítulo 9 (*"Ya no me necesitas."*). El gancho del capítulo 5 (*"Entre personas. Sin dejarle tus sats guardados a nadie."* · *"Mañana, la plaza."*) basta como entrada.

Cómo se aplica (guion cambiado el mismo día, **pendiente de revisión y de nueva aprobación**):

1. **E1** sin Susurro: el jugador contesta a Rolando (*"Voy. A las diez, allí."*) y piensa *"Faro dijo: «Mañana, la plaza». Será esto."*. Se quitan P1 de Faro y sus tres mensajes.
2. **E2:** la lección de Faro (*"si pagas tú, te arriesgas tú; si manda él, se arriesga él; para eso hay quien se pone en medio y lo guarda todo"*) pasa a Mayra en la viñeta, y el *"Ya viste cómo le fue a Rolando"* lo dice el propio Rolando (*"Como Happy Pay. Y ahí se quedó lo mío."*). P1 lo comprueba el paso 2 del minijuego.
3. **E7** (escena `s7-faro` → **`s7-noche`**): Rolando pregunta y el jugador explica (recomendación del director, aceptada al escribir el cambio). P3 y P4 se adaptan a la boca de Rolando, con una sola respuesta correcta y las ramas de error corregidas por el propio jugador tras una repregunta de Rolando. La regla del capítulo la dice el jugador.
4. **Gancho del capítulo 7:** de Faro (Susurro) pasa a **Mayra** (privado de TeVeoTodus), que lo sabe por Rolando. La spec del capítulo 7 se ajusta en su resumen.
5. **Manual del alumno:** las citas de Faro pasan a Rolando o Mayra.

**Para decidir con la persona:**
- **El pensamiento de E1** que nombra a Faro: se queda (une con el gancho del capítulo 5 y hace notar su ausencia) o se quita (Faro no se nombra en todo el capítulo).
- **E7 por TeVeoTodus:** Rolando no tiene Susurro hasta el capítulo 7, así que la charla va por TeVeoTodus, la mensajería que "puede verlo todo". Encaja con el capítulo 7 (lo que se cuenta ahí se puede usar para pescarte) y nadie lo subraya aquí. La alternativa, en persona en el portal de Rolando, necesitaría decisiones dentro de una viñeta, que el motor todavía no hace.

### Tras jugar el capítulo (9 de diciembre de 2026)

La persona (del equipo de Mostro) jugó el capítulo y pidió estos cambios. Aplicados en el guion, esta spec, el esquema y el manual el mismo día; **pendientes de revisión y de nueva aprobación**.

1. **Mayra es la maestra del capítulo** (guía local): da las lecciones, **las pistas** (todas con su seña, `hint_sign: mayra`, esquema §6.1; también en los minijuegos y en casa) y los `aside`. Nuevos `aside`: orden y libro al abrir el libro (E3, `b0`), por dónde se paga y el concepto en TuZona (`y1`, `y2`) y calificar (`l5c`).
2. **En la lata, Mayra es la mediadora y el árbitro:** la llave está **en su mano** y solo ella la usa; la lata no se abre sola. Se reescribieron sus líneas (pasos 2, 3, 5, 6 y 7), P2 (*"¿Qué hago yo con tus frijoles?"*, ✔ *"Me los devuelve: nunca salieron de mi lado."*) y sus respuestas de error (antes *"La lata está de tu lado. Si no hay trato, se abre hacia ti."*). El cierre con Rolando se queda, ajustado a que el nodo es de Mayra (punto 9).
3. **«Fiat enviado»** es el botón de quien compra (antes "Ya envié el pago"), también lo que marca el comprador en la venta (*"{alias} marcó: Fiat enviado."*). Término de la persona, del equipo de Mostro.
4. **Pestañas del libro: Comprar BTC / Vender BTC**, como en Mostro (excepción al vocabulario del canon dentro de Mostrón, como *Fiat enviado*).
5. **Bienvenida de Mostrón con una sola tarjeta**; orden y libro los cuenta Mayra (sección 7.2).
6. **Una orden tomada desaparece del libro.** El **+** publica órdenes de compra **o de venta** desde las dos pestañas (sección 7.9).
7. **Chat con grunch-tocororo** (sección 7.3): sin *"me marcas"*; la tarjeta, *"Móvil a confirmar: no hace falta."*, *"Cuando haga la transferencia, dele en Mostrón a «Fiat enviado». En cuanto lo vea en mi banco, libero."*; el jugador avisa tras pagar y, al completarse, *"Listo, gracias."* · *"Gracias a usted. 5 estrellas."*
8. **TuZona como EnZona:** a un desconocido, solo **A una tarjeta** (**A un amigo**, solo contactos guardados); **el formulario lo rellena el jugador** (aclaración de la persona: pega la tarjeta, escribe el importe, móvil vacío, descripción opcional, elige su tarjeta de origen); tarjeta o importe distintos no se envían (avisos propuestos en la sección 7.3); y tras *"Transferencia realizada"*, **Detalles de la transferencia** con QR de decorado. Datos siempre inventados.
9. **Calificar:** la app lo pide al completarse (sección 7.3, paso 9), con pista y botón "?".
10. **Mayra es también el árbitro de la disputa real** (decidido por la persona después, el mismo día; cierra la pregunta abierta): **el nodo La Plaza es suyo**. En "Las pruebas" la disputa la toma Mayra (sección 6). En la lata dice *"Yo llevo uno: La Plaza."*; en E7, el jugador le cuenta a Rolando que la resolvió Mayra y Rolando cierra P4 con *"O sea, que la llave la tiene Mayra. Por eso hay que conocer a quien lleva el nodo."* (antes *"…Por eso ella usa un nodo que conoce."*). **Consecuencia:** el gancho de Mayra en E7 ya no habla de la disputa fuera de la app (ahora *"En la plaza, el tramposo de hoy vuelve mañana con otro nombre. Y no es el único."*; antes *"Rolando me contó lo de tu disputa…"*), para no chocar con la lección del capítulo 7 (*quien te escribe por fuera sobre tu disputa puede ser un impostor*).

**Para decidir con la persona:**
- **"¿Qué son esos?"** (en una captura del formulario de TuZona): no está claro a qué se refería. Candidatos: las filas de **Recientes** debajo de las cuatro opciones (`Banco Único(4821)`, `Banco Unido(2093)`…), que sin contexto parecen datos sueltos; los campos de decorado del formulario (la tarjeta de origen, "Móvil a confirmar"); o las opciones **A una cuenta** y **A una de mis tarjetas**, que no hacen nada. **Recomendación:** pedirle que señale cuáles en la captura. Mientras, con el formulario vacío que ahora rellena el jugador, cada campo lleva su etiqueta de EnZona y la tarjeta de origen se elige; si eran las filas de Recientes, que salgan solo con movimientos del guion (en E3, antes de pagar, ninguna fila de Mostrón).
- **La fila "titular y su banco" de los Detalles:** se ha interpretado como la **cuenta de origen** (el titular que envía, el jugador, con su nombre `{nombre}` y Banco Único), como en EnZona y como se decidió antes (en tu TuZona nunca sale el nombre de la otra parte). Si la persona quería el titular **de destino** con un nombre inventado, habría que cambiar esa decisión.
- **Importe en el formulario:** vacío y lo escribe el jugador (recomendado, como en EnZona). Alternativa: que salga relleno y se pueda cambiar.
- **El Prólogo** usa el mismo formulario, pero con Yunior, que es un amigo guardado (`friends`), y con `to` y `amount`: se ha dejado como estaba (relleno), porque es el tutorial y la transferencia falla igual. Si la persona quiere el formulario que se rellena también allí, sus pistas `form` pasarían a *"Escribe 3450 y toca ACEPTAR."* (4900 y 6500 en los otros meses) y la de `transfer` dejaría de ofrecer "A un amigo" solo si Yunior no fuera contacto guardado.
- **Textos de aviso propuestos** (motor): importe, *"Ese importe no coincide. Mira la cifra exacta en Mostrón."*; tarjeta (`card_error`), *"Ese número no coincide. Cópialo otra vez del chat de Mostrón."*; lista de amigos vacía, *"Todavía no tienes amigos guardados."*; **+** fuera de guion, *"Ahora no puedes publicar otra orden."*

### Imágenes necesarias (resumen)

- **IMG-001** · E2 · el portal de Mayra, Mayra de perfil y Rolando de espaldas.
- **IMG-002** · E7 · Rolando de noche con su teléfono y el brillo naranja.
- **IMG-003** · E7 · portada del capítulo 7: el anzuelo que baja hacia un teléfono.
- **IMG-004** *(kit)* · lámina: lata cerrada y abierta, candado cerrado y abierto, llave (sin la libreta).
- **IMG-005** *(kit común)* · manos de Mayra: girando una llave, entregando, recibiendo.
- **ICON-mostron** · icono de Mostrón: un troll verde fuertote, de tres cuartos y brazos cruzados, lima sobre `#12161F`, dibujo propio sin parecido con la mascota de Mostro.
