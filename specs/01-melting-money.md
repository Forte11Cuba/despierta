# Spec del capítulo 1: "El dinero que se derrite"

> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/01-melting-money/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El modelo de formato y las reglas del teléfono están en [00-prologue.md](00-prologue.md); aquí solo se repite lo que cambia o se añade.

## 1. Resumen

A la mañana siguiente de seguir la luz, la corriente volvió de madrugada y el teléfono cargó un poco. Faro retoma la pregunta del Prólogo: *¿quién decide cuánto vale tu dinero?* Antes de responderla, el día te pone delante otra: ¿para qué sirve el dinero?

1. **Sin pesos que sirvan**, Yunior te ofrece el pollo a cambio de algo. Consigues el pollo **por trueque**, por el grupo de compraventa del barrio y por privado, de vecino en vecino (minijuego 1, en el teléfono). Descubres por qué la gente usa dinero: cambiar, medir y guardar.
2. Faro te da **el control de una imprenta** de billetes (minijuego 2). En la placita hay pocos pollos y los vecinos pujan: imprimes, los fajos crecen y la cuerda del precio sube; llegan menos pollos y el precio salta más; imprimes para ti y compras primero, mientras Mayra se queda sin nada. Respuesta a la pregunta: **decide, sobre todo, quien decide cuántos pesos hay**, y tú no.
3. Faro te pregunta si existiría un dinero que nadie puede imprimir a su antojo. Aparece por primera vez la palabra **Bitcoin**, explicada en pocas frases y sin promesas.
4. **Primeros sats:** instalas **Naranjita** desde Apklisto (búscala tú, mira quién la publica), copias tu dirección, la compruebas, se la pasas a Faro y recibes **21 000 sats**. Son del Simulador y no tienen valor real, pero **eso no lo dice ningún personaje** (decidido el 8 de diciembre de 2026, por inmersión): lo dicen **Naranjita › Ajustes › Acerca de** y el manual. La semilla se crea en el teléfono al instalar Naranjita, pero en este capítulo no se muestra ni se nombra.

**Duración:** unos 15–16 minutos (revisada el 9 de diciembre de 2026, con el trueque en el teléfono; ver §4). **La duración es solo una referencia** (decidido por la persona el 9 de diciembre de 2026, para todos los capítulos): no hay máximo y no se recorta nada por tiempo.

**El mes depende del Prólogo.** El capítulo pasa al día siguiente de seguir la luz, en el mismo mes: **marzo**, **junio** o **septiembre de 2026**, con su precio del dólar y lo que alcanza a comprar tu dinero (sección 8). El indicador "Tu dinero" sigue.

**Regla de ritmo:** la misma del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro. La única espera de interfaz nueva es la animación breve de "Pendiente → Confirmado" en Naranjita, y también avanza con un toque (sección 7.4).

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *explicar para qué sirve el dinero y qué es la inflación, y recibir tus primeros sats.*

Al terminar el capítulo, el jugador:

1. **Explica con su propio ejemplo por qué el trueque funciona mal:** la otra persona tiene que querer justo lo que tú tienes (doble coincidencia) y no todo se puede partir (divisibilidad). *Se comprueba:* termina el trueque y acierta la pregunta de Faro (P1, sección 9).
2. **Nombra las tres funciones del dinero:** cambiar (medio de cambio), medir lo que valen las cosas (unidad de cuenta) y guardar valor para después (reserva de valor). *Se comprueba:* elige la función que falla en sus pesos (P2).
3. **Explica qué es la inflación:** si hay más dinero para las mismas cosas (o para menos), los precios suben y cada peso compra menos. *Se comprueba:* predice en la subasta qué pasa con el precio y responde P3.
4. **Dice quién decide cuántos pesos hay y quién gana cuando se imprimen:** quien controla la imprenta, que además compra primero, al precio viejo. *Se comprueba:* completa la fase 2 de la imprenta, donde lo ve pasar, y lo oye resumido por Faro en E4. No se pregunta aparte: es lo que se ve, no una respuesta medida.
5. **Describe Bitcoin en una frase:** dinero digital que nadie puede imprimir a su antojo; su precio en dólares sube y baja, a veces mucho. *Se comprueba:* elige la descripción correcta (P4).
6. **Instala una wallet sin quedarse con una copia y recibe sats:** la busca en Apklisto, comprueba el desarrollador, desinstala la copia si cayó en ella, copia su dirección y la comparte. *Se comprueba:* completa el flujo de la sección 7 (instala la buena, copia, pega y envía la dirección). Si instaló la copia se registra (`copia`), pero no se puntúa.
7. **Sabe qué es un sat** (la cienmillonésima parte de un bitcoin). *Se comprueba:* P5. **Que los sats del juego no tienen valor real** no es un objetivo del diálogo: lo garantizan **Naranjita › Ajustes › Acerca de** (texto del motor) y el manual. Ni Faro ni la historia nombran el Simulador ni la práctica (decidido el 8 de diciembre de 2026).

**Fuera del alcance:** cómo funciona Bitcoin por dentro (cadena de bloques, minería, nodos, 21 millones), que es el capítulo 2; claves, semilla y 12 palabras, que son el capítulo 3 (**en este capítulo no se nombran**); enviar sats; Lightning; precios de bitcoin en dólares. El juego **no da ningún precio de bitcoin** ni dice que vaya a subir.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 1 |
|---|---|
| `player` | Respuestas elegidas en los chats y pensamientos (`thought: true`). Nunca se dibuja. |
| `guide` | **Faro**, en Susurro, todo el capítulo. **No hay guía local.** El Prólogo cierra con *"Mañana seguimos."* (decidido el 8 de diciembre de 2026), así que no hay promesa pendiente. |
| `system` | Narración de viñetas y avisos. Con `from`, los vecinos: **Yunior**, **Mercy**, **Mayra**, **Rolando** (nuevo, vecino de la cuadra). |

Dentro de los minijuegos, los vecinos hablan con textos del bloque del minijuego (sección 13), no como `speaker`. En el trueque, esos textos son mensajes de sus chats privados.

**La seña de cada vecino** (decidido el 9 de diciembre de 2026): a los vecinos no se les ve la cara; se les reconoce por un objeto propio y un detalle en la mano o la manga. En los chats, su avatar es esa seña dibujada como icono plano gris sobre fondo apagado (`phone.contacts`, esquema §2.1.1); en las entregas del trueque, sus manos llevan el detalle. Yoandri, que solo hace ruido en el grupo, lleva el avatar genérico.

| Vecino | Seña (objeto, avatar) | Mano / manga |
|---|---|---|
| Yunior | gorra de visera doblada | reloj de pulsera barato |
| Mayra | libreta con elástico | pulsera de cuentas |
| Rolando | taza de peltre desconchada | manga de camisa de cuadros remangada |
| Mercy | jaba de malla | uñas pintadas de un color apagado |

**Voz de Faro:** la del Prólogo. Frases cortas, humor seco, más preguntas que respuestas, nunca habla de sí con género. En este capítulo explica más que en el Prólogo, pero siempre en mensajes de una idea. Su lección sigue siendo *"No me creas, compruébalo."*

### Apps

| App | Estado al empezar | Qué hace en el capítulo |
|---|---|---|
| TeVeoTodus | Instalada | Yunior ofrece el pollo a cambio de algo. **El trueque** se juega aquí: *Compra y venta del barrio* (publicaciones con foto) y los privados de cada vecino (sección 5). |
| Susurro | Instalada, con Faro | El hilo del capítulo. En E6 el jugador **pega** ahí su dirección. |
| TuZona | Instalada | No hace falta abrirla. Si se abre, el mismo saldo (7074 CUP). |
| Apklisto | Instalada | Ofrece **Naranjita** y una copia, **Naranjita Max** (sección 7.2). |
| Ajustes | Instalada | Sin cambios en este capítulo. |
| **Naranjita** | **Se instala en E6** | Wallet propia del juego. Versión 1.0: solo **recibir** (sección 7). |

El teléfono llega como lo dejó el Prólogo: mismas apps, mismos contactos, mismos mensajes (sección 13, punto 1).

**Chats de ambiente** (TeVeoTodus, `phone.chats`): los del Prólogo, sin cambios. La primera publicación del trueque, la de Mercy (*"Cambio jabón por lámpara recargable."*, con foto), llega como banner en E1: así se ve que el trueque no es cosa del pasado, en el barrio se hace hoy.

## 4. Flujo completo

```
E1 La mañana siguiente (IMG-001) → Susurro: Faro retoma la pregunta → TeVeoTodus: Yunior ("¿qué me das a cambio?")
E2 La cuadra (IMG-002) → el trueque en TeVeoTodus: grupo + privados + entregas (minijuego 1, IMG-007) → el pollo en la cazuela (IMG-003)
E3 Para qué sirve el dinero (Susurro + viñeta IMG-004, del trueque al billete) → P1, P2
E4 La imprenta (portada 00-prologue/IMG-010 → minijuego 2, "la raya del precio", IMG-010 del capítulo) → Faro responde: ¿quién decide? (indicador) → P3
E5 Bitcoin (Susurro) → P4
E6 Naranjita: instalar (Apklisto, con la copia) → Recibir → pegar y comprobar la dirección en Susurro → 21 000 sats → P5
E7 Cierre: Faro, "Fin del capítulo 1", portada del capítulo 2 (IMG-005)
```

Duración orientativa (revisada el 9 de diciembre de 2026, con el trueque en el teléfono): E1 1:30 · E2 4:00 · E3 1:45 · E4 3:15 · E5 1:15 · E6 3:30 · E7 0:30. Total ≈ 15:45 (15–16 minutos); con la trampa de Mercy, unos 17. Ya se quitaron las frases repetidas (*"Y si encima llega menos comida, el precio salta más."* en la respuesta de E4 y *"Cada semana, cada uno trae lo mismo."* en la subasta).

No hay derrota ni bucle en este capítulo. Los minijuegos no se pierden: se repiten por dentro si hace falta (secciones 5 y 6).

### 4.1 E1 — La mañana siguiente

**Qué ve:** viñeta IMG-001: el mismo cuarto del Prólogo, ahora con luz de día; el ventilador gira y el móvil carga sobre la mesita. Texto: *"La corriente volvió de madrugada."* · *"El ventilador gira. El teléfono cargó un poco."*

**App en pantalla:** pantalla de bloqueo (7:30, 64 %) → **Susurro** → pantalla de inicio → **TeVeoTodus**.

**Indicador:** `hud: salary` desde la pantalla de bloqueo, con el momento del mes en que se siguió la luz (sección 8). Se ve en E1, en la respuesta de Faro de E4 y en E7; **no** en los minijuegos (tienen sus propios precios) ni en Naranjita.

1. Banner de Susurro (`await: notification`). Faro: *"Buenos días, {nombre}."*
2. Solo en junio o septiembre (`salto >= 1`): Faro: *"Tardaste en venir. No pasa nada: viniste."*; en septiembre, además: *"Seis meses. Tu dinero lo cuenta mejor que yo."* (sección 8).
3. Faro: *"Te dejé una pregunta: ¿quién decide cuánto vale tu dinero?"* (sin "ayer": en junio y septiembre la pregunta es de marzo) · *"Hoy la respondemos. Pero primero, otra."* · *"¿Para qué sirve el dinero?"* · **Decisión** (no cambia la historia): *"Para comprar cosas."* / *"Para ahorrar."* / *"No sé. Para que se derrita."* → Faro: *"Puede ser. Vamos a verlo sin dinero."*
4. Banner de TeVeoTodus, chat de **Yunior** (`from: Yunior`, `await: notification`): *"¿Al final qué con el pollo?"* · *"Efectivo no tienes y TuZona no sirve. ¿Qué me das a cambio?"* · *"Si tienes café, te lo cambio ahora mismo."*
5. El jugador (`from: Yunior`): *"Café no tengo. Déjame ver qué consigo."*
6. Pensamiento (nube): *"Lo que tengo es la lámpara recargable."* · *"Total, la corriente ya volvió. Por ahora."*
7. Objetivo: **Consigue el pollo de Yunior sin pesos**. Banner de *Compra y venta del barrio*, de Mercy, con la foto de un jabón (sin `await`, se puede ignorar): *"Cambio jabón por lámpara recargable."* Es la primera publicación del trueque, y la trampa (sección 5.2).

