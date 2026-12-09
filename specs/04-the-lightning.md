# Spec del capítulo 4: "El rayo"

> **Aprobada el 9 de diciembre de 2026** (borrador y revisión del 9 de diciembre de 2026). La sección 16 queda como historial de decisiones.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/04-the-lightning/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 3; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.

## 1. Resumen

Es la noche y el día siguientes al capítulo 3. El capítulo 3 cerró con la familia, que quiere mandar algo y no tiene cómo (*"por las vías de siempre tarda semanas y se queda un pedazo por el camino"*), el jugador preguntándose si con Bitcoin habría que esperar un bloque, y Faro: *"Para eso hay otro camino. Más rápido. Mañana."* Ese "mañana" llega con un problema que no espera.

1. **La tormenta.** Esa noche, en pleno apagón, **un rayo cae sobre el transformador del poste de la cuadra** (es la portada del capítulo, ahora como escena). La descarga quema también **la turbina** (la bomba de agua) del jugador. Por la mañana: sin corriente en la cuadra y **sin agua** en casa (decidido el 9 de diciembre de 2026).
2. **La cuenta.** El transformador lo pondrá la eléctrica cuando pueda: el apagón queda de fondo. Lo urgente es **rebobinar el motor de la turbina**, para que cuando vuelva la corriente suba el agua. Tomás, el rebobinador, lo hace en el día, pero el rayo quemó media cuadra y tiene cola: **rebobina hoy a quien pague antes**, y **en sats**: 8 000. El jugador tiene 10 000 sats en la cadena. Se lo cuenta a Faro. Faro: por la cadena, **la comisión es la misma para un pago chico que para uno grande, y hay que esperar al menos un bloque**; y Tomás no empieza hasta ver el pago. La tía, que vive fuera de Cuba, quiere ayudar, pero no tiene cómo mandar nada.
3. **En el taller de Tomás.** El jugador lleva la turbina. Rolando trae la suya y paga por la cadena: *"Pendiente"*, y la comisión le comió un pedazo; Tomás espera. Mercy trae el ventilador y paga con **LaChispa**: al momento. El jugador pregunta cómo; Tomás lo nombra: **Lightning**. Tomás lo explica en su banco de trabajo con frijoles: **minijuego 1, "Canales con frijoles"**. Después dibuja el barrio a bolígrafo y le enseña por dónde le llegará la remesa de la tía: **minijuego 2, "La ruta"** (niveles 1, 2, 3 y "recibir").
4. **Naranjita 1.3: Lightning.** La actualiza desde Apklisto. **Le propone a su tía mandarlo en Bitcoin por Lightning** y le explica lo justo (una wallet con Lightning de la tienda oficial, comprar unos sats, pagar la factura, y que sus 12 palabras no se las dé a nadie). Crea una **factura** por Lightning, se la manda y **recibe la remesa al momento**; la primera vez, Naranjita **abre un canal** y cobra una comisión (liquidez entrante). Después **escanea la factura de Tomás y paga su parte**: *"Pagado"*, en un segundo. Tomás da la señal a la brigada. El pago de Rolando sigue pendiente.
5. **Faro lo ordena:** qué es un canal, por qué un pago de Lightning **no va en ningún bloque**, qué es una ruta, por qué la primera vez cuesta recibir, y la diferencia entre **Naranjita (autocustodia) y LaChispa (custodia)**: los sats de Mercy los guarda un servidor.
6. **Cierre.** Al anochecer, la brigada pone el transformador (hoy hubo suerte) y la cuadra se enciende; la turbina rebobinada arranca y **el agua sube al tanque**. A Rolando le confirmó a media tarde. Gancho del capítulo 5: *"¿Y si un día no hay ni datos?"*

**Duración:** objetivo 15 minutos; la estimación da unos 15:45–16:45 (ver §4), como el capítulo 2.

**El mes se hereda** (`salto`). Solo cambia el indicador.

**Regla de ritmo:** la del Prólogo. Nada avanza solo por tiempo; los minijuegos no tienen cronómetro. Lo único que "llega solo" es de interfaz: el pago Lightning, que tarda un instante (≤ 1 s de animación).

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. "La ruta" es un dibujo de Tomás, no un tutorial. Naranjita › Ajustes › Acerca de y el manual cuentan que los sats no tienen valor real.

**Faro solo sabe lo que el jugador le cuenta.** No sabe nada del rayo, de la turbina, de Tomás ni de la remesa hasta que se lo dicen. Sí sabe lo que hizo Faro (los 1 000 + 9 000 sats del capítulo 3 y la promesa de "otro camino").

**Al alumno no se le pide abrir canales.** Naranjita los abre sola cuando hace falta, como las wallets Lightning de autocustodia para móvil. Los canales se entienden con frijoles y en el plano, no se gestionan.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *pagar y recibir por Lightning, y entender por qué un pago encuentra o no encuentra ruta.*

Al terminar el capítulo, el jugador:

1. **Explica por qué la cadena no sirve para todo:** cada pago on-chain paga una comisión que no depende del importe, sino del espacio que ocupa en el bloque, y hay que esperar al menos un bloque; para pagos pequeños y urgentes, sale caro y lento. *Se comprueba:* P1 (sección 9).
2. **Explica qué es un canal:** dos personas bloquean sats en la cadena una vez y después se pagan entre ellas muchas veces, al momento, moviendo el saldo de un lado al otro; el total del canal no cambia. Abrir y cerrar el canal sí van a la cadena. *Se comprueba:* minijuego 1 y P2.
3. **Explica qué es una ruta:** un pago puede pasar por varios canales; cada tramo necesita saldo suficiente del lado que paga, y cada intermediario puede cobrar una comisión pequeña. Los intermediarios no pueden quedarse el pago. *Se comprueba:* minijuego 2 (niveles 1–3).
4. **Sabe por qué recibir puede costar la primera vez:** para recibir hace falta saldo del otro lado del canal (liquidez entrante); si no hay, la wallet abre un canal y cobra por ello. *Se comprueba:* minijuego 2 (nivel "recibir") y P3.
5. **Crea una factura y paga una factura:** pone el importe y una nota, la comparte, y al pagar comprueba el importe y la comisión antes de tocar Pagar. Una factura se paga una vez y caduca. *Se comprueba:* sección 7 (recibir la remesa y pagar a Tomás).
6. **Sabe que un pago Lightning no está en ningún bloque**, y que por eso es inmediato y más privado; solo abrir y cerrar canales quedan en la cadena. *Se comprueba:* lo ve en Naranjita (sección 7.4) y acierta P4.
7. **Distingue custodia y autocustodia en Lightning:** en LaChispa, los sats los guarda un servidor (más fácil, pero dependes de él); en Naranjita, son tuyos y salen de tus 12 palabras. *Se comprueba:* P5. Pregunta 4 del diagnóstico en la prueba final.

