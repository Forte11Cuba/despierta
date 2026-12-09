# Spec del capítulo 6: "La plaza"

> **APROBADA el 9 de diciembre de 2026** (tercera versión del borrador, revisada en sus dos primeras versiones). Al aprobarla, la persona decidió: el icono de Mostrón es **un troll verde fuertote**, dibujo propio; la vista "Comparar" **pasa al capítulo 7**; los números de tarjeta del chat son **completos, ficticios y empiezan por 0000**; y el resto de preguntas abiertas se cierran con la recomendación de la spec, salvo la cifra `usd_btc`, que queda con `# REVISAR`. Antes, el mismo día: Rolando abrió un canal con lo que le sobró de la turbina y se lo gastó antes del apagón; el permiso del equipo de Mostro cubre también el diseño; se quitó la libreta del minijuego 1; el precio de Crear orden lo rellena el juego; el capítulo 7 se sigue llamando "Los Agentes" por ahora; la app se llama **Mostrón**; Mayra cambia sats "desde hace unos meses"; se acepta que se pueda deducir el precio de bitcoin; el canal se cuenta con **cubos de agua**; el falso soporte pasa al capítulo 7; la duración no pasa de 16 minutos. Continuidad con el capítulo 5 aprobado: **Rolando no puede sacar sus dólares de Happy Pay**, la mint de Kiko sigue funcionando y el jugador llega con 7 798 en Naranjita y 500 en fichas. La sección 16 queda como registro de decisiones.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/06-the-plaza/script.yaml`, pregunta 13) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 5; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Referencia técnica:** **Mostrón** imita los flujos, las etiquetas cortas y el aspecto de **Mostro** (cliente `MostroP2P/app`, v2.1) **con código propio**, sin copiar código, archivos de textos ni piezas gráficas (su licencia es AGPL-3.0 y Despierta es MIT) y **sin la mascota de Mostro**. El diseño (paleta, disposición y etiquetas cortas) lo cubre el permiso del equipo de Mostro (sección 7.10). Los estados siguen los nombres del protocolo de Mostro. Fuentes: el manual en español de Mostro (`MostroP2P/docs-spanish`), el protocolo (mostro.network/protocol), el demonio (`MostroP2P/mostro`, `settings.tpl.toml`) y la app v2.

## 1. Resumen

El capítulo 5 cerró con Rolando, que no puede sacar de **Happy Pay** los 100 dólares que le mandó su hijo: *"Se acabó la HappyCoin. ¿Dónde se compran sats sin dejárselos a nadie guardados?"* Faro: *"Entre personas. Sin dejarle tus sats guardados a nadie."* · *"Mañana, la plaza."*

1. **La pregunta de siempre.** Por la mañana, Rolando le escribe al jugador: quiere sats suyos, tiene hueco en su canal y **Mayra** (guía local, pregunta 5) lo ha citado en su portal, porque ella compra y vende sats por pesos. Antes de ir, Faro hace la pregunta del capítulo: *"Si le compras a alguien que no conoces, ¿quién paga primero?"*
2. **La lata con candado** (minijuego 1, plano "mesa"). Mayra cambia sats por pesos **desde hace unos meses**, con gente de toda Cuba, por **Mostrón**. Con frijoles, billetes y una lata enseña **la garantía**: quien vende mete sus sats en la lata **antes** de que le paguen; siguen siendo suyos, pero ya no los puede gastar. Cuando llegan los pesos, abre la lata hacia quien compra. Si no pagan, vuelve. La llave la tiene el nodo: decide las peleas y podría abrir la lata hacia su lado.
3. **Comprar.** El jugador instala Mostrón y compra **1 500 sats** a un desconocido con muchas calificaciones: toma la orden, da una factura de Naranjita, ve que **los sats ya están bloqueados**, paga los pesos por **TuZona** a la tarjeta que le pasan **por el chat**, toca **"Ya envié el pago"** y recibe 1 495. Califica.
4. **Vender.** Por la tarde, la tía escribe: la abuela necesita pesos hoy; que venda 5 000 sats y ella se los repone (pregunta 8). El jugador **publica una orden de venta** y, cuando la toman, **bloquea sus sats** con Naranjita. Quien la toma, **Sijú Amable**, tiene **★ 3,8**, con 2 calificaciones, y empezó este mes. Pide **seguir por QueHay**, marca *"Ya envié el pago"* y manda **un comprobante de TuZona** con prisa. En los Movimientos de TuZona **no ha llegado nada**.
5. **La disputa** (jefe final, minijuego 2, plano "teléfono"). El jugador no libera. Sijú **abre una disputa**. Un **árbitro** del nodo pide pruebas. El jugador manda **sus Movimientos** (la prueba que sale de su banco) y entiende que, aunque el comprobante estuviera perfecto, una foto no es un pago. Sijú no manda la confirmación de su banco. El árbitro **cancela**: los 5 015 sats **nunca salieron** de Naranjita.
6. **La venta buena.** La orden cancelada no vuelve al libro: el jugador publica otra. La toma alguien con **214 calificaciones**. Los pesos aparecen **en sus Movimientos**, no en una foto. El jugador libera.
7. **Faro lo ordena y cierre.** Primero se bloquea, después se paga, y solo se libera lo que ves en tu banco. Rolando, de noche, con sus sats: *"Los primeros que compro yo. Con mis pesos."* Gancho del capítulo 7: el que quiso engañar sigue por ahí, con otro nombre.

**Duración:** objetivo 15 minutos; contada paso a paso, **≈ 15:45**, con techo de 16 (sección 4.0).

**El mes se hereda** (`salto`). Cambia el indicador y **los pesos de cada orden** (sección 10).

**Regla de ritmo:** la del Prólogo. Nada avanza solo por tiempo; los minijuegos no tienen cronómetro. Las contrapartes contestan cuando el guion lo dice, tras una acción del jugador. Las únicas esperas son de interfaz (≤ 1 s): "Bloqueando…", "Liberando…". **Mostrón no muestra cuentas atrás** aunque la app real las tenga (sección 7.6, pregunta 9).

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. Los pesos, los sats y las estafas son de verdad dentro de la historia. **Mostro** se nombra solo en Mostrón › Ajustes › Acerca de y en el manual; dentro de la historia, la app es Mostrón.

**Faro solo sabe lo que el jugador le cuenta.** No sabe de Mostrón ni de Sijú hasta que se lo dicen; de Mayra, solo que "compra y vende" (se lo dice el jugador en E1). Sí sabe, en general, cómo se compra entre personas sin custodia (igual que en el capítulo 4 nombró Lightning) y lo de Rolando en Happy Pay (se lo contó el jugador en el capítulo 5).

**Se comercia a distancia** (la portada, `05-the-blackout/IMG-006`): las contrapartes no son del barrio y **nunca se dibujan**. Solo existen en la pantalla, por su alias y su reputación. Lo que pasa en el barrio (Mayra, Rolando) es lo que enseña; lo que pasa en Mostrón, con desconocidos, es lo que se practica.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *comprar y vender bitcoin entre personas con Mostro, sin KYC, y saber qué hacer si hay una disputa.*

Al terminar el capítulo, el jugador:

1. **Sabe el problema del P2P:** entre desconocidos, quien paga primero se arriesga. *Se comprueba:* P1.
2. **Explica la garantía:** quien vende bloquea sus sats **antes** de que quien compra pague; no salen de su wallet mientras están bloqueados, pero no los puede gastar; si la operación se cancela, se desbloquean; si se completa, van a quien compra. Protege sobre todo a quien compra; a quien vende le basta con no liberar hasta ver los pesos. *Se comprueba:* P2 (qué pasa si no pagan) en el minijuego 1, la compra de E3 (paga solo cuando ve los sats bloqueados) y la pregunta 6 del diagnóstico en la prueba final (a quién protege).
3. **Compra sats a otra persona:** toma una orden, da una factura de su wallet, espera a que los sats estén bloqueados, paga los pesos con los datos que le pasan por el chat, marca "Ya envié el pago" y recibe. *Se comprueba:* E3.
4. **Vende sats a otra persona:** publica una orden, bloquea sus sats, pasa sus datos de pago por el chat y **solo libera cuando ve los pesos en su propio banco**. *Se comprueba:* E4 y E6.
5. **Lee la reputación:** estrellas, **número de calificaciones** y **desde cuándo**; desconfía de las cuentas nuevas con precios demasiado buenos; sabe que el alias cambia en cada operación, así que el nombre no vale. *Se comprueba:* elige vendedor en E3 (la tarjeta barata no se puede tomar); lo ve con Sijú y Manjuarí.
6. **Sabe qué hacer si el otro no cumple:** no liberar sin ver el pago; atender una disputa dentro de la app; aportar pruebas que salen de su banco, nunca las 12 palabras. Quien resuelve la disputa decide a quién van los sats bloqueados. *Se comprueba:* minijuego 2.
7. **Reconoce las estafas típicas del P2P:** el **comprobante falso** (una foto no es un pago, aunque esté perfecta), **pedir salir de la app** (fuera no hay garantía ni árbitro) y **la prisa**. *Se comprueba:* E4 y P3.
8. **Sabe por qué esto no es custodia y dónde sí confía:** Mostrón no guarda saldo de nadie ni pide nombre ni teléfono; pero el nodo tiene la llave: decide las disputas y, en teoría, podría quedarse lo bloqueado. Por eso se elige un nodo de confianza. *Se comprueba:* minijuego 1 (la llave); P4.

**Fuera del alcance:** montar un nodo, elegir nodos y relays, Nostr (solo el manual); la fianza antiabuso; operar como vendedor habitual (curso "P2P avanzado y Mostro"); el falso soporte, las apps falsas y las estafas fuera del P2P (capítulo 7); comprar o vender por la cadena (capítulo 8); **comprar liquidez o ampliar canales** (no se habla de ello); fijar uno mismo el precio de una orden (lo rellena el juego; el manual lo cuenta). **El precio de bitcoin** se puede deducir de las órdenes (decidido), pero **nadie lo comenta** ni dice que vaya a subir; el manual dice que sube y baja cada día y de qué fecha es la cifra del juego (sección 10).

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 6 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja. |
| `guide` | **Faro**, en Susurro: E1 y E7. |
| `counterpart` | Las contrapartes de Mostrón, con el alias de **cada operación**: **Tocororo Puntual** (E3), **Sijú Amable** (E4–E5), **Manjuarí Serio** (E6). Solo escriben en el chat de la operación. |
| `system` | Narración de viñetas, avisos y voces con raya (*"Mayra: —…"*). Con `from`, los vecinos y la familia en TeVeoTodus, y **el árbitro** en el chat de la disputa (`from: Árbitro`, pregunta 11). |

**Mayra** (**guía local**, pregunta 5): la de la libreta con elástico. En el capítulo 2 llevaba las cuentas; ahora, **desde hace unos meses**, cambia sats por pesos con gente de toda Cuba sin moverse de su portal. Ordenada, desconfiada con método: *"Yo no me fío de nadie. Por eso uso la lata."* Nunca pide las palabras ni toca el teléfono de nadie. Seña: **libreta con elástico** (avatar `sign-mayra`, ya en el kit; la libreta no sale en el minijuego), **pulsera de cuentas** y **moño**. De espaldas o de perfil. Habla en la viñeta y en el minijuego 1 (`system` con raya) y en banners durante E3.

**Rolando** (decidido el 9 de diciembre de 2026): en el capítulo 4 pagó a Tomás por la cadena; **con lo que le sobró de la turbina abrió un canal con el nodo de Naranjita, como el jugador, y se lo gastó en el mercado antes del apagón**, así que su cubo tiene hueco para recibir lo que compre. Sus ahorros, los 100 dólares del hijo, estaban en Happy Pay (capítulo 5: *"Yo, lo mío, en dólares"*), y no los puede sacar. Ahora quiere sats **suyos** y los compra **con pesos**. Lo cuenta él, en una línea: *"Con lo que me sobró de la turbina abrí un canal, como tú. Se me fue en el mercado antes del apagón: el cubo tiene hueco."* Hace de comprador en la mesa y compra los suyos con Mayra al lado, fuera de cámara. Seña: taza de peltre; manga de cuadros.

**La tía** (*Familia*) y **la abuela** (no sale, no habla): la tía escribe en E4.

**Las contrapartes** (`counterpart`, nunca se dibujan; avatar de color con un animal geométrico que pinta el motor). **El alias sale de cada operación**, como en Mostro: es un animal de Cuba con un adjetivo, **cambia en cada operación, también para la gente honrada**, y **no aparece en las tarjetas del libro**: solo al tomar o ser tomado, en el chat y en la operación. Lo que se ve en el libro es la reputación.

| Alias (solo en su operación) | Operación | Reputación | Qué hace |
|---|---|---|---|
| **Tocororo Puntual** | Le vende al jugador (E3) | ★ 4,8 · 87 calificaciones · desde hace unos 10 meses | Honrado y escueto. Bloquea, pasa su tarjeta por el chat, libera en cuanto ve los pesos. |
| *(sin alias: no se llega a tomar)* | Orden de venta en el libro (E3, cebo) | ★ Nuevo · **−6 %** | La tarjeta barata de una cuenta sin calificaciones (sección 7.3). |
| **Sijú Amable** | Toma la orden de venta del jugador (E4–E5) | **★ 3,8 · 2 calificaciones · desde este mes** | Simpático, con prisa. Pide QueHay, manda un comprobante falso y abre una disputa. Contraparte de la historia, no un Agente (pregunta 12). |
| **Manjuarí Serio** | Toma la orden de venta del jugador (E6) | ★ 4,9 · 214 calificaciones · desde hace unos 20 meses | Paga por TuZona y espera sin apurar. |

> **Exactitud:** en Mostro el primer voto cuenta la mitad, así que **dos votos de 5 dan ★ 3,8** (no ★ 5,0): una sola reseña no puede anclar una reputación perfecta. La tarjeta del libro muestra estrellas, **calificaciones recibidas** (no operaciones) y **"desde {mes año}"**; con cero calificaciones, **"★ Nuevo"**. Mostrón usa ese formato: *"★ 4,8 · 87 calificaciones · desde mar 2026"*, con el mes que calcula el motor a partir del mes heredado. # REVISAR si la pantalla **Bloquear tus sats** de la app real muestra de quien toma la orden las calificaciones y el "desde", o solo el alias y las estrellas. Si solo muestra estrellas, Mostrón enseña solo *"★ 3,8"* y la lección de E4 se apoya en esa cifra (pregunta 18).

**El árbitro** (`system`, `from: Árbitro`; en la app real, *resolutor*, pregunta 4): quien resuelve las disputas en el nodo. Habla con cada parte **por un chat aparte**, formal y corto, de usted. **Nunca pide las 12 palabras ni escribe fuera de Mostrón.**

**Voz de Faro:** la de siempre. En E1 plantea el problema con una pregunta; en E7 ordena. Nunca habla de sí con género.

**Variantes de género:** Sijú trata al jugador con confianza: *"Dale, amigo, libera ya, que me voy."* (`m`) / *"Dale, amiga, libera ya, que me voy."* (`f`) / *"Dale, libera ya, por favor, que me voy."* (`n`). Lo mismo en todo texto que se refiera al jugador.

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Susurro | Instalada | E1 y E7 (Faro). |
| TeVeoTodus | Instalada | Privado de Rolando (E1), *Familia* (E4, E6). |
| Apklisto | Instalada | E3: instalar **Mostrón**. |
| **Naranjita** | Heredada **1.3** (Lightning), sin versión nueva (pregunta 16) | E3: la factura para recibir. E4 y E6: pagar el bloqueo de Mostrón, que se ve como **"Pendiente · retenido por Mostrón"** hasta que se libera o se cancela (sección 7.7). |
| **Mostrón** (nueva) | Se instala en E3 | La app P2P: libro, tomar y crear órdenes, bloquear, chat, "Ya envié el pago", liberar, calificar, disputa. Sección 7. |
| **TuZona** | Instalada | **Hoy funciona** (lenta, con su ruedita de un segundo): transferir pesos (E3) y **Movimientos** (E4, E5, E6). |
| Marañón | Instalada (capítulo 5), **500 sats en fichas de La Esquina** | Sin uso. |
| QueHay | **No se instala** | Solo se nombra: Sijú pide seguir por ahí. |

## 4. Flujo completo

```
E1 La mañana: Rolando quiere sats suyos (su cubo tiene hueco); Mayra lo ha citado → Faro: "¿quién paga primero?" (P1)
E2 El portal de Mayra (IMG-001) → minijuego 1 "La lata con candado" (mesa): quién paga primero, bloquear, pagar, contar, liberar, si no paga (P2), la llave
E3 Comprar: instalar Mostrón → libro (la tarjeta "Nuevo −6 %" no; la de 87 calificaciones sí) → tomar orden → factura de Naranjita → "Los sats están bloqueados" → tarjeta por el chat → TuZona → "Ya envié el pago" → recibido 1 495 → calificar
E4 Vender: la tía y la abuela → crear orden de 5 000 → la toma Sijú (★ 3,8) → bloquear (Naranjita: pendiente) → "¿por QueHay?" → tu tarjeta por el chat → "Ya envié el pago" + comprobante + prisa → TuZona › Movimientos: nada de él → no liberar → Sijú abre una disputa
E5 La disputa: minijuego 2 "Las pruebas" (teléfono): tus Movimientos como prueba, "aunque estuviera perfecto, la foto no es el pago" → Sijú no prueba nada → cancelada: los sats nunca salieron
E6 La venta buena: publicar otra orden → Manjuarí Serio (★ 4,9 · 214) → bloquear → tu tarjeta → pesos en Movimientos → liberar → pesos a la abuela (pensamiento)
E7 Faro lo ordena (P3, P4) → Rolando con sus sats (IMG-002) → gancho del capítulo 7 → "Fin del capítulo 6" → portada del capítulo 7 (IMG-003)
```

### 4.0 Duración, contada paso a paso

**Regla:** 5 s por mensaje, línea o pensamiento; 6 s por toque o paso en una app (abrir, elegir un campo, confirmar); 8 s por decisión con opciones. Los fallos se suman aparte; la navegación ya va incluida en los toques.

| Escena | Pasos (segundos) | Total |
|---|---|---|
| E1 | Inicio e indicador 5 · Rolando, 3 mensajes 15 · abrir Susurro 6 · jugador 1 mensaje 5 · Faro plantea 5 · P1 8 · Faro, 3 mensajes 15 · objetivo 5 | **1:04** |
| E2 | Viñeta, 4 líneas 20 · cierre: 1 línea y objetivo 10 | **0:30** |
| Minijuego 1 | Entrada 5 · quién paga primero 18 · bloquear 16 · Rolando paga y contar 18 · liberar 11 · si no paga y P2 18 · la llave 15 · fin 5 | **1:46** |
| E3 | Apklisto: abrir, buscar, instalar 18 · abrir Mostrón y primera vez 11 · mirar el libro 8 · elegir tarjeta y Mayra 11 · detalle, pensamiento, Tomar orden 16 · Naranjita: abrir, Recibir, Por Lightning, importe, Crear, Copiar 36 · Mostrón: volver, Pegar, Enviar 18 · bloqueado y Mayra 10 · chat 11 · TuZona: abrir, transferir, confirmar 18 · Mostrón: volver, Ya envié el pago 12 · Tocororo, completada, Naranjita 15 · calificar 8 · pensamiento 5 | **3:17** |
| E4 | Transición 5 · *Familia*: abrir, tía, jugador 16 · pensamiento y objetivo 5 · crear orden: abrir, +, Vender, 5 000, Publicar 30 · tomada: banner, leer, pensamiento 16 · bloquear: Abrir en mi wallet, Pagar, volver, línea 23 · chat: abrir, Sijú 2 mensajes 16 · QueHay: elegir 8 · mandar tarjeta 6 · Sijú: marca, comprobante, prisa 15 · pensamiento y objetivo 5 · TuZona: abrir, Movimientos, pensamiento 17 · Mostrón: volver, Sijú 1 mensaje 11 · esperar: elegir 8 · disputa abierta 10 · pensamiento y objetivo 5 | **3:16** |
| Minijuego 2 | Chat, Disputas, árbitro 2 líneas 22 · adjuntar: abrir, elegir 14 · pensamiento 5 · mensaje del jugador 6 · árbitro 2 líneas, pensamiento 15 · fallo: Mostrón, Naranjita, pensamiento 15 · pensamiento de Sijú 5 | **1:22** |
| E6 | Pensamiento 5 · +, Publicar 12 · tomada: banner, pensamiento 11 · bloquear: Abrir, Pagar, volver 18 · mandar tarjeta 6 · Manjuarí y marca 10 · pensamiento 5 · TuZona: abrir, Movimientos 12 · Mostrón: volver, Confirmar, Sí, completada 23 · pensamiento 5 · pensamiento de la abuela 5 | **1:52** |
| E7 | Abrir Susurro 6 · jugador 2 mensajes 10 · Faro 1 mensaje 5 · P3 18 · P4 18 · Faro 1 mensaje 5 · viñeta de Rolando 15 · Faro 2 banners 10 · pensamiento 5 · fin y portada 5 | **1:37** |
| **Suma** | | **14:44** |
| Fallos probables (≈ 6 de: quién paga primero, contar, la tarjeta barata, QueHay, cancelar, intentar liberar, prueba equivocada, P1–P4) | ≈ 6 × 10 s | **+1:00** |
| **Total realista** | | **≈ 15:45** |

**Recortado ya** respecto a la segunda versión: la libreta del minijuego 1 (decidido), la vista "Comparar" del minijuego 2 (pasa al capítulo 7; queda el comprobante en la foto y el pensamiento *"Aunque estuviera perfecto…"*, pregunta 19), la pregunta de Faro sobre la reputación (se comprueba al elegir vendedor en E3), el grupo del barrio de E1 (Mayra cita a Rolando y él lo cuenta), calificar en E6 y el mensaje de la tía en E6. Del primer borrador ya se habían quitado el falso soporte, la cocina de E4 y la rama "si hay pelea".

**Orden de recorte** si las pruebas pasan de 16: (1) la tarjeta barata del libro (pregunta 15); (2) la viñeta de Rolando en E7 pasa a dos banners suyos; (3) en E4, la opción de cancelar se quita del guion (el enlace sigue, sin pensamiento). **No se recortan:** la lata antes de pagar, la llave del nodo, comprar con la garantía, bloquear al vender, la foto frente a los Movimientos, no salir de la app, la disputa y la venta buena con "solo liberas cuando lo ves en tu banco".

No hay derrota ni bucle. Los minijuegos no se pierden. **El jugador no puede liberar a Sijú** (pregunta 10): si lo intenta, Mostrón pide confirmar y el pensamiento lo frena.

### 4.1 E1 — La mañana

1. **Pantalla de inicio** (8:30, 78 %: hay corriente y datos). Indicador (`hud: salary`). Banner de TeVeoTodus, privado de **Rolando**:
   - *"Quiero sats. Míos. Que no me los guarde nadie."*
   - *"Con lo que me sobró de la turbina abrí un canal, como tú. Se me fue en el mercado antes del apagón: el cubo tiene hueco."*
   - *"Mayra compra y vende sats por pesos. Me citó a las diez en su portal. ¿Vienes?"*
2. **Susurro.** Jugador: *"Rolando quiere comprar sats con sus pesos. Una vecina, Mayra, compra y vende, y lo ha citado."*
3. Faro: *"Antes de ir. Le compras a alguien que no conoces, de otra provincia. ¿Quién paga primero?"* → **P1** (sección 9).
4. Faro, una idea por mensaje:
   - *"Si paga uno primero, se arriesga ese."*
   - *"Para eso hay quien se pone en medio y lo guarda todo. Ya viste cómo le fue a Rolando."*
   - *"Hay otra forma: nadie te guarda los sats, y no hace falta fiarse del otro. Ve, y fíjate en quién paga primero."*
5. Objetivo: **Ve al portal de Mayra**.

### 4.2 E2 — El portal de Mayra

1. **Viñeta IMG-001:** el portal de Mayra por la mañana. `system`:
   - *"Mayra: —Desde hace unos meses cambio sats por pesos. Con gente de toda Cuba, sin moverme de aquí."*
   - *"Mayra: —Pero lo primero no es la app; es el problema. Tú vendes y Rolando compra. Hagan como que él está en Santiago."*
   - *"Rolando: —¿Y quién paga primero?"*
   - *"Mayra: —Eso. A la mesa."*
2. → **Minijuego 1** (sección 5).
3. Al terminar: *"Mayra: —Eso es Mostrón. Lo demás son botones. Bájala de Apklisto y, la primera vez, poquito."* Objetivo: **Compra tus primeros sats en Mostrón**.

### 4.3 E3 — Comprar

Entero en la sección 7.3. En el portal de Mayra (10:20, 74 %): el jugador usa su teléfono con Mayra al lado. Mayra comenta en banners del motor con su seña (*"Mayra: —…"*, sin salir del teléfono), como Tomás en el capítulo 4. Al final, pensamiento: *"Ahora Rolando compra los suyos. Con Mayra al lado."*

### 4.4 E4 — Vender

1. Pantalla de inicio (16:10, 61 %), con `system`: *"Por la tarde, en casa."*
2. **TeVeoTodus, *Familia*.** Tía: *"La abuela necesita pesos hoy y no tengo cómo mandárselos. ¿Vendes 5 000 sats y se los pasas? Yo te los repongo."* · Jugador: *"Dale. Hoy aprendí cómo."*
3. Pensamiento: *"Ahora me toca vender. A un desconocido. La lata la cierro yo."* Objetivo: **Vende 5 000 sats en Mostrón**.
4. **Mostrón** → **+** → **Crear orden** (sección 7.4): **Vender** · **5 000 sats** · *"Recibes {cup} CUP"* (lo rellena el juego) · TuZona (único método, ya marcado) → **Publicar orden**. *"Esperando a que alguien tome tu orden."*
5. Banner de Mostrón: *"Tomaron tu orden."* → *"Esperando la factura del comprador…"* (≈ 1 s) → **Bloquear tus sats**, con *"Comprador: Sijú Amable · ★ 3,8 · 2 calificaciones · desde {mes actual}"* (pregunta 18). Pensamiento: *"Tres coma ocho. De dos calificaciones, y empezó este mes. Ojo."*
   - **Cancelar operación** está disponible, y cancelar ahora **no es un error**: todavía no ha bloqueado, se cancela sin que la otra parte lo acepte y no pasa nada. Si lo toca: *"¿Cancelar operación? La operación aún no ha comenzado: se cancela sin que la otra parte lo acepte."* → **Volver** / **Sí, cancelar** → con Sí, pensamiento: *"Podría cancelar, y estaría en mi derecho. Pero hasta que yo libere, no se lleva nada. Sigo, con cuidado."* y vuelve (variable `quiso_cancelar`). El guion no completa la cancelación para no perder la lección; el manual dice que es una opción buena.
6. **Abrir en mi wallet** → Naranjita con la factura ya puesta: *"5 015 sats · Mostrón"* → **Pagar** → movimiento *"Pendiente · retenido por Mostrón"* (sección 7.7) → vuelta a Mostrón: *"Tus sats están bloqueados. Pásale tus datos de TuZona por el chat."*
7. **Chat de la operación** (cabecera *"Sijú Amable · Le vendes 5 000 sats"*). Sijú:
   - *"Hola!! Ya vi que bloqueaste, gracias."*
   - *"¿Seguimos por QueHay? Aquí los mensajes se demoran. Mi número es el 5…"* (el motor corta el final)
8. Opciones: **"Mejor seguimos por aquí."** ✔ · **"Dale, te escribo."** → pensamiento: *"Espera. Fuera de Mostrón no hay lata ni árbitro."* → vuelve (variable `quehay_tentado`). Jugador (autocompletado): *"Mejor seguimos por aquí. Mi tarjeta de TuZona: {mi_tarjeta}."* (número completo y ficticio, sección 8)
9. Mostrón: **"Sijú Amable marcó: Ya envié el pago."** · Sijú: **foto** de un comprobante de TuZona (dibujado por el motor, sección 7.8) · *"Dale, amigo, libera ya, que me voy de viaje y me quedo sin datos."* (`m`/`f`/`n`, sección 3)
10. Mostrón, fijo en la operación: *"Confirma que recibiste {cup} CUP. Revisa tu cuenta de TuZona antes de liberar."* Pensamiento: *"La foto no es el pago. El pago es lo que llega a mi banco."* Objetivo: **Comprueba si te llegaron los pesos**.
11. **TuZona** → **Movimientos** (`await: tuzona_movements`): el último movimiento es **el pago a Tocororo de esta mañana**. **Ningún ingreso.** Pensamiento: *"Lo que pagué esta mañana. De él, nada."*
12. Vuelta a Mostrón. Sijú: *"TuZona está lentísima hoy. Libera, que yo pagué. Mira el comprobante."*
13. Opciones (**la prisa**):
    - **"No me ha llegado nada. Espero a verlo en mi banco."** ✔
    - **Confirmar y liberar sats** → hoja: *"¿Liberar los sats? No se puede deshacer. Libera solo si el dinero ya está en tu cuenta."* · **Sí, liberar** / **Volver** → con Sí, pensamiento: *"No. No lo veo en mi banco. Y si libero, ya no hay lata."* → vuelve (variable `casi_libera`). Con Sijú, liberar no se completa nunca (pregunta 10).
14. Sijú: *"Pues abro una disputa. Me estás robando."* · Mostrón: **"Sijú Amable abrió una disputa."** La operación pasa a **En disputa** (chip `DISPUTA`): *"Tus sats siguen bloqueados. Un árbitro revisará el caso."*
15. Pensamiento: *"¿Que yo le robo a él?"* Objetivo: **Resuelve la disputa**.

> **Exactitud:** en Mostro, quien vende paga una *hold invoice* (factura retenida): el pago queda detenido por el camino de Lightning hasta que quien vende libera (el nodo la cobra y paga la factura de quien compra) o se cancela (el pago se deshace y los sats nunca salieron). "No salen de tu wallet" es lo que dicen la app y el manual de Mostro; técnicamente es un pago pendiente del canal, y mientras dura esa cantidad no se puede gastar. **Comisión:** cada nodo pone la suya; con **0,6 % a medias**, quien vende bloquea 5 000 + 15 = **5 015** y quien compra recibe 5 000 − 15. **Cancelar sin la otra parte solo se puede antes del bloqueo**; después, solo de mutuo acuerdo o con disputa. **Liberar** solo se puede después de "Ya envié el pago" o en disputa. **La disputa** la puede abrir cualquiera de las dos partes con los sats bloqueados. No existe "rechazar a quien toma". El chat se abre cuando los sats están bloqueados, y **los datos de pago van por el chat**, nunca en la orden pública.

### 4.5 E5 — La disputa

Entera en la sección 6.

### 4.6 E6 — La venta buena

1. Mostrón, tras el fallo: tarjeta **"Cancelada por el árbitro"** · *"Tus sats siguen en tu wallet."* Pensamiento: *"La orden no vuelve sola. Publico otra."* Objetivo: **Vende 5 000 sats en Mostrón** (vuelve).
2. **+** → **Crear orden**: el formulario recuerda los datos de la última (simplificación del juego, pregunta 17) → **Publicar orden**.
3. Banner: *"Tomaron tu orden."* → **Bloquear tus sats**: *"Comprador: Manjuarí Serio · ★ 4,9 · 214 calificaciones · desde {mes −20}"*. Pensamiento: *"Doscientas catorce. Desde hace casi dos años."*
4. **Abrir en mi wallet** → **Pagar** → vuelta a Mostrón. Naranjita: *"Pendiente · retenido por Mostrón"*.
5. Chat: el jugador manda su tarjeta (autocompletado). Manjuarí: *"Buenas. Ya transferí por TuZona. Cuando lo veas en tu banco, liberas. Sin apuro."* · Mostrón: *"Manjuarí Serio marcó: Ya envié el pago."*
6. Pensamiento: *"Sin foto. Sin prisa."* → **TuZona** → **Movimientos** (`await: tuzona_movements`): *"Ingreso · {cup} CUP · Transferencia"*, con la hora de hace un momento.
7. **Mostrón** → **Confirmar y liberar sats** → hoja → **Sí, liberar** (`await: release`) → *"Liberando…"* → *"Operación completada."* Naranjita: el pendiente pasa a *"Pagado · 5 015 sats · Mostrón"*. Pensamiento: *"Lo vi en mi banco y abrí la lata."*
8. La pantalla de calificar no sale en esta operación (ya se calificó en E3; simplificación). Pensamiento: *"Y los pesos, a la abuela."*

### 4.7 E7 — Faro lo ordena y cierre

Susurro (19:30, 55 %). Indicador. El jugador escribe primero:
- *"Compré 1 500 sats en Mostrón, a un desconocido. Primero bloqueó él y después pagué yo."*
- *"Y vendí 5 000. El primero, «Sijú Amable», quería seguir por QueHay, me mandó un comprobante falso y me metió prisa. Abrió una disputa y la perdió: los sats nunca salieron de mi wallet."*

1. Faro: *"Primero se bloquea. Después se paga. Y solo se libera lo que ves en tu banco."*
2. Faro: *"¿Qué te hizo dudar del comprobante?"* → **P3** (sección 9).
3. Faro: *"¿Y Mostrón guarda tus sats?"* → **P4**.
4. Faro: *"No te guarda nada. Pero el nodo tiene la llave de las peleas. Por eso importa quién lo lleva, y por eso, pruebas de verdad."*
5. **Viñeta IMG-002:** de noche, el portal de Rolando. `system`: *"Rolando: —Los primeros que compro yo. Con mis pesos."* · *"Rolando: —Estos no me los guarda nadie."*
6. Banners de Susurro, Faro: *"El que te quiso engañar sigue por ahí. Mañana, con otro nombre. Y no es el único."* · *"Para engañarte no necesitan romper nada. Les basta con que tengas prisa."* (gancho del capítulo 7)
7. Pensamiento: *"La plaza es de todos. También de ellos."* Objetivo oculto (`objective: null`).
8. **"Fin del capítulo 6"** (`title_card`) → **portada del capítulo 7** (IMG-003) con *"Capítulo 7: Los Agentes"* (título provisional: se decide con el capítulo 7). `next: end`.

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
| E3 | Factura | *"En Naranjita: Recibir, Por Lightning, 1 495, y copia la factura."* |
| E3 | Pagar los pesos | *"Abre TuZona y transfiere a la tarjeta que te pasó por el chat."* · *"Después, en Mostrón, toca Ya envié el pago."* |
| E4 | Bloquear | *"Toca Abrir en mi wallet y paga con Naranjita."* |
| E4 | Datos de pago | *"Pásale tu tarjeta de TuZona por el chat."* |
| E4 | Comprobar | *"Abre TuZona y mira Movimientos."* |
| E6 | Liberar | *"Si lo ves en Movimientos, vuelve a Mostrón y toca Confirmar y liberar sats."* |

Las acciones pendientes también se ven en Mostrón › **Operaciones** › **Requieren tu acción**, con el chip **TE TOCA** (sección 7.5).

## 5. Minijuego 1: "La lata con candado"

**Qué enseña:** que entre desconocidos nadie quiere pagar primero; que la garantía lo resuelve porque quien vende bloquea antes de cobrar; que lo bloqueado sigue siendo de quien vende, pero no lo puede gastar; que quien vende no abre hasta contar los pesos; que si no pagan, vuelve; y que la llave la tiene el nodo, que decide las peleas y podría abrir la lata hacia su lado. (La reputación se enseña en E3, con las tarjetas del libro.)

**Es su propia metáfora** (decidido el 9 de diciembre de 2026): una lata con candado sobre una mesa. Los frijoles son **"tus sats"** en esta mesa, nada más; **no se dice que sean como los de otro capítulo**. El canal y su hueco se siguen contando con **cubos de agua** (capítulo 4), pero aquí no salen.

**Plano "mesa"**, de día: la mesa del portal de Mayra, cenital, con luz gris de mañana (`05-the-blackout/IMG-005` si se hizo, o `kit/mesa-noche` aclarada por el motor). Tres sitios: **tus manos** abajo (según tu género), **las de Rolando** arriba (manga de cuadros) y **las de Mayra** a un lado (pulsera de cuentas).

### 5.1 Pantalla (vertical)

- **Delante de ti:** 5 frijoles (kit `frijol-*`).
- **Delante de Rolando:** un fajo de billetes (kit `billete`).
- **En medio, de tu lado:** **la lata** (`lata-abierta` / `lata-cerrada`) y el **candado**; la **llave**, junto a la mano de Mayra (IMG-004).
- **Una raya de tiza** (la pinta el motor) separa *"Aquí"* y *"Santiago"*.
- **Globos** desde cada sitio. Botones grandes abajo, con aspecto de papel.
- **El naranja:** los frijoles no son naranjas. Solo brillan en naranja tenue cuando la lata se abre hacia Rolando y le llegan: sats que pasan a ser suyos.

### 5.2 Pasos

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Entrada | *"Mayra: —Estos cinco frijoles son tus sats. Rolando paga con billetes. Él en Santiago, tú aquí."* |
| 2 | **¿Quién paga primero?** | Opciones: **Rolando paga primero** · **Yo mando primero** · **Ninguno de los dos**. Las dos primeras se juegan: los billetes (o los frijoles) cruzan la raya y Mayra pregunta *"—¿Y si el otro ahora no manda nada?"*; vuelven solos. La tercera: *"Mayra: —Eso. Ninguno. Para eso está la lata."* Las tres acaban en el paso 3. |
| 3 | **Bloquear** | *"Mayra: —Tus frijoles, a la lata. De tu lado."* El jugador toca **Bloquear**: los frijoles entran, Mayra cierra el candado y se queda la llave. *"Mayra: —Siguen siendo tuyos, pero ya no los puedes gastar. Y Rolando ve desde Santiago que están ahí."* |
| 4 | **Rolando paga** | *"Mayra: —Ahora Rolando puede pagar tranquilo: lo que compra ya está en la lata."* Rolando empuja los billetes; cruzan la raya **directos a tu mano** (no pasan por la lata). *"Mayra: —Los pesos van de él a ti, por TuZona. ¿Te llegaron?"* Opciones: **Contarlos** ✔ (el motor los cuenta: *"Todos."*) · **Rolando dice que sí**. Con la segunda: *"Mayra: —Rolando dice muchas cosas."* · *"Rolando: —¡Oye!"* y se vuelve a elegir. |
| 5 | **Liberar** | El jugador toca **Liberar**: Mayra gira la llave y la lata se abre **del lado de Rolando**; los frijoles le llegan con el brillo naranja. *"Mayra: —Liberar. Es lo único que haces al final. Y solo cuando has contado."* |
| 6 | **P2: si no paga** | Mayra pone otros cinco frijoles delante de ti y los cierra en la lata. *"Mayra: —Otra vez. Pero ahora Rolando no paga. ¿Qué pasa con tus frijoles?"* → **P2** (sección 9). Después, Mayra gira la llave hacia ti y los frijoles vuelven: *"Mayra: —Se cancela y vuelven. Nunca salieron de tu lado."* |
| 7 | **La llave** | *"—¿Y la llave? ¿Por qué la tiene usted?"* · *"Mayra: —Aquí hago yo de Mostrón. En la app, la llave la tiene el nodo: el que junta las órdenes de todos."* · *"Mayra: —No te guarda los sats: la lata está de tu lado. Pero con la llave decide las peleas, y podría abrir la lata hacia su lado. Por eso uso uno que conozco."* |
| 8 | Fin | *"Mayra: —Yo no me fío de nadie. Por eso uso la lata."* Fin del minijuego. |

- Los contadores los pinta el motor. Se dice "frijoles" y "billetes"; Mayra dice una vez *"tus sats"*.
- **Quitada** (decidido el 9 de diciembre de 2026): la parada de la libreta de Mayra. La reputación se enseña en E3.
- **Duración:** 1:45–2:00. **Versión mínima:** pasos 1, 3, 4, 5, 6, **7 (la llave, con "podría abrir la lata hacia su lado")** y 8. El paso 2 se puede reducir a la opción buena.
- **Pistas:** *"Toca Bloquear."* · *"Cuenta los billetes que tienes en la mano."* · *"Toca Liberar."*

## 6. Minijuego 2: "Las pruebas" (la disputa, jefe final)

**Qué enseña:** que una disputa se resuelve con pruebas que salen de tu banco; que un comprobante es una imagen que cualquiera puede hacer, **y que aunque estuviera perfecto no sería un pago**; que el árbitro solo habla dentro de la app y nunca pide las 12 palabras; y que, si se cancela, los sats bloqueados vuelven sin haber salido.

**Plano "teléfono"**: todo pasa en Mostrón › **Chat** › **Disputas**, con la interfaz del motor.

### 6.1 Pantalla

- **Chat de la disputa:** cabecera *"Disputa · Le vendes 5 000 sats · 5 015 sats bloqueados"*; avatar del árbitro (una balanza gris que pinta el motor). Es **un chat aparte entre tú y el árbitro**: Sijú tiene el suyo y no ves lo que dice.
- **Adjuntar prueba:** la hoja de adjuntos del chat, con tres opciones (paso 2).

### 6.2 Pasos

| # | Paso | Qué pasa |
|---|---|---|
| 1 | El árbitro entra | *"Esperando que se asigne un árbitro."* (≈ 1 s) → *"Un árbitro ha tomado tu disputa."* · *"Árbitro: Buenas tardes. Soy el árbitro asignado a esta disputa. Hablo solo por este chat."* · *"Árbitro: La otra parte dice que pagó. ¿Qué pruebas tiene usted?"* |
| 2 | **Adjuntar prueba** | Opciones: **Captura de mis Movimientos de TuZona** ✔ · **El comprobante que me mandó** (*"Árbitro: Ese comprobante lo hizo la otra parte. Necesito lo que usted ve en su banco."* y se vuelve a elegir) · **Mis 12 palabras, para que vea mi wallet** (pensamiento: *"No. Las 12 palabras no se dan. Ni a un árbitro. Nadie de verdad las pide."* y se vuelve a elegir). |
| 3 | Pensamiento | *"Aunque su foto estuviera perfecta, la foto no es el pago. Solo vale lo que veo en mis Movimientos."* |
| 4 | Mensaje del jugador | Con autocompletado: *"No me llegó nada. En mis Movimientos no hay ningún ingreso suyo."* |
| 5 | El árbitro pide a la otra parte | *"Árbitro: Gracias. He pedido a la otra parte la confirmación de su banco."* · (nada) · pensamiento: *"No contesta."* · *"Árbitro: La otra parte no ha enviado ninguna prueba de su banco. Cancelo la operación."* |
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
- *"Una orden es un anuncio: «vendo tantos sats por TuZona». El libro es la lista de todas. El nodo las junta y, si hay una pelea, decide."*
- **Empezar**.

Sin elegir nodo (Ajustes, solo lectura: *"Nodo: La Plaza"*). **Sin "Palabras secretas"** de la cuenta: la app real las tiene (12 palabras que guardan tu reputación, no sats, y tampoco se dan a nadie); el juego no las pide y lo cuenta el manual.

### 7.3 Comprar (E3)

**Pantallas 1, 2, 3, 6, 7 y 9** (sección 7.9).

1. **Libro** › **Comprar sats**: *"4 órdenes"*. Tarjetas **sin alias** (sección 7.9). Entre ellas:
   - **La buena:** *"{cup} CUP · Monto fijo · por 1 500 sats"* (sin prima) · TuZona · *"★ 4,8 · 87 calificaciones · desde {mes −10}"*.
   - **La barata:** *"{cup_min} – {cup_max} CUP · Precio de mercado · −6,0 % prima"* · TuZona · *"★ Nuevo"*.
   - Dos de relleno: una solo **Efectivo**; otra con mínimo de 50 000 sats.
2. **Elegir.** Con **la barata**, dos banners y vuelve al libro (no se puede tomar): *"Mayra: —¿Sin una sola calificación y más barato que nadie? Puede ser honrado. O puede ser pesca."* · *"Mayra: —Y si algo sale mal, es tu palabra contra la de alguien sin historia. La primera vez, con quien tenga calificaciones."* Con las de relleno: *"Mayra: —Esa es en efectivo, en persona."* / *"Mayra: —Esa vende mínimo 50 000."* Con **la buena**: *"Mayra: —Esa. Ochenta y siete calificaciones, y desde hace meses. Poquito, la primera vez."*
3. **Tomar orden** (detalle): *"Compras sats"* · *Pagas* {cup} CUP · *Recibes* 1 500 sats · *Pagas con* TuZona · vendedor ★ 4,8 · 87 calificaciones · nota: *"Al tomarla, quien vende bloquea los sats. Solo pagas cuando estén bloqueados."* Pensamiento: *"Mi cubo tiene hueco para 2 002. Caben."* → **Tomar orden**.
4. **Recibir tus sats:** *"Vas a recibir 1 495 sats (1 500 menos 5 de comisión). Pega una factura por ese importe."* → **Naranjita** → Recibir → Por Lightning → **1 495** (autocompletado) → Crear factura → **Copiar** → **Mostrón** → **Pegar** → **Enviar factura**.
5. *"Esperando a que el vendedor bloquee los sats…"* (≈ 1 s) → la operación pasa a **Activa**, chip **TE TOCA**: *"Envía {cup} CUP al vendedor."* · tarjeta con candado *"Los sats están bloqueados. Ya puedes enviar el pago."* El alias aparece ahora: **Tocororo Puntual**. Banner: *"Mayra: —¿Ves? Cerró la lata primero. Ahora pagas tú, tranquilo."* (`m`) / *"…tranquila."* (`f`) / *"…sin miedo."* (`n`).
6. **Chat** (Tocororo): *"Buenas. Mi tarjeta TuZona: {tarjeta_tocororo}. {cup} CUP exactos, y me marcas cuando pagues."*
7. **TuZona** → transferir **{cup} CUP** a esa tarjeta (`transfer`; los datos se autocompletan) → ruedita de 1 s → *"Transferencia realizada"*.
8. **Mostrón** → **Ya envié el pago** (`await: fiat_sent`) → *"Esperando a que el vendedor libere tus sats."* → Tocororo: *"Me llegó. Libero."* → *"Operación completada."* → banner de Naranjita: *"Recibidos 1 495 sats por Lightning."*
9. **Calificar** (`await: rate`): de 1 a 5 → **Enviar calificación**. Con cualquier número sigue.

### 7.4 Vender (E4 y E6)

1. **+** → **Crear orden** (pantalla 4): **Comprar / Vender** (Vender en salmón) → **Monto fijo en sats: 5 000** (autocompletado) → **el juego rellena el precio**: *"Recibes {cup} CUP"*, sin "≈" y **sin prima** (en una orden de monto fijo no hay prima; decidido el 9 de diciembre de 2026; en la app real ese precio lo pones tú, y lo cuenta el manual) → método **TuZona** (único método del jugador, ya marcado) → **Publicar orden**. La orden pública lleva **solo el método**, nunca la tarjeta.
2. **Tu orden de venta:** *"Esperando a que alguien tome tu orden."* En E6, el formulario recuerda la última orden (pregunta 17).
3. Cuando alguien la toma: *"Esperando la factura del comprador…"* (≈ 1 s) → **Bloquear tus sats** (pantalla 5): *"A pagar: 5 015 sats"* · *"Incluye 15 sats de comisión."* · QR · nota con candado: *"Los sats quedan retenidos: no salen de tu wallet hasta que confirmes el pago."* · *Comprador* {alias} con su reputación (pregunta 18) · *Recibes* {cup} CUP · TuZona · botón **Abrir en mi wallet** · enlace **Cancelar operación**.
4. Tras pagar en Naranjita, la operación pasa a **Activa**: *"Esperando a que el comprador envíe {cup} CUP."* · *"Pásale tus datos de TuZona por el chat."* · tarjeta *"Tus sats están bloqueados."* Secundarios: **Cancelar** (de mutuo acuerdo) y **Abrir disputa**.
5. Cuando la contraparte marca **Ya envié el pago**: chip **TE TOCA** · *"Confirma que recibiste {cup} CUP."* · *"Revisa tu cuenta de TuZona antes de liberar. Liberar no se puede deshacer."* · botón principal **Confirmar y liberar sats**; secundarios **Cancelar** y **Abrir disputa** (nunca dos botones salmón iguales).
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

Imagen que **dibuja el motor** con el aspecto de "Transferencia realizada" de TuZona: el importe exacto de la orden, el nombre del banco, una tarjeta de destino que acaba casi como la tuya (`4471` en vez de `4417`), fecha de hoy, **hora futura** (hora del teléfono + 12 min) y un número de operación que no existe en Movimientos. Ningún dato real; TuZona es ficticia. Aunque nadie lo comprueba en el guion, los fallos están ahí para quien mire de cerca.

### 7.9 Las diez pantallas y sus textos

Etiquetas cortas y funcionales como las de la app real (lo cubre el permiso, sección 7.10), para que el alumno la reconozca después; **las frases largas, reescritas con nuestra voz**. Vocabulario: **sats**, **wallet** y **árbitro** (canon); la app real dice BTC, billetera y resolutor (pregunta 4).

| # | Pantalla | Qué lleva |
|---|---|---|
| 1 | **Libro** | Barra inferior **Libro · Operaciones · Chat**. Arriba, segmento **Comprar sats / Vender sats** y *"N órdenes"*. Tarjetas: chip *"CUP"*, *"hace N min"*, importe en CUP grande, *"Precio de mercado"* con su prima (`+x,x %` ámbar, `−x,x %` lima) o *"Monto fijo · por N sats"* (sin prima), fila de método (icono de tarjeta + *"TuZona"*), franja *"★ 4,8 · 87 calificaciones · desde mar 2026"* o *"★ Nuevo"* (estrella gris). **Sin alias.** Botón flotante lima **+** (*Crear orden*). |
| 2 | **Tomar orden** | Chip *"Compras sats"*, *Pagas* / *Recibes*, *Pagas con*, vendedor y reputación, nota *"Al tomarla, quien vende bloquea los sats. Solo pagas cuando estén bloqueados."*, botón **Tomar orden**. |
| 3 | **Recibir tus sats** | *"Vas a recibir N sats"*, campo para pegar la factura, **Enviar factura**, enlace *"Cancelar operación"*. |
| 4 | **Crear orden** | Comprar / Vender (salmón), monto fijo en sats, *"Recibes N CUP"* (lo rellena el juego), método, **Publicar orden**. |
| 5 | **Bloquear tus sats** | *"A pagar"* con la cifra grande, *"Incluye N sats de comisión"*, QR, nota del candado, *Comprador* {alias} y reputación, *Recibes* N CUP · TuZona, **Abrir en mi wallet**, *"Cancelar operación"*. |
| 6 | **Tu operación** | Chip, titular (*"Envía N CUP al vendedor"*, *"Confirma que recibiste N CUP"*…), línea de tiempo, tarjeta del chat y barra de acciones con un solo botón principal (**Ya envié el pago** / **Confirmar y liberar sats**) y los secundarios **Cancelar** y **Abrir disputa**. En las esperas, ningún botón principal. |
| 7 | **Chat de la operación** | Cabecera con avatar, alias y contexto (*"Le vendes 5 000 sats · te toca liberar"*). Antes del bloqueo: *"Todavía no hay chat: se abre cuando los sats estén bloqueados."* Fotos: solo las que manda el guion. |
| 8 | **Disputa** | Chat › pestañas **Mensajes · Disputas**. *"Esperando que se asigne un árbitro"* → *"Un árbitro ha tomado tu disputa."* → chat aparte con el árbitro, **Adjuntar** → resultado. |
| 9 | **Calificar** | *"Operación completada"* · *"Califica la operación"* · estrellas de 1 a 5 · **Enviar calificación** / **Cerrar**. |
| 10 | **Operaciones** | **Requieren tu acción** · **En curso** · **Cerradas**, con chips. |

**Ajustes** (sin número): *"Nodo: La Plaza"* y una línea: *"El nodo no guarda tus sats, pero sus árbitros deciden las disputas. Elige un nodo de confianza."* **Acerca de** (texto del motor): que Mostrón es una app del juego que imita a **Mostro**, una app real de código abierto, con permiso de su equipo; que no usa su código ni sus dibujos; que los sats son del Simulador y no tienen valor real.

### 7.10 Diseño

**Permiso** (según la persona, 9 de diciembre de 2026): el permiso del equipo de Mostro **cubre también el diseño**: la paleta, la disposición y las etiquetas cortas. Mostrón los imita (su `DESIGN_SYSTEM.md` y sus capturas) **con código y dibujos propios**. No cubre ni se usa: el código (AGPL), el archivo de textos (`app_es.arb`), la mascota ni ninguna otra pieza gráfica. **Las frases largas se reescriben igualmente con voz propia.** Conviene guardar el permiso por escrito con el proyecto (pregunta 2).

- **Color (tema oscuro):** fondo `#12161F` · tarjetas y modales `#1A2030` · barras `#151A24` · **lima** `#92D64F` con tinta `#12161F` (te toca, éxito, botón principal) · lima suave `#C6F09A` (chips) · **salmón** `#FF8B8B` con tinta `#2A1015` (vender, error, disputa) · **ámbar** `#F7DE72` / punto `#F2D14B` (espera) · gris `#A6B0C2` (cerrado) · texto `#EEF1F6` / `#D6DCE8` / `#8B97AD`. **Nada naranja** dentro de Mostrón: el naranja del teléfono es solo de Naranjita y de lo que es Bitcoin en tu poder.
- **Tipografía:** **Outfit** para la interfaz y **Manrope** (cifras tabulares) para importes, sats, primas y estrellas. Las dos con licencia OFL: se incluyen en subconjunto, con su `OFL.txt`, vigilando el peso del APK.
- **Forma:** tarjetas con radio **18**, modales 24, botón principal 16, chips en píldora; superficies planas, sin sombras; márgenes laterales de 18; sin transiciones entre pantallas.
- **Iconos:** solo **Material** (`_rounded`), que ya trae Flutter.
- **Sin mascota** en ninguna pantalla: donde la app real la pone (barra superior, primera vez, esperas), Mostrón pone su icono pequeño o nada.