| Pista (E1) | Texto |
|---|---|
| Banner de Faro (`l1`) | *"Toca el aviso de arriba para leer el mensaje."* |
| Banner de Yunior | *"Toca el aviso de arriba para leer el mensaje."* |

### 4.2 E2 — El trueque

Viñeta IMG-002 (la cuadra con los vecinos en sus portales): *"En la cuadra, todo el mundo tiene algo que cambiar."* Después, el trueque en TeVeoTodus (8:15, 68 %), entero en la sección 5: llegan al grupo las publicaciones de Rolando, Yoandri y Mayra, el pensamiento *"Yunior quiere café. Y yo tengo una lámpara."* y el jugador juega por los privados hasta tener el pollo.

**Al terminar:** Yunior, en su privado: *"Trato hecho. Está fresquito. Te espero en el portal."* y la entrega. Viñeta IMG-003 (12:30, el pollo en la cazuela): *"Hay corriente. A cocinar antes de que se vaya."* · pensamiento: *"Tres cambios para un pollo. Y me sobraron unos huevos."* · *"A la una, se va la corriente."* (Desde aquí la batería baja; en la mañana, con corriente, subió.) Objetivo: **Averigua quién manda en tu dinero**.

### 4.3 E3 — Para qué sirve el dinero

**App en pantalla:** Susurro (1:10, 81 %). Faro, en mensajes de una idea:

1. **Faro no sabe nada del pollo** (cambio del 8 de diciembre de 2026): es el jugador quien se lo cuenta. Faro: *"¿Ya almorzaste?"* · jugador: *"Conseguí un pollo. Me hicieron falta tres cambios."* · Faro: *"¿Tres cambios? ¿Qué tenías tú?"* · jugador: *"Una lámpara. La cambié por huevos, los huevos por café y el café por el pollo de Yunior."* · *"La lámpara no se podía partir. Los huevos, sí."* (así Faro puede nombrar después los huevos, el café y la lámpara, y en E5 recordar que la lámpara no se podía partir) → **P1** (sección 9).
2. **Medio de cambio:** *"Con dinero habría sido un cambio. Le das algo que todo el mundo acepta y ya."*
3. **Unidad de cuenta:** *"Otra pregunta: ¿cuánto vale el pollo?"* · *"¿En huevos? ¿En café? ¿En lámparas?"* · *"Sin dinero, cada cosa tiene veinte precios. Con dinero, uno."*
4. **Reserva de valor:** *"¿Te sobró algo de los cambios?"* · jugador: *"Unos huevos."* · Faro: *"Con estos apagones, las neveras casi no enfrían. ¿Cuánto te duran?"* · *"El dinero también sirve para eso: guardar lo que vale tu trabajo para usarlo después."*
5. Viñeta IMG-004 (del trueque al billete; `system`): *"Por eso se usaron cosas que todo el mundo aceptaba."* · *"Conchas. Sal. Metales. Después, monedas de oro y plata."* · *"El oro duró mucho: escaso, no se pudre y se puede partir."* · *"Luego llegó el papel. Al principio se podía cambiar por oro."* · *"Después, ya no. Desde entonces, basta con imprimir."*
6. Faro: *"Cambiar, medir, guardar. Eso hace el dinero."* · *"Ahora mira el tuyo."* → **P2** (sección 9).

> **Exactitud (REVISAR en el manual):** el juego **no** dice que el dinero "naciera del trueque" ni que la humanidad empezara por ahí: es una idea discutida por los historiadores. Dice que cambiar cosas por cosas funciona mal en cuanto hay muchas personas y muchas cosas, y que por eso se usaron bienes que todos aceptaban. Las conchas, la sal y los metales sí se usaron como dinero. "Al principio se podía cambiar por oro" es una simplificación: muchos billetes fueron convertibles en oro o plata hasta el siglo XX; el manual lo cuenta con fechas.

### 4.4 E4 — La imprenta

1. Viñeta **00-prologue/IMG-010** (la imprenta de la portada, reutilizada; sección 13, punto 2), con texto de `system`: *"La imprenta no para."* Después, Faro en Susurro: *"¿Quieres saber quién decide? Siéntate a la imprenta."* (texto neutro).
2. **Minijuego 2: la imprenta y la subasta** (sección 6).
3. **La respuesta.** Susurro (1:40, 78 %), con el indicador de vuelta. Faro:
   - *"Ahí tienes la respuesta."* · *"¿Quién decide cuánto vale tu dinero? Sobre todo, quien decide cuántos pesos hay."*
   - *"Y no eres tú. Ni te preguntan."*
   - *"Los pesos los emite el banco central de tu país."* (decidido: sin nombre propio en el juego; el manual concreta que en Cuba es el Banco Central de Cuba)
   - *"Y hoy casi ni hace falta papel: el dinero nuevo son números en cuentas. Como tu saldo en TuZona."*
   - *"Cuando se imprimen pesos y en la placita no hay más comida, pasa lo que acabas de ver."*
   - Según el mes (sección 8): marzo: *"Mira la tasa: 1 USD = 515 CUP. Apúntalo."*; junio: *"Tú ya lo viste: de marzo a junio, el dólar pasó de unos 515 a unos 590."*; septiembre: *"Tú ya lo viste: de marzo a septiembre, el dólar pasó de unos 515 a unos 730."*
   - *"Nadie te quitó pesos. Se llevaron lo que valían."*
   - **P3** (sección 9).
   - Palabra nueva: *"Eso tiene nombre: inflación. Los precios suben porque cada peso vale menos."*

> **Exactitud (REVISAR en el manual):** la inflación del peso cubano tiene más de una causa (déficit cubierto emitiendo dinero, caída de la producción, dolarización). El juego no dice que la imprenta sea la única: dice que imprimir más pesos para las mismas cosas sube los precios, que es cierto. El manual da la explicación larga con fuentes.

### 4.5 E5 — Bitcoin

**App en pantalla:** Susurro. Es el momento en que la palabra aparece por primera vez en todo el juego. Va en un mensaje solo, con un `glitch` naranja justo antes (el fallo se abre un poco más).

1. Faro: *"Ahora piensa al revés."* · *"¿Y si existiera un dinero que nadie puede imprimir a su antojo?"*
2. **Decisión:** *"Eso no existe."* / *"¿Cuál?"* → Faro: *"Existe desde 2009."* · (glitch) · *"Se llama Bitcoin."*
3. Faro, una idea por mensaje:
   - *"Es dinero digital. No lo emite ningún banco ni ningún gobierno."*
   - *"Sus reglas dicen cuántos habrá, y nadie puede cambiarlas por su cuenta."*
   - *"Se envía de persona a persona, por internet, sin pedirle permiso a nadie."*
   - *"Cómo lo consigue es largo. Mañana lo ves."* (gancho del capítulo 2)
4. **Sin promesas** (obligatorio, no se puede saltar): *"Una cosa más."* · *"Su precio en dólares sube y baja. A veces mucho."* · *"No es para hacerse rico rápido. Desconfía de quien te lo venda así."* · *"Lo que no puede pasar es que alguien imprima más para pagar sus cuentas."*
5. **Divisibilidad** (enlaza con el trueque): *"¿Te acuerdas de la lámpara, que no se podía partir?"* · *"Un bitcoin se parte en 100 millones de pedacitos. Cada uno se llama sat."*
6. **P4** (sección 9). Después: *"No me creas, compruébalo."* · *"En vez de contártelo, pruébalo."* · *"Hace falta una wallet: la app con la que recibes y envías bitcoin."* (la palabra se define aquí, antes de pedir que la instale)

**Convención de escritura:** *Bitcoin* con mayúscula para el sistema y la red; *bitcoin* con minúscula para la moneda ("un bitcoin", "100 millones de sats hacen un bitcoin"). Propuesta para el glosario (sección 13, nota final).

### 4.6 E6 — Naranjita y los primeros sats

Entero en la sección 7. Resumen: instalar desde Apklisto (sin caer en la copia) → abrir → Recibir → Copiar → volver a Susurro → Pegar, comprobar el principio y el final, Enviar → Faro envía 21 000 sats → Pendiente → Confirmado → ver el saldo → **P5**.

### 4.7 E7 — Cierre

Susurro (6:10, 62 %), con el indicador. Faro:

- *"Tus pesos siguen en TuZona. Derritiéndose."*
- *"Tus sats, en Naranjita. Esos nadie los puede imprimir a su antojo."*
- *"Todavía no sabes por qué nadie puede imprimir más. Ni quién lleva la cuenta."*
- *"Mañana lo vemos."* · *"Trae tus preguntas. Yo traigo las mías."*

Pensamiento: *"La corriente sigue sin volver. Por lo menos, el teléfono aguanta."* Se oculta el objetivo (`objective: null`).

- **"Fin del capítulo 1"** (`title_card`).
- **Portada del capítulo 2**: IMG-005 con el texto *"Capítulo 2: El libro de todos"* sobre la banda oscura del motor. `next: end`.

### 4.8 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, tras el pensamiento de la lámpara | Consigue el pollo de Yunior sin pesos |
| E2, tras la viñeta de la cazuela | Averigua quién manda en tu dinero |
| E5, tras la definición de wallet | Instala Naranjita desde Apklisto |
| E6, si instaló Naranjita Max (§7.2) | Desinstala Naranjita Max → Instala Naranjita desde Apklisto (si aún no la tiene) |
| E6, tras instalar la buena (todos los caminos) | Abre Naranjita |
| E6, al abrir Naranjita por primera vez | Recibe tus primeros sats |
| E7, tras el último pensamiento | (se oculta) |

### 4.9 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1 | Tocar el banner de Faro / de Yunior | *"Toca el aviso de arriba para leer el mensaje."* |
| E6 | Abrir Apklisto | *"Vuelve al inicio con Atrás y abre Apklisto."* |
| E6 | Instalar Naranjita | *"Abre Apklisto, busca Naranjita, mira quién la publica y toca Instalar."* |
| E6 | Volver a Susurro para contarle lo de Naranjita Max | *"Vuelve al inicio con Atrás y abre Susurro."* |
| E6 | Desinstalar Naranjita Max | *"Vuelve al inicio, mantén pulsado el icono de Naranjita Max y toca Desinstalar."* |
| E6 | Abrir Naranjita | *"Toca Abrir, o el icono naranja de Naranjita en el inicio."* |
| E6 | Copiar la dirección | *"Toca Recibir y después Copiar."* |
| E6 | Volver a Susurro | *"Vuelve al inicio con Atrás y abre Susurro."* |
| E6 | Pegar | *"Abre el chat de Faro y toca Pegar."* |
| E6 | Comprobar y enviar | *"Mira el principio y el final, y toca Enviar."* |
| E6 | Ver el movimiento pendiente | *"Toca el aviso de Naranjita, arriba."* |
| E6 | Leer la pregunta P5 (llega como aviso) | *"Toca el aviso de arriba para leer el mensaje."* |

Las pistas de los minijuegos están en sus secciones.

## 5. Minijuego 1: el trueque (en el teléfono)

> Rehecho el 9 de diciembre de 2026. Antes era una cuadrícula de tarjetas sobre la viñeta IMG-002. Ahora el trueque **vive en el teléfono**, como se hace hoy en Cuba: el grupo de compraventa del barrio y los chats privados. Las reglas, la cadena y la lección no cambian. Formato: `barter` con `view: chat` y `await: {barter: …}` (esquema §12.3.1, **pendiente en lint-content**).

