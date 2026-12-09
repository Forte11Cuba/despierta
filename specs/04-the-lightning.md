# Spec del capítulo 4: "El rayo"

> **Aprobada el 9 de diciembre de 2026** (borrador y revisión del 9 de diciembre de 2026). **Rehecha el mismo día por decisión de la persona** (§16.6 a §16.12): el jugador abre su propio canal, la factura de la tía primero no cabe, y la metáfora son **cubos de agua**. Desaparecen la apertura automática y la comisión de apertura de 1 500. La sección 16 queda como historial de decisiones.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion es `content/chapters/04-the-lightning/script.yaml`. Los textos citados son los del guion. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 3; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.

## 1. Resumen

Es la noche y el día siguientes al capítulo 3. El capítulo 3 cerró con la familia, que quiere mandar algo (*"por las vías de siempre tarda semanas y se queda un pedazo por el camino"*), el jugador contándoselo a Faro (*"Mi familia quiere mandarme algo, pero por donde siempre tarda y cobran. ¿Y con Bitcoin? ¿Hay que esperar un bloque cada vez?"*), y Faro: *"Para eso hay otro camino. Más rápido. Mañana."* Ese "mañana" llega con un problema que no espera.

1. **La tormenta.** Esa noche, en pleno apagón, **un rayo cae sobre el transformador del poste de la cuadra** (la portada del capítulo, ahora como escena). La descarga quema también **la turbina** (la bomba de agua) del jugador. Por la mañana: sin corriente y **sin agua**.
2. **La cuenta.** El transformador lo pondrá la eléctrica cuando pueda. Lo urgente es **rebobinar el motor de la turbina**. Tomás, el rebobinador, tiene cola: **rebobina hoy a quien pague antes**, y **en sats**: 8 000. El jugador tiene 10 000 en la cadena (los que Faro le mandó en el capítulo 3). Faro: por la cadena, **la comisión no depende del importe y hay que esperar un bloque**. La tía, que vive fuera de Cuba, quiere ayudar, pero por donde siempre tarda y cobran.
3. **En el taller de Tomás.** Rolando pagó por la cadena **con la comisión más baja**: *"Pendiente"*; Tomás espera. El jugador le cuenta a Faro lo de Rolando y le pregunta si conoce algo más rápido: Faro nombra **Lightning**, breve. Mercy paga con **LaChispa**: al momento. Tomás lo confirma y lo explica con **dos cubos unidos por un tubo** (minijuego 1) y con el barrio dibujado, **casas con cubos y tubos** (minijuego 2, "La ruta"). Le dice que **abra un canal con el nodo de Naranjita**: Tomás tiene uno con ese nodo.
4. **El canal y la tía.** Actualiza Naranjita a la 1.3 y **abre él mismo un canal** con sus 10 000: una transacción en la cadena, **comisión normal (200)**, canal de **9 800**, todo de su lado. Mientras espera el bloque, **le propone a su tía mandarlo por Lightning**. Un rato después el canal entra en el bloque siguiente; **el pago de Rolando, con la comisión más baja, sigue pendiente**. La tía ya tiene una wallet y unos sats e **insiste en pagar ella la turbina**, como prometió. El jugador le pasa una factura de 8 000 (*"De tu tía"*)… y **no llega**: *"No cabe: tu canal está lleno de tu lado."*
5. **Pagar para hacer hueco.** Escanea la factura de Tomás y paga **8 000, al momento**, sin comisión: hoy el nodo de Naranjita no cobra por pasar pagos (Naranjita lo dice: normalmente se paga una comisión pequeña). Su cubo: 1 800 para mandar, **hueco de 8 000**. La tía **vuelve a intentar la misma factura** (sigue valiendo) y **ahora sí llega**: 8 000 "para lo que haga falta". Cubo lleno otra vez: 9 800.
6. **Faro lo ordena:** qué es un canal (se paga la cadena una vez), por qué no cabía (**el cubo**: *"Lo lleno es lo que puedes mandar. Lo vacío, lo que puedes recibir. Y el cubo no crece."*), que el pago a Tomás **no está en ningún bloque** y la apertura sí, y **custodia frente a autocustodia** (a Mercy otro le guarda los sats).
7. **Cierre.** Al anochecer, la brigada pone el transformador, la turbina rebobinada arranca y **el agua sube al tanque**. A Rolando, su pago le entró en un bloque a media tarde. Gancho del capítulo 5: *"¿Y si un día no hay ni datos?"*

**Duración:** objetivo 15 minutos, máximo 16; la estimación, contada paso a paso, da unos 15:30–15:50 (§4).

**El mes se hereda** (`salto`). Solo cambia el indicador.