> **Modo Simulador real** (más adelante): Mostro móvil o la web de Mostro contra un `mostrod` y un relay propios en regtest, con contrapartes del taller. # REVISAR cuando exista.

## 8. TuZona en este capítulo

- **Funciona**, lenta: la ruedita de siempre dura un segundo y sale bien.
- **Transferir** (`transfer`, ya existe): a la tarjeta de Tocororo (E3).
- **Movimientos** (nuevo): lista de ingresos y pagos con fecha, hora, importe, tarjeta (enmascarada) y número de operación. El guion fija qué hay en cada momento: en E4 y E5, **el pago a Tocororo de esta mañana** y ningún ingreso; en E6, el ingreso de Manjuarí.
- **Números de tarjeta:** en el chat se pasan **completos**, como en la realidad (son los datos que hacen falta para transferir); en TuZona y en los comprobantes salen enmascarados. Son ficticios, de 16 cifras, y **empiezan por `0000`** (decidido al aprobar, pregunta 20; ninguna tarjeta real empieza así). Ejemplo del jugador: `0000 1234 5678 4417`. Los del jugador acaban en `4417`; los de Tocororo, en `2093`.

## 9. Preguntas de Faro y de la mesa (comprobación dentro de la historia)

Decisiones en el chat o en la mesa (`choices`), sin nota, como en los capítulos 1–5. No hay `questions.yaml` (pregunta 14): la prueba final usa la pregunta 6 del diagnóstico (a quién protege la garantía), que estas no copian.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E1 (Faro) | *"¿Quién paga primero?"* | Ese es el problema: el que paga primero se arriesga ✔ · Yo, para quedar bien · Él, que para eso vende | *"Si pagas tú, te arriesgas tú. Si manda él, se arriesga él."* · *"Ese es el problema."* |
| P2 | Minijuego 1 (Mayra) | *"¿Qué pasa con tus frijoles?"* | Vuelven a mí: nunca salieron de mi lado ✔ · Pasan a Rolando igual, porque ya estaban en la lata · Se pierden | *"Mayra: —La lata está de tu lado. Si no hay trato, se abre hacia ti."* |
| P3 | E7 | *"¿Qué te hizo dudar del comprobante?"* | Que en mis Movimientos no había nada: una foto no es un pago ✔ · Que tenía errores · Nada: si llega la foto, se libera | *"Aunque no tuviera ni un error. La foto no es el pago. El pago es lo que llega a tu banco."* |
| P4 | E7 | *"¿Y Mostrón guarda tus sats?"* | No: siguen en mi wallet hasta que libero, pero si hay pelea decide su árbitro ✔ · Sí, como Happy Pay guardaba los dólares de Rolando · No, y nadie decide nada nunca | *"No hay saldo en Mostrón. Pero si hay pelea, alguien decide."* · *"Y quien decide tiene la llave."* |