**Qué enseña:** doble coincidencia de necesidades (Yunior no quiere lo que tienes, y nadie publica lo que necesitas tú), divisibilidad (la lámpara no se parte; los huevos sí) y, en el resumen de E3, que guardar valor en cosas que se echan a perder no funciona.

**Premisa:** no hay pesos que sirvan. Tienes una lámpara recargable y quieres el pollo de Yunior. En *Compra y venta del barrio* (TeVeoTodus) los vecinos publican lo que tienen, cada uno con **una foto del objeto** y una línea con su voz. La cadena la monta el jugador saltando de chat en chat.

### 5.1 Pantalla

- **El grupo** *Compra y venta del barrio*: mensajes de los vecinos con su **avatar-seña** (sección 3) y, en las publicaciones, una **foto del objeto** (objeto del kit sobre una superficie de su casa: hule, mesa o losa; la compone el motor). Tocar el nombre o la foto de una publicación abre el **privado** con ese vecino. Mientras no se ha abierto ningún privado, las publicaciones tocables laten (el aro de las guías).
- **El privado** de cada vecino: el chat de siempre. Encima del campo de escribir, una tira fija **Tu jaba** (iconos con cantidad) y **Cambios: N**. Dos botones: **Preguntar** (envía *"¿Qué buscas a cambio?"*) y **Ofrecer…** (adjuntar: abre "¿Qué le ofreces?" con los objetos de la jaba, como elegir una foto de la galería; con los huevos, el selector −/+ *"¿Cuántos?"*; **Enviar** manda la foto del objeto con su cantidad).
- **La entrega:** cuando un vecino acepta, escribe que bajes al portal y sale una **mini viñeta de 1–2 segundos**: el umbral del portal visto desde arriba (IMG-007), **tus manos grises** entregan tu objeto y **las manos del vecino, con su seña**, te dan el suyo. Un toque y vuelves al chat. Sin texto.
- Antes del trueque, una viñeta corta de entrada: IMG-002 (la cuadra), *"En la cuadra, todo el mundo tiene algo que cambiar."*

### 5.2 Vecinos, publicaciones y objetos

| Vecino | Publica en el grupo | Tiene | Quiere (al preguntarle) | Si le ofreces otra cosa |
|---|---|---|---|---|
| **Mercy** | (E1, la primera) foto de jabón: *"Cambio jabón por lámpara recargable."* | Jabón de baño (en barra) | Una lámpara recargable | *"Eso no me sirve."* |
| **Rolando** | foto de huevos: *"Diez huevos. Los cambio por algo pa' los apagones."* | Diez huevos | Una lámpara: *"Con estos apagones, lo que quiero es una lámpara."* | *"Eso no. ¿No tendrás una lámpara? Con estos apagones…"* |
| **Mayra** | foto de café: *"Tengo café."* (solo eso: que busca huevos sale al preguntarle) | Un paquete de café | 6 huevos: *"Huevos. Con seis me arreglo."* | *"Eso no me hace falta. Huevos sí."* |
| **Yunior** | (no publica: ya habló por privado en E1) | Pollo (1 paquete) | Café: *"Lo que me hace falta es café."* | *"Eso no. Lo que me falta es café."* |

- **Si le ofreces otra cosa**, cada vecino contesta con un texto que vale para cualquier objeto que no sea el suyo.
- **Si vuelves al privado de un vecino que ya cambió**, sus botones se apagan y contesta una vez: Rolando, *"Ya te di los huevos. La lámpara está alumbrando."* · Mayra, *"Ya tienes tu café. Suerte con el pollo."* · Mercy, *"Ya cambiamos. Lo hecho, hecho está."*
- **Ruido** en el grupo, que no estorba: Yoandri, *"¿Alguien tiene una junta de olla de presión?"*.
- Al entrar en el grupo, pensamiento: *"Yunior quiere café. Y yo tengo una lámpara."* (el problema de la doble coincidencia, dicho sin nombrarlo).
- **Al aceptar**, cada uno a su manera: Rolando, *"¡Una lámpara! Baja, que te doy los diez huevos."* · Mayra, *"Seis huevos. Baja, que te doy el café."* · Yunior, *"Trato hecho. Está fresquito. Te espero en el portal."* Después, la entrega.
- **Tu jaba al empezar:** 1 lámpara recargable. **No se puede partir.** Los huevos sí: con menos de 6, Mayra, *"Por menos de seis, no."*; con más de 6, *"Con seis me basta."* y sigue su `accept`: toma 6 y el resto se queda en la jaba. Lo que no se parte se ofrece sin cantidad ("paquete de café").
- **Camino bueno (3 cambios):** lámpara → Rolando (10 huevos) · 6 huevos → Mayra (café) · café → Yunior (pollo). Sobran 4 huevos, los que se ven en IMG-003.
- **La trampa de Mercy** (lección de divisibilidad): su publicación llega la primera, en E1, y pide **justo lo que tienes**. Al ofrecerle la lámpara: *"Por la lámpara te doy un jabón. Más no tengo."*, pensamiento *"¿Una lámpara entera por un jabón? Salgo perdiendo. Y no la puedo partir."* y dos respuestas rápidas: **Aceptar el trato** / **Mejor no** (*"Tú verás."*). Si acepta: *"Trato hecho. Baja, que estoy en el portal."*, la entrega, y como nadie quiere el jabón y la lámpara ya no está, el aviso del sistema *"Diste la lámpara entera por un jabón: no se podía partir. Y el jabón no lo quiere nadie."* con el botón **Empezar el trueque otra vez** (devuelve jaba, vecinos y contador; los mensajes se quedan).
- Los mensajes de chat van **sin raya de diálogo**.

### 5.3 Controles

Todo con toques; nada de arrastrar. Tocar una publicación (o el chat en la lista) → privado → **Preguntar** u **Ofrecer…** → elegir objeto (y cantidad) → **Enviar**. **Atrás** como siempre: privado → lista de chats → inicio. La historia no sigue hasta tener el pollo (`await: {barter: barter}`); se puede cerrar la app y **se retoma donde estaba**: el motor guarda el estado del trueque (jaba, vecinos que ya cambiaron, contador, pistas y mensajes).

### 5.4 Cómo se gana

Tener el pollo en la jaba, después de la entrega de Yunior. No se pierde nunca: la trampa de Mercy solo obliga a empezar otra vez. El número de cambios no se puntúa.

**Pistas según lo que hay en la jaba** (decidido el 9 de diciembre de 2026; globo tras **25–30 s sin tocar nada** o con "?"; dentro de cada caso, cada vez la siguiente; al cambiar la jaba, se vuelve a la primera del caso nuevo):

| En la jaba | Pistas |
|---|---|
| Café | *"Ya tienes café. Abre el chat de Yunior."* |
| Huevos (sin café) | *"Mayra tiene café. Pregúntale qué busca."* · *"Mayra quiere seis huevos. Ofréceselos."* |
| La lámpara | *"Toca el nombre de un vecino en el grupo y pregúntale qué busca."* · *"Yunior quiere café. ¿Quién tiene café?"* · *"A lo mejor necesitas otra cosa antes de llegar al café."* · *"Rolando quiere tu lámpara."* |
| El jabón | (sin pista: sale el callejón sin salida) |

### 5.5 Duración y versión mínima

- **Duración:** 3:00–4:00 con el camino bueno (hay que leer el grupo y saltar de chat); 4:00–5:00 con la trampa.
- **Versión mínima viable:** sin Mercy (su publicación de E1 se queda como ruido); fotos como el icono del objeto sobre un fondo liso; entrega sin animación (los dos objetos ya cambiados de mano sobre el fondo); pistas de la lámpara 1, 2 y 4, y la del café.

## 6. Minijuego 2: la imprenta y la subasta ("la raya del precio")

> Rediseñado el 8 de diciembre de 2026, tras jugar el capítulo: los vecinos **pujan** por pocos pollos y el precio sale de sus pujas. **Rehecho a la vista el 9 de diciembre de 2026:** mismas cifras, misma regla, mismos pasos y misma lección, pero el precio ya no se lee en una tarjeta: **se ve**. Cada fajo es una columna y el precio es una cuerda.

**Qué enseña:** (fase 1) si hay más dinero para las mismas cosas, las pujas suben y el precio también, y nadie come más pollo: eso es la inflación; si además llegan **menos** cosas, el precio salta más; (fase 2) quien controla la imprenta compra primero, al precio viejo, y quien recibe los pesos nuevos tarde o nunca se queda sin nada. Responde a la pregunta del Prólogo.

**Modelo, simplificación consciente:** una subasta en la placita. Hay **pocos pollos** y **más vecinos que pollos**. Cada vecino puja **todo lo que tiene para el pollo**; se llevan un pollo las pujas más altas y **todos pagan lo mismo: la más baja de las que se llevan pollo**. Esa cifra es el precio. **En pantalla no se explica así:** la cuerda baja hasta que la tocan tantos fajos como pollos hay, y ahí se queda. En la vida real los precios no se forman en una subasta tan limpia ni tan rápido; el manual lo dice. Las cifras son del juego y **no** son pesos de verdad del indicador: el minijuego usa **"pesos del barrio"** y no muestra "CUP". Formato: `type: auction` con `view: rope` (esquema §12.4 y §12.4.1, **pendiente en lint-content**).

### 6.1 Pantalla (vertical, vista desde arriba)

- **Arriba, la tarima** de la placita, de día (IMG-010): las manos del vendedor con su **pizarrita** (el motor escribe *"Precio del pollo: 100 pesos"* y tacha el precio viejo cuando cambia, como las tarjetas de la placita del Prólogo) y **los pollos en fila** (el pollo envuelto del kit).
- **Abajo, los fajos:** delante de **{nombre}**, **Rolando**, **Mayra** y **Mercy**, su fajo de billetes como **una columna** que crece hacia arriba, con su nombre y *"Para el pollo: N pesos"* escritos por el motor. Tu columna, con **Tu jaba** si tienes pollos. Tu nombre va en una sola línea: si no cabe en el ancho de la columna, el motor lo corta con "…".
- **La cuerda:** tensada en horizontal, cruza las cuatro columnas a la altura del **precio**. Los fajos que llegan a la cuerda se llevan pollo (*"Se lleva uno"*); los de debajo, no (*"Sin pollo"*).
- **La imprenta**, al lado, con su palanca (botón **Imprimir**): cada toque escupe billetes que **vuelan a las columnas** y las hacen crecer.
- Globo de Faro con los textos del minijuego. Botones grandes según el paso: **Imprimir**, **Pujar**, **Mirar la subasta**, **Ir a la placita**, **Terminar**.
- **La predicción** se hace tocando una de **tres cuerdas fantasma** (más abajo, igual, más arriba) o su botón.
- **"Con 120 ya no llegas."** En la primera subasta tras imprimir, **cuando la cuerda ya está en 200**, junto a tu columna aparece tu cifra de antes, **120, tachada**, a su altura (por debajo de la cuerda), con ese texto: tus pesos de antes ya no llegan al precio nuevo, aunque ahora tengas más.

### 6.2 Fase 1 — Pesos para todos

Al empezar: 3 pollos; pollo a 100. Para el pollo: **{nombre} 120 · Rolando 150 · Mayra 100 · Mercy 80**.

