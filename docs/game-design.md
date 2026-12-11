# Notas del juego: "Despierta"

> Notas de trabajo. Aquí se van guardando las decisiones y las ideas sobre la historia del curso convertido en juego. No es material final.

## Decisiones tomadas

- **El curso es un juego con historia.** Una persona "despierta" poco a poco del dinero fiat que se derrite y va descubriendo Bitcoin.
- **Arranca al estilo "Wake up, Neo"**, pero con mundo y personajes propios. No se usan nombres ni imágenes de la película.
- **Protagonista:** el jugador elige su nombre y cómo quiere que el juego se refiera a él o a ella: *chico*, *chica* o *prefiero no decirlo*.
  - Regla de escritura: cada texto con género necesita tres variantes. Para *prefiero no decirlo* se usan frases neutras ("te damos la bienvenida" en vez de "bienvenido").
- **El juego funciona sin conexión.** La historia, los minijuegos y las prácticas se completan sin internet, con **apps simuladas** dentro del teléfono del juego que siguen los flujos de las reales (wallet, hardware wallet, Cashu, Mostro).
- **"Modo Simulador real", opcional.** Cuando hay conexión (datos o Wi-Fi de taller), las apps del juego se conectan a un regtest real. En los talleres también se practica con apps reales que funcionan en regtest: LNbits, LaChispa, Cashu y Mostro.
- **No hay sats reales.** No hay presupuesto para financiarlos, así que todo el juego, graduación incluida, ocurre en el Simulador (regtest).
- **Inmersión** (9 de diciembre de 2026): la historia nunca menciona el juego, el Simulador ni la práctica. Que los sats no tienen valor real lo avisan "Acerca de", en los ajustes de la wallet, y el manual, no los personajes (desde el 9 de diciembre de 2026 no hay banda fija en las pantallas). Las cifras del indicador son aproximadas y así lo dice su línea de fuente.
- **Manual del alumno:** uno por capítulo, en `content/chapters/<NN-nombre>/student-manual.md` (Markdown, que se puede convertir a PDF para leer sin conexión). Se lee después de jugar o lo usa el instructor en un taller, y está fuera de la historia: ahí sí se habla del juego, del Simulador y de las fuentes reales. Secciones: qué aprendiste, cada idea con un ejemplo cubano, lo que el juego simplificó, compruébalo tú, seguridad, glosario y preguntas para repasar con respuestas orientativas. Habla de tú, sin marcar género. Los datos que necesitan fuente llevan un comentario `<!-- # REVISAR: … -->`, que no se ve al convertirlo.
- **Plataforma:** frontend en **Flutter**, con un **APK** como formato principal (se reparte por Zapya, Telegram o USB) y una versión web secundaria. Backend en **Rust**.
- **El capítulo de P2P con Mostro es prioritario.** Pesa más que el de estafas.
- **Dentro del juego no se usa IA en vivo**: los retos se verifican con código y los NPCs siguen diálogos con guion.

Los detalles técnicos están en [architecture.md](architecture.md).

## Tono y cuidados

- **El enemigo es el dinero que se derrite y quien lo controla**: la inflación, la impresión sin límite, los intermediarios, las cuentas congeladas, las apps que no funcionan, las estafas. La política puede aparecer cuando la historia lo pida (decidido el 7 de diciembre de 2026).
- **El humor y la crítica van a cosas cotidianas** reconocibles: la cola del cajero, la app caída, el apagón.
- **TuZona** es la app de banco ficticia, una parodia de EnZona. Debe ser claramente ficticia: logo y colores propios.
- **elTope** es la web ficticia de la tasa informal, una parodia de elTOQUE. En el manual del alumno se cita elTOQUE como fuente real de las cifras.

## Estructura de capítulos (versión 2)

