# Spec del capítulo 4: "El rayo"

> **Aprobada el 9 de diciembre de 2026** (borrador y revisión del 9 de diciembre de 2026). **Rehecha el mismo día por decisión de la persona** (§16.6 a §16.12): el jugador abre su propio canal, la factura de la tía primero no cabe, y la metáfora son **cubos de agua**. Desaparecen la apertura automática y la comisión de apertura de 1 500. La sección 16 queda como historial de decisiones. **Minijuegos rehechos tras jugarlos** (9 de diciembre de 2026, §16.18 a §16.25): caja fuerte de dos llaves antes de los cubos, cubos de tamaños, agua azul, "La ruta" con nodos y gotas, y "La cadena" como hoja. **La explicación pasa a viñetas** (9 de diciembre de 2026, §16.26): la caja y los cubos de tamaños se cuentan en tres viñetas antes de "Dos cubos", que queda para practicar. **Segunda vuelta de "La ruta" tras jugarla** (9 de diciembre de 2026, §16.27 a §16.30): dos carriles por canal, el jugador por su nombre y un nivel nuevo, el pago dividido; la persona acepta pasar de 17 minutos por ese nivel.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion es `content/chapters/04-the-lightning/script.yaml`. Los textos citados son los del guion. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 3; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.

## 1. Resumen

Es la noche y el día siguientes al capítulo 3. El capítulo 3 cerró con la familia, que quiere mandar algo (*"por las vías de siempre tarda semanas y se queda un pedazo por el camino"*), el jugador contándoselo a Faro (*"Mi familia quiere mandarme algo, pero por donde siempre tarda y cobran. ¿Y con Bitcoin? ¿Hay que esperar un bloque cada vez?"*), y Faro: *"Para eso hay otro camino. Más rápido. Mañana."* Ese "mañana" llega con un problema que no espera.

1. **La tormenta.** Esa noche, en pleno apagón, **un rayo cae sobre el transformador del poste de la cuadra** (la portada del capítulo, ahora como escena). La descarga quema también **la turbina** (la bomba de agua) del jugador. Por la mañana, en el grupo del barrio: sin corriente y, sin turbina, **sin agua**.
2. **La cuenta.** El transformador lo pondrá la eléctrica cuando pueda. Lo urgente es **rebobinar el motor de la turbina**. Tomás, el rebobinador, tiene cola: **rebobina hoy a quien pague antes**, y **en sats**: 8 000. El jugador tiene 10 000 en la cadena (los que Faro le mandó en el capítulo 3). Faro: por la cadena, **la comisión no depende del importe y hay que esperar un bloque**. La tía, que vive fuera de Cuba, quiere ayudar, pero por donde siempre tarda y cobran.
3. **En el taller de Tomás.** Rolando pagó por la cadena **con la comisión más baja**: *"Pendiente"*; Tomás espera. El jugador le cuenta a Faro lo de Rolando y le pregunta si conoce algo más rápido: Faro nombra **Lightning**, breve. Mercy paga con **LaChispa**: al momento; cuenta que ahí los sats se los guarda quien da el servicio y que por eso solo lleva lo del día a día. Tomás lo confirma y lo explica en viñetas con **una caja fuerte de dos llaves** y **los cubos vacíos del patio del jugador**, que recuerda mientras Tomás habla; luego lo practica con **dos cubos unidos por un tubo** (minijuego 1) y con el barrio dibujado desde arriba, **casas unidas por tubos, con las gotas de cada uno en su punta** (minijuego 2, "La ruta", que acaba con un pago que hay que partir en dos). Le dice que **abra un canal con el nodo de Naranjita**: Tomás tiene uno con ese nodo.
4. **El canal y la tía.** Actualiza Naranjita a la 1.3 y **abre él mismo un canal** con sus 10 000: una transacción en la cadena, **comisión normal (200)**, canal de **9 800**, todo de su lado. Mientras espera el bloque, **le propone a su tía mandarlo por Lightning**. Un rato después el canal entra en el bloque siguiente; **el pago de Rolando, con la comisión más baja, sigue pendiente**. La tía ya tiene una wallet y unos sats e **insiste en pagar ella la turbina**, como prometió. El jugador le pasa una factura de 8 000 (*"De tu tía"*)… y **no llega**: no cabe, porque su canal está lleno de su lado.
5. **Pagar para hacer hueco.** Escanea la factura de Tomás y paga **8 000, al momento**, sin comisión: hoy el nodo de Naranjita no cobra por pasar pagos (Naranjita lo dice: normalmente se paga una comisión pequeña). Su cubo: 1 800 para mandar, **hueco de 8 000**. La tía **vuelve a intentar la misma factura** (sigue valiendo) y **ahora sí llega**: 8 000 "para lo que haga falta". Cubo lleno otra vez: 9 800.
6. **Faro lo ordena:** qué es un canal (se paga la cadena una vez), por qué no cabía (**el cubo**: *"Lo lleno es lo que puedes mandar. Lo vacío, lo que puedes recibir. Y el cubo no crece."*), que el pago a Tomás **no está en ningún bloque** y la apertura sí, y **custodia frente a autocustodia** (a Mercy otro le guarda los sats: por eso lleva ahí solo lo del día a día).
7. **Cierre.** Al anochecer, la brigada pone el transformador, la turbina rebobinada arranca y **el agua sube al tanque**. A Rolando, su pago le entró en un bloque a media tarde. Gancho del capítulo 5: *"¿Y si un día no hay ni datos?"*

**Duración:** la estimación, contada paso a paso, da **unos 18:00–18:35** (§4; +0:15 por las líneas de Mercy, §16.39). **La duración es solo una referencia** (decidido por la persona el 9 de diciembre de 2026, para todos los capítulos): no hay máximo y no se recorta nada por tiempo. (Sustituye al máximo de 17 de §16.24.)

**El mes se hereda** (`salto`). Solo cambia el indicador.

**Regla de ritmo:** la del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro. Lo único que "llega solo" es de interfaz: el pago Lightning (≤ 1 s de animación). El bloque que confirma el canal llega con una viñeta ("Un rato después"), no con un temporizador.

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. "La ruta" es un dibujo de Tomás, no un tutorial. Naranjita › Ajustes › Acerca de y el manual cuentan que los sats no tienen valor real.

**Faro solo sabe lo que el jugador le cuenta.** Sí sabe lo que hizo Faro (los 1 000 + 9 000 sats del capítulo 3 y la promesa de "otro camino").

**El jugador abre su canal** (decidido el 9 de diciembre de 2026, sustituye a la apertura automática). Es una sola transacción en la cadena, con su comisión y su bloque. El cubo se ve en Naranjita, igual que en los minijuegos.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *pagar y recibir por Lightning, y entender por qué un pago encuentra o no encuentra ruta.*

Al terminar el capítulo, el jugador:

1. **Explica por qué la cadena no sirve para todo:** la comisión on-chain no depende del importe, sino del espacio que ocupa el pago en el bloque; y hay que esperar al menos un bloque, más si se paga poca comisión. *Se comprueba:* P1 y el contraste con Rolando.
2. **Explica qué es un canal:** sats que se bloquean una vez en la cadena para que dos se paguen muchas veces, al momento; el total del canal no cambia; abrir y cerrar sí van a la cadena (con comisión y un bloque). *Se comprueba:* minijuego 1, abrir su canal y P2.
3. **Explica qué es una ruta:** un pago puede pasar por varios canales; cada tramo necesita bastante del lado que manda; quien está en medio no puede quedarse el pago; y si no cabe entero por ningún camino, la wallet lo parte en varios, que llegan todos o ninguno (pago dividido). *Se comprueba:* minijuego 2 (el pago dividido, en el nivel D).
4. **Sabe por qué un pago puede no caber:** lo que tienes de tu lado es lo que puedes mandar; lo del otro lado, lo que puedes recibir (liquidez entrante). Con el canal lleno de tu lado no puedes recibir: primero hay que mandar (u otro canal con hueco). *Se comprueba:* minijuego 2 (nivel "recibir"), la factura que no cabe y P3.
5. **Crea una factura y paga una factura:** escribe el importe y una nota, la comparte, comprueba **el final** al pegarla, y al pagar mira el importe y la comisión antes de tocar Pagar. Una factura se paga una vez y caduca. *Se comprueba:* E4.
6. **Sabe que un pago Lightning no está en ningún bloque**, y que solo abrir y cerrar canales quedan en la cadena. *Se comprueba:* lo ve en Naranjita y lo dice (E5).
7. **Distingue custodia y autocustodia en Lightning:** en una wallet de custodia, otro te guarda los sats (más fácil, pero dependes de quien los guarda); en Naranjita, son tuyos y salen de tus 12 palabras. *Se comprueba:* P5.

**Fuera del alcance:** cerrar canales en Naranjita, rebalanceo, pagos divididos en Naranjita (solo en "La ruta"), comisiones de ruta en "La ruta" (se dice que existen), el nivel "elegir ruta" (recortado por tiempo) y el modo constructor; "La caja con secreto" (HTLC); enviar on-chain (capítulo 8); Cashu y pagos sin conexión (capítulo 5). Ningún precio de bitcoin ni promesa de ganancias.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 4 |
|---|---|
| `player` | Respuestas en los chats y pensamientos. Nunca se dibuja. |
| `guide` | **Faro**, en Susurro: E2, E3 (nombra Lightning) y E5. |
| `system` | Narración de viñetas; voces con su nombre delante, sin raya (*"Tomás: …"*). Con `from`, los vecinos y la familia en TeVeoTodus. |

**Tomás** (nuevo, guía local): rebobina motores en su taller del barrio. Cobra en sats desde que el efectivo no aparece y TuZona se cae; usa Lightning a diario y **tiene canal con el nodo de Naranjita**. Práctico, cobra antes porque "ya me dejaron colgado una vez". No se le ve la cara. **Seña:** rollo de alambre de cobre (avatar) y dedos manchados de barniz (mano). Habla en viñetas, en el grupo del barrio y en los minijuegos: no hace falta añadirlo al canon.

**Vecinos** (por su seña): **Rolando** también tiene la turbina quemada y paga por la cadena **con la comisión más baja** (su taza de peltre; manga de cuadros); **Mercy** trae a rebobinar el motor de su ventilador y paga con LaChispa (jaba de malla; uñas pintadas); **Mayra** avisa en el grupo y sale como casa en "La ruta" (niveles 2 y "partir el pago"); **Yosvany** (cubilete de cuero; anillo), el del doble gasto del capítulo 2, solo sale como casa en "La ruta", nivel "partir el pago": es quien cobra, en un dibujo de Tomás (*"Imagina que Yosvany cobrara en sats, que ya es mucho imaginar"*), porque en el capítulo 5 todavía se burla de Bitcoin. Mercy (custodia) y Rolando (cadena) no enrutan, así que no salen en "La ruta". **La tía** (Tía Carmen, chat *Tía Carmen*) vive fuera de Cuba, sin decir dónde. No sabe nada de Bitcoin; es el jugador quien se lo propone. No sale en imágenes.

