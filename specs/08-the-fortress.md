# Spec del capítulo 8: "La fortaleza"

> **BORRADOR, segunda versión del 9 de diciembre de 2026. No aprobado.** **Revisado el mismo día** y corregido (sección 17.1). Las preguntas abiertas para la persona, con una recomendación en cada una, están en la sección 17.2.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/08-the-fortress/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 7; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Lo que se hereda del capítulo 7** (borrador, sin aprobar): Naranjita **1.4** (con la dirección Lightning del capítulo 6; cambiado el 10 de diciembre de 2026, antes del capítulo 7) con su canal de 9 800 (**9 293** de tu lado, **507** de hueco), **0** en la cadena y **Enviar › On-chain en gris** (*"Llega en una versión próxima."*); **500 sats en fichas** de La Esquina en Marañón; Mostrón 1.0; **bloqueo de pantalla con PIN** (`pin_set`: el PIN se pide al empezar el capítulo); Pedrito en los contactos de Susurro; los Agentes marcados con su anzuelo; **el navegador** (nombre por decidir en el capítulo 7). El gancho: Rolando quiere *"algo más fuerte que el teléfono para guardar lo mío"*, y Pedrito: *"Mañana pásense por el taller. Estoy armando una cajita."* De capítulos anteriores: la lección de Rolando, que **pagó por la cadena con la comisión más baja y se quedó en «Pendiente»** (capítulo 4, en el taller de Tomás), la caja fuerte de dos llaves de Tomás (capítulo 4), el portal de Rolando con los cuadernos y los dados (capítulo 2), y las promesas de los manuales: el capítulo 2 dejó la **mempool** para aquí; el 3, **las placas de metal, los repartos bien hechos de la semilla y qué dejar dicho por si faltas**; el 4, **cómo acelerar un pago atascado**.

## 1. Resumen

Al día siguiente del capítulo 7, el jugador y Rolando van al taller de Pedrito. **La cajita** es una **hardware wallet** hecha a mano: una wallet que vive en un aparato aparte, sin internet, sin Bluetooth y sin cable de datos, con una pantallita, dos botones y una cámara. **Las 12 palabras nacen dentro y no salen nunca**; el teléfono solo puede *mirar* lo que hay en ella. Ese mismo día llega **Naranjita 1.5**, que por fin deja **enviar por la cadena** (*"Por la cadena, a una dirección."*) y **usar una hardware wallet**.

1. **La mañana.** Pantalla de bloqueo con el PIN (seis toques). Apklisto avisa: **Naranjita 1.5**. Pedrito: *"Las cajitas están listas."* Faro pregunta qué va a guardar ahí y qué va a dejar en el teléfono (P1): **en el teléfono, lo del día; en la fortaleza, lo que ahorras.**
2. **El taller.** Pedrito pone dos cajitas en el banco, una para Rolando y otra para el jugador. *"No te fíes de mí: las palabras nacen hoy, delante de ti. Y el programa que lleva dentro es libre, con su sello."* **Minijuego 1, "La cajita":** PIN, crear la wallet, ver las 12 palabras **en la pantallita**, nunca en el teléfono, **y sin que nadie más las vea** (Pedrito se da la vuelta; Rolando espera fuera su turno). **Minijuego 2, "La chapa":** las palabras se estampan con punzones en **una chapa de acero** sujeta en el tornillo de banco, **las cuatro primeras letras de cada una**, en orden. Se comprueba la chapa en la cajita. Después se **conecta** la cajita a Naranjita con un QR que **solo deja mirar**.
3. **Guardar.** Naranjita › Enviar › On-chain › **a la dirección de la cajita**; antes de enviar, lo pegado se compara **con la pantallita** (principio, medio y final). *"Pedrito: —Con mucho, se prueba primero con poco. Hoy, con esto, vale."* Antes de elegir la comisión, el jugador mira **la cola** (la mempool) en el navegador: hoy hay poca. **Sin prisa: la baja.** Entra en el siguiente bloque. Rolando hace lo mismo más tarde, también con la baja: *"Esta vez no hay turbina esperando."*
4. **Probar que se puede sacar.** *"Una cajita de la que nunca has sacado, no sabes si te deja sacar."* **Minijuego 3, "La firma":** Naranjita prepara el pago y lo enseña en un QR; la cajita lo lee con su cámara, **enseña en su pantallita a dónde va de verdad**, el jugador lo firma con el botón y Naranjita lee la firma y lo envía. Antes, Pedrito le pone **una trampa en su teléfono de pruebas**: la copia de Mostrón de ayer **cambia la dirección al copiar**. El teléfono miente; la cajita, no. El jugador manda 1 000 sats de vuelta a Naranjita, **con la baja**, sin volver a mirar la cola.
5. **La tarde.** La cola se había llenado a mediodía. El pago de prueba sigue **Pendiente**, y el de Rolando también. *"La miré esta mañana, no ahora."* *"¿Otra vez Pendiente?"* Faro: ¿quién decide qué entra en el bloque? (P2).
6. **El portal, de noche.** Se fue la corriente. En el portal de Rolando, Mayra saca los cuadernos del capítulo 2: **minijuego 4, "La subasta de la mempool"**. La página tiene sitio para pocas líneas. Primero el jugador es **quien escribe la página** y elige qué pagos meter: **se cobra por espacio, no por importe**. Después es **quien paga**: ¿cuánto ofrecer para entrar? Y al final, **"Subir la oferta"**: el mismo pago, con más comisión, sustituye al viejo. En esta cola no hay "último": entra el que más paga por su sitio.
7. **Acelerar o esperar.** De vuelta en Naranjita, en la tarjeta de la cajita (quien envía), el pago de prueba tiene un botón **Acelerar**. El jugador elige: acelerar (firmar otra vez en la cajita, con más comisión) o esperar (no hay prisa). Las dos valen. Rolando espera. Y piensa en su hijo: ¿y si un día falta? Le escribe **una carta sin las palabras**: que existe la cajita, dónde está la chapa y a quién preguntar. El jugador decide dónde guarda su chapa: **lejos de la cajita**.
8. **Faro lo ordena y cierre.** P3 a P5. *"La cajita se puede romper. La chapa, no se puede enseñar."* Gancho del capítulo 9.

**Duración:** contada paso a paso, **≈ 27 minutos** (sección 4.0). Es el capítulo más largo. **La duración es solo una referencia** (decisión de la persona, 9 de diciembre de 2026): no hay máximo y no se recorta nada por ella. Las versiones mínimas de los minijuegos son solo un respaldo del motor.

**El mes se hereda** (`salto`). Ninguna cifra de este capítulo depende del mes: no se mueven pesos.

**Regla de ritmo:** la del Prólogo. Nada avanza solo por tiempo; los minijuegos no tienen cronómetro. **Los bloques llegan con el guion** (línea `block`), no con un reloj. Las únicas esperas son de interfaz (≤ 1 s).

**Inmersión:** nadie nombra el juego, el Simulador ni la práctica. La cajita, la chapa y la cola son de verdad dentro de la historia.

**Faro solo sabe lo que el jugador le cuenta.** No sabe nada de la cajita, de la trampa de Pedrito ni de la carta de Rolando hasta que se lo cuentan.

**No hay derrota ni pérdida.** Cada error se frena con un pensamiento o una línea de Pedrito, como en los capítulos 6 y 7.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *enviar una transacción on-chain, elegir la comisión y usar una hardware wallet.*

Al terminar el capítulo, el jugador:

1. **Sabe dónde guardar cada cosa:** fichas para el bolsillo (poco y por poco tiempo), Lightning para el día a día, y lo que ahorra, en la cadena, en una wallet cuyas llaves no tocan internet. *Se comprueba:* P1.
2. **Envía por la cadena a una dirección** y comprueba la dirección **por el principio, el medio y el final** (o entera), comparando lo que pegó con la pantalla del aparato que la generó. *Se comprueba:* E3 y el minijuego 3.
3. **Elige la comisión según la prisa y según la cola, mirando la cola en el momento de pagar**, no según el importe: la comisión se paga **por espacio** (sats por cada trocito, `sat/vB`), y lo que esta mañana entraba puede no entrar esta tarde. Sin prisa, la baja vale; con prisa, se paga más. *Se comprueba:* E3 (mirar la cola antes de elegir), E5 (*"La miré esta mañana, no ahora"*), minijuego 4 (rondas 1 y 2), P2.
4. **Sabe qué es la mempool:** la cola de los pagos que esperan entrar en un bloque. Quien escribe el bloque mete primero los que más pagan por su espacio; el resto espera. Un pago Pendiente **no está perdido** ni está pagado; y un pago que los nodos olvidan **no está cancelado**: sigue valiendo hasta que se gastan esos sats en otro pago. *Se comprueba:* minijuego 4, P2.
5. **Sabe acelerar un pago atascado:** **quien lo envió** manda **el mismo pago con más comisión**, que sustituye al viejo (en una hardware wallet, firmándolo otra vez). Y sabe que esperar también es una opción. *Se comprueba:* minijuego 4 (ronda 3), E7.
6. **Sabe qué es una hardware wallet y por qué protege:** las palabras nacen y viven en el aparato; el teléfono solo mira; el pago se firma dentro, y **la pantallita enseña a dónde va de verdad**, aunque el teléfono mienta. *Se comprueba:* minijuegos 1 y 3, P5.
7. **Sabe que las palabras de una hardware wallet tienen que nacer delante de ti, sin que nadie más las vea, y que también se confía en su programa:** una que te llega con palabras ya escritas o "ya configurada" es de otro; el programa, mejor libre y con su sello comprobado. *Se comprueba:* E2 (líneas de Pedrito y pensamiento), minijuego 1 (paso 3), manual.
8. **Hace un respaldo duro y lo guarda bien:** en metal, en orden, con las cuatro primeras letras de cada palabra (bastan: no hay dos palabras de la lista con esas cuatro letras iguales); comprobado; **lejos de la cajita** y en un sitio seco que solo sabe él. **La cajita sola, a un ladrón normal no le sirve sin el PIN; la chapa sola, sí.** *Se comprueba:* minijuego 2, E7, P3, P4.
9. **Deja dicho lo necesario por si falta, sin las palabras:** que existe la wallet, dónde está la chapa y a quién preguntar. *Se comprueba:* E7 (la carta de Rolando).
10. **Prueba antes de confiar:** antes de guardar de verdad, comprueba que puede sacar. *Se comprueba:* minijuego 3.

**Fuera del alcance** (solo el manual, o más adelante): **multifirma** para guardar (varias llaves, por ejemplo dos de tres; recuerda la caja de dos llaves de Tomás), **SLIP-39** (repartir la semilla en partes), la **passphrase**, **CPFP** (que quien recibe acelere), **consolidar** pagos pequeños, **montar un nodo propio**, comprar una hardware wallet de verdad y comprobar su programa, la **graduación** y la semilla con premio (capítulo 9). **Vender o comprar por la cadena con Mostrón: no** (Mostro solo funciona por Lightning; sección 17.1). **El juego no da precio de bitcoin** ni dice que vaya a subir.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 8 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja; sus manos, sí, con variante por género (esquema §8.0). |
| `guide` | **Faro**, en Susurro: E1, E5 y E8. |
| `system` | Narración de viñetas, avisos y voces con raya (*"Pedrito: —…"*). Con `from`, Pedrito en Susurro y Rolando, Mayra y Yosvany en TeVeoTodus. Con `aside`, Pedrito durante los minijuegos 1 a 3 y Mayra en el 4. |

Sin personajes nuevos en el canon.

**Pedrito** (**guía local**, como en el capítulo 7): el de los paneles solares, el de la mint La Esquina y el taller. Práctico y desconfiado con método: *"No te fíes de mí. Fíate de lo que puedes comprobar."* Armó las dos cajitas con placas que consiguió y un programa libre, y comprobó su sello (sección 8.3). Habla en viñetas y en `aside`. **En las viñetas solo se ven sus antebrazos por el borde** (regla de los personajes que hablan contigo: camisa de trabajo arremangada, un destornillador pequeño). **Mientras salen las palabras de la cajita y se estampa la chapa, está de espaldas** y habla sin mirar. Avatar `sign-kiko` (id interno del kit; no cambia, como los demás ids internos).

**Rolando** (taza de peltre; manga de cuadros): el que pidió *"algo más fuerte que el teléfono"*. Guarda lo que compró en Mostrón. Vuelve a elegir **la comisión más baja**, y esta vez está bien: no tiene prisa. Su pago se queda Pendiente toda la tarde y entra por la noche. **Prepara su cajita después del jugador, a solas**: mientras el jugador ve sus palabras, Rolando espera fuera, en el portal del taller. Escribe la carta para su hijo, el que le mandó los 100 dólares (capítulo 5). En las viñetas, solo su antebrazo con la manga de cuadros y su taza.

**Mayra** (la de los cuadernos del capítulo 2): monta "La subasta" en el portal y explica sin mandar. **Mercy** y **Yosvany**, en el portal. Yosvany pregunta lo que nadie se atreve: *"¿Y si ofrezco cero?"*

**Voz de Faro:** la de siempre. Pregunta, no explica de más. Nunca habla de sí con género.

**Variantes de género** (ejemplos):
- Pedrito: *"Mira, muchacho."* (`m`) / *"Mira, muchacha."* (`f`) / *"Mira tú."* (`n`).
- Rolando: *"Tú que ya sabes de esto, mijo…"* (`m`) / *"…mija…"* (`f`) / *"Tú que ya sabes de esto, {nombre}…"* (`n`).
- Pensamiento: *"Estoy seguro."* (`m`) / *"Estoy segura."* (`f`) / *"No tengo dudas."* (`n`).

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Naranjita | **1.4 → 1.5** (E1, desde Apklisto) | **Enviar › On-chain** activado; la comisión con `sat/vB`; **Acelerar**; **hardware wallet** en modo **solo mirar** y firma por QR (sección 9). |
| Apklisto | Instalada | E1: la actualización a la 1.5. |
| **Navegador** (nombre del capítulo 7, por decidir) | Instalado (capítulo 7) | **La Cola** (`lacola.kvola`), un explorador de bloques: la mempool, tu pago y sus confirmaciones (sección 9.6). |
| Susurro | Instalada | Faro (E1, E5, E8) y Pedrito (E1). |
| TeVeoTodus | Instalada | Rolando (E5, E7, E8), *Grupo del barrio* (Mayra convoca el portal, E5). |
| Marañón | 500 sats en fichas | Sin uso; Pedrito y Faro la nombran (el bolsillo). |
| Mostrón | 1.0 | Sin uso. |
| Ajustes | Instalada | Sin uso nuevo. El PIN del teléfono se pide al empezar (`pin_set`). |