| Cap. | Título | Tema | Notas |
|---|---|---|---|
| 0 | **Despierta** | Prólogo | Cajero sin dinero, TuZona caída, el dinero se derrite (ver abajo) |
| 1 | **Lo que no alcanza** | Dinero e inflación | Trueque y "la imprenta" |
| 2 | **El libro de todos** | Cadena de bloques, minería, 21M | "El libro de todos", minar con dados |
| 3 | **El poder de las palabras** | Claves, semillas, autocustodia | Recuperar la wallet tras "perder el móvil" |
| 4 | **Rayo** | Lightning | Serie de minijuegos "La ruta" (ver abajo) |
| 5 | **Apagón** | Cashu y ElCaju sin internet | Giro: Rolando no puede sacar de Happy Pay (exchange de custodia inventado) |
| 6 | **Timbiriche** | P2P sin KYC con Mostro; dirección Lightning | **Prioritario.** Elegir nodo (Timbiriche), comprar, vender y una disputa como jefe final; al cerrar, crear tu dirección Lightning para que Tía Carmen te reponga |
| 7 | **Anzuelo** | Estafas y phishing | Capítulo propio con Los Agentes, que recoge lo que ya se repartió (Naranjita Max en el 1, la palabra 3 en el 3, Sijú en el 6) |
| 8 | **Fortaleza** | On-chain, comisiones, hardware wallet | La cajita de Pedrito, una hardware wallet hecha a mano; "La chapa", "La firma", "La subasta de la mempool" y "Dos botones" |
| 9 | **Faro** | Graduación: llevarte lo tuyo, la despedida de Faro y despertar a otro | Antes "Fuera del Simulador" (título cambiado el 9 de diciembre de 2026). Borrador en [specs/09-the-lighthouse.md](../specs/09-the-lighthouse.md). Propuesta, sin aprobar: "La maleta", la estafa del cebo, la contraseña de señuelo, la cajita vacía en el viaje con las palabras en la cabeza (la chapa se queda) y recuperada al llegar, de memoria ("La chapa entera" y "Las palabras viajan"); sustituiría la "Mecánica de las 12 palabras" (pendiente de decisión) |

## Prólogo "Despierta": primer borrador

**Creación del personaje.** Nombre y forma de referirse (*chico*, *chica* o *prefiero no decirlo*).

**Escena 1. 6:40 a. m.** No hay corriente y el móvil está al 23 %. Llega un mensaje de un número desconocido por TeVeoTodus, la mensajería que el protagonista usa a diario: *"Despierta, {nombre}."* Luego otro: *"Tu dinero se está derritiendo. ¿No lo notas?"* El jugador puede contestar o ignorarlo. A los pocos mensajes, Faro pide pasar a Susurro (*"Aquí no."*; el texto exacto está en la spec). El detalle está en [specs/00-prologue.md](../specs/00-prologue.md).

**Escena 2. El cajero.** Hay una cola larga. Cuando por fin le toca, la pantalla dice: *"Sin efectivo."* Se cuenta solo con viñetas y mensajes, sin minijuego.

**Escena 3. TuZona.** Intenta pagar desde la app y aparece una ruedita de carga infinita, luego *"Servicio no disponible. Intente más tarde."* La pantalla hace un *glitch*: por un instante se ve algo naranja.

**Escena 4. El mercado.** Los precios cambian mientras los mira. Las etiquetas y los billetes se derriten en pantalla.
- **Indicador fijo en pantalla:** "Tu salario" en CUP, con su equivalente en productos (cartones de huevo, libras de arroz). Usa datos reales (tasa informal de elTOQUE y salario medio de la ONEI) y se ve en todo el juego, por ahora (decidido el 7 y el 8 de diciembre de 2026).

**Escena 5. La elección.** Al salir del mercado, el barrio está en apagón y al fondo de la calle una sola ventana tiene luz naranja. Faro: *"¿Ves esa luz? Ve hacia ella."* (Decidido el 8 de diciembre de 2026: la luz naranja sustituye al "rayo naranja", que en Cuba se leía como electricidad o peligro; el rayo queda para el capítulo 4.)
- **Ignorar:** pasan unos tres meses (marzo → junio → septiembre de 2026) y el indicador hace correr los meses con la tasa real. El salario sube un poco, el dólar mucho más. Al tercer salto llega diciembre de 2026: el salario medio valía unos 7,5 dólares, se pierde el capítulo y se vuelve a empezar.
- **Seguir la luz:** Faro se despide hasta mañana, se ve el faro y empieza el capítulo 1, donde te guía Faro, sin guía local.

**Sin prueba inicial** (decidido el 10 de diciembre de 2026, tras jugar): el diagnóstico que salía después de seguir la luz se quitó porque cortaba la historia.

## Faro y las guías locales

Decidido el 7 de diciembre de 2026.

- **Faro** es el número desconocido que te despierta y el hilo de toda la historia. Nunca enseña la cara ni dice su nombre real; su foto de perfil es un faro naranja. Escribe mensajes cortos, con algo de misterio y humor seco, y hace preguntas en lugar de dar respuestas ("¿Y quién decide cuántos billetes hay?"). Nunca habla de sí en masculino ni en femenino.
- **Cada capítulo puede tener su guía local:** alguien del barrio que domina ese tema y a quien Faro te presenta (hasta el capítulo 5; después, el jugador ya conoce al barrio). Aprendes de una red de personas, no de una autoridad única, como en Bitcoin.
- **Faro es de fiar.** No se le pone bajo sospecha en el giro final. Su lección es "no me creas, compruébalo".
- **Faro se va retirando** (decidido el 9 de diciembre de 2026). Desde el capítulo 6 aparece cada vez menos y el protagonista aprende con la gente del barrio y empieza a explicar por su cuenta (en el cierre del 6, Rolando pregunta y el jugador explica). En el capítulo 9 Faro se despide, como Satoshi ("Voy a estar en otras cosas"), y su chat queda en silencio. El final: "Ahora te toca a ti despertar a alguien."