### Apps

| App | Estado | Qué hace |
|---|---|---|
| Susurro | Instalada (heredada) | E2, E3 y E5. |
| TeVeoTodus | Instalada | Grupo del barrio (E1), *Tía Carmen* (E2 y E4; antes *Familia*). |
| Apklisto | Instalada | E4: actualizar Naranjita a 1.3. |
| **Naranjita** | **1.2**, 10 000 sats en la cadena, copia comprobada | E4: **1.3**: abrir canal, el cubo, factura, recibir, pagar escaneando. |
| Cámara de Naranjita | Nueva (dentro de Naranjita) | E4: escanear la factura de Tomás. |
| TuZona, Ajustes | Instaladas | Sin uso. |

**LaChispa** se nombra (es una app real) pero **no se muestra** ni se dice cómo funciona por dentro: solo que a Mercy otro le guarda los sats (custodia, en general). Lo dice la propia Mercy en E3, con sus palabras y sin la palabra "custodia" (§16.39). Su logo o diseño no salen mientras no se compruebe su licencia y su política de marca.

## 4. Flujo completo

```
E1 La tormenta (03-twelve-words/IMG-006) → grupo del barrio: Tomás, 8 000, se paga antes
E2 Susurro: por qué no por la cadena (P1) → la tía quiere ayudar → "ve al taller y mira cómo le pagan"
E3 Taller (IMG-002): Rolando, comisión baja, pendiente → Susurro: "¿algo más rápido?", Faro: Lightning → Mercy con LaChispa, al momento → viñetas de la caja fuerte (IMG-010) y del patio sin agua (IMG-011) → minijuego 1 "Dos cubos" → minijuego 2 "La ruta" (n1, n2, recibir, partir el pago) → "abre un canal con el nodo de Naranjita"
E4 Naranjita 1.3: actualizar → abrir canal (10 000, comisión normal 200 → 9 800) → propuesta a la tía → un rato después: el canal entra en un bloque, Rolando sigue pendiente → la tía quiere pagar la turbina: factura de 8 000, no cabe → pagar a Tomás 8 000 (hueco de 8 000) → la tía reintenta la misma factura: llega
E5 Susurro: Faro ordena: canal (P2), sin vuelta atrás, por qué no cabía (P3) y el cubo, ningún bloque (lo ve en Naranjita), custodia (P5), gancho
E6 Cierre (IMG-003) → "Fin del capítulo 4" → portada del capítulo 5 (IMG-004)
```

Duración, contada paso a paso (toques y escritura incluidos): E1 1:10 · E2 1:25 · E3 0:55 + Faro 0:25 · **viñetas de la caja 0:45** (`s3-caja` 0:20, `s3-hoja` 0:25) · **viñeta del agua 0:25** (`s3-agua`) · minijuego 1 **1:30** (guardar 0:15, elegir cubo 0:20, pagos, pregunta y rechazo 0:40, cerrar 0:15) · minijuego 2 **3:55–4:20** (n1, n2 y recibir 2:35–2:45; **partir el pago 1:20–1:35**) · **E4 4:25** (actualizar y abrir canal 1:00 · propuesta a la tía 0:35 · "un rato después" 0:25 · factura que no cabe 1:25 · pago a Tomás 0:40 · la tía reintenta 0:20) · E5 2:20 · E6 0:40. **Total ≈ 18:00–18:35** (antes de las líneas de Mercy, §16.39: 17:45–18:20) (antes del nivel nuevo, 16:25–16:45). Es una referencia: no hay máximo y no se recorta nada por tiempo (9 de diciembre de 2026). Al pasar la explicación a viñetas (§16.26), las frases se movieron, no se duplicaron; el bloque caja + agua + cubos pasa de 2:20 a 2:40 por la narración de las viñetas, el enganche con el barrio sin agua y los cambios de escena. **Recortado el 9 de diciembre de 2026** (decisión de la persona): la escena `s1-manana` (IMG-001, 0:10) y, en "La ruta" n1, los globos 3 y 4 juntos en uno (0:05). **Se queda** la pregunta "¿Y si un día tú no quieres abrir la caja?" y su respuesta (ahora en la viñeta `s3-hoja`). Como sigue pasando de 16, **el máximo del capítulo sube a 17** (§16.24). (Sustituido el 9 de diciembre de 2026: la duración es solo una referencia, sin máximo.)

**Recortado antes de la decisión sobre la duración** (9 de diciembre de 2026): el nivel 3 de "La ruta" (elegir ruta, **pasa al minijuego permanente de "La ruta"**, decidido el 9 de diciembre de 2026), la pregunta 4 (ahora la ve en Naranjita y la dice el jugador), la segunda factura (la tía reintenta la misma), el comentario de Rolando tras el pago a Tomás, el callback del café en E2, la mañana sin agua (`s1-manana`, IMG-001) y un globo de "La ruta" n1. **No se recortan:** los tres pagos del taller, abrir el canal, la factura que no cabe, el pago a Tomás, el nivel "recibir", el pago dividido y el resumen del cubo.

No hay derrota ni bucle. Los minijuegos no se pierden.

### 4.1 E1 — La tormenta

1. **Viñeta `03-twelve-words/IMG-006`**: *"Esa noche, otra vez sin corriente. Y una tormenta."* · *"Un trueno que tumba el sueño. Y un chispazo en el poste de la esquina."* · *"Y en el patio, un olor a quemado."* (La viñeta de la mañana sin agua, IMG-001, se quitó por tiempo: que no hay agua lo dice Mayra en el grupo.)
2. **Pantalla de inicio** (8:10, 41 %). Grupo del barrio: Rolando, Mayra, Mercy y Tomás (*"Hoy rebobino a quien pague antes. En sats: 8 000 la turbina. Ya me dejaron colgado una vez."*), Mayra (*"Yo que ustedes, corría."*).
3. Pensamiento: *"8 000. Tengo 10 000 en Naranjita. Pero en la cadena."* Objetivo: **Paga el rebobinado de tu turbina**.

> **El precio en sats** de un servicio no es un precio de bitcoin. El juego sigue sin dar ninguno.

### 4.2 E2 — Faro: por qué no por la cadena

Susurro (8:20, 39 %). El jugador escribe primero: el rayo (*"Sin corriente, y casi sin datos toda la noche."*), la turbina, Tomás y los 8 000; *"Tengo 10 000 en la cadena."* → **P1**. Faro: la comisión depende del espacio que ocupa el pago, no del importe; hay que esperar un bloque, *"o más si pagaste poco"*. La tía escribe (*Tía Carmen*) y repite el mensaje del capítulo 3. El jugador se lo cuenta a Faro (sin el callback del café, recortado): *"Ayer te dije que había otro camino."* · *"Ve al taller y mira cómo le pagan los demás."* Objetivo: **Lleva la turbina al taller de Tomás**.

> **Exactitud:** la comisión on-chain se paga por tamaño (sat/vB), no por importe; el tiempo hasta el primer bloque depende de la comisión y de lo llena que va la cadena.

### 4.3 E3 — En el taller de Tomás

**Viñeta IMG-002.**
1. *"Tomás: Las rebobino por orden de pago. Pago primero, y empiezo."* · *"Rolando: Lo mío lo mandé por la cadena. Pone "Pendiente"."* · *"Rolando: Puse la comisión más baja, para ahorrar."* · *"Tomás: Pendiente no es pagado. Tu turbina espera."* · pensamiento: *"Así no. Le pregunto a Faro."*
2. **Susurro** (decidido: quien nombra Lightning primero es Faro, y solo sabe lo que le cuentan): *"Estoy en el taller. Rolando le pagó a Tomás por la cadena y le sale "Pendiente". Tomás no empieza hasta ver el pago."* · *"¿Conoces una forma más rápida de pagar?"* · Faro: *"Sí: Lightning. Pagos al momento, por encima de la cadena."* · *"Si Tomás cobra en sats, a lo mejor ya lo usa. Pregúntale."*
3. **Viñetas IMG-002** (`s3-mercy` hasta *"Lo grande, no."* y `s3-tia` desde la tía; la misma imagen, porque en una sola cabían demasiadas líneas): *"Mercy: Lo del ventilador, con LaChispa. Ya está."* · *"Tomás: Llegó. Al momento. Va primero."* · *"—¿Eso fue por Lightning?"* · *"Tomás: Eso. Es otro camino, encima de la cadena."* · *"Mercy: LaChispa es otra wallet. Cobro y pago facilito, al momento."* · *"Mercy: Eso sí: los sats no los tengo yo. Los guarda quien da el servicio."* · *"Mercy: Ahí llevo lo del día a día, na' más. Lo grande, no."* (sin "Por eso", §16.39) · la tía · *"Tomás: Si se hace una wallet con Lightning, sí."* · *"Tomás: Siéntate. Mientras Rolando espera, te enseño cómo funciona Lightning."*
4. **Viñetas de la caja fuerte** (`s3-caja` y `s3-hoja`, las dos con IMG-010; decidido, §16.26). `s3-caja`: *"Tomás saca de debajo del banco una caja fuerte vieja. Pone encima dos llaves."* · *"Tomás: Si tú y yo nos pagamos a menudo, no vamos a ir a la cadena cada vez."* · *"Tomás: Mejor dejamos el dinero aquí. Dos cerraduras: una llave es tuya y otra mía. Solo se abre con las dos."* · *"Tomás: Guardar ahí tu dinero es abrir el canal. Eso sí va a la cadena, una vez."* `s3-hoja`: *"Tomás: Antes de echarle la llave, firmamos los dos una hoja: de quién es cada cosa. Cada uno guarda su copia."* · *"Tomás: Cada pago, una hoja nueva, firmada otra vez. La vieja no se usa: quien intente abrir la caja con ella, lo pierde todo."* · *"—¿Y si un día tú no quieres abrir la caja?"* · *"Tomás: Tu copia ya lleva mi firma: vale como mi llave. Con ella la abres tú, aunque tarda más."* Son dos viñetas con la misma imagen porque en una sola cabían demasiadas líneas.
5. **Viñeta del patio sin agua** (`s3-agua`, IMG-011). La escena sigue en el taller: el jugador recuerda su patio mientras Tomás habla. *"Pienso en mi patio: los cubos en fila, todos vacíos. Y la turbina, negra."* · *"Tomás: Sin corriente, no sube el agua de nadie. Como en todo el barrio."* · *"Tomás: Imagina que lo de la caja es agua, en cubos."* · *"Tomás: Hay cubos de muchos tamaños. El tamaño es lo que cabe en el canal."*
6. → **Minijuego 1** (§5), para practicar → **Minijuego 2** (§6), que acaba con el pago dividido.
7. **Viñeta IMG-002:** *"Tomás: Actualiza tu Naranjita. La nueva trae Lightning."* · *"Tomás: Abre un canal con el nodo de Naranjita. Yo tengo uno con él: tu pago me llega por ahí."* · *"Tomás: Y para cobrar, haces una factura: dice cuánto y a quién. Sirve una vez."* Objetivo: **Abre un canal en Naranjita**.