**Regla de ritmo:** la del Prólogo. Nada avanza solo por tiempo; los minijuegos no tienen cronómetro. Lo único que "llega solo" es de interfaz: el pago Lightning (≤ 1 s de animación). El bloque que confirma el canal llega con una viñeta ("Un rato después"), no con un temporizador.

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. "La ruta" es un dibujo de Tomás, no un tutorial. Naranjita › Ajustes › Acerca de y el manual cuentan que los sats no tienen valor real.

**Faro solo sabe lo que el jugador le cuenta.** Sí sabe lo que hizo Faro (los 1 000 + 9 000 sats del capítulo 3 y la promesa de "otro camino").

**El jugador abre su canal** (decidido el 9 de diciembre de 2026, sustituye a la apertura automática). Es una sola transacción en la cadena, con su comisión y su bloque. El cubo se ve en Naranjita, igual que en los minijuegos.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *pagar y recibir por Lightning, y entender por qué un pago encuentra o no encuentra ruta.*

Al terminar el capítulo, el jugador:

1. **Explica por qué la cadena no sirve para todo:** la comisión on-chain no depende del importe, sino del espacio que ocupa el pago en el bloque; y hay que esperar al menos un bloque, más si se paga poca comisión. *Se comprueba:* P1 y el contraste con Rolando.
2. **Explica qué es un canal:** sats que se bloquean una vez en la cadena para que dos se paguen muchas veces, al momento; el total del canal no cambia; abrir y cerrar sí van a la cadena (con comisión y un bloque). *Se comprueba:* minijuego 1, abrir su canal y P2.
3. **Explica qué es una ruta:** un pago puede pasar por varios canales; cada tramo necesita bastante del lado que manda; quien está en medio no puede quedarse el pago. *Se comprueba:* minijuego 2.
4. **Sabe por qué un pago puede no caber:** lo que tienes de tu lado es lo que puedes mandar; lo del otro lado, lo que puedes recibir (liquidez entrante). Con el canal lleno de tu lado no puedes recibir: primero hay que mandar (u otro canal con hueco). *Se comprueba:* minijuego 2 (nivel "recibir"), la factura que no cabe y P3.
5. **Crea una factura y paga una factura:** escribe el importe y una nota, la comparte, comprueba **el final** al pegarla, y al pagar mira el importe y la comisión antes de tocar Pagar. Una factura se paga una vez y caduca. *Se comprueba:* E4.
6. **Sabe que un pago Lightning no está en ningún bloque**, y que solo abrir y cerrar canales quedan en la cadena. *Se comprueba:* lo ve en Naranjita y lo dice (E5).
7. **Distingue custodia y autocustodia en Lightning:** en una wallet de custodia, otro te guarda los sats (más fácil, pero dependes de quien los guarda); en Naranjita, son tuyos y salen de tus 12 palabras. *Se comprueba:* P5. Pregunta 4 del diagnóstico en la prueba final.

**Fuera del alcance:** cerrar canales en Naranjita, rebalanceo, pagos divididos, comisiones de ruta en "La ruta" (se dice que existen), el nivel "elegir ruta" (recortado por tiempo) y el modo constructor; "La caja con secreto" (HTLC); enviar on-chain (capítulo 8); Cashu y pagos sin conexión (capítulo 5). Ningún precio de bitcoin ni promesa de ganancias.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 4 |
|---|---|
| `player` | Respuestas en los chats y pensamientos. Nunca se dibuja. |
| `guide` | **Faro**, en Susurro: E2, E3 (nombra Lightning) y E5. |
| `system` | Narración de viñetas; voces con raya (*"Tomás: —…"*). Con `from`, los vecinos y la familia en TeVeoTodus. |

**Tomás** (nuevo, guía local): rebobina motores en su taller del barrio. Cobra en sats desde que el efectivo no aparece y TuZona se cae; usa Lightning a diario y **tiene canal con el nodo de Naranjita**. Práctico, cobra antes porque "ya me dejaron colgado una vez". No se le ve la cara. **Seña:** rollo de alambre de cobre (avatar) y dedos manchados de barniz (mano). Habla en viñetas, en el grupo del barrio y en los minijuegos: no hace falta añadirlo al canon.

**Vecinos** (por su seña): **Rolando** también tiene la turbina quemada y paga por la cadena **con la comisión más baja** (su taza de peltre; manga de cuadros); **Mercy** trae a rebobinar el motor de su ventilador y paga con LaChispa (jaba de malla; uñas pintadas); **Mayra** avisa en el grupo y sale como casa en "La ruta". **La tía** (chat *Familia*) vive fuera de Cuba, sin decir dónde. No sabe nada de Bitcoin; es el jugador quien se lo propone. No sale en imágenes.

### Apps