### Apps de mensajería

Decidido el 7 de diciembre de 2026.

- **Susurro** (inspirada en Signal): no pide número, cifra los mensajes de punta a punta. Es la app de Faro.
- **TeVeoTodus** (parodia de toDus, la mensajería estatal): puede verlo todo, lo que dices y con quién. Es la app que el protagonista usa a diario y por la que Faro escribe primero en el Prólogo (decidido el 8 de diciembre de 2026). Por ahí llegan también las cadenas, los grupos de compraventa y las estafas; en el capítulo 6, el estafador pide seguir por TeVeoTodus para sacarte de Mostrón (QueHay se quitó el 10 de diciembre de 2026).
- Ninguna copia nombre, logo ni diseño de la app real.
- Distintas guías te escriben en distintos momentos, cada una por la app que prefiere. Enseña privacidad igual que Bitcoin enseña custodia: ¿quién tiene tus datos?

## Capítulo 1 y la wallet Naranjita

Decidido el 8 de diciembre de 2026.

- **Te guía Faro** (sin guía local en este capítulo). Responde a la pregunta que dejó el Prólogo: ¿quién decide cuánto vale tu dinero?
- **Empieza a la mañana siguiente** del día en que seguiste la luz, en ese mismo mes (marzo, junio o septiembre de 2026), con su precio del dólar.
- **Minijuegos:** el trueque y la imprenta. **Duración:** unos 15–16 minutos, como referencia (la duración no es un límite en ningún capítulo y no se recorta nada por tiempo; decisión de la persona, 9 de diciembre de 2026). La versión mínima de un minijuego o capítulo es solo un respaldo para el motor; no se usa para acortar el capítulo. Aparece por primera vez la palabra "Bitcoin".
- **Naranjita** es la wallet propia del juego (logo: una naranja; es el único icono naranja del teléfono). Se instala desde Apklisto y **gana funciones con cada actualización**, capítulo a capítulo: recibir los primeros sats (cap. 1), las 12 palabras (cap. 3), Lightning (cap. 4)… Las apps reales (LaChispa, ElCaju, Mostro) se nombran y se comparan, y se usan en el Modo Simulador real.
- **La semilla se genera en cada teléfono** al instalar Naranjita, como en una wallet real; la dirección sale de ella (regtest, `bcrt1q…`). En el capítulo 1 no se muestra ni se nombra. La primera versión es solo local: la app simula el envío y la confirmación; el Modo Simulador real usará las mismas direcciones.
- **Gancho del capítulo 3:** el jugador recibe sats antes de tener copia de seguridad (decidido). En el capítulo 3 **pierde su dinero** (pierde el móvil, se lo roban o se le rompe) y entonces aprende a hacer la copia de seguridad con las 12 palabras y a recuperar la wallet.

## Lightning: serie de minijuegos "La ruta"

La dificultad sube nivel a nivel. Cada nivel introduce **un solo concepto nuevo**.

1. **Canal directo:** dos nodos, un canal. Pagar.
2. **Un salto:** pagar a través de un intermediario. La liquidez está repartida a cada lado del canal.
3. **Elegir ruta:** varias rutas posibles. Hay que encontrar la que aguante el pago en todos los tramos.
4. **Comisiones:** cada nodo cobra. Hay que encontrar la ruta más barata que funcione.
5. **Los canales se gastan:** después de cada pago, la liquidez se mueve y la ruta que funcionó antes puede fallar ahora.
6. **Pagos divididos (MPP):** un pago grande no cabe por ninguna ruta. Hay que repartirlo.
7. **Liquidez entrante:** ahora te toca **recibir**. Es la remesa de tu tía y no tienes liquidez entrante.
8. **Nodo caído:** un nodo se desconecta a mitad de la ruta. Hay que reintentar por otro camino.
9. **Rebalanceo:** un pago circular para volver a equilibrar tus canales.
10. **Modo constructor:** tú eres el nodo enrutador. Decides dónde abrir canales y cobras comisiones. Es el modo estrategia y se puede rejugar.

**Minijuegos aparte:**
- **Canales con frijoles:** la liquidez se mueve pero el total no cambia.
- **La caja con secreto:** un relevo para explicar los HTLC sin decir "HTLC".

**Después de cada bloque de niveles**, un reto con la wallet Lightning del juego. En el Modo Simulador real, el reto se hace sobre canales reales de regtest o con una app real como LaChispa.

## Mecánica de las 12 palabras