**Fuera del alcance:** abrir y cerrar canales a mano, rebalanceo, pagos divididos y el modo constructor ("La ruta", niveles 4–6 y 8–10: capítulos posteriores o modo libre); "La caja con secreto" (HTLC: basta una frase en "La ruta" y el manual); enviar on-chain (capítulo 8); Cashu y pagos sin conexión (capítulo 5). Ningún precio de bitcoin ni promesa de ganancias.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 4 |
|---|---|
| `player` | Respuestas en los chats y pensamientos. Nunca se dibuja. |
| `guide` | **Faro**, en Susurro: E2 y E5. |
| `system` | Narración de viñetas; voces con raya (*"Tomás: —…"*). Con `from`, los vecinos y la familia en TeVeoTodus. |

**Tomás** (nuevo, guía local): rebobina motores en su taller del barrio: turbinas, ventiladores, lo que el rayo queme. Cobra en sats desde que el efectivo no aparece y TuZona se cae; usa Lightning a diario y lo explica con lo que tiene en el banco de trabajo. Práctico, cobra antes porque "ya me dejaron colgado una vez". No se le ve la cara de frente. **Seña:** un **rollo de alambre de cobre esmaltado** (objeto, avatar) y **dedos manchados de barniz** (mano). Habla en viñetas y minijuegos (`system` con raya y textos del minijuego) y escribe en el grupo del barrio (`from`): no hace falta añadirlo al canon.

**Vecinos** (por su seña): **Rolando** también tiene la turbina quemada y paga por la cadena (su taza de peltre; manga de cuadros); **Mercy** trae a rebobinar el motor de su ventilador y paga con LaChispa (jaba de malla; uñas pintadas); **Mayra** avisa en el grupo. **Dayana** (la técnica del capítulo 3) sale solo como casa en "La ruta". **La tía** (en el chat *Familia*) vive fuera de Cuba, sin decir dónde (decidido). No sabe nada de Bitcoin: las vías de siempre le salen caras y lentas, y es el jugador quien se lo propone. No sale en imágenes.

**Voz de Faro:** la de siempre. Hoy el jugador ve las cosas con Tomás y Faro las ordena y les pone nombre, como en el capítulo 2.

### Apps

| App | Estado | Qué hace |
|---|---|---|
| Susurro | Instalada (heredada) | E2 y E5. |
| TeVeoTodus | Instalada | Grupo del barrio (E1–E2), *Familia* (E2 y E4). |
| Apklisto | Instalada | E4: actualizar Naranjita a 1.3. |
| **Naranjita** | **1.2**, 10 000 sats en la cadena, copia comprobada | E4: **1.3**, Lightning: factura, recibir, pagar escaneando. |
| Cámara de Naranjita | Nueva (dentro de Naranjita) | E4: escanear la factura de Tomás. |
| TuZona, Ajustes | Instaladas | Sin uso. |

**LaChispa** se nombra (es una app real) pero **no se muestra**: solo la usa Mercy, fuera de cámara. Su logo o diseño no salen en el juego mientras no se compruebe su licencia y su política de marca. El juego no dice cómo se entra en LaChispa; solo que los sats los guarda su servidor.

## 4. Flujo completo

```
E1 La tormenta (03-twelve-words/IMG-006, la portada) → la mañana sin agua (IMG-001) → grupo del barrio: el transformador y las turbinas, Tomás, 8 000, se paga antes
E2 Susurro: el jugador se lo cuenta a Faro → por qué no por la cadena (P1) → la tía quiere ayudar y no tiene cómo → "pregúntale a Tomás"
E3 En el taller de Tomás (IMG-002): Rolando paga por la cadena (pendiente), Mercy con LaChispa (al momento) → minijuego 1 "Canales con frijoles" → minijuego 2 "La ruta"
E4 Naranjita 1.3: actualizar → el jugador le propone Bitcoin a la tía y le explica lo justo → factura a la tía → remesa recibida (abre canal, comisión) → escanear la factura de Tomás → pagar → "Pagado"
E5 Susurro: el jugador lo cuenta → Faro ordena: canal (P2), liquidez entrante (P3), ningún bloque (P4), LaChispa y custodia (P5)
E6 Cierre (IMG-003): la cuadra se enciende → gancho del capítulo 5 → "Fin del capítulo 4" → portada del capítulo 5 (IMG-004)
```

Duración orientativa: E1 1:30 · E2 1:45 · E3 0:50 + minijuego 1 1:45 + minijuego 2 3:15 · E4 3:45 · E5 2:20 · E6 0:45. **Total ≈ 15:45–16:45** (la propuesta a la tía añade unos 45 s).

**Orden de recorte** si las pruebas pasan de 16: (1) IMG-001 (la mañana empieza en el grupo); (2) el nivel 3 de "La ruta" (elegir ruta); (3) en E5, P4 pasa a un pensamiento en Naranjita. **No se recortan:** los pagos en el taller (las tres formas de pagar), los frijoles, el nivel "recibir", la factura y el pago.

No hay derrota ni bucle. Los minijuegos no se pierden.

### 4.1 E1 — La tormenta