## 5. Minijuego 1: "Dos cubos"

**Qué enseña:** que un canal es dinero que **dos guardan juntos** y solo se mueve con la firma de los dos (multifirma 2 de 2); que abrirlo y cerrarlo va a la cadena y lo de en medio no; que **la capacidad del canal es el tamaño del cubo**; lo de cada lado; que pagar solo pasa agua de un cubo al otro y el total no cambia; que no se puede pasar más de lo que hay en tu cubo; que **para recibir hace falta hueco**.

**Es para practicar** (decidido el 9 de diciembre de 2026, §16.26): lo que significan la caja, las llaves, la hoja, el castigo, el cierre forzoso y los cubos de tamaños ya lo contaron las viñetas de §4.3 (puntos 4 y 5). Aquí solo quedan las instrucciones y las reacciones a lo que hace el jugador. La estructura de datos (pasos, campos y cifras) no cambia.

**Plano "mesa":** el banco de Tomás (IMG-005), cenital. Tres momentos (detalle de pantalla en el esquema §12.8):

1. **La caja fuerte.** Piezas del kit (lámina IMG-008): la caja abierta y cerrada, **dos cerraduras**, dos llaves distintas (la del jugador junto a sus manos, la de Tomás junto a las suyas). **La hoja del reparto** es `kit/hoja-doblada` (pieza del kit que ya existe, del capítulo 3): **un papel pequeño doblado**; el motor dibuja encima las dos firmas y el reparto (decidido, §16.22). **Se firma antes de que la caja se cierre** (o a la vez). Las monedas las dibuja el motor (círculos naranjas: son sats).
2. **Los cubos de tamaños.** Piezas del kit (lámina IMG-009): lata, cubo pequeño de plástico, cubo de metal y tanque (1, 10, 20 y 500 litros), vacíos y llenos de agua **azul**. Las monedas de la caja se vuelven agua: **los cubos son lo que hay dentro de la caja**. El jugador toca el de 10.
3. **Dos cubos unidos por un tubo**, del tamaño elegido, que dibuja y anima el motor. **El agua es azul.** Las dos copias de la hoja siguen a la vista, **una junto a cada mano**, y se reescriben en cada pago. **Al cerrar, la caja vuelve un momento:** se abre con las dos llaves y cada uno se lleva lo suyo.

**"La cadena"** deja de ser la libreta de Tomás (`kit/libreta-tomas`, que se leía como un libro con el texto encima del dibujo): es **una página de cuaderno, como la del capítulo 2** (papel cuadriculado y letra a mano), que dibuja el motor, arriba de la pantalla y visible en los tres momentos, con el título "La cadena" (decidido, §16.22). Solo recibe dos líneas: **"Abrir canal: 10"** en el primer renglón al guardar el dinero, y **"Cerrar canal: {nombre} 9 · Tomás 1"** (con el nombre del jugador) en el último al cerrar. **Los renglones de en medio quedan vacíos** a la vista durante todos los pagos: así se ve que los pagos no se apuntan en la cadena.

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Tomás | *"Guarda tus 10 en la caja."* |
| 2 | **Guardar en la caja** | Las 10 monedas entran en la caja; sale la hoja (*{nombre} 10 · Tomás 0*, con el nombre del jugador) y la firman los dos; la caja se cierra y giran las dos llaves. Cadena: *"Abrir canal: 10"*. La hoja se desdobla en dos copias, una para cada uno. |
| 3 | **Tamaños** | *"Lo de la caja, en cubos. ¿Cuál es el nuestro?"* El jugador toca el de 10 (falla: *"Guardamos 10. Nuestro cubo es de 10 litros."*). Se llena y aparecen los dos cubos. *"Uno tuyo y otro mío, unidos por un tubo. Tu agua es lo que me puedes pasar."* |
| 4 | **Pasar 3** | *"Pásame 3."* {nombre} 7 · Tomás 3. Las dos copias de la hoja se reescriben. *"En la cadena no se apunta nada. Solo firmamos otra hoja, y al momento."* |
| 5 | Pregunta | *"¿Cuánta agua hay en los dos cubos, sumando?"* 10 ✔ · 7 · 13. Falla: *"La misma que guardamos: 10. Solo cambia de cubo."* |
| 6 | **Pasar 8** | *"Y ahora, pásame 8."* No se puede: *"En tu cubo quedan 7. No me puedes pasar 8."* |
| 7 | Tomás te pasa 2 | *"Ahora te paso yo 2."* {nombre} 9 · Tomás 1. *"Para que te llegue agua, tiene que haber hueco en tu cubo. Lleno, no cabe nada."* |
| 8 | **Cerrar el canal** | *"Si un día cerramos el canal, abrimos la caja con las dos llaves. Y repartimos según la última hoja."* La caja vuelve un momento y se abre; cada uno se lleva su agua. Cadena: *"Cerrar canal: {nombre} 9 · Tomás 1"*. |
| 9 | Fin | *"Dos líneas en la cadena. Y en medio, todos los pagos que quieras."* |

