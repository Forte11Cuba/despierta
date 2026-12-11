# Spec del capítulo 2: "El libro de todos"

> **Aprobada el 9 de diciembre de 2026** (borrador del 8 de diciembre de 2026; revisado el 9 de diciembre de 2026). Las preguntas de la sección 16 quedan como historial.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/02-everyones-ledger/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en [00-prologue.md](00-prologue.md) y [01-melting-money.md](01-melting-money.md); aquí solo se repite lo que cambia o se añade.

## 1. Resumen

Es el día siguiente al capítulo 1. Faro dejó dos preguntas abiertas: *¿por qué nadie puede imprimir más bitcoin?* y *¿quién lleva la cuenta?* **Te guía Faro**, por Susurro, sin guía local (decidido el 9 de diciembre de 2026). Faro no explica primero: tú vas a verlo y Faro te pregunta después.

1. **Se va la corriente** a las siete. Faro pregunta qué haces esta noche. Tú se lo cuentas: en el portal de Rolando, alumbrado con la lámpara que le cambiaste, los vecinos pasan **las cuentas del barrio**: sin efectivo y con TuZona caída, se pagan en puntos y cada uno lleva a mano, en su cuaderno, lo que tiene cada cual. Faro: *"Ve. A lo mejor ahí está la respuesta. Y luego me cuentas."*
2. **El libro de todos** (minijuego 1). Cada vecino tiene un cuaderno igual. Se anuncian pagos en puntos y cada cual los anota en su copia, después de comprobar que a quien paga le alcanza. Yosvany, el bromista de la cuadra, intenta pagar los mismos 40 puntos a dos personas a la vez. Los cuadernos dejan de coincidir.
3. **La pausa del café.** Mientras Mercy cuela café, le cuentas a Faro lo que pasó. Faro pregunta: *¿quién decide cuál fue primero, sin jefe?* En el portal ya lo tienen resuelto: *"con los dados, como siempre"*.
4. **Minar con dados** (minijuego 2). Para escribir la página siguiente hay que sacar 3 o menos con dos dados. Quien gana escribe la página, la sella con el sello de la anterior y cobra el premio. Los demás la **comprueban** antes de copiarla. Yosvany gana una ronda y se pone más premio del que toca: nadie copia su página. Después ganas tú. El premio se parte a la mitad cada cuatro páginas, así que **los puntos tienen un límite**.
5. **De vuelta en casa**, le cuentas a Faro los dados. Faro lo traduce a Bitcoin: el libro es la **cadena de bloques**, cada página un **bloque**, tirar los dados es **minar**, quien comprueba es un **nodo**. El premio se parte a la mitad cada 210 000 bloques: por eso nunca habrá más de **21 millones**. Los 21 000 sats que Faro te mandó también están en un bloque: *"Búscalos."*
6. Apklisto avisa: **Naranjita 1.1**. La actualizas, abres tu movimiento de 21 000 sats y lo **ves dentro de su bloque**, con muchos bloques encima. Llega uno nuevo mientras miras.
7. **Faro cierra:** le cuentas lo que viste. Ahora sí sabes quién lleva la cuenta: todos.

**Duración:** unos 16–17 minutos (≈ 16:15, ver §4). **La duración es solo una referencia** (decidido por la persona el 9 de diciembre de 2026, para todos los capítulos): no hay máximo y no se recorta nada por tiempo.

**El mes se hereda** del Prólogo, como en el capítulo 1 (`salto`): solo cambia el indicador "Tu dinero". No hay frases distintas por mes.

**Regla de ritmo:** la del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro. El bloque nuevo de Naranjita llega con un toque, no por reloj.

**Inmersión** (decidido el 9 de diciembre de 2026, como en `tone.md`): ni Faro ni nadie nombra el Simulador ni la práctica. **Los cuadernos son una necesidad, no un juego** (cambio del 9 de diciembre de 2026, tras jugar): no hay efectivo y TuZona no funciona, así que los vecinos se pagan en puntos (lo que cada uno tiene en la cuenta del barrio) y llevan las cuentas a mano, cada uno en su cuaderno. Ver §5, "Premisa". Naranjita › Ajustes › Acerca de y el manual cuentan que los sats no tienen valor real.

**Faro solo sabe lo que el jugador le cuenta.** No está en el portal ni ve los minijuegos: todo lo que sabe del portal se lo cuenta el jugador en Susurro. Sí sabe lo que hizo Faro (le mandó los 21 000 sats y le hizo instalar Naranjita en el capítulo 1).

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *explicar qué es la cadena de bloques, qué hacen los mineros y por qué solo habrá 21 millones de bitcoin.*

Al terminar el capítulo, el jugador:

1. **Explica qué es un registro compartido:** muchas personas llevan una copia del mismo libro de cuentas y cada una comprueba lo que anota; nadie es dueño del libro. *Se comprueba:* anota bien los pagos válidos y rechaza el que no tiene fondos en el minijuego 1.
2. **Explica qué es un doble gasto y por qué el libro lo impide:** pagar lo mismo dos veces; quien comprueba ve que ya no alcanza, y lo que vale es lo que queda escrito en la página aceptada. *Se comprueba:* P1 (sección 9).
3. **Dice qué hace un minero:** compite por escribir el bloque siguiente con un trabajo que cuesta (en Bitcoin, electricidad) y que cualquiera puede comprobar en un momento; si gana, cobra el premio. *Se comprueba:* completa el minijuego 2 y acierta P2.
4. **Dice qué hace un nodo:** guarda una copia del libro y comprueba cada bloque con las reglas; rechaza el que las rompe, aunque lo haya minado alguien. *Se comprueba:* rechaza la página de Yosvany y acierta P3.
5. **Explica por qué solo habrá 21 millones de bitcoin:** el premio se parte a la mitad cada 210 000 bloques (unos cuatro años) y cada nodo rechaza los bloques que se pongan más. *Se comprueba:* predicción del minijuego 2 y P4.
6. **Entiende qué es una confirmación:** su pago está en un bloque y cada bloque nuevo encima lo hace más difícil de cambiar. *Se comprueba:* encuentra su pago dentro de su bloque en Naranjita 1.1, ve llegar un bloque nuevo y acierta P5.
7. **Actualiza una app desde Apklisto** comprobando que la publica el mismo desarrollador. *Se comprueba:* completa la actualización (sección 7).

**Fuera del alcance:** claves, semilla y 12 palabras (capítulo 3; **no se nombran**); enviar sats; Lightning (capítulo 4); mempool y comisiones en detalle (capítulo 8; aquí solo se mencionan en una frase como gancho); precios de bitcoin. El juego **no da ningún precio de bitcoin** ni dice que vaya a subir.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 2 |
|---|---|
| `player` | Respuestas elegidas en el chat y pensamientos (`thought: true`). Nunca se dibuja. |
| `guide` | **Faro**, en Susurro, todo el capítulo: E1, la pausa del café (E3), la vuelta a casa (E5) y el cierre (E7). **No hay guía local.** |
| `system` | Narración de viñetas y avisos. En viñetas, las voces de los vecinos van con su nombre delante y sin raya (*"Rolando: …"*). La raya solo la llevan las voces sin nombre, como las de la cola del Prólogo. |

Dentro de los minijuegos, los vecinos hablan con textos del bloque del minijuego (sección 13), no como `speaker`. **No hay personajes nuevos en el canon.**

**Vecinos** (en viñetas con `system` y en los minijuegos): **Rolando** (el portal es el suyo; lo alumbra la lámpara que el jugador le cambió en el capítulo 1), **Mayra** (la que propuso llevar las cuentas así; explica las reglas, pero no manda: *"Aquí nadie manda en el cuaderno de nadie."*), **Mercy** (cuela el café; en los dados solo comprueba) y **Yosvany** (nuevo, el bromista de la cuadra: hace la trampa "para probar" y devuelve lo que no es suyo; **no es uno de Los Agentes** ni un estafador, y se le trata con humor).

**Voz de Faro:** la de siempre. En este capítulo pregunta más que nunca: el jugador ve las cosas en el portal y Faro las ordena y les pone nombre. Una idea por mensaje. Nunca habla de sí con género.

### Apps