1. **Viñeta `03-twelve-words/IMG-006`** (la portada del capítulo, ahora como escena; esquema §8.0): el rayo naranja cae sobre el transformador del poste, de noche, con tormenta. Texto (`system`): *"Esa noche, otra vez sin corriente. Y una tormenta."* · *"Un trueno que tumba el sueño. Y un chispazo en el poste de la esquina."* · *"Y en el patio, un olor a quemado."*
2. **Viñeta IMG-001**, por la mañana: *"Por la mañana, la pila seca."* · *"La turbina, negra. Ni corriente ni agua."*
3. **Pantalla de inicio** (8:10, 41 %: anoche no hubo corriente para cargar). Indicador. Banners de TeVeoTodus, *Grupo del barrio* (sin `await` salvo el primero):
   - Rolando: *"El rayo quemó el transformador. Y a mí, la turbina."*
   - Mayra: *"La eléctrica dice que el transformador lo ponen cuando puedan."*
   - Mercy: *"A mí me quemó el ventilador. ¿Tomás rebobina hoy?"*
   - Tomás: *"Hoy rebobino a quien pague antes. En sats: 8 000 la turbina. Ya me dejaron colgado una vez."*
   - Mayra: *"Sin turbina, cuando vuelva la corriente no sube el agua. Yo que ustedes, corría."*
4. Pensamiento: *"La mía también se quemó."* · *"8 000. Tengo 10 000 en Naranjita. Pero en la cadena."* Objetivo: **Paga el rebobinado de tu turbina**.

> **La turbina** (decidido el 9 de diciembre de 2026): el rayo quema el transformador (el apagón de fondo, lo pone la eléctrica cuando puede) y, con la descarga, motores de la cuadra: la turbina del jugador y la de Rolando, el ventilador de Mercy. Rebobinar un motor en el día es un oficio de barrio real, y es un arreglo privado que se paga entre personas. La urgencia viene de la cola de Tomás (el rayo quemó media cuadra) y de que, sin turbina, no hay agua aunque vuelva la corriente.

> **El precio en sats** de un servicio no es un precio de bitcoin: no dice cuánto vale un bitcoin en pesos ni en dólares. El juego sigue sin dar ninguno.

### 4.2 E2 — Faro: por qué no por la cadena

Susurro (8:20, 39 %). El jugador escribe primero.

1. Jugador: *"Anoche cayó un rayo en el transformador. Y se me quemó la turbina: sin agua."* · *"Tomás, el que rebobina, la arregla hoy si le pago antes. En sats: 8 000."* · *"Tengo 10 000 en la cadena."*
2. Faro: *"¿Y cómo se los mandarías?"* → **P1** (sección 9).
3. Faro, una idea por mensaje:
   - *"Por la cadena, la comisión no depende de cuánto mandas. Depende del espacio que ocupa tu pago en el bloque."*
   - *"Para 8 000 sats, puede comerse un buen pedazo. Y más cuando la cadena va llena."*
   - *"Y Tomás tendría que esperar a que entre en un bloque. Diez minutos, una hora, o más si pagaste poco y la cadena va llena."*
   - *"¿Te acuerdas? Un bloque cada diez minutos es lento para pagar un café."* (callback del capítulo 2)
4. Banner de TeVeoTodus, *Familia* (tía): *"¿Cómo pasaron la tormenta? Vi que por allá fue fuerte."* · jugador (en *Familia*): *"Se me quemó la turbina con un rayo. Sin agua."* · tía: *"Ay. Quisiera mandarte algo para eso, pero ya sabes: por las vías de siempre tarda semanas y se queda un pedazo por el camino."* (La tía no habla de Bitcoin: no sabe nada de eso.)
5. Jugador a Faro: *"Mi tía quiere ayudarme, pero no tiene cómo mandarme nada."* · Faro: *"Ayer te dije que había otro camino."* · *"Si Tomás cobra en sats, sabrá cómo hacerlo rápido. Pregúntale."* · *"Y luego me cuentas."* Objetivo: **Lleva la turbina al taller de Tomás**.

> **Exactitud:** la comisión on-chain se paga por tamaño de la transacción (sat/vB), no por importe; con la cadena congestionada sube. Las cifras concretas no se dan. El tiempo hasta la primera confirmación depende de la comisión que se paga y de lo llena que va la cadena.

### 4.3 E3 — En el taller de Tomás

**Viñeta IMG-002:** el taller de Tomás, de día: turbinas y motores quemados en fila en el suelo (la cola del rayo); en el banco, la turbina del jugador abierta; las manos de los vecinos con sus teléfonos.

1. *"Tomás: —Las rebobino por orden de pago. Pago primero, y empiezo."*
2. *"Rolando: —Lo mío lo mandé por la cadena. Pone «Pendiente»."* · *"Rolando: —Y la comisión me comió un pedazo."*
3. *"Tomás: —Pendiente no es pagado. Tu turbina espera."*
4. *"Mercy: —Lo del ventilador, con LaChispa. Ya está."* · *"Tomás: —Llegó. Al momento. Va primero."*
5. *"Tomás: —¿Y tú?"* · *"—¿Cómo pagó Mercy tan rápido?"* · *"Tomás: —Por Lightning. Es otro camino, encima de la cadena."* · *"—Mi tía quiere mandarme algo desde fuera y no tiene cómo. ¿Podría por ahí?"* · *"Tomás: —Si se hace una wallet con Lightning, sí."* · *"Tomás: —Siéntate. Mientras Rolando espera, te lo enseño con frijoles."*
6. → **Minijuego 1** (sección 5), en el banco de su taller. → **Minijuego 2** (sección 6).
7. Al terminar: *"Tomás: —Actualiza tu Naranjita. La nueva trae Lightning."* Objetivo: **Actualiza Naranjita y recibe la remesa**.

## 5. Minijuego 1: canales con frijoles

**Qué enseña:** un canal; el saldo de cada lado; que pagar solo mueve frijoles de un lado al otro y el total no cambia; que no se puede pagar más de lo que hay de tu lado; que abrir y cerrar el canal pasan por la cadena.

**Plano "mesa":** el banco de trabajo de Tomás, cenital, de día. Entre las manos del jugador (según su género) y las de Tomás (dedos manchados de barniz), un **canuto de cartón** (el canal) con **frijoles** dentro. Una **libreta** a un lado hace de "la cadena" (el motor escribe en ella las líneas de abrir y cerrar).