| App | Estado | Qué hace |
|---|---|---|
| Susurro | Instalada (heredada) | E2, E3 y E5. |
| TeVeoTodus | Instalada | Grupo del barrio (E1), *Familia* (E2 y E4). |
| Apklisto | Instalada | E4: actualizar Naranjita a 1.3. |
| **Naranjita** | **1.2**, 10 000 sats en la cadena, copia comprobada | E4: **1.3**: abrir canal, el cubo, factura, recibir, pagar escaneando. |
| Cámara de Naranjita | Nueva (dentro de Naranjita) | E4: escanear la factura de Tomás. |
| TuZona, Ajustes | Instaladas | Sin uso. |

**LaChispa** se nombra (es una app real) pero **no se muestra** ni se dice cómo funciona por dentro: solo que a Mercy otro le guarda los sats (custodia, en general). Su logo o diseño no salen mientras no se compruebe su licencia y su política de marca.

## 4. Flujo completo

```
E1 La tormenta (03-twelve-words/IMG-006) → la mañana sin agua (IMG-001) → grupo del barrio: Tomás, 8 000, se paga antes
E2 Susurro: por qué no por la cadena (P1) → la tía quiere ayudar → "ve al taller y mira cómo le pagan"
E3 Taller (IMG-002): Rolando, comisión baja, pendiente → Susurro: "¿algo más rápido?", Faro: Lightning → Mercy con LaChispa, al momento → minijuego 1 "Dos cubos" → minijuego 2 "La ruta" → "abre un canal con el nodo de Naranjita"
E4 Naranjita 1.3: actualizar → abrir canal (10 000, comisión normal 200 → 9 800) → propuesta a la tía → un rato después: el canal entra en un bloque, Rolando sigue pendiente → la tía quiere pagar la turbina: factura de 8 000, no cabe → pagar a Tomás 8 000 (hueco de 8 000) → la tía reintenta la misma factura: llega
E5 Susurro: Faro ordena: canal (P2), sin vuelta atrás, por qué no cabía (P3) y el cubo, ningún bloque (lo ve en Naranjita), custodia (P5), gancho
E6 Cierre (IMG-003) → "Fin del capítulo 4" → portada del capítulo 5 (IMG-004)
```

Duración, contada paso a paso (toques y escritura incluidos): E1 1:20 · E2 1:25 · E3 0:45 + Faro 0:25 · minijuego 1 1:40 · minijuego 2 2:35 · **E4 4:25** (actualizar y abrir canal 1:00 · propuesta a la tía 0:35 · "un rato después" 0:25 · factura que no cabe 1:25 · pago a Tomás 0:40 · la tía reintenta 0:20) · E5 2:15 · E6 0:40. **Total ≈ 15:30–15:50.**

**Recortado para caber:** el nivel 3 de "La ruta" (elegir ruta, **pasa a un capítulo posterior**), la pregunta 4 (ahora la ve en Naranjita y la dice el jugador), la segunda factura (la tía reintenta la misma), el comentario de Rolando tras el pago a Tomás y el callback del café en E2. **Si las pruebas pasan de 16:** quitar `s1-manana` (IMG-001). **No se recortan:** los tres pagos del taller, abrir el canal, la factura que no cabe, el pago a Tomás, el nivel "recibir" y el resumen del cubo.

No hay derrota ni bucle. Los minijuegos no se pierden.

### 4.1 E1 — La tormenta

1. **Viñeta `03-twelve-words/IMG-006`**: *"Esa noche, otra vez sin corriente. Y una tormenta."* · *"Un trueno que tumba el sueño. Y un chispazo en el poste de la esquina."* · *"Y en el patio, un olor a quemado."*
2. **Viñeta IMG-001**: *"Por la mañana, la pila seca. La turbina, negra. Ni corriente ni agua."* (Los cubos vacíos de la imagen anuncian la metáfora.)
3. **Pantalla de inicio** (8:10, 41 %). Grupo del barrio: Rolando, Mayra, Mercy y Tomás (*"Hoy rebobino a quien pague antes. En sats: 8 000 la turbina. Ya me dejaron colgado una vez."*), Mayra (*"Yo que ustedes, corría."*).
4. Pensamiento: *"8 000. Tengo 10 000 en Naranjita. Pero en la cadena."* Objetivo: **Paga el rebobinado de tu turbina**.

> **El precio en sats** de un servicio no es un precio de bitcoin. El juego sigue sin dar ninguno.

### 4.2 E2 — Faro: por qué no por la cadena

Susurro (8:20, 39 %). El jugador escribe primero: el rayo (*"Sin corriente, y casi sin datos toda la noche."*), la turbina, Tomás y los 8 000; *"Tengo 10 000 en la cadena."* → **P1**. Faro: la comisión depende del espacio que ocupa el pago, no del importe; hay que esperar un bloque, *"o más si pagaste poco"*. La tía escribe (*Familia*) y repite el mensaje del capítulo 3. El jugador se lo cuenta a Faro (sin el callback del café, recortado): *"Ayer te dije que había otro camino."* · *"Ve al taller y mira cómo le pagan los demás."* Objetivo: **Lleva la turbina al taller de Tomás**.