| App | Estado al empezar | Qué hace en el capítulo |
|---|---|---|
| Susurro | Instalada, con Faro | El hilo del capítulo: E1, E3, E5 y E7. |
| TeVeoTodus | Instalada | Ambiente: en E1, una línea con `notify: teveotodus`, `from: Grupo del barrio` y `sender: Mayra`: *"Se fue la corriente otra vez. Esta noche pasamos las cuentas en el portal de Rolando. Traigan su cuaderno."* (sin `await`, se puede ignorar). No se usa `phone.chats`: el chat ya existe y su vista previa no cambiaría (esquema §13). |
| Apklisto | Instalada | E6: **actualización de Naranjita a 1.1** (sección 7.1). |
| **Naranjita** | Instalada, **1.0**, con 21 000 sats (heredada) | E6: se actualiza a **1.1** y muestra el bloque de cada movimiento (sección 7). |
| TuZona, Ajustes | Instaladas | No hacen falta. |

Naranjita Max no aparece (el capítulo 7 la recupera). Si el jugador la tiene aún instalada (no debería: el capítulo 1 obliga a desinstalarla), no pasa nada.

## 4. Flujo completo

```
E1 Se va la corriente (IMG-001) → Susurro: el jugador le cuenta a Faro lo del portal
E2 El portal de Rolando (IMG-002) → minijuego 1 "El libro de todos"
E3 La pausa del café (Susurro) → el jugador le cuenta el doble gasto a Faro → P1 → "¿quién decide el orden?"
E4 Los dados (fondo IMG-003) → minijuego 2 "Minar con dados" (página tramposa, sello y límite de puntos)
E5 De vuelta en casa (IMG-004) → Susurro: el jugador cuenta los dados; Faro lo traduce a Bitcoin → P2, P3 → "búscalos en un bloque"
E6 Apklisto: actualizar Naranjita 1.1 → tu pago en su bloque → llega un bloque nuevo
E7 Cierre: el jugador le cuenta a Faro lo del bloque → P4, P5 → "Fin del capítulo 2" → portada del capítulo 3 (IMG-005)
```

Duración orientativa (revisada el 9 de diciembre de 2026; el 10 de diciembre, el cuadrito de E3 sumó 0:10 y se quitó de la cuenta al hacerse opcional): E1 1:15 · E2 0:45 + minijuego 1 2:45 · E3 1:00 · E4 minijuego 2 4:45 · E5 2:00 · E6 2:30 · E7 1:15. Total ≈ 16:15, como referencia. Quien toque el cuadrito suma unos 10 segundos. No se recorta nada por tiempo (decisión de la persona, 9 de diciembre de 2026). La ronda en la que gana el jugador (6.3, paso 10) es necesaria: sin ella no hay página 5 y el sello no rompe ninguna página de encima. **El sello (6.4) tampoco se quita:** es lo que explica la "cadena". Si algún día se quita la ronda del jugador, el sello de la 4 cambia igual y ninguna página se marca en rojo; por eso los textos hablan de "las de encima".

No hay derrota ni bucle. Los minijuegos no se pierden.

### 4.1 E1 — Se va la corriente

**Qué ve:** viñeta IMG-001: la cuadra al anochecer, justo cuando se va la corriente. Los vecinos sacan sillas a los portales. Al fondo, un portal con una lámpara encendida. Texto (`system`): *"A las siete, otra vez."* · *"La cuadra se queda a oscuras. Salen las sillas a los portales."*

**App en pantalla:** pantalla de bloqueo (7:05, 81 %) → **Susurro**. Indicador (`hud: salary`) con el momento heredado.

1. Banner de Susurro (`await: notification`). Faro: *"Ayer te dejé dos preguntas."* · *"¿Por qué nadie puede imprimir más? ¿Y quién lleva la cuenta?"* · *"¿Qué haces esta noche?"*
2. Jugador: *"Se fue la corriente. Esta noche, en el portal de Rolando, se pasan las cuentas del barrio."* · *"Lo alumbra mi lámpara. Bueno, la que era mía."*
3. Faro: *"¿Las cuentas del barrio?"* · jugador: *"Sin efectivo y con TuZona caída, los vecinos se pagan en puntos."* · *"Y cada uno lleva en un cuaderno lo que tiene cada cual."*
4. Faro: *"Ve. A lo mejor ahí está la respuesta."* · *"Y luego me cuentas."*
5. Banner de TeVeoTodus, *Grupo del barrio*, de Mayra (sin `await`): *"Se fue la corriente otra vez. Esta noche pasamos las cuentas en el portal de Rolando. Traigan su cuaderno."*
6. Pensamiento: *"El único portal con luz es el de Rolando."* Objetivo: **Ve al portal de Rolando**.

| Pista (E1) | Texto |
|---|---|
| Banner de Faro | *"Toca el aviso de arriba para leer el mensaje."* |

### 4.2 E2 — El portal y el libro de todos

**Viñeta de entrada:** IMG-002: el portal de Rolando a la luz de la lámpara recargable, cuadernos iguales sobre la mesa, la cuadra a oscuras. Sin indicador. (`01-melting-money/IMG-005` solo sirve de portada: tiene un bombillo encendido en pleno apagón, una cara visible y un cuaderno central que parece un libro maestro.)

1. `system`: *"Rolando: ¿Te acuerdas de la lámpara? Mira qué bien alumbra."*
2. `system`: *"Mayra: Toma tu cuaderno. Igual que el de todos."* · *"Mayra: Acabas de llegar: tienes cero puntos."*
3. `system`: *"Mayra: Las reglas: quien paga lo dice en voz alta, y cada uno lo apunta en su cuaderno si le alcanza."* · *"Mayra: Y aquí nadie manda en el cuaderno de nadie."*
4. Objetivo: **Lleva la cuenta en tu cuaderno**. → **Minijuego 1** (sección 5).

### 4.3 E3 — La pausa del café

**App en pantalla:** Susurro (8:20, 74 %). Sin indicador. Entrada con un pensamiento del jugador: *"Mercy se fue a colar café. Le escribo a Faro."*

1. Jugador (`speaker: player`, sin `await`): *"Estoy en el portal."* · *"Yosvany le prometió 40 a Mercy y 40 a Rolando. A la vez."* · *"Y tiene 50."*
2. Faro: *"¿Y qué apuntaste tú?"* · jugador: *"Uno solo."*
3. **P1** (sección 9).
4. Jugador: *"Lo malo es que unos apuntaron el de Mercy y otros el de Rolando. Ahora los cuadernos no coinciden."*
5. Faro: *"Ahí está el problema de verdad."* · *"Todos tienen el libro. Pero, ¿quién decide cuál fue primero?"* · *"Si lo decide uno, vuelves a TuZona."*
6. Faro: *"Pregúntales cómo lo arreglan."*
7. `system` (viñeta IMG-003, con un cuadrito tocable en la pared, `marti-hacer`; esquema §8.5, decisión 8; ninguna línea lo menciona) · *"Rolando: Para eso están los dados."* · *"Mayra: Quien gane escribe la página. Y los demás la comprobamos."*
8. Objetivo: **Gana una página con los dados**. → **Minijuego 2** (sección 6).

### 4.4 E4 — Minar con dados

Entero en la sección 6. Al terminar, viñeta breve (`system`): *"La corriente no vuelve. Te vas a casa con el teléfono de linterna."*

### 4.5 E5 — De vuelta en casa: Faro lo traduce

**Viñeta IMG-004:** el cuarto de noche, sin lámpara; solo la luz del móvil. Texto: *"Sin lámpara. Ahora alumbra el portal de Rolando."*

**App en pantalla:** Susurro (10:30, 60 %).