**No son apps** (las dibuja el motor):
- **La cajita** (sección 8): un **segundo aparato** que sale junto al teléfono, como el teléfono de pruebas de Pedrito del capítulo 7: pantallita, dos botones y una cámara. Tiene su propia pantalla de PIN, su menú y su lector de QR.
- **La chapa** (minijuego 2): una chapa de acero con doce filas numeradas, los punzones y el martillo.
- **El teléfono de pruebas de Pedrito** (minijuego 3), el del capítulo 7.
- **Los cuadernos y los papelitos** del portal (minijuego 4), como en el capítulo 2.

## 4. Flujo completo

```
E0 Pantalla de bloqueo: PIN del teléfono (seis toques)
E1 La mañana: Apklisto → Naranjita 1.5 (Novedades; Enviar › On-chain ya se puede tocar) → Pedrito: "Las cajitas están listas" → Faro: P1 (qué guardar dónde)
E2 El taller (IMG-001): dos cajitas; "las palabras nacen delante de ti"; el programa libre y su sello → minijuego 1 "La cajita" (PIN, crear, palabras en la pantallita; Pedrito de espaldas, Rolando fuera) → minijuego 2 "La chapa" (cuatro letras, en orden; comprobar 3 palabras) → conectar la cajita a Naranjita (solo mirar)
E3 Guardar: Naranjita › Enviar › On-chain → pegar la dirección de la cajita → "Ver la cola" (poca) → comisión baja → Resumen: lo pegado, comparado con la pantallita → Pendiente → un bloque → en la cajita. Rolando, después de comer, también con la baja
E4 Probar que se puede sacar: minijuego 3 "La firma" (la trampa de Pedrito; QR → cajita → firmar → QR → enviar) → la cola ya se está llenando, pero el jugador no la mira → 1 000 sats a Naranjita, con la baja (2 sat/vB) → Pendiente
E5 La tarde: la cola, llena ("La miré esta mañana, no ahora"); los bloques de la tarde, sin su pago; los dos pagos, Pendientes; Rolando: "¿Otra vez?"; Mayra convoca el portal → Faro: P2
E6 El portal, sin corriente (02-everyones-ledger/IMG-002) → minijuego 4 "La subasta de la mempool" (escribir la página; ofrecer; subir la oferta)
E7 Acelerar o esperar, desde la tarjeta Cajita (elige el jugador) → la carta de Rolando (IMG-002) → dónde va la chapa
E8 Faro lo ordena (P3, P4, P5) → gancho del capítulo 9 → "Fin del capítulo 8" → portada del capítulo 9 (IMG-005)
```

### 4.0 Duración, contada paso a paso

**Regla** (la de los capítulos 6 y 7): 5 s por mensaje, línea o pensamiento; 6 s por toque o paso en una app; 8 s por decisión con opciones. Rellenar un PIN de seis puntos cuenta como un paso (6 s). Un golpe de punzón es un toque, pero los de una misma palabra se cuentan juntos (4 golpes ≈ 8 s). Los fallos se suman aparte.

| Escena | Pasos (segundos) | Total |
|---|---|---|
| E0 | PIN 6 | **0:06** |
| E1 | Banner de Apklisto 5 · abrir, Actualizar, Abrir 18 · Novedades y Seguir 11 · pensamiento 5 · Pedrito 2 banners 10 · Rolando 1 banner 5 · abrir Susurro 6 · jugador 2 mensajes 10 · Faro y P1 13 · Faro 2 mensajes 10 | **1:33** |
| E2 | Viñeta, 8 líneas 40 · minijuego 1, 3:15 (sección 5) · minijuego 2, 3:20 (sección 6) · conectar: 6 pasos 36, 3 líneas 15 · el turno de Rolando 10 | **8:16** |
| E3 | Pedrito 3 líneas 15 · Pedrito, la prisa y el `sat/vB` 10 · Recibir y Copiar en la tarjeta Cajita 12 · Enviar › On-chain, pegar, importe, "Sale de" 30 · "Ver la cola" y volver 18, 2 pensamientos 10 · elegir comisión 8 (+ alta o normal, sección 4.3) · Resumen: Recibir en la cajita y Coinciden 18, línea 5 · Enviar 6 · Pendiente, pensamiento 5 · `block`, línea 5 · cajita: saldo 6, pensamiento 5 · Rolando 3 líneas 15 | **2:48** |
| E4 | Pedrito 2 líneas 10 · minijuego 3, 3:25 (sección 7) · pensamiento 5 | **3:40** |
| E5 | Banners: Rolando 2, Mayra 1 15 · Naranjita: el pendiente 12, "Ver en La Cola" 12, 3 pensamientos 15 · Rolando, jugador y Rolando 15 · Susurro: jugador 2 mensajes 10, Faro y P2 13, Faro 2 mensajes 10 | **1:42** |
| E6 | Viñeta, 4 líneas 20 · minijuego 4, 3:50 (sección 14) | **4:10** |
| E7 | Naranjita, tarjeta Cajita: Acelerar o Esperar 8 · con Acelerar: comisión 8, PIN de la cajita 6, QR ida y vuelta 24, firmar 6, Enviar 6 (con Esperar, 2 pensamientos 10) · `block` 5 · Rolando 3 líneas 15 · carta (IMG-002): viñeta 3 líneas 15, qué pone (elegir 2 de 4) 16, Rolando 2 líneas 10 · dónde va la chapa 8, pensamiento 5 | **2:12** |
| E8 | Susurro: jugador 3 mensajes 15 · Faro y P3 13 · P4 13 · P5 13 · Faro 2 mensajes 10 · Rolando banner 5 · pensamiento 5 · fin y portada 10 | **1:24** |
| **Suma** | | **25:51** |
| Fallos probables (≈ 9 de: comisión alta en E3, palabra en el teléfono, letra mal estampada, comprobar la chapa, firmar la trampa, papelito por importe, oferta corta, P1–P5) | ≈ 9 × 10 s | **+1:30** |
| **Total realista** | | **≈ 27:20** |

**Es el capítulo más largo** (el 7 era de ≈ 18:15). No se recorta por ello. Si la persona quiere aligerarlo, la sección 17.2 (pregunta 20) propone qué partes podrían pasar a la versión corta de cada minijuego o al manual.

### 4.1 E0 y E1 — La mañana

1. **Pantalla de bloqueo** (7:40, 81 %; hay corriente y datos). Seis puntos: el PIN del teléfono (`pin_set`, capítulo 7). Indicador (`hud: salary`).
2. Banner de **Apklisto**: *"Naranjita tiene una actualización."* → ficha: **Versión 1.5**, *"Desarrollador: Equipo Naranjita"*, **Novedades:** *"Enviar por la cadena, eligiendo la comisión. Guardar con una hardware wallet."* → **Actualizar** → **Abrir** → pantalla **Novedades de la versión 1.5** → **Seguir**.
3. Pensamiento: *"Enviar › On-chain ya no está en gris."* (Objetivo oculto.)
4. Banners de **Susurro**, Pedrito: *"Las cajitas están listas. Una para Rolando y otra para ti."* · *"A las diez, en el taller. Trae tu teléfono con batería."*
5. Banner de TeVeoTodus, Rolando: *"¿Tú vas? Yo voy con la taza."*
6. **Susurro**, jugador a Faro: *"Pedrito armó una cajita para guardar sats. Dice que es más fuerte que el teléfono."* · *"Hoy vamos Rolando y yo."*
7. Faro: *"¿Y qué vas a guardar ahí? ¿Y qué vas a dejar en el teléfono?"* → **P1** (sección 10).
8. Faro: *"Lo del pan, en el bolsillo. Lo del día, en el teléfono. Lo que ahorras, en una fortaleza."* · *"Y una fortaleza no se le compra a cualquiera. Mira cómo nace."*
9. Objetivo: **Ve al taller de Pedrito**.

### 4.2 E2 — El taller

1. **Viñeta IMG-001** (10:00): el banco de Pedrito con dos cajitas, una chapa de acero, los punzones y un martillo. **En la pared del fondo, una hoja de calendario** (pieza del kit superpuesta, sección 17.3). `system`:
   - *"El taller de Pedrito, por la mañana."*
   - *"Pedrito: —Una wallet que no tiene internet, ni Bluetooth, ni cable de datos. El cable, solo para la corriente. Una pantallita, dos botones y una cámara."*
   - *"Pedrito: —Las palabras nacen aquí dentro. Y de aquí no salen. Ni al teléfono."*
   - *"Rolando: —¿Y si me la roban?"*
   - *"Pedrito: —A un ladrón de guagua, sin el PIN, no le sirve. Pero si te la quitan, no esperes: con las palabras la levantas en otra y mueves los sats."*
   - *"Pedrito: —Y no te fíes de mí. Las palabras nacen hoy, delante de ti. Si alguien te da una cajita con las palabras ya puestas, la cajita es suya, no tuya."*
   - *"Pedrito: —Y el programa que le puse es libre: cualquiera puede leer lo que hace. Su sello es el mismo que publica quien lo hizo. Lo comparé entero, como tú ayer con Mostrón."*
   - *"Pedrito: —Ahora, uno por uno. Rolando, espera fuera, que esto no se mira."* · *"Rolando: —Voy al portal. Avísame."*
2. Pensamiento: *"Como las 12 de Naranjita. Pero en una caja que nunca toca internet."* Objetivo: **Prepara tu cajita**.
3. → **Minijuego 1, "La cajita"** (sección 5).
4. → **Minijuego 2, "La chapa"** (sección 6).
5. **Conectar con Naranjita** (sección 9.4). *"Pedrito: —Ahora, que tu teléfono la vea. Solo verla."* En la cajita: **Conectar** → enseña **un QR**. En Naranjita: **Ajustes** › **Hardware wallet** › **Añadir** → escanear → *"¿Cómo la llamas?"* (rellenado: *Cajita*) → **Guardar**. En el inicio de Naranjita aparece una tarjeta nueva: **Cajita · solo mirar · 0 sats**.
6. `aside`, Pedrito: *"Ese QR deja mirar, no gastar. Con él, tu teléfono ve lo que entra y lo que sale."* · *"Pero tampoco se enseña: quien lo tenga ve todo lo que guardas."*
7. Pensamiento: *"Si me roban el teléfono, ven cuánto tengo en la cajita. Pero no pueden sacarlo."*
8. *"Pedrito: —Rolando, tu turno."* Pensamiento: *"Ahora el que espera fuera soy yo."* (Rolando prepara la suya fuera de cuadro.)

### 4.3 E3 — Guardar

1. *"Pedrito: —¿Cuánto vas a guardar?"* · *"Pedrito: —Deja en el teléfono lo del día."* · *"Pedrito: —Con mucho, se prueba primero con poco. Hoy, con esto, vale."* Objetivo: **Manda tus ahorros a la cajita**.
2. **La dirección.** Naranjita › tarjeta **Cajita** › **Recibir** → **Copiar**: la dirección, con el principio, un grupo del medio y el final destacados (esquema §2.5, ampliado).
3. **Enviar › On-chain** (ya activo): *"Por la cadena, a una dirección."* → **Pegar** (la dirección de la cajita; el motor la destaca igual) → **Importe: 7 000** (autocompletado, §6 del esquema) → **Sale de:** *On-chain · 0* (gris) / *Lightning · 9 293* ✔, con la línea del motor *"El nodo de Naranjita lo manda por la cadena. Tú se lo pagas por Lightning."* (sección 9.2).
4. **La comisión.** Tres opciones con las etiquetas de la cola tranquila (`mempool: calm`, sección 9.2): **Baja · 1 sat/vB · 140 sats** (*"hoy hay poca cola: entra pronto"*), **Normal · 2 sat/vB · 280** (*"entra pronto"*), **Alta · 4 sat/vB · 560** (*"en el próximo bloque"*) y el enlace **Ver la cola**.
   - *"Pedrito: —¿Tienes prisa?"* Pensamiento: *"No. Son ahorros. Pero antes de elegir, miro la cola."*
   - **Ver la cola** → se abre el navegador en **La Cola** (`lacola.kvola`, sección 9.6): *"Hoy hay poca cola. Para entrar en el próximo bloque basta 1 sat/vB."* Pensamiento: *"Lo mismo que dice Naranjita: con poca cola, hasta la baja entra pronto."* · Atrás.
   - **Baja** ✔. Con **Normal** o **Alta**: *"Pedrito: —¿Pagar de más para llegar antes a guardar? Hoy no hay cola."* y se vuelve a elegir (variable `alta_tentado`).
   - `aside`, Pedrito, la primera vez que se ve `sat/vB`: *"Eso es lo que pagas por cada trocito de espacio que ocupa tu pago en el bloque. Mandes 7 000 o mandes un millón, ocupa lo mismo."*