> **Exactitud:** la comisión on-chain se paga por tamaño (sat/vB), no por importe; el tiempo hasta el primer bloque depende de la comisión y de lo llena que va la cadena.

### 4.3 E3 — En el taller de Tomás

**Viñeta IMG-002.**
1. *"Tomás: —Las rebobino por orden de pago. Pago primero, y empiezo."* · *"Rolando: —Lo mío lo mandé por la cadena. Pone «Pendiente»."* · *"Rolando: —Puse la comisión más baja, para ahorrar."* · *"Tomás: —Pendiente no es pagado. Tu turbina espera."* · pensamiento: *"Así no. Le pregunto a Faro."*
2. **Susurro** (decidido: quien nombra Lightning primero es Faro, y solo sabe lo que le cuentan): *"Estoy en el taller. Rolando le pagó a Tomás por la cadena y le sale «Pendiente». Tomás no empieza hasta ver el pago."* · *"¿Conoces una forma más rápida de pagar?"* · Faro: *"Sí: Lightning. Pagos al momento, por encima de la cadena."* · *"Si Tomás cobra en sats, a lo mejor ya lo usa. Pregúntale."*
3. **Viñeta IMG-002:** *"Mercy: —Lo del ventilador, con LaChispa. Ya está."* · *"Tomás: —Llegó. Al momento. Va primero."* · *"—¿Eso fue por Lightning?"* · *"Tomás: —Eso. Es otro camino, encima de la cadena."* · la tía · *"Tomás: —Si se hace una wallet con Lightning, sí."* · *"—Siéntate. Mientras Rolando espera, te lo enseño con dos cubos."*
4. → **Minijuego 1** (§5) → **Minijuego 2** (§6).
5. **Viñeta IMG-002:** *"Tomás: —Actualiza tu Naranjita. La nueva trae Lightning."* · *"—Abre un canal con el nodo de Naranjita. Yo tengo uno con él: tu pago me llega por ahí."* · *"—Y para cobrar, haces una factura: dice cuánto y a quién. Sirve una vez."* Objetivo: **Abre un canal en Naranjita**.

## 5. Minijuego 1: "Dos cubos"

**Qué enseña:** un canal; lo de cada lado; que pagar solo pasa agua de un cubo al otro y el total no cambia; que no se puede pasar más de lo que hay en tu cubo; que **para recibir hace falta hueco**; que abrir y cerrar pasan por la cadena.

**Plano "mesa":** el banco de Tomás (IMG-005), cenital. **Dos cubos iguales unidos por un tubo**, uno delante de cada uno; el agua (naranja) la dibuja y anima el motor. Una **libreta** (`kit/libreta-tomas`) hace de "la cadena". Manos del jugador según su género; las de Tomás, con barniz.

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Tomás | *"—Un canal es esto: dos cubos unidos por un tubo. El tuyo y el mío."* · *"—Para abrirlo, llenas tu cubo. Eso se apunta en la cadena, una vez."* |
| 2 | **Abrir** | El jugador vierte 10 litros en su cubo. Libreta: *"Abrir canal: 10"*. |
| 3 | **Pasar 3** | Tú 7 · Tomás 3. *"—¿Lo apuntamos en la cadena?"* · *"—No. Solo lo sabemos tú y yo. Y es al momento."* |
| 4 | **Pasar 2** | Tú 5 · Tomás 5. *"—¿Cuánta agua hay en los dos cubos, sumando?"* 10 ✔ · 8 · 15. Falla: *"—La misma que echaste: 10. Solo cambia de cubo."* |
| 5 | **Pasar 6** | No se puede: *"—En tu cubo quedan 5. No me puedes pasar 6."* |
| 6 | Tomás te pasa 4 | Tú 9 · Tomás 1. *"—Para que te llegue agua, tiene que haber hueco en tu cubo. Lleno, no cabe nada."* |
| 7 | **Cerrar** | *"—Si un día lo cerramos, cada uno se lleva su agua. Eso también va a la cadena."* Libreta: *"Cerrar canal: 9 y 1"*. |
| 8 | Fin | *"—Dos líneas en la cadena. Y en medio, todos los pagos que quieras."* |

- "Litros", nunca sats. **Duración:** 1:30–1:40. **Versión mínima:** sin el paso 6 y sin animar el agua.

## 6. Minijuego 2: "La ruta"

**Qué enseña:** que un pago puede cruzar varios canales; que cada tramo necesita bastante del lado que manda; que para recibir hace falta hueco, y que mandar lo crea.

**Plano "el plano":** Tomás dibuja el barrio a bolígrafo; las casas, con la seña de cada vecino; cada calle, **un tubo con un cubo en cada punta**. Lo dibuja todo el motor. Se toca casa a casa; la ruta que funciona se ilumina en naranja.