1. Faro (banner, `await: notification`): *"¿Cómo lo arreglaron?"* (Faro no sabe nada de los dados.)
2. Jugador: *"Con dados."* · *"Quien saca 3 o menos escribe la página y cobra un premio. Mercy no tira: solo comprueba."* · *"Yosvany se puso más premio del que tocaba. Nadie copió su página."* · *"Y cada página lleva el sello de la anterior. Si cambias una, se rompen las de encima."* · *"Y el premio se parte a la mitad cada cuatro páginas. Nunca habrá más de 400 puntos."*
3. Faro: *"Acabas de ver Bitcoin. Con cuadernos."*
4. **Las equivalencias**, una por mensaje: *"El libro de todos: la cadena de bloques."* · *"Por eso se llama cadena: cada bloque guarda el sello del anterior."* · *"Cada página: un bloque. Sale uno cada diez minutos, más o menos."* · *"Tirar los dados: minar. Si entran más mineros, la regla se pone más difícil."* · *"Como pedir 2 en vez de 3. Así siguen saliendo cada diez minutos."* · *"Quien comprueba cada página, como Mercy: un nodo."*
5. **P2** (sección 9).
6. **Nodos:** *"Hay miles de nodos. Computadoras de gente normal."* · *"Cada uno ha comprobado todo el libro, desde 2009."* · *"Casi ninguno mina. No ganan nada."* · *"Lo hacen para no tener que creerle a nadie."*
7. **P3** (sección 9).
8. **21 millones**, una idea por mensaje:
   - *"¿Te acuerdas del premio, que se partía a la mitad?"*
   - *"En Bitcoin empezó en 50 bitcoin por bloque. Cada 210 000 bloques, unos cuatro años, se parte a la mitad."*
   - *"Ya va por 3,125. La próxima vez, hacia 2028, será la mitad."*
   - *"Por eso nunca habrá más de 21 millones. Ya existen unos 20."*
   - *"¿Y si un minero se pone más premio? Lo mismo que Yosvany: ningún nodo copia ese bloque."*
   - Faro **no** dice que haría falta que casi todos aceptaran cambiar las reglas: no se dice en la historia, que se queda en lo que el jugador ve (cada nodo rechaza el bloque). Antes era la respuesta de la pregunta 2 del diagnóstico; el juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026).
9. **La energía** (una línea honesta): Faro: *"Tirar esos dados cuesta electricidad. Mucha."* · jugador: *"¿Electricidad? Justo lo que aquí falta."* · Faro: *"Aquí casi nadie mina."* · *"Ese gasto es lo que hace caro hacer trampa."*
10. **El gancho de Naranjita.** Faro sabe que el jugador tiene 21 000 sats porque se los mandó en el capítulo 1: *"Ayer te dije: 'ya está apuntado'. ¿Apuntado dónde? En un bloque."* · *"No me creas, búscalo."* Objetivo: **Busca tu pago en un bloque**.

> **Exactitud (REVISAR):** 50 → 25 (2012) → 12,5 (2016) → 6,25 (2020) → 3,125 (abril de 2024, bloque 840 000); el siguiente halving, en el bloque 1 050 000, hacia 2028. El total es algo menos de 21 millones (20 999 999,9769) porque el premio se redondea en sats; el manual lo cuenta. "Ya existen unos 20 millones": cálculo propio (19 687 500 en el bloque 840 000, más 3,125 por bloque) da que se pasó de 20 millones hacia marzo de 2026; # REVISAR con un dato publicado antes de cerrar el guion. El último sat, hacia 2140 (lo da el manual, no Faro). "Miles de nodos": # REVISAR la cifra que se cita en el manual.

### 4.6 E6 — Naranjita 1.1

**App en pantalla:** Susurro → banner de Apklisto (10:40, 58 %). Entero en la sección 7. Resumen: banner *"Naranjita: actualización disponible"* → ficha con **Actualizar**, desarrollador y Novedades → actualizar → abrir Naranjita → tocar el movimiento de 21 000 sats → Detalles (bloque, confirmaciones) → **Ver el bloque** → tu pago resaltado dentro del bloque → llega un bloque nuevo y las confirmaciones suben.

### 4.7 E7 — Cierre

Susurro (10:55, 55 %), con el indicador. Faro no sabe lo que vio el jugador en Naranjita hasta que se lo cuenta.

1. Jugador (escribe él, sin banner): *"Lo encontré."* · *"Actualicé Naranjita. Mi pago está en un bloque."* · *"Y encima tiene muchísimos bloques más."* (sin cifra; sección 13, punto 6)
2. Faro: *"¿Y qué quiere decir eso?"* → **P5** (sección 9).
3. Faro: *"Ayer te pregunté por qué nadie puede imprimir más."* → **P4** (sección 9).
4. Faro: *"¿Y quién lleva la cuenta?"* · jugador: *"Todos. Cada nodo tiene su copia."* · Faro: *"Eso."*
5. Faro: *"Una cosa más. Un bloque cada diez minutos es lento para pagar un café, ¿no?"* · *"Eso tiene arreglo. Otro día."* (gancho del capítulo 4)
6. Faro: *"Hoy aprendiste a no creerle a nadie. Ni a mí."* · *"Mañana, algo que no se da nunca."* (gancho del capítulo 3, sin nombrar la semilla)
7. Pensamiento: *"Sigue sin corriente. Y el teléfono, a 55."* Objetivo oculto (`objective: null`).
8. **"Fin del capítulo 2"** (`title_card`) → **portada del capítulo 3**: IMG-005 con *"Capítulo 3: El poder de las palabras"*. `next: end`.

### 4.8 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, tras el pensamiento del portal | Ve al portal de Rolando |
| E2, al recibir el cuaderno | Lleva la cuenta en tu cuaderno |
| E3, antes de los dados | Gana una página con los dados |
| E5, tras el gancho de Naranjita | Busca tu pago en un bloque |
| E6, al tocar el banner de Apklisto | Actualiza Naranjita desde Apklisto |
| E6, tras actualizar | Encuentra tu pago dentro de su bloque |
| E7, tras el último pensamiento | (se oculta) |

### 4.9 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1, E5 | Tocar el banner de Faro | *"Toca el aviso de arriba para leer el mensaje."* |
| E6 | Tocar el banner de Apklisto | *"Toca el aviso de Apklisto, arriba."* |
| E6 | Actualizar | *"Mira quién la publica y toca Actualizar."* |
| E6 | Abrir Naranjita | *"Toca Abrir, o el icono de Naranjita en el inicio."* |
| E6 | Ver el movimiento | *"Toca el movimiento de 21 000 sats."* |
| E6 | Ver el bloque | *"Toca Ver el bloque."* |
| E6 | Encontrar el pago en el bloque | *"Busca la línea resaltada en naranja."* |
| E7 | Volver a Susurro | *"Vuelve al inicio con Atrás y abre Susurro."* |

## 5. Minijuego 1: el libro de todos

**Qué enseña:** un registro que llevan muchos a la vez; comprobar antes de anotar (lo que hace un nodo); que no se puede gastar lo que no se tiene; el doble gasto; y el problema que queda abierto: con todos anotando a la vez, **¿quién decide el orden?** (Lo pregunta Faro en E3, no el minijuego.)

**Premisa** (cambio del 9 de diciembre de 2026, tras jugar): **una necesidad real**. No hay efectivo y TuZona no funciona, así que los vecinos se pagan entre ellos en **puntos**, lo que cada uno tiene en la cuenta del barrio, y cada uno lleva a mano todas las cuentas en su cuaderno (como la libreta del fiado, pero de todos). Las cuentas ya traen páginas de otras noches. Los puntos **no son pesos** (no se cambian por pesos, así no se confunden con el indicador ni con la imprenta del capítulo 1) ni sats; el minijuego dice siempre "puntos". **De dónde salen:** del premio de cada página (§6): nadie lo paga, son puntos nuevos con una regla fija que todos comprueban, y cada vez menos. Es lo contrario de la imprenta del capítulo 1.

### 5.1 Pantalla (vertical)

- **Arriba, el anuncio:** el globo de quien anuncia un pago (*"Rolando: Le paso 10 a Mayra."*). En el doble gasto, dos globos a la vez, uno a cada lado.
- **Centro, tu cuaderno** (dibujado por el motor, papel cuadriculado y letra a mano, como la libreta de objetivos): arriba, **Cuentas** (cada nombre con sus puntos); debajo, **Pagos de esta noche** (las líneas anotadas; las rechazadas no se escriben).
- **Abajo, los cuadernos de los demás:** cuatro cuadernos pequeños (Rolando, Mayra, Mercy y Yosvany). Cuando un pago se anota, cada uno muestra la misma línea con un ✓. En el doble gasto, se ve cuáles anotaron qué.
- **Botones:** **Anotar** y **No le alcanza**. En el doble gasto, tres opciones (5.3, paso 5).
- Los comentarios los hacen los vecinos, en su globo. No hay globo de Faro: Faro no está en el portal.