| # | Paso | Qué pasa | Cifras |
|---|---|---|---|
| 1 | Faro | *"Pesos del barrio: aquí el pollo vale 100."* (la única vez que se dice) · *"Tres pollos. Cuatro vecinos que los quieren."* · *"Cada fajo es lo que trae cada uno. La cuerda es el precio."* | |
| 2 | **Pujar** (lenta, la primera vez) | *"Tres pollos: la cuerda baja hasta que la tocan tres fajos. Esos se llevan pollo."* | Fajos 150 · 120 · 100 · 80 → **cuerda en 100**. Se llevan uno Rolando, tú y Mayra; Mercy, sin pollo. |
| 3 | Faro | *"Los vecinos quieren comer más pollo. Con la imprenta, fácil: imprime pesos y repártelos."* | |
| 4 | **Predicción** (la única) | *"Todos van a tener el doble de pesos. Los pollos siguen siendo tres. ¿Dónde quedará la cuerda?"* · Más abajo. / Igual. / Más arriba. ✔ (tres cuerdas fantasma) | |
| 5 | **Imprimir** | Los billetes vuelan a las cuatro columnas, a la vez; todas doblan su altura. | {nombre} 240 · Rolando 300 · Mayra 200 · Mercy 160 |
| 6 | **Pujar** | *"Al día siguiente, en la placita…"* La cuerda sube hasta 200; entonces, junto a tu fajo, **120 tachado: "Con 120 ya no llegas."** | Fajos 300 · 240 · 200 · 160 → **cuerda en 200**. Los mismos tres se llevan uno. |
| 7 | Respuesta | Acierta: *"Eso. Más pesos por los mismos pollos: la cuerda sube."* · Falla: *"Mira la cuerda. Más pesos por los mismos pollos: sube."* | |
| 8 | Faro | *"Tienes el doble de pesos. Y el mismo pollo."* | |
| 9 | **Escasez** (recuadro) | *"Esta semana llegaron menos pollos a la placita. Quedan dos."* El vendedor retira un pollo. | Pollos: 2 |
| 10 | **Pujar** | *"Los mismos fajos, menos pollos."* La cuerda **salta** hasta tu fajo. | Fajos 300 · 240 · 200 · 160 → **cuerda en 240**. Se llevan uno Rolando y tú; Mayra y Mercy, sin pollo. |
| 11 | Faro | *"Te lo llevas con todo lo que tienes. Mayra y Mercy, sin pollo."* · *"Más pesos para los mismos pollos, o para menos, y la cuerda sube."* | |

### 6.3 Fase 2 — La imprenta tiene dueño

Se reinicia la placita: 3 pollos, pollo a 100; los mismos fajos ({nombre} 120 · Rolando 150 · Mayra 100 · Mercy 80).

| # | Paso | Qué pasa | Cifras |
|---|---|---|---|
| 1 | Faro | *"Volvemos al principio. Tres pollos, el pollo a 100."* · con género: `m`: *"Ahora eres el dueño de la imprenta."* / `f`: *"Ahora eres la dueña de la imprenta."* / `n`: *"Ahora la imprenta es solo tuya."* · *"Imprime para ti. Nadie más se entera todavía."* | |
| 2 | **Imprimir** | Los billetes vuelan solo a tu columna, que se dispara. | {nombre} 420 |
| 3 | **Ir a la placita** | *"Llegas antes que nadie. La cuerda todavía está abajo: pagas el precio de ayer."* Compras un pollo, sin subasta; tu columna baja 100. | {nombre} 320 · Tu jaba: 1 pollo · Quedan 2 pollos |
| 4 | Recuadro | *"Con tus pesos nuevos le pagas un arreglo a Rolando y unos mandados a Mercy. A Mayra no le llega nada."* Tus billetes vuelan a las columnas de Rolando y Mercy. | {nombre} 90 · Rolando 300 · Mercy 160 · Mayra 100 (igual) |
| 5 | **Mirar la subasta** (tú no pujas: ya tienes tu pollo) | *"Al día siguiente, los vecinos pujan con los pesos nuevos."* La cuerda sube y **se queda por encima del fajo de Mayra**. | Fajos 300 · 160 · 100 → **cuerda en 160**. Se llevan uno Rolando y Mercy; **Mayra, sin pollo**. |
| 6 | Faro | *"Quien imprime compra primero, al precio viejo."* · *"Quien cobra después, o nunca, paga el precio nuevo."* · *"A Mayra nadie le quitó un peso. Y se quedó sin pollo."* | |
| 7 | **Terminar** | Vuelve a Susurro (E4, la respuesta). | |

**Por qué estas cifras:** sin la imprenta, esa misma subasta de dos pollos habría sido Rolando 150 y Mayra 100 contra Mercy 80: precio 100, y Mayra se llevaba uno. No la deja sin pollo la escasez, sino que los pesos nuevos les llegaron antes a otros. Mercy, que en la fase 1 siempre se quedaba sin nada, ahora gana porque cobró pesos nuevos.

### 6.4 Controles, duración y cómo se gana

- **Controles:** solo toques en botones grandes (y en las cuerdas fantasma de la predicción). Cada texto avanza con un toque. Sin arrastres ni temporizador. El jugador no elige cuánto pujar: puja lo que tiene, como todos.
- **Duración:** unos 3 minutos (unos 20 toques). Hay menos texto de reglas que antes: la regla se ve en la cuerda.
- **Cómo se gana:** no hay forma de perder. Se completa al terminar las dos fases. La predicción no puntúa: solo cambia la frase de respuesta.
- **Pistas** (una por botón): *"Toca la cuerda donde crees que quedará."* · *"Toca Imprimir."* · *"Toca Pujar."* · *"Toca Mirar la subasta."* · *"Toca Ir a la placita."* · *"Toca Terminar."*
- **Accesibilidad:** con animaciones reducidas, las columnas y la cuerda saltan a su sitio y los billetes no vuelan; el precio de la pizarrita cambia sin goteo y con la flecha.

### 6.5 Versión mínima viable

Todos los pasos de las dos fases (la escasez y "quien imprime compra primero" son la lección). Columnas como rectángulos planos de la altura de su cifra, la cuerda como una línea gruesa, pollos y billetes del kit sin vuelo (o formas planas si aún no llegan), sin fondo de tarima (color liso). La animación fina, después.

### 6.6 Propuesta de mejora tras jugarlo en Linux (10 de diciembre de 2026)

> **Es una propuesta.** Si la persona la aprueba, sustituye a las tablas de 6.2 y 6.3 y se pasa al guion. Las cifras, la regla de la subasta y los pasos de fondo no cambian. La distribución de la pantalla (columnas, cuerda, títulos cortados) se mejora en el motor, aparte.

**Qué falló al jugarlo.**

1. **"Pesos del barrio: aquí el pollo vale 100."** suena a etiqueta técnica. Nadie dice "pesos del barrio", y la frase no explica nada. La separación de los CUP del indicador ya la da que el indicador no se ve durante el minijuego, y el manual dice que las cifras son inventadas.
2. **La regla se cuenta en abstracto.** "Cada fajo es lo que trae cada uno. La cuerda es el precio." y "la cuerda baja hasta que la tocan tres fajos" piden imaginar la subasta antes de verla. Falta la frase de la placita de verdad: el vendedor se lo da a quien más ofrece.
3. **La lección central queda implícita.** "Más pesos no es más pollo" solo se dice una vez ("Tienes el doble de pesos. Y el mismo pollo."). No hay nada en pantalla que cuente los pollos del barrio antes y después de imprimir.
4. **Quién gana y quién pierde en la fase 2 se dice, pero no se ve junto.** Al final hay tres frases seguidas de Faro, y el jugador no tiene un momento para comparar a los cuatro.
5. **El título de la fase 2 se corta** ("La imprenta tiene du…"). Los títulos tienen que caber en una línea de un teléfono pequeño.
6. **Sobran dos puntos** en los textos del minijuego (barrido de estilo del mismo día). Aquí van ya reescritos sin ellos.

**Qué entiende el jugador al terminar** (se mantiene el objetivo 3 y el 4 de la sección 2, dicho más claro):

- Imprimir más pesos no hace más pollos. El barrio come los mismos tres, y el precio sube.
- Si además llegan menos pollos, el precio sube todavía más.
- Quien imprime gana, porque compra primero al precio viejo. Quien cobra tarde, o nunca, pierde, aunque nadie le quite un peso.

#### 6.6.1 Fase 1, "Pesos para todos"

Al empezar, igual que en 6.2. **Nuevo en pantalla:** un contador fijo arriba, junto a los pollos en fila, *"Pollos para el barrio: 3"* (el motor lo escribe; es una etiqueta de interfaz). No cambia con la imprenta y solo baja con la escasez. Es la prueba a la vista de que imprimir no hace pollos.

| # | Paso | Texto propuesto | Cambio |
|---|---|---|---|
| 1 | Faro | *"En esta placita, el pollo cuesta 100 pesos."* · *"Hay tres pollos y cuatro vecinos que los quieren."* · *"Cada columna son los pesos que trae cada uno."* | Sustituye a "Pesos del barrio…", "Tres pollos. Cuatro vecinos…" y "Cada fajo es…". |
| 2 | **Pujar** (lenta) | *"El vendedor se los da a quien más ofrece, y todos pagan lo mismo."* · al pararse la cuerda: *"La cuerda marca el precio. Se para en el tercer fajo."* | La regla, primero con palabras de la placita y después con la cuerda. |
| 3 | Faro | *"Los vecinos quieren más pollo. ¿Y si imprimes pesos y se los repartes?"* | Faro pregunta en vez de ordenar (su voz, game-design). |
| 4 | Predicción | *"Todos van a tener el doble de pesos. Los pollos siguen siendo tres. ¿Dónde quedará la cuerda?"* · Más abajo. / Igual. / Más arriba. ✔ | Igual. |
| 5 | **Imprimir** | (sin texto) | Igual. |
| 6 | **Pujar** | *"Al día siguiente, en la placita…"* · 120 tachado, *"Con 120 ya no llegas."* | Igual. |
| 7 | Respuesta | Acierta, *"Eso. Más pesos por los mismos pollos, y la cuerda sube."* · Falla, *"Mira la cuerda. Más pesos por los mismos pollos, y sube."* | Sin dos puntos. |
| 8 | Faro | *"Antes tenías 120 y el pollo costaba 100. Ahora tienes 240 y cuesta 200."* · *"Tienes el doble de pesos. Y el mismo pollo."* · *"En el barrio se comen tres pollos, igual que ayer. Imprimir no hizo ni uno más."* (el contador parpadea una vez) | **Nuevo:** la comparación con cifras y la frase que cierra la idea central. |
| 9 | Escasez | *"Esta semana llegaron menos pollos a la placita. Quedan dos."* · el contador baja a 2 | Igual, con el contador. |
| 10 | **Pujar** | *"Los mismos fajos, menos pollos."* | Igual. |
| 11 | Faro | *"Te lo llevas con todo lo que tienes. Mayra y Mercy, sin pollo."* · *"Más pesos para los mismos pollos, o para menos, y el precio sube."* | "el precio" en vez de "la cuerda": la frase sale ya del dibujo. |

#### 6.6.2 Fase 2, "Pesos solo para ti"

**Título nuevo:** *"Pesos solo para ti"* (18 caracteres), en paralelo con "Pesos para todos" (16). Regla para los dos: 20 caracteres como mucho. Se reinicia la placita y el contador vuelve a 3.