> **Sustituida en la propuesta de la spec 09** ([specs/09-the-lighthouse.md](../specs/09-the-lighthouse.md), sin aprobar): los capítulos escritos no dan palabras (el 3 lo decidió así, su decisión 12) y el capítulo 9 enseña lo mismo con la estafa del cebo: una semilla que te dan nunca es tuya. Mover los fondos de una semilla comprometida queda en el manual y en el capítulo 3. Hasta que se apruebe la spec, la idea anterior se deja aquí:

- En cada capítulo el jugador gana una palabra.
- Con las 12 abre una wallet del Simulador que tiene un "premio".
- **Giro final:** esa semilla la vio otra persona (el juego), así que está comprometida. El último reto es mover los fondos a una wallet nueva propia.
- Todo ocurre en regtest. Sin sats reales, el premio es simbólico: certificado, insignia y el propio aprendizaje.

## Estilo (decidido en parte)

- **Toda la historia se vive desde el teléfono.** La interfaz es **limpia y realista**, como un móvil de verdad.
  - Apps ficticias propias: mensajería (TeVeoTodus y Susurro), Mensajes (SMS), Balsa (navegador con catálogo `.kvola`), TuZona, Apklisto, elTope, mapa, notas, cámara y archivos. Inspiradas en las reales, pero sin copiar marcas ni diseños de WhatsApp, Telegram o EnZona. Balsa y Mensajes vienen preinstaladas desde el Prólogo.
  - **Apps de Bitcoin simuladas** dentro del teléfono (wallet, hardware wallet, Cashu, Mostro), fieles a los flujos de las reales. Pueden usar el nombre, el logo, el diseño o el código de la app real **si su licencia lo permite**; si no, llevan diseño propio.
  - **En el Modo Simulador real**, las apps reales se abren desde el juego con enlaces `lightning:`, `bitcoin:` o con códigos QR.
- **Ilustración plana o cómic para las escenas del mundo real** (el cajero, la cola, el mercado que se derrite, el apagón). Funcionan como escenas de corte entre momentos de teléfono.
  - **En primera persona:** se ven las manos, la pantalla del cajero, la cola delante. **Nunca se dibuja la cara ni el cuerpo del protagonista**; las viñetas base son neutras y, cuando las manos del protagonista aparecen en primer plano, admiten variantes opcionales (`-m` / `-f`).
  - **El fiat se ve desaturado y lo que es Bitcoin, naranja.** Los glitches del fallo son destellos breves.
- **El minimapa es una app de mapa dentro del teléfono**, en estilo plano coherente con el cómic. Muestra un barrio ficticio inspirado en Cuba que se va volviendo naranja con cada capítulo. En el capítulo 4, **Rayo**, las calles se convierten en canales de Lightning y "La ruta" se juega sobre el mapa.
- **Coherencia visual:** una guía de estilo con paleta, trazo y fichas de personajes, para que la IA o un ilustrador produzcan viñetas consistentes.
- **Peso:** imágenes WebP ligeras, porque van dentro del APK. No hay un tope fijo de tamaño, pero cada megabyte cuenta para repartirlo por datos o de teléfono en teléfono: se vigila con `tools/check-apk-size` (la app vacía ocupa unos 15 MB).

## Arquitectura (resumen)

El detalle, las alternativas descartadas y los costes están en [architecture.md](architecture.md).

- **El Simulador:** regtest con bitcoind, nodos LN, LNbits, una mint Cashu, mostrod y un relay Nostr, todo en Docker. Es **un solo entorno compartido** con cuentas por alumno, en un VPS de 4–8 GB (~€5–12 al mes), y en los talleres corre en una Raspberry Pi o una laptop sin internet.
- **El Director del juego:** backend en Rust que comprueba los retos con código determinista consultando regtest (¿abrió el canal?, ¿pagó la factura?). Sin conexión, el propio juego verifica los retos simulados.
- **Los NPC:** Faro y las guías locales, los Agentes estafadores (personajes inventados: sin etiqueta en pantalla, con datos que no existen fuera del juego; ver `content/canon/tone.md`) y las contrapartes de Mostro siguen **diálogos con guion**. Un chat con IA en vivo podría ser un modo opcional en línea.
- **Revisión humana:** todo el contenido se revisa antes de publicarse: exactitud técnica, tono y seguridad del alumno.

## Preguntas abiertas

- **Guías locales:** quién guía cada capítulo. Se decide en la spec de cada uno.
- ~~**Los Agentes:** ¿capítulo propio o repartido por la historia?~~ Decidido (9 de diciembre de 2026): **capítulo propio**, el 7, "Anzuelo".
- **Apps reales para el Modo Simulador real:** comprobar LaChispa con el LNbits del curso, ElCaju o una wallet Cashu con la mint del curso, y Mostro móvil con un mostrod y un relay propios. No bloquea el MVP.