### 5.1 Pasos

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Tomás | *"—Esto es un canal: un canuto entre tú y yo."* · *"—Para abrirlo, pones frijoles dentro. Eso se apunta en la cadena, una vez."* |
| 2 | **Abrir** | El jugador toca **Abrir**: 10 frijoles pasan de su mano al canuto, de su lado. En la libreta, una línea: *"Abrir canal: 10"*. |
| 3 | **Pagar 3** | *"—Págame 3."* El jugador toca **Pagar 3**: tres frijoles ruedan al lado de Tomás. Contadores: Tú 7 · Tomás 3. *"—¿Lo apuntamos en la cadena?"* · *"—No. Solo lo sabemos tú y yo. Y es al momento."* |
| 4 | **Pagar 2** | Tú 5 · Tomás 5. *"—¿Cuántos frijoles hay en el canuto?"* Opciones: 10 ✔ · 8 · 15. Falla: *"—Cuenta: los mismos 10. Solo cambian de lado."* |
| 5 | **Pagar 6** | No se puede: el botón tiembla. *"—De tu lado quedan 5. No me puedes pagar 6."* |
| 6 | Tomás te paga | *"—Ahora te pago yo 4."* Tú 9 · Tomás 1. *"—Para que yo te pague, tiene que haber frijoles de mi lado."* (siembra la liquidez entrante) |
| 7 | **Cerrar** | *"—Si un día lo cerramos, cada uno se lleva lo suyo. Eso también va a la cadena."* El jugador toca **Cerrar**: 9 a su mano, 1 a la de Tomás. En la libreta: *"Cerrar canal: 9 y 1"*. |
| 8 | Fin | *"—Dos líneas en la cadena. Y en medio, todos los pagos que quieras."* |

- Los frijoles son "frijoles"; el minijuego no dice sats. Los contadores los pinta el motor.
- **Duración:** 1:30–1:45. **Versión mínima:** pasos 1–5 y 7, sin animar los frijoles (saltan de lado).
- **Pistas:** *"Toca Abrir."* · *"Toca Pagar."* · *"Cuenta los frijoles del canuto."* · *"Toca Cerrar."*

## 6. Minijuego 2: "La ruta"

**Qué enseña:** que un pago puede cruzar varios canales; que cada tramo necesita saldo del lado que paga; que hay que elegir una ruta que aguante; que para recibir hace falta saldo del otro lado.

**Plano "el plano"** (variante de la mesa, del informe de estilo): Tomás da la vuelta a una hoja y dibuja **el barrio a bolígrafo** sobre papel cuadriculado. Las casas son cuadrados con la **seña** de cada vecino; las calles, canales; en cada calle, **frijoles** a los dos lados (la liquidez de cada uno). Lo dibuja casi todo el motor (0 fondos). Se toca casa a casa para trazar la ruta; sin arrastrar. La ruta que funciona se ilumina en **naranja**.

### 6.1 Niveles de este capítulo

Cuatro niveles de los diez de la serie. Cada uno, **un concepto**. **Solo son casas con canales quienes los tienen de verdad:** Tomás, Mayra, Dayana y **el nodo de Naranjita**. Mercy (usa LaChispa, custodia) y Rolando (paga por la cadena) no salen como intermediarios.

Antes del nivel 1, Tomás explica la palabra: *"—Cada casa con canales es un nodo. En Lightning, un nodo es quien tiene canales y pasa pagos."*

| Nivel | Concepto | Qué hay | Qué hace el jugador | Qué pasa |
|---|---|---|---|---|
| 1 | Canal directo | Tu casa y la de Tomás, con un canal: 6 de tu lado, 4 del suyo | Pagar 3 a Tomás: tocar tu casa y la suya | Los 3 frijoles cruzan. *"—Como el canuto."* |
| 2 | Un salto | No tienes canal con Mayra; sí con Tomás, y Tomás con Mayra | Pagar a Mayra pasando por Tomás | Mandas 3 y le llegan 2: Tomás cobra 1 por pasarlo. *"—Quien está en medio no puede quedarse tus frijoles: o los pasa, o vuelven a ti."* |
| 3 | Elegir ruta | Dos caminos a Dayana: por Tomás (le queda 1 de su lado hacia Dayana) y por Mayra (5) | Pagar 3 a Dayana | Por Tomás falla en el segundo tramo (*"—Ahí no caben 3."*); por Mayra, funciona y se ilumina. Tomás: *"—Tu Naranjita busca esto sola. Pero así sabes por qué a veces falla."* |
| R | Recibir (nivel 7 de la serie) | La tía está fuera del barrio, conectada a **el nodo de Naranjita** (una casa en el borde del mapa). El canal del nodo de Naranjita contigo tiene todos los frijoles **de tu lado** | Intentar recibir 5 de la tía | Falla: *"—Para recibir, tiene que haber frijoles del otro lado."* Tomás: *"—Tu Naranjita lo arregla: el nodo de Naranjita abre un canal con tu wallet, con frijoles de su lado. Te cobra un poco por abrirlo."* Animación del canal nuevo; el pago llega. |

- Fallar no castiga: el tramo que no aguanta se marca en gris y se vuelve a intentar.
- **Comisiones:** en este capítulo se **muestran** (nivel 2: mandas 3, llegan 2), pero no se elige la ruta más barata (nivel 4 de la serie, más adelante).
- **Al terminar, la factura** (antes de que el jugador cree una): *"—Para cobrar, haces una factura: dice cuánto y a quién. Sirve una vez."*
- **Exactitud:** "no puede quedarse tus frijoles" simplifica cómo funcionan los pagos en Lightning (HTLC): un intermediario o pasa el pago o este no se completa y los fondos vuelven; no puede quedárselo. El manual lo cuenta sin entrar en detalle.
- **Duración:** 3:00–3:15. **Versión mínima:** niveles 1, 2 y R.
- **Pistas:** *"Toca tu casa y después la de quien cobra."* · *"No tienes canal con Mayra. ¿Quién sí lo tiene?"* · *"Mira los frijoles de cada lado. ¿Por dónde caben 3?"* · *"Para recibir, mira de qué lado están los frijoles."*