- **Respuesta correcta:** *"Eso."*, *"Exacto."* (Mayra: *"—Eso."*)
- **El orden de las opciones** varía.
- P2 no pregunta "a quién protege" (lo cuenta Mayra en el paso 4 y lo mide la pregunta 6 del diagnóstico): pregunta qué pasa si no pagan.
- **Quitada** (tercera versión): la pregunta de Faro sobre cómo eligió vendedor. La reputación se comprueba al elegir en el libro de E3.

## 10. El mes, el indicador y los pesos de las órdenes

- `inherit: [salto]`, mismo mes que los capítulos 1–5. `hud: salary` en E1 y E7.
- **Los pesos de cada orden los calcula el motor** con una fórmula del guion: `CUP = sats × usd_btc / 100 000 000 × tasa_del_mes × (1 + prima)`, redondeado a la decena. En las órdenes de **monto fijo** (la de Tocororo y las del jugador) la prima es **0**. `usd_btc` es **una cifra fija del guion**, aproximada y con fecha: por ahora **100 000 dólares por bitcoin** (cifra redonda y prudente; # REVISAR la cifra y su fecha antes de escribir el guion, pregunta 7); la tasa es la del mes heredado (la del indicador). Es la misma fórmula que usa Mostro para el CUP (tasa informal × precio en dólares). El mismo número de sats cuesta más pesos en diciembre que en marzo: el peso se derrite también en la plaza.
- **El precio de la orden del jugador lo rellena el juego** (decidido el 9 de diciembre de 2026): *"Recibes {cup} CUP"*, sin "≈". El manual dice que en la app real ese precio lo pones tú (a precio de mercado con prima, o un importe fijo).
- **Se puede deducir el precio de bitcoin** de las órdenes (decidido). **Nadie lo comenta** ni lo presenta como dato; Mostrón no muestra precio por bitcoin, solo *"Precio de mercado"* y la prima, o el monto fijo. El manual dice que el precio sube y baja cada día y de qué fecha es la cifra del juego.
- Las transferencias de TuZona y los Movimientos usan las mismas cifras (`{cup:<orden>}`).
- **Ejemplo** (solo escala): con 100 000 dólares por bitcoin y 975 pesos por dólar, 1 500 sats son unos 1 460 CUP y 5 000 sats unos 4 880 CUP.

### 10.1 Sats del jugador

Canal de 9 800 (capítulo 4). "Hueco" = lo que puede recibir. Las fichas de Marañón no cambian en todo el capítulo.

| Momento | Lightning | Disponible para mandar | Hueco para recibir | Retenido | Fichas (Marañón) |
|---|---|---|---|---|---|
| Al empezar | **7 798** | 7 798 | 2 002 | — | **500** |
| Compra 1 500 (recibe 1 495; comisión 5) | 9 293 | 9 293 | 507 | — | 500 |
| Bloquea para Sijú | 9 293 | 4 278 | 507 | 5 015 | 500 |
| Disputa cancelada | 9 293 | 9 293 | 507 | — | 500 |
| Bloquea para Manjuarí y libera | **4 278** | 4 278 | 5 522 | — | **500** |

En la cadena: 0 todo el capítulo. Tocororo bloquea 1 505 (1 500 + 5); Manjuarí recibe 4 985 (5 000 − 15); el jugador no ve esas cifras.

## 11. Lo que cuenta el manual del alumno (no la historia)

- **Mostro** es una app real, de código abierto, para comprar y vender bitcoin entre personas sin dar tus datos (sin KYC). Funciona sobre **Nostr** y **Lightning**; cualquiera puede llevar un nodo. **Mostrón** es la versión del juego: imita sus pasos y su aspecto, con permiso de su equipo, con código y dibujos propios.
- **Dónde se consigue la real** (seguridad): **la Mostro real no está en Apklis.** Si la ves ahí, en un grupo o te la pasan por Zapya, desconfía. Enlaces oficiales: las *releases* de `github.com/MostroP2P/app` (cada una con su `SHA256SUMS.txt` para comprobar el archivo), Zapstore y la web `mostro.network/app`; Android 7.0 o más.
- **Vocabulario de la app real:** *resolutor* (árbitro), *billetera* (wallet), *Comprar BTC / Vender BTC*, *Ya envié el pago*, *Confirmar y liberar sats*.
- **Qué es cada cosa:** una **orden** es un anuncio de compra o venta; el **libro** es la lista de órdenes; el **nodo** las junta, cobra la comisión y resuelve las disputas.
- **La garantía con *hold invoices*:** quien vende paga una factura retenida; se cobra al liberar o se deshace al cancelar. Las wallets lo muestran como "pendiente", "en espera", "congelado" o "en tránsito". A quién protege y por qué. El nodo tiene el secreto que completa el pago (custodia "unos segundos", según el manual de Mostro): por eso se elige un nodo de confianza.
- **El precio:** en la app real **lo pones tú** al crear la orden: a precio de mercado con una prima (más o menos que el mercado) o un importe fijo. En el juego lo rellena la app.
- **Comisiones:** cada nodo pone la suya, normalmente entre el 0,5 % y el 1 % en total, a medias entre quien compra y quien vende. La comisión de ruta del pago a quien compra la paga el nodo.
- **Plazos** (típicos; cada nodo pone los suyos): unas 24 horas en el libro; unos 15 minutos por paso al tomar; alrededor de un día (hasta dos en algunos nodos) desde el bloqueo hasta liberar; al agotarse, se cancela o se abre una disputa sola.
- **Cancelar:** sin la otra parte, solo antes del bloqueo, y **es una opción buena** si no te fías de quien tomó tu orden; después, solo de mutuo acuerdo o con disputa.
- **Reputación:** estrellas, calificaciones y "desde"; el primer voto cuenta la mitad; con cero, "Nuevo". El alias cambia en cada operación. **Modo reputación** y **modo privacidad total**. Las **Palabras secretas** de la cuenta (12 palabras que guardan tu reputación, no sats; tampoco se dan, "ni siquiera al soporte de Mostro"). Quien estafa puede tirar su cuenta y volver como "Nuevo": por eso pesan las calificaciones y el tiempo. Con alguien sin historia, si algo sale mal, es tu palabra contra la suya. Se puede importar reputación de **@lnp2pBot**, que sigue funcionando.
- **Sin KYC no es anonimato:** tu tarjeta de banco y lo que escribes en el chat sí dicen quién eres.
- **Disputas:** cuándo abrirlas, qué pruebas sirven (lo que sale de tu banco, no capturas que manda el otro), quién decide, chat aparte con cada parte, compartir el chat de la operación. El resolutor nunca pide las 12 palabras; *"cualquier otra persona que te escriba sobre la disputa puede ser un impostor"* (manual de Mostro; se trabaja en el capítulo 7). En la realidad tardan horas. **Bosstro**, la app de quienes resuelven (curso avanzado).
- **Estafas típicas del P2P en Cuba:** el comprobante o el SMS falso (mirar de cerca: la tarjeta, la hora, el número de operación; y aun así, solo vale lo que llega a tu banco); pedir seguir por otra mensajería; la prisa y las historias tristes; pagar desde la tarjeta de otra persona (**triangulación**: el dueño de la tarjeta reclama y el problema es tuyo; Mostro la documenta); la cuenta nueva demasiado barata; el que pierde y vuelve con otro nombre. # REVISAR con la comunidad cubana.
- **La tasa:** el precio en pesos sale de la tasa del dólar en la calle × el precio de bitcoin en dólares. **elTOQUE es una de las fuentes de precio de Mostro para el CUP** (en el juego, elTope). El precio de bitcoin sube y baja cada día; el juego usa una cifra fija con fecha.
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

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon** si se acepta la pregunta 11: las contrapartes usan `counterpart` con `alias`, y el árbitro, `system` con `from`.

1. **App `mostron`** (el lint ya admite una app `mostro`: renombrarla) con su bloque arriba del guion: `version: "1.0"`, `node` (nombre), `my_card` (tarjeta ficticia del jugador, sección 8), `price` (`usd_btc` fijo con `date`, y `fee_pct: 0.6`), `orders` (el libro: `id`, `side: buy|sell`, `rating`, `reviews`, `since_months` o `new: true`, `premium` (solo a precio de mercado) o `fixed_sats` (prima 0), `min`, `max`, `method`, `takeable: true|false` y las líneas de Mayra si no se puede) y `fallback` para jugar suelto: Naranjita 1.3 con canal de 9 800 y 7 798 de tu lado, y **Marañón con 500 sats en fichas de La Esquina**.
2. **Operaciones con guion:** `trade` (`id`, `order`, `amount`, `counterpart` con su `alias` y su reputación, `card` de la contraparte si vende, `script` con las líneas de la contraparte en cada estado, `rate: true|false`). El alias se muestra solo desde que se toma la orden. El motor avanza los estados con los nombres del protocolo (sección 7.5).
3. **Acciones nuevas (`await`):** `take_order: <id>`, `submit_invoice`, `create_order: { side, sats, method }` (el precio lo pone el motor), `lock` (pagar el bloqueo con Naranjita), `fiat_sent`, `release` (con la hoja), `rate` y `attach_proof: <id>`. En TuZona, `tuzona_movements`. Intentos que no se completan: `cancel_attempt` y `release_attempt` (pensamiento y vuelta).
4. **Líneas nuevas:** `counterpart_marks: fiat_sent | dispute`, `dispute_result: cancel | settle`, `photo: receipt` (`receipt: { amount, card, time_offset_min, op }`).
5. **Naranjita, pagos retenidos:** `hold_invoice` (pagar deja un movimiento **Pendiente · retenido**), y el motor lo pasa a **Pagado** con `release` o a **Cancelado** con `dispute_result: cancel`. Lint: lo retenido no pasa de lo disponible para mandar.
6. **TuZona, movimientos:** `tuzona.movements` (lista fija) y la línea `tuzona_income` para el ingreso de E6. Lint: el comprobante falso no coincide con ningún movimiento en al menos dos campos; los números de tarjeta usan el prefijo ficticio.
7. **Minijuego `type: escrow`** ("La lata con candado"): `seats`, `items`, `steps` (`say`, `ask`, `lock`, `pay_fiat`, `count`, `release`, `cancel`), `hints`. Lint: los contadores cuadran; los frijoles solo salen de la lata hacia uno de los dos.
8. **Minijuego `type: dispute`** ("Las pruebas"): `receipt`, `movements`, `proofs` (una `correct`), `result`. Lint: una sola prueba `correct`.
9. **Variables:** `quehay_tentado`, `casi_libera`, `quiso_cancelar` (0/1), locales.
10. **Cifras calculadas:** `{cup:<orden>}`, `{since:<meses>}` (mes y año relativos al mes heredado), `{mi_tarjeta}` y `{tarjeta_<alias>}`. Lint: cada orden tiene `amount` y la fórmula da un número.

**Notas para el canon (no se añade sin decisión, pregunta 21):**
- `characters.yaml`: la nota de `counterpart` dice *"Contrapartes de Mostro"*; proponer *"de Mostrón (la app P2P del juego, que imita a Mostro)"*.
- `glossary.yaml`: las entradas **orden**, **garantía** y **disputa** nombran "Trato": cambiar a Mostrón. En **garantía**, que en la wallet se ve como *"Pendiente · retenido"*. En **reputación**: estrellas, **calificaciones** y **desde cuándo** (no "operaciones y días"). Añadir **calificación** (de 1 a 5 estrellas, al terminar; la primera cuenta la mitad) y **alias** (el nombre que la app da a cada operación; cambia cada vez). Añadir **libro** (la lista de órdenes) y **nodo** en su sentido de Mostrón.
- `tone.md`: anotar que el permiso del equipo de Mostro cubre el diseño de Mostrón, y aclarar qué significa que los Agentes estén "siempre marcados" desde la decisión de inmersión (pregunta 12).
- `docs/curriculum.md`: cambiar "Tasa USD/CUP con tasaK" por elTOQUE (tasaK no aparece en ninguna fuente de Mostro).

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Una persona a ritmo normal termina en unos 15 minutos y nunca más de 16 (tres personas, Android de gama baja).
- [ ] Nada avanza solo por tiempo; Mostrón no muestra cuentas atrás.
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue §4.8.

**P2P y garantía**
- [ ] Antes de pagar los pesos, el jugador ve que los sats ya están bloqueados.
- [ ] Al vender, el jugador bloquea antes de que le paguen, y Naranjita lo muestra como pendiente y retenido.
- [ ] Los datos de pago van siempre por el chat, después del bloqueo; nunca en la orden.
- [ ] El jugador solo libera después de ver el ingreso en TuZona › Movimientos.
- [ ] El jugador no puede liberar a Sijú; si lo intenta, la hoja de Mostrón y el pensamiento lo frenan.
- [ ] Cancelar antes del bloqueo se presenta como una opción legítima, no como un error.
- [ ] Sijú pide salir a QueHay, manda un comprobante falso y mete prisa; las tres cosas se nombran en E7.
- [ ] La disputa se resuelve con los Movimientos del jugador y la falta de prueba de Sijú; queda dicho que aunque el comprobante estuviera perfecto no sería un pago; el árbitro habla solo dentro de Mostrón y nadie da las 12 palabras.
- [ ] Al cancelarse, los sats retenidos vuelven sin haber salido; la orden no vuelve al libro; la tabla de §10.1 cuadra.
- [ ] Las tarjetas del libro no llevan alias; la reputación sigue el formato de Mostro (★ x,x · N calificaciones · desde …, o ★ Nuevo); en monto fijo no hay prima.
- [ ] La llave del nodo (decide las disputas y podría abrir la lata hacia su lado) está también en la versión mínima del minijuego 1.

**Contenido y seguridad**
- [ ] Se explican la primera vez: P2P (entre personas), orden, libro, nodo, garantía, bloquear, liberar, disputa, árbitro, reputación.
- [ ] Nadie comenta el precio de bitcoin ni promete ganancias; los pesos los calcula el motor.
- [ ] No se habla de comprar liquidez; el canal se cuenta con cubos de agua.
- [ ] La continuidad con el capítulo 5 se respeta: Rolando perdió sus dólares en Happy Pay; nadie dice que la mint de Kiko desapareciera; el jugador conserva sus 500 fichas.
- [ ] El naranja solo para lo que es Bitcoin en tu poder (los frijoles que llegan a Rolando, su pantalla); Mostrón es lima, nunca naranja.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Nadie nombra el juego, el Simulador ni la práctica; Mostro se nombra solo en Acerca de y en el manual.
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco ni mensajería real; ningún código, archivo de textos ni pieza gráfica de Mostro, y **ningún rastro de su mascota**; las etiquetas cortas sí, las frases largas con voz propia; tarjetas ficticias que no empiezan como ninguna real.
- [ ] El manual dice que la Mostro real no está en Apklis y da los enlaces oficiales con `SHA256SUMS.txt`.
- [ ] Las contrapartes nunca se dibujan; ninguna cara de frente.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

**Técnica**
- [ ] Funciona sin conexión (todo es simulado).
- [ ] Jugado suelto, instala Naranjita 1.3 con 7 798 en Lightning y 2 002 de hueco, y Marañón con 500 en fichas (`fallback`).
- [ ] La máquina de estados de Mostrón usa los nombres del protocolo de Mostro y es Dart puro, sin dependencias nuevas (las fuentes Outfit y Manrope, en subconjunto).
- [ ] Si se cierra la app a mitad de una operación, se retoma en el mismo estado.

## 15. Ganchos para capítulos futuros

- **Capítulo 7:** el que quiso engañar *"sigue por ahí, con otro nombre"*; **el falso soporte** que escribe por fuera durante una disputa (con la frase real del manual de Mostro: *"cualquier otra persona que te escriba sobre la disputa puede ser un impostor"*); apps P2P falsas (y que la Mostro real no está en Apklis); comprobantes y SMS falsos fuera del P2P; **la vista "Comparar"** del comprobante (decidido: tocar en un comprobante falso la tarjeta que no es la tuya, la hora que no ha llegado y el número que no está en tu banco).
- **Capítulo 8 (La fortaleza):** vender o comprar por la cadena; Rolando guarda sus sats y pregunta por algo más fuerte que el teléfono.
- **Curso "P2P avanzado y Mostro":** operar como vendedor habitual, fijar el precio y la prima, elegir nodo, resolver disputas con Bosstro.
- **La tía repone los sats:** llegan con el hueco de 5 522 ya libre.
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
- El capítulo 7 se sigue llamando **"Los Agentes"** por ahora; se decide con el capítulo 7.
- Duración realista ≤ 16 minutos.

### Decididas al aprobar (9 de diciembre de 2026)

Los números son los que citan las demás secciones ("pregunta N"). Las que tenían recomendación se cierran con ella, por defecto; lo que queda pendiente lleva `# REVISAR`.

1. **Icono ICON-mostron:** **decidido por la persona:** un troll verde fuertote, dibujo propio que no copia la mascota de Mostro, legible a 48 px, sin texto ni naranja, con el lima `#92D64F` y el fondo `#12161F` (sección 12).
2. **Guardar el permiso de Mostro por escrito** (correo o mensaje del equipo) con el proyecto, y anotarlo en `tone.md`. **Decidido:** sí, antes de publicar.
3. **Imitar con código propio:** confirmar. **Decidido:** sí; la persona prueba antes la app real en <https://mostro.network/app/>.
4. **Vocabulario dentro de Mostrón:** canon (**sats**, **wallet**, **árbitro**) o el de la app real (*BTC*, *billetera*, *resolutor*). **Decidido:** canon dentro del juego y una tabla de equivalencias en el manual.
5. **Guía local: Mayra.** **Decidido:** Mayra (ya es del barrio y desconfía con método).
6. **Alias fieles a Mostro:** sin nombre en el libro; el alias aparece al tomar o ser tomado y cambia en cada operación. **Decidido:** así (aplicado); hace verdadera la frase *"Mañana, con otro nombre."*
7. **`usd_btc` y su fecha:** **sigue pendiente.** Mientras, 100 000 dólares por bitcoin, cifra redonda y prudente. # REVISAR la cifra y su fecha antes del guion; el manual la cita con su fecha.
8. **Por qué vende el jugador:** la abuela necesita pesos y la tía se los repone. **Decidido:** mantener.
9. **Plazos en pantalla:** ninguno, o una sola línea fija sin número en Bloquear tus sats (*"La factura vence en unos minutos."*). **Decidido:** la línea fija; los plazos, en el manual.
10. **¿Se puede perder con Sijú?** **Decidido:** no; la hoja y el pensamiento lo frenan (sin derrota, como el resto).
11. **El árbitro en el canon:** `system` con `from: Árbitro`. **Decidido:** así, sin personaje nuevo.
12. **Sijú: ¿contraparte o Agente?** El canon dice que los Agentes están "siempre marcados como parte del juego", y la inmersión prohíbe marcarlos dentro de la historia. **Decidido:** Sijú es `counterpart`, sin marca; el manual dice que es un personaje; aclarar en `tone.md` qué significa "marcados".
13. **Nombre de la carpeta:** existe `content/chapters/06-p2p-market/` (vacía). **Decidido:** renombrarla a `06-the-plaza` y usar ese nombre en `art/requests/`.
14. **Sin `questions.yaml`**, como en los capítulos 4 y 5. **Decidido:** sí.
15. **La tarjeta barata ("★ Nuevo · −6 %"):** se queda (solo cuesta tiempo si se toca, y enseña lo de "Nuevo" y "tu palabra contra la suya") o se quita. **Decidido:** que se quede; es el primer recorte si pasa de 16.
16. **Naranjita sin versión nueva** para pagar el bloqueo. **Decidido:** sí, la 1.3.
17. **Publicar otra orden tras la disputa:** la orden no vuelve al libro (como en Mostro); el formulario recuerda la última orden (simplificación del juego). **Decidido:** así.
18. **Reputación en la pantalla de bloqueo:** se escribe con calificaciones y "desde". # REVISAR en la app real antes del guion: si solo muestra alias y estrellas, Mostrón enseña solo *"★ 3,8"* y el pensamiento de E4 queda en *"Tres coma ocho. Ojo."*
19. **La vista "Comparar":** **decidido por la persona:** pasa al capítulo 7 (estafas con comprobantes y SMS falsos). Aquí basta con *"aunque estuviera perfecto, la foto no es el pago"*.
20. **Números de tarjeta:** **decidido por la persona:** en el chat, completos y ficticios, de 16 cifras, empezando por `0000`.
21. **Canon:** aplicar las notas de la sección 13 (`characters.yaml`, `glossary.yaml`, `tone.md`, `docs/curriculum.md`). **Decidido:** hacerlo al aprobar la spec.

### Imágenes necesarias (resumen)

- **IMG-001** · E2 · el portal de Mayra, Mayra de perfil y Rolando de espaldas.
- **IMG-002** · E7 · Rolando de noche con su teléfono y el brillo naranja.
- **IMG-003** · E7 · portada del capítulo 7: el anzuelo que baja hacia un teléfono.
- **IMG-004** *(kit)* · lámina: lata cerrada y abierta, candado cerrado y abierto, llave (sin la libreta).
- **IMG-005** *(kit común)* · manos de Mayra: girando una llave, entregando, recibiendo.
- **ICON-mostron** · icono de Mostrón: un troll verde fuertote, de tres cuartos y brazos cruzados, lima sobre `#12161F`, dibujo propio sin parecido con la mascota de Mostro.