| # | Paso | Texto propuesto | Cambio |
|---|---|---|---|
| 1 | Faro | *"Volvemos al principio. Tres pollos, a 100."* · `m` *"Ahora eres el dueño de la imprenta."* / `f` *"Ahora eres la dueña de la imprenta."* / `n` *"Ahora la imprenta es solo tuya."* · *"Imprime para ti. Nadie más se entera todavía."* | Igual. |
| 2 | **Imprimir** | (sin texto) | Igual. |
| 3 | **Ir a la placita** | *"Llegas antes que nadie. La cuerda todavía está abajo. Pagas el precio de ayer."* | Sin dos puntos. |
| 4 | Recuadro | *"Con tus pesos nuevos le pagas un arreglo a Rolando y unos mandados a Mercy. A Mayra no le llega nada."* | Igual. |
| 5 | Predicción 2 | *"Mayra tiene sus 100 pesos de siempre. ¿Le alcanzará para un pollo?"* · *"Sí, el pollo estaba a 100."* / *"No."* ✔ (dos cuerdas fantasma, por debajo y por encima del fajo de Mayra) | **Nuevo:** el jugador se juega la lección antes de verla. No puntúa. |
| 6 | **Mirar la subasta** | *"Al día siguiente, los vecinos pujan con los pesos nuevos."* | Igual. |
| 7 | Respuesta y Faro | Acierta, *"Eso. Los pesos nuevos llegaron antes a otros."* · Falla, *"Mira la cuerda. Los pesos nuevos llegaron antes a otros."* · después, *"Quien imprime compra primero, al precio viejo."* · *"Quien cobra después, o nunca, paga el precio nuevo."* · *"A Mayra nadie le quitó un peso. Y se quedó sin pollo."* | La respuesta es nueva; las tres frases, iguales. |
| 8 | **Balance** (recuadro) | Cabecera *"¿Quién ganó con la imprenta?"* y una fila por vecino, con el icono del pollo o del pollo tachado. **{nombre}**, *"Pollo y 90 pesos de sobra."* · **Rolando**, *"Pollo. Cobró pesos nuevos."* · **Mercy**, *"Pollo. Cobró pesos nuevos."* · **Mayra**, *"Sin pollo. Sus 100 ya no llegan."* · Faro, debajo, *"La imprenta no hizo más pollos. Solo decidió quién se los come."* | **Nuevo:** quién gana y quién pierde, juntos y a la vista. La frase de Faro es la que se lleva el jugador. |
| 9 | **Terminar** | Vuelve a Susurro. | Igual. |

**Duración:** unos 5 toques más (la predicción 2, el balance y las frases nuevas). Sigue en unos 3 minutos.

#### 6.6.3 Lo que hace falta si se aprueba

- **Esquema** (§12.4 y §12.4.1, el motor y quien escribe): `labels.fed` para el contador (*"Pollos para el barrio"*); un paso `predict` con `around: <bidder>` (dos cuerdas, por debajo y por encima de una columna) y su `verdict`; un paso `tally` con filas `{ bidder, has_item, text }` y un `say` al pie.
- **Guion:** las dos fases con los textos de arriba. `title` de la fase 2, "Pesos solo para ti".
- **Manual del capítulo 1** ("Lo que el juego simplificó"): quitar "pesos del barrio" y decir que las cifras del minijuego son inventadas, no pesos de verdad.
- **Decisión de la persona:** el botón **Pujar**. En Cuba "pujar" también se usa como "hacer fuerza" (y en sentido escatológico), y puede dar risa. Alternativas, *"Subastar"*, *"A la subasta"* o *"Ver quién se lo lleva"*. Si cambia, también cambian la pista ("Toca Pujar.") y el texto del paso 6 de la fase 2 ("pujan").

## 7. Bitcoin en la mano: Naranjita y los primeros sats

### 7.1 Naranjita 1.0

- **Qué es:** la wallet propia del juego, la que el jugador irá actualizando capítulo a capítulo. **Logo:** una naranja; es el único icono naranja del teléfono. Nombre, logo y diseño son del juego: no copia ninguna wallet real.
- **Wallet** se explica la primera vez al final de E5, antes de pedir que la instale: *"Hace falta una wallet: la app con la que recibes y envías bitcoin."* (El capítulo 3 precisa que lo que guarda son las llaves, no las monedas; aquí no se dice "guardar" para no plantar una idea que luego haya que quitar.)
- **Versión 1.0, solo recibir.** Pantallas (textos del motor, como TuZona):
  1. **Bienvenida** (primera vez): icono, *"Naranjita 1.0"* y botón **Empezar**.
  2. **Inicio:** saldo en sats en grande ("0 sats"), botón **Recibir** y lista de movimientos (vacía al principio). **Sin equivalente en dólares ni en CUP:** los sats del Simulador no tienen precio. No hay botón Enviar; en su lugar, en Ajustes de la app, *"Versión 1.0 · Recibir. Llegarán más funciones con cada versión."*
  3. **Recibir:** un **código QR** de la dirección, la dirección escrita completa debajo, en grupos de 4 caracteres para que se lea en un móvil, y el botón **Copiar** (aviso breve "Copiado").
  - **Acerca de** (decidido el 9 de diciembre de 2026; sustituye a la banda fija "Simulador: estos sats no tienen valor real.", que se quita de todas las pantallas): en Ajustes de la app, **Acerca de**, con un texto corto del motor: *Naranjita es la wallet del juego *Despierta*. Sus sats son del Simulador y no tienen valor real. Sus palabras son solo para el juego. No escribas aquí las palabras de una wallet real.* Ningún personaje lo nombra.
- **La semilla y la dirección** (decidido el 8 de diciembre de 2026): al instalar Naranjita, el motor genera **en el teléfono** una semilla BIP-39 nueva (12 palabras, lista inglesa) y deriva de ella la primera dirección de recibir: BIP84, regtest, ruta `m/84'/1'/0'/0/0`, formato **`bcrt1q…`** (SegWit de pruebas; en la red real empezaría por `bc1`). Se guarda solo en el teléfono, como en una wallet real. **En este capítulo la semilla no se muestra ni se nombra**, y **en el guion no va ninguna dirección**. Por ser `bcrt1`, ninguna wallet real puede enviarle bitcoin de verdad.
- **Solo local en esta versión:** sin red y sin regtest. La app simula el envío de Faro y la confirmación. El Modo Simulador real usará **las mismas direcciones** (misma semilla, misma ruta), conectadas a la regtest del curso.
- **Movimiento recibido:** "Recibido · 21 000 sats", con estado **Pendiente** y después **Confirmado**.

### 7.2 Instalarla sin caer en una copia

Repite los hábitos del Prólogo (§4.1.1 de su spec), ahora con una app de dinero:

1. Faro: *"Instala Naranjita. Búscala tú en Apklisto."* · *"Ya sabes: mira quién la publica."* · *"La publica Equipo Naranjita, y no promete nada."* Objetivo: **Instala Naranjita desde Apklisto**.
2. El jugador vuelve al inicio con Atrás (resaltado por el motor) y abre Apklisto. Busca "Naranjita".
3. **Resultados de la búsqueda** (decidido: la copia entra en este capítulo y **sale arriba, como un anuncio**):
   - **Naranjita** · Desarrollador: *Equipo Naranjita* · *"Wallet de Bitcoin."* · Versión 1.0. (Cambio del 8 de diciembre de 2026: la ficha no habla del Simulador.)
   - **Naranjita Max** (la copia) · Desarrollador: *Super Apps Gratis 2026* · *"¡Duplica tus sats en 24 horas! Bono de bienvenida."* · Icono parecido pero distinto (sección 12).
4. **La copia se puede instalar** (cambio decidido el 8 de diciembre de 2026). Instalar cualquier app muestra "Descargando…", una pausa y "Instalando…", unos 3 s en total. Instalar la copia **no** cumple el objetivo. Variable `copia`: 0 = no instalada, 1 = instalada, 2 = desinstalada, **3 = contada a Faro** (9 de diciembre de 2026: la pone el guion con `set` al terminar el desvío o la conversación, siempre después de desinstalarla). Con ella Faro no supone lo que no le han contado ni repite lo que ya dijo.
   - **Si la instala y la abre:** pantalla chillona con lo que dicen las estafas reales: *"Envía tus sats a esta dirección y te los duplicamos."*, una **dirección del estafador a la vista** (la genera el motor: `bcrt1q…`, distinta de la del jugador, sin botón Copiar; esquema §2.1, `screen.address`) y un botón grande *"¡Duplica tus sats!"* que no hace nada. Empieza un desvío (escena `s6-copia`): pensamiento *"¿Envío mis sats y me devuelven el doble? Esto se lo cuento a Faro."*; el jugador vuelve a Susurro y **se lo cuenta él, con entusiasmo**: *"¡Genial esa app que me mandaste, Naranjita Max! Le envío mis sats y me devuelve el doble."* Faro le llama la atención: *"Yo no te mandé ninguna app."* · *"Te dije: búscala tú y mira quién la publica. ¿Quién publica esa?"* · jugador: *"Super Apps Gratis 2026."* · Faro: *"No es Equipo Naranjita. Es una app falsa."* · *"Y nadie duplica nada. Lo que les envías no vuelve."* · *"Hoy no perdiste nada, porque aún no tienes sats."* · *"Desinstálala."* Objetivo: **Desinstala Naranjita Max**. La historia no sigue hasta desinstalarla: mantener pulsado el icono en el inicio → Desinstalar → confirmar, o Desinstalar en su ficha de Apklisto. Solo esa app se puede desinstalar. Faro: *"Bien. Ahora, la buena: la publica Equipo Naranjita."* Objetivo: **Instala Naranjita desde Apklisto**. Al terminar el desvío, se vuelve a esperar la instalación de la buena. (Faro no sabe quién publica la copia hasta que el jugador se lo dice.)
   - **Si la instala pero no la abre** e instala la buena, o la instala y la desinstala por su cuenta sin decir nada (`copia` 1 o 2): pensamiento *"Lo de Naranjita Max se lo cuento a Faro."*, el jugador vuelve a Susurro y se lo cuenta (*"También instalé otra, Naranjita Max. Promete duplicarme los sats."*). Faro: *"Déjame ver… Puff. Eso es una estafa."* · *"Nadie duplica nada. Lo que les envías no vuelve."* · *"Y mira quién la publica. ¿Quién es?"* · jugador: *"Super Apps Gratis 2026."* · Faro: *"No es Equipo Naranjita: es una app falsa."* Si sigue instalada, le pide desinstalarla (mismo objetivo y misma acción). Faro: *"Bien. Ahora abre la buena."* (`copia` pasa a 3).
   - **Reglas del motor** (tras la revisión del guion): Naranjita y su copia solo aparecen en Apklisto cuando Faro pide instalarla; **la copia sale arriba, como un anuncio**; al instalar la buena, la copia deja de salir; el desvío solo se lanza mientras se espera la instalación de la buena, y una vez; un `install` o `uninstall` ya cumplido pasa solo. Después de instalar la buena, objetivo **Abre Naranjita** en todos los caminos.
   - **Si no la instala** (`copia == 0`; cambio del 9 de diciembre de 2026, tras jugar): Faro no puede saber que existe. Tras instalar la buena, el mismo camino que el punto anterior, pero el jugador cuenta que la vio: *"Vi otra que se llama Naranjita Max. Promete duplicar los sats."* Faro responde igual (*"Déjame ver… Puff. Eso es una estafa."* y la explicación corta). Si ya se lo contó en el desvío (`copia == 3`): *"Esa sí es la buena."*, sin repetir nada más. **En ninguna rama Faro habla de la copia antes de que el jugador se la cuente.**
   - En este capítulo no se pierde nada: todavía no hay sats.
5. Instala la buena (animación breve) y la abre (icono o **Abrir**). Pantalla de bienvenida → **Empezar**. Objetivo: **Recibe tus primeros sats**.

### 7.3 Recibir

1. Pensamiento: *"0 sats. Lógico."*
2. Faro (llega como banner de Susurro): *"Para que te paguen, hace falta tu dirección."* · *"Toca Recibir. Fíjate en cómo empieza y cómo termina tu dirección. Luego la copias."* (La pantalla Recibir muestra la dirección en grupos de 4 caracteres.)
3. El jugador toca **Recibir** y **Copiar** (`await: copy_address`).
4. Vuelve a Susurro (Atrás → inicio → Susurro; el motor resalta Atrás).
5. En el chat de Faro, el teclado tiene un botón **Pegar**. Pegar **no envía**: pone la dirección en la caja de texto, con los primeros y los últimos caracteres destacados. Faro: *"¿Empieza y termina igual?"* El jugador compara y toca **Enviar**. (En el guion son dos acciones, `await: paste` al tocar Pegar y `await: send` al tocar Enviar, para que la pregunta de Faro salga entre las dos.) (El porqué, que hay programas que cambian lo que copias, va en el manual y en el capítulo 7.)
6. Faro: *"Recibida."* · *"Una dirección se puede dar: con ella solo pueden enviarte."* · *"Hay otra cosa que no se da nunca, a nadie. Esa llega otro día."* (gancho del capítulo 3; **no** se nombra la semilla).
7. Faro: *"Te mando unos sats para que tengas."* (Sin frase sobre el prefijo `bcrt1` frente a `bc1`: la cuenta el manual.)