### 5.2 Cuentas al empezar

Vienen de tres páginas de otras noches (premio de 50 cada una: 150 puntos en total). El jugador acaba de llegar.

| | {nombre} | Rolando | Mayra | Mercy | Yosvany | Total |
|---|---|---|---|---|---|---|
| Puntos | 0 | 40 | 30 | 30 | 50 | 150 |

### 5.3 Pasos

| # | Anuncio | Correcto | Después |
|---|---|---|---|
| 1 | Mayra: *"Antes de apuntar, mira si le alcanza."* | (toque) | |
| 2 | *"Rolando: Le paso 10 a Mayra."* | **Anotar** (Rolando tiene 40) | Rolando 30 · Mayra 40. Todos los cuadernos ✓. |
| 3 | *"Mercy: Le paso 50 a Rolando."* | **No le alcanza** (Mercy tiene 30) | Mayra: *"Nadie lo apunta: Mercy no tiene 50."* · Mercy: *"Era para ver quién se fijaba."* |
| 4 | *"Mayra: {nombre}, te paso 20 para que estrenes el cuaderno."* | **Anotar** (Mayra tiene 40) | Mayra 20 · {nombre} 20. |
| 5 | **Doble gasto.** Dos globos a la vez, en las dos puntas de la mesa: *"Yosvany: Mercy, te paso 40."* y *"Yosvany: Rolando, te paso 40."* Pregunta del minijuego: *"Yosvany tiene 50. ¿Qué anotas?"* Opciones: **Anotar el de Mercy** · **Anotar el de Rolando** · **Anotar los dos** | Uno de los dos | **Los dos:** *"A Yosvany no le alcanza para los dos: tiene 50."* y se vuelve a elegir. **Uno:** se anota ese (Yosvany 10). |
| 6 | Los cuadernos de abajo se reparten: **Mercy y Yosvany** anotaron el pago a Mercy; **Rolando y Mayra**, el pago a Rolando (cada uno oyó primero el de su punta). El tuyo coincide con unos y no con otros. | (toque) | Mayra: *"Ahora los cuadernos no coinciden."* · Rolando: *"Nadie hizo trampa al apuntar: cada uno oyó uno primero."* |
| 7 | Mercy: *"¡Yo ya le di el jabón!"* · Yosvany: *"Era jarana, Mercy. Espérate."* | (toque) | Fin del minijuego. |

- Si el jugador toca **Anotar** en el paso 3: Mayra, *"Mira cuánto tiene Mercy."* y se vuelve a elegir. Si toca **No le alcanza** en un pago válido: *"Mira otra vez cuánto tiene."* No se pierde nunca; nada se puntúa.
- El jabón de Mercy es un guiño al trueque del capítulo 1 y prepara la lección de 6.2: **no entregues nada hasta que el pago esté en una página**.

**Pistas** (globo tras unos 15 s o con "?"; una por paso que espera botón): *"Mira en tu cuaderno cuántos puntos tiene quien paga."* · *"Si le alcanza, toca Anotar. Si no, No le alcanza."* · *"Yosvany tiene 50: no le alcanza para pagar 40 dos veces."*

### 5.4 Duración y versión mínima

- **Duración:** 2:30–2:45, unos 12 toques.
- **Versión mínima viable:** pasos 1, 2, 3, 5 y 6 (sin el pago de Mayra al jugador, que entonces empieza y termina con 0). Cuadernos de abajo como cuatro iconos con ✓; en el paso 6, dos con una marca y dos con otra.

## 6. Minijuego 2: minar con dados

**Qué enseña:** minar es competir por escribir la página siguiente con un trabajo que cuesta y que cualquiera comprueba de un vistazo; la página ganadora pone orden (resuelve el doble gasto); quien comprueba rechaza una página que rompe las reglas, la haya ganado quien la haya ganado; cada página lleva el sello de la anterior, y cambiar una vieja rompe todas las de encima; el premio se parte a la mitad y por eso los puntos tienen un tope.

**Modelo, simplificación consciente:** en Bitcoin no se tiran dados, se prueban números hasta dar con un resultado por debajo de un objetivo, y la probabilidad de ganar depende de cuánta potencia tiene cada minero. Los dados conservan lo esencial: es azar, cuesta intentos, nadie sabe quién ganará y comprobar al ganador es inmediato. El manual lo explica.

### 6.1 Pantalla (vertical)

- **Arriba, la regla** (tarjeta fija): *"Gana quien saque 3 o menos con dos dados."* · *"Premio: 50 puntos por página. Cada 4 páginas, la mitad."* · *"Toda página lleva el sello de la anterior."* · *"La tirada vale solo para la página tal como está escrita. Si la cambias, hay que tirar otra vez."*
- **Centro, los mineros:** cuatro tarjetas con dos dados cada una: **{nombre}**, **Rolando**, **Mayra** y **Yosvany**. Botón grande **Tirar**: un toque tira los dados de todos a la vez. **Mercy no tira:** su tarjeta, aparte, dice *"Solo comprueba"* (un nodo que no mina). Lo dice ella: *"Yo no tiro. Yo miro."*
- **Abajo, la cadena:** las páginas como hojas en fila, cada una con su número y un **sello** (dibujo de cuatro símbolos de colores que el motor deriva del contenido de la página; no es texto). Cada hoja muestra, en pequeño, el sello de la anterior.
- **Al ganar alguien:** su página se abre en grande: las líneas de pago y *"Premio para Rolando: 50"*. Botón **Comprobar**, que muestra una lista de tres puntos con ✓ o ✗: **Dados** (*"1 + 2 = 3"*), **Pagos** (*"A cada uno le alcanza"*), **Premio de quien escribe** (solo ✓ o ✗, sin cifra: el jugador lo compara con la regla de arriba). Después, **Copiar la página** o **Rechazar**.
- Los comentarios, en el globo de los vecinos; botón "?" de pistas.

### 6.2 Ronda 1 — Rolando escribe la página 4

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Mayra | *"Lo de esta noche aún no está en ninguna página. Para eso tiramos."* · *"Cada uno tira. El primero que saque 3 o menos escribe la página. Y nadie copia nada sin comprobarlo."* |
| 2 | **Tirar** ×3 | Dos tiradas sin ganador. En la tercera, Rolando saca 1 y 2. |
| 3 | Página 4 | *Rolando paga 10 a Mayra · Mayra paga 20 a {nombre} · Yosvany paga 40 a Rolando · Premio para Rolando: 50.* (Rolando escribe el pago de Yosvany que él anotó.) |
| 4 | **Comprobar** | Dados ✓ · Pagos ✓ · Premio de quien escribe ✓. |
| 5 | **Copiar la página** | La página se une a la cadena con su sello. En los cuadernos, el pago de Yosvany a Mercy se tacha donde estaba. Mayra: *"Ya hay orden: vale lo que está en la página. Si apuntaste el de Mercy, táchalo."* |
| 6 | Vecinos | Mercy: *"¿Y mis 40?"* · Rolando: *"Nunca fueron tuyos. Yosvany no tenía para los dos."* · Mayra: *"Por eso, antes de entregar nada, espera a que el pago esté en una página."* · Yosvany, en voz alta: *"Mercy, toma tu jabón. Y te paso los 10 que me quedan, por el susto."* Todos lo anotan como pendiente (le alcanza: tiene 10). **Quién paga el premio** (9 de diciembre de 2026): Yosvany: *"Oye, ¿y los 50 de Rolando, quién se los paga?"* · Mayra: *"Nadie. Son puntos nuevos: el pago por escribir la página."* · *"Así salieron todos los puntos, desde la primera página. Con regla, y cada vez menos."* (prepara la página tramposa de Yosvany). |

Si el jugador toca **Rechazar** en una página buena: *"Mira la lista: todo tiene ✓."* y vuelve a elegir.

### 6.3 Ronda 2 — La página tramposa (y la tuya)