5. **Resumen:** a quién (la dirección pegada, destacada), importe 7 000, comisión 140, total 7 140. *"Pedrito: —Esa es la que pegaste. ¿Y si el teléfono la cambió al copiar? Pídesela a la cajita."* En la cajita: **Recibir** → la dirección en la pantallita. El jugador compara **lo pegado** con la pantallita y toca **Coinciden** (con **No coinciden**: *"Mira otra vez: principio, medio y final."*). Pensamiento: *"La misma. La que pegué es la de la cajita."* → **Enviar** → movimiento **Enviado · 7 000 · Pendiente**; el agua del cubo baja.
6. Pensamiento: *"Pendiente. Como lo de Rolando con Tomás. Pero hoy nadie espera por esto."*
7. **Línea `block: 1`** (con `system`: *"Un rato después."*): el pago entra. La tarjeta **Cajita** pasa a **7 000 sats** (1 confirmación). Pensamiento: *"En la cajita. Y la llave, dentro."*
8. **Rolando** (`system`, sin viñeta): *"Rolando: —Yo lo mando después de almorzar. Con la más baja."* · *"Rolando: —¿Qué me miras? Hoy no hay turbina esperando."* · pensamiento: *"Tiene razón. Esta vez, la baja está bien."*

> **Exactitud:** la comisión on-chain se paga por tamaño (`sat/vB`), no por importe. Un pago sencillo ocupa unos 140 vB (unos 141 vB con una entrada y dos salidas P2WPKH; unos 110 con una salida; comprobado en la revisión). El tiempo depende de la comisión **y de cuántos esperan**: con la cola vacía, hasta la comisión mínima entra en el siguiente bloque. **Que Naranjita mande por la cadena desde Lightning** es un **intercambio atómico** con su nodo (un *submarine swap* inverso): tú pagas una **factura retenida** por Lightning, y el nodo solo puede cobrarla cuando el pago a tu dirección en la cadena se ha hecho; si no, la factura se cancela y no pierdes nada. **O los dos pagos ocurren, o ninguno.** En el juego, el agua del cubo baja y el cubo no cambia de tamaño, así que crece "Puedes recibir" (sección 9.2).

### 4.4 E4 — Probar que se puede sacar

1. *"Pedrito: —Una cajita de la que nunca has sacado, no sabes si te deja sacar."* · *"Pedrito: —Manda un poco de vuelta a tu teléfono. A la cadena de tu Naranjita."* Objetivo: **Prueba a sacar de la cajita**.
2. → **Minijuego 3, "La firma"** (sección 7): la trampa del teléfono de pruebas; después, la firma de verdad: **1 000 sats** a la dirección **On-chain** de Naranjita, **comisión baja**, firmada en la cajita. A mediodía la cola ya se está llenando (línea `mempool: full` al empezar E4, sin aviso): la baja es ya **2 sat/vB, 280**, con la etiqueta *"puede tardar horas"*, y el jugador no vuelve a mirar la cola (Pedrito: *"Para probar, sin prisa."*).
3. Al terminar: Naranjita, movimiento **Recibiendo 1 000 · Pendiente** en On-chain; la tarjeta **Cajita**: *"5 720 sats · 1 pago pendiente"*. Pensamiento: *"El resto vuelve a la cajita, a otra dirección suya. Ahora, a esperar el bloque."*

### 4.5 E5 — La tarde

1. Pantalla de inicio (17:30, 52 %). Banners de TeVeoTodus:
   - Rolando: *"Lo mío sigue en Pendiente. ¿El tuyo?"* · *"Otra vez lo mismo. Con la más baja."*
   - *Grupo del barrio*, Mayra: *"Esta noche cortan la luz otra vez. Pasamos el rato en el portal de Rolando. Traigan los cuadernos."*
2. **Naranjita** › tarjeta **Cajita**: el pago de prueba, **Pendiente**. En su detalle: *"Comisión: 2 sat/vB"* y **Ver en La Cola** → el navegador: **la cola llena** (sección 9.6): *"Para entrar en el próximo bloque: desde 4 sat/vB."*, **los bloques de la tarde, sin tu pago**, y *"Tu pago: ofrece 2 sat/vB. Delante tiene muchos que ofrecen más."* Pensamientos: *"Esta mañana con 1 entraba. Ahora hacen falta 4."* · *"La miré esta mañana, no ahora. Antes de pagar, se mira la cola de ese momento."* · *"Ya han salido tres bloques, y ninguno me llevó. Los que pagan más le pasan por delante."*
3. **TeVeoTodus**, Rolando: *"¿Lo perdí?"* · jugador: *"No. Sigue en la cola. No es pagado, pero tampoco perdido."* · Rolando: *"Pues que espere. Hoy no le debo a nadie."*
4. **Susurro.** Jugador: *"Mandé por la cadena una prueba con la comisión baja. Miré la cola por la mañana, cuando estaba vacía, y no la volví a mirar. Ahora está llena y mi pago no entra."* · *"A Rolando le pasa igual."*
5. Faro: *"¿Y quién decide qué entra en el bloque?"* → **P2**.
6. Faro: *"Es una cola. Pero en esta cola no se pregunta quién es el último."* · *"Esta noche, en el portal, míralo con los cuadernos."*

### 4.6 E6 — El portal

1. **Viñeta** `02-everyones-ledger/IMG-002` (reutilizada: el portal de Rolando, sin corriente, la lámpara recargable y los cuadernos). 20:30. `system`:
   - *"Sin corriente. En el portal de Rolando, la lámpara y los cuadernos."*
   - *"Mayra: —Aquí se fue la luz. La cadena sigue."*
   - *"Mayra: —Vamos a jugar a la cola de los pagos. Pero la página solo tiene sitio para ocho líneas."*
   - *"Yosvany: —¿Y quién es el último?"* · *"Mayra: —Aquí no hay último. Ya verás."*
2. → **Minijuego 4, "La subasta de la mempool"** (sección 14).

### 4.7 E7 — Acelerar o esperar, la carta y la chapa

1. **Naranjita** (21:40, 40 %) › tarjeta **Cajita** (quien envía): el pago de prueba, **Pendiente**. En su detalle, el botón **Acelerar** (sección 9.3). En la parte de On-chain de Naranjita (quien recibe), el mismo pago sale como *"Recibiendo 1 000 · Pendiente"*, **sin** Acelerar. Pensamiento: *"Como en el portal: el mismo pago, con más comisión."* Decisión:
   - **Acelerar** → las opciones de la cola llena, solo las mayores que la que tiene: **Normal · 4 sat/vB · 560** ✔ y **Alta · 8 sat/vB · 1 120** (con Alta: pensamiento *"¿El doble, para mandarme 1 000 a mí? Con 4 entra."* y se vuelve a elegir). La **Baja** (2, la que ya tiene) no sale. → *"Firmar con la cajita"* → PIN de la cajita → QR → la cajita enseña *"Sustituye a un pago pendiente. Envías 1 000. Comisión: 560. Vuelve a esta cajita: 5 440 sats."* → **Firmar** → QR → Naranjita lo lee → **Enviar**. Línea `block: 1`: entra. Pensamiento: *"Firmado otra vez. Y la llave sin salir de la cajita."* (`acelero: 1`)
   - **Esperar** → pensamientos: *"No tengo prisa. Es mío y va a mi teléfono."* · *"Cuando baje la cola, entra."* Más tarde, líneas `mempool: calm` y `block: 1` con `system`: *"Pasadas las once de la noche, la cola baja. Entra."* (`acelero: 0`)
   - Las dos valen. No hay pensamiento que corrija ninguna.
2. Banner de Rolando: *"El mío no lo toco. Que entre cuando quiera."* · *"Oye, {nombre}, ¿y si un día me pasa algo? Mi hijo no sabe nada de esto."*
3. **Viñeta IMG-002**: la mano de Rolando escribiendo una carta junto a su taza, a la luz de la lámpara. `system`: *"Rolando: —Le voy a dejar una carta, cerrada."* · *"Rolando: —¿Qué le pongo?"*
4. **Qué pone la carta** (elegir al menos dos; decisión con varias opciones válidas): **Que hay una cajita con sats, y para qué sirve** ✔ · **Dónde está la chapa** ✔ · **Que pregunte a Pedrito cómo se usa** ✔ · **Las 12 palabras, por si acaso** → pensamiento: *"Entonces la carta es otra chapa. Y una carta se abre."* y no se marca. Con dos o más buenas: *"Rolando: —Que exista y dónde buscar. Las palabras, no."* · *"Rolando: —Y la carta, en casa de mi hermana. La chapa, en otro sitio."*
5. **Tu chapa.** Pensamiento: *"¿Y la mía, dónde?"* Opciones: **En la misma bolsa que la cajita** → pensamiento: *"Si se llevan una, se llevan las dos. Y la chapa sola ya vale."* y se vuelve a elegir · **Lejos de la cajita, en un sitio seco que solo sepa yo** ✔ · **En casa de Rolando, que es de confianza** → pensamiento: *"Cada sitio más es otra puerta. Y Rolando ya tiene bastante con la suya."* y se vuelve a elegir. Con la buena: *"En una bolsa de nailon, que no la toque la humedad. Y la cajita, en otro sitio."*

### 4.8 E8 — Faro lo ordena y cierre

Susurro (23:30, 33 %). El jugador escribe primero:
- *"Ya tengo cajita. Las palabras nacieron dentro y las estampé en una chapa de acero."*
- *"Mandé mis ahorros por la cadena, con la baja: había poca cola. Y saqué una prueba firmando en la cajita, sin volver a mirar la cola."*
- `acelero: 1`: *"La prueba se quedó atascada y la aceleré."* / `acelero: 0`: *"La prueba se quedó atascada. Esperé y entró."*

1. Faro: *"Si mañana se rompe la cajita, ¿qué pierdes?"* → **P3**.
2. Faro: *"¿Y si alguien encuentra la chapa?"* → **P4**.
3. Faro: *"¿Y para qué firmar en la cajita y no en el teléfono?"* → **P5**.
4. Faro: *"La cajita se puede romper. La chapa no se puede enseñar."* · *"Ya sabes recibir, enviar, guardar y desconfiar. Te queda lo último."*
5. Banner de Rolando: *"Entró. Pasadas las once de la noche. Sin turbina y sin prisa."*
6. Pensamiento: *"¿Lo último?"* Objetivo oculto.
7. **"Fin del capítulo 8"** (`title_card`) → **portada del capítulo 9** (IMG-005) con *"Capítulo 9: El faro"* (título decidido por la persona el 9 de diciembre de 2026; sustituye a "Fuera del Simulador"; sección 17.2, pregunta 12). `next: end`.

### 4.9 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, tras Faro | Ve al taller de Pedrito |
| E2, tras la viñeta | Prepara tu cajita |
| E3, tras Pedrito | Manda tus ahorros a la cajita |
| E4, tras Pedrito | Prueba a sacar de la cajita |
| E5 | (se oculta) |
| E7, al abrir Naranjita | Decide qué haces con tu pago atascado |
| E8, tras el último pensamiento | (se oculta) |

### 4.10 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1 | Actualizar | *"Toca el aviso de Apklisto y Actualizar."* |
| E2 | Conectar | *"En la cajita, Conectar. En Naranjita, Ajustes, Hardware wallet, Añadir."* |
| E3 | Copiar la dirección | *"En la tarjeta Cajita: Recibir y Copiar."* |
| E3 | Enviar | *"En Naranjita: Enviar, On-chain, y pega la dirección de la cajita."* |
| E3 | La cola | *"Toca Ver la cola antes de elegir."* |
| E3 | Comparar | *"En la cajita: Recibir. Compara lo que pegaste con la pantallita."* |
| E5 | Ver el pendiente | *"Abre la tarjeta Cajita, el pago pendiente, y toca Ver en La Cola."* |
| E7 | Acelerar | *"En la tarjeta Cajita, el pago pendiente: Acelerar o Esperar."* |

## 5. Minijuego 1: "La cajita"

**Qué enseña:** que una hardware wallet **crea sus propias palabras dentro**, delante de ti y **de nadie más**, y que **nunca las enseña al teléfono**; que tiene su propio PIN; y que las palabras **se comprueban antes de seguir**. Es la primera mitad del minijuego del currículo: *"Firmar con una hardware wallet en el Simulador"*.

**Plano "teléfono + cajita":** el teléfono del jugador se encoge a un lado y **la cajita** (sección 8) ocupa el otro, como "Tu hoja" del capítulo 3. Pedrito habla en `aside`.

### 5.1 Pasos

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | Encender | El jugador mantiene el botón derecho. La pantallita: un destello naranja tenue y el menú **Crear una wallet nueva** · **Recuperar una wallet**. *"Pedrito: —Nueva. Que nazca aquí."* (Con **Recuperar**: *"Pedrito: —¿Recuperar qué? Esta todavía no tiene nada. Nueva."*) | 0:16 |
| 2 | PIN de la cajita | Seis puntos, rellenados con toques en los dos botones, como el PIN del teléfono (capítulo 7). *"Repítelo."* *"Pedrito: —Otro distinto al del teléfono."* | 0:17 |
| 3 | Aviso | La pantallita: *"Vas a ver 12 palabras. Son tu wallet. Escríbelas lejos de cámaras y de gente."* · **Seguir**. *"Pedrito: —Las ves aquí. No en el teléfono. Y el teléfono, boca abajo."* El teléfono del jugador se pone **boca abajo** (el motor lo atenúa). *"Pedrito: —Y yo me doy la vuelta. Tus palabras no las ve nadie. Ni yo."* Pensamiento: *"Rolando, fuera. Pedrito, de espaldas. Solo yo."* | 0:26 |
| 4 | **Las palabras** | Una palabra por pantalla, con su número (*"3 de 12"*); botón derecho, siguiente. Las genera el motor (sección 8.3). No se escriben aquí: se estampan en el minijuego 2. Si el jugador intenta tocar el teléfono: pensamiento *"¿Una foto? No. Ni una foto ni una nota."* (`foto_tentado`) | 1:00 |
| 5 | Antes de estampar | *"Pedrito: —Ahora no las apuntes en papel. Van directas a la chapa."* (Ver la sección 6: la comprobación se hace con la chapa ya estampada.) | 0:05 |
| — | → minijuego 2 | | |
| 6 | Comprobar | Tras la chapa: la cajita pide **tres posiciones al azar**; el jugador escribe las letras de la chapa en una rueda de letras (en un aparato real, con los botones; en el juego, tocando la pantallita). **Al llegar a la cuarta letra, la cajita completa la palabra** sola; para una palabra **de tres letras**, el jugador toca **Listo** (con tres letras no basta para completar: *act* puede ser *act* o *action*). *"Pedrito: —¿Ves? Con cuatro letras, la reconoce."* (lo dice de espaldas, sin mirar). Si no coincide: *"Esa no es la palabra 7. Mira la chapa."* | 1:00 |
| 7 | Lista | *"Wallet lista."* El menú: **Recibir** · **Conectar** · **Firmar** · **Ajustes**. | 0:11 |
| | | **Total** (sin la chapa) | **3:15** |