## 7. Naranjita 1.3: Lightning

### 7.1 Actualizar

Banner de Apklisto: *"Naranjita: actualización disponible."* Ficha: Equipo Naranjita · Versión 1.3 · Novedades: *"Lightning: paga y recibe al momento, con comisiones pequeñas."* · **Actualizar**. Actualizar no borra nada: los 10 000 sats en la cadena siguen ahí.

### 7.2 Pantallas nuevas (textos del motor)

1. **Inicio:** dos saldos: **En la cadena** (10 000 sats) y **Lightning** (0). Botones **Recibir** y **Pagar**. Los movimientos de Lightning llevan un rayito gris y **no** dicen "En el bloque N".
2. **Recibir:** elegir **Por la cadena** (la dirección, como antes) o **Por Lightning**: importe y nota → **Crear factura**: QR, la factura escrita en grupos (empieza por `lnbcrt…` en el Simulador; en la red real, `lnbc…`), **Copiar** y *"Caduca en 1 hora."*
3. **Primera vez que se recibe por Lightning:** aviso del motor: *"Para recibir por Lightning, el nodo de Naranjita abre un canal con tu wallet. La primera vez cuesta una comisión."* La comisión se descuenta de lo que llega y se ve en el movimiento.
4. **Pagar:** **Escanear** (cámara de Naranjita) o **Pegar factura** → **Resumen**: importe, nota de la factura, **comisión** → **Pagar** → *"Pagado"* (animación de menos de un segundo).
5. **Detalle de un pago Lightning:** importe, comisión, nota, fecha y *"Lightning: este pago no está en ningún bloque."* El movimiento **"Abrir canal"** sí va a la cadena: primero **Pendiente** y, cuando entra en un bloque, *"En el bloque N"* (el pago llega antes, al momento: el nodo de Naranjita confía en su propio canal sin esperar la confirmación).
6. **Ajustes:** *"Versión 1.3 · Recibir, ver bloques, copia de seguridad y Lightning."* · **Canales** (solo lectura: el canal con "el nodo de Naranjita", con la barra de los dos lados, como el canuto) · Acerca de.
7. **Copia de seguridad:** *"Tus 12 palabras recuperan también tu saldo de Lightning."* (sección 7.5).
8. Sin equivalente en dólares ni en CUP; sin Enviar por la cadena.

### 7.3 Flujo de E4

App: TeVeoTodus → Apklisto → Naranjita (9:30, 34 %).

1. Actualizar a 1.3 (`await: {update: naranjita}`). Pensamiento: *"Equipo Naranjita. Y ahora con un rayito."*
1b. **La propuesta a la tía** (decidido: es el jugador quien le propone Bitcoin). TeVeoTodus, *Familia*, el jugador escribe primero:
   - Jugador: *"Tía, ¿y si me lo mandas en Bitcoin? Por Lightning llega en un segundo."*
   - Tía: *"¿Bitcoin? ¿Eso no es lo de las estafas?"*
   - Jugador: *"Las estafas te prometen ganar. Esto no promete nada: es para mandar."*
   - Jugador: *"Bájate una wallet con Lightning de la tienda oficial de tu teléfono. Compras unos sats y pagas la factura que te mando."*
   - Jugador: *"Y las 12 palabras que te salgan, en papel. No se las des a nadie. Ni a mí."*
   - Tía: *"Déjame ver. Te aviso."* · pensamiento: *"Mientras, la factura."* (Más tarde, tía: *"Ya la tengo, y unos sats. ¿Qué te pago?"*, antes del paso 3.)
   - **El juego no recomienda ninguna app ni casa de cambio** de fuera de Cuba: el manual cuenta cómo se compran sats y con qué cuidados.
2. Recibir → Por Lightning → importe **15 000**, nota *"Para la turbina"* → **Crear factura** → aviso de la primera vez → **Copiar**.
3. TeVeoTodus, *Familia*: **Pegar**, comprobar que **empieza y termina igual** que en Naranjita (el mismo gesto que con la dirección: hay programas que cambian lo que copias) y **Enviar**. Tía: *"¿Esto es todo? ¿Ese chorizo de letras?"* · jugador: *"Eso. Lo pegas en tu wallet, miras que diga 15 000 y pagas."*
4. **Llega la remesa** (línea `receive_ln`, sección 13): banner *"Recibidos 15 000 sats por Lightning"* → Naranjita: el movimiento de 15 000 y, debajo, *"Abrir canal · comisión 1 500 sats · Pendiente"*, que más tarde pasa a *"En el bloque N"* (línea `block`). La comisión es razonable; en wallets reales con apertura automática varía (un porcentaje más la comisión de la cadena). Saldo Lightning: 13 500. Pensamiento: *"Lo que dijo Tomás: la primera vez, cobran por abrir."*
5. Tía: *"¿Ya? Si ni he soltado el teléfono."*
6. Pensamiento: *"A pagarle a Tomás."* → viñeta breve (IMG-002 de nuevo): *"Tomás: —Aquí tienes mi factura."* (su teléfono con un QR, que dibuja el motor sobre la pantalla en blanco de la imagen).
7. Naranjita → **Pagar** → **Escanear** (`await: scan`) → Resumen: *"8 000 sats · Rebobinar turbina · Comisión: 8 sats"* (razonable; en la red real varía) → pensamiento: *"8 000, lo que dijo. Comisión: casi nada."* → **Pagar** (`await: pay_invoice`) → *"Pagado"*.
8. Viñeta: *"Tomás: —Llegó. Tu turbina va detrás del ventilador de Mercy."* · *"Rolando: —La mía sigue pendiente."* · *"Tomás: —Pues tu turbina espera."* (humor, sin burla)
9. Pensamiento: *"Se lo cuento a Faro."*

### 7.4 Lo que se ve y por qué