| # | Paso | Qué pasa |
|---|---|---|
| 7 | **Tirar** ×2 | Yosvany saca 1 y 1. Página 5: *Yosvany paga 10 a Mercy · Premio para Yosvany: 50.* |
| 8 | **Comprobar** | Dados ✓ · Pagos ✓ · **Premio de quien escribe ✗**; al tocarlo: *"Desde la página 5, el premio es 25."* |
| 9 | **Rechazar** | Todos los cuadernos rechazan; la página se aparta, gris. Yosvany: *"¡Pero yo saqué los dados!"* · Mercy: *"Los dados, sí. El premio, no."* · Rolando: *"Nadie copia esa página. Tiraste para nada."* |
| 10 | **Tirar** ×3 | Ganas tú (2 y 1). Tu página 5: *Yosvany paga 10 a Mercy · Premio para {nombre}: 25.* Los demás comprueban (✓ en sus cuadernos, sin botón) y la copian. Rolando: *"Tu primera página, {nombre}."* |

Si el jugador toca **Copiar la página** en el paso 8: *"Mira el premio. ¿Qué dice la regla?"* y vuelve a elegir. Las cuentas finales: {nombre} 45 · Rolando 120 · Mayra 20 · Mercy 40 · Yosvany 0 (total 225 = 150 + 50 + 25).

### 6.4 El sello (la cadena)

| # | Paso | Qué pasa |
|---|---|---|
| 11 | Yosvany | *"¿Y si borro mi pago a Rolando de la página 4?"* Botón **A ver qué pasa**. |
| 12 | Animación | La línea se borra; el sello de la página 4 cambia; la página 5, que guardaba el sello viejo, se marca en rojo. Mayra: *"Cambiaste la página: la tirada de Rolando ya no vale. Hay que tirar otra vez."* · *"Para colarte, tendrías que volver a tirar la 4 y todas las de encima, más rápido que todos juntos."* · Rolando: *"Cada página que se pone encima hace más difícil cambiar las de abajo."* La página vuelve a como estaba. |

### 6.5 Cuántos puntos habrá (el halving)

| # | Paso | Qué pasa |
|---|---|---|
| 13 | **Predicción** (la única) | Mercy: *"Si el premio se parte a la mitad cada 4 páginas, ¿habrá un máximo de puntos?"* · Sí ✔ / No, siempre crecerá / Depende de Mayra |
| 14 | **Pasar páginas** | Tabla animada: páginas 1–4: 50 · 5–8: 25 · 9–12: 12,5 · 13–16: 6,25 · 17–20: 3,125 · *"Y así, cada vez la mitad."* Una barra *"Puntos que habrá en total"* se acerca a **400** (con la marca *"Nunca llega a 400"*) y no lo pasa: cada vez sube la mitad que la vez anterior. |
| 15 | Respuesta | Acierta: *"Eso: hay un máximo. Nunca habrá más de 400."* · Falla: *"Mira la barra: se acerca a 400 y no lo pasa."* · Mayra: *"Y no lo decido yo: lo comprueba cada cuaderno."* · *"Los puntos se pueden partir, como un bitcoin en sats. Cada vez la mitad: nunca llegan a 400."* |
| 16 | **Terminar** | Fin del minijuego. |

**Por qué estas cifras** (decidido el 9 de diciembre de 2026: con decimales, como en Bitcoin): el premio se parte a la mitad sin redondear (50, 25, 12,5, 6,25, 3,125…), así que el total, 4 × (50 + 25 + 12,5 + …), se acerca a 4 × 100 = **400** sin llegar nunca. Igual que en Bitcoin: 210 000 × (50 + 25 + 12,5 + …) se acerca a 210 000 × 100 = 21 millones; que el tope real sea 20 999 999,9769, porque Bitcoin no parte un sat, lo cuenta el manual (el juego ya no imita ese redondeo). Las cuentas iniciales (150) son las tres primeras páginas de 50, así que el total cuadra con el tope desde el principio: no hay puntos que salgan de la nada.

### 6.6 Controles, pistas, duración y versión mínima

- **Controles:** solo toques en botones grandes. Sin arrastres ni temporizador. Cada texto avanza con un toque.
- **Los dados están escritos en el guion** (recomendado, pregunta 1): cada ronda dice cuántas tiradas hay y quién gana con qué; el motor rellena las tiradas perdedoras con valores que sumen más de 3. Así el lint comprueba las cifras y los textos son fijos.
- **Pistas** (una por botón): *"Toca Tirar."* · *"Toca Comprobar."* · *"Mira la lista: si todo tiene ✓, copia la página."* · *"Hay un ✗: mira el premio. Rechaza la página."* · *"Elige lo que crees que va a pasar."* · *"Toca Pasar páginas."* · *"Toca Terminar."*
- **Accesibilidad:** con animaciones reducidas, los dados aparecen sin rodar y la barra se llena sin animación.
- **Duración:** 4:30–4:45, unos 22 toques.
- **Versión mínima viable:** ronda 1 (pasos 1–6), la página tramposa (7–9) con la ronda que gana el jugador (10: sin ella el sello no rompe ninguna página de encima; solo caería si el motor no llega, nunca por tiempo), el sello (11–12, imprescindible) y el halving (13–16) con la tabla sin animar. Dados como cuadrados con puntos; sellos como cuatro círculos de colores.

> **Exactitud (REVISAR en el manual):** (1) en Bitcoin vale la cadena con más trabajo acumulado; dos mineros pueden ganar a la vez y la red se queda con la rama que crece; el juego no lo muestra. (2) Un minero con mucha potencia gana más a menudo; los dados lo igualan. (3) Rehacer bloques "más rápido que todos juntos" es una simplificación del ataque del 51 %. (4) Lo que se comprueba de verdad es mucho más (firmas, formato, tamaño); el juego enseña tres cosas: trabajo, fondos y premio.

## 7. Ver tu transacción en un bloque: Naranjita 1.1

### 7.1 Actualizar desde Apklisto

1. Banner del sistema de Apklisto (`notify: apklisto`, `await: notification`): *"Naranjita: actualización disponible."* Objetivo: **Actualiza Naranjita desde Apklisto**.
2. Se abre la ficha de Naranjita en Apklisto: icono, **Desarrollador: Equipo Naranjita**, *"Versión 1.1"*, y **Novedades** (texto del guion): *"Ver en qué bloque está cada movimiento."* Botón **Actualizar** (en lugar de Instalar).
3. Pensamiento: *"Equipo Naranjita, como siempre. Y desde Apklisto."* (el hábito, sin sermón)
4. **Actualizar** (`await: {update: naranjita}`): "Descargando…" + "Instalando…", unos 3 s, como instalar. Luego **Abrir**.
5. Al abrirla, pantalla **Novedades de la versión 1.1** (motor, con el texto de Novedades) y botón **Seguir**. El saldo y los movimientos siguen ahí: **actualizar no borra nada**. Objetivo: **Encuentra tu pago dentro de su bloque**.

> **Gancho para el capítulo 7:** las actualizaciones falsas ("actualiza tu wallet aquí") son una estafa real. Aquí la buena llega por Apklisto y del mismo desarrollador; en el capítulo 7 llegará una por enlace.

### 7.2 Las pantallas nuevas (textos del motor)

1. **Inicio:** igual que la 1.0 (saldo y movimientos). Cada movimiento confirmado muestra debajo *"En el bloque N"*.
2. **Detalles del movimiento** (al tocarlo): *Recibido · 21 000 sats* · *Estado: Confirmado* · *Fecha* (la del capítulo 1, día anterior) · **Bloque** (número) · **Confirmaciones** (número) · **Id de la transacción** (64 caracteres hexadecimales en grupos de 4, con **Copiar**) · la dirección que recibió. Botón **Ver el bloque**.
3. **Ver el bloque:** la cadena dibujada como bloques apilados (el más nuevo arriba), con un contador *"N bloques encima"*; el bloque del jugador resaltado en naranja. Se desplaza hasta él solo. Al tocar el bloque, su **lista de transacciones** (unas pocas, con importe y una dirección abreviada `bcrt1q…`, todas generadas por el motor), con la del jugador **resaltada**.
4. **Ajustes de la app:** *"Versión 1.1 · Recibir y ver bloques. Llegarán más funciones con cada versión."*
5. **Sin banda del Simulador** (quitada el 9 de diciembre de 2026): el aviso está en Ajustes › Acerca de.