- **Versión mínima** (respaldo del motor): pasos 1, 2, 4 y 7; la comprobación, de una sola palabra.
- **Pistas:** *"Mantén el botón derecho para encenderla."* · *"Crea una nueva: que las palabras nazcan aquí."* · *"Las palabras, en la pantallita. No en el teléfono."* · *"Escribe las cuatro primeras letras que tienes en la chapa."*

## 6. Minijuego 2: "La chapa"

**Qué enseña:** que el papel se moja, se quema y se pudre, y que **el metal aguanta**; que bastan **las cuatro primeras letras** de cada palabra (en la lista no hay dos palabras con esas cuatro letras iguales; las de tres letras, enteras); que van **en orden y numeradas**; que en metal **no se borra**, así que se mira antes de golpear; que **nadie más la ve mientras se hace**; y que la chapa **es** la wallet: quien la tenga, la tiene.

**Plano "escena":** fondo **IMG-003** (las manos del jugador con el punzón y el martillo sobre una chapa en blanco, en variante por género; sección 13). El motor dibuja encima **la chapa** con doce filas numeradas y, al lado, **la pantallita de la cajita** con la palabra que toca. **La chapa la sujeta un tornillo de banco.** Pedrito está **de espaldas** y habla en `aside` sin mirar.

### 6.1 Cómo se juega

1. *"Pedrito: —El papel se moja, se quema y se lo comen las cucarachas. El acero, no."* · *"Pedrito: —Y no hace falta la palabra entera. Con las cuatro primeras letras basta: en la lista no hay dos con esas cuatro letras iguales. Las de tres letras, enteras."* · *"Pedrito: —La chapa está en el tornillo. Yo sigo de espaldas."*
2. La cajita enseña la palabra **1**. Debajo de la chapa, **la caja de punzones**: las letras de la A a la Z (en orden, sin la Ñ: la lista es inglesa). El jugador toca la letra; un golpe (sonido corto) la estampa en la fila 1. Cuatro golpes, y la cajita pasa a la palabra 2. Las palabras de **tres letras** van enteras (tres golpes).
3. **Una letra equivocada:** el motor **no deja golpear** la letra que no toca; el punzón tiembla y sale el pensamiento *"Quieto. Mira antes de golpear: en el acero no se borra."* (cuenta como fallo; `golpe_tentado`). Pedrito no lo ve: está de espaldas. Así la chapa siempre sale bien y nadie se queda con una chapa estropeada.
4. Si sale una palabra de tres letras, pensamiento: *"Esta tiene tres. Entera."* En la quinta, Pedrito, sin mirar: *"Pedrito: —El número de cada fila va delante, ¿no? Sin orden, no sirve."*
5. Al terminar las doce: la chapa completa, en grande. *"Pedrito: —Ahora, la prueba."* → vuelve a la cajita (minijuego 1, paso 6).
6. Después de la comprobación: *"Pedrito: —Esta chapa es tu wallet. La cajita la puedes perder. Esto, no lo puede ver nadie."*

**Tiempo:** entrada 0:20 · doce palabras × 4 golpes (≈ 8 s por palabra, más la lectura) ≈ 2:30 · cierre 0:30 → **≈ 3:20**.

- **Versión mínima** (respaldo del motor): el jugador estampa las palabras 1 a 3; las demás se estampan con una animación rápida, sin texto de Pedrito (él no puede verlas).
- **Pistas:** *"Toca la primera letra de la palabra que enseña la cajita."* · *"Cuatro letras por palabra. Las de tres, enteras."*
- **Seguridad del motor:** la pantalla de la chapa y la de las palabras se protegen contra capturas (`FLAG_SECURE`), como en el capítulo 3; la chapa estampada **no se guarda como imagen** y no sale en "Mis notas" ni en ningún otro sitio después del minijuego.

> **Exactitud:** la lista BIP-39 en inglés está hecha para que **las cuatro primeras letras identifiquen cada palabra** sin dudas; algunas palabras tienen solo tres letras. Las placas de metal para semillas existen y muchas usan justo eso, cuatro letras por palabra. El acero inoxidable aguanta un incendio de casa mucho mejor que el aluminio, que se funde antes (comprobado en la revisión); el manual lo dice sin cifras. Estampar con punzones es un método real y barato.

## 7. Minijuego 3: "La firma"

**Qué enseña:** cómo se gasta desde una hardware wallet sin que la llave salga nunca: **el teléfono prepara el pago sin firmar**, se lo pasa a la cajita **por un QR**, **la cajita enseña en su pantallita a dónde va, cuánto y la comisión**, se firma **con el botón**, y la firma vuelve al teléfono **por otro QR**, que lo envía. Y por qué eso protege: **el teléfono puede mentir; la pantallita, no**. Es la segunda mitad del minijuego del currículo.

**Plano "teléfono + cajita"**, como el minijuego 1. Al principio, **el teléfono de pruebas de Pedrito** (el del capítulo 7) ocupa el lugar del del jugador.

### 7.1 Pasos

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | **La trampa** | *"Pedrito: —Antes, mira esto. En mi teléfono de pruebas sigue la copia de Mostrón de ayer. Y esta es mi cajita de pruebas."* · *"Pedrito: —Te mando 500 a tu Naranjita. Mándame tu dirección por Susurro."* El jugador la copia él mismo (Naranjita › Recibir › On-chain › **Copiar**) y se la manda a Pedrito por Susurro; la dirección se queda a la vista en su chat. En el teléfono de pruebas, Pedrito la copia del chat, la pega y genera el QR del pago; **su** cajita de pruebas lo lee y enseña: *"Envías 500 sats a: bcrt1q…"* con una dirección **casi igual: los primeros grupos coinciden, los últimos no**. | 0:35 |
| 2 | ¿Firmas? | *"Pedrito: —Tú decides. ¿Le doy?"* Opciones: **Firmar** → *"Pedrito: —Mira el final. Compáralo con la que mandaste."* y se vuelve a elegir (`trampa_tentado`) · **Rechazar** ✔. Al rechazar, el motor pone las dos direcciones una encima de otra y resalta los grupos distintos (como "Comparar" del capítulo 7). | 0:20 |
| 3 | Por qué | *"Pedrito: —La copia de ayer hace eso: cuando copias una dirección, la cambia por la suya."* · *"Pedrito: —El teléfono te puede enseñar lo que quiera. La cajita te enseña lo que vas a firmar de verdad."* · *"Pedrito: —Por eso se mira aquí. Siempre. Principio, medio y final. O entera."* | 0:15 |
| 4 | Preparar | Ahora, con el teléfono del jugador. El jugador copia él mismo su dirección: Naranjita › **Recibir** › **On-chain** › **Copiar** (la siguiente, sin usar). Después, tarjeta **Cajita** › **Enviar** → **Pegar** → **Importe: 1 000** → **Comisión** (la cola ya se llena, pero aquí no se mira): **Baja · 2 sat/vB · 280 · puede tardar horas** ✔ (*"Pedrito: —Para probar, sin prisa."*; con Normal o Alta: *"Pedrito: —¿Prisa por mandarte a ti mismo?"* y se vuelve a elegir) → **Resumen** → botón **Firmar con la cajita**. | 0:50 |
| 5 | QR de ida | Naranjita enseña un **QR** (*"Pago sin firmar. Escanéalo con tu hardware wallet."*). En la cajita: **Firmar** → PIN de la cajita (seis toques) → la cámara → el jugador acerca los dos (toca **Escanear**). | 0:25 |
| 6 | **Lo que enseña la cajita** | *"Envías 1 000 sats a: bcrt1q…"* (la dirección entera, en grupos) · *"Comisión: 280 sats"* · *"Vuelve a esta cajita: 5 720 sats"*. *"Pedrito: —¿Es tu dirección?"* El jugador compara el principio, un grupo del medio y el final con su Naranjita (Recibir) y toca **Coinciden**. *"Pedrito: —Y eso de abajo es el cambio: lo que sobra vuelve a la cajita, a otra dirección suya."* | 0:30 |
| 7 | Firmar | Botón derecho: **Firmar**. La cajita enseña **otro QR** (*"Pago firmado"*). | 0:08 |
| 8 | QR de vuelta | Naranjita: **Escanear la firma** → lee el QR → **Enviar**. *"Enviado · Pendiente."* | 0:17 |
| 9 | Fin | *"Pedrito: —La llave no salió de la cajita. Salió una firma, y una firma solo sirve para ese pago."* | 0:05 |
| | | **Total** | **3:25** |

- **Versión mínima** (respaldo del motor): pasos 4 a 9, sin la trampa.
- **Pistas:** *"Compara la dirección con la que mandaste: principio, medio y final."* · *"En Naranjita: la tarjeta Cajita, Enviar."* · *"En la cajita: Firmar, y escanea el QR del teléfono."* · *"Ahora es Naranjita la que escanea el QR de la cajita."*
- **La trampa no hace perder nada:** es la cajita de pruebas de Pedrito, con su propia wallet, y el pago nunca se firma. Ni el teléfono de pruebas ni la cajita de pruebas ven la wallet del jugador.

> **Exactitud:** el pago sin firmar es una **PSBT** (BIP-174, *Partially Signed Bitcoin Transaction*); el manual la nombra una vez. Pasarla por QR sin cables es lo que se llama **air-gapped**; las hardware wallets con cámara suelen usar QR animados (formato UR) cuando el pago no cabe en uno (comprobado en la revisión). La cajita enseña las salidas y la comisión porque **firma justo eso**; el **cambio** vuelve a una dirección de la propia cajita, y una buena hardware wallet comprueba que de verdad es suya. El malware que **cambia direcciones en el portapapeles** existe y es común. Una hardware wallet no sabe a dónde *querías* mandar: por eso se compara su pantalla con la dirección que te dio quien cobra.

## 8. La cajita (motor)

### 8.1 Cómo se ve

Un aparato pequeño, **hecho a mano**, que no se parece a ninguna marca: una placa en una carcasa sencilla, **pantallita a color** (dibujada por el motor, fondo oscuro, letra clara; el único color de acento es el **naranja**, porque es Bitcoin), **dos botones** (izquierdo: atrás o rechazar; derecho: seguir o firmar) y **una cámara** pequeña. La pieza del kit es IMG-004 (sección 13). El motor dibuja la pantalla dentro.

### 8.2 Pantallas

1. **Encendido:** destello naranja tenue (con animaciones reducidas, sin destello).
2. **PIN:** seis puntos, como el del teléfono (capítulo 7): se rellenan con toques, **sin cifras**. El motor no guarda ningún PIN; solo que la cajita lo tiene. Se pide al encenderla y antes de firmar.
3. **Menú sin wallet:** **Crear una wallet nueva** · **Recuperar una wallet**.
4. **Palabras:** una por pantalla, *"N de 12"*.
5. **Comprobar:** tres posiciones; rueda de letras; al llegar a la cuarta letra completa la palabra; para las de tres letras, botón **Listo**.
6. **Menú con wallet:** **Recibir** (la dirección siguiente, en grupos, con el principio, un grupo del medio y el final destacados, y su QR) · **Conectar** (el QR de solo mirar) · **Firmar** (abre la cámara) · **Ajustes** (*"Borrar la cajita"*, sin uso en este capítulo).
7. **Revisar y firmar:** destino, importe, comisión y cambio (*"Vuelve a esta cajita: N sats"*); **Rechazar** / **Firmar**. Si sustituye a un pago pendiente (Acelerar): una línea más, *"Sustituye a un pago pendiente."*, y el cambio nuevo (en E7, 5 440).
8. **QR firmado.**

### 8.3 La semilla de la cajita y la seguridad del motor

- **Otra semilla**, distinta de la de Naranjita: BIP-39, 12 palabras, lista inglesa, sin passphrase, generada **en el teléfono** con un generador aleatorio seguro, como la de Naranjita (esquema §2.5). Direcciones BIP-84 en regtest (`bcrt1q…`), cuenta `m/84'/1'/0'`.
- **Se guarda solo en el almacenamiento privado de la app**, excluida de la copia automática de Android, nunca en registros, como la de Naranjita (esquema, notas de seguridad del capítulo 3). Las pantallas de palabras y de la chapa, con `FLAG_SECURE`.
- **Naranjita no la conoce:** solo recibe la **llave pública extendida** (sección 9.4). El motor mantiene esa separación también por dentro, para que el código enseñe lo mismo que la historia (la firma la hace el módulo de la cajita).
- **Recuperar en la cajita** solo acepta semillas que generó el propio juego (como Naranjita: *"Esas palabras no son de esta wallet."*). En este capítulo no se usa.
- **Si se cierra la app** a mitad del minijuego 1 o 2, se retoma al principio de ese minijuego **con la misma semilla** (y la chapa, en la palabra donde iba).