### 7.4 Pendiente y confirmado

1. Banner de Naranjita: *"Recibiendo 21 000 sats · Pendiente"*. Tocarlo abre Naranjita con el movimiento en **Pendiente**.
2. Faro (banner de Susurro, se lee sin salir de Naranjita): *"Pendiente: el pago ya salió, pero todavía no está apuntado en el libro de todos."* (puente al capítulo 2, que se llama así; por qué tarda un pago se ve allí; aquí no se habla de bloques.)
3. Toque: el movimiento pasa a **Confirmado** (animación breve) y el saldo, a **21 000 sats**. Faro: *"Confirmado: ya está apuntado."*
4. Pensamiento: *"21 000 sats. Míos."* — con género no hace falta: "Míos" concuerda con los sats.
5. **Sin frases sobre el Simulador ni la práctica** (cambio del 8 de diciembre de 2026): se quitan *"Son del Simulador. Fuera de aquí no valen nada."*, *"Pero los pasos son los de verdad…"* y *"Con sats de verdad, antes de recibir harías una copia de seguridad…"*. Sigue decidido que se recibe antes de la copia de seguridad; el capítulo 3 lo convierte en lección (§15), ahora sin aviso previo de Faro. La pregunta P5 llega como banner de Susurro (el jugador está en Naranjita).
6. **P5** (sección 9).

> **Por qué 21 000 sats:** número redondo y guiño al límite de 21 millones que llega en el capítulo 2. No se explica aquí.
>
> **Por qué on-chain y no Lightning:** recibir en una dirección es lo más simple de explicar y prepara "ver tu transacción en un bloque" del capítulo 2. Lightning es el capítulo 4.

**Modo Simulador real** (opcional, con conexión, más adelante): Naranjita usa la misma dirección derivada, ahora vigilada en la regtest del curso, y los 21 000 sats salen del grifo del Simulador; el flujo y los textos son los mismos. `# REVISAR` cuando exista el Simulador real.

**El indicador "Tu dinero" no cuenta los sats.** Sigue mostrando solo los pesos: los sats del Simulador no tienen valor y mezclarlos sería prometer de más.

## 8. Marzo, junio y septiembre

El capítulo empieza en el mes en que el jugador siguió la luz (`salto` heredado del Prólogo: 0 = marzo, 1 = junio, 2 = septiembre; sección 13, punto 1). Todo es igual salvo:

| | Marzo (`salto == 0`) | Junio (`salto == 1`) | Septiembre (`salto == 2`) |
|---|---|---|---|
| Indicador al empezar | 7074 CUP · 1 USD = 515 · 50 huevos · 19 lb de arroz | 7074 CUP · 1 USD = 590 · 39 huevos · 15 lb de arroz | 7074 CUP · 1 USD = 730 · 29 huevos · 11 lb de arroz |
| Faro, E1 | (nada más) | *"Tardaste en venir. No pasa nada: viniste."* | *"Tardaste en venir. No pasa nada: viniste."* · *"Seis meses. Tu dinero lo cuenta mejor que yo."* |
| Yunior, E1 | *"¿Al final qué con el pollo?"* | *"¿Te guardo pollo o no? Sigue a 4250 en efectivo."* | *"¿Te guardo pollo o no? Sigue a 5650 en efectivo."* |
| Faro, E4 (el dólar) | *"Mira la tasa: 1 USD = 515 CUP. Apúntalo."* | *"Tú ya lo viste: de marzo a junio, el dólar pasó de unos 515 a unos 590."* | *"Tú ya lo viste: de marzo a septiembre, el dólar pasó de unos 515 a unos 730."* |

- **Valores del indicador:** los de la placita al final del día en el Prólogo: en marzo, la fila `2026-03-sube2` (huevo 140, arroz 355; 13,73 USD); en junio, `2026-06` (11,98 USD); en septiembre, `2026-09` (9,69 USD). Se copian al bloque `salary` del capítulo 1 con sus fuentes (sección 10).
- **El indicador no corre en este capítulo:** es un solo día. Los saltos de meses fueron del Prólogo.
- Faro **no culpa** al jugador por haber tardado; el dato lo da el indicador. Mismo criterio que la derrota del Prólogo.
- Las frases del dólar usan solo la tasa, que sale de datos reales; pero marzo, junio y septiembre son meses **interpolados** entre datos reales (§5 del Prólogo), por eso Faro dice "unos 515", "unos 590", "unos 730". Ninguna frase dice que lo de los huevos o el pollo sea dato.

## 9. Preguntas de Faro (comprobación dentro de la historia)

No hay escena `quiz` ni `questions.yaml` en este capítulo, y el juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026). Las comprobaciones son **decisiones en el chat** (`choices`), sin nota y sin guardar nada. Si el jugador falla, Faro corrige en una frase y sigue; no se repite la pregunta.

| # | Cuándo | Pregunta de Faro | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E3 | *"¿Y por qué no le diste la lámpara a Yunior y ya?"* | Porque él no quería una lámpara ✔ · Porque la lámpara valía poco · Porque Yunior no quería cambiar | *"Si hubiera querido tu lámpara, era un cambio y ya. Hasta que alguien quiera justo lo que tienes, das vueltas."* (Faro no sabe qué quería Yunior.) |
| P2 | E3 | *"De las tres cosas (cambiar, medir, guardar), ¿cuál le falla más a tus pesos?"* | Guardar ✔ · Cambiar (se acepta con matiz) · Medir | Cambiar: *"También: el efectivo no aparece y TuZona falla. Pero lo que peor hacen tus pesos es guardar: cada mes valen menos."* · Medir: *"Todavía miden, aunque los precios cambian cada semana. Lo que peor hacen es guardar: cada mes valen menos."* |
| P3 | E4 | *"Si mañana imprimen el doble de pesos y llega la misma comida, ¿qué pasa con el precio del arroz?"* (con el arroz, para no repetir la predicción de la subasta) | Sube ✔ · Se queda igual · Baja | *"Más pesos para la misma comida: el arroz también sube."* |
| P4 | E5 | *"Dímelo en una frase: ¿qué es Bitcoin?"* | Dinero digital que nadie puede imprimir a su antojo ✔ · Una app de un banco para pagar con el móvil · Una inversión que siempre sube | *"No es de ningún banco, y no siempre sube. Lo que no puede nadie es imprimir más."* |
| P5 | E6 | *"Una pregunta rápida: ¿qué es un sat?"* | Un pedacito de bitcoin: 100 millones hacen uno ✔ · Una moneda distinta de bitcoin, que inventó Naranjita · Lo que cobra Naranjita por recibir | *"Un sat es un pedacito de bitcoin. Hacen falta 100 millones para uno."* |

- **Respuesta correcta:** Faro contesta corto (*"Eso."*, *"Exacto."*) y sigue.
- **El orden de las opciones** varía entre preguntas para que la correcta no esté siempre primero (en la tabla, la ✔ va primero solo por legibilidad).
- La opción "No lo sé" no hace falta aquí: no se mide, se practica.

## 10. El indicador "Tu dinero" en el capítulo 1

- El bloque `salary` del capítulo 1 tiene **tres momentos**, copiados del Prólogo con sus fuentes: `2026-03` (con los valores de `2026-03-sube2`), `2026-06` y `2026-09`. Mismos `title`, `rate_label`, `usd_label`, `buys_label`, `source_note` y productos.
- La primera línea de E1 elige el momento según `salto` (`if` + `salary`), sin `melt`.
- **Saldo fijo:** 7074 CUP, como en el Prólogo. TuZona muestra el mismo.
- `hud: salary` en E1, la respuesta de E4 y E7. Sin indicador en E2, E3, los minijuegos, E5, E6 y las pantallas finales.
- Las cifras se duplican entre capítulos: si cambia un dato del Prólogo, hay que cambiarlo en los dos (comentario en el guion). Un archivo de datos común es una mejora posible, no imprescindible.

## 11. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, primera persona, el protagonista nunca se dibuja (como mucho, sus manos, sin rasgos que marquen género), **sin texto** (ni letreros, ni números, ni marcas), el fiat desaturado y lo que anuncia el cambio en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. Referencia de estilo: IMG-003 del Prólogo. Numeración propia del capítulo.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E1 · la mañana siguiente | El mismo cuarto pequeño de IMG-001 del Prólogo (misma persiana, misma mesita, mismo ventilador), ahora **con luz de día** entrando por la persiana. El ventilador gira (aspas con desenfoque de movimiento). El móvil, boca arriba sobre la mesita, enchufado a un cargador. Sin manos. Menos gris que el Prólogo, pero sin colores vivos: es un alivio pequeño, no una fiesta. | Ninguno |
| IMG-002 | E2 · la cuadra (viñeta de entrada del trueque; hasta el 9 de diciembre de 2026, fondo de las tarjetas) | Una cuadra de barrio por la mañana: portales y puertas de casas bajas con rejas, algunas abiertas; un par de vecinos en sus puertas, de espaldas o de lado y sin rasgos detallados. Una jaba colgada de una reja, una bicicleta apoyada. Composición tranquila. (Imagen ya aceptada: se pidió con el centro poco detallado para las tarjetas de antes; ahora es una viñeta normal, con el texto sobre la banda oscura del motor.) | Ninguno |
| IMG-003 | E2 · el pollo en la cazuela | En primera persona: una cocina humilde, un fogón eléctrico encendido y una cazuela con el pollo cocinándose; una mano con una cuchara de palo. Al lado, sobre la meseta, el cartón con los huevos que sobraron. Luz de mediodía. Cálido y doméstico, sin exagerar. | Ninguno |
| IMG-004 | E3 · del trueque al billete | Bodegón sobre una mesa de madera, ordenado de izquierda a derecha o de abajo arriba: unas conchas, un montoncito de sal gruesa, unas monedas de metal antiguas sin grabados legibles y un fajo de billetes estilizados (sin cifras, rostros ni textos). Luz lateral. Es una "línea del tiempo" sin palabras. | Ninguno |
| IMG-005 | E7 · portada del capítulo 2 | **"El libro de todos":** una mesa larga en un portal de barrio por la noche, a la luz de un bombillo o una lámpara, con muchas manos de vecinos distintos (edades y tonos de piel variados) que anotan a la vez en cuadernos iguales abiertos; en el centro, un cuaderno más grande. Ninguna escritura legible: rayas y garabatos. Ningún personaje mira a cámara. El título va en el guion, sobre la banda oscura del motor. **Nada de pastillas** en la imagen: una pastilla en la palma de una mano es una imagen de la película. | Un brillo naranja tenue en las páginas o en la luz de la lámpara |

### 11.1 Encargos nuevos: los minijuegos rehechos (9 de diciembre de 2026)