**Sin comisiones de ruta** (decidido el 9 de diciembre de 2026): el agua que mandas es la que llega. Al terminar, Tomás: *"—En el dibujo nadie cobra por pasar. En la calle de verdad, quien pasa un pago suele cobrar una comisión pequeña."*

| Nivel | Concepto | Qué hay | Qué hace el jugador | Qué pasa |
|---|---|---|---|---|
| 1 | Canal directo | Tú y Tomás: 6 de tu lado, 4 del suyo | Pagar 3 a Tomás | *"—Como los cubos."* (Antes: *"—Cada casa con canales es un nodo. En Lightning, un nodo es quien tiene canales y pasa pagos."*) |
| 2 | Un salto | Sin canal con Mayra; Tomás sí | Pagar 3 a Mayra por Tomás | *"—Pasó por mi casa. Tus 3 llegaron a Mayra."* · *"—Quien está en medio no puede quedarse tu agua: o la pasa, o vuelve a ti."* |
| R | Recibir | La tía, en el borde, con canal al nodo de Naranjita (10 de su lado). Tu canal con el nodo: **lleno de tu lado** (6 · 0). El nodo, con canal a Tomás (6 de su lado) | Recibir 5 de la tía → falla. Pagar 5 a Tomás por el nodo → recibir otra vez | *"—Tu cubo está lleno. Ahí no cabe nada."* · *"—Manda tú primero. Págame 5 por el nodo, y te queda hueco."* · *"—Ahora sí. Lo que mandaste hizo sitio para lo que te llega."* Es lo que le pasará con la tía en E4. |

- Fallar no castiga: el tramo que no aguanta se marca en gris, el agua vuelve y se vuelve a intentar.
- **Exactitud:** "no puede quedarse tu agua" simplifica los pagos con candado (HTLC). La tía con canal directo al nodo también simplifica (en la realidad pasaría por más nodos). Lo cuenta el manual.
- **Recortado:** el nivel 3 (elegir entre dos rutas): **pasa a un capítulo posterior**. **Duración:** 2:30–2:40.
- **Pistas:** *"Toca tu casa y después la de quien cobra."* · *"No tienes canal con Mayra. ¿Quién sí lo tiene?"* · *"Para recibir, mira si hay hueco en tu cubo."*

## 7. Naranjita 1.3: Lightning

### 7.1 Actualizar

Banner de Apklisto: *"Naranjita: actualización disponible."* Novedades: *"Lightning: abre un canal y paga al momento."* Actualizar no borra nada.

### 7.2 Pantallas nuevas (motor; detalle en el esquema §2.5)

1. **Inicio:** **En la cadena** y **Lightning**, este como **un cubo**: el agua (naranja) es *"Puedes enviar"*; lo vacío, *"Puedes recibir"* y, en pequeño, *"(lo tiene el nodo de Naranjita)"*. El cubo no cambia de tamaño; el agua sube y baja al cobrar y pagar.
2. **Abrir canal:** con el nodo de Naranjita; el jugador escribe el importe (autocompletado: *10 000*); **comisión de la cadena** Baja · Normal · Alta. Movimiento **Abrir canal · Pendiente** hasta el bloque siguiente.
3. **Recibir › Por Lightning:** el cubo pequeño arriba, con *"Puedes recibir"* a la vista; importe y nota (los escribe el jugador, con autocompletado) → **Crear factura** → QR, `lnbcrt…` en grupos, **Copiar**, *"Caduca en 1 hora."*
4. **Factura que no cabe:** estado *"Sin cobrar"* y debajo *"No cabe: tu canal está lleno de tu lado."* Sigue valiendo hasta que caduca. Sin aviso propio al crearla (decidido: el cubo lleno ya se ve; el manual dice que las wallets reales suelen avisar antes).
5. **Pagar:** Escanear o Pegar → **Resumen** (importe, nota, comisión; con comisión 0, debajo: *"Hoy, el nodo de Naranjita no cobra por pasar tus pagos. Normalmente se paga una comisión pequeña."*) → **Pagar** → *"Pagado"*.
6. **Detalle de un pago Lightning:** *"Lightning: este pago no está en ningún bloque."* **Abrir canal**, en cambio, *"En el bloque N"*.
7. **Ajustes:** Canales (el cubo, solo lectura) y *"Tus 12 palabras recuperan también tu saldo de Lightning."* (§7.5).

### 7.3 Flujo de E4 y cifras