> **Exactitud:** una hardware wallet real guarda la semilla en su memoria (a veces en un chip seguro) y la protege con el PIN; algunas, como SeedSigner, **no guardan nada** y leen la semilla de un QR cada vez (comprobado en la revisión: SeedSigner no guarda la semilla, funciona por QR y deja crear la semilla con dados). La cajita del juego sigue el modelo más común (guarda y pide PIN). **El PIN para a un ladrón normal, no a quien tenga un laboratorio:** sobre todo en un aparato hecho a mano, sin chip seguro, alguien con medios podría sacar la semilla; por eso, si te la quitan, se mueven los sats con la chapa (lo dice Pedrito en E2). Las hardware wallets **hechas a mano con una placa ESP32** existen: el programa de Blockstream Jade se puede instalar en algunas placas baratas (`# REVISAR` qué placas, si llevan cámara y qué protección pierden frente al aparato oficial: según la revisión, Jade no usa un chip seguro sino un "elemento seguro virtual" con un servidor de PIN; confirmarlo). **La confianza está también en el programa:** que sea libre y que su sello coincida con el que publica quien lo hizo (Pedrito lo dice en E2). Nada de esto sale en la historia con nombres: Pedrito no nombra marcas ni placas.

## 9. Naranjita 1.5 y lo nuevo en el teléfono

### 9.1 La versión

**Naranjita 1.5** (recomendado frente a la "4.0" de las specs 01 y 02; sección 17.2, pregunta 1). Novedades: *"Enviar por la cadena, eligiendo la comisión. Guardar con una hardware wallet."* Ajustes de la app: *"Versión 1.5 · Recibir, ver bloques, copia de seguridad, Lightning, dirección Lightning, enviar por la cadena y hardware wallet."* (La 1.4 del capítulo 6 trajo la dirección Lightning; cambiado el 10 de diciembre de 2026: hasta entonces, esta versión era la 1.4.) Actualizar no borra nada.

### 9.2 Enviar › On-chain

- **Enviar** ofrece **On-chain** (ya activo, con *"Por la cadena, a una dirección."*) y **Lightning** (como en la 1.3).
- **On-chain** → **Escanear** o **Pegar** una dirección (el motor destaca el principio, un grupo del medio y el final) → **Importe** → **Sale de** (solo si hay saldo en los dos sitios o si On-chain no alcanza): **On-chain** o **Lightning**. Con Lightning, la línea fija *"El nodo de Naranjita lo manda por la cadena. Tú se lo pagas por Lightning."* y, debajo, la nota del nodo (`onchain.swap_note`; en este capítulo, *"Hoy, el nodo de Naranjita no cobra por el cambio. Solo pagas la comisión de la cadena."*; en la vida real esos cambios cobran, y el manual lo dice). El cambio es **atómico** (sección 4.3): o salen los dos pagos, o ninguno.
- **Comisión:** tres opciones con **su tasa, su total y una etiqueta que depende del estado de la cola** en ese momento (línea `mempool`, sección 15), para que Naranjita y La Cola digan siempre lo mismo:

  | Cola | Baja | Normal | Alta |
  |---|---|---|---|
  | `calm` | 1 sat/vB · 140 · *"hoy hay poca cola: entra pronto"* | 2 · 280 · *"entra pronto"* | 4 · 560 · *"en el próximo bloque"* |
  | `full` | 2 sat/vB · 280 · *"puede tardar horas"* | 4 · 560 · *"en el próximo bloque o el siguiente"* | 8 · 1 120 · *"en el próximo bloque"* |

  El tamaño del pago es fijo en el juego (140 vB). Enlace **Ver la cola** (abre La Cola).
- **Resumen:** dirección (destacada), importe, comisión, total. **Enviar**.
- **Movimiento:** *"Enviado · 7 000 sats · comisión 140 · Pendiente"*. Si salió de Lightning, el agua del cubo baja **7 140** y crece "Puedes recibir".

### 9.3 Pendiente y Acelerar

- El **detalle** de un pago on-chain pendiente: *"Pendiente · esperando un bloque"*, *"Comisión: 2 sat/vB (280 sats)"*, **Ver en La Cola** y, **solo del lado de quien envía** y si lo firmó una llave del jugador (la On-chain de Naranjita o la tarjeta de la cajita), **Acelerar**. Del lado de quien recibe (en E4, el mismo pago visto en On-chain de Naranjita como *"Recibiendo"*) no hay Acelerar: acelerar desde quien recibe (CPFP) queda fuera del juego.
- **Acelerar** → las comisiones de **ahora** (solo las mayores que la que tiene) → **Resumen** con *"Sustituye a tu pago pendiente."* → con Naranjita, **Enviar**; con la cajita, **Firmar con la cajita** (minijuego 3, pasos 5 a 8, sin la trampa). El pago viejo desaparece de la lista; queda el nuevo.
- Lo que **salió de Lightning** (lo manda el nodo) no tiene Acelerar: *"Este pago lo manda el nodo de Naranjita."* (simplificación; manual).
- **Qué confirma un bloque:** la línea `block` mete solo los pagos pendientes que **ofrecen al menos la raya** de la cola en ese momento (`calm`: 1; `full`: 4). Los demás siguen Pendientes, y La Cola enseña esos bloques nuevos **sin tu pago** (E5).
- **Esperar** no es un botón: es no tocar nada.

> **Exactitud:** acelerar así es **RBF** (*Replace-By-Fee*): una transacción nueva que gasta lo mismo y paga **más comisión en total** (al menos la vieja más un mínimo por su tamaño) sustituye a la vieja en la mempool. Bitcoin Core acepta sustituir cualquier transacción sin marca especial desde la versión 28 (comprobado en la revisión). Quien **recibe** puede acelerar de otra forma (**CPFP**: gastar el pago pendiente con mucha comisión); solo en el manual. Si un pago nunca entra, los nodos lo **olvidan** con el tiempo (Bitcoin Core, por defecto, a las dos semanas, 336 horas; y antes si la cola se llena tanto que echan los que menos ofrecen). **Olvidado no es cancelado:** el pago firmado **sigue siendo válido**, cualquiera que lo tenga puede volver a mandarlo y puede entrar más tarde. Para anularlo de verdad hay que gastar esos mismos sats en otro pago (por ejemplo, acelerando hacia uno mismo).

### 9.4 Hardware wallet en Naranjita (solo mirar)

- **Ajustes › Hardware wallet › Añadir** → cámara → el QR de **Conectar** de la cajita → *"¿Cómo la llamas?"* (rellenado desde el guion, `hw.name`) → **Guardar**.
- **Inicio:** una tarjeta más bajo On-chain y Lightning: **Cajita · solo mirar**, con su saldo y *"N pagos pendientes"* si los hay.
- **Dentro de la tarjeta:** saldo, movimientos (cada uno en su bloque; los pagos que salen de la cajita y siguen pendientes, con **Acelerar**), **Recibir** (la siguiente dirección, con **Copiar** y la línea *"Compruébala también en la cajita."*) y **Enviar** (termina en **Firmar con la cajita**).
- **Lo que no hay:** ver las palabras de la cajita (Naranjita no las tiene), firmar sin la cajita.