**Confirmaciones:** en Naranjita, *"Confirmaciones: N"* cuenta el bloque del pago **y** todos los de encima (como en las wallets reales: recién entrado en un bloque, 1 confirmación). El texto *"N bloques encima"* es N − 1. Los dos números los pone el motor a partir del bloque y de la altura de la cadena (sección 13, punto 3).

### 7.3 Flujo

1. El jugador toca el movimiento de 21 000 sats (`await: tx_details`). Pensamiento: *"Bloque y confirmaciones. Como las páginas del portal."* · *"Confirmaciones: el bloque de mi pago y todos los que tiene encima."* (define la palabra; no la dice ningún personaje)
2. Toca **Ver el bloque** (`await: view_block`) y después su bloque, y ve su pago resaltado entre otros (`await: find_tx`, tocar la línea resaltada). Pensamiento: *"Ahí está. 21 000 sats, entre los pagos de otra gente."*
3. **Llega un bloque nuevo** (línea `block: 1`, sin espera por tiempo: se aplica tras el toque anterior). Arriba de la cadena aparece un bloque con animación breve y las confirmaciones suben en 1. Pensamiento: *"Uno más encima. Cada vez más difícil de cambiar."*
4. **La privacidad, como semilla** (sin explicarla): pensamiento: *"Cualquiera con un nodo puede ver este bloque. ¿Y mi pago también?"* (se matiza en el capítulo de privacidad).
5. Pensamiento: *"Se lo cuento a Faro."* → `await: {app: susurro}` → E7.

**Lo que no hay en la 1.1:** enviar, comisiones, mempool, semilla. Ningún precio ni equivalente en dólares o CUP.

**Modo Simulador real** (más adelante): con conexión, bloque, confirmaciones e id salen de la regtest del curso; los textos son los mismos. # REVISAR cuando exista.

## 8. El mes y el indicador

- `inherit: [salto]`, como el capítulo 1. Es el día siguiente, en el mismo mes: el indicador muestra el mismo momento que el capítulo 1 (marzo `2026-03-sube2`, junio `2026-06` o septiembre `2026-09`), copiado con sus fuentes.
- `hud: salary` en E1 y E7. Sin indicador en el portal, en los minijuegos, en la pausa del café, en E5 ni en Naranjita.
- No hay frases por mes. Faro no vuelve a hablar del dólar: el capítulo va de otra cosa.
- **El indicador no cuenta los sats** ni los puntos del portal.

## 9. Preguntas de Faro (comprobación dentro de la historia)

No hay escena `quiz` ni `questions.yaml` en este capítulo, y el juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026). Las comprobaciones son **decisiones en el chat** (`choices`), sin nota y sin guardar nada. Todas las hace Faro en Susurro, **después** de que el jugador le cuente lo que vio. Si el jugador falla, Faro corrige en una frase y sigue.

| # | Cuándo | Pregunta de Faro | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E3 | *"¿Y por qué no apuntaste los dos?"* | Porque todos vemos en el cuaderno que solo tiene 50 ✔ · Porque Mayra lo prohibió · Porque el cuaderno de Rolando es el que manda | *"Ningún cuaderno manda, y nadie prohíbe nada. Todos ven que tiene 50: no le alcanza para los dos."* |
| P2 | E5 | *"Dime con tus palabras: ¿qué hace un minero?"* | Compite por escribir el bloque siguiente y, si gana, cobra el premio ✔ · Fabrica bitcoin cuando le hacen falta · Guarda los bitcoin de los demás | *"No fabrica bitcoin cuando quiere: los nuevos solo salen del premio, y el premio tiene regla."* · *"Tampoco guarda los de nadie. Compite por escribir el bloque siguiente."* |
| P3 | E5 | *"¿Quién decide si un bloque vale?"* | Cada nodo, comprobando las reglas por su cuenta ✔ (Faro: *"Eso. Ni el minero ni quien lo creó, que firmaba Satoshi Nakamoto."*) · El minero que lo escribió · Quien creó Bitcoin | *"Si lo decidiera el minero, Yosvany se llevaba su premio. Y quien lo creó, que firmaba Satoshi Nakamoto, tampoco manda: lo decide cada nodo, por su cuenta."* |
| P4 | E7 | *"¿Ya sabes por qué nadie puede imprimir más?"* | Porque cada nodo rechaza los bloques con más premio del que toca ✔ · Porque los mineros prometieron no hacerlo · Porque lo vigila el banco central | *"Las promesas se rompen. Y ningún banco central manda en Bitcoin."* · *"Lo que no se rompe es que miles de nodos comprueban cada bloque."* |
| P5 | E7 | *"¿Y qué quiere decir que tenga tantos bloques encima?"* | Que cambiar mi pago es casi imposible: habría que rehacer todos esos bloques ✔ · Que mi pago todavía no ha llegado · Que mi pago se envió muchas veces | *"Ya llegó, y una sola vez. Cada bloque encima es más trabajo que habría que rehacer: cuantos más, más seguro."* |

- **Respuesta correcta:** Faro contesta corto (*"Eso."*, *"Exacto."*) y sigue.
- **El orden de las opciones** varía entre preguntas (en la tabla, la ✔ va primero solo por legibilidad).
- ~~P4 **no copia** el enunciado de la pregunta 2 del diagnóstico.~~ Ya no hay prueba final que proteger (10 de diciembre de 2026); P4 queda como está.

## 10. Lo que cuenta el manual del alumno (no la historia)

Para `student-manual.md`, cuando toque:
- Satoshi Nakamoto y el 3 de enero de 2009 (bloque génesis).
- Bitcoin no parte un sat: el premio se redondea y por eso el total queda un poquito por debajo de 21 millones, mientras que los puntos del portal se parten sin límite y se acercan a 400.
- Las cifras exactas: 210 000 bloques por halving, fechas de los halvings, 20 999 999,9769 bitcoin como tope, último sat hacia 2140, unos 144 bloques al día, ajuste de dificultad cada 2016 bloques.
- Minería de verdad: prueba de trabajo, por qué gasta energía, que la mayor parte se hace fuera de Cuba. Sin promesas de ganar dinero minando.
- Nodo: qué hace falta para tener uno (disco, conexión para ponerse al día), y que un nodo no necesita minar. # REVISAR: requisitos actuales de disco y si un nodo con poda es práctico con conexión intermitente.
- Exploradores de bloques reales (por ejemplo mempool.space, que se nombra) y su riesgo de privacidad: buscar tu dirección en una web ajena dice a esa web qué dirección te interesa.
- Por qué los números de bloque de Naranjita no son los de la red principal (el Simulador; ver pregunta 2).