1. **Actualizar** (9:30, 34 %). Pensamiento: *"Equipo Naranjita, como siempre. Y ahora con un rayito."*
2. **Abrir canal:** importe **10 000** (todo lo de la cadena), comisión **normal: 200** (baja 100: *"Como Rolando. Mejor la normal."*; alta 600: *"Tampoco hace falta pagar de más."*). Canal: **9 800**, todo de su lado. Pendiente. Pensamiento: *"Los 10 000 de Faro, por la cadena una vez más. A esperar un bloque. Mientras, mi tía."* Con otro importe: *"Todo: los 10 000."*
3. **La propuesta a la tía** (*Familia*): *"Tía, ¿y si me lo mandas en Bitcoin? Por Lightning llega en un segundo."* · tía: *"¿Bitcoin? ¿Eso no es lo de las estafas?"* · *"Las estafas te prometen ganar. Esto no promete nada: es para mandar."* · *"Bájate una wallet con Lightning de la tienda oficial de tu teléfono, y mira quién la publica. Compras unos sats y pagas la factura que te mando."* · *"Si te da unas palabras para guardar, en papel. No se las des a nadie. Ni a mí."* · tía: *"Déjame ver. Te aviso."* El juego no recomienda ninguna app ni casa de cambio de fuera.
4. **Un rato después** (viñeta IMG-002, línea `block`): el canal entra en el bloque. *"Rolando: —Lo mío, todavía pendiente."* · *"—Mira: mi canal ya entró en un bloque. Puse la comisión normal."* · *"Rolando: —Y yo, la más baja. Lo barato sale caro."*
5. **La factura** (10:10). Tía: *"Ya la tengo. Me ayudó una compañera, y compré unos sats."* · *"Lo de la turbina lo pago yo, que te lo prometí. ¿Qué te pago?"* Pensamiento (el motivo de pedírselo antes de pagar él): *"Si llega al momento, le pago a Tomás igual de rápido. Y los de Faro se quedan."* → el jugador escribe 8 000 y *"De tu tía"* (la nota sirve para los dos intentos) → Copiar → pega en *Familia* y **comprueba el final** (*"¿Termina igual que en Naranjita? Hay programas que cambian lo que copias."*) → Enviar · *"Lo pegas en tu wallet, miras que diga 8 000 y pagas."*
6. **No cabe:** tía: *"Me dice que no se pudo. Que no encontró camino."* Naranjita: la factura *"Sin cobrar"*, *"No cabe: tu canal está lleno de tu lado."* Pensamientos: *"El cubo, lleno: puedo mandar 9 800 y recibir cero. Lo que dijo Tomás."* · *"Pues primero pago yo a Tomás, y hago hueco."*
7. **Pagar a Tomás:** viñeta (*"—Tomás, te pago yo, por mi canal."* · *"Tomás: —Pues aquí tienes mi factura."*, el QR en su pantalla) → Escanear → Resumen: 8 000 · Rebobinar turbina · Comisión 0 (y la nota del nodo) → *"8 000, lo que dijo. Comisión: cero, hoy."* → Pagar → *"Pagado, en un segundo. Y ahora el cubo tiene hueco: 8 000."* Viñeta: *"Tomás: —Llegó. Tu turbina va detrás del ventilador de Mercy."*
8. **La tía reintenta la misma factura** (sigue valiendo: no se cobró y caduca en una hora): *"Tía, la turbina ya la pagué yo. Prueba otra vez con la misma factura: lo tuyo, para lo que haga falta."* → **llega**: *"Recibidos 8 000 sats por Lightning"* · tía: *"¿Ya? Si ni he soltado el teléfono. Que vuelva el agua, mi niño / mi niña / mi cielo."*

**Cifras paso a paso:**

| Paso | En la cadena | Canal (cubo de 9 800): puedes enviar · puedes recibir |
|---|---|---|
| Antes | 10 000 | sin canal |
| Abrir canal (comisión 200) | 0 | 9 800 · 0 (pendiente) |
| Entra en un bloque | 0 | 9 800 · 0 |
| Factura de la tía (8 000) | 0 | no cabe: 9 800 · 0 |
| Pago a Tomás (8 000, comisión 0) | 0 | 1 800 · 8 000 |
| La tía reintenta (8 000) | 0 | 9 800 · 0 |

**Final:** en la cadena, 0; en Lightning, **9 800**.

> **# REVISAR cap. 5:** la spec del capítulo 5 hereda "unos 5 500 sats en Lightning y 10 000 en la cadena". Con este cambio hereda **9 800 en Lightning y 0 en la cadena**, y un canal **lleno de su lado** (no puede recibir sin mandar antes). Lo ajusta el director con el capítulo 5.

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

Susurro (10:30, 30 %). El jugador escribe primero: *"Abrí un canal con el nodo de Naranjita, con tus 10 000. Entró en el bloque siguiente."* · *"Mi tía me quiso mandar 8 000 y no cabían. Pagué yo a Tomás, y entonces sí llegaron."* · *"Mercy pagó con LaChispa, al momento. Rolando sigue esperando."*