> **Exactitud:** el QR de Conectar lleva la **llave pública extendida** de la cuenta (un *xpub*/*zpub* o, mejor, un *descriptor*; `# REVISAR` el formato que usa cada aparato real). Con ella se ven todas las direcciones y saldos de esa wallet, pero no se puede gastar. Por eso **es privada aunque no sea secreta**.

### 9.5 Ajustes de Naranjita 1.5

*"Versión 1.5 · …"* · **Canales** · **Hardware wallet** (la cajita, con **Quitar**: deja de mirarla; no borra nada en la cajita) · copia de seguridad (como en la 1.3) · **Acerca de**.

### 9.6 La Cola, el explorador (en el navegador)

**Recomendado:** una página del navegador del capítulo 7, **La Cola**, en `lacola.kvola` (sección 17.2, pregunta 7). La mempool, en la historia, es **la cola de los pagos**: en Cuba todo el mundo sabe lo que es una cola, y lo gracioso es que en esta **no se pregunta quién es el último**.

- **Qué tiene:** arriba, **la cola**: los pagos que esperan, como una pila de franjas, **ordenados por lo que ofrecen por cada trocito de espacio**, y la raya de **lo que cabe en el próximo bloque**; el texto del motor *"Para entrar en el próximo bloque: desde N sat/vB."* y *"Pagos esperando: muchos / pocos"* (sin cifras que parezcan exactas). Debajo, **los últimos bloques** (como "Ver el bloque" de Naranjita 1.1). Y, si se abre desde un pago, **Tu pago**: *"En la cola · ofrece 2 sat/vB · Delante tiene muchos que ofrecen más."* o *"En el bloque N · M confirmaciones"*. Los bloques que salen mientras tu pago espera se ven en la lista, **sin tu pago**.
- **Estados de la cola** (los pone el guion con la línea `mempool`, sección 15): `calm` (poca cola; basta 1) y `full` (llena; desde 4). La cola se llena al empezar E4 (sin aviso: el jugador no la mira) y vuelve a `calm` pasadas las once de la noche; entonces el pago de prueba, si no se aceleró, entra.
- **Diseño propio**, sencillo, **sin copiar el de ningún explorador real** (mempool.space es de código abierto con licencia AGPL; no se copia ni su código ni su aspecto).
- **Privacidad:** no sale en la historia más que en una línea del manual (abajo). Pedrito puede decirla en E3 si la persona lo quiere (pregunta 7).

## 10. Preguntas de Faro (comprobación dentro de la historia)

Decisiones en el chat (`choices`), sin nota, como en los capítulos 1 a 7. **Sin `questions.yaml`** (recomendado; pregunta 18): la prueba final usa la **pregunta 8** del diagnóstico (para qué es la comisión), que estas no copian.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E1 | *"¿Y qué vas a guardar ahí? ¿Y qué vas a dejar en el teléfono?"* | Lo que ahorro, en la cajita; lo del día, en el teléfono ✔ · Todo en la cajita, que es más segura · Todo en el teléfono, que es más cómodo | *"¿Y para el pan sacas de la fortaleza?"* · *"El teléfono se pierde, se rompe y te lo quitan. Ya te pasó."* |
| P2 | E5 | *"¿Y quién decide qué entra en el bloque?"* | Quien escribe el bloque, el minero: mete primero los pagos que más ofrecen por cada trocito de espacio ✔ · El que llegó primero a la cola · Los que mandan más sats | *"En esta cola no cuenta quién llegó antes. Esta tarde salieron tres bloques y tu pago seguía esperando."* · *"Rolando mandó más que tú, y espera igual."* |
| P3 | E8 | *"Si mañana se rompe la cajita, ¿qué pierdes?"* | Nada: con la chapa la recupero en otra ✔ · Todo lo que tenía dentro · Lo que no tenía confirmado | *"Lo que hay dentro son las palabras. Y las tienes en acero."* |
| P4 | E8 | *"¿Y si alguien encuentra la chapa?"* | Se puede llevar todo: por eso va escondida y lejos de la cajita ✔ · Nada: sin el PIN de la cajita no puede · Nada: solo tiene cuatro letras de cada palabra | *"El PIN es de la cajita. Con las palabras, se hace otra."* · *"Con cuatro letras, la cajita las reconoció. Cualquier wallet también."* |
| P5 | E8 | *"¿Y para qué firmar en la cajita y no en el teléfono?"* | Porque la llave nunca sale de la cajita, y su pantalla me enseña a dónde va el pago de verdad ✔ · Porque es más rápido · Porque así no se paga comisión | *"Más rápido no es. Y comisión pagaste."* · *"Acuérdate de la trampa de Pedrito."* |

- **Respuesta correcta:** *"Eso."*, *"Exacto."*
- **El orden de las opciones** varía.

## 11. El mes, el indicador y las cifras

- `inherit: [salto]`, mismo mes que los capítulos 1 a 7. `hud: salary` en E0 y E8. **El indicador no cambia** (no se mueven pesos). `# REVISAR` al escribir el guion: el momento final del indicador del capítulo 7.
- **Tamaño de un pago on-chain en el juego:** 140 vB, siempre.
- **Comisiones** (sat/vB → total para 140 vB):

| Momento | Cola | Baja | Normal | Alta |
|---|---|---|---|---|
| Mañana (E3) | `calm` | 1 → 140 | 2 → 280 | 4 → 560 |
| Desde mediodía (E4 a E7) | `full` | 2 → 280 | 4 → 560 | 8 → 1 120 |
| Pasadas las once de la noche (E7, con Esperar) | `calm` | 1 → 140 | 2 → 280 | 4 → 560 |

### 11.1 Sats del jugador

Canal de 9 800 (capítulo 4). "Hueco" = lo que puede recibir por Lightning. La comisión de ruta es 0 y el nodo no cobra por el cambio (sección 9.2).

| Momento | Lightning | Hueco | On-chain (Naranjita) | Cajita | Fichas |
|---|---|---|---|---|---|
| Al empezar | **9 293** | 507 | 0 | — | 500 |
| E3: 7 000 a la cajita, comisión 140 (sale de Lightning) | **2 153** | 7 647 | 0 | 7 000 Pendiente | 500 |
| E3: `block: 1` | 2 153 | 7 647 | 0 | **7 000** | 500 |
| E4: 1 000 a Naranjita, comisión 280 (2 sat/vB; firmado en la cajita) | 2 153 | 7 647 | 1 000 Pendiente | 5 720 + 1 pendiente | 500 |
| E7, **Acelerar** a 560 (4 sat/vB) | 2 153 | 7 647 | **1 000** | **5 440** | 500 |
| E7, **Esperar** (entra pasadas las once) | 2 153 | 7 647 | **1 000** | **5 720** | 500 |

- Cuenta: 9 293 − 7 000 − 140 = 2 153; 507 + 7 140 = 7 647. Cajita: 7 000 − 1 000 − 280 = 5 720 (o, acelerando, 7 000 − 1 000 − 560 = 5 440). El reemplazo cumple la regla de RBF: 560 ≥ 280 + 140.
- **Comisiones pagadas en el día:** 420 (con Esperar) o 700 (con Acelerar), de 9 778 sats en total. El manual lo usa: con poco dinero, la cadena cuesta; por eso lo del día va por Lightning (pregunta 16).
- **El capítulo 9 recibe** dos estados posibles de la cajita (5 440 o 5 720). El motor lleva los saldos; el guion del capítulo 9 no debería escribir la cifra de la cajita (o usar `acelero`).

## 12. Lo que cuenta el manual del alumno (no la historia)

- **Bolsillo, cartera y fortaleza:** fichas (poco y por poco tiempo), Lightning (lo del día), la cadena con una hardware wallet (lo que ahorras). Con poco dinero, una wallet de autocustodia en el teléfono, con buena copia, basta; la fortaleza se piensa cuando lo que guardas importa.
- **Enviar por la cadena:** comprueba la dirección entera o, al menos, el principio, un trozo del medio y el final; mira el importe y la comisión en el Resumen; un pago on-chain **no se puede deshacer**.
- **La comisión:** por espacio (`sat/vB`), no por importe; depende de la cola **de ese momento**: mírala justo antes de elegir (la de esta mañana no vale para esta tarde); sin prisa, la baja; con prisa, más. Con poco dinero, la comisión puede ser una parte grande: en el juego, mover 7 000 y probar con 1 000 costó 420 o 700 sats. Hay una comisión mínima por debajo de la cual los nodos ni pasan el pago (es muy baja; no se da la cifra, porque cambia con las versiones).
- **La mempool:** la cola de los pagos que esperan. No es una sola: cada nodo tiene la suya, y casi siempre se parecen mucho. Quien mina mete primero lo que más paga por espacio. Cuando el premio del bloque sea casi nada (el halving del capítulo 2), los mineros vivirán de las comisiones.
- **Pendiente no es pagado, ni perdido.** Confirmaciones: para cantidades grandes se suelen esperar varias (la costumbre es 6). Si un pago nunca entra, los nodos lo olvidan y los sats siguen donde estaban; pero **olvidado no es cancelado**: el pago firmado sigue valiendo y puede entrar más tarde. Para anularlo, se gastan esos sats en otro pago (acelerando hacia ti).
- **Acelerar:** RBF (el mismo pago con más comisión, firmado otra vez) y CPFP (quien recibe gasta el pago pendiente con mucha comisión). No todas las wallets dejan hacerlo.
- **Mandar desde Lightning a la cadena:** un **intercambio atómico** con un nodo (*submarine swap* inverso): pagas una factura retenida por Lightning y el nodo solo la cobra cuando te ha pagado en la cadena; o salen los dos pagos, o ninguno. Estos servicios cobran su comisión además de la de la cadena (`# REVISAR` ejemplos reales, como Boltz o Lightning Loop, antes de nombrarlos). En el juego, gratis, por simplificar.
- **Hardware wallets:** qué son; que firmen dentro y enseñen en su pantalla a dónde va el pago; **que las palabras nazcan delante de ti**; nunca una que llegue con palabras escritas, "ya configurada" o de segunda mano sin borrarla; compra solo a quien la hace o a quien él indica; comprueba su programa (el sello del capítulo 7) cuando el fabricante lo permita. **Ejemplos reales, sin recomendar** (como en `content/canon/apps.yaml`, con el enlace a la web oficial y sin precios; **pendiente de que la persona lo autorice**, porque `tone.md` pide consultar toda marca que no sea una app; pregunta 9): **Blockstream Jade** (con cámara, funciona por QR), **SeedSigner** (hecha por uno mismo con piezas baratas; no guarda la semilla, funciona por QR y deja crear la semilla tirando dados), y **Jade en placas ESP32 baratas** hecha por uno mismo (lo que se parece a la cajita de Pedrito). `# REVISAR`: la protección de Jade (sin chip seguro: un "elemento seguro virtual" con servidor de PIN), qué placas ESP32 sirven y qué pierden, licencias, de dónde se baja cada programa y si se consigue en Cuba. Sin cifras ni afirmaciones que no estén comprobadas. **El PIN para a un ladrón normal, no a un laboratorio:** si te quitan la hardware wallet, mueve los sats con tu copia.
- **La llave pública (solo mirar):** no deja gastar, pero enseña todo; no se comparte.
- **PSBT:** el nombre del "pago sin firmar" que va y viene por QR. Una línea.
- **El malware que cambia direcciones:** al copiar y pegar, la dirección puede no ser la que copiaste. Compara siempre en la pantalla de la hardware wallet: entera o, al menos, principio, medio y final (los estafadores fabrican direcciones que empiezan y acaban igual).
- **Respaldos duros:** metal (acero mejor que aluminio), cuatro letras por palabra (las de tres letras, enteras), en orden y numeradas; comprobados; **lejos de la hardware wallet**; en sitio seco; **una chapa vale lo mismo que la wallet**. Más de una copia, en sitios distintos, con más dinero; cada copia es otra puerta (capítulo 3).
- **Repartos bien hechos** (lo prometido en el capítulo 3): **multifirma** (por ejemplo, dos de tres: tres llaves en tres sitios y bastan dos; como la caja de dos llaves de Tomás, pero para guardar) y **SLIP-39** (la semilla repartida en partes, y bastan algunas; no es compatible con las 12 palabras BIP-39 y solo la usan algunos aparatos). Nunca partir las 12 palabras a mano (capítulo 3).
- **La passphrase:** una palabra extra que no va en la chapa. Protege si encuentran la chapa, pero si la olvidas, pierdes todo. Solo para quien sabe lo que hace (capítulo 3, pregunta 9).
- **Si un día faltas** (lo prometido en el capítulo 3): una carta cerrada **sin las palabras**: que existe la wallet, de qué tipo es (12 palabras, BIP-39), dónde está la copia, a quién preguntar. La carta y la copia, en sitios distintos. Con más dinero, hay formas mejores (multifirma con alguien de confianza; `# REVISAR` si se nombran servicios).
- **Exploradores de bloques y privacidad:** mempool.space (se nombra) y otros; buscar tu dirección o tu pago en una web ajena le dice a esa web qué te interesa. Mejor tu propio nodo, o el de alguien de confianza (capítulo 2).
- **Mostro y la cadena:** Mostro solo funciona por Lightning; para guardar lo que compras, pásalo después a tu wallet on-chain o a tu hardware wallet.
- **Lo que el juego simplificó:** el nodo de Naranjita no cobra por el cambio; los pagos siempre ocupan 140 vB; los bloques llegan cuando lo dice la historia; la cola tiene dos estados; la cajita es una pantalla en el teléfono; el PIN se rellena con toques; la chapa no deja golpear una letra equivocada; se mandaron los ahorros antes de probar a sacar (con mucho dinero, se prueba antes con poco, como dice Pedrito).
- **Quién ve las palabras:** nadie. Ni quien te vende o te arma la hardware wallet, ni quien te ayuda: se dan la vuelta o salen, como Pedrito y Rolando.
- **Glosario** del capítulo: hardware wallet, mempool (la cola), `sat/vB`, comisión, Pendiente, confirmación, acelerar (RBF), firmar, solo mirar (llave pública), cambio, PSBT, respaldo en metal, multifirma, SLIP-39, passphrase.

## 13. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja**, **sin texto** (ni letreros, ni números, ni letras estampadas, ni marcas, ni pantallas con contenido), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente.** **Los personajes que hablan contigo, solo manos y antebrazos por el borde**, con su seña. **Las manos del protagonista, en tres variantes** (`IMG-NNN-m/f/n`, esquema §8.0). Luz de lámparas crema pálida, nunca ámbar. Numeración propia del capítulo, desde IMG-001.

**La cajita tiene que ser la misma en todas:** la de la portada ya encargada (`07-the-hook/IMG-002`: placa en una carcasa sencilla, pantallita y dos botones) **más una cámara pequeña**, que aquí hace falta (sección 17.2, pregunta 21).

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E2 · el taller por la mañana | Luz de día que entra de lado. El banco de trabajo de Pedrito, de madera gastada, visto desde donde está el jugador. En el centro, **dos cajitas iguales** (sección 8.1), con la pantallita apagada; al lado, **una chapa de acero en blanco**, una cajita de **punzones de letras** y un **martillo** pequeño; al fondo del banco, un soldador y teléfonos abiertos. **Por el borde izquierdo**, los antebrazos de Pedrito: camisa de trabajo arremangada, un destornillador pequeño en la mano. **Por el borde derecho**, el antebrazo de Rolando con su **manga de cuadros** y su **taza de peltre** apoyada en el banco. Nadie más. **Detrás del banco, un trozo de pared encalada y gastada, con un clavo y un hueco libre** del tamaño de una hoja de cuaderno, a la altura de los ojos y sin nada colgado: ahí el motor pone una pieza del kit (sección 17.3). | Un brillo naranja muy tenue en las pantallitas |
| *(kit)* `calendario-pared` | E2 · sobre IMG-001 | Pieza suelta, con fondo transparente: **una hoja de calendario de pared, vieja**, de papel amarillento, con las esquinas gastadas, colgada de un clavo. Arriba, una franja **vacía** (ahí el motor escribe el mes). Debajo, una **cuadrícula de 7 columnas y 5 filas, vacía**: sin letras ni números. **Una sola casilla marcada, la de la segunda fila y la última columna**, con un trazo de **rotulador rojo oscuro**, como un círculo hecho deprisa; sin gotas ni salpicaduras. Sin año, sin dibujos ni publicidad. Misma luz que IMG-001. | Ninguno |
| IMG-002 | E7 · la carta de Rolando | De noche, sin corriente, a la luz de la **lámpara recargable** (crema pálida). Una mesa: **el antebrazo de Rolando entra por el borde derecho** (manga de cuadros; no se ve nada más de él) y su mano escribe en una hoja con un bolígrafo; **la hoja sin letras legibles** (solo trazos). Su **taza de peltre** al lado y un sobre abierto. Sin cajita ni chapa a la vista. Sin cara. | Ninguno |
| IMG-003 | E2 · fondo del minijuego 2 "La chapa" (**tres variantes**: `-m`, `-f`, `-n`) | Primer plano en primera persona sobre el banco: **un tornillo de banco** sujeta **una chapa de acero en blanco** (sin ninguna letra ni número). **Las manos del jugador**: una sujeta **un punzón de letra** vertical sobre la chapa; la otra, **un martillo** levantado. **Nadie más en el cuadro** (ni manos ni antebrazos de otros: mientras se estampa, nadie mira). Las manos del jugador según la variante (como las del kit `hands-jugador-<m|f|n>-…`). Hueco libre en la chapa para que el motor dibuje las letras. | Ninguno |
| IMG-004 *(kit)* | Minijuegos 1 a 3 · lámina | Piezas sueltas sobre fondo liso: **la cajita** de frente (pantalla **en blanco**, dos botones), **la cajita de espaldas** (con la cámara), **la chapa de acero en blanco** (rectangular, con dos agujeros para atornillar), **un punzón** y **un martillo**. Sin letras ni números. Piezas `kit/cajita-frente`, `kit/cajita-espalda`, `kit/chapa`, `kit/punzon`, `kit/martillo`. | Ninguno (la pantalla la pinta el motor) |
| IMG-005 | E8 · portada del capítulo 9, "El faro" | **Provisional** hasta aprobar la spec del capítulo 9 (`specs/09-the-lighthouse.md` propone dejarla tal cual, su pregunta 16). Amanecer sobre el barrio, visto desde una azotea: tejados, tanques de agua, antenas; muchas ventanas con un **brillo naranja** tenue (el barrio que se ha ido volviendo naranja). Al fondo, en la costa, **un faro**. Sin figuras. | Las ventanas y la luz del faro |

**Reutilizados (sin encargo):** `02-everyones-ledger/IMG-002` (el portal con la lámpara y los cuadernos, E6 y fondo del minijuego 4); el teléfono de pruebas de Pedrito (motor, capítulo 7); `sign-kiko`, `sign-rolando`, `sign-mayra`, `sign-yosvany`, `sign-mercy` (kit); las manos del jugador del kit, si el motor las pone junto a la cajita.

**Nadie ve las palabras:** ninguna imagen enseña a otra persona mirando la cajita encendida o la chapa estampada.

**No se encargan (lo hace el motor):** las pantallas de la cajita y de Naranjita 1.5, los QR, La Cola, la chapa con sus letras, los papelitos y la página del minijuego 4, el PIN.

**Presupuesto:** 3 viñetas (una con tres variantes) ≈ 450–650 KB; la lámina del kit ≈ 60–100 KB.

## 14. Minijuego 4: "La subasta de la mempool"

**Qué enseña:** que el espacio del bloque es limitado; que quien escribe la página **mete primero lo que más paga por cada línea**, no lo que más paga en total ni lo que mueve más dinero; que si ofreces poco, esperas; y que **se puede subir la oferta** del mismo pago. Es el minijuego del currículo: *"La subasta de la mempool"*.

**Plano "escena":** fondo `02-everyones-ledger/IMG-002`. Encima, el motor dibuja **la mesa del capítulo 2**: **la página** (con **8 líneas**) y, a un lado, **la cola**: **papelitos** con el nombre de quien paga, el importe que manda, **cuántas líneas ocupa** (1, 2 o 3) y **lo que ofrece** en total. Al tocar un papelito, el motor enseña también **lo que ofrece por línea**. Mayra habla en `aside`.

| Ronda | Qué pasa | Tiempo |
|---|---|---|
| **1. Tú escribes la página** | *"Mayra: —Hoy escribes tú la página. El premio es lo que ofrecen los papelitos que metas."* La cola tiene 10 papelitos (14 líneas); caben 8. Entre ellos: **Yosvany manda 1 000 000** (2 líneas, ofrece 2: **1 por línea**; *importe enorme, oferta mínima*), **un papelito grande** (3 líneas, ofrece 8: menos de 3 por línea), varios pequeños que ofrecen más por línea y **Rolando** (1 línea, ofrece 1: **1 por línea**). El jugador arrastra papelitos a la página hasta llenarla; un contador enseña el premio. **Meta:** el premio máximo (el motor lo calcula; `goal` en el guion). Si mete a Yosvany por su importe: *"Mercy: —¿Y a ti qué te da que mande un millón? Te paga 1."* Si deja fuera el grande y mete pequeños que pagan más por línea, bien. Al llegar a la meta: *"Mayra: —¿Ves? Rolando se queda fuera. No por llegar tarde. Por ofrecer poco."* | 1:30 |
| **2. Tú pagas** | Tu papelito (1 línea). La cola enseña lo que ofrecen los demás. *"Mayra: —¿Cuánto ofreces para entrar en la próxima página?"* Opciones: **1** → la página se llena sin ti: *"Mayra: —Te quedaste en la cola. Para la próxima, o la otra."* y se vuelve a elegir · **4** ✔ (justo lo que pide la raya) · **10** → entra, y *"Mayra: —Entraste. Pero con 4 bastaba. Mira la cola antes."* (vale, sin volver a elegir) | 0:45 |
| **3. Subir la oferta** | Tu papelito de antes (1 línea, ofrece 1: 1 por línea) sigue en la cola. Llegan papelitos nuevos que ofrecen más y lo empujan hacia abajo. Botón **Subir la oferta**: el motor **tacha el papelito viejo** y pone **uno nuevo, del mismo pago, con 4** (4 por línea). *"Mayra: —El mismo pago. No se cobra dos veces: el viejo se rompe."* Entra en la página siguiente. Yosvany: *"—¿Y si ofrezco cero?"* · Mayra: *"—Con cero, ni te ponen en la cola. Nadie te apunta."* | 1:05 |
| Cierre | Mercy: *"—¿Y el premio del dado, el de los 25?"* · Mayra: *"—Cada vez es menos. Algún día, el que escribe la página vivirá de esto."* · Rolando: *"—Pues que el mío espere. Hoy no hay turbina."* | 0:30 |
| | **Total** | **3:50** |

- **Sin dados** esta vez (ya se jugó en el capítulo 2): *"Mayra: —Supón que ganaste la tirada."*
- **Versión mínima** (respaldo del motor): ronda 1 con 5 papelitos y la ronda 3.
- **Pistas:** *"Toca un papelito: mira lo que ofrece por línea."* · *"Lo que manda no importa. Importa lo que te paga por su sitio."* · *"Mira dónde está la raya de la página."* · *"Toca Subir la oferta en tu papelito."*
- **Cifras de la ronda 1** (propuesta, comprobada a mano; el lint comprueba que `goal` es el máximo y es único): página de **8 líneas**. Papelitos (líneas / oferta): A 1/6 · B 1/5 · C 1/5 · D 2/8 · F 1/4 · G 1/3 · Mercy 1/2 · **E (el grande) 3/8** · **Yosvany 2/2** (manda 1 000 000) · **Rolando 1/1**. Máximo único: **A, B, C, D, F, G y Mercy = 8 líneas, premio 33**. Las alternativas con E dan 32 o menos (A, B, C, D, E = 32; A, B, C, E, F, G = 31); Yosvany nunca mejora nada. Quedan fuera E, Yosvany y Rolando.

> **Exactitud:** quien mina elige las transacciones por **comisión por vbyte** (en la práctica, por paquetes con sus padres e hijos); el bloque tiene un límite de peso; por debajo de una comisión mínima, los nodos ni pasan el pago (*"ni te ponen en la cola"*). Ese mínimo era 1 sat/vB y Bitcoin Core lo bajó a 0,1 sat/vB (`# REVISAR` en qué versión); el manual no da la cifra. En el juego, "líneas" = vbytes, y la página de 8 líneas es un bloque de juguete.

## 15. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon.**

1. **App `jade` → `cajita`** en la lista de apps del esquema (§2): `jade` es una marca real y el juego no la usa en la historia. La cajita no es una app del teléfono: es un **aparato** que el motor dibuja junto a él (como el teléfono de pruebas del capítulo 7). Propuesta: `device: cajita` en la escena, o una vista del motor que abren los minijuegos y `await`.
2. **Naranjita 1.5:**
   ```yaml
   naranjita:
     version: "1.5"
     whats_new: "Enviar por la cadena, eligiendo la comisión. Guardar con una hardware wallet."
     onchain:
       vsize: 140                     # Tamaño fijo de un pago en el juego
       swap_note: "Hoy, el nodo de Naranjita no cobra por el cambio. Solo pagas la comisión de la cadena."
     hw:
       name: Cajita                   # Nombre con el que sale la tarjeta
     ln_address:                      # Desde la 1.4 (capítulo 6, spec 06 §7.12); se hereda igual
       domain: naranjita.kvola        # Terminación del juego (spec 07 §16.4, 10 dic 2026)
     fallback:
       version: "1.4"
       channel: 9800
       local: 9293
       verified: true
       ln_address: mamey27@naranjita.kvola   # Dirección por defecto si se juega suelto (el apodo de la lista)
   ```
   Lint: `onchain` y `hw` solo con `version` ≥ 1.5.
3. **Línea `mempool: calm | full`**: cambia, desde esa línea, el estado de la cola: lo que enseña La Cola, la raya para entrar en un bloque y **las comisiones y etiquetas** que ofrece Naranjita (tabla de la sección 9.2). Opcional, **`fees: { low, normal, high }`** (sat/vB, enteros, `low < normal < high`) para cambiar las cifras de un estado. Se aplican como `receive`.
4. **Acciones nuevas (`await`):** `send_onchain: { to: cajita | naranjita, amount, source: lightning | onchain, fee: low | normal | high }` (el guion fija la comisión buena; las otras disparan los `thoughts`); `hw_add` (Añadir hardware wallet); `hw_receive_check` (tocar **Coinciden**); `sign: { device: cajita }` (QR de ida, firmar, QR de vuelta y Enviar); `accelerate: { fee }` (solo desde quien envía: la On-chain de Naranjita o la tarjeta de la cajita; lint: `fee` mayor que la del pendiente y con la regla de RBF) y la rama de esperar; `browser: lacola.kvola` (ya existe en el capítulo 7).
5. **`naranjita.thoughts`** admite claves nuevas: `fee_too_high`, `wrong_source`… (textos de pantalla, como en la 1.2).
6. **Movimientos on-chain salientes** y el **cambio**: `block` confirma los pagos pendientes (entrantes y salientes) **que ofrecen al menos la raya de la cola** en ese momento (`calm`: 1 sat/vB; `full`: 4); los demás siguen Pendientes y La Cola enseña esos bloques sin ellos. Con `accelerate`, el pendiente viejo se sustituye. Lint: cada pago pendiente que el guion da por confirmado entra en un `block` con la cola a su favor.
7. **Minijuegos nuevos:** `type: hw_setup` ("La cajita": `pin`, `create`, `words`, `verify: 3` con autocompletar a la cuarta letra y **Listo** para las de tres, `hints`); `type: plate` ("La chapa": `letters: 4`, `rows: 12`, `minimal_rows: 3`, `hints`); `type: sign` ("La firma": `trap: { from: Pedrito, amount: 500, differ: tail }` opcional, `amount`, `fee`, `hints`); `type: auction` ya existe (§12.4, la imprenta) y **no** se reutiliza: `type: mempool` ("La subasta": `lines: 8`, `slips: [{ who, amount, lines, offer }]`, `goal`, `your_offer_options`, `bump_to`, `hints`). Lint: en `mempool`, `goal` es el máximo de la mochila y deja fuera a quien diga el guion (`left_out: Rolando`).
8. **El navegador:** página **La Cola** con bloques dinámicos del motor: `blocks: [{ mempool: true }, { recent_blocks: true }, { your_tx: true }]`. Hasta ahora las páginas eran estáticas (capítulo 7, punto 13 de su esquema); esto es lo primero dinámico.
9. **Variables locales:** `alta_tentado`, `foto_tentado`, `golpe_tentado`, `trampa_tentado` (0/1) y **`acelero`** (0/1), que se hereda al capítulo 9 (`inherit: [salto, acelero]`, si el 9 la usa).
10. **La cajita se hereda** como Naranjita (§13): su semilla, su PIN puesto (`cajita_pin_set`), sus direcciones y su saldo; y la tarjeta de Naranjita.
11. **Imágenes con variantes** (§8.0): IMG-003 como fondo de minijuego con `-m/-f/-n`.

12. **Piezas del kit sobre la viñeta** (`props`, esquema §8.6, ya documentado; pendiente en `lint-content` y en el motor): en `s2-taller` (o como se llame la escena de IMG-001 en E2), la hoja de calendario de la sección 17.3:
    ```yaml
    props:
      - kit: calendario-pared
        rect: [0.70, 0.08, 0.18, 0.22]   # Provisional: se mide cuando llegue IMG-001
        calendar: { month: Julio, first_column: 4, days: 31 }
    ```
    `# REVISAR`: si las hojas de calendario de pared en Cuba empiezan la semana en lunes o en domingo. Con domingo, `first_column: 5`, y la casilla marcada de la pieza pasa a la primera columna de la tercera fila.

**Canon y documentos (pendiente de decisión):**
- `glossary.yaml`: **hardware wallet** (evitar *billetera fría*, *monedero de hardware*, *cold wallet*), **mempool** (se explica como "la cola de los pagos"), **sat/vB**, **acelerar** (RBF solo en el manual), **firmar**, **solo mirar**, **cambio** (lo que vuelve a tu wallet), **chapa** / **respaldo en metal**.
- `docs/curriculum.md` y `docs/game-design.md`: ya dicen "La subasta de la mempool" y "Firmar con una hardware wallet en el Simulador"; añadir que la hardware wallet del juego es **la cajita** y quitar las marcas de la fila 8 si la persona quiere que las marcas solo estén en los manuales.
- `docs/architecture.md` §5: nombra Jade y SeedSigner como modelos de flujo; puede quedarse (no es contenido del juego).
- `specs/01-melting-money.md` §15 (tabla con "3.0" y "4.0"), `specs/02-everyones-ledger.md` decisión 7 ("4.0") y `content/canon/apps.yaml` (`naranjita.does`): actualizar a **1.5** cuando se decida.
- `specs/06-the-plaza.md` §15: **hecho** (9 de diciembre de 2026): el gancho del capítulo 8 ya no dice "vender o comprar por la cadena" (Mostro solo funciona por Lightning).

## 16. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona a ritmo normal (tres personas, Android de gama baja). **Sin techo.**
- [ ] Nada avanza solo por tiempo; los bloques llegan por el guion.
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue la sección 4.9.

**On-chain y comisiones**
- [ ] Enviar › On-chain dice *"Por la cadena, a una dirección."*; la dirección **pegada** se compara con la pantallita de la cajita (principio, medio y final), y el jugador copia él mismo sus direcciones.
- [ ] Cada comisión enseña su tasa en `sat/vB` y su total; queda dicho que se paga por espacio, no por importe.
- [ ] El jugador mira la cola antes de elegir en E3; en E4 no la mira y en E5 descubre que la cola de la mañana ya no valía. Las etiquetas de comisión de Naranjita dicen lo mismo que La Cola en cada momento.
- [ ] Un bloque solo confirma los pagos que ofrecen al menos la raya; La Cola enseña los bloques de la tarde sin el pago de prueba.
- [ ] Pendiente se presenta como "ni pagado ni perdido"; el manual dice que olvidado no es cancelado.
- [ ] Acelerar solo sale del lado de quien envía (la tarjeta Cajita), sustituye al pago viejo y pide firmar otra vez; Alta se frena con un pensamiento; esperar también vale.

**Hardware wallet y respaldos**
- [ ] Las palabras de la cajita **solo** salen en la pantallita y en la chapa; nunca en el teléfono, ni en una foto, ni en una nota; pantallas con `FLAG_SECURE`.
- [ ] Queda dicho que las palabras tienen que nacer delante de ti y que el programa de la cajita es libre y con su sello comprobado.
- [ ] **Nadie más ve las palabras ni la chapa:** Rolando espera fuera, Pedrito está de espaldas, la chapa la sujeta un tornillo de banco y ninguna imagen enseña a otra persona mirando.
- [ ] La chapa lleva cuatro letras por palabra (las de tres, enteras), en orden y numerada, y se comprueba en la cajita (autocompletar a la cuarta letra; Listo para las de tres).
- [ ] Naranjita solo mira la cajita y no puede firmar sin ella; queda dicho que la llave pública es privada.
- [ ] En "La firma", la cajita enseña destino, importe, comisión y cambio, y la trampa de la dirección cambiada se rechaza comparando con Naranjita.
- [ ] La chapa se guarda lejos de la cajita; la carta de Rolando no lleva las palabras.

**Contenido**
- [ ] Se explican la primera vez: hardware wallet, mempool (la cola), `sat/vB`, acelerar, solo mirar, cambio.
- [ ] Ninguna marca de hardware wallet en la historia; las reales, en el manual solo si la persona lo autoriza (pregunta 9), sin recomendar y con `# REVISAR` donde falte confirmar.
- [ ] Ninguna frase promete que el PIN protege de todo: para a un ladrón normal, no a un laboratorio.
- [ ] Nadie comenta el precio de bitcoin.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Nadie nombra el juego, el Simulador ni la práctica (el título del capítulo 9 ya es "El faro", pregunta 12).
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco, mensajería ni tienda reales en la historia; La Cola no copia el diseño de ningún explorador real.
- [ ] Imágenes: sin texto, sin letras en la chapa ni en la carta, solo antebrazos de quien habla contigo, manos del jugador en tres variantes.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

**Técnica**
- [ ] Funciona sin conexión.
- [ ] Jugado suelto: Naranjita 1.4 con el canal de 9 800 (9 293 de tu lado), 0 en la cadena, copia comprobada; Marañón con 500 fichas; `pin_set`.
- [ ] La semilla de la cajita se genera con un generador seguro, no se guarda en la copia automática de Android, no sale en registros y Naranjita no la conoce.
- [ ] Si se cierra la app a mitad de un minijuego, se retoma al principio de ese minijuego con la misma semilla.
- [ ] Las cuentas de la sección 11.1 cuadran en las dos ramas (Acelerar y Esperar).

## 17. Ganchos y decisiones

### 17.0 Ganchos para el capítulo 9

- La **cajita** y la **chapa** se heredan; el jugador sabe **enviar por la cadena, firmar y acelerar**: justo lo que pide el último reto (mover los fondos de una semilla comprometida a una wallet propia). El destino natural de ese reto es **la cajita** (`# REVISAR` con la spec del capítulo 9). **Nota (9 de diciembre de 2026):** el borrador del capítulo 9, "El faro", cambia ese reto: el jugador manda lo grande a la cajita antes de emigrar, la borra y la recupera con la chapa al llegar; el cebo sustituye a la semilla con premio (sección 16.2, pregunta 1, de esa spec).
- **La semilla que te dan nunca es tuya** (capítulo 7, estafa del cebo): Pedrito ya lo dijo aquí de las cajitas (*"si alguien te da una cajita con las palabras ya puestas, es suya"*).
- **Las 12 palabras del premio:** este capítulo no da ninguna (decisión 12 del capítulo 3: la mecánica se rediseña aparte).
- **Hoja de ruta de Naranjita:** 1.5 = enviar por la cadena y hardware wallet.

### 17.1 Decididas (heredadas)

- **Enviar › On-chain** llega en este capítulo con *"Por la cadena, a una dirección."* (decisión del 9 de diciembre de 2026, capítulo 4).
- **La duración es solo una referencia**; la versión mínima, solo respaldo del motor.
- **Manos del protagonista** con variante por género (esquema §8.0); **personajes que hablan contigo**, solo manos y antebrazos por el borde.
- **Sin marcas reales de hardware wallets en la historia.**
- **El PIN del teléfono** se pide al empezar (capítulo 7).
- **Sin derrota** y nada avanza solo por tiempo.
- **Los ids internos no cambian** (`sign-kiko` sigue siendo el avatar de Pedrito).

**Aplicado de la revisión del 9 de diciembre de 2026**:
- **Nadie ve las palabras:** Rolando espera fuera, Pedrito se da la vuelta, la chapa va en un tornillo de banco (IMG-003 sin manos de otros) y hay criterio de aceptación.
- **El pago de prueba se atasca porque el jugador no vuelve a mirar la cola** (opción B): la cola se llena al empezar E4, la baja ya es 2 sat/vB, y en E5 el jugador piensa *"La miré esta mañana, no ahora."* Cifras rehechas (cajita 5 720 o 5 440; comisiones del día 420 o 700).
- **Las etiquetas de comisión dependen del estado de la cola** (sección 9.2).
- **Un bloque solo confirma los pagos por encima de la raya**; La Cola enseña los bloques de la tarde sin el pago de prueba.
- **Acelerar solo desde quien envía** (la tarjeta Cajita); el pago entrante no tiene botón; CPFP, fuera.
- **En E3 se compara lo pegado** con la pantallita, en el Resumen.
- **Lightning → cadena, solo como intercambio atómico** (*submarine swap* inverso con factura retenida), sin nombrar wallets concretas.
- **"Con cero, ni te ponen en la cola."**
- **Comprobar la chapa:** autocompletar a la cuarta letra y **Listo** para las palabras de tres.
- **"Con esas cuatro letras iguales"** en lugar de "que empiecen igual".
- **Pedrito dice que el programa de la cajita es libre y que comprobó su sello** (E2). Los dados, a la pregunta 5.
- **Olvidado no es cancelado** (secciones 9.3 y 12).
- Menores: "cable de datos"; el PIN para a un ladrón normal, no a un laboratorio; "1 por línea" en los papelitos; P2 con "el minero" y "por cada trocito de espacio"; Acelerar con Alta se frena y la Baja no sale; la cajita enseña el cambio (5 440) al acelerar; "pasadas las once de la noche"; comparar principio, medio y final (o entera); el jugador copia sus direcciones él mismo; `sign-kiko` se queda; IMG-002 con el antebrazo de Rolando por el borde; el mínimo de comisión (0,1 sat/vB) no se cifra en el manual.
- **Línea de Pedrito** (E3): *"Con mucho, se prueba primero con poco. Hoy, con esto, vale."*
- **Mostrón por la cadena, fuera:** Mostro solo funciona por Lightning; quitado también del gancho de la spec 06.
- `# REVISAR` resueltos por la revisión: 141/110 vB, RBF completo por defecto en Bitcoin Core 28, olvido a las 336 horas, la costumbre de 6 confirmaciones, SLIP-39 incompatible con BIP-39, Mostro solo Lightning, acero mejor que aluminio, SeedSigner (no guarda la semilla, QR, dados), PSBT por QR animado UR. **Siguen abiertos:** la protección de Jade y de las placas ESP32, el formato del QR de Conectar, la versión de Bitcoin Core que bajó el mínimo a 0,1 sat/vB, los ejemplos reales de *swaps* (Boltz, Lightning Loop) y la equivalencia en CUP de 7 000 sats.

### 17.2 Abiertas (para la persona; con la recomendación del revisor cuando la hay)

1. **Nombre de la versión: "1.5" o "4.0".** Las specs 01 y 02 decían "4.0" (y "3.0" para Lightning, que acabó siendo 1.3). Esta spec recomendaba "1.4"; desde el 10 de diciembre de 2026 la 1.4 es la de la dirección Lightning (capítulo 6, E6b; primero se pensó para el capítulo 7), así que la de este capítulo pasa a **1.5**. **Recomendación: 1.5**; actualizar la tabla de la spec 01, la decisión 7 de la spec 02 y `apps.yaml`.
2. **De dónde salen los sats para la cadena:** Enviar › On-chain "sale de Lightning" con un intercambio atómico con el nodo de Naranjita (el agua del cubo baja y vuelve el hueco). Alternativas: cerrar el canal o que alguien pague por la cadena. **Recomendación (y del revisor): el intercambio atómico.**
3. **Comisión del nodo por el intercambio: 0** en el juego, con `swap_note`, como la comisión de ruta de los capítulos 4 a 7. **Recomendación (y del revisor): 0, y el manual dice que en la vida real se cobra.**
4. **"La cajita"** como nombre en la historia y `jade` → `cajita` en el esquema. **Recomendación:** sí a las dos cosas (`jade` es una marca real).
5. **Crear la semilla de la cajita con dados**, como deja SeedSigner (une con los dados del capítulo 2 y enseña que el azar se puede comprobar). Costaría unas 50 tiradas, o una versión corta. **El revisor lo propone.** **Mi recomendación:** en el manual por ahora; si la persona lo quiere en la historia, como paso opcional del minijuego 1 con una versión corta.
6. **Comprobar el programa de la cajita con el sello, como paso jugable** (Pedrito enseña el sello y el jugador lo compara en el navegador). Ya está la línea de Pedrito en E2. **Recomendación:** dejar solo la línea y el manual hasta confirmar cómo se comprueba de verdad el programa de una cajita hecha a mano.
7. **El explorador "La Cola"** (`lacola.kvola`) en el navegador del capítulo 7, con bloques dinámicos del motor. **Recomendación (y del revisor): sí.** La línea de privacidad de Pedrito, solo en el manual.
8. **Acelerar a elección** (Acelerar o Esperar, las dos valen). **Recomendación (y del revisor): sí.** Coste: dos saldos posibles de la cajita (5 440 o 5 720) para el capítulo 9.
9. **Marcas de hardware wallets en el manual** (Blockstream Jade, SeedSigner, Jade en placas ESP32): `tone.md` pide consultar toda marca que no sea una app. **Recomendación (y del revisor, que pide consultarlo):** sí, solo en el manual, sin recomendar, con la web oficial y sin precios.
10. **La trampa de la dirección cambiada** en "La firma". **Recomendación (y del revisor): dejarla.**
11. **Guardar antes de probar a sacar**, con la línea de Pedrito *"Con mucho, se prueba primero con poco. Hoy, con esto, vale."* (ya puesta). **Recomendación (y del revisor): sí.**
12. ~~**El título "Fuera del Simulador"** sale en la portada al final de este capítulo y nombra el Simulador dentro de la historia.~~ **Decidido por la persona (9 de diciembre de 2026): "El faro"** (`specs/09-the-lighthouse.md`).
13. **"La chapa": las 12 palabras a golpes** (≈ 48 toques) **o 3 y el resto animado.** **Recomendación:** las 12; la versión mínima, 3.
14. **Comprobar la chapa:** tres palabras en la cajita, o borrarla y recuperarla entera. **Recomendación:** tres palabras; el manual dice que con mucho dinero se prueba a recuperar entera.
15. **La carta de Rolando** (herencia) en la historia. **Recomendación:** sí, corta.
16. **Las cifras de comisión** (1/2/4 y 2/4/8 sat/vB, 140 vB): el día cuesta 420 o 700 sats sobre 9 778, entre un 4 % y un 7 %. **Recomendación:** mantenerlas.
17. **Guía local: Pedrito** otra vez, y Mayra en el portal. **Recomendación:** sí.
18. **`questions.yaml`: no**, como los capítulos 4 a 7; la prueba final ya tiene la pregunta 8. Si la persona quiere medir la hardware wallet, habría que añadir una pregunta al diagnóstico del Prólogo.
19. **Glosario** (sección 15). **Recomendación:** añadir los términos al aprobar la spec.
20. **Duración (≈ 27:20).** **Recomendación:** aceptarla. Si se quiere aligerar, por orden: la versión corta de "La chapa", sin la trampa de "La firma", y sin la ronda 2 de "La subasta".
21. **La cámara de la cajita:** la portada ya encargada (`07-the-hook/IMG-002`) no la tiene. **Recomendación:** que IMG-004 la ponga **detrás**, así la portada sigue valiendo.
22. **Una hardware wallet para 7 000 sats.** En la vida real nadie la compra para tan poco; en la historia es una parte grande de un salario (`# REVISAR` la equivalencia en CUP). **Recomendación:** aceptarlo, con la línea del manual *"la fortaleza se piensa cuando lo que guardas importa"*.

23. **El arco de Faro: casi no aparece** (propuesta, 9 de diciembre de 2026, tras la decisión de la persona de que Faro no aparezca en el capítulo 6; la spec 07, sección 16.2, punto 7, propone que en el 7 salga solo en E1). Para que su despedida del capítulo 9 tenga sentido, aquí Faro sale **menos que en el 7: una sola vez, al final**. Este borrador todavía le da E1, E5 y E8 con cinco preguntas. **Propuesta:**
   - **P1** (*"¿Y qué vas a guardar ahí? ¿Y qué vas a dejar en el teléfono?"*) la hace **Pedrito** en el taller, mientras arma la cajita; *"Lo del pan, en el bolsillo. Lo del día, en el teléfono. Lo que ahorras, en una fortaleza."* lo puede decir él o completarlo el jugador.
   - **P2** (*"¿Y quién decide qué entra en el bloque?"*) pasa al **portal**, la noche de E5, con los cuadernos: la pregunta la hace **Rolando** (su pago también está atascado) y la ordena **Mayra**, que ya convoca el portal.
   - **E8, P3 a P5:** **Rolando pregunta y el jugador explica**, como en el capítulo 6 (Rolando también tiene su cajita; la carta para su hijo le da peso a *"¿y si mañana se rompe la cajita?"*). *"La cajita se puede romper. La chapa no se puede enseñar."* lo dice el jugador.
   - **La única aparición de Faro:** al final de E8, el jugador le escribe una línea (*"Hoy hice mi chapa. Y Rolando, la suya."*) y Faro contesta solo el gancho: *"Ya sabes recibir, enviar, guardar y desconfiar. Te queda lo último."* Opcional: un pensamiento antes, *"Hace días que no le escribo a Faro."*
   - Sección 3 (`guide`: solo E8), Susurro, sección 10 y la duración se rehacen si la persona lo acepta.
   - **Capítulo 9:** Faro vuelve para la puerta (E1) y la despedida (E8); se propone que sus preguntas intermedias (P2, el cebo; P3, el hueco del cubo) pasen también a Pedrito o a Rolando, para que Faro solo abra y cierre. La persona decide.

### 17.3 Decorado del taller (decidido por la persona, 10 de diciembre de 2026)

- En E2, sobre IMG-001, **una hoja de calendario de pared** colgada en la pared del fondo: la pieza del kit `calendario-pared` (sección 13), superpuesta con `props` (sección 15, punto 12; esquema §8.6). El motor escribe *"Julio"* arriba y los números del mes; sin año. **Nadie lo comenta** y no sale en ninguna línea ni en el manual.
- **No va pintado en IMG-001**, para que la imagen se pueda reutilizar sin él: **en el capítulo 9 (E6), que reutiliza IMG-001, no se pone** (spec 09, sección 4.6).
- **Duración:** sin cambio (no tiene texto).

### Imágenes necesarias (resumen)

- **IMG-001** · E2 · el taller por la mañana: dos cajitas, chapa, punzones y martillo; antebrazos de Pedrito (izquierda) y de Rolando con su taza (derecha); detrás, un trozo de pared con un clavo y un hueco libre.
- **`kit/calendario-pared`** *(kit)* · E2 · una hoja de calendario de pared vieja y amarillenta, cuadrícula vacía de 7 × 5, una casilla (segunda fila, última columna) marcada con rotulador rojo oscuro; fondo transparente.
- **IMG-002** · E7 · la carta de Rolando: su antebrazo por el borde derecho, la mano escribiendo a la luz de la lámpara, hoja sin letras, taza de peltre.
- **IMG-003** · E2 · fondo de "La chapa" (`-m`, `-f`, `-n`): la chapa en blanco en un tornillo de banco y las manos del jugador con punzón y martillo; nadie más en el cuadro.
- **IMG-004** *(kit)* · lámina: cajita de frente y de espaldas (con cámara), chapa en blanco, punzón, martillo.
- **IMG-005** · E8 · portada del capítulo 9, "El faro" (provisional): amanecer sobre el barrio con ventanas naranjas y un faro al fondo.