- **El jugador va por su nombre** (`{nombre}`, §16.28): bajo su cubo, junto a sus monedas, en la hoja del reparto y en "La cadena". Los globos que le hablan de "tú" no cambian.
- "Monedas" en la caja y "litros" en los cubos, nunca sats. Se quitó el pago "Pasar 2" (la pregunta del total va tras el primer pago). **Se movieron a las viñetas** (§4.3) los globos de la caja (*"nos pagamos a menudo…"*, las dos cerraduras, *"Guardar ahí… es abrir el canal"*, la hoja firmada, la hoja vieja, *"¿Y si un día tú no quieres abrir la caja?"* y su respuesta) y los de los tamaños (*"imagina que lo de la caja es agua"*, *"Hay cubos de muchos tamaños…"*); *"¿Lo apuntamos en la cadena?"* y su respuesta se juntan en un globo. **Duración:** unos 1:30. **Versión mínima:** sin el paso 7 y sin animar el agua.
- **Exactitud** (# REVISAR, simplificado a propósito): "solo se abre con las dos" es la multifirma 2 de 2 de la apertura; "tu copia lleva mi firma; con ella la abres tú, aunque tarda más" es el **cierre forzoso** (la última transacción de compromiso ya va firmada por el otro, y quien la publica espera un plazo para gastar lo suyo); "quien saque una hoja vieja lo pierde todo" es el **castigo** (revocación), que solo funciona si el otro, o un vigilante, mira a tiempo. Lo cuenta el manual (§3).

## 6. Minijuego 2: "La ruta"

**Qué enseña:** que un pago puede cruzar varios canales; que cada tramo necesita bastante del lado del que manda; que para recibir hace falta hueco, y que mandar lo crea; y que **un pago que no cabe entero por ningún camino se parte** y llega entero o no llega.

**Plano "el plano":** Tomás da la vuelta a una hoja y dibuja el barrio a bolígrafo, **visto desde arriba** (lo dibuja todo el motor; detalle exacto en el esquema §12.9). **Cada casa es un círculo** con la seña de su dueño y su nombre; la del jugador lleva **su nombre** (`{nombre}`), no "Tú". **Cada canal es un tubo** entre dos casas, con las gotas **dentro, en una sola fila**, como las cuentas de un ábaco (decidido el 10 de diciembre de 2026, §16.42). Las gotas de cada uno van **en su punta**, junto a su casa; entre los dos grupos queda un hueco, que se mueve al pagar. El total del tubo no cambia nunca. La punta tuya es lo que puedes mandar; la otra, lo que te pueden mandar: tu hueco. **Es el tubo de "Dos cubos" visto desde arriba.** Las dos cifras de un tubo van del mismo lado, cada una junto a la casa de su dueño y del color de sus gotas (las tuyas en azul fuerte; las de los demás, al 55 %; el 0, en gris). Sin barra: con canales grandes, el motor achica y aprieta las gotas. Al pagar, en cada tubo las gotas de quien manda se apartan en el centro (huecas); cuando el pago llega, pasan a la punta de quien recibe, del último tubo al primero; si un tramo no puede, tiembla, queda gris y las apartadas vuelven a quien las mandó, sin entrar nunca en la punta del intermediario. Se toca círculo a círculo y **Pagar**; la ruta que funciona se ilumina en naranja. **Cada nivel coloca sus casas** (`layout`) en una rejilla ordenada: **tubos solo horizontales o verticales**, de 5 o 6 celdas; **tu casa siempre abajo**, y lo que pagas sube o va a la derecha (lo que te llega baja hacia ti); ninguna casa con más de 3 tubos, salvo el nodo, 4, y siempre con 90° o más entre ellos. Todas las casas, enteras y con su nombre dentro del papel (también la tía).

> **Por qué así, tercera vuelta** (histórico; sustituido por §16.42) (9 de diciembre de 2026, tras ver el plano): en el nivel 2 se mezclaban las gotas de los dos canales que salen de Tomás; en "recibir" todo se amontonaba alrededor del nodo de Naranjita, y el nivel D era "súper confuso". Con rayas rectas a 90°, filas rectas y carriles que empiezan lejos de las casas, cada cifra queda en su raya. **Sin un color por canal** (lo propuso la persona): con rectas y separación ya se distingue, y un tono por canal competiría con la diferencia entre lo tuyo y lo de los demás. Si en el teléfono aún se confunden, se valora.

Los planos (columna, fila):

```
 n1                n2                r                           D
 Tomás (4,6)       Mayra (4,1)       Tía (2,1)                   Tomás (2,1) ───── Yosvany (7,1)
   │                 │                 │                           │                  │
 {nombre} (4,11)   Tomás (4,6)       Nodo (2,6) ── Tomás (7,6)   Nodo (2,6) ────── Mayra (7,6)
                     │                 │                           │
                   {nombre} (4,11)   {nombre} (2,11)             {nombre} (2,11)
```

En n1, Tomás está a 5 casillas de ti, como en los demás tubos (9 de diciembre de 2026, tras jugarlo). El motor estira el plano para llenar la pantalla, así que un tubo de 10 casillas sobraba.

> **Por qué así** (histórico; sustituido por §16.42) (segunda vuelta tras jugarlo, 9 de diciembre de 2026): antes las gotas iban sobre la raya, cada grupo en su punta y con la cifra suelta; alrededor del nodo de Naranjita se amontonaba todo, los "0" flotaban, las gotas se pisaban con la raya, tras un pago quedaban gotas sin dueño claro y una gota por unidad no escalaba. Los dos carriles dan a cada uno su sitio fijo; la cifra va pegada a sus gotas; el carril vacío ancla el 0; la barra escala; el `layout` da espacio.

**Sin comisiones de ruta** (decidido el 9 de diciembre de 2026): las gotas que mandas son las que llegan. Al terminar, Tomás: *"En el dibujo nadie cobra por pasar. En la calle de verdad, quien pasa un pago suele cobrar una comisión pequeña."*

| Nivel | Concepto | Qué hay | Qué hace el jugador | Qué pasa |
|---|---|---|---|---|
| 1 | Canal directo | Tu casa y la de Tomás: 6 gotas en tu punta, 4 en la suya | Tocar tu círculo, el de Tomás y Pagar 3 | Antes: *"Este es el barrio, visto desde arriba. Cada círculo es una casa. El tubo entre dos casas es un canal, como el de los cubos."* · *"Dentro van las gotas. Las tuyas, en tu punta, junto a tu casa. Es lo que puedes mandar."* · *"En la otra punta, las mías. Es lo que te puedo mandar. En los cubos, era tu hueco."* · *"Págame 3. Toca tu círculo, luego el mío, y toca Pagar."* Al pagar: *"Tus 3 gotas corrieron por el tubo hasta mi punta. Como los litros entre los cubos."* |
| 2 | Un salto | Sin canal con Mayra. Tú–Tomás 6 · 4; Tomás–Mayra 4 · 4 | Pagar 3 a Mayra por Tomás | *"Ahora págale 3 a Mayra. No tienes canal con ella. Yo sí. Soy un nodo, paso pagos."* · *"Pasó por mi casa. Tú me pasaste 3, y yo le pasé 3 de las mías a Mayra."* · *"Quien está en medio no puede quedarse tus gotas. O llega el pago, o vuelven a ti."* |
| R | Recibir | La tía, arriba del todo, con canal al nodo de Naranjita (10 gotas en su punta). Tu canal con el nodo: **todas las gotas en tu punta** (6 · 0). El nodo, con canal a Tomás (6 en su punta) | Recibir 5 de la tía → falla. Pagar 5 a Tomás por el nodo → recibir otra vez | *"Mira tu tubo con el nodo. Todas las gotas están en tu punta. En la suya, ninguna. Hacia ti no puede correr nada. No cabe."* · *"Manda tú primero. Págame 5 por el nodo. Así quedan gotas en su punta, y esas sí pueden correr hacia ti."* · *"Ahora sí. Lo que mandaste hizo sitio para lo que te llega."* Es lo que le pasará con la tía en E4. |
| D | **Partir el pago** (MPP) | **Cinco casas, en rectángulo** (el rombo de la persona con tubos rectos): tu casa abajo a la izquierda, el nodo de Naranjita encima; del nodo, un camino sube **por Tomás** y gira a la derecha hasta Yosvany (nodo–Tomás 5 · 1, Tomás–Yosvany 3 · 2: caben 3), y otro va a la derecha **por Mayra** y sube hasta Yosvany (nodo–Mayra 2 · 3, Mayra–Yosvany 4 · 0: caben 2). Tu único canal, con el nodo: 6 · 0. Sin ramas sin salida | Pagar 5 a Yosvany: trazar un camino y tocar Pagar 5 → falla; el botón pasa a **Mandar 3** (o **Mandar 2**): mandar lo que cabe → trazar el otro → **Mandar** el resto | Antes: *"La última. Imagina que Yosvany cobrara en sats, que ya es mucho imaginar. Págale 5. Vive al otro lado del barrio."* Al fallar, según el camino: *"De mi casa a la de Yosvany solo tengo 3 en mi punta. Por aquí caben 3, no 5."* o *"Hacia Mayra, el nodo solo tiene 2 en su punta. Por aquí caben 2, no 5."* · *"Ningún camino aguanta 5 entero. Pasa cuando el pago es grande para los canales. Entonces la wallet lo parte sola y lo manda por varios caminos. Aquí lo haces tú."* · *"Mira el botón. Ahora dice Mandar. Manda por aquí lo que cabe. Luego traza otro camino para el resto."* Tras la primera parte (las gotas se quedan **huecas, apartadas** en medio de los tubos; junto a Yosvany, "3 de 5"): *"Esas gotas esperan en el camino. Yosvany no cobra nada hasta que lleguen las 5. Ahora, otro camino."* Si traza un camino ya lleno: *"Por ahí ya no cabe más. Traza otro camino."* Con la segunda parte, Yosvany cobra **todo a la vez**: las apartadas pasan a las puntas de llegada, tubo a tubo hacia atrás desde Yosvany, y las dos rutas se iluminan. *"Ya estaban las 5, y Yosvany las cobró todas a la vez. Si faltara una, no cobraría ninguna, y volverían todas a ti."* |

- "No cabe" = **no hay gotas en la otra punta** de tu tubo que puedan correr hacia ti.
- Fallar no castiga: el tramo que no aguanta se marca en gris, las apartadas vuelven a quien las mandó y se vuelve a intentar.
- **Nivel D, cifras** (§16.38): 3 por Tomás + 2 por Mayra = 5, en cualquier orden (el tramo compartido, tu canal con el nodo, tiene 6 y aguanta las dos partes). Cada parte es N = min(lo que falta, gotas libres en la punta del que manda en cada tramo); siempre son dos partes. Al final: tu canal con el nodo, 1 · 5; nodo–Tomás 2 · 4; Tomás–Yosvany 0 · 5; nodo–Mayra 0 · 5; Mayra–Yosvany 2 · 2. Yosvany tiene 5 en su punta del tubo con Tomás y 2 en la del de Mayra; a ti te queda 1 en tu canal con el nodo.
- **Exactitud:** "no puede quedarse tus gotas" simplifica los pagos con candado (HTLC). La tía con canal directo al nodo también simplifica (en la realidad pasaría por más nodos). **Nivel D** (# REVISAR, simplificado a propósito): es un pago dividido (MPP). La wallet elige sola las partes y los caminos, y no ve las gotas de los canales de otros: prueba y aprende (en el dibujo se ven para poder aprenderlo). Quien cobra no suelta el secreto hasta que llegan todas las partes; si falta alguna, tras un plazo (# REVISAR: un minuto o dos; BOLT 4 pide al menos 60 s y LND espera unos 120 s) las devuelve todas: llega el pago entero o nada. Las gotas en camino son sats apartados en cada tramo, en curso: siguen en el canal, apartados. "Pasa cuando el pago es grande para los canales" (# REVISAR): las wallets parten sobre todo los pagos que no caben enteros por un camino. Sin comisiones, como el resto. Lo cuenta el manual.
- **Orden de los niveles:** n1 → n2 → "recibir" (§16.23) → **D, el último** (propuesto el 9 de diciembre de 2026, §16.27). D usa todo lo anterior: rutas de varios tramos (n2) y "cada tramo, de la punta del que manda", que "recibir" deja a la vista. Es el más difícil. "Recibir" deja de ser el último, pero lo que enseña vuelve enseguida en E4 (la factura que no cabe y el cubo lleno), así que la conexión no se pierde.
- **Recortado:** el nivel 3 (elegir entre dos rutas) **pasa a un capítulo posterior**, aunque en D el jugador ya ve dos caminos (elige uno para cada parte); y en n1, los globos 3 y 4 van juntos. **Duración:** n1, n2 y "recibir" 2:35–2:45; **D 1:20–1:35**; total **3:55–4:20**.
- **Pistas:** *"Toca tu círculo, el que lleva tu nombre. Luego el de Tomás. Luego Pagar."* · *"Toca tu círculo, luego el de Tomás, luego el de Mayra. Luego Pagar."* · *"Toca Recibir. Si no cabe, traza un camino de tu círculo al de Tomás por el nodo, y toca Pagar."* · D, antes del primer fallo: *"Traza un camino hasta Yosvany, círculo a círculo, y toca Pagar."* · D, después (`split.hint`): *"Toca Mandar para mandar lo que cabe por este camino. Luego traza otro camino hasta Yosvany y toca Mandar otra vez."*

## 7. Naranjita 1.3: Lightning

### 7.1 Actualizar

Banner de Apklisto: *"Naranjita: actualización disponible."* Novedades: *"Lightning: abre un canal y paga al momento."* Actualizar no borra nada.

### 7.2 Pantallas nuevas (motor; detalle en el esquema §2.5)

1. **Inicio:** **On-chain** (el saldo de la cadena) y **Lightning**, este como **un cubo**: el agua (**azul**, como en los minijuegos) es *"Puedes enviar"*; lo vacío, *"Puedes recibir"* y, en pequeño, *"(lo tiene el nodo de Naranjita)"*. El cubo no cambia de tamaño; el agua sube y baja al cobrar y pagar.
2. **Abrir canal:** con el nodo de Naranjita; el jugador escribe el importe (autocompletado: *10 000*); **comisión de la cadena** Baja · Normal · Alta. Movimiento **Abrir canal · Pendiente** hasta el bloque siguiente. Botones del inicio: **Recibir** y **Enviar** (§16.40).
3. **Recibir:** dos opciones, **On-chain** (*"Por la cadena, con tu dirección. Tarda al menos un bloque."*) y **Lightning** (*"Con una factura. Llega al momento."*). **Recibir › Lightning:** el cubo pequeño arriba, con *"Puedes recibir"* a la vista; importe y nota (los escribe el jugador, con autocompletado) → **Crear factura** → QR, `lnbcrt…` en grupos, **Copiar**, *"Caduca en 1 hora."*
4. **Factura que no cabe:** Naranjita **no muestra nada** (ni tarjeta, ni estado): en la realidad, quien cobra no ve el fallo; lo ve quien paga (§16.37). El "no cabe" lo cuentan el chat de la tía y el pensamiento del cubo. Sigue valiendo hasta que caduca. Sin aviso propio al crearla (decidido: el cubo lleno ya se ve; el manual dice que las wallets reales suelen avisar antes).
5. **Enviar:** las mismas dos opciones que Recibir. **On-chain**, en gris, solo con *"Llega en una versión próxima."* (enviar por la cadena llega en el capítulo 8; entonces, *"Por la cadena, a una dirección."*). **Lightning**, con el mismo texto que en Recibir. **Lightning** → Escanear o Pegar → **Resumen** (importe, nota, comisión; con comisión 0, debajo: *"Hoy, el nodo de Naranjita no cobra por pasar tus pagos. Normalmente se paga una comisión pequeña."*) → **Pagar** → *"Pagado"*.
6. **Detalle de un pago Lightning:** *"Lightning: este pago no está en ningún bloque."* **Abrir canal**, en cambio, *"En el bloque N"*.
7. **Ajustes:** Canales (el cubo, solo lectura) y *"Tus 12 palabras recuperan también tu saldo de Lightning."* (§7.5).

### 7.3 Flujo de E4 y cifras

1. **Actualizar** (9:30, 34 %). Pensamiento: *"Equipo Naranjita, como siempre. Y ahora con un rayito."*
2. **Abrir canal:** importe **10 000** (todo lo de la cadena), comisión **normal: 200** (baja 100: *"Como Rolando. Mejor la normal."*; alta 600: *"Tampoco hace falta pagar de más."*). Canal: **9 800**, todo de su lado. Pendiente. Pensamiento: *"Los 10 000 de Faro, por la cadena una vez más. A esperar un bloque. Mientras, mi tía."* La pantalla tiene un botón **"Todo: 10 000"**. Con otro importe, pensamiento: *"Para pagar a Tomás y lo de la tía, mejor pasar todo: toco "Todo"."*
3. **La propuesta a la tía** (*Tía Carmen*): *"Tía, ¿y si me lo mandas en Bitcoin? Por Lightning llega en un segundo."* · tía: *"¿Bitcoin? ¿Eso no es lo de las estafas?"* · *"Las estafas te prometen ganar. Esto no promete nada: es para mandar."* · *"Bájate una wallet con Lightning de la tienda oficial de tu teléfono, y mira quién la publica. Compras unos sats y pagas la factura que te mando."* · *"Si te da unas palabras para guardar, en papel. No se las des a nadie. Ni a mí."* · tía: *"Déjame ver. Te aviso."* El juego no recomienda ninguna app ni casa de cambio de fuera.
4. **Un rato después** (viñeta IMG-002, línea `block`): el canal entra en el bloque. *"Rolando: Lo mío, todavía pendiente."* · *"—Mira: mi canal ya entró en un bloque. Puse la comisión normal."* · *"Rolando: Y yo, la más baja. Lo barato sale caro."*
5. **La factura** (10:10). Tía: *"Ya la tengo. Me ayudó una compañera, y compré unos sats."* · *"Lo de la turbina lo pago yo, que te lo prometí. ¿Qué te pago?"* Pensamiento (el motivo de pedírselo antes de pagar él): *"Si llega al momento, le pago a Tomás igual de rápido. Y los de Faro se quedan."* → el jugador escribe 8 000 y *"De tu tía"* (la nota sirve para los dos intentos) → Copiar → pega en *Tía Carmen* y **comprueba el final** (*"¿Termina igual que en Naranjita? Hay programas que cambian lo que copias."*) → Enviar · *"Lo pegas en tu wallet, miras que diga 8 000 y pagas."*
6. **No cabe:** tía: *"Me dice que no se pudo. Que no encontró camino."* Naranjita no muestra nada (§16.37). Pensamientos: *"El cubo, lleno: puedo mandar 9 800 y recibir cero. Lo que dijo Tomás."* · *"Pues primero pago yo a Tomás, y hago hueco."*
7. **Pagar a Tomás:** viñeta (*"—Tomás, te pago yo, por mi canal."* · *"Tomás: Pues aquí tienes mi factura."*, el QR en su pantalla) → Enviar › Lightning → Escanear → Resumen: 8 000 · Rebobinar turbina · Comisión 0 (y la nota del nodo) → *"8 000, lo que dijo. Comisión: cero, hoy."* → Pagar → *"Pagado, en un segundo. Y ahora el cubo tiene hueco: 8 000."* Viñeta: *"Tomás: Llegó. Tu turbina va detrás del ventilador de Mercy."*
8. **La tía reintenta la misma factura** (sigue valiendo: no se cobró y caduca en una hora): *"Tía, la turbina ya la pagué yo. Prueba otra vez con la misma factura: lo tuyo, para lo que haga falta."* → **llega**: *"Recibidos 8 000 sats por Lightning"* · tía: *"¿Ya? Si ni he soltado el teléfono. Que vuelva el agua, mi niño / mi niña / mi cielo."*

**Cifras paso a paso:**

| Paso | On-chain | Canal (cubo de 9 800): puedes enviar · puedes recibir |
|---|---|---|
| Antes | 10 000 | sin canal |
| Abrir canal (comisión 200) | 0 | 9 800 · 0 (pendiente) |
| Entra en un bloque | 0 | 9 800 · 0 |
| Factura de la tía (8 000) | 0 | no cabe: 9 800 · 0 |
| Pago a Tomás (8 000, comisión 0) | 0 | 1 800 · 8 000 |
| La tía reintenta (8 000) | 0 | 9 800 · 0 |

**Final:** en la cadena, 0; en Lightning, **9 800**.

> **# REVISAR cap. 5:** la spec del capítulo 5 hereda "unos 5 500 sats en Lightning y 10 000 en la cadena". Con este cambio hereda **9 800 en Lightning y 0 en la cadena**, y un canal **lleno de su lado** (no puede recibir sin mandar antes). Se ajusta con el capítulo 5.

> **# REVISAR:** (a) en Lightning real cada lado guarda una pequeña **reserva** del canal (en torno al 1 %) y, con un canal tan pequeño (9 800), la reserva, la comisión de cierre comprometida y las salidas ancla se comen en torno al 10 %; además, muchos nodos no aceptan canales tan pequeños. "Cabe justo" simplifica; lo cuenta el manual; (b) la comisión de apertura (200 sats por una transacción de unos 200 vB, ~1 sat/vB) es razonable en una cadena tranquila; baja 100 y alta 600 son cifras del juego; (c) cuántas confirmaciones exige el nodo para usar el canal varía (aquí, una); (d) que el nodo no cobre por pasar pagos es una decisión del juego, dicha en pantalla.

### 7.4 Lo que se ve y por qué

- La apertura del canal **sí** está en un bloque; el pago a Tomás y la remesa, **no**. Lightning solo usa la cadena para abrir y cerrar.
- **El cubo:** con el canal lleno de tu lado puedes mandar todo y recibir nada; al pagar se hace hueco.
- **Mirar el importe y la comisión antes de pagar** (gancho del capítulo 7: facturas falsas). **Comprobar el final** de una factura al pegarla: el principio es igual en todas las del mismo importe.
- **Una factura se paga una vez** y caduca; mientras no se cobra, sigue valiendo (la tía la reintenta).

### 7.5 Lightning y las 12 palabras

Naranjita 1.3 es **autocustodia**: el canal es del jugador y sus claves salen de la misma semilla. *"Tus 12 palabras recuperan también tu saldo de Lightning"* es cierto en Naranjita porque el nodo de Naranjita guarda una copia cifrada del estado de tus canales, como hacen algunas wallets reales; **no todas las wallets Lightning lo hacen** (lo dice el manual, §11).

> **Modo Simulador real:** el canal, el pago a Tomás y la remesa pueden ir por canales reales de regtest. # REVISAR cuando exista.

## 8. E5 — Faro lo ordena

Susurro (10:30, 30 %). El jugador escribe primero: *"Abrí un canal con el nodo de Naranjita, con tus 10 000. Entró en el bloque siguiente."* · *"Mi tía me quiso mandar 8 000 y no cabían. Pagué yo a Tomás, y entonces sí llegaron."* · *"Mercy pagó con LaChispa, al momento. Rolando sigue esperando."* (Lo que contó Mercy de "solo lo del día a día" lo dice justo antes de P5, en el punto 5, para que no parezca que Faro le responde con "Eso es Lightning…".)

1. Faro: *"Eso es Lightning: una red de canales encima de la cadena."* → **P2** → *"Hoy esperaste un bloque igual, para abrir. Pero solo una vez: lo de tu tía y lo que venga ya no espera."* (que no parezca que Lightning no ahorra nada).
2. *"Una cosa: un pago por Lightning no tiene vuelta atrás."* · *"Pagar antes, solo a quien conoces."*
3. **P3** → **el cubo:** *"Piensa en tu canal como un cubo."* · *"Lo lleno es lo que puedes mandar. Lo vacío, lo que puedes recibir."* · *"Y el cubo no crece. Lo que mandas hace sitio para lo que te llega."*
4. *"Busca el pago a Tomás. ¿En qué bloque está?"* → Naranjita, Detalle → *"En ninguno. El de abrir el canal, sí."* · Faro: *"Eso: lo de dentro del canal no va en ningún bloque. La cadena solo ve abrir y cerrar."* (Antes P4, recortada a esto.)
5. El jugador: *"Mercy dice que en LaChispa solo lleva lo del día a día."* → **P5** → *"A eso se le llama custodia: otro guarda tus sats. Más fácil, sí."* · *"Pero si quien te los guarda cierra, o te bloquea la cuenta, tus sats se quedan dentro."* · *"Los tuyos salen de tus 12 palabras. Cada quien elige. Pero que sepa lo que elige."* (Redacción genérica: no se afirma cómo funciona LaChispa por dentro.)
6. *"Hoy pagaste sin esperar un bloque. Pero anoche no había corriente, y casi tampoco datos."* · *"¿Y si un día no hay ni datos?"*

### 8.1 E6 — Cierre

**Viñeta IMG-003:** *"Al anochecer, Tomás trae la turbina. Y llega la brigada: hoy hubo suerte."* · *"La cuadra se enciende. La turbina arranca. El agua sube al tanque."* · *"Rolando, desde la cerca: La mía también. Mi pago entró en un bloque a media tarde."* · pensamiento: *"El tanque, lleno. Y mi cubo, también: para mandar."* → **"Fin del capítulo 4"** → portada del capítulo 5 (IMG-004), *"Capítulo 5: El apagón"*.

## 9. Preguntas de Faro (comprobación dentro de la historia)

Sin escena `quiz` ni `questions.yaml`. Decisiones en el chat, sin nota.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E2 | *"¿Y cómo se los mandarías?"* | Por la cadena hay que pagar comisión y esperar un bloque ✔ · Por la cadena: es al momento y no cuesta nada · Por TuZona | *"Por la cadena cuesta y tarda: comisión y, como poco, un bloque."* |
| P2 | E5 | *"Dime con tus palabras: ¿qué es un canal?"* | Sats que se bloquean una vez en la cadena para que dos se paguen muchas veces, al momento ✔ · Una cuenta en el banco de Naranjita · Una transacción que va más rápido por la cadena | *"No es un banco ni un atajo de la cadena. Se abre una vez en la cadena y dentro se paga muchas veces."* |
| P3 | E5 | *"¿Y por qué no te cabía lo de tu tía la primera vez?"* | Mi canal estaba lleno de mi lado: no había hueco para recibir ✔ · Porque Lightning no sirve para recibir de fuera · Porque mi tía no tenía sats | *"Sí sirve / Los tenía: te llegó la segunda vez."* · *"Faltaba hueco en tu canal: estaba lleno de tu lado."* |
| P5 | E5 | *"¿Y por qué solo lo del día a día?"* (rehecha, §16.39) | Porque esos sats no los guarda ella, sino quien le da el servicio ✔ · Porque Lightning solo deja pagar cantidades pequeñas · Porque así paga menos comisión | Tras "cantidades pequeñas": *"Por Lightning también se pagan cantidades grandes, si los canales tienen sitio. Lo que no conviene es guardar mucho donde los sats los tiene otro."* (ya dice quién tiene los sats: sigue directo con *"A eso se le llama custodia…"*) · tras "menos comisión": *"Lo que guardes en LaChispa no cambia la comisión."* y *"Se los guarda quien le da el servicio."* |

(P4, "¿por qué el pago no está en ningún bloque?", se recortó: el jugador lo ve en Naranjita y lo dice.)

## 10. El mes y el indicador

`inherit: [salto]`. Mismo mes, días siguientes. `hud: salary` en E1 y E6. El indicador no cuenta los sats.

## 11. Lo que cuenta el manual del alumno (no la historia)

- Lightning: red de canales de pago encima de Bitcoin; pagos que no van en bloques; por qué son baratos y rápidos.
- Comisión on-chain: por tamaño (sat/vB), no por importe; con poca comisión, el pago puede tardar mucho (Rolando).
- **Canal:** se abre con una transacción en la cadena (comisión y un bloque) y se cierra con otra; capacidad; **liquidez de salida y de entrada, con la imagen del cubo**; por qué un canal recién abierto con tus sats no puede recibir; cómo se consigue hueco (pagar, o canales que abre otro hacia ti; algunas wallets los abren solas y cobran por ello). La **reserva** del canal (no se vacía ni se llena del todo) y, en canales pequeños, la comisión de cierre comprometida y las salidas ancla (con un canal como el del juego, en torno al 10 %); muchos nodos no aceptan canales tan pequeños. **Las wallets reales suelen avisar antes** de crear una factura que no cabe. **Quien sobre todo recibe** (un vendedor, un taller) necesita hueco: canales que otros abren hacia él, servicios que se lo venden o wallets que lo abren solas y cobran por ello.
- Rutas y **comisiones de enrutamiento**: quien pasa un pago suele cobrar una comisión pequeña, que pone quien paga; en el juego, el nodo de Naranjita no cobra por ahora y "La ruta" va sin comisiones. Un intermediario no puede quedarse el pago (HTLC, sin entrar en detalle). La wallet busca la ruta sola.
- Facturas: se pagan una vez, caducan, llevan el importe y a quién se paga; al pegarlas, se comprueba **el final** (el principio es igual en todas las del mismo importe: `lnbc` + importe + `1p…`); `lnbc` en la red real (`lnbcrt` en el Simulador); comprobar importe y comisión antes de pagar. La dirección Lightning (tipo correo) existe y se menciona.
- Custodia y autocustodia en Lightning: en una wallet de custodia, otro te guarda los sats (sin afirmar cómo funciona LaChispa por dentro); en una de autocustodia, son tuyos. **Las 12 palabras y los canales:** en muchas wallets de autocustodia, las 12 palabras solas no bastan para recuperar el saldo de los canales; algunas, como Naranjita en el juego, guardan una copia cifrada del estado. Lo de la cadena siempre se recupera con las 12 palabras.
- Pagos sin vuelta atrás; pagar por adelantado, solo a quien conoces.
- Privacidad: Lightning deja menos rastro que la cadena, pero no es anónimo.
- Remesas: cómo empieza quien manda (una wallet con Lightning de la tienda oficial, mirar quién la publica, comprar sats donde vive con los cuidados de cada sitio; el juego no recomienda ninguna casa de cambio). Dónde se cambian a pesos: capítulo 6.
- Lo que el juego simplificó: cubos de agua, el nodo de Naranjita como única puerta, un canal pequeño sin reserva ni costes de cierre comprometidos (en la realidad se comerían en torno al 10 %), sin comisiones de ruta, una sola confirmación para usar el canal, sin aviso al crear una factura que no cabe.

## 12. Imágenes necesarias

Reglas de siempre (las del capítulo 3). Numeración propia del capítulo. **El rayo** solo sale en la portada reutilizada, naranja a propósito, y en el icono de "Lightning" del diccionario "Palabras" (decidido el 9 de diciembre de 2026).

| Id | Escena | Estado tras el cambio a cubos |
|---|---|---|
| `03-twelve-words/IMG-006` | E1 · la tormenta | Hecha. Vale. |
| IMG-001 | E1 · la mañana sin agua | Hecha. **Sin uso** desde el 9 de diciembre de 2026 (se quitó `s1-manana` por tiempo). No se borra. **No vale para `s3-agua`:** también es el patio del jugador, pero con cubos de plástico iguales y unas manos sosteniendo uno; no enseña tamaños distintos. |
| IMG-002 | E3 y E4 · el taller de Tomás | Hecha. Vale para "Un rato después". **Para el QR de Tomás ya no** (9 dic): el teléfono del centro parece el del jugador y el QR pegado queda plano. Hasta que lleguen IMG-012 e IMG-013, sigue en `s4-tomas` y `s4-pagado`, con el teléfono de quien cobra (el de Tomás) dibujado por el motor y la factura en su pantalla (sin `screen`). |
| IMG-012 | E4 · viñeta `s4-tomas` | **Nueva** (9 dic; encargo de imagen). El taller de IMG-002, de día: las manos de Tomás sostienen su teléfono de frente, con la **pantalla blanca, lisa y entera** (el motor encaja ahí la factura: QR, "8 000 sats", Naranjita); en primer plano, la mano del jugador levanta su teléfono viejo, con la cámara abierta (cuatro esquinitas de encuadre, sin código). Sin naranja. Cuando llegue, la línea `invoice` vuelve a llevar `screen`. |
| IMG-013 | E4 · viñeta `s4-pagado` | **Nueva** (9 dic; espera a IMG-012). Mismo encuadre: el teléfono de Tomás con un **círculo naranja y una marca de visto** (pago recibido, sin letras ni números); con la otra mano, Tomás señala el ventilador viejo de Mercy en la fila de motores. Naranja: solo el círculo. |
| IMG-003 | E6 · vuelve el agua | Hecha. Vale. |
| IMG-004 | E6 · portada del capítulo 5 | Hecha. Vale. |
| IMG-005 *(kit)* | Minijuego 1 · banco de Tomás | Hecha. Vale como fondo de los dos cubos. |
| IMG-008 *(kit)* | Minijuego 1 · la caja fuerte | Encargada (9 dic): caja cerrada (dos cerraduras) y abierta, dos llaves distintas. Piezas `kit/caja-cerrada`, `kit/caja-abierta`, `kit/llave-1`, `kit/llave-2`. **Ya no incluye la hoja firmada.** |
| IMG-010 | E3 · viñetas `s3-caja` y `s3-hoja` | **Nueva** (9 dic, §16.26; encargo de imagen). El banco del taller, de día, en primera persona: las manos de Tomás (dedos con barniz) acaban de sacar de debajo del banco **una caja fuerte vieja, pequeña, con dos cerraduras distintas**, y encima **dos llaves distintas**. Alrededor, lo del taller. Sin naranja. La misma caja y las mismas llaves que `kit/caja-cerrada` y `kit/llave-1/2` (IMG-008). |
| IMG-011 | E3 · viñeta `s3-agua` | **Aceptada y colocada** (9 dic, §16.26). El **patio de la casa del jugador**, cielo gris: muro gastado, ventana con persianas, un lavadero con grifo, el tanque gris de la casa sobre su base y, al pie, **la turbina ennegrecida y quemada**. En el suelo de mosaico, en fila, **cuatro recipientes vacíos**: una lata, un cubo de plástico, un cubo de metal y una tina azul. Sin texto y sin agua. No es el patio del taller: el jugador lo recuerda mientras Tomás explica. Los mismos cuatro recipientes que `kit/cubo-1…4` (IMG-009). |
| Kit: `hoja-doblada` | Minijuego 1 · la hoja del reparto | Ya existe (capítulo 3). Se reutiliza: el motor dibuja encima las dos firmas y el reparto. |
| IMG-009 *(kit)* | Minijuego 1 · cubos de tamaños | Encargada (9 dic): lata, cubo pequeño de plástico, cubo de metal y tanque (1, 10, 20 y 500 litros, decidido), vacíos y llenos de agua azul claro. Piezas `kit/cubo-1…4` y `kit/cubo-1…4-lleno` (1, 10, 20 y 500 litros). |
| Kit: `canuto`, `frijol-1/2/3`, `alambre` | Minijuegos (antes) | **Ya no se usan** (los cubos, el tubo y el agua los dibuja el motor). No se borran. |
| Kit: `hands-tomas-*`, `sign-tomas` | Minijuegos y chats | Se usan. |
| Kit: `libreta-tomas` | "La cadena" (antes) | **Ya no se usa** en el capítulo 4: "La cadena" es una hoja que dibuja el motor. No se borra. |

**Lo que dibuja el motor:** las monedas, las firmas y el reparto sobre `kit/hoja-doblada`, los dos cubos del canal, el tubo y el agua azul (minijuego 1 y Naranjita), la página de cuaderno de "La cadena", el plano de "La ruta" (círculos, tubos y gotas), los contadores, las pantallas de Naranjita 1.3, el QR, el rayito. Hasta que lleguen IMG-008, IMG-009, IMG-010, IMG-011, IMG-012 e IMG-013, el motor pone un placeholder (en E4, IMG-002 con la factura en tarjeta).

## 13. Cambios necesarios en el esquema

Todo en `content/schema/script.md` (§2.5, §6, §12.8, §12.9 y "Capítulo 4" en las reglas). **Pendiente en `lint-content`.**

1. **Bloque `naranjita` 1.3:** `lightning: {peer, fee_note}` (`no_room` queda opcional y sin uso en pantalla, §16.37) y `fallback` (1.2 con 10 000 y `verified`). Sin apertura automática ni `open_fee`.
2. **Acciones:** `{open_channel: {suggest: {amount}, fees: {low, normal, high}, expect, thoughts}}`, `{create_invoice: {suggest: {amount, note}, other_amount}}` (el jugador escribe, con autocompletado), `scan`, `pay_invoice`, `ln_details`; `paste` de una factura en una conversación de `from`.
3. **Líneas:** `receive_ln`, `receive_ln_fail` (la factura que no cabe), `invoice: {amount, note, from, fee, screen}`; `block` confirma la apertura del canal y vale en una viñeta.
4. **El cubo** en Naranjita (motor).
5. **Minijuegos** `type: channel` (caja fuerte, paso `water` con los cubos de tamaños, `labels.coins`, `hints.pick`; dos cubos) y `type: route` (nodos y un tubo por canal; `water`, sin comisiones en este capítulo; `layout` en cada nivel; nivel `receive` con `make_room` y `retry`; nivel `split`, el pago dividido, con `split`, `routes[].fits` y `labels.part` y `labels.of`). `labels.you` de los dos minijuegos es `{nombre}`.

## 14. Criterios de aceptación

- [ ] Se mide cuánto tarda una persona a ritmo normal; la estimación es de 18:00–18:35 (§4) (referencia; no es un límite). La historia solo avanza sola en un chat a la vista.
- [ ] El rayo solo sale en la portada reutilizada (y en el icono de "Lightning" del diccionario); en el resto, el naranja marca lo que es Bitcoin (las monedas de la caja, la ruta que funciona). **El agua es azul** (minijuegos y Naranjita).
- [ ] Se ven tres formas de pagar: la cadena (Rolando, comisión baja, pendiente), LaChispa (custodia, al momento) y Naranjita por su canal (autocustodia, al momento).
- [ ] El jugador abre su canal con una comisión de cadena y espera un bloque; su canal entra antes que el pago de Rolando.
- [ ] La factura de la tía no cabe; tras pagar a Tomás, la tía reintenta la misma y sí cabe.
- [ ] El pago a Tomás no tiene bloque; la apertura del canal, sí.
- [ ] Al pegar la factura se comprueba el final; Faro dice que un pago Lightning no tiene vuelta atrás.
- [ ] Quien nombra Lightning primero es Faro (E3); nadie dice cómo se entra en LaChispa ni cómo funciona por dentro.
- [ ] El Resumen muestra importe y comisión antes de Pagar; con comisión 0, se dice que normalmente se paga.
- [ ] La caja de dos llaves y los cubos de tamaños se explican en viñetas (IMG-010 e IMG-011) antes de "Dos cubos"; el minijuego es para practicar. Dos cubos: la caja de dos llaves es abrir el canal; cubos de 1, 10, 20 y 500 litros; el tamaño del cubo es la capacidad; el total no cambia; no se puede pasar más de lo que hay en tu cubo; en "La cadena" solo se ven abrir y cerrar.
- [ ] La ruta: nodos y un tubo por canal, con las gotas dentro en una fila, las de cada dueño en su punta y su cifra junto a su casa, del mismo color, la casa del jugador con su nombre, abajo, tubos horizontales o verticales, pagos que se apartan y se liquidan del último tramo al primero, ruta que funciona en naranja y tramo fallido en gris; niveles en orden 1, 2, "recibir" y "partir el pago"; sin comisiones, y se dice que en la realidad existen.
- [ ] Partir el pago: 5 a Yosvany no cabe por ningún camino; tras el fallo, el botón pasa a "Mandar 3" (o 2) y la pista dice cómo; el jugador manda una parte, las gotas esperan en camino, traza otro camino para el resto y todas llegan a la vez; Tomás dice que la wallet lo parte y que llegan todas o ninguna.
- [ ] El jugador no se llama "Tú" en ningún dibujo: en los cubos, la hoja, "La cadena" y el plano va `{nombre}`.
- [ ] LaChispa se nombra y no se muestra.
- [ ] Faro solo sabe lo que le cuentan; nadie nombra el juego ni el Simulador.
- [ ] Ningún precio de bitcoin; el precio del arreglo va en sats.
- [ ] Todo texto con género tiene `m`, `f` y `n`.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

## 15. Ganchos para capítulos futuros

- **Capítulo 5 (El apagón):** *"¿Y si un día no hay ni datos?"* La custodia prepara la mint que desaparece. Hereda un canal de 9 800 lleno de su lado (# REVISAR cap. 5, §7.3).
- **Capítulo 6 (Timbiriche):** dónde cambiar sats por pesos.
- **Capítulo 7 (Los Agentes):** facturas falsas y "comprueba el importe antes de pagar".
- **Capítulo 8 (La fortaleza):** comisiones on-chain y mempool en detalle; Rolando y su comisión baja pueden volver.
- **"La ruta", niveles 3–5 y 8–10:** elegir ruta, comisiones, canales que se gastan, nodo caído, rebalanceo y modo constructor. (Los pagos divididos ya salen aquí, en el nivel D.)
- **Glosario (propuesta, no se añade sin decisión):** *factura*, *canal*, *nodo*, *custodia*.

## 16. Decisiones

**Decidido (9 de diciembre de 2026, con la aprobación):**
1. **Lo que se rompe:** el rayo quema el transformador (de fondo) y la turbina del jugador (lo urgente).
2. **El agua vuelve esa misma tarde.**
3. **La tía vive fuera de Cuba,** sin decir dónde. Es **Tía Carmen** (decidido el 9 de diciembre de 2026): su chat se llama *Tía Carmen*, no *Familia*. Tía Marta, la que vive en el barrio, sale desde el capítulo 6. No sabe nada de Bitcoin; es el jugador quien se lo propone y le explica lo justo.
4. **El rayo naranja** de la portada se acepta a propósito.
5. **Se siguieron las demás propuestas del borrador** (Tomás, el precio en sats, Naranjita 1.3, "La caja con secreto" fuera, la factura por TeVeoTodus, LaChispa solo de nombre).

**Decidido el 9 de diciembre de 2026, tras la revisión del guion:**
6. **"La ruta" sin comisiones de ruta;** se dice que en la realidad existen.
7. **Crear la factura:** el jugador la escribe, con autocompletado.
8. **Faro nombra Lightning primero,** cuando el jugador le pregunta por algo más rápido (E3).
9. **Redacción genérica de custodia** para LaChispa.

**Decidido el 9 de diciembre de 2026, rehaciendo el capítulo:**
10. **El jugador abre su propio canal** con sus 10 000 de la cadena, con el nodo de Naranjita (con el que también tiene canal Tomás); comisión de cadena normal (200), un bloque de espera; canal de 9 800. Desaparecen la apertura automática y la comisión de 1 500. Contraste con Rolando, que puso la comisión más baja.
11. **La factura de la tía primero no cabe** (canal lleno de su lado); paga a Tomás y entonces sí cabe. La tía manda 8 000 "para lo que haga falta".
12. **El pago a Tomás va sin comisión:** el nodo de Naranjita no cobra hoy por pasar pagos, y Naranjita dice que normalmente se paga una comisión pequeña.
13. **La metáfora son cubos de agua** en todo el capítulo (Naranjita y los dos minijuegos). Los frijoles y el canuto del kit ya no se usan.
14. **Recortes por tiempo:** el nivel "elegir ruta" y la pregunta 4 (queda como algo que el jugador ve y dice).

**Decidido el 9 de diciembre de 2026, tras la revisión del capítulo rehecho:**
15. **Por qué pide antes a la tía:** ella insiste en pagar la turbina, como prometió; el jugador piensa que, si llega al momento, le paga a Tomás igual de rápido y guarda los de Faro.
16. **Una sola factura,** "De tu tía": la tía la reintenta cuando hay hueco (sigue valiendo).
17. **Se mantienen:** "No cabe" como estado de la factura tras el fallo (**sustituido por §16.37**) (el cubo lleno se ve al crearla; el manual dice que las wallets reales suelen avisar antes); comisiones de cadena 100/200/600; los recortes de "elegir ruta" (a un capítulo posterior) y de la pregunta 4; lo de quien sobre todo recibe, solo en el manual.

**Pedido por la persona tras jugar los minijuegos (9 de diciembre de 2026). Decidido el 9 de diciembre de 2026:**
18. **Caja fuerte de dos llaves antes de los cubos:** guardar el dinero en la caja es abrir el canal; cada pago, una hoja firmada por los dos (cada uno con su copia); cerrar es repartir según la última hoja. Se dice también el cierre forzoso ("tu copia lleva mi firma") y el castigo por sacar una hoja vieja.
19. **Cubos de tamaños:** el tamaño del cubo es la capacidad del canal; cuatro recipientes (lata, cubo pequeño, cubo de metal, tanque) de **1, 10, 20 y 500 litros**, ilustrados (IMG-008 e IMG-009, kit).
20. **El agua es azul** en los dos minijuegos y en Naranjita 1.3. Las monedas de la caja y la ruta que funciona siguen en naranja.
21. **"La ruta" con nodos y gotas:** círculos unidos por rayas; **gotas azules** junto a su dueño en cada canal y **la ruta que funciona, en naranja**; al pagar, cruzan. "No cabe" = no hay gotas del otro lado.
22. **"La cadena" es una hoja** que dibuja el motor, con solo "Abrir canal: 10" y "Cerrar canal: Tú 9 · Tomás 1", y los renglones de en medio vacíos. Tras la revisión del 9 de diciembre, **decidido:** se dibuja como **página de cuaderno, como en el capítulo 2**, y la hoja del reparto, como **un papel pequeño doblado con dos firmas** (`kit/hoja-doblada`, que ya existe; IMG-008 ya no la incluye).
23. **Orden de "La ruta": n1 → n2 → "recibir".** El último es el de recibir (tía, nodo y Tomás, como en E4).
24. **Recortes de tiempo y máximo de 17 minutos** (decisión de la persona): se quitan `s1-manana` (IMG-001 queda sin uso; no se borra) y se juntan los globos 3 y 4 de "La ruta" n1. Se queda "¿Y si un día tú no quieres abrir la caja?" con su respuesta. La estimación sigue por encima de 16 (16:05–16:25), así que el máximo del capítulo sube a **17 minutos**. (Sustituido el 9 de diciembre de 2026: la duración es solo una referencia, sin máximo.)
25. **Importe al abrir el canal:** la pantalla tiene un botón "Todo: 10 000"; si el jugador escribe otro importe, piensa *"Para pagar a Tomás y lo de la tía, mejor pasar todo: toco "Todo"."*

**Decidido el 9 de diciembre de 2026 (cambio pedido por la persona):**
26. **La explicación pasa a viñetas.** Lo que contaba Tomás en "Dos cubos" sobre la caja fuerte (dos cerraduras, abrir el canal, la hoja firmada, la hoja vieja y el cierre forzoso) va en dos viñetas con fondo, `s3-caja` y `s3-hoja` (IMG-010), y lo de los cubos de tamaños, en una viñeta del patio sin agua, `s3-agua` (IMG-011), justo antes del minijuego. El minijuego queda para practicar, con solo instrucciones y reacciones; su estructura de datos no cambia. Las frases se mueven, no se duplican. Estimación: 16:25–16:45, por debajo del máximo de 17. (Sustituido el 9 de diciembre de 2026: la duración es solo una referencia, sin máximo.)

**Segunda vuelta de "La ruta" tras jugarla (9 de diciembre de 2026). Pedido por la persona; pendiente de su aprobación salvo §16.30:**
27. **Dos carriles por canal.** Cada canal es una raya con un carril a cada lado; cada uno sale de su casa por su derecha y en su carril van sus gotas, en fila desde su casa, con su cifra justo detrás. Las tuyas, en el azul del agua; las de los demás, en un azul más claro. Si no caben las gotas, una barra proporcional (escala con cualquier cifra). El carril vacío ancla el 0. Cada nivel coloca sus casas (`layout`) con sitio. Detalle en el esquema §12.9. Sustituye a "gotas junto a su dueño, sobre la raya" de §16.21.
28. **El jugador va por su nombre** (`{nombre}`) en los dibujos de los dos minijuegos: su círculo en "La ruta"; su cubo, sus monedas, la hoja del reparto y "La cadena" ("Cerrar canal: {nombre} 9 · Tomás 1") en "Dos cubos". Los globos que le hablan de "tú" no cambian.
29. **Nivel nuevo, "Partir el pago" (D, pago dividido).** Siete casas (cinco desde §16.33); 10 a Yosvany no cabe por ningún camino (6 por Tomás, 4 por Mercy; por Mayra desde §16.33). Primero se intenta entero y falla; Tomás explica que la wallet parte el pago; el jugador manda lo que cabe, las gotas esperan en camino, traza otro camino para el resto y todas llegan a la vez. Va **el último**, después de "recibir" (§6). Cambia el orden de §16.23: "recibir" deja de ser el último.
30. **Duración (decidido por la persona, 9 de diciembre de 2026):** el pago dividido alarga el capítulo y **no importa: no se recorta nada para compensarlo**. La estimación pasa a **17:45–18:20**, por encima del máximo de 17 de §16.24, y se acepta. (Después, el mismo día: la duración es solo una referencia en todos los capítulos.)

**Tercera vuelta de "La ruta" tras ver el plano (9 de diciembre de 2026). Pedido por la persona; pendiente de su aprobación:**
31. **Plano limpio en todos los niveles:** rayas solo horizontales o verticales (diagonal a 45° solo si no hay otra), de 5 o 6 celdas; casas en rejilla, separadas; tu casa siempre abajo, y lo que pagas sube o va a la derecha; ninguna casa con más de 3 rayas (el nodo, a 90°). `layout` nuevo en n1, n2, "recibir" y D (§6).
32. **Gotas en fila recta,** paralela a la raya, en su carril, desde su casa; la cifra al final de la fila, del mismo color (tú, azul fuerte; los demás, al 55 %). Cada carril empieza a 28 dp de su casa (36 en la grande); regla mínima de 12 dp entre gotas o cifras de canales distintos (esquema §12.9). **Sin color por canal:** con rectas y separación ya se distingue.
33. **Nivel D con cinco casas** (decisión 1 de la revisión): tú, el nodo, Tomás, Mayra y Yosvany, en rectángulo. Mercy y Rolando salen (no enrutan). Camino B por Mayra. Tu canal con el nodo, 11 (antes 12). Yosvany cobra en un dibujo (*"Imagina que Yosvany cobrara en sats, que ya es mucho imaginar"*): en el capítulo 5 aún se burla de Bitcoin.
34. **Pago dividido:** N = min(lo que falta, gotas libres en el carril del que manda en cada tramo); gotas en camino sobre un carril-barra, como barra hueca; tras el fallo, el botón pasa a "Mandar 6" con un destello, Tomás lo dice (*"Mira el botón: ahora dice Mandar"*) y la pista cambia (`split.hint`). Textos de `say`, `held` y `done` rehechos; "Con pagos grandes pasa a menudo" (decisión 3 de la revisión), también en el manual.
35. **Glosario:** `ruta` con la imagen de dos carriles en fila recta; término nuevo **pago dividido (MPP)**.
36. **Duración:** sin cambio, 17:45–18:20 (§16.30).

**Decidido el 9 de diciembre de 2026 (decisión de la persona):**
37. **Sin tarjeta "Sin cobrar".** Cuando falla un pago entrante, Naranjita no muestra nada: en la vida real, quien cobra no ve nada y el fallo lo ve quien paga. El "no cabe" lo cuentan el chat de la tía (`s4-factura/n1`) y el pensamiento del cubo (`n3`). `naranjita.lightning.no_room` queda opcional y sin uso en pantalla; no se borra de los guiones. Sustituye a lo de §16.17 sobre el estado de la factura.

**Decidido el 9 de diciembre de 2026 (decisión de la persona):**
38. **Nivel D: el pago a Yosvany baja de 10 a 5 gotas.** Cifras (gotas de cada dueño · del otro): tú–nodo 6 · 0 (antes 11 · 0), nodo–Tomás 5 · 1 (antes 10 · 1), Tomás–Yosvany 3 · 2 (caben 3; antes 6 · 2), nodo–Mayra 2 · 3 (caben 2; antes 4 · 3), Mayra–Yosvany 4 · 0 (antes 7 · 0). Se manda 3 por Tomás y 2 por Mayra, o al revés; ningún camino aguanta 5 entero. Los textos de Tomás cambian sus cifras ("Págale 5", "caben 3, no 5", "caben 2, no 5", "lleguen las 5", "3 de 5"). Con 5 gotas el pago ya no es "más grande" que el de "recibir": Tomás dice *"La última."* (sin "más grande") y *"Pasa cuando el pago es grande para los canales"* en lugar de *"Con pagos grandes pasa a menudo"* (el manual, que habla de la red real, lo mantiene). Sustituye a las cifras de §16.29, §16.33 ("tu canal con el nodo, 11") y §16.34 ("Mandar 6").

**Pedido por la persona tras jugarlo (9 de diciembre de 2026); pendiente de su aprobación:**
39. **Mercy cuenta qué es LaChispa** (E3, `s3-mercy` l4b–l4d): otra wallet, cobra y paga fácil, los sats se los guarda quien da el servicio y ahí solo lleva lo del día a día (sin "por eso": el porqué lo deduce el jugador en P5). Con sus palabras, sin decir "custodia" (lo nombra Faro en E5) ni cómo funciona LaChispa por dentro. Como eso respondía la P5 antigua (*"¿Y los sats de Mercy, quién los tiene?"*), **P5 pasa a pedir el porqué**: el jugador le cuenta a Faro lo de "solo lo del día a día" y Faro pregunta *"¿Y por qué solo lo del día a día?"* (§9). Tras la revisión del mismo día, la respuesta de Faro si falla distingue los dos distractores y ya no nombra LaChispa (§9); la línea del jugador va justo antes de P5 (§8), y `s3-mercy` se parte en dos viñetas con IMG-002 (`s3-mercy` y `s3-tia`, §4.3). **Decisiones de la persona tras la revisión (9 de diciembre de 2026):** Mercy dice *"Ahí llevo lo del día a día…"* sin "Por eso", para que el jugador deduzca el porqué; y el distractor *"Porque así no se le pierden: salen de sus 12 palabras"* pasa a *"Porque Lightning solo deja pagar cantidades pequeñas"*, con la respuesta de Faro de que por Lightning también se pagan cantidades grandes y lo que no conviene es guardar mucho donde los sats los tiene otro (§9). **Duración:** +0:10 en E3 y +0:05 en E5: 18:00–18:35.
40. **Enviar en lugar de Pagar; On-chain y Lightning** (decisión de la persona, 9 de diciembre de 2026, tras la revisión de las etiquetas): el botón del inicio de Naranjita pasa de **Pagar** a **Enviar**, el par estándar Recibir/Enviar de las wallets reales; el botón que confirma en el **Resumen** de una factura sigue siendo **Pagar**. Recibir y Enviar ofrecen las mismas dos opciones: **On-chain** (en Recibir, *"Por la cadena, con tu dirección. Tarda al menos un bloque."*) y **Lightning** (*"Con una factura. Llega al momento."*). En Enviar, **On-chain se ve en gris**, solo con *"Llega en una versión próxima."*, hasta el capítulo 8 (entonces: *"Por la cadena, a una dirección."*) (tras abrir el canal el saldo en la cadena es 0, y enviar por la cadena es del capítulo 8). El saldo del inicio pasa de *"En la cadena"* a **On-chain**. En los diálogos se sigue diciendo "por la cadena". Pistas: *"Toca Recibir y elige Lightning…"*, *"Toca Enviar, elige Lightning y después Escanear."* Glosario: entrada `on-chain`.
41. **Revisión de Starlink, P5 y Naranjita 1.3 (9 de diciembre de 2026):** el distractor *"Porque Lightning solo deja pagar cantidades pequeñas"* recibe *"Por Lightning también se pagan cantidades grandes, si los canales tienen sitio. Lo que no conviene es guardar mucho donde los sats los tiene otro."* (la persona quiere conservar la idea de no guardar mucho en custodia) y **salta a `k2`** (*"A eso se le llama custodia…"*) sin repetir *"Se los guarda quien le da el servicio."*, que ya queda dicho; el distractor de la comisión sigue pasando por esa línea (§9). En Enviar, On-chain va en gris solo con *"Llega en una versión próxima."* (§16.40). El manual explica "on-chain". Sin cambio de duración.

**Decidido el 10 de diciembre de 2026 (decisión de la persona, tras jugarla):**
42. **"La ruta" con tubos.** Cada canal es un tubo entre dos casas con las gotas dentro, en una fila, como un ábaco. Ya no hay raya con dos carriles ni "lados", sino **puntas**: las gotas de cada uno, en su punta; entre las dos, un hueco que se mueve al pagar. No vuelve al problema de §16.21 (gotas sobre la raya amontonadas y sin dueño claro): con la rejilla, el hueco entre grupos y la cifra junto a cada casa, el dueño se ve. La animación corrige un error de exactitud de los carriles: el intermediario ya no recibe tus gotas antes de pagar; hacia delante, las gotas se apartan en cada tubo, y se liquidan del último tramo al primero; si falla, vuelven del centro a quien las mandó. Los textos de Tomás pasan de "lado" a "punta" y de "raya" a "tubo" (§6). La tía deja de ir cortada por el borde (`edge` ya no se usa) y va en la fila 1. Sustituye a §16.27 (dos carriles), §16.32 (gotas en fila en su carril) y a lo visual de §16.34. Detalle en el esquema §12.9.