1. Faro: *"Eso es Lightning: una red de canales encima de la cadena."* → **P2** → *"Hoy esperaste un bloque igual, para abrir. Pero solo una vez: lo de tu tía y lo que venga ya no espera."* (que no parezca que Lightning no ahorra nada).
2. *"Una cosa: un pago por Lightning no tiene vuelta atrás."* · *"Pagar antes, solo a quien conoces."*
3. **P3** → **el cubo:** *"Piensa en tu canal como un cubo."* · *"Lo lleno es lo que puedes mandar. Lo vacío, lo que puedes recibir."* · *"Y el cubo no crece. Lo que mandas hace sitio para lo que te llega."*
4. *"Busca el pago a Tomás. ¿En qué bloque está?"* → Naranjita, Detalle → *"En ninguno. El de abrir el canal, sí."* · Faro: *"Eso: lo de dentro del canal no va en ningún bloque. La cadena solo ve abrir y cerrar."* (Antes P4, recortada a esto.)
5. **P5** → *"A eso se le llama custodia: otro guarda tus sats. Más fácil, sí."* · *"Pero si quien te los guarda cierra, o te bloquea la cuenta, tus sats se quedan dentro."* · *"Los tuyos salen de tus 12 palabras. Cada quien elige. Pero que sepa lo que elige."* (Redacción genérica: no se afirma cómo funciona LaChispa por dentro.)
6. *"Hoy pagaste sin esperar un bloque. Pero anoche no había corriente, y casi tampoco datos."* · *"¿Y si un día no hay ni datos?"*

### 8.1 E6 — Cierre

**Viñeta IMG-003:** *"Al anochecer, Tomás trae la turbina. Y llega la brigada: hoy hubo suerte."* · *"La cuadra se enciende. La turbina arranca. El agua sube al tanque."* · *"Rolando, desde la cerca: —La mía también. Mi pago entró en un bloque a media tarde."* · pensamiento: *"El tanque, lleno. Y mi cubo, también: para mandar."* → **"Fin del capítulo 4"** → portada del capítulo 5 (IMG-004), *"Capítulo 5: El apagón"*.

## 9. Preguntas de Faro (comprobación dentro de la historia)

Sin escena `quiz` ni `questions.yaml`. Decisiones en el chat, sin nota.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E2 | *"¿Y cómo se los mandarías?"* | Por la cadena no me conviene: la comisión no baja aunque el pago sea pequeño, y hay que esperar un bloque ✔ · Por la cadena: es al momento y no cuesta nada · Por TuZona | *"Por la cadena cuesta y tarda: comisión y, como poco, un bloque."* |
| P2 | E5 | *"Dime con tus palabras: ¿qué es un canal?"* | Sats que se bloquean una vez en la cadena para que dos se paguen muchas veces, al momento ✔ · Una cuenta en el banco de Naranjita · Una transacción que va más rápido por la cadena | *"No es un banco ni un atajo de la cadena. Se abre una vez en la cadena y dentro se paga muchas veces."* |
| P3 | E5 | *"¿Y por qué no te cabía lo de tu tía la primera vez?"* | Mi canal estaba lleno de mi lado: no había hueco para recibir ✔ · Porque Lightning no sirve para recibir de fuera · Porque mi tía no tenía sats | *"Sí sirve / Los tenía: te llegó la segunda vez."* · *"Faltaba hueco en tu canal: estaba lleno de tu lado."* |
| P5 | E5 | *"¿Y los sats de Mercy, quién los tiene?"* | Quien le da el servicio de LaChispa. Se los guarda ✔ · Mercy, con sus 12 palabras · Nadie: están en la cadena | *"Se los guarda quien le da el servicio de LaChispa. No salen de sus 12 palabras."* |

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

Reglas de siempre (las del capítulo 3). Numeración propia del capítulo. **El rayo** solo sale en la portada reutilizada, naranja a propósito.

| Id | Escena | Estado tras el cambio a cubos |
|---|---|---|
| `03-twelve-words/IMG-006` | E1 · la tormenta | Hecha. Vale. |
| IMG-001 *(prescindible)* | E1 · la mañana sin agua | Hecha. Vale (sus cubos vacíos anuncian la metáfora). |
| IMG-002 | E3 y E4 · el taller de Tomás | Hecha. Vale: también para "Un rato después" y para el QR de Tomás. |
| IMG-003 | E6 · vuelve el agua | Hecha. Vale. |
| IMG-004 | E6 · portada del capítulo 5 | Hecha. Vale. |
| IMG-005 *(kit)* | Minijuego 1 · banco de Tomás | Hecha. Vale como fondo de los dos cubos. |
| Kit: `canuto`, `frijol-1/2/3`, `alambre` | Minijuegos (antes) | **Ya no se usan** (los cubos, el tubo y el agua los dibuja el motor). No se borran. |
| Kit: `libreta-tomas`, `hands-tomas-*`, `sign-tomas` | Minijuegos y chats | Se usan. |