Siguen el lenguaje visual común de los minijuegos: el mismo dibujo de las viñetas (contorno negro limpio de grosor uniforme, colores planos, una sola sombra simple), paleta gris azulada desaturada, madera gris parduzca y nunca marrón cálido, **vistas desde arriba** (cenitales, sin perspectiva), manos grises sin color de piel definido, **ninguna cara de frente** (de perfil vale; decidido el 9 de diciembre de 2026), y **sin texto, letras ni cifras** (todo lo escrito lo pone el motor). El naranja solo para Bitcoin: **en estas piezas, ninguno**. Los objetos se piden **en láminas** de varios objetos de la misma familia, todos a la misma escala y con la misma luz, **sobre fondo transparente** (si falla, fondo blanco puro, sin croma verde ni magenta) y separados entre sí para recortarlos. Los fondos, vacíos, en 9:16, se exportan a 720×1280 WebP (calidad 70–75); los objetos, con alfa, a no más del triple de su tamaño en pantalla (unos 192 px de lado para un objeto de 64 dp). Los objetos van al kit común, `app/assets/images/kit/<id>.webp` (esquema §7.1 y §12.4.1). **Las manos y los avatares-seña son del kit común a todos los capítulos** (originales en el kit común del arte; en la app, `assets/images/kit/`): ya existen las manos del jugador según su género (`hands-jugador-<m|f|n>-<postura>`) y las de Rolando, Mercy, Mayra y Yosvany con su gris y su seña (`hands-<vecino>-<postura>`); los avatares-seña serán `kit/sign-<vecino>.webp`. Presupuesto de este capítulo: unos 300–400 KB entre todo.

| Id | Para qué | Qué muestra | Naranja |
|---|---|---|---|
| IMG-006 | Trueque: fotos de las publicaciones, iconos de "Tu jaba", objetos de la entrega; el pollo también en la subasta | **Lámina "mercado"**, 6 objetos vistos desde arriba, sueltos: una lámpara recargable (`lampara`); diez huevos sueltos, juntos (`huevos`, la foto de la publicación de Rolando y la de cualquier oferta de huevos); un paquete de café molido sin marca (`cafe`); un jabón de baño en barra (`jabon`); un pollo envuelto en su bolsa, como se vende (`pollo`); una jaba de malla vacía (`jaba`). Sin etiquetas ni letras en los envases. Formato cuadrado. | Ninguno |
| IMG-007 | Trueque: fondo de la mini viñeta de entrega | **El umbral de un portal visto desde arriba**: losas de mosaico hidráulico gastado, el borde de una puerta de madera o de una reja, un escalón. Vacío: sin manos, sin objetos, sin personas. Luz de mañana. **Centro con poco detalle**, porque encima se cruzan las manos y los objetos. 9:16. Sirve para cualquier entrega de mano en mano en otros capítulos. | Ninguno |
| IMG-008 (kit común) | Trueque: las manos de Yunior en la entrega; después, cualquier capítulo | **Solo las manos de Yunior**, en su gris propio (distinto del del jugador y de los demás vecinos del kit), con un **reloj de pulsera barato**, sin color de piel definido. Mismas posturas que el kit común (apoyadas, señalando, escribiendo, tirando, sujetando) **más dos nuevas: entregando un objeto y recibiendo un objeto** (palma hacia arriba, sin nada en la mano; el motor pone el objeto). Vistas desde arriba, entrando desde un borde, antebrazos cortados por el marco. Misma escala, trazo y luz que las piezas ya aceptadas del kit. | Ninguno |
| IMG-009 (kit común) | Chats: el avatar-seña de cada vecino, en todos los capítulos | **Lámina de 5 iconos planos**, grises, sobre fondo transparente, cada uno centrado para recortarlo en un círculo: una gorra de visera doblada (Yunior); una libreta con elástico (Mayra); una taza de peltre desconchada (Rolando); una jaba de malla (Mercy); un cubilete de dados de cuero gastado (Yosvany, para el capítulo 2). Trazo más simple que el resto: se ven a 40 dp. El motor les pone el fondo de color apagado. | Ninguno |
| IMG-010 | Subasta: fondo de "la raya del precio" | **La tarima de la placita, de día, vista desde arriba**: tablones de madera gris gastada que ocupan la mitad superior (donde van el vendedor y los pollos) y el suelo de la placita en la mitad inferior (donde van los fajos). Vacía: sin pollos, sin personas, sin manos, sin carteles. **Poco detalle**, porque encima van las columnas, la cuerda y las cifras. 9:16. | Ninguno |
| IMG-011 | Subasta: piezas | **Lámina "subasta"**, vista desde arriba, sobre fondo transparente: un **billete** gris verdoso sin texto, cifras, rostros ni escudos (`billete`, todas las columnas se apilan con él); la **imprenta** en dos piezas, el cuerpo con sus rodillos (`imprenta`) y la palanca suelta (`imprenta-palanca`), en la línea de la imprenta de `00-prologue/IMG-010`; las **manos del vendedor** apoyadas en el borde de la tarima (`manos-vendedor`, gris neutro, manga de pulóver); una **pizarrita** de tiza en blanco, sin nada escrito (`pizarrita`). | Ninguno |

**Dos IMG-010 distintas:** `IMG-010` de este capítulo es la tarima de la subasta; `00-prologue/IMG-010` es la imprenta de la viñeta de E4. En el guion se distinguen por la carpeta (esquema §8.0).

**Ya no se usan como fondo:** IMG-002 deja de ser el fondo de las tarjetas del trueque (ahora es la viñeta de entrada).

**Reutilizadas del Prólogo** (sin encargo): `00-prologue/IMG-010` (la imprenta), como viñeta de entrada a E4. Requiere el cambio del esquema de la sección 13, punto 2.

**Lo que no se encarga (lo hace el motor):** el chat, las fotos de las publicaciones (objeto + superficie + viñeteado), "Tu jaba", el selector y la animación de la entrega; en la subasta, las columnas (billetes apilados), la cuerda, las cuerdas fantasma, lo escrito en la pizarrita y todas las cifras; si la imprenta de IMG-011 no casa, el motor sigue dibujándola; las pantallas de Naranjita y su QR.

## 12. Iconos nuevos

| Icono | Qué es | Quién lo hace | Estado |
|---|---|---|---|
| **Naranjita** | Una naranja sobre fondo oscuro, plana, con una hoja verde pequeña. Único icono naranja del teléfono. 192 px en `app/assets/icons/naranjita.webp`. | La persona | Hecho |
| **Naranjita Max** (la copia, aprobada) | Debe parecerse a primera vista y fallar al mirar: una naranja más amarilla y brillante, sin hoja, con destellos y un fondo degradado chillón. **No es naranja puro**, para no romper "el único icono naranja". Sin letras. | La persona | Hecho |

Los vecinos no llevan retrato: en los chats, su avatar es su seña (IMG-009, sección 3).

## 13. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`.

1. **Estado entre capítulos (`inherit`).** Campo arriba del guion: `inherit: [salto]`. Cada variable listada toma el valor que tenía al terminar el capítulo anterior; si no hay valor (por ejemplo, al probar el capítulo suelto), usa el de `state`. Lint: cada variable de `inherit` está en el `state` del capítulo y en el del capítulo anterior. **El teléfono también se hereda** (apps instaladas, contactos y mensajes) sin campo nuevo: `phone.installed` del capítulo 1 lista lo que debe haber como mínimo (`teveotodus, tuzona, apklisto, settings, susurro`) y el motor une las dos listas. Aclararlo en §2.1.
2. **Imágenes de otro capítulo.** `image:` admite `<carpeta-de-capítulo>/IMG-NNN` (por ejemplo, `00-prologue/IMG-010`). Lint: la carpeta existe en `content/chapters/`. Evita duplicar WebP en el APK.
3. **App `naranjita`.** Sustituye a `wallet` en la lista de `app` (nadie lo usa todavía). Vale en `app:`, `await: {app: …}`, `await: {install: …}`, `notify:` y `phone.store`. `phone.store[]` admite `version` (texto simple, opcional), que la ficha muestra como "Versión 1.0".
4. **Bloque `naranjita`** arriba del guion: solo `version` (`"1.0"`). **Ninguna dirección en el guion:** el motor genera la semilla al instalar y deriva la dirección (BIP84, regtest, `m/84'/1'/0'/0/0`). El formato se comprueba **en el código** (tests del motor: prefijo `bcrt1q`, bech32 válido y derivación correcta con un vector de prueba conocido), no en `lint-content`. Los textos de las pantallas de Naranjita son del motor, como los de TuZona.
5. **Copias en Apklisto** (decidido: entran en este capítulo y **se pueden instalar**, cambio del 8 de diciembre de 2026): `phone.store[].copies`: lista de `{id, name, icon, publisher, version, text, screen, on_install, on_uninstall, on_open}`. Las copias salen arriba en la búsqueda, como un anuncio. Instalar una copia la instala; abrirla muestra `screen` (con `screen.address: true`, una dirección del estafador generada por el motor, `bcrt1q…` y distinta de la del jugador; **pendiente en lint-content**) y, la primera vez, la escena de desvío `on_open` (`detour: true`), que al terminar vuelve a la línea que esperaba. `on_install` / `on_uninstall` ponen la variable `copia`. Acción nueva `await: {uninstall: <id>}`. Instalar cualquier app: "Descargando…" + "Instalando…", unos 3 s (nota para el motor). Detalle en el esquema, §2.1.
6. **Acciones nuevas (`await`):** `uninstall` (punto 5), `send` (tocar Enviar tras `paste`), `copy_address` (en `naranjita`: tocar Recibir y Copiar) y `paste` (en una mensajería: tocar **Pegar**, que pone lo copiado en la caja de texto sin enviarlo, y después **Enviar**; el motor lo muestra como mensaje del jugador; la línea no lleva `text`). Lint: `copy_address` solo donde la app en pantalla puede ser `naranjita`; `paste` solo en mensajerías y después de un `copy_address` en el capítulo.
7. **Movimientos de la wallet (línea):** `receive: 21000` (entero positivo de sats) crea un movimiento entrante **Pendiente** en Naranjita y muestra su banner; `confirm: true` confirma el último pendiente y suma el saldo. En esta versión, todo simulado en el teléfono. Se aplican como `salary` (sin esperar toque; con `text` o `await` en la misma línea si hace falta). Lint: `confirm` solo después de un `receive`. Añadir los dos a las acciones de línea. El saldo de Naranjita se hereda entre capítulos como el teléfono.
8. **Minijuegos con datos en el guion.** Bloque `minigames:` arriba del guion, con un mapa por id (`barter`, `press`) y un `type` (`barter` | `press`). Los textos de los minijuegos viven ahí, no en el código, y pasan por las comprobaciones de género, términos y placeholders:
   - `barter`: `start` (objetos iniciales con `divisible`), `goal` (objeto), `neighbors` (`name`, `has`, `wants`, `ask`, `refuse`, `accept`, `offer` opcional para tratos como el de Mercy), `dead_end` (texto y botón), `hints` (lista por niveles).
   - `auction` (sustituye a `press` el 8 de diciembre de 2026; **pendiente en lint-content**): `bidders`, `phases` con sus cifras escritas (pollos, precio, bolsillos, ganadores; como `salary.moments`: se revisan en Git), los textos de Faro, la predicción y las pistas. El lint comprobará que ganadores y precio salen de la regla de la subasta (esquema §12.4).
   - La escena `kind: minigame` sigue por `next` al completarse. **No hace falta `on_fail`:** estos minijuegos no se pierden. Lint: el id de `minigame:` existe en `minigames`; cifras positivas; cada vecino tiene `has` y `wants`; el `goal` se puede alcanzar (comprobación simple de cadena).
9. **Nada más.** Objetivos, pensamientos, pistas, notificaciones, `from`, `glitch` y `title_card` ya existen.
10. **Minijuegos rehechos** (9 de diciembre de 2026; **pendiente en lint-content**):
   - **El trueque en el teléfono:** `barter` con `view: chat`, `app`, `group`, `handover` (la mini viñeta de entrega) y etiquetas nuevas (`ask_message`, `offer_title`, `how_many`, `send`); se juega en una escena `phone` con la acción `await: {barter: barter}` (esquema §12.3.1).
   - **Mensajes con foto:** línea con `photo: <objeto>` (y `surface` opcional), esquema §7.1. Tocar una publicación de un vecino del trueque abre su privado.
   - **La seña de cada vecino:** `phone.contacts` (`name`, `sign`), esquema §2.1.1.
   - **"La raya del precio":** `auction` con `view: rope`, `images.stall`, `rope` en cada opción de la predicción y `remember` en una subasta (*"Con 120 ya no llegas."*), esquema §12.4.1. Cifras y reglas de lint de §12.4, sin cambios.