- El pago a Tomás **no aparece en ningún bloque**. La apertura del canal, sí. Es la prueba de que Lightning paga **fuera de la cadena** y solo usa la cadena para abrir y cerrar.
- **Una factura se paga una vez** y caduca; si la tía tarda más de una hora, se crea otra.
- **Mirar el importe antes de pagar**: el resumen muestra importe y comisión; el pensamiento lo refuerza. (Gancho del capítulo 7: facturas falsas.)

### 7.5 Lightning y las 12 palabras

Naranjita 1.3 es **autocustodia**: el canal es del jugador y sus claves salen de la misma semilla. *"Tus 12 palabras recuperan también tu saldo de Lightning"* es cierto en Naranjita porque el nodo de Naranjita guarda una copia cifrada del estado de tus canales, como hacen algunas wallets reales; **no todas las wallets Lightning lo hacen** (lo dice el manual, sección 11).

> **Modo Simulador real:** la remesa y el pago a Tomás pueden ir por canales reales de regtest, y en talleres se puede repetir con LaChispa contra el LNbits del curso. # REVISAR cuando exista.

## 8. E5 — Faro lo ordena

Susurro (10:15, 31 %). El jugador escribe primero: *"Ya pagué a Tomás."* · *"Mi tía me mandó 15 000 por Lightning. Llegó al momento."* · *"Y a Tomás le pagué escaneando su factura. Un segundo."* · *"Rolando pagó por la cadena y sigue esperando."* · *"Mercy pagó con LaChispa, también al momento."*

1. Faro: *"Lo que usaste es Lightning."* · *"Una red de canales encima de la cadena."* → **P2**.
1b. Faro: *"Una cosa: un pago por Lightning no tiene vuelta atrás."* · *"Pagar antes, solo a quien conoces."* (Tomás cobra antes; es del barrio.)
2. Faro: *"¿Te cobraron algo por recibir?"* · jugador: *"1 500, la primera vez. Para abrir un canal."* → **P3**.
3. Faro: *"Busca el pago a Tomás. ¿En qué bloque está?"* · jugador: *"En ninguno."* → **P4**.
4. Faro: *"¿Y los sats de Mercy, quién los tiene?"* → **P5** → Faro: *"A eso se le llama custodia: otro guarda tus sats."* · *"Más fácil, sí. Pero si ese servidor cierra, o la bloquea, sus sats se quedan dentro."* · *"Los tuyos salen de tus 12 palabras."* · *"Cada quien elige. Pero que sepa lo que elige."*
5. Faro: *"Hoy aprendiste a pagar sin esperar un bloque."* · *"Pero anoche no había corriente, y casi tampoco datos."* · *"¿Y si un día no hay ni datos?"* (gancho del capítulo 5)

### 8.1 E6 — Cierre

1. **Viñeta IMG-003**, al anochecer: *"Al anochecer, Tomás trae la turbina. Y llega la brigada: hoy hubo suerte."* · *"La cuadra se enciende. La turbina arranca."* · *"El agua sube al tanque."* · *"Rolando: —La mía también. Me confirmó a media tarde."* (el pendiente de Rolando se cierra)
2. Pensamiento, con el indicador: *"Agua y corriente. Y la remesa, en un segundo."*
3. **"Fin del capítulo 4"** → **portada del capítulo 5** (IMG-004) con *"Capítulo 5: El apagón"*.

## 9. Preguntas de Faro (comprobación dentro de la historia)

Sin escena `quiz` ni `questions.yaml`: la prueba final mide el capítulo 4 con la pregunta 4 del diagnóstico, que estas no copian. Decisiones en el chat, sin nota.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E2 | *"¿Y cómo se los mandarías?"* | Por la cadena no me conviene: la comisión no baja aunque el pago sea pequeño, y hay que esperar un bloque ✔ · Por la cadena: es al momento y no cuesta nada · Por TuZona | *"Por la cadena cuesta y tarda: comisión y, como poco, un bloque."* · *"Y TuZona, ya sabes cómo anda."* |
| P2 | E5 | *"Dime con tus palabras: ¿qué es un canal?"* | Sats que dos bloquean una vez en la cadena para pagarse muchas veces, al momento ✔ · Una cuenta en el banco de Naranjita · Una transacción que va más rápido por la cadena | *"No es un banco ni un atajo de la cadena. Es el canuto de Tomás: se abre una vez y dentro se paga muchas veces."* |
| P3 | E5 | *"¿Por qué te cobraron la primera vez que recibiste?"* | Para recibir hacía falta saldo del otro lado, y abrieron un canal nuevo para eso ✔ · Porque Lightning cobra un impuesto por recibir · Porque mi tía pagó poco | *"Acuérdate de los frijoles: para que te paguen, tiene que haber frijoles del otro lado. Abrir ese canal cuesta, una vez."* |
| P4 | E5 | *"¿Por qué el pago a Tomás no está en ningún bloque?"* | Porque se pagó dentro de los canales; solo abrir y cerrar van a la cadena ✔ · Porque todavía no ha confirmado · Porque Tomás lo borró | *"Ya está pagado, y nadie lo puede borrar. Se pagó dentro de los canales; la cadena solo ve abrir y cerrar."* |
| P5 | E5 | *"¿Quién tiene los sats de Mercy?"* | Un servidor, el de su LaChispa ✔ · Mercy, con sus 12 palabras · Nadie: están en la cadena | *"Los sats los guarda el servidor de LaChispa, no sus 12 palabras."* |

## 10. El mes y el indicador

`inherit: [salto]`. Mismo mes, días siguientes. `hud: salary` en E1 y E6. El indicador no cuenta los sats.

## 11. Lo que cuenta el manual del alumno (no la historia)