## 11. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, primera persona, el protagonista nunca se dibuja (como mucho, sus manos, sin rasgos que marquen género), **sin texto** (ni letreros, ni números, ni marcas), fiat desaturado y lo que anuncia el cambio en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. Referencia de estilo: IMG-003 del Prólogo. Numeración propia del capítulo. **Nada de pastillas en ninguna imagen.** A los vecinos no se les ve la cara, como en el capítulo 1.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E1 · se va la corriente | La cuadra al anochecer, justo después del apagón: casas bajas con portales y rejas a oscuras, cielo azul gris; vecinos de espaldas o de lado sacando sillas de madera o taburetes a los portales, sin rasgos detallados. Al fondo, un único portal con una lámpara recargable encendida sobre una mesa (luz cálida). Misma cuadra que IMG-002 del capítulo 1, de noche. | La luz del portal, tenue |
| IMG-002 | E2 · el portal de Rolando (y fondo del minijuego 1) | El portal de una casa de barrio, de noche, en apagón. La única luz es una **lámpara recargable** sobre una mesa de madera (luz blanca cálida, nada de bombillo ni cables). Sobre la mesa, varios **cuadernos iguales**, abiertos, del mismo tamaño; **ningún cuaderno central ni más grande** (nadie lleva el libro "oficial"). Alrededor, manos de vecinos distintos (edades y tonos de piel variados) con lápices; los vecinos, de espaldas, de lado o en penumbra, **sin rasgos**; nadie mira a cámara y a nadie se le ve la cara. Detrás, la cuadra oscura. Ninguna escritura legible: rayas. **Centro con poco detalle** en la mitad superior, porque encima va el minijuego; el motor la oscurece. | Un brillo naranja tenue en las páginas |
| IMG-003 | E3–E4 · los dados | Primer plano de la misma mesa del portal (la de IMG-002): sobre la madera, dos dados blancos sencillos, un vaso de plástico para tirarlos y unos cuadernos cerrados apilados a un lado; la lámpara recargable en el borde, encendida; una tacita de café. **Centro con poco detalle**, porque encima van las tarjetas del minijuego; el motor la oscurece. Dados sin marcas, solo puntos. | Un reflejo tenue de la lámpara |
| IMG-004 | E5 · de vuelta en casa | El cuarto del Prólogo y del capítulo 1 (misma persiana, mesita, ventilador parado), **de noche**, totalmente a oscuras salvo la luz de la pantalla del móvil, que sostienen dos manos en primer plano (pantalla vacía o borrosa). En la mesita, el hueco donde estaba la lámpara. | La pantalla del móvil, un brillo suave |
| IMG-005 | E7 · portada del capítulo 3 ("El poder de las palabras") | Sobre una acera mojada de barrio, de noche, un teléfono caído boca arriba con la pantalla rajada y apagada. Al lado, un papel doblado y un lápiz, sin nada escrito o con rayas ilegibles. No se ve a nadie. Anticipa el capítulo 3 (pierdes el móvil y aprendes la copia de seguridad) sin mostrar palabras. El título va en el guion, sobre la banda oscura del motor. | Un brillo naranja tenue en el borde del papel |

**Sin reutilizadas.** `01-melting-money/IMG-005` es solo la portada del capítulo 2 (ya se ve al final del capítulo 1): no sirve para E2 porque muestra un bombillo encendido en apagón, una cara visible y un cuaderno central que sugiere un libro maestro.

**Prescindibles si una imagen no llega:** IMG-003 (el minijuego 2 puede usar también IMG-002 de fondo) e IMG-004 (E5 puede empezar directamente en la pantalla de bloqueo con un pensamiento).

**Lo que no se encarga (lo hace el motor):** los cuadernos y sus líneas, los dados, las páginas y sus sellos, la barra de puntos, las pantallas de Naranjita 1.1 y su vista de bloques.

## 12. Iconos nuevos

Ninguno. Naranjita 1.1 conserva su icono.

## 13. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon:** los vecinos hablan con `system` (nombre delante, sin raya) en las viñetas y con textos del minijuego dentro de los minijuegos.

1. **Minijuego `type: ledger`** (el libro de todos): `labels` (Cuentas, Pagos de esta noche, Anotar, No le alcanza…), `people` (ids, nombres, uno con `player: true`), `start` (puntos de cada uno), `steps` con `say` (con `name` de quien habla), `payment` (`from`, `to`, `amount`, `text`, `valid` escrito) y `double_spend` (dos pagos, `split`: quién anotó cuál), y `hints`. Lint: los saldos escritos cuadran paso a paso; un `payment` con `valid: true` no deja a nadie en negativo y uno con `valid: false` sí lo dejaría; en `double_spend`, cada pago cabe solo y los dos juntos no.
2. **Minijuego `type: dice`** (minar con dados): `labels`, `miners` (ids; uno `player: true`), `checkers` (quien solo comprueba: Mercy), `rule` (`target: 3`, `reward: 50`, `halving_every: 4`, `first_page`), `rounds` (cada una con `rolls` antes de ganar, `winner`, `dice` del ganador, `page` con líneas y `reward`, y `valid`), `tamper` (opcional), `predict`, `schedule` y `hints`. Lint: los dados del ganador suman `target` o menos; el `reward` de cada página válida es el que da la regla para su número (la mitad cada `halving_every` páginas, sin redondear; 9 de diciembre de 2026); una página con `valid: false` tiene al menos un fallo de regla; `schedule.limit` es el tope que sale de la regla (400) y nunca se alcanza.
3. **Naranjita 1.1:**
   - Bloque `naranjita`: `version: "1.1"`, `whats_new` (texto de Novedades) y `chain: { confirmations: <entero> }`, las confirmaciones que tiene el pago del capítulo 1 al abrir el detalle (propuesta: unas 168, los bloques de unas 28 horas a 10 minutos; pregunta 2). El número de bloque e id de transacción los genera el motor (local) o la regtest (Modo Simulador real).
   - **Actualizar:** `phone.store[]` con una `version` mayor que la instalada muestra **Actualizar** en vez de Instalar. Acción nueva `await: {update: <app>}`. Una línea `await: {update: …}` ya cumplida pasa sola. Lint: solo para apps instaladas o heredadas.
   - **Acciones nuevas en `naranjita`:** `tx_details` (tocar un movimiento), `view_block` (tocar **Ver el bloque**), `find_tx` (tocar tu transacción dentro del bloque). Lint: solo con `naranjita.version` ≥ 1.1.
   - **Línea `block: <entero positivo>`:** añade bloques encima (sube las confirmaciones). Se aplica como `receive`/`confirm`, sin esperar toque.
   - `notify: apklisto` (banner del sistema para actualizaciones), si no existe ya.
4. **Capítulo jugado suelto:** sin el capítulo 1 no hay Naranjita ni pago. Propuesta: `naranjita.fallback: { receive: 21000 }`, que el motor aplica solo si no hay nada heredado (instala la 1.0 con un movimiento confirmado del "día anterior"). El guion no cambia.
5. **Mensajes del jugador sin respuesta previa:** en E3, E5 y E7 el jugador escribe primero a Faro (`speaker: player`, sin `await`), como en el capítulo 1 cuando le cuenta lo del pollo. No hace falta nada nuevo.
6. **Textos con números del motor:** en E7 el jugador dice *"Y encima tiene muchísimos bloques más"*, sin cifra, para no necesitar un placeholder nuevo. Si se quiere la cifra, haría falta `{confirmaciones}` (pregunta 4).
7. **Nada más.** Objetivos, pensamientos, pistas, notificaciones, `glitch`, `title_card`, `inherit`, imágenes de otro capítulo y `hud` ya existen.

**Nota para el canon (no se añade sin decisión):** glosario: *cadena de bloques* (preferido frente a "blockchain" en pantalla; "blockchain" solo en el manual), *minar* / *minero*, *nodo*, *bloque*, *confirmación*, *halving* (en pantalla se dice "se parte a la mitad"; "halving" solo en el manual).

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona que lee a ritmo normal (tres personas, Android de gama baja); la estimación es de 16–17 minutos (referencia; no es un límite).
- [ ] Empieza el día siguiente al capítulo 1, en el mismo mes, con el indicador de ese mes en E1 y E7.
- [ ] La historia solo avanza sola en un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro; el bloque nuevo llega con un toque.
- [ ] El panel de objetivos sigue el orden de §4.8.
- [ ] Cada acción que espera el guion tiene pista, también dentro de los minijuegos.

**Minijuegos**
- [ ] Libro de todos: anotar un pago válido actualiza las cuentas y marca ✓ en todos los cuadernos; el pago de Mercy sin fondos no se puede anotar; "Anotar los dos" en el doble gasto no se acepta.
- [ ] Libro de todos: tras el doble gasto, los cuadernos de abajo muestran que no coinciden (dos y dos).
- [ ] Dados: el ganador de cada ronda saca 3 o menos; Comprobar muestra Dados, Pagos y Premio de quien escribe; la página de Rolando se copia; la de Yosvany falla solo en el premio (50 en vez de 25) y no se puede copiar.
- [ ] Dados: al copiar la página 4, el pago de Yosvany a Mercy queda tachado y el de Rolando, válido.
- [ ] Dados: al borrar una línea de una página vieja, su sello cambia y la página siguiente se marca.
- [ ] Dados: la tabla muestra 50, 25, 12,5, 6,25, 3,125 y "Y así, cada vez la mitad."; la barra del total se acerca a 400 y no lo pasa.
- [ ] Ningún minijuego se pierde; las cifras y los textos están en el guion, no en el código.
- [ ] Los minijuegos dicen "puntos", nunca "sats", "bitcoin" ni "CUP"; dentro de ellos no habla Faro.