**Nota para el canon (no se añade sin decisión):** proponer al glosario *Bitcoin* (sistema y red) / *bitcoin* (moneda) y *sat* / *sats* (preferido frente a "satoshi" en pantalla, que solo se nombra en el manual).

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona que lee a ritmo normal (tres personas, Android de gama baja); la estimación es de 15–16 minutos (referencia; no es un límite).
- [ ] El capítulo empieza en el mes en que se siguió la luz, con el indicador de ese mes, y Faro y Yunior dicen las frases de ese mes (sección 8).
- [ ] La historia solo avanza sola en un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro.
- [ ] El panel de objetivos sigue el orden de §4.8 y nunca tapa el indicador, las tarjetas ni los recuadros.
- [ ] Cada acción que espera el guion tiene pista, también dentro de los minijuegos.

**Minijuegos**
- [ ] Trueque: se juega en TeVeoTodus; el grupo muestra las publicaciones con foto y avatar-seña; tocar una abre el privado del vecino.
- [ ] Trueque: el camino bueno sale en 3 cambios; Preguntar revela lo que quiere cada vecino (Mayra no lo dice en el grupo); Ofrecer abre "Tu jaba"; los huevos se eligen con −/+; la lámpara no se puede partir.
- [ ] Trueque: cada cambio se cierra con la mini viñeta de entrega (manos del jugador y manos con la seña del vecino), que se cierra con un toque.
- [ ] Trueque: aceptar el trato de Mercy lleva a un callejón sin salida con el texto de lección y el botón para empezar otra vez (versión completa).
- [ ] Trueque: no se puede perder; se completa al tener el pollo, tras la entrega de Yunior.
- [ ] Subasta: cada fajo es una columna proporcional a su cifra y la cuerda está siempre a la altura del precio; los fajos que llegan a la cuerda se llevan pollo.
- [ ] Subasta: la predicción se elige con tres cuerdas fantasma; tras imprimir, cuando la cuerda ya está en 200, junto a tu fajo sale "120" tachado y "Con 120 ya no llegas.".
- [ ] Subasta, fase 1: con 3 pollos y 4 vecinos, al imprimir el doble para todos las pujas y el precio se doblan (100 → 200) y se llevan pollo los mismos; con 2 pollos el precio sube otra vez (240) y Mayra se queda sin pollo.
- [ ] Subasta, fase 2: quien imprime compra primero al precio de ayer (100); los pesos nuevos llegan a Rolando y Mercy, no a Mayra; en la subasta siguiente el precio es 160 y Mayra se queda sin pollo.
- [ ] La subasta dice "pesos del barrio" y nunca "CUP": sus cifras no se confunden con el indicador.
- [ ] Las cifras de los minijuegos y sus textos están en el guion, no en el código.

**Contenido**
- [ ] Faro responde explícitamente a "¿quién decide cuánto vale tu dinero?" en E4.
- [ ] La palabra "Bitcoin" aparece por primera vez en E5, no antes (revisión manual).
- [ ] Bitcoin se explica sin tecnicismos; "wallet", "sat", "dirección", "confirmado" e "inflación" se explican la primera vez que salen.
- [ ] Ningún texto promete ganancias ni da precios de bitcoin; Faro dice que su precio sube y baja y que no es para hacerse rico rápido.
- [ ] No aparecen "semilla", "12 palabras", "clave privada" ni "llave privada" en este capítulo.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco ni mensajería real.
- [ ] `lint-content` pasa sin errores.

**Naranjita y seguridad del alumno**
- [ ] Naranjita se instala desde Apklisto, buscada por el jugador; la ficha muestra desarrollador y versión.
- [ ] Faro nombra al desarrollador bueno antes de la búsqueda; la copia se puede instalar, pero la historia no sigue hasta desinstalarla; Faro habla de ella solo después de que el jugador se la cuente, también si solo la vio.
- [ ] Ningún personaje pide tocar un enlace ni instalar un archivo.
- [ ] Naranjita no muestra ninguna banda del Simulador; el aviso está en Ajustes › Acerca de y en el manual.
- [ ] Ningún personaje ni texto del guion nombra el Simulador ni la práctica; la ficha de Naranjita en Apklisto dice solo "Wallet de Bitcoin.".
- [ ] Faro solo sabe lo que el jugador le ha contado (el pollo, la lámpara, los huevos, quién publica la copia).
- [ ] La pantalla de Naranjita Max muestra "Envía tus sats a esta dirección y te los duplicamos." con una dirección `bcrt1q` distinta de la del jugador y sin botón Copiar.
- [ ] Naranjita no muestra equivalente en dólares ni en CUP.
- [ ] La semilla se genera en el teléfono al instalar y no se muestra; la dirección la deriva el motor (`m/84'/1'/0'/0/0`), empieza por `bcrt1q` y tiene checksum válido; no hay ninguna dirección escrita en el guion.
- [ ] Pegar no envía: el jugador ve el principio y el final destacados y toca Enviar; Faro pide fijarse en el principio y el final antes de copiar y pregunta "¿Empieza y termina igual?" tras pegar.
- [ ] Faro dice que la dirección se puede dar y que "hay otra cosa que no se da nunca", sin nombrarla.
- [ ] El movimiento pasa de Pendiente a Confirmado con un toque; Faro lo explica con "apuntado" ("Pendiente: el pago ya salió…" / "Confirmado: ya está apuntado."), sin hablar de bloques.
- [ ] El indicador "Tu dinero" no incluye los sats.

**Técnica**
- [ ] El capítulo funciona sin conexión.
- [ ] Si se cierra la app a mitad de un minijuego, se retoma al principio de ese minijuego (o en su estado, si el motor lo guarda). El trueque se retoma siempre donde estaba.
- [ ] El saldo de Naranjita y la app instalada se conservan al pasar al capítulo 2.
- [ ] La reutilización de `00-prologue/IMG-010` no duplica el archivo en el APK.
- [ ] Animaciones fluidas en un Android de 2–3 GB.

## 15. Ganchos para capítulos futuros

- **Capítulo 2 (El libro de todos):** Faro promete explicar "cómo lo consigue" (que nadie pueda imprimir más) y "quién lleva la cuenta"; queda pendiente por qué un pago tarda en confirmarse. El reto "ver tu transacción en un bloque" puede usar **los 21 000 sats de este capítulo**: el jugador busca su movimiento.
- **Hoja de ruta de Naranjita** (prevista, sin desarrollar; cada versión llega como actualización en Apklisto con una pantalla "Novedades de la versión…"):

  | Capítulo | Versión | Novedad prevista |
  |---|---|---|
  | 1 | 1.0 | Recibir en una dirección; saldo en sats |
  | 2 | 1.1 | Ver un movimiento y su bloque (por decidir en su spec) |
  | 3 | 1.2 | Copia de seguridad: las 12 palabras; recuperar la wallet tras "perder el móvil" |
  | 4 | 3.0 | Lightning: pagar y recibir |
  | 8 | 4.0 | Enviar on-chain eligiendo la comisión; firmar con hardware wallet |

  Cashu (capítulo 5) queda por decidir: función de Naranjita o app aparte.
- **Capítulo 3: perder el dinero** (decidido el 8 de diciembre de 2026). El jugador recibe sats sin copia de seguridad. En el capítulo 3 **los pierde**: pierde el móvil, se lo roban o se le rompe. Entonces aprende a hacer la copia de seguridad con las 12 palabras y a recuperar la wallet. Como la semilla existe desde la instalación del capítulo 1 (generada en el teléfono), la historia es fiel a una wallet real: el dinero se pierde porque nadie anotó esa semilla, no porque "no hubiera". La wallet nueva de ese capítulo sí se respalda y se recupera. Las 12 palabras de la mecánica de graduación son otra semilla, distinta.
- **Capítulo 7 (Los Agentes):** Naranjita Max vuelve, esta vez por un enlace en un grupo de TeVeoTodus. Y el gancho del Prólogo (pagar por adelantado a Yunior) sigue vivo.
- **Privacidad:** "Una dirección se puede dar: con ella solo pueden enviarte" es cierto para los fondos, pero una dirección deja ver sus movimientos a cualquiera. Se matiza en el capítulo de privacidad.
- **El trueque** deja 4 huevos y un vecino nuevo, Rolando, disponible para otras escenas.

## 16. Preguntas abiertas para la persona

**Decidido (8 de diciembre de 2026):**
1. La promesa del Prólogo pasa a *"Mañana seguimos."* (cambiado en el guion y la spec del Prólogo y en `game-design.md`). El capítulo 1 lo guía Faro.
2. Naranjita Max entra en el capítulo 1. Faro nombra antes al desarrollador bueno; de la copia solo habla cuando el jugador se la cuenta (9 de diciembre de 2026).
3. El trueque es parte real del día: la lámpara por el pollo de Yunior.
4. Faro dice "el banco central de tu país"; el manual concreta.
5. La semilla se genera en cada teléfono al instalar Naranjita; el motor deriva la dirección (BIP84, regtest, `m/84'/1'/0'/0/0`, `bcrt1q`). Esta versión es solo local; el Modo Simulador real usará las mismas direcciones.
6. Faro enseña a comprobar la dirección pegada (principio y final).
7. "En vez de contártelo, pruébalo." sustituye a la frase anterior (antes, "Mejor que te lo cuente, pruébalo.", que podía leerse al revés).
8. Se reciben sats antes de la copia de seguridad; el capítulo 3 lo convierte en lección (el jugador pierde su dinero).
9. La nevera existe y está vacía; con los apagones no enfría (Faro lo dice en general: "las neveras casi no enfrían").

**Decidido (8 de diciembre de 2026, tras jugar el capítulo):**
10. Faro no sabe nada del pollo: el jugador se lo cuenta. Faro solo sabe lo que se le cuenta.
11. Inmersión: ni Faro ni la historia nombran el Simulador ni la práctica. La ficha de Naranjita dice "Wallet de Bitcoin.". (9 de diciembre de 2026: la banda se quitó; el aviso está en Ajustes › Acerca de.) El manual cuenta el resto (sin valor real, `bcrt1` frente a `bc1`, copia de seguridad).
12. Naranjita Max pide enviar sats a una dirección del estafador para "duplicarlos".
13. La imprenta pasa a ser una subasta de pocos pollos, con fase de escasez y fase de "quien imprime compra primero" (sección 6).

**Decidido (9 de diciembre de 2026, minijuegos rehechos):**
14. El trueque vive en el teléfono: publicaciones con foto en *Compra y venta del barrio*, privados con Preguntar y Ofrecer, y una mini viñeta de entrega en el portal por cada cambio. Misma cadena, misma trampa de Mercy, misma lección.
15. La subasta se ve como "la raya del precio": fajos como columnas y el precio como una cuerda. Mismas cifras y misma lección, con menos texto de reglas; tras imprimir, *"Con 120 ya no llegas."*
16. A los vecinos se les reconoce por su seña (objeto y detalle en la mano), también como avatar en los chats.
17. Tras jugar: Faro nunca sabe de Naranjita Max si el jugador no se la cuenta, tampoco si solo la vio ("Vi otra que se llama Naranjita Max…" → "Déjame ver… Puff. Eso es una estafa."). "Pendiente" dice ahora "todavía no está apuntado en el libro de todos" (puente al capítulo 2).

**Por decidir:** nada pendiente de esta ronda.