- Lightning: red de canales de pago encima de Bitcoin; pagos que no van en bloques; por qué son baratos y rápidos.
- Comisión on-chain: por tamaño (sat/vB), no por importe; cuándo sube.
- Canal: apertura y cierre en la cadena; capacidad; liquidez de salida y de entrada; por qué recibir la primera vez cuesta en wallets con apertura automática.
- Rutas y comisiones de enrutamiento; que un intermediario no puede quedarse el pago: o lo pasa, o el pago no se completa y los fondos vuelven (HTLC, sin entrar en detalle). La wallet busca la ruta sola.
- Facturas: se pagan una vez, caducan, llevan el importe y a quién se paga; al pegarlas, se comprueba el principio y el final, como con una dirección; `lnbc` en la red real (`lnbcrt` en el Simulador); comprobar importe antes de pagar. La dirección Lightning (tipo correo) existe y se menciona.
- Custodia y autocustodia en Lightning: en LaChispa, los sats los guarda su servidor (custodia); en una wallet de autocustodia, son tuyos. **Las 12 palabras y los canales:** en muchas wallets Lightning de autocustodia, las 12 palabras solas no bastan para recuperar el saldo de los canales: hace falta también una copia del estado de los canales. Algunas, como Naranjita en el juego, guardan esa copia cifrada en su nodo y la recuperan con las 12 palabras; si ese nodo desapareciera, la recuperación sería más difícil. Lo de la cadena siempre se recupera con las 12 palabras.
- Pagos sin vuelta atrás: un pago Lightning no se puede deshacer; pagar por adelantado, solo a quien conoces.
- Privacidad: Lightning deja menos rastro que la cadena, pero no es anónimo.
- Remesas: Lightning para recibir de fuera; cómo empieza quien manda (una wallet con Lightning de la tienda oficial, comprar sats donde vive con los cuidados de cada sitio; el juego no recomienda ninguna casa de cambio), y con qué riesgos (dónde se cambian a pesos se ve en el capítulo 6).
- Lo que el juego simplificó: frijoles, el nodo de Naranjita como única puerta, comisiones redondas.

## 12. Imágenes necesarias

Reglas de siempre (las del capítulo 3): cómic plano con contorno negro, primera persona, el protagonista nunca se dibuja (como mucho, sus manos, según su género en los minijuegos), **sin texto**, fiat desaturado y lo que es Bitcoin en naranja, **ninguna cara de frente**, vecinos por su seña, vertical 9:16, WebP ligero. Numeración propia del capítulo, desde IMG-001. **El rayo de la tormenta** solo sale en la portada reutilizada, donde es **naranja** a propósito (decidido): anuncia el rayo que paga.

**Reutilizada (sin encargo):** `03-twelve-words/IMG-006`, la portada del capítulo 4: un rayo imponente y naranja cae sobre el transformador de un poste de la cuadra, de noche y con tormenta. En E1 hace de escena. Ya está hecha y vale.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 *(prescindible)* | E1 · la mañana sin agua | En primera persona, de día gris, en un patio de casa: **la turbina ennegrecida** junto al tanque o la cisterna, con la carcasa chamuscada; **cubos vacíos** al lado; una pila abierta sin una gota. Las manos del jugador (gris, sin rasgos de género) sostienen un cubo vacío. | Ninguno |
| IMG-002 | E3 y E4 · el taller de Tomás | De día, el taller de rebobinado: en el suelo, una **fila de turbinas y motores quemados** (la cola del rayo); en el banco, **la turbina del jugador abierta**, con el bobinado ennegrecido; un rollo de alambre de cobre. **Manos de vecinos** con su seña (la manga de cuadros de Rolando con un teléfono, las uñas pintadas de Mercy con otro, su jaba y un ventilador en el suelo) y **las manos de Tomás**, dedos manchados de barniz, sujetando un teléfono con la **pantalla en blanco** (el motor pone ahí el QR en E4). Nadie de frente. | Un brillo tenue en la pantalla del teléfono de Tomás |
| IMG-003 | E6 · vuelve el agua | Al anochecer, en el patio: la **turbina rebobinada** (alambre de cobre nuevo a la vista) funcionando junto al tanque, y el **agua cayendo dentro** desde un tubo; al fondo, las ventanas de la cuadra encendidas. Luz cálida suave, sin colores vivos. | Ninguno |
| IMG-004 | E6 · portada del capítulo 5 ("El apagón") | Una mesa de noche en apagón, alumbrada por una vela o un mechero; sobre la mesa, **unos vales de papel en blanco** (sin texto ni códigos) y un teléfono con la pantalla apagada. | Ninguno (los vales nunca son naranjas: son promesas de la mint, capítulo 5) |
| IMG-005 *(kit)* | Minijuego 1 · banco de Tomás | **Fondo:** el banco de trabajo del taller de Tomás visto desde arriba, de día: madera gastada con marcas, vacío (sin objetos ni manos). 9:16, 720×1280. Centro con poco detalle. | Ninguno |
| IMG-006 *(kit)* | Minijuegos 1 y 2 · piezas | **Lámina cenital**, fondo transparente: un **canuto de cartón** abierto por los dos extremos (`canuto`); **frijoles negros sueltos**, tres variantes (`frijol-1`, `frijol-2`, `frijol-3`); un **rollo de alambre de cobre esmaltado** (`alambre`); una **libreta pequeña cerrada** (`libreta-tomas`). Misma escala y luz que el kit. | Ninguno |
| IMG-007 *(kit común)* | Tomás: manos y avatar | **Manos de Tomás** en su gris propio, **dedos manchados de barniz**, en las posturas del kit (apoyadas, señalando, sujetando, entregando, recibiendo), cenitales; y su **avatar-seña**: un rollo de alambre de cobre como icono plano gris, para los chats. | Ninguno |

**Lo que no se encarga (lo hace el motor):** el plano a bolígrafo de "La ruta" entero (papel cuadriculado, casas, calles, frijoles colocados, la ruta en naranja), los contadores, lo escrito en la libreta, las pantallas de Naranjita 1.3, el QR de la factura, el rayito de los movimientos.

**Prescindible:** IMG-001. **Presupuesto:** 3 viñetas nuevas y una reutilizada (≈ 600–800 KB) más el kit (≈ 120–180 KB) y 0 KB para "La ruta".

## 13. Cambios necesarios en el esquema