**Contenido**
- [ ] Faro guía todo el capítulo por Susurro; no hay guía local ni personaje nuevo en el canon.
- [ ] Faro solo sabe lo que el jugador le cuenta (el portal, el doble gasto, los dados, el bloque) y lo que hizo Faro (los 21 000 sats).
- [ ] Se responden las dos preguntas del capítulo 1: quién lleva la cuenta (todos los nodos) y por qué nadie puede imprimir más (regla del premio comprobada por cada nodo).
- [ ] Aparecen y se explican la primera vez: cadena de bloques, bloque, minar, minero, nodo, confirmación. "Halving" no sale en pantalla.
- [ ] Cifras de Bitcoin correctas: 50 al principio, mitad cada 210 000 bloques (unos 4 años), 3,125 hoy, siguiente hacia 2028, nunca más de 21 millones, un bloque cada 10 minutos de media.
- [ ] Ningún texto da precios de bitcoin ni promete ganancias, tampoco por minar.
- [ ] No aparecen "semilla", "12 palabras", "clave privada" ni "llave privada", salvo el título de la portada del capítulo 3.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Nadie nombra el Simulador ni la práctica; los cuadernos son las cuentas del barrio, una necesidad (sin efectivo y sin TuZona), no un juego.
- [ ] Queda claro de dónde salen los puntos: del premio de cada página, que no paga nadie y tiene regla.
- [ ] Ningún vecino decide por los demás: cada cuaderno comprueba.
- [ ] Ningún nombre, frase ni imagen de la película; ninguna pastilla en las imágenes; ningún banco ni mensajería real.
- [ ] `lint-content` pasa sin errores.

**Naranjita 1.1**
- [ ] La actualización llega por Apklisto, del mismo desarrollador, con Novedades; actualizar no borra saldo ni movimientos.
- [ ] El detalle del movimiento muestra bloque, confirmaciones e id; "Ver el bloque" lleva a su bloque, resaltado, con el pago del jugador resaltado dentro.
- [ ] Las confirmaciones cuentan el bloque del pago más los de encima; `block: 1` las sube en uno con una animación breve.
- [ ] Sin equivalente en dólares ni en CUP; sin banda del Simulador (el aviso, en Ajustes › Acerca de).

**Técnica**
- [ ] Funciona sin conexión.
- [ ] Jugado suelto, el capítulo crea Naranjita con un pago confirmado (sección 13, punto 4).
- [ ] Ninguna viñeta del capítulo muestra un bombillo encendido durante el apagón ni caras de vecinos.
- [ ] Animaciones fluidas en un Android de 2–3 GB.

## 15. Ganchos para capítulos futuros

- **Capítulo 3 (Las 12 palabras):** Faro cierra con *"Mañana, algo que no se da nunca."* La portada (IMG-005) anticipa el móvil perdido. Sigue en pie lo decidido: el jugador pierde el móvil con sus 21 000 sats sin copia de seguridad.
- **Capítulo 4 (Rayo):** *"Un bloque cada diez minutos es lento para pagar un café."* Lightning como respuesta.
- **Capítulo 7 (Los Agentes):** la actualización falsa por enlace (frente a la buena de Apklisto) y Naranjita Max. Yosvany puede volver como vecino que avisa de una estafa: el bromista que sabe reconocer otra trampa.
- **Capítulo 8 (Fortaleza):** cuando el premio sea casi cero, a los mineros les pagan las comisiones; "La subasta de la mempool" puede jugarse en el portal de Rolando, con los mismos cuadernos.
- **Privacidad:** *"Cualquiera con un nodo puede ver este bloque."* Se matiza en el capítulo de privacidad.
- **Nodos:** *"Computadoras de gente normal."* Idea para más adelante: que algún vecino tenga un nodo, o que el jugador monte el suyo (curso especializado).
- **Hoja de ruta de Naranjita:** la 1.1 queda como *"Recibir y ver bloques"*.

## 16. Preguntas abiertas para la persona

**Decidido (9 de diciembre de 2026):**
1. Título: **"El libro de todos"** (archivo `specs/02-everyones-ledger.md`; portada del capítulo 1, `curriculum.md`, `game-design.md` y la nota de `forbidden-terms.yaml` actualizados).
2. **Faro guía el capítulo** por Susurro; no hay guía local. Teresa desaparece: el portal es de Rolando, "los cuadernos" son un invento de Mayra y las explicaciones las da Faro en las pausas (E3) y después (E5, E7). Faro sigue sabiendo solo lo que el jugador le cuenta.
3. Yosvany se queda con ese nombre.
4. Duración: 16–17 minutos, aceptada. (Desde el 9 de diciembre de 2026, la duración es solo una referencia en todos los capítulos.)
5. Revisión del 9 de diciembre de 2026 aplicada: viñeta nueva para E2, cuarta regla de los dados, "Si está confirmado, está en un bloque", nuevo orden de recorte (sustituido el 9 de diciembre de 2026: no se recorta nada por tiempo) y los menores.
6. Tras jugar (9 de diciembre de 2026): los cuadernos son una necesidad (sin efectivo y sin TuZona, las cuentas del barrio se llevan a mano), no un juego de Mayra. Se queda la unidad "puntos"; el premio no lo paga nadie: son puntos nuevos con regla (Yosvany lo pregunta en la ronda 1).

8. **Un guiño en el portal** (decidido por la persona, 10 de diciembre de 2026; `specs/easter-eggs.md`): en `s3-dados`, un cuadrito en la pared del portal (pieza del kit `cuadrito-pared`, entre la persiana y la columna). **Es tocable y opcional** (cambio de la persona, 10 de diciembre de 2026): ninguna línea lo anuncia y la historia no espera. Si el jugador lo toca, se abre la placa con la frase de José Martí `marti-hacer` (*"Hacer, es la mejor manera de decir."*; José Martí, "Propósitos", 1881) y su firma (`hotspots`, esquema §8.5). Sin comentario. El manual lo cuenta en "Un guiño en el barrio", con un "si te fijaste". No suma a la duración.

**Resueltas con la aprobación (9 de diciembre de 2026):** se siguen las recomendaciones.
1. **Dados escritos o al azar.** **Recomendación:** escritos en el guion (quién gana cada ronda y con qué), con tiradas perdedoras de relleno. Así los textos son fijos ("Ganó Rolando"), el lint comprueba la regla y la trampa de Yosvany sale siempre.
2. **Números de bloque y confirmaciones.** **Recomendación:** confirmaciones realistas para un día de diferencia (unas 168, escritas en el guion) y número de bloque generado por el motor en el rango de la regtest, coherente con la dirección `bcrt1q`; el manual explica por qué no coincide con la red principal. *En el guion:* 197 confirmaciones, porque entre el pago del capítulo 1 (hacia la 1:57 de la tarde) y E6 (10:40 de la noche del día siguiente) pasan unas 32 horas y 43 minutos, unos 196 bloques, más el del pago.
3. **La energía en un país con apagones.** **Recomendación:** decirlo una vez, con honestidad (E5, paso 9): minar cuesta mucha electricidad, aquí casi nadie mina, y ese gasto es lo que hace cara la trampa.
4. **¿Cifra de confirmaciones en el chat con Faro?** **Recomendación:** no, frase sin número, para no añadir el placeholder `{confirmaciones}`.
5. **"Puntos del portal"** como unidad del minijuego. **Recomendación:** sí; "fichas" se confunde con el dominó y "frijoles" ya es del capítulo 4.
6. **Portada del capítulo 3** (IMG-005, el móvil roto en la acera). **Recomendación:** sí; anticipa la pérdida sin contarla. Alternativa más suave: un papel doblado y un lápiz sobre una mesa, sin móvil.
7. **Naranjita 1.1 = "ver bloques".** **Recomendación:** suficiente; enviar se queda para la 4.0 (capítulo 8) y la semilla para la 2.0 (capítulo 3).