**Lo que dibuja el motor:** los cubos, el tubo y el agua (minijuegos y Naranjita), el plano de "La ruta", los contadores, lo escrito en la libreta, las pantallas de Naranjita 1.3, el QR, el rayito. Ninguna imagen nueva hace falta para este cambio.

## 13. Cambios necesarios en el esquema

Todo en `content/schema/script.md` (§2.5, §6, §12.8, §12.9 y "Capítulo 4" en las reglas). **Pendiente en `lint-content`.**

1. **Bloque `naranjita` 1.3:** `lightning: {peer, no_room, fee_note}` y `fallback` (1.2 con 10 000 y `verified`). Sin apertura automática ni `open_fee`.
2. **Acciones:** `{open_channel: {suggest: {amount}, fees: {low, normal, high}, expect, thoughts}}`, `{create_invoice: {suggest: {amount, note}, other_amount}}` (el jugador escribe, con autocompletado), `scan`, `pay_invoice`, `ln_details`; `paste` de una factura en una conversación de `from`.
3. **Líneas:** `receive_ln`, `receive_ln_fail` (la factura que no cabe), `invoice: {amount, note, from, fee, screen}`; `block` confirma la apertura del canal y vale en una viñeta.
4. **El cubo** en Naranjita (motor).
5. **Minijuegos** `type: channel` (dos cubos) y `type: route` (cubos y tubos; `water`, sin comisiones en este capítulo; nivel `receive` con `make_room` y `retry`).

## 14. Criterios de aceptación

- [ ] Unos 15–16 minutos para una persona a ritmo normal; nada avanza por tiempo.
- [ ] El rayo solo sale en la portada reutilizada; en el resto, el naranja marca lo que es Bitcoin (el agua de los cubos, la ruta que funciona).
- [ ] Se ven tres formas de pagar: la cadena (Rolando, comisión baja, pendiente), LaChispa (custodia, al momento) y Naranjita por su canal (autocustodia, al momento).
- [ ] El jugador abre su canal con una comisión de cadena y espera un bloque; su canal entra antes que el pago de Rolando.
- [ ] La factura de la tía no cabe; tras pagar a Tomás, la tía reintenta la misma y sí cabe.
- [ ] El pago a Tomás no tiene bloque; la apertura del canal, sí.
- [ ] Al pegar la factura se comprueba el final; Faro dice que un pago Lightning no tiene vuelta atrás.
- [ ] Quien nombra Lightning primero es Faro (E3); nadie dice cómo se entra en LaChispa ni cómo funciona por dentro.
- [ ] El Resumen muestra importe y comisión antes de Pagar; con comisión 0, se dice que normalmente se paga.
- [ ] Dos cubos: el total no cambia; no se puede pasar más de lo que hay en tu cubo.
- [ ] La ruta: niveles 1, 2 y "recibir"; sin comisiones, y se dice que en la realidad existen.
- [ ] LaChispa se nombra y no se muestra.
- [ ] Faro solo sabe lo que le cuentan; nadie nombra el juego ni el Simulador.
- [ ] Ningún precio de bitcoin; el precio del arreglo va en sats.
- [ ] Todo texto con género tiene `m`, `f` y `n`.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

## 15. Ganchos para capítulos futuros

- **Capítulo 5 (El apagón):** *"¿Y si un día no hay ni datos?"* La custodia prepara la mint que desaparece. Hereda un canal de 9 800 lleno de su lado (# REVISAR cap. 5, §7.3).
- **Capítulo 6 (La plaza):** dónde cambiar sats por pesos.
- **Capítulo 7 (Los Agentes):** facturas falsas y "comprueba el importe antes de pagar".
- **Capítulo 8 (La fortaleza):** comisiones on-chain y mempool en detalle; Rolando y su comisión baja pueden volver.
- **"La ruta", niveles 3–6 y 8–10:** elegir ruta, comisiones, canales que se gastan, pagos divididos, nodo caído, rebalanceo y modo constructor.
- **Glosario (propuesta, no se añade sin decisión):** *factura*, *canal*, *nodo*, *custodia*.

## 16. Decisiones

**Decidido (9 de diciembre de 2026, con la aprobación):**
1. **Lo que se rompe:** el rayo quema el transformador (de fondo) y la turbina del jugador (lo urgente).
2. **El agua vuelve esa misma tarde.**
3. **La tía vive fuera de Cuba,** sin decir dónde. No sabe nada de Bitcoin; es el jugador quien se lo propone y le explica lo justo.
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
17. **Se mantienen:** "No cabe" como estado de la factura tras el fallo (el cubo lleno se ve al crearla; el manual dice que las wallets reales suelen avisar antes); comisiones de cadena 100/200/600; los recortes de "elegir ruta" (a un capítulo posterior) y de la pregunta 4; lo de quien sobre todo recibe, solo en el manual.