1. **Bloque `naranjita` 1.3:** `version: "1.3"`, `whats_new`, `lightning: { open_fee: 1500 }` (comisión de la primera apertura, escrita) y `fallback` para jugar suelto (1.2 con 10 000 en la cadena y copia comprobada).
2. **Líneas nuevas:** `receive_ln: <sats>` (cobro de una factura por Lightning: movimiento sin bloque; si es la primera vez, añade "Abrir canal" con `open_fee`, **Pendiente**, que pasa a un bloque con la línea `block`) e `invoice: { amount, note, from }` en una línea de viñeta o chat (una factura de otra persona, que el motor dibuja como QR sobre la pantalla en blanco de la imagen o como texto en el chat).
3. **Acciones nuevas (`await`):** `create_invoice` (Recibir › Por Lightning › Crear factura, con el importe y la nota que fija el guion), `scan` (escanear con la cámara de Naranjita la última `invoice`), `pay_invoice` (Pagar en el resumen) y, en mensajerías, `paste` y `send` ya existen y sirven para la factura.
4. **Minijuego `type: channel`** ("Canales con frijoles"): `labels`, `start` (frijoles de cada lado), `steps` (`say`, `open`, `pay` con `from`, `to`, `amount` y `valid`, `ask` con opciones, `close`) y `hints`. Lint: los contadores cuadran paso a paso; un `pay` con `valid: false` dejaría un lado en negativo; el total del canal no cambia entre abrir y cerrar.
5. **Minijuego `type: route`** ("La ruta"): `nodes` (id, nombre, seña o `big: true`), `channels` (dos nodos y los frijoles de cada lado), `levels` (pago `from`, `to`, `amount`, rutas válidas escritas, textos de acierto y fallo, `fee` opcional, `inbound_open` para el nivel R) y `hints`. Lint: cada ruta marcada como válida aguanta el importe en todos sus tramos; cada ruta inválida falla en al menos uno; en el nivel R, sin `inbound_open` el pago no cabe.
6. **Contacto nuevo:** `phone.contacts` con `{name: Tomás, sign: tomas}`.

Todo **pendiente en `lint-content`** hasta que se implemente.

## 14. Criterios de aceptación

- [ ] Unos 15–16 minutos para una persona a ritmo normal; nada avanza por tiempo.
- [ ] El rayo solo sale en la portada reutilizada (naranja, decidido); en el resto, el naranja solo marca lo que es Bitcoin (la ruta que funciona, la pantalla de Tomás).
- [ ] Se ven tres formas de pagar a Tomás: la cadena (pendiente, comisión), LaChispa (custodia, al momento) y Naranjita Lightning (autocustodia, al momento).
- [ ] Al alumno no se le pide abrir ni cerrar canales en Naranjita; el canal se abre solo al recibir, con un aviso y su comisión.
- [ ] El pago a Tomás no tiene bloque; la apertura del canal, primero Pendiente y después en un bloque.
- [ ] Al pegar la factura se comprueba el principio y el final; Faro dice que un pago Lightning no tiene vuelta atrás.
- [ ] En "La ruta", solo hacen de intermediarios quienes tienen canales (Tomás, Mayra, Dayana, el nodo de Naranjita).
- [ ] Nadie nombra Lightning antes que Tomás; nadie dice cómo se entra en LaChispa.
- [ ] El resumen de pago muestra importe y comisión antes de Pagar.
- [ ] Canales con frijoles: el total del canuto no cambia; no se puede pagar más de lo que hay de tu lado.
- [ ] La ruta: niveles 1, 2, 3 y R; las rutas que fallan lo hacen en un tramo visible; ninguna se pierde.
- [ ] LaChispa se nombra y no se muestra su logo ni su diseño (hasta comprobar la licencia).
- [ ] Faro solo sabe lo que le cuentan; nadie nombra el juego ni el Simulador.
- [ ] Manos del jugador según su género; vecinos por su seña; ninguna cara de frente.
- [ ] Ningún precio de bitcoin; el precio del arreglo va en sats.
- [ ] Todo texto con género tiene `m`, `f` y `n`.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

## 15. Ganchos para capítulos futuros

- **Capítulo 5 (El apagón):** *"¿Y si un día no hay ni datos?"* La custodia de LaChispa prepara la mint que desaparece.
- **Capítulo 6 (La plaza):** dónde cambiar sats por pesos.
- **Capítulo 7 (Los Agentes):** facturas falsas y "comprueba el importe antes de pagar".
- **Capítulo 8 (La fortaleza):** comisiones on-chain y mempool en detalle; Rolando y su pago pendiente pueden volver.
- **"La ruta", niveles 4–6 y 8–10:** comisiones, canales que se gastan, pagos divididos, nodo caído, rebalanceo y modo constructor, en capítulos posteriores o como modo libre desde el mapa del barrio.
- **Hoja de ruta de Naranjita:** 1.3, Lightning.
- **Glosario (propuesta, no se añade sin decisión):** *factura* (preferido frente a "invoice"), *canal*, *nodo* (en Lightning, quien tiene canales y pasa pagos), *custodia*.

## 16. Decisiones

**Decidido (9 de diciembre de 2026, con la aprobación):**
1. **Lo que se rompe:** el rayo quema el transformador (de fondo: lo pone la eléctrica) y la turbina del jugador (lo urgente, lo que se paga a Tomás).
2. **El agua vuelve esa misma tarde:** la brigada pone el transformador ("hoy hubo suerte"), la cuadra se enciende y la turbina rebobinada sube el agua.
3. **La tía vive fuera de Cuba,** sin decir dónde. No sabe nada de Bitcoin: las vías de siempre le salen caras y lentas, y es el jugador quien le propone mandarlo por Lightning y le explica lo justo. (El gancho del capítulo 3 se ajustó para que la familia no hable de Bitcoin.)
4. **El rayo naranja que quema el transformador** se acepta a propósito, como imagen de portada que anuncia "el rayo" que paga. Dentro del capítulo, el naranja sigue marcando solo lo que es Bitcoin.
5. **Se siguen las demás propuestas del borrador,** revisadas: Tomás como guía local, el precio en sats, Naranjita 1.3, los niveles 1, 2, 3 y "recibir" de "La ruta", "La caja con secreto" fuera del capítulo, las cifras, la factura por TeVeoTodus, las 12 palabras y Lightning, LaChispa solo de nombre, sin cifra para la comisión de Rolando.
