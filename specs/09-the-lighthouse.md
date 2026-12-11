# Spec del capítulo 9: "Faro"

> **BORRADOR, sexta versión del 10 de diciembre de 2026. No aprobado.** Aplica la revisión de la quinta versión con las decisiones de la persona (sección 16.1, "Sexta versión"). **En la aduana no le piden el teléfono al jugador**, que pasa sin llamar la atención; a la señora de delante le cuentan los billetes porque lleva más de lo permitido. La chapa se le da a Rolando aparte, antes de que lleguen los demás; la frase fuerte de Rolando pasa del chat al portal (E7); el papel de la de señuelo va bien guardado, no a la vista; el señuelo sirve *"si se la cree"*; la cajita se desenchufa al final de E5; y retoques menores. Los mensajes de Faro en E5 y E8 se quedan como están. Duración recontada: **≈ 35:25 con PIN y ≈ 34:58 sin guardar** (sección 4.0).
>
> **Quinta versión** (10 de diciembre de 2026). Cambia el sentido del final (decisión de la persona, sección 16.1, "Quinta versión"): **la chapa no viaja** (se queda en Cuba, escondida en casa de alguien de confianza) y **las 12 palabras viajan en la cabeza**; **la contraseña extra de señuelo**: en el taller, el jugador inventa una segunda contraseña extra que abre **una wallet pequeña** con algunos sats, para dársela a quien le obligue, siempre con *"la vida primero"*; **la cajita va vacía** y, si preguntan, es lo que es (*"una plaquita para cacharrear"*); el mensaje, **sin nombrar al gobierno**: no te entregues, lo tuyo es lo único que no te pueden quitar. Se rehacen E6, "La maleta", el minijuego 2 (con un paso "De memoria"), el minijuego 3 (de memoria), la aduana (una línea), la llegada, el manual, los criterios y la sección 16. Retoques de la revisión final: frenos con hablante y numeración de E12. Duración recontada: **≈ 35:51 con PIN y ≈ 35:24 sin guardar** (sección 4.0).
>
> **Cuarta versión** (10 de diciembre de 2026). Aplicó la revisión de la tercera versión y las decisiones de la persona sobre ella (sección 16.1, "Cuarta versión"): "lo que no se ve, no se pide" se sustituye por *"Lo que no llevas, no te lo pueden pedir."* (Pedrito) y *"en un viaje se lleva encima lo mínimo"* (objetivo 6); Pedrito y el manual añaden *"Si te preguntan qué es, di la verdad."*; Restablecer, después de desenchufar; Balsa preinstalada; Faro en E1, E3, E5 y E8. Duración recontada entonces: ≈ 30:28 con PIN y ≈ 29:27 sin guardar.
>
> **Tercera versión** (10 de diciembre de 2026). Ajustada a la sexta versión de la spec 08, "Fortaleza" (sección 16.1, "Tercera versión"): **la cajita llega de dos maneras** (`cajita_modo: stored | temporary`, con PIN o sin guardar) y **siempre con contraseña extra**; se rehacen E5, E6 y E11 y los minijuegos 2 y 3; **la cajita se conecta por cable**; ya no hay "Borrar la cajita" propio (con PIN se usa **Restablecer**; sin guardar, ya va vacía); la contraseña extra protegía la chapa y no era un señuelo (cambiado en la quinta versión); y Rolando dice en una línea que Pedrito le dejó la cajita como la suya. Duración recontada: ≈ 30 minutos.
>
> **Segunda versión** (9 de diciembre de 2026): escrita a partir de la idea de la persona del mismo día (sección 16.1) y revisada el mismo día (sección 16.1, "Aplicado de la revisión"). Las preguntas abiertas, con una recomendación en cada una, están en la sección 16.2. El título **"Faro"** (antes "El faro") sustituye a "Fuera del Simulador" (que nombraba el Simulador dentro de la historia; spec 08, pregunta 12).
>
> **Sin prueba final** (decisión de la persona, 10 de diciembre de 2026): *"Sin una prueba pesada: ese capítulo tiene mucha emoción, y Faro ya se va despidiendo en capítulos anteriores, como Satoshi."* E8 pasa directo a la despedida de Faro. Quitados: la prueba, la comparación con el diagnóstico ("Las mismas preguntas del primer día"), `questions.yaml`, `same_as` y `compare_with`. Duración recontada entonces: ≈ 27:38 (en la tercera versión, ≈ 30:17; sección 4.0).
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/09-the-lighthouse/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 8; aquí solo se repite lo que cambia o se añade. Lo técnico o lo real que falta confirmar va marcado con `# REVISAR`.
>
> **Lo que se hereda del capítulo 8** (borrador, sin aprobar): Naranjita **1.5** con su canal de 9 800 (**2 153** de tu lado, **7 647** de hueco), **1 000** en la cadena del teléfono, la tarjeta **Cajita · solo mirar** con **5 440** (si aceleró) o **5 720** (si esperó; variable `acelero`), **la cajita con PIN o sin guardar** (variable `cajita_modo`) y **siempre con contraseña extra**, **500 sats en fichas** de La Esquina en Marañón, Mostrón 1.0, La Cola en Balsa, el PIN del teléfono (`pin_set`) y, con PIN, el de la cajita (`cajita_pin_set`). **La cajita, la chapa** (12 filas de cuatro letras, guardada lejos de la cajita) **y el papel de la contraseña extra** (lejos de la chapa). Del capítulo 8 también: Pedrito avisó del señuelo: *"Y tiene otro uso. Con otra contraseña, las mismas doce abren otra wallet, de señuelo. Eso te lo enseño otro día."* La carta de Rolando para su hijo. El gancho de Faro: *"Ya sabes recibir, enviar, guardar y desconfiar. Te queda lo último."* De antes: Tía Carmen vive fuera (sin decir dónde) y repuso los sats de la abuela en el capítulo 7; Tía Marta, en el barrio, presume en el *Grupo del barrio*; la abuela (Banco Unánime, `…5086`); Rolando no pudo sacar de Happy Pay lo que le mandó su hijo, que vive fuera (capítulo 5); Mostrón y **tocororo-puntual** (capítulo 6); los Agentes y el anzuelo (capítulo 7); la hoja de Mayra con las 12 palabras de Naranjita (capítulo 3). Pendientes de los capítulos 3 y 7: **la estafa del cebo** (*una semilla que te dan nunca es tuya*) y la pregunta sobre la web real de una wallet en el navegador (sección 16.2, pregunta 9).

## 1. Resumen

Unas semanas después del capítulo 8, **sale la visa**. Tía Carmen lo ha conseguido: el jugador se va a vivir donde vive ella. Vuela el jueves, en tres días. Pero en la aduana **hay un límite para sacar efectivo**, y los pesos, fuera, no valen nada. Rolando lo sabe bien: a su hijo, cuando se fue, le contaron hasta los billetes de la cartera.

El jugador ya sabe lo que hace falta. Antes de irse, **lo deja todo en orden** con lo que aprendió en el juego entero:

1. **La noticia** (lunes). Tía Carmen: *"¡Salió la visa!"* Rolando cuenta lo de la aduana. Faro pregunta qué es lo suyo que nadie le puede quitar en la puerta (P1).
2. **La maleta** (minijuego 1). Cada cosa a su sitio: los pesos se cambian, las fichas se pasan, lo grande se guarda, el teléfono solo lleva lo del día, y **las palabras viajan en la cabeza**: la chapa y el papel de la contraseña extra **se quedan**, escondidos en dos casas de confianza; nunca en el teléfono.
3. **Los últimos pesos** (miércoles, el último día). En Mostrón, el jugador **compra sats con los pesos de TuZona** (6 000 sats, a una orden con buena reputación). Lo que sobra, **para la abuela**. Mientras, un Agente que *"supo que te vas"* le ofrece **una wallet con sats ya dentro**, a cambio de sus pesos: la **estafa del cebo**. Anzuelo (P2).
4. **Las fichas.** La mint es de Pedrito, y Pedrito se queda. El jugador **pasa sus 500 fichas a Lightning**.
5. **A la fortaleza.** Abre la cajita (con PIN y contraseña extra, o sin guardar con los dos botones), mira **la cola** (llena: mañana vuela, hoy sí tiene prisa) y manda **6 000 sats a la cajita por la cadena**, comprobando la dirección en su pantallita. En Lightning deja **solo lo del día**. El cubo queda con hueco: allá podrá recibir (P3).
6. **El taller.** Pedrito: *"¿Y la cajita?"* Un viaje es robo, pérdida o alguien que te obliga: mejor que el aparato no guarde nada. El jugador **comprueba la chapa entera y su contraseña extra, y se las aprende** (minijuego 2: entra sin guardar, Naranjita reconoce la cajita y después, de memoria). **La pequeña:** inventa una **contraseña extra de señuelo**, que abre otra wallet, y le manda los 1 000 sats de la cadena del teléfono, con la comisión baja. Con PIN, **restablece** la cajita; sin guardar, ya va vacía. **Quita las dos de Naranjita**. Decide cómo viajan sus palabras: **en la cabeza**; la chapa, con Rolando; el papel, con la abuela (propuesta, sección 16.2, pregunta 4). Pedrito: si te obligan, la pequeña; si la cosa se pone fea de verdad, todo. *"Tu vida vale más que tus sats."*
7. **La despedida.** El portal de Rolando, sin corriente, con todos. Rolando se queda la chapa. Yosvany: *"¿Y ahora a quién le pregunto yo?"*
8. **Faro se despide**, sin prueba ni preguntas (decisión de la persona, 10 de diciembre de 2026): *"Ya no me necesitas."* · *"Voy a estar en otras cosas."* Su chat se queda en silencio.
9. **La aduana.** A la señora de delante le cuentan los billetes del sobre que le mandó su hijo, porque lleva más de lo permitido, y la apartan. Al jugador le preguntan por el efectivo, enseña los billetes del camino y pasa sin llamar la atención. **Lo suyo no va en el bolsillo. Va en la cabeza.** *"Es lo único que no te pueden quitar."*
10. **El faro.** Desde la ventanilla, de noche, la luz naranja de un faro en la costa.
11. **La llegada.** En casa de Tía Carmen, el jugador **recupera la cajita de memoria, con las 12 palabras y la contraseña extra de verdad** (minijuego 3) y la vuelve a **conectar a Naranjita** por el cable para mirar: **11 440 sats. Todo está ahí.** Le escribe a Faro: no contesta.
12. **El final.** Alguien del barrio escribe (quién, por decidir: sección 16.2, pregunta 8). El jugador teclea, como Faro en el Prólogo: *"Despierta, {contacto}."* · *"Aquí no. Instala Susurro."* Fuera de la historia: **"Ahora te toca a ti despertar a alguien."**

El título del juego es *Despierta*: al principio te despiertan; al final, despiertas tú a otro.

**Duración:** contada paso a paso, **≈ 35:25** con PIN y **≈ 34:58** sin guardar (sección 4.0; en la quinta versión, ≈ 35:51 y ≈ 35:24; en la cuarta, ≈ 30:28 y ≈ 29:27; en la tercera versión, ≈ 30:17 y ≈ 29:22; en la segunda, ≈ 27:38; la tarja es opcional y no cuenta). **La duración es solo una referencia** (decisión de la persona, 9 de diciembre de 2026): no hay máximo y no se recorta nada por ella.

**El mes se hereda** (`salto`). Cambian el indicador y **los pesos de la compra** en Mostrón y de la transferencia a la abuela (sección 11).

**Regla de ritmo:** la del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro; los bloques llegan con el guion. La prisa del vuelo la dicen las personas, no una cuenta atrás.

**Inmersión:** nadie nombra el juego, el Simulador ni la práctica. La visa, la aduana y el viaje son de verdad dentro de la historia. **Solo la tarjeta final** (sección 9.6) está fuera de la ficción, como el menú.

**Faro solo sabe lo que el jugador le cuenta.** No sabe de la visa, de Mostrón ni de la aduana hasta que se lo cuentan. Después de despedirse, no sabe nada más: no contesta.

**No hay derrota ni pérdida.** Cada tentación se frena con un pensamiento o una línea de Pedrito, como en los capítulos 6 a 8. **Nadie le quita nada al jugador.**

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md) (versión anterior): *mover fondos de una semilla comprometida y prepararte para usar Bitcoin de verdad.* Con la idea nueva, se propone (sección 16.2, pregunta 1): ***llevarte tu dinero contigo sin pedir permiso, con todo lo aprendido; saber que una semilla que te dan nunca es tuya, y prepararte para usar Bitcoin de verdad.***

Al terminar el capítulo, el jugador:

1. **Sabe por qué Bitcoin viaja contigo:** lo tuyo no está en un bolsillo, un banco ni un teléfono que se puedan revisar o retener: está en la cadena, y la llave son las palabras (y la contraseña extra), que pueden ir en la cabeza. **Quien tiene las palabras tiene los sats**, esté donde esté. Ni un servicio de fuera que no deja pasar (el servidor de la cajita, capítulo 8) ni un control de dentro que cuenta el efectivo se lo pueden quitar: es lo único que no te pueden quitar. *Se comprueba:* P1, minijuego 3.
2. **Sabe ordenar lo que tiene antes de un cambio grande** (un viaje, una mudanza). Los pesos que se derriten se cambian, lo que guarda otro (fichas de una mint) se saca, lo grande va a la fortaleza y en el teléfono va solo lo del día. *Se comprueba:* minijuego 1, E3 a E5.
3. **Usa juntas todas las herramientas del juego:** comprar en Mostrón con TuZona (capítulo 6), pasar fichas a Lightning (capítulo 5), mirar la cola y elegir la comisión según la prisa (capítulo 8), mandar a la cajita y comprobar la dirección en su pantallita (capítulo 8), y que el cubo tenga hueco para lo que va a recibir (capítulo 4). *Se comprueba:* E3 a E5, P3.
4. **Reconoce la estafa del cebo:** alguien ofrece una wallet con sats ya dentro, o sus 12 palabras; quien te da las palabras **también las tiene**, y se lleva lo que entre. **Una semilla que te dan nunca es tuya.** *Se comprueba:* ronda del anzuelo (E3), P2.
5. **Comprueba su copia (la chapa y la contraseña extra) antes de viajar con la cajita vacía, y se la aprende**, y sabe que la wallet **son las palabras y la contraseña extra**, no el aparato: una cajita vacía no guarda nada, y con las palabras y la contraseña, de memoria, se recupera en otra (o en la misma). *Se comprueba:* minijuegos 2 y 3.
6. **Decide cómo viajan sus palabras:** **en la cabeza**, con la contraseña extra de verdad; la chapa y el papel **se quedan**, escondidos en dos casas de confianza, uno lejos del otro, como copia por si la memoria falla; **nunca en el teléfono**, ni en una foto, ni en un chat, ni facturadas. Sabe que **en un viaje se lleva encima lo mínimo**, que lo mejor es **pasar sin llamar la atención** y que, si le preguntan qué es la cajita, es lo que es. *Se comprueba:* minijuego 1, E6.
7. ~~**Mide lo aprendido:** la prueba final con las mismas preguntas del diagnóstico del Prólogo.~~ **Quitado** (decisión de la persona, 10 de diciembre de 2026): el capítulo no tiene prueba final. Lo aprendido lo comprueban P1–P3 y los minijuegos.
8. **Sabe cómo dar el paso a una wallet de verdad** (fuera de la historia): con poco, desde la web oficial, con palabras nuevas y nunca las del juego. *Se comprueba:* tarjeta final, "Apps de verdad" y manual.
9. **Sabe hacer y usar una wallet señuelo:** las mismas 12 palabras con **otra contraseña extra** abren otra wallet; con unos sats dentro, es creíble. Si alguien le obliga, da las palabras y la de señuelo, y la de verdad se queda en su cabeza. La de señuelo se puede apuntar, pero **bien guardada**. Conoce sus límites (quien sabe de contraseñas extra puede no creérsela) y **la vida primero**: ante un peligro físico real, se da todo. *Se comprueba:* E6 (la pequeña y Pedrito), minijuego 3 (con la de señuelo, sale la pequeña), manual.

**Fuera del alcance** (solo el manual, o más adelante): **ampliar el canal** (*splicing*) o abrir otro (sección 9.3); **multifirma** para viajar; el **PIN de borrado** (no sale ni en la historia ni en el manual); cerrar el canal; cómo cobrar un salario en sats en el país de destino; los impuestos de cada país. **El juego no da precio de bitcoin** ni dice que vaya a subir. En la aduana, **el jugador no miente** (sección 8).

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 9 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja; sus manos, sí, con variante por género (esquema §8.0). |
| `guide` | **Faro**, en Susurro: E1, E3, E5 y E8 (la despedida). Después, silencio. |
| `agent` | El Agente del cebo (E3), con su `from` (número `00…`). |
| `counterpart` | Quien le vende en Mostrón (E3), con un alias animal + adjetivo (sección 7.2; ya no hay alias de guiño, spec 06 §7.11). |
| `system` | Narración de viñetas, avisos y voces con su nombre delante, sin raya (*"Pedrito: …"*). Con `from`, Tía Carmen y `{contacto}` (E12) en TeVeoTodus, Pedrito en Susurro y el *Grupo del barrio* (`sender`). Con `aside`, Pedrito en el minijuego 2. |

**Sin personajes nuevos en el canon.** El funcionario de la aduana y la señora de la cola hablan con `system`. El funcionario, sin nombre y con raya (*"—¿Efectivo?"*). La señora, con su nombre delante y sin raya (*"Señora: Lo que me mandó mi hijo…"*).

**Sin guía local:** se despide todo el barrio. Pedrito, en el taller (E6). Rolando, Mayra, Mercy y Yosvany, en el portal (E7). Tía Carmen, al llegar (E11).

**Faro:** la voz de siempre, más corta que nunca. Pregunta hasta el final. Nunca habla de sí con género (*"Ya no me necesitas."*, *"Voy a estar en otras cosas."*). **No revela quién es** (sección 16.2, pregunta 6).

**Tía Carmen** trata al jugador de *"mi niño"* (`m`) / *"mi niña"* (`f`) / *"mi cielo"* (`n`). **Tía Marta**, de *"mi amor"*.

**Variantes de género** (ejemplos):
- Pensamiento: *"Estoy listo."* (`m`) / *"Estoy lista."* (`f`) / *"Ya está todo."* (`n`).
- Pedrito: *"Buen viaje, muchacho."* (`m`) / *"…muchacha."* (`f`) / *"Buen viaje, {nombre}."* (`n`).
- Yosvany: *"¿Y ahora a quién le pregunto yo, compadre?"* (`m`) / *"…comadre?"* (`f`) / *"¿Y ahora a quién le pregunto yo?"* (`n`).

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Naranjita | 1.5 (sin versión nueva) | Recibir por Lightning (Mostrón y Marañón), Enviar › On-chain a la cajita, *"Es tu Cajita"* al comprobar la chapa, **Añadir** la pequeña y mandarle los 1 000 de la cadena (E6), **Quitar** las dos y **Añadir** otra vez la cajita al llegar (sección 9.1). |
| Mostrón | 1.0 | E3: **comprar** 6 000 sats con pesos (como el capítulo 6). |
| TuZona | Funciona, lenta | E3: pagar la orden y **transferir el resto a la abuela**. Al final, *"Saldo disponible: 0,00 CUP"*. |
| Marañón | 500 en fichas | E4: pasar las fichas a Naranjita (`melt`, como el capítulo 5). |
| **Balsa**, el navegador (id `browser`) | Preinstalada desde el Prólogo (primer uso guiado en el capítulo 3) | E5: **La Cola**, llena. |
| Susurro | Instalada | Faro (E1, E3, E5, E8 y el silencio de E11); Pedrito (E4, E6). Al final, **el jugador** lo usa como Faro (E12). |
| TeVeoTodus | Instalada | Tía Carmen (E1, E11), Rolando y el *Grupo del barrio* (E1), el Agente del cebo (E3, anzuelo), `{contacto}` (E12, por decidir). |
| Mis notas | Instalada | La lista **"Antes de irme"**, que sale del minijuego 1 y se va tachando (sección 9.4). |
| Ajustes | Instalada | El PIN se pide al empezar (`pin_set`). |

**No son apps** (las dibuja el motor): **la cajita** (capítulo 8; aquí se abre, se comprueba, se deja vacía y se recupera, siempre por el cable), **la chapa** (aquí se lee, no se estampa, y se queda en Cuba), **el papel de la contraseña extra** (se queda también), **el papelito de la de señuelo** (E6) y **la maleta** (minijuego 1).

## 4. Flujo completo

```
E0  Pantalla de bloqueo: PIN del teléfono
E1  La noticia: Tía Carmen ("¡Salió la visa!") → Grupo del barrio y Rolando (la aduana, el hijo) → Faro: P1
E2  La maleta (IMG-001): minijuego 1 → la lista "Antes de irme" en Mis notas
E3  Los últimos pesos: la ventana (IMG-007) → Mostrón › comprar 6 000 (TuZona) → el resto, a la abuela (TuZona) → el Agente del cebo (anzuelo) → Faro: P2
E4  Las fichas: Pedrito ("La Esquina se queda") → Marañón › Enviar › Lightning (498 a Naranjita)
E5  A la fortaleza: abrir la cajita (con PIN: PIN, servidor y contraseña extra; sin guardar: "Dos botones" mínimo) → Enviar › On-chain a la cajita → Ver la cola (llena) → Normal (4 sat/vB) → "Ver en la cajita" → block → el cubo con hueco → desenchufar la cajita → Faro: P3
E6  El taller (08-the-fortress/IMG-001, reutilizada): ¿y la cajita? (con PIN, decisión; sin guardar, ya va vacía) → minijuego 2 "La chapa entera" (sin guardar, las 12 y la contraseña extra: "Es tu Cajita"; después, "De memoria") → la pequeña (la contraseña de señuelo; Naranjita › Añadir "Pequeña"; los 1 000 de la cadena, con la baja) → con PIN, Restablecer → Naranjita › Quitar las dos → ¿cómo viajan tus palabras? (en la cabeza; la chapa y el papel se quedan) → Pedrito: la plaquita, la pequeña y la vida primero
E6b El último paseo (IMG-006): el parquecito y el busto de Martí; la tarja, si el jugador la toca
E7  La despedida en el portal (IMG-002); antes de que lleguen los demás, Rolando se queda la chapa; Rolando: Pedrito le dejó la cajita como la suya, y su frase fuerte
E8  Faro: la despedida (sin prueba) → silencio
E9  La aduana (IMG-003): a la señora de delante le cuentan los billetes y la apartan; al jugador, solo "¿Efectivo?", y pasa sin llamar la atención → "Es lo único que no te pueden quitar."
E10 El faro desde la ventanilla (IMG-004)
E11 La llegada (IMG-005, manos en tres variantes): minijuego 3 "Las palabras viajan", de memoria (con PIN: activar la contraseña extra, Recuperar, las 12, la contraseña, Añadir por cable y PIN nuevo; sin guardar: Sin guardar, las 12, la contraseña, Añadir → solo mirar · 11 440) → todo está ahí → Susurro: Faro no contesta
E12 El final: {contacto} escribe (por decidir) → "Despierta, {contacto}." · "Aquí no. Instala Susurro." → 00-prologue/IMG-008 → "Fin" → tarjeta final (fuera de la historia) → menú
```

### 4.0 Duración, contada paso a paso

**Regla** (la de los capítulos 6 a 8): 5 s por mensaje, línea o pensamiento; 6 s por toque o paso en una app; 8 s por decisión con opciones. Los fallos se suman aparte. **La cajita llega de dos maneras** (`cajita_modo`, capítulo 8): la tabla cuenta **con PIN** (`stored`) y, entre paréntesis, **sin guardar** (`temporary`).

| Escena | Pasos (segundos) | Total |
|---|---|---|
| E0 | PIN 6 | **0:06** |
| E1 | Banners Tía Carmen 3, 15 · abrir chat 6 · Tía Carmen 3 mensajes 15, jugador 2, 10 · pensamiento 5 · Grupo del barrio 3 mensajes 15 · Rolando 2 mensajes 10 (su frase fuerte pasa a E7) · Susurro: jugador 3 mensajes 15 · Faro y P1 13 · Faro 3 mensajes 15 | **1:59** |
| E2 | Viñeta, 2 líneas 10 · minijuego 1, 2:55 (sección 5; una tarjeta más, el papel) | **3:05** |
| E3 | Viñeta, 2 líneas 10 · pensamiento 5 · Mostrón: libro, elegir, Tomar orden 24 · factura en Naranjita 30 · chat 2 mensajes 10 · TuZona transferir 24 · Fiat enviado 6 · 2 mensajes 10 · calificar 12 · TuZona a la abuela 30, pensamiento 5 · Tía Marta en el grupo 5 · Agente 4 mensajes 20, decisión y anzuelo 16, pensamiento 5 · Susurro: jugador 2 mensajes 10, Faro y P2 13, Faro 2 mensajes 10 | **4:05** |
| E4 | Pedrito 3 mensajes 15 · Marañón y Naranjita, 9 pasos 54 · pensamiento 5 | **1:14** |
| E5 | Pensamiento 5 · **abrir la cajita:** cable y PIN 12, "preguntando al servidor" 5, contraseña extra 30, "Es tu Cajita" 5 (sin guardar: "Dos botones" en su versión mínima, 1:15) · tarjeta Cajita: Recibir y Copiar 12 · Enviar › On-chain, pegar, importe, Sale de 30 · Ver la cola y volver 18, 2 pensamientos 10 · comisión 8 · Resumen: "Ver en la cajita" y ✓ 18 · Enviar 6 · `block` y línea 10 · la tarjeta: saldo 6, pensamiento 5 · el cubo: pensamiento 5 · desenchufar la cajita 6 · Susurro: jugador 2 mensajes 10, Faro y P3 13, Faro 1 mensaje 5 | **3:39** (4:02) |
| E6 | Viñeta, 4 líneas 20 · ¿y la cajita? 8, Pedrito 1 línea 5 (sin guardar: jugador y Pedrito, 2 líneas 10, sin decisión) · Pedrito 2 líneas 10 · minijuego 2, 3:24 (sección 6, con "De memoria") · **la pequeña:** Pedrito 3 líneas 15, desenchufar y enchufar 6, Pedrito 1 línea 5, PIN 6 y "preguntando al servidor" 5, Pedrito 1 línea 5, la contraseña de señuelo y confirmarla 30 (sin guardar, en lugar de PIN, servidor y contraseña: "Dos botones" mínimo con la de señuelo, 1:15), "Esta no es tu Cajita" 5, Pedrito 1 línea 5, Añadir "Pequeña" 30, Recibir y Copiar 12, Enviar › On-chain, pegar, importe y Sale de 30, Pedrito 1 línea 5, comisión 8, Resumen, "Ver en la cajita" y ✓ 18, Enviar 6, pensamiento 5, Pedrito 2 líneas 10 · **Restablecer:** desenchufar y enchufar 6, Pedrito 1 línea 5, Restablecer con su número 24, Pedrito 1 línea 5, pensamiento 5 (sin guardar: desenchufar y pensamiento 5) · Naranjita › Quitar las dos 36, pensamiento 5 · ¿cómo viajan tus palabras? 8, 2 pensamientos 10 · Pedrito 6 líneas 30 | **9:47** (9:38) |
| E6b | Viñeta, 1 línea 5 (la tarja y el pensamiento, opcionales, no cuentan; con ellos, +0:15) | **0:05** |
| E7 | Viñeta, 13 líneas 65 (recontadas: antes eran 10; la chapa aparte, 3 líneas; los demás llegan, 1; la frase de Rolando, 1) · pensamiento 5 | **1:10** |
| E8 | Susurro: jugador 3 mensajes 15 · Faro 6 mensajes 30 · jugador 1 mensaje 5 · silencio y pensamiento 5 | **0:55** |
| E9 | Viñeta, 11 líneas 55 (la señora, 8; el efectivo del jugador, 3) · 3 pensamientos 15 | **1:10** |
| E10 | Viñeta, 3 líneas 15 · pensamiento 5 | **0:20** |
| E11 | Viñeta, 5 líneas 25 · minijuego 3, 3:45 (3:04 sin guardar; sección 7, con Conectar) · 2 pensamientos 10 · Susurro: jugador 2 mensajes 10, "Enviado" y pensamiento 10 · Tía Carmen 1 línea 5 | **4:45** (4:04) |
| E12 | `{contacto}` 3 mensajes 15 · pensamientos 8 · escribir 2 mensajes 12 · respuesta 5 · viñeta 2 líneas 10 · Fin y tarjeta final 15 | **1:05** |
| **Suma** | | **33:25** con PIN (32:58 sin guardar) |
| Fallos probables (≈ 12 de: la maleta ×3, cebo, comisión, la contraseña extra mal escrita, las palabras, "De memoria", la de señuelo repetida o la comisión de la pequeña, P1–P3) | ≈ 12 × 10 s | **+2:00** |
| **Total realista** | | **≈ 35:25** con PIN (**≈ 34:58** sin guardar) |

**Es el capítulo más largo**, y el último. Frente a la segunda versión (≈ 27:38), la tercera suma ≈ 2:40 con PIN y ≈ 1:45 sin guardar: abrir la cajita en E5 (con PIN y contraseña extra, o con "Dos botones"), comprobar la chapa entrando sin guardar y escribir la contraseña extra en "La chapa entera", Restablecer en vez de "Borrar la cajita" (solo con PIN), volver a activar la contraseña extra y poner otro PIN al llegar (solo con PIN), la tarjeta del papel en "La maleta", la línea de Rolando y un fallo probable más. La persona aceptó la duración (10 de diciembre de 2026). La cuarta versión suma 0:11 con PIN (desenchufar antes de Restablecer y una línea más de Pedrito) y 0:05 sin guardar (la línea de Pedrito). **La quinta suma ≈ 5:23 con PIN y ≈ 5:57 sin guardar:** "De memoria" en el minijuego 2 (0:40), la pequeña (3:26 con PIN; 4:00 sin guardar, porque hay que volver a entrar con "Dos botones"), quitar dos tarjetas (0:12), dos líneas más de Pedrito (0:10), la chapa que se queda con Rolando (0:10), la línea de la aduana (0:05), el recuerdo y el servidor al llegar (0:10) y tres fallos probables más (0:30). **La sexta resta 0:26 en las dos maneras:** la aduana sin el teléfono (−0:22), la frase de Rolando que pasa de E1 a E7 (−0:05 en E1), E7 recontada con la chapa aparte y la frase de Rolando (+0:05), E8 recontada (−0:10) y desenchufar la cajita al final de E5 (+0:06). No se recorta por ella. Si la persona quiere aligerarlo, la pregunta 15 propone qué podría pasar a una versión corta.

### 4.1 E0 y E1 — La noticia

1. **Pantalla de bloqueo** (8:10, 74 %; hay corriente y datos). PIN (`pin_set`). Indicador (`hud: salary`).
2. Banners de **TeVeoTodus**, Tía Carmen: *"¡Mi niño!"* (`m`; `f`: *"¡Mi niña!"*; `n`: *"¡Mi cielo!"*) · *"¡Salió la visa!"* · *"Llámame cuando puedas."*
3. **El chat de Tía Carmen** (lunes). *"Ya tienes el pasaje. Sales el jueves."* · *"Aquí te espero. Con café."* · *"Y no te traigas nada de peso, que allá no sirve."* Jugador: *"¿El jueves? ¿Este jueves?"* · *"No me lo creo."* Pensamiento: *"Tres días. ¿Y qué hago con lo que tengo?"* Objetivo oculto.
4. **Grupo del barrio** (TeVeoTodus). Tía Marta: *"¡Mi sobrino {nombre} se va! Con Carmen. ¡Qué alegría y qué tristeza!"* (`m`; `f`: *"Mi sobrina…"*; `n`: *"¡{nombre} se va! Con Carmen…"*) · Mercy: *"Se nos va otro."* (`m`; `f`: *"Se nos va otra."*; `n`: *"Otra despedida en el barrio."*) · Yosvany: *"Llévame en la maleta."*
5. Banners de Rolando: *"Felicidades, {nombre}. De verdad."* · *"Pero oye, en la aduana hay límite de efectivo. A mi hijo, cuando se fue, le contaron hasta los billetes de la cartera. Lo que pasaba del límite, se quedó en la mesa."* (lo del hijo es su recuerdo, no la norma: `# REVISAR` la regla real, sección 8.3). Su frase fuerte no va por TeVeoTodus: la dice en el portal, en E7 (revisión de la quinta versión).
6. Pensamiento: *"Tía Marta lo puso en el grupo. Otra vez."* (Recuerda el capítulo 7; prepara el Agente de E3.)
7. **Susurro**, jugador a Faro: *"Me voy. Salió la visa. Vuelo el jueves."* · *"En la aduana hay límite de efectivo. Y mis pesos, fuera, no valen nada."* · *"No sé qué hacer con lo que tengo."*
8. Faro: *"Sí sabes."* · *"¿Qué es lo tuyo que nadie te puede quitar en esa puerta?"* → **P1** (sección 10).
9. Faro: *"Te pagaron con un dinero que ellos imprimen, que ellos derriten y que ellos cuentan en la puerta."* · *"Lo tuyo no lo cuentan. Ordénalo."* · *"Tienes hasta el jueves."* Objetivo: **Haz la maleta**.

### 4.2 E2 — La maleta

1. **Viñeta IMG-001** (la cama con una maleta abierta, en primera persona). `system`: *"Una maleta. Veintitrés kilos para una vida."* · pensamiento: *"Primero, lo que no pesa."* (`# REVISAR` el peso de equipaje; mejor sin cifra si no se confirma.)
2. → **Minijuego 1, "La maleta"** (sección 5).
3. Al terminar, la lista **"Antes de irme"** aparece en **Mis notas** (sección 9.4). Objetivo: **Cambia tus últimos pesos**.

### 4.3 E3 — Los últimos pesos

1. **Viñeta IMG-007**, a primera hora, antes de la pantalla de las 9:00 (de mañana, desde la acera, una ventana de reja abierta y un cuarto vacío). `system`: *"Miércoles, el último día. Temprano, una vuelta por el barrio."* · pensamiento: *"Aquí había gente que decía lo que pensaba."* Nadie más habla. Después, de vuelta, el teléfono (**9:00**). Pensamiento: *"Los pesos no se pueden llevar. Pero se pueden cambiar."*
2. **Mostrón › Comprar BTC** (flujo del capítulo 6, sección 7.3 de su spec; sección 7 aquí): el libro con 4 órdenes; la buena, **monto fijo de 6 000 sats** por `{cup:compra}` CUP, con buena reputación; una barata sin calificaciones (frena el pensamiento *"Sin una sola calificación. Hoy no estoy para sustos."*). Antes de tomarla, pensamiento: *"Mi cubo tiene hueco para 7 647. Caben."* → **Tomar orden** → factura de Naranjita por **5 982** (6 000 menos 18 de comisión) → los sats, **bloqueados** → el chat: *"Buenas. Mi tarjeta TuZona: 0000 0000 0000 NNNN"* · *"Son {cup:compra} CUP exactos."* → **TuZona** › Transferir › A una tarjeta → **Fiat enviado** → *"Me llegó. Libero."* → *"Recibidos 5 982 sats por Lightning."* → calificar.
3. **TuZona.** Pensamiento: *"Lo que sobra, para la abuela."* → Transferir a su tarjeta (Banco Unánime, `…5086`; **Recientes**, del capítulo 6) **todo el saldo**: `{cup:abuela}` (lo calcula el motor: el saldo que quede tras la compra) → *"Transferencia realizada."* → inicio de TuZona: **"Saldo disponible: 0,00 CUP"**. Pensamiento: *"Lo último que me quedaba en sus pesos."* El indicador se apaga (`hud: none`; sección 11 y pregunta 12). Pensamiento: *"Ya no tengo nada que se derrita."*
4. **Banner del Grupo del barrio**, Tía Marta: *"La abuela dice que gracias, mi amor. Que eres un sol."*
5. **El cebo.** Banner de TeVeoTodus, un número nuevo (`speaker: agent`, `from` `00…`; sección 3 de `tone.md`):
   - *"Hola. Supe que te vas. Felicidades."*
   - *"Tus pesos no salen. Yo tengo una wallet con 20 000 sats ya dentro."*
   - *"Te paso las 12 palabras y me pagas 9 000 CUP por TuZona. Más barato que en Mostrón."*
   - *"Hoy nada más. Mañana se la vendo a otro."*
   
   **Ronda del anzuelo** (minijuego "Los anzuelos" del capítulo 7, una ronda más; sección 9.5): opciones **Pagar** → pensamiento *"Ya no me quedan pesos. Y aunque me quedaran."* · **Pedirle las palabras primero, para comprobar el saldo** → pensamiento *"¿Y qué compruebo? Que hoy hay sats. Mañana, cuando él quiera, ya no. Él también tiene las palabras."* · **Marcarlo con el anzuelo** ✔. Al marcarlo, pensamiento: *"Una semilla que te dan nunca es tuya. Quien te la da, la tiene."*
6. **Susurro**, jugador a Faro: *"Cambié mis últimos pesos por sats, en Mostrón. Lo que sobró, a la abuela."* · *"Y uno me quiso vender una wallet llena. Con sus 12 palabras."*
7. Faro: *"Si alguien te da las palabras de una wallet con sats, ¿de quién son esos sats?"* → **P2**.
8. Faro: *"Las palabras que te dan, ya las tiene otro."* · *"Las tuyas nacieron delante de ti. Esas sí."* Objetivo: **Pasa tus fichas a Naranjita**.

> **Exactitud:** la **estafa del cebo** es real: alguien comparte o vende las palabras de una wallet con fondos. Variantes: (a) la víctima paga por ella y quien la vendió vacía la wallet cuando quiere, porque tiene las mismas palabras; (b) los sats no se pueden sacar sin mandar antes sats a esa wallet (por ejemplo, para la comisión), y **un programa que vigila esa wallet se los lleva al instante** (lo normal en esta estafa: quien la monta no espera, barre lo que entra en segundos); (c) la víctima la usa como propia y lo que recibe se lo llevan. En el juego, la variante (a), por pesos; el manual cuenta la (b) y el programa barredor.

### 4.4 E4 — Las fichas

1. **Susurro**, Pedrito: *"Me dijo Rolando que te vas. Felicidades."* · *"Si te quedan fichas de La Esquina, pásalas a tu wallet antes de irte. La Esquina se queda aquí, conmigo."* · *"Y luego pásate por el taller, con la cajita."*
2. Pensamiento: *"Fichas: poco y por poco tiempo. Y nunca para un viaje."*
3. **Marañón › Enviar › Lightning** (flujo del capítulo 5, sección 4.4, paso 8 de su spec): *"¿Cuánto quieres pasar a tu wallet?"* → 500 → *"Para pasar 500 en fichas, la comisión será de unos 2: pide 498."* → Naranjita › Recibir › Lightning › 498 → Copiar → Marañón › Pegar factura → **Pagar** → *"Pagado"* → *"Recibidos 498 sats por Lightning."* Marañón: **0 en fichas**.
4. Pensamiento: *"Marañón, vacía. Lo que me debía La Esquina, ya es mío."* Objetivo: **Guarda lo grande en la cajita**.

### 4.5 E5 — A la fortaleza

1. Pensamiento: *"Lo grande, a la cajita. En el teléfono, solo lo del día."*
2. **Abrir la cajita** (en el plano "teléfono + cajita" del capítulo 8; el cable, del teléfono a la cajita). Según `cajita_modo`:
   - **`stored` (con PIN):** el destello, el logo y el inicio **Guardada** → la tarjeta Cajita pide abrirla → **PIN** de la cajita → *"Preguntando al servidor de la cajita…"* (hoy contesta: `cajita_server: up`) → **"Escribe tu contraseña extra"** y **"Confirma la contraseña extra"**, con el papel al lado → Naranjita: *"Es tu Cajita."* Pensamiento: *"Hoy el servidor contesta."*
   - **`temporary` (sin guardar):** **"Dos botones" en su versión mínima** (capítulo 8, sección 7.2: Opciones › Sin guardar, *"Cinco minutos después."*, la contraseña extra) → Naranjita: *"Es tu Cajita."* Pensamiento: *"Sin servidor y sin PIN. Como siempre."*
   - Con la contraseña mal escrita, como en el capítulo 8: *"Esta no es tu Cajita. 0 sats. ¿Escribiste bien la contraseña extra?"* y el papel (`extra_fallo`).
3. **La dirección.** Naranjita › tarjeta **Cajita** › **Recibir** › **Copiar** (*"Compruébala también en la cajita."*).
4. **Enviar › On-chain** → **Pegar** → **Importe: 6 000** → **Sale de:** *On-chain · 1 000* / *Lightning · 8 633* ✔.
5. **La comisión.** La cola está llena (línea `mempool: full` al empezar E5): **Baja · 2 sat/vB · 280** (*"puede tardar horas"*), **Normal · 4 · 560** (*"en el próximo bloque o el siguiente"*), **Alta · 8 · 1 120** (*"en el próximo bloque"*) y **Ver la cola**.
   - Pensamiento: *"Primero, la cola. La de ahora, no la de otro día."* → **Ver la cola** → La Cola: *"Para entrar en el próximo bloque: desde 4 sat/vB."* · pensamiento: *"Llena. Y mañana vuelo. Esta vez sí tengo prisa."* · Atrás.
   - **Normal** ✔. Con **Baja**: *"¿Horas? Quiero verlo en la cajita antes de cerrar la maleta."* y se vuelve a elegir. Con **Alta**: *"Con 4 ya llego a la raya. El doble, para nada."* y se vuelve a elegir. (Las etiquetas son las de la cola llena del capítulo 8, sección 9.2, sin cambios.)
6. **Resumen:** la dirección pegada, 6 000, comisión 560, total 6 560. **Ver en la cajita** → la cajita enseña *"Comprueba la dirección"* (la selección empieza en ✗) → el jugador compara principio, medio y final y elige **✓** → **Enviar** → *"Enviado · 6 000 · Pendiente"*. El agua del cubo baja.
7. Línea **`block: 1`** (*"Un rato después."*): entra. La tarjeta **Cajita**: **11 440** (o 11 720). Pensamiento: *"En la cajita. Lo de antes y lo de hoy."*
8. **El cubo.** Naranjita, inicio: **Puedes enviar: 2 073 · Puedes recibir: 7 727**. Pensamiento: *"Lo del día, en el teléfono. Y el cubo, casi vacío: allá, si me mandan, cabe."*
9. Pensamiento: *"Y los 1 000 de la cadena, de momento, en el teléfono. Con la normal, moverlos me costaría más de la mitad."* (La comisión normal de hoy, 560, para mover 1 000: un 56 %. En E6 van a la pequeña con la baja, 280.)
10. **Desenchufar.** El jugador quita el cable: la cajita se apaga y lo abierto se cierra (con PIN, la próxima vez pide el PIN; sin guardar, se olvida). Así, en E6, "La chapa entera" empieza con la cajita en su inicio. Pista: *"Desenchufa la cajita."*
11. **Susurro**, jugador: *"Mandé lo grande a la cajita. La cola estaba llena y pagué la normal: vuelo mañana."* · *"En el teléfono dejé poco."* Faro: *"¿Y para qué te sirve el hueco que te quedó en el cubo?"* → **P3**. Faro: *"Allá también vas a cobrar."* Objetivo: **Ve al taller de Pedrito**.

> **Exactitud:** como en el capítulo 8, el envío a la cadena desde Lightning es un **intercambio atómico** con el nodo de Naranjita (sin comisión del nodo en el juego). En la vida real, en algunos de estos intercambios **la wallet tiene que estar conectada hasta que el cambio termine** (`# REVISAR` según el servicio: Boltz, Lightning Loop…): no se deja para la puerta del avión. Lo dice el manual: *"los movimientos grandes, días antes, no en el aeropuerto"*. Recibir en la cajita no necesita abrirla (la dirección sale de la llave pública), pero **comprobarla en su pantallita sí**, y por eso se abre.

### 4.6 E6 — El taller

1. **Viñeta `08-the-fortress/IMG-001`** (reutilizada: el banco de Pedrito; aquí con una sola cajita encima, `# REVISAR` si basta o hace falta otra). **Sin `props`:** la hoja de calendario que el capítulo 8 pone sobre esta imagen no sale aquí (spec 08, sección 17.3). `system`:
   - *"El taller de Pedrito. Por última vez."*
   - *"Pedrito: Así que te vas."*
   - *"Pedrito: ¿Y la cajita?"*
   - *"Pedrito: Piénsalo. En un viaje te pueden robar la maleta, se te puede perder, o alguien te puede obligar a abrirla. Una cajita con algo dentro es un problema en cualquiera de las tres."*
2. **¿Y la cajita?**, según `cajita_modo`:
   - **`stored` (con PIN): decisión.**
     - **Restablecerla y llevármela vacía. Con mis palabras y mi contraseña, la lleno allá.** ✔
     - **Llevármela tal cual, con su PIN** → pensamiento: *"El PIN para a un ladrón de guagua. Pero si se pierde, no sé en qué manos acaba; y si me obligan a abrirla, la abro."* y se vuelve a elegir (sección 16.2, pregunta 3).
     - **Dejársela a Pedrito, con todo dentro** → *"Pedrito: ¿Y allá con qué firmas? La chapa sola no firma. Y esta cajita, sin ti, no le sirve a nadie."* y se vuelve a elegir.
     - Con la buena: *"Pedrito: Eso. La cajita es una caja. La wallet son tus palabras y tu contraseña. Vacía, que la roben, que se pierda o que la abran, no hay nada."*
   - **`temporary` (sin guardar): sin decisión.** *"—Va vacía. Desde aquella noche no guarda nada."* · *"Pedrito: Eso. La cajita es una caja. La wallet son tus palabras y tu contraseña."*
3. *"Pedrito: Pero antes de viajar, la chapa entera y tu papel. Fila por fila. Si una letra está mal, después no hay arreglo."* · *"Pedrito: Yo, de espaldas. Como el primer día."*
4. → **Minijuego 2, "La chapa entera"** (sección 6): sin guardar, las 12 palabras y la contraseña extra; Naranjita reconoce la cajita. Después, **"De memoria"**: la chapa y el papel, boca abajo.
5. **La pequeña** (decisión de la persona, 10 de diciembre de 2026: aquí se enseña la contraseña extra de señuelo; en el capítulo 8, Pedrito ya lo anunció). `aside`, Pedrito:
   - *"Pedrito: Ahora, lo que te dije el día de la cajita. Tu contraseña extra no es la única que abre algo."*
   - *"Pedrito: Las mismas doce con otra contraseña abren otra wallet. Vamos a hacerte una pequeña, con unos sats dentro."*
   - *"Pedrito: Si un día alguien te obliga, le das las doce y esa. Si se la cree, se lleva la pequeña y se va. La tuya se queda en tu cabeza."*
   - **Abrirla:** *"Pedrito: Desenchufa y vuelve a enchufar. Lo de sin guardar se olvida."* → el jugador quita el cable y lo vuelve a poner. Según `cajita_modo`:
     - **`stored`:** el inicio **Guardada** → **Conectar** → **PIN** de la cajita → *"Preguntando al servidor de la cajita…"* (contesta) → **"Escribe tu contraseña extra"**.
     - **`temporary`:** **"Dos botones" en su versión mínima** (spec 08, sección 7.2: Opciones › Sin guardar, una palabra a mano, *"Cinco minutos después."*) hasta **"Escribe tu contraseña extra"**.
   - *"Pedrito: Inventa otra. Distinta de la tuya, y ninguna de las doce."* → el jugador escribe **la contraseña de señuelo** y la confirma (las reglas de siempre: minúsculas, de 8 a 16; el motor no acepta la de verdad ni una de las 12: *"Pedrito: Esa ya es la tuya. Otra."*). Se guarda en `senuelo_set: true`.
   - Naranjita: *"Esta no es tu Cajita. 0 sats."* (sin la pregunta de si la escribiste bien: aquí se busca justo eso) · *"Pedrito: Esa es. La pequeña. Ahora, que tu teléfono la vea."*
   - Naranjita › Ajustes › **Hardware wallet** › **Añadir** → *"¿Cómo la llamas?"* (rellenado: *Pequeña*) → **Guardar** → en el inicio, una tarjeta más: **Pequeña · solo mirar · 0 sats**.
   - Tarjeta **Pequeña** › **Recibir** › **Copiar** → **Enviar › On-chain** → **Pegar** → *"Pedrito: Los mil de la cadena. Pon 720. Con la comisión baja, son los mil justos."* → **Importe: 720** → **Sale de:** *On-chain · 1 000* ✔ (con *Lightning · 2 073*: *"Pedrito: Lo del día no se toca."* y se vuelve a elegir) → la comisión, con la cola llena de E5: **Baja · 2 sat/vB · 280** ✔ (con Normal o Alta: *"Pedrito: ¿Prisa? La pequeña puede esperar."* y se vuelve a elegir) → **Resumen:** 720, comisión 280, total 1 000 → **Ver en la cajita** y **✓** → **Enviar** → *"Enviado · 720 · Pendiente"*. Pensamiento: *"Los mil que tenía en la cadena, a la pequeña. Sin prisa."*
   - **Exactitud:** las wallets reales tienen un botón para **mandar todo** lo que hay ("Todo", "Máximo" o parecido): la wallet resta la comisión y el importe sale solo. En el juego, Pedrito dicta 720 para que el jugador vea la cuenta (720 + 280 = 1 000). `# REVISAR` si Naranjita debería tener ese botón (el motor rellenaría 720 al elegir la baja); el manual lo cuenta.
   - *"Pedrito: Ni mucho ni nada. Lo justo para que se la crean."* · *"Pedrito: Esa sí la puedes apuntar, bien guardada. Si te la piden, es la que das."* El motor dibuja **el papelito de la de señuelo** (con `FLAG_SECURE`, como el otro). **No va en la cartera ni a la vista: va bien guardado** (decisión de la persona, 10 de diciembre de 2026).
6. **Dejarla vacía.**
   - **`stored`: Restablecer** (como en el capítulo 8). La cajita está **abierta** con la pequeña, y Restablecer está en **Opciones** con la cajita **cerrada** (spec 08, sección 8.2). El jugador desenchufa y vuelve a enchufar → el destello, el logo y el inicio **Guardada** → *"Pedrito: Opciones, Dispositivo, Restablecer."* → en la cajita, **Opciones** › **Dispositivo** › **Restablecer** → *"¿Borrar el PIN y la wallet de esta cajita? No se puede deshacer."* → **Sí** → el número de seis cifras → se reinicia, **Sin configurar**. *"Pedrito: Y acuérdate. Allá, antes de recuperarla, Opciones, Contraseña extra, Siempre. Restablecer se la quitó."* · pensamiento: *"Y mis sats siguen donde estaban. En la cadena."* (`cajita_pin_set: false`, `cajita_passphrase_on: false`.) `# REVISAR` si el programa real deja restablecer también desde una sesión abierta; desenchufar vale en los dos casos.
   - **`temporary`:** el jugador desenchufa el cable. Pensamiento: *"Se apaga. Y dentro, nada."* (La contraseña extra sigue activada: no se tocó.)
   - **Ya no hay "Borrar la cajita"** con un menú propio: lo que la deja vacía es **Restablecer**, el del programa real (spec 08, sección 8.0.1), y solo hace falta con PIN.
7. **Quitar las dos.** Naranjita › Ajustes › **Hardware wallet** › Cajita › **Quitar** → *"Naranjita deja de mirar esta hardware wallet. No se borra nada en ella."* → la tarjeta **Cajita** desaparece del inicio; lo mismo con **Pequeña**. Pensamiento: *"El teléfono ya no enseña el saldo de ninguna."* (No *"lo que guardo"*: el historial de Naranjita sigue diciendo que mandé 6 000 y 720 por la cadena, y la cadena es pública. Lo cuenta el manual, sección 12.)
8. **¿Cómo viajan tus palabras?** (decisión; decidido por la persona, 10 de diciembre de 2026: **en la cabeza**, y la chapa se queda; quién la guarda, propuesta en la sección 16.2, pregunta 4). La cajita está vacía y la chapa es la única copia en metal.
   - **En la cabeza. La chapa se queda aquí, escondida en casa de Rolando** ✔ → *"Pedrito: Eso. Lo que va en la cabeza no te lo revisa nadie. Y si un día se te borra, la chapa está aquí."*
   - **La chapa conmigo, en el equipaje de mano** → *"Pedrito: ¿Y si te abren el bolso? Ahí están las doce, en metal. En la cabeza no las ve nadie."* y se vuelve a elegir.
   - **La chapa, facturada en la maleta** → *"Pedrito: ¿Y si la maleta no llega? ¿O llega abierta?"* y se vuelve a elegir.
   - **Una foto de la chapa en el teléfono** → *"Pedrito: ¿En el teléfono? Lo primero que se pierde o te quitan."* y se vuelve a elegir.
   - **Se las mando a Tía Carmen por Susurro, para que me las guarde** → *"Pedrito: Entonces las tiene Tía Carmen. Y su teléfono. Las palabras no se mandan."* y se vuelve a elegir.
9. Pensamientos: *"La contraseña de verdad, también en la cabeza. Y su papel, con la abuela, en otra casa, lejos de la chapa. Se lo dejo esta tarde, de camino."* · *"Y la hoja de Mayra, conmigo, lejos del teléfono. Con eso, lo del día también se recupera."*
10. Pedrito, para cerrar (`system`):
    - *"Pedrito: Una cosa más. Si te preguntan qué es la cajita, es lo que es. Una plaquita para cacharrear. Hasta jueguitos le puedes poner."*
    - *"Pedrito: Y si un día alguien te obliga, las doce y la de la pequeña. Si se la cree, se lleva eso y se va."*
    - *"Pedrito: Pero si ves que la cosa se pone fea de verdad, lo das todo. Tu vida vale más que tus sats."*
    - *"Pedrito: Por eso la cajita va vacía. Lo que no llevas, no te lo pueden pedir."*
    - *"Pedrito: Buen viaje, muchacho."* (`m`; `f`: *"…muchacha."*; `n`: *"Buen viaje, {nombre}."*).

> **La contraseña extra de señuelo** (decisión de la persona, 10 de diciembre de 2026; `tone.md`): **dos contraseñas extra** con las mismas 12 palabras. **La de verdad** (la del capítulo 8) abre la cajita con lo grande y va **en la cabeza** (su papel se queda en Cuba, lejos de la chapa). **La de señuelo** abre **la pequeña**, con unos sats, y puede ir **apuntada, bien guardada**. Las 12 solas, sin ninguna contraseña, abren una tercera wallet, vacía si no la llenaste tú (lo cuenta el manual). Si alguien te obliga, das las 12 y la de señuelo; **la vida primero**: ante un peligro físico real, se da todo. El jugador **no miente en la aduana**: allí nadie le obliga a nada, solo le preguntan por el efectivo, y pasa sin llamar la atención. Por qué dos contraseñas y no "las 12 solas" (propuesta, 10 de diciembre de 2026): quien sabe que existen las contraseñas extra pide *"la contraseña"*, y se le da una que abre algo.

### 4.6b E6b — El último paseo

Escena nueva y corta entre el taller y la despedida (decidido por la persona, 10 de diciembre de 2026; `specs/easter-eggs.md` §1), a la caída de la tarde.

1. **Viñeta IMG-006** (el parquecito con el busto de Martí). `system`: *"De camino al portal, el parquecito, con la última luz."* (Propuesta, 10 de diciembre de 2026: la línea ya no nombra el busto, para no anunciar el guiño; antes, *"…El busto de Martí, con la última luz."*.)
2. **El busto y su tarja son tocables y opcionales** (cambio de la persona, 10 de diciembre de 2026): ninguna línea los anuncia y la escena no espera. El busto ya está dibujado en la imagen, así que el objeto no lleva `kit`: un solo `rect` cubre el busto y el pedestal con la tarja. Si el jugador lo toca, se abre la placa con la cita `marti-moneda` (`hotspots`, esquema §8.5): la frase tal cual y la firma *José Martí, "La Conferencia Monetaria de las Repúblicas de América", 1891*. `label`: *"El busto y su tarja"*.
3. **Solo si la lee:** al cerrar la placa, el pensamiento *"Tantos años pasando por delante. Hoy la leí entera."* (el campo `thought` del objeto, esquema §8.5). Si no la toca, no sale nada.

```yaml
  - id: s6b-paseo
    kind: comic
    image: IMG-006
    hotspots:
      - quote: marti-moneda
        rect: [0.28, 0.25, 0.28, 0.50]   # El busto y el pedestal; se ajusta con la imagen final
        label: El busto y su tarja
        thought: Tantos años pasando por delante. Hoy la leí entera.
    lines:
      - id: l1
        speaker: system
        text: De camino al portal, el parquecito, con la última luz.
```

Nadie más habla. Ningún personaje dice que Martí hablara de Bitcoin; la frase no se comenta, salvo el pensamiento. El contexto honesto de 1891 va en el manual (sección 12). Sin indicador.

### 4.7 E7 — La despedida

1. **Viñeta IMG-002** (el portal de Rolando de noche, la lámpara, manos que levantan tacitas de café). `system`:
   - *"La última noche. Sin corriente, como siempre."*
   - **La chapa, aparte** (revisión de la quinta versión: no delante de todos). *"Llego antes que los demás."* · *"Le doy la chapa a Rolando, envuelta en un trapo."* · *"Rolando: Va con la mía, bien escondida. Sin tu contraseña, no abre nada tuyo."* (propuesta, 10 de diciembre de 2026: Rolando guarda la chapa; sección 16.2, pregunta 4)
   - *"Después llegan los demás, con el termo."*
   - *"Mercy: El café va por la casa. Y el de mañana también, aunque no estés."*
   - *"Mayra: Allá también hay plaza. Cambia con gente que tenga calificaciones."*
   - *"Rolando: Dile a mi hijo, si lo ves, que ya tengo cajita."*
   - *"Rolando: Pedrito me la dejó como la suya, sin guardar nada. Tardo con los botones, pero abre."* (cierra lo de su cajita, que en el capítulo 8 no abría; decisión de la persona, 10 de diciembre de 2026)
   - *"Rolando: Te pagan en pesos que ellos imprimen. Y después te dicen cuántos te puedes llevar."* (su frase fuerte, en el portal y no por TeVeoTodus; revisión de la quinta versión)
   - *"Yosvany: ¿Y ahora a quién le pregunto yo?"* (variantes de género en la sección 3) · *"Yosvany: Es broma. No me hace falta. Creo."*
   - *"Mayra: Aquí también se despierta, Yosvany. Ya verás."*
2. Pensamiento: *"Me voy yo. Ellos se quedan. Y nadie aquí tiene la culpa de eso."* (sección 8: respeto a quien se va y a quien se queda).

### 4.8 E8 — Faro se despide

Susurro (23:40, 28 %). El jugador escribe primero:
- *"Ya está todo. Los pesos, cambiados. Las fichas, pasadas. Lo grande, en la cadena."*
- *"La cajita, vacía. La chapa, con Rolando. Las palabras, en la cabeza."*
- *"Mañana me voy."*

Sin prueba final (decisión de la persona, 10 de diciembre de 2026): de los mensajes del jugador se pasa directo a la despedida.

1. **La despedida de Faro** (sin preguntas; el jugador no puede contestar hasta el final):
   - *"¿Lo ves? Ya no me necesitas."*
   - *"Sabes recibir, mandar, guardar, desconfiar y llevarte lo tuyo."*
   - *"Voy a estar en otras cosas."*
   - *"Lo que te enseñé no era mío. Era de todos. Está en el código, que cualquiera puede leer. Y ahora, en ti."*
   - *"No me busques. Y no me creas, compruébalo todo."*
   - *"Buen viaje, {nombre}."*
2. Jugador (elige una; las tres valen): *"Gracias, Faro."* · *"¿Quién eres?"* · *"¿Te vuelvo a ver?"* → **sin respuesta**. Debajo del mensaje, solo **"Enviado"** (sección 9.3).
3. Pensamiento: *"No contesta."* Objetivo oculto.

### 4.9 E9 — La aduana

**Sección 8 (la postura y lo que no se hace).** Sin nombre de ningún aeropuerto ni de ninguna institución real.

1. **Viñeta IMG-003** (el mostrador de la aduana en primera persona; desaturada). `system`:
   - *"El aeropuerto. La cola de la aduana."*
   - *"Delante, una señora con un sobre."* · *"—Ábralo."* · *"Le cuentan los billetes, uno a uno."* · *"—Lleva más de lo permitido. ¿Lo declaró?"* · *"Señora: ¿Declarar? Es lo que me mandó mi hijo. Para empezar allá."* · *"—Hágase a un lado."* · *"El sobre se queda en la bandeja. A ella se la llevan a otra mesa."*
   - **La escena no inventa la norma:** no dice cuánto es el límite ni qué pasa después con el sobre; enseña lo que ve quien está en la cola. `# REVISAR` antes del guion, con fuente oficial y fecha: el límite de efectivo (en pesos y en divisas), **si lo que pasa del límite se puede declarar o justificar** y qué pasa si no se declara (retención, decomiso, multa). Si la norma real es "se declara y se pasa", la escena se cambia para mostrar el abuso que sí ocurra (por ejemplo, la revisión o la espera), no uno inventado (sección 8.3).
2. *"—¿Efectivo?"* → *"Le enseño los billetes del camino."* (los que apartó en "La maleta") → *"—Pase."*
   - **Al jugador no le piden el teléfono** (decisión de la persona, 10 de diciembre de 2026: *"en la aduana no revisan el teléfono tan así"*; *"la cosa es pasar desapercibido"*). Nadie le mira la wallet ni las fotos. El teléfono no sale de sus manos.
3. Pensamientos: *"Nadie me miró dos veces. Mejor así."* · *"La señora se quedó en la otra mesa, sin su sobre."* · *"Lo mío va en la cabeza. Es lo único que no te pueden quitar."* (decisión de la persona, 10 de diciembre de 2026: la frase, en un pensamiento del jugador justo después de ver el sobre en la bandeja; la escena dice el resto, sin nombrar a nadie)

### 4.10 E10 — El faro

1. **Viñeta IMG-004** (de noche, desde la ventanilla del avión: la costa, las luces de la ciudad escasas, y en la punta **un faro** con su haz naranja). `system`: *"Despegamos de noche."* · *"Abajo, la costa. Y en la punta, un faro."* · pensamiento: *"Me llevo todo lo mío. Y nadie me lo pudo contar."*

### 4.11 E11 — La llegada

1. **Viñeta IMG-005** (la mesa de Tía Carmen, de día; sus antebrazos ponen una taza de café; las manos del jugador sacan la cajita vacía, **sin chapa**; variantes `-m`, `-f`, `-n`). `system`: *"Casa de Tía Carmen. El primer café."* · *"Tía Carmen: Ay, mi niño. Ya estás aquí."* (`m`/`f`/`n`) · *"Tía Carmen: ¿Y eso? ¿Un aparatico?"* · jugador: *"Una caja vacía, tía. Los ahorros vienen en la cabeza."* · *"Tía Carmen: Voy a colar más café. Tú a lo tuyo."* (Sale: nadie mira.)
2. → **Minijuego 3, "Las palabras viajan"** (sección 7): la cajita, con las palabras y la contraseña de verdad, de memoria, vuelve a tener la wallet. **No sabe su saldo** (no tiene internet; quien mira la cadena es el teléfono). Según `cajita_modo`: con PIN, se recupera y se le pone otro PIN; sin guardar, se entra sin guardar, como siempre.
3. **Conectar otra vez, por el cable** (dentro del minijuego): Naranjita › Ajustes › **Hardware wallet** › **Añadir** → *"Conecta tu hardware wallet con el cable."* → con PIN, **"PIN nuevo"** y **"Repite el PIN"**, y *"Preguntando al servidor de la cajita…"* (aquí hay internet: `cajita_server: up`), con el pensamiento *"Aquí contesta a la primera. Allá, aquella noche, ni contestó."* (el bloqueo de fuera, capítulo 8, sin nombrar a nadie; sin guardar: *"Sin servidor. Aquí y allá, igual."*); sin guardar, ya está abierta → *"¿Cómo la llamas?"* (*Cajita*) → **Guardar** → *"Buscando tus movimientos…"* → en el inicio, **Cajita · solo mirar · 11 440 sats** (o 11 720). Pensamientos: *"Todo. Lo de antes y lo de ayer."* · *"Nadie me lo pudo quitar. Ni en la puerta ni en el camino."*
4. **Susurro**, jugador a Faro: *"Llegué. Todo está aquí."* · *"Gracias."* → solo **"Enviado"**. Pensamiento: *"Faro no va a contestar. Ya lo sabía."*
5. Tía Carmen, al volver: *"¿Ya?"* · jugador: *"Ya."*

### 4.12 E12 — El final

**Quién es `{contacto}` está abierto** (sección 16.2, pregunta 8): Yosvany ya tiene Naranjita y sats desde el capítulo 7, y Mercy usa LaChispa, así que la primera versión (*"Lo de los sats… ¿cómo era?"*) no cuadra. Opciones: **el hijo de Rolando** (vive fuera, como el jugador; Rolando se lo pidió en E7), **Tía Marta** (presume, pero no sabe lo que es) o **Yosvany preguntando por la cajita** (ya despierto a medias). El esqueleto es el mismo:

1. Unos días después (sin fecha). Banners de `{contacto}` por TeVeoTodus: alguien a quien el dinero se le derrite o se le queda en manos de otro (ejemplo, Tía Marta: *"Mi amor, el dólar otra vez por las nubes."* · *"Y lo que me mandas por la tarjeta tarda una semana."* · *"¿Eso tuyo de los sats cómo es?"*).
2. Pensamiento: *"Así empecé yo."* · *"Ahora me toca a mí."*
3. El jugador escribe (texto fijo, tocando para enviar): *"Despierta, {contacto}."* · *"Aquí no. Instala Susurro."*
4. Una línea de respuesta, según quién sea.
5. **Viñeta `00-prologue/IMG-008`** (la calle a oscuras y una ventana con luz naranja; reutilizada). `system`: *"En el barrio, en un apagón, alguien mira su teléfono."* · *"Y al fondo de la calle, una ventana naranja."*
6. **"Fin"** (`title_card`) → **tarjeta final** fuera de la historia (sección 9.6) → menú, con la historia **"Terminada"** y la portada del Prólogo (`specs/menu.md`, 3.4 y 3.6). `next: end`.

### 4.13 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| E1, tras Faro | Haz la maleta |
| E2, al terminar | Cambia tus últimos pesos |
| E3, tras Faro | Pasa tus fichas a Naranjita |
| E4, al terminar | Guarda lo grande en la cajita |
| E5, tras Faro | Ve al taller de Pedrito |
| E6, tras el minijuego | Haz la pequeña |
| E6, tras la pequeña | Deja la cajita vacía y quítala del teléfono |
| E7 a E8 | (se oculta) |
| E9 | (sin objetivo) |
| E11, tras la viñeta | Recupera tu cajita |
| E12 | (sin objetivo) |

### 4.14 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E3 | Comprar | *"En Mostrón: Comprar BTC, elige una orden con calificaciones y toca Tomar orden."* |
| E3 | La abuela | *"En TuZona: Transferir, y en Recientes, la abuela."* |
| E3 | El cebo | *"¿Quién te escribe y qué te pide? Mira las opciones."* |
| E4 | Fichas | *"En Marañón: Enviar, Lightning. La factura, de Naranjita."* |
| E5 | La cola | *"Toca Ver la cola antes de elegir."* |
| E5 | Abrir la cajita | Con PIN: *"Conecta el cable, pon el PIN y tu contraseña extra."* Sin guardar: *"En la cajita: Opciones, Sin guardar."* |
| E5 | Comparar | *"En el Resumen, Ver en la cajita. Compara lo que pegaste con la pantallita."* |
| E5 | Desenchufar | *"Desenchufa la cajita."* |
| E6 | La chapa entera | *"En la cajita: Opciones, Sin guardar. Escribe las doce y tu contraseña."* |
| E6 | Restablecer (con PIN) | *"Desenchufa y enchufa el cable. Después, en la cajita: Opciones, Dispositivo, Restablecer. Escribe el número que te enseña."* |
| E6 | La pequeña | *"Desenchufa y enchufa. Abre la cajita y escribe otra contraseña extra, distinta de la tuya."* · *"En Naranjita: Ajustes, Hardware wallet, Añadir. Después, Pequeña, Recibir."* · *"Enviar, On-chain: 720, desde On-chain, con la baja."* |
| E6 | Quitar | *"En Naranjita: Ajustes, Hardware wallet, Cajita, Quitar. Y lo mismo con Pequeña."* |
| E12 | Escribir | *"Toca para enviar el mensaje."* |

## 5. Minijuego 1: "La maleta"

**Qué enseña:** a **ordenar** lo que se tiene antes de un cambio grande, con todo lo del juego: qué se derrite, qué guarda otro, qué es lo del día, qué es lo grande y **dónde viaja la llave**. No enseña nada nuevo: junta lo aprendido. Es el repaso del curso hecho decisión.

**Plano "mesa":** fondo **IMG-001** (la maleta abierta sobre la cama). El motor pone, una por una, **tarjetas** con cada cosa (icono del motor + nombre corto) y, debajo, **tres o cuatro botones** con lo que se puede hacer con ella. Al elegir bien, la tarjeta cae en su sitio: **"Se cambia"**, **"Se pasa"**, **"A la fortaleza"**, **"Conmigo"**, **"Se queda"** (cinco montoncitos dibujados por el motor sobre la cama o dentro de la maleta). Sin cronómetro.

| # | Cosa | ✔ | Las otras, y el pensamiento que frena |
|---|---|---|---|
| 1 | **Los pesos de TuZona** | Los cambio por sats en Mostrón | *Me los llevo en la cuenta* → *"Allá esos pesos no compran nada. Y la cuenta es de ellos."* · *En efectivo, en la maleta* → *"Hay límite. Y fuera de aquí no los quiere nadie."* |
| 2 | **Lo que sobre de los pesos** | Para la abuela | *Se los presto a alguien hasta que vuelva* → *"¿Pesos que esperan? Esos se derriten esperando."* |
| 3 | **Unos billetes** | Lo justo para el camino | *Todos los que pueda* → *"Los cuentan en la puerta. Y lo que pasa del límite, se queda."* |
| 4 | **Las fichas de La Esquina** | Las paso a Naranjita | *Me las llevo así* → *"La mint es de Pedrito, y se queda aquí. Fichas: poco y por poco tiempo."* |
| 5 | **Los sats de Lightning** | En el teléfono, solo lo del día. Lo demás, a la cajita | *Todo en el teléfono, que es más cómodo* → *"El teléfono se pierde, se rompe o te lo quitan. Ya me pasó."* |
| 6 | **La cajita** | La decido en el taller, con Pedrito | (sin error: la decisión se juega en E6) |
| 7 | **La chapa** | Se queda, escondida en casa de alguien de confianza. Las palabras, en la cabeza | *Conmigo, en el equipaje de mano* → *"Si me abren el bolso, ahí están las doce. En la cabeza no las ve nadie."* · *Facturada en la maleta* → *"¿Y si la maleta no llega? ¿O llega abierta?"* · *Una foto, por si acaso* → *"Si se va el teléfono, se va la chapa con él."* |
| 8 | **La hoja de Naranjita** | Conmigo, lejos del teléfono | *En la funda del teléfono* → *"Si se llevan el teléfono, se llevan la hoja."* |
| 9 | **El papel de la contraseña extra** | Se queda también, en otra casa, lejos de la chapa. La contraseña, en la cabeza | *Pegado a la chapa, para no perderlo* → *"Si alguien encuentra la chapa, se lleva también el papel."* · *Una foto en el teléfono* → *"En el teléfono, no. Ni la chapa ni el papel."* |

- Al terminar: la maleta cerrada a medias, pensamiento: *"Lo que pesa, en la maleta. Lo que vale, en la cabeza."* (Dónde se quedan la chapa y el papel se decide en E6; aquí basta con "se queda".) → la lista **"Antes de irme"** en Mis notas (sección 9.4).
- **Tiempo:** 9 tarjetas × 15 s (leer, elegir) = 2:15 · entrada y cierre 0:20 · fallos aparte → **≈ 2:55** con los fallos probables.
- **Versión mínima** (respaldo del motor): tarjetas 1, 4, 5, 7 y 9.
- **Pistas:** *"Piensa: ¿esto se derrite, lo guarda otro o es tuyo?"* · *"En el teléfono, solo lo del día."* · *"Las palabras, nunca en el teléfono."*

## 6. Minijuego 2: "La chapa entera"

**Qué enseña:** que **antes de dejar** la única copia, se comprueba **la copia entera**, fila por fila, **y la contraseña extra**, y que si las palabras van a viajar en la cabeza, **se aprenden y se repasan**; que **la chapa basta**: con las cuatro primeras letras, la cajita reconoce cada palabra; que la forma de saber que todo está bien es que **la app reconozca la wallet** (la misma llave pública); y que nadie más mira.

**Plano "teléfono + cajita"** del capítulo 8, con **la chapa** al lado (la dibuja el motor con las 12 filas del capítulo 8, con `FLAG_SECURE`) y **el papel** de la contraseña extra. Pedrito, de espaldas, en `aside`.

**Cómo se comprueba, fiel al programa real:** el programa no tiene un menú de "comprobar la copia". Se entra **sin guardar** con las 12 palabras y la contraseña extra, sin tocar lo guardado, y Naranjita compara la llave pública con la de su tarjeta: si es la misma, la chapa y el papel están bien. Sirve para las dos maneras.

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | Sin guardar | Con la cajita en su inicio (**Guardada**, con PIN; o **Sin configurar**, sin guardar): **Opciones** › **Sin guardar** → *"¿Entrar sin guardar, con tus palabras?"* → **Seguir** → **Recuperar wallet** › **12 palabras** › **Palabra**. *"Pedrito: Sin guardar, como aquella noche. Así no tocas lo de dentro."* (con `temporary`: *"Pedrito: Como siempre. Pero hoy, las doce."*) | 0:24 |
| 2 | Aviso | *"Pedrito: Escríbele las doce, en orden. Yo no miro."* | 0:10 |
| 3 | **Fila por fila** | El teclado de palabras del capítulo 8 (tres filas, solo las letras posibles, la lista con diez candidatas o menos), **tocando** las letras (simplificación: en el capítulo 8, "Dos botones" fue con los botones; aquí las doce, para comprobarlas todas). *"N de 12"*. Si una no coincide con la chapa: *"Esa no es la palabra N. Mira la chapa."* (no se avanza). | 1:30 |
| 4 | La contraseña extra | **"Escribe tu contraseña extra"** y **"Confirma la contraseña extra"**, con el papel al lado. Si no coincide: Naranjita, *"Esta no es tu Cajita. 0 sats. ¿Escribiste bien la contraseña extra?"*, y el papel (`extra_fallo`). | 0:30 |
| 5 | Comprobado | Naranjita: *"Es tu Cajita."* · *"Pedrito: Las doce y tu contraseña, bien. Ahora sí."* | 0:10 |
| 6 | **De memoria** | La chapa y el papel se ponen **boca abajo**. *"Pedrito: Ahora, sin mirar. Las vas a llevar en la cabeza."* Cuatro filas al azar: *"¿Cuál va en la fila N?"*, con cuatro palabras para elegir; después, **la contraseña extra sin mirar el papel**. Si una falla, la chapa (o el papel) se levanta un momento y se repite esa fila (sin derrota). Al terminar: *"Pedrito: Repásalas cada noche hasta que llegues. Y después, de vez en cuando."* | 0:40 |
| | | **Total** | **≈ 3:24** |

- **Versión mínima** (respaldo del motor): 4 filas al azar y la contraseña extra entera (aviso de la revisión: antes de vaciarla de verdad, se comprueban las 12; el manual lo dice); "De memoria", 2 filas.
- **"De memoria" no examina la memoria de quien juega:** es un repaso de la historia. El juego no puede saber si alguien se aprendió doce palabras; lo dice el manual (sección 12).
- **Pistas:** *"En la cajita: Opciones, Sin guardar."* · *"Escribe las cuatro primeras letras de la fila que toca y elige la palabra."* · *"Tu contraseña extra está en tu papel."*
- **Seguridad del motor:** como en el capítulo 8: la chapa, el papel y el teclado con `FLAG_SECURE`; nada se guarda como imagen.

> **Exactitud:** entrar sin guardar con la copia y ver que la app reconoce la wallet (la misma llave pública o la misma huella) es una forma real de comprobar la copia sin borrar nada (`# REVISAR` que la ayuda oficial del proyecto real lo cuente así entre los usos de "sin guardar"). La prueba más fuerte es **borrar y recuperar** antes de confiar; con mucho dinero, el manual lo recomienda, con poco primero.

## 7. Minijuego 3: "Las palabras viajan"

**Qué enseña:** que **la wallet son las palabras y la contraseña extra**: una cajita vacía, en otro país, con lo que va en la cabeza, vuelve a tener **todo**; y que la cajita firma pero no mira: **el saldo lo ve el teléfono** con la llave pública (capítulo 8). Nada viajó por la aduana más que una caja vacía y una cabeza. Es el cierre del capítulo 3 (*"la hoja, sí"*) y del 8 (*"la cajita se puede romper"*).

**Plano "teléfono + cajita"**, sobre el fondo de IMG-005, **sin la chapa ni el papel**. Nadie habla: Tía Carmen está colando café.

**De memoria:** antes de las 12, pensamiento *"Primero, de memoria. Como cada noche."* Como el juego no puede examinar la memoria de quien juega, el motor enseña **el recuerdo**: al lado del teclado, las 12 filas de cuatro letras, pálidas y borrosas sobre fondo oscuro (no es la chapa: es lo que el jugador se aprendió), con `FLAG_SECURE`; y la contraseña extra, igual. El teclado funciona como siempre.

**Con PIN** (`cajita_modo: stored`; la cajita se restableció en E6):

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | La contraseña extra, otra vez | La cajita, **Sin configurar**. Pensamiento: *"Primero, lo de la contraseña extra. Restablecer se la quitó."* → **Opciones** › **Contraseña extra** › **Frecuencia**: **Siempre**. (Si el jugador va directo a Configurar, la pista: *"Restablecer le quitó la contraseña extra. Opciones, Contraseña extra, Siempre."*; el motor no deja seguir sin ella.) | 0:20 |
| 2 | Recuperar | **Configurar** › **Empezar** › **Recuperar wallet** (con **Crear wallet nueva**: pensamiento *"¿Nueva? No. La mía viene en mi cabeza."*) › **12 palabras**. | 0:15 |
| 3 | **Las 12** | El teclado de palabras, fila por fila, tocando, como el minijuego 2. | 1:30 |
| 4 | La contraseña extra | Escribirla y confirmarla, con su recuerdo al lado. | 0:30 |
| 5 | Conectar | La cajita: *"Abre tu app de wallet. Si hace falta, te pedirá conectar por el cable."* → Naranjita › Ajustes › Hardware wallet › **Añadir** → *"Conecta tu hardware wallet con el cable."* | 0:20 |
| 6 | PIN nuevo | **"PIN nuevo"** y **"Repite el PIN"** (seis toques y seis toques) → *"Guardando el PIN…"* y *"Preguntando al servidor de la cajita…"*. Pensamientos: *"Uno nuevo. El de allá se quedó allá."* · *"Aquí contesta a la primera. Allá, aquella noche, ni contestó."* | 0:25 |
| 7 | Todo está ahí | *"¿Cómo la llamas?"* → **Guardar** → *"Buscando tus movimientos…"* (≤ 1 s) → **Cajita · solo mirar · 11 440** (o 11 720), con sus movimientos. | 0:20 |
| | | Con el pensamiento de memoria (0:05) | |
| | | **Total** | **≈ 3:45** |

**Sin guardar** (`cajita_modo: temporary`):

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | Sin guardar | La cajita, **Sin configurar** (la contraseña extra sigue activada desde el capítulo 8): **Opciones** › **Sin guardar** › **Recuperar wallet** › **12 palabras** › **Palabra**. | 0:24 |
| 2 | **Las 12** | El teclado de palabras, fila por fila, tocando. | 1:30 |
| 3 | La contraseña extra | Escribirla y confirmarla, con su recuerdo al lado. | 0:30 |
| 4 | Conectar y todo está ahí | Naranjita › Ajustes › Hardware wallet › **Añadir** → *"Conecta tu hardware wallet con el cable."* (ya abierta: sin PIN ni servidor; pensamiento *"Sin servidor. Aquí y allá, igual."*) → *"¿Cómo la llamas?"* → **Guardar** → *"Buscando tus movimientos…"* → **Cajita · solo mirar · 11 440** (o 11 720). | 0:35 |
| | | Con el pensamiento de memoria (0:05) | |
| | | **Total** | **≈ 3:04** |

- **Si la contraseña extra no coincide:** Naranjita busca los movimientos de otra wallet y enseña **0 sats**. Pensamiento: *"¿Cero? Las mismas 12… La contraseña."* → el recuerdo de la contraseña, más nítido → volver a escribirla (`extra_fallo`). Sin derrota.
- **Si escribe la de señuelo:** Naranjita enseña **la pequeña, 720 sats**. Pensamiento: *"Setecientos veinte. Esa es la pequeña. La mía es la otra."* → volver a escribirla. (Sirve de repaso: las dos abren algo, y solo una es la tuya.)
- **Versión mínima** (respaldo del motor): 4 filas; el resto se completa con una animación; la contraseña extra, entera.
- **Pistas:** *"Restablecer le quitó la contraseña extra. Opciones, Contraseña extra, Siempre."* (con PIN) · *"Toca Recuperar wallet."* · *"Escribe las palabras que te aprendiste, en orden."* · *"La contraseña de verdad, no la de la pequeña."* · *"En Naranjita: Ajustes, Hardware wallet, Añadir."*
- **Motor:** recuperar en la cajita **solo acepta la semilla que generó el juego para la cajita** (como en el capítulo 8; cualquier otra: *"Esas palabras no son de esta wallet."*). Las direcciones y el saldo salen de esa semilla y de la contraseña extra; el motor lleva el saldo heredado (`acelero`). Con la de señuelo, la pequeña (720); con cualquier otra, 0.

## 8. La aduana, la postura y lo que no se hace

### 8.1 La postura (decisión de la persona, 9 de diciembre de 2026)

**El juego toma partido por la libertad de la persona sobre su dinero.** Con respeto a quien emigra, y sin tibieza con **quienes controlan el dinero**: imprimen la moneda con la que pagan, la derriten, deciden cuánta puedes sacar y te la cuentan en la puerta. La aduana y quienes controlan el dinero se presentan como **abusivos**, según decidió la dirección del juego. Se anota en `content/canon/tone.md`.

**Cómo se escribe:**
- **Con dureza, sin insultos ni groserías en pantalla** y **sin nombrar a personas reales**, partidos ni instituciones con su nombre (se dice *"la aduana"*, *"ellos"*, *"los que controlan el dinero"*, *"quien imprime"*).
- **Con hechos antes que con discursos:** lo que más pesa es lo que se ve (a la señora le cuentan los billetes, la apartan y su sobre se queda en la bandeja; al hijo de Rolando le contaron los billetes). **Una sola frase política fuerte por personaje** (propuesta, a confirmar por la persona): Rolando en E7, en el portal y no por TeVeoTodus (*"Te pagan en pesos que ellos imprimen…"*), y Faro en E1 (*"…que ellos cuentan en la puerta."*). El pensamiento de E10 es del jugador y no acusa: *"Me llevo todo lo mío. Y nadie me lo pudo contar."*
- **El funcionario no es un monstruo ni un chiste:** es frío y seco. El abuso es la regla, no la persona del mostrador.
- **Respeto a quien se va y a quien se queda.** Nadie juzga a nadie por emigrar ni por quedarse. Pedrito, Rolando, Mayra, Mercy y Yosvany se quedan; Mayra: *"Aquí también se despierta."*
- **Sin nombrar al gobierno** (decisión de la persona, 10 de diciembre de 2026). El mensaje es *no te entregues, sé soberano*: Bitcoin te ayuda a esquivar las sanciones de fuera (servicios que no dejan pasar a Cuba, como el servidor de la cajita aquella noche del capítulo 8; E11 lo recuerda) y los controles de dentro (el límite de efectivo, E1 y E9). Lo dicen las escenas y una sola frase, en un pensamiento del jugador en la aduana: *"Es lo único que no te pueden quitar."*

### 8.2 Lo que no se hace

- **El jugador no miente en la aduana:** enseña su efectivo y pasa sin llamar la atención. No le piden el teléfono (decisión de la persona, 10 de diciembre de 2026). La cajita, si alguien pregunta, es lo que es: una plaquita para cacharrear (Pedrito, E6). **Lo tuyo viaja en tu cabeza**, porque Bitcoin no está en ningún sitio que se pueda contar en una mesa. (Se quitó la regla que prohibía enseñar señuelos: decisión de la persona, 10 de diciembre de 2026; `tone.md`.)
- **Lo que se ordena antes de irse es higiene, y no se hace solo por la aduana:** la cajita se deja vacía porque en un viaje hay robos, pérdidas y quien te obliga (E6, Pedrito); la aduana solo lo confirma. Que el teléfono no guarde las palabras ni enseñe el saldo de la cajita es lo mismo que el juego enseña desde el capítulo 3 (las palabras, lejos del teléfono) y el 8 (la llave pública no se enseña; en el teléfono, lo del día). La historia lo presenta así.
- **La wallet señuelo y la vida primero** (manual, y Pedrito en E6): si alguien te obliga, das las 12 palabras y **la contraseña de señuelo**, y encuentra la pequeña. Pero **ante un peligro físico real, se da todo**: tu vida y tu libertad valen más que tus sats. Por eso, además, conviene llevar poco encima: la cajita vacía y el teléfono con lo del día.

### 8.3 Datos reales (`# REVISAR`)

- **El límite de efectivo** para salir de Cuba (en pesos y en divisas), si hay que **declarar** lo que pasa del límite y **qué pasa** con lo que no se declara (¿decomiso?). La historia **no da cifras**; si el manual las da, con fuente oficial y fecha.
- **La revisión de teléfonos** al salir: la historia ya no la muestra (decisión de la persona, 10 de diciembre de 2026). Solo hace falta comprobarla si el manual habla de ella.
- **El peso cubano fuera de Cuba:** que no se puede cambiar ni usar (`# REVISAR` cómo decirlo en el manual con fuente).
- **TuZona desde fuera:** la historia no dice si la app real funciona desde el extranjero (`# REVISAR` antes de que el manual lo diga).
- **La situación legal de Bitcoin en Cuba** (para el manual y la pregunta 13): `# REVISAR` la normativa del banco central sobre activos virtuales.

## 9. Lo nuevo en el teléfono y en el motor

### 9.1 Naranjita (1.5, sin versión nueva)

- **Sale de** con los dos saldos (capítulo 8, sección 9.2): en E5, *On-chain · 1 000* y *Lightning · 8 633*.
- **Quitar** una hardware wallet (ya existe en la 1.5, sin uso en el capítulo 8): *"Naranjita deja de mirar esta hardware wallet. No se borra nada en ella."* La tarjeta desaparece; los movimientos de la cajita también.
- **Dos hardware wallets a la vez** (E6): Cajita y Pequeña, cada una con su tarjeta, su nombre y su saldo. `# REVISAR` en el motor si la 1.5 ya admite más de una; si no, es lo único nuevo de Naranjita en el capítulo. En Recibir y en el Resumen de la pequeña, igual que con la cajita.
- **"Es tu Cajita"** (capítulo 8, sección 9.4): en E5 al abrirla y en E6 al comprobar la chapa entera.
- Al llegar (E11), **Añadir** otra vez la cajita **por el cable** (como en el capítulo 8, sección 9.4; con PIN, la cajita pide un PIN nuevo y Naranjita pregunta al servidor): Naranjita busca sus movimientos y enseña el saldo. **La cajita no sabe su saldo**: lo ve el teléfono con la llave pública. Si la contraseña extra no coincide, enseña 0 sats (sección 7).

### 9.2 La cajita

Lo mismo que en el capítulo 8 (spec 08, secciones 8 y 15): las dos maneras, la contraseña extra siempre, el cable y los textos del programa real adaptados. **Nada nuevo en la cajita:**
- **Comprobar la copia** no es un menú: es entrar **sin guardar** con la chapa y la contraseña extra y que Naranjita diga *"Es tu Cajita."* (sección 6).
- **La contraseña de señuelo** (E6): la misma pantalla de siempre, **"Escribe tu contraseña extra"**. Reglas del motor: minúsculas, de 8 a 16, ninguna de las 12 palabras y **distinta de la de verdad**. El motor la guarda como la otra (`senuelo_set`), para que Naranjita enseñe la pequeña con ella. Las 12 sin ninguna contraseña extra no se juegan (la cajita la pide siempre); el manual cuenta que también abren una wallet, vacía. `# REVISAR` en el programa real que, con la contraseña extra en **Siempre**, se pueda escribir una distinta en cada apertura sin tocar los ajustes (así lo entiende la sección 8.0 de la spec 08).
- **Dejarla vacía:** con PIN, **Restablecer** (Opciones › Dispositivo › Restablecer, con su número); sin guardar, no hace falta. Ya no hay "Ajustes › Borrar la cajita". El motor **no borra la semilla de su almacenamiento**: la cajita queda sin configurar para la historia, y el minijuego 3 la recupera con la misma semilla.
- **Recuperar** (con PIN): Opciones › Contraseña extra › Siempre (Restablecer la quitó), Configurar › Empezar › Recuperar wallet, las 12, la contraseña extra y, al conectar, PIN nuevo (pasa por el servidor). **Sin guardar:** Opciones › Sin guardar, las 12 y la contraseña extra.
- **Sin saldo en la cajita** (no tiene internet). El saldo sale en Naranjita al volver a añadirla.
- **Se hereda del capítulo 8:** semilla, contraseña extra (la de verdad), saldo, `cajita_modo` (`stored` o `temporary`), `cajita_pin_set` y `cajita_passphrase_on` (siempre `true` al empezar), además de `acelero`.

### 9.3 Susurro: el silencio de Faro

- Los mensajes del jugador a Faro después de la despedida salen con **"Enviado"** y nunca con respuesta. **No** pone "visto", ni "entregado", ni "cuenta eliminada": solo silencio (pregunta 6).
- **Opcional, abierto** (propuesta de huevo de pascua): el estado de Faro, bajo su nombre, **"Corriendo Bitcoin"**. La revisión recomienda usarlo **solo si ya salía antes** en el juego (si aparece por primera vez aquí, se lee como un mensaje). Pregunta 6.

### 9.4 Mis notas › "Antes de irme"

Una nota del motor que sale del minijuego 1, con casillas que se tachan solas cuando se hace cada cosa: *Cambiar los pesos* · *El resto, a la abuela* · *Pasar las fichas* · *Lo grande, a la cadena* · *Comprobar la copia* · *Dejar el teléfono con lo del día*. **Sin palabras, sin saldos y sin nombrar la cajita ni la chapa** (el teléfono se puede revisar). Sirve de panel de objetivos y de recuerdo.

### 9.5 ~~La prueba final y la comparación~~ (quitada)

**Quitada** (decisión de la persona, 10 de diciembre de 2026). No hay prueba final ni pantalla de comparación. Las 8 preguntas quedan como banco sin uso en `content/chapters/00-prologue/questions.yaml`.

### 9.6 La tarjeta final (fuera de la historia)

Pantalla del motor, como el menú: fondo oscuro (`DColors.ink`), sin marco de teléfono. Aquí **sí** se habla del juego.

- Título: **Ahora te toca a ti despertar a alguien.**
- Texto (propuesta): *"Los sats de este juego no valen nada. Lo que aprendiste, sí."* · *"Si das el paso a una wallet de verdad, empieza con poco, bájala de su web oficial y comprueba su sello. Palabras nuevas, nunca las del juego, y en papel o en metal."*
- Botones: **Apps de verdad** (abre la sección del menú, `specs/menu.md` 3.8, con todas las apps ya desbloqueadas) · **Volver al menú** (el principal, en naranja).
- Al volver, el menú muestra la historia **"Terminada"** y la portada del Prólogo (`00-prologue/IMG-008`), que cierra el círculo (decidido en la spec del menú).
- **Créditos** (pregunta 14): quizá una línea *"Despierta · Cuba Bitcoin"* y el enlace al repositorio, como texto.

## 10. Preguntas de Faro

### 10.1 Preguntas de Faro (dentro de la historia)

Decisiones en el chat (`choices`), sin nota, como en los capítulos 1 a 8.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E1 | *"¿Qué es lo tuyo que nadie te puede quitar en esa puerta?"* | Los sats en la cadena, con las palabras en la cabeza ✔ · Los dólares en efectivo, en la cartera · Los sats de Lightning, en el teléfono | *"El efectivo es lo primero que cuentan."* · *"El teléfono se pierde o te lo quitan. Lo que va en él, se va con él."* |
| P2 | E3 | *"Si alguien te da las palabras de una wallet con sats, ¿de quién son esos sats?"* | Del que me las dio: él también las tiene, y se lleva lo que entre ✔ · Míos, si le pago · Míos, si cambio el PIN | *"Pagar no le borra la memoria."* · *"El PIN es del teléfono. Las palabras son la wallet."* |
| P3 | E5 | *"¿Y para qué te sirve el hueco que te quedó en el cubo?"* | Para recibir por Lightning cuando llegue ✔ · Para nada: un cubo vacío no sirve · Para mandar más por Lightning | *"Lo vacío es lo que puedes recibir."* · *"Para mandar, el agua. Para recibir, el hueco."* |

- **Respuesta correcta:** *"Eso."*, *"Exacto."*
- **El orden de las opciones** varía.

### 10.2 ~~La prueba final (`questions.yaml`)~~ (quitada)

**Sin `questions.yaml`** (decisión de la persona, 10 de diciembre de 2026). El capítulo lo comprueban P1–P3 y los minijuegos, como los capítulos 1 a 8. Faro se despide sin examinar.

## 11. El mes, el indicador y las cifras

- `inherit: [salto, acelero, cajita_modo]`, mismo mes que los capítulos 1 a 8. `hud: salary` en E0 a E3; **se apaga** cuando el saldo de TuZona llega a 0 (`hud: none`, pregunta 12).
- **La compra en Mostrón:** monto fijo de **6 000 sats**, sin prima. `CUP = 6 000 × 100 000 / 100 000 000 × tasa_del_mes`, redondeado a la decena (fórmula del capítulo 6). Comisión de Mostrón, la del capítulo 6 (0,3 %): **18** → el jugador recibe **5 982**.

| Mes | Tasa | Compra (6 000 sats) | Saldo TuZona al empezar | A la abuela |
|---|---|---|---|---|
| Marzo | 515 | 3 090 CUP | 7 074 | 3 984 CUP |
| Junio | 590 | 3 540 CUP | 7 074 | 3 534 CUP |
| Septiembre | 730 | 4 380 CUP | 7 074 | 2 694 CUP |

  **El saldo de TuZona al empezar lo calcula el motor** con lo que dejaron los capítulos 6 y 7 (el guion no lo escribe), y la abuela recibe **el resto** (`all`). La tabla usa 7 074 (el saldo fijo del indicador, Prólogo §26) solo como ejemplo. "Unos billetes" (minijuego 1) son aparte y no salen en TuZona.
- **El Agente del cebo:** *"20 000 sats por 9 000 CUP"*, la misma cifra en todos los meses (es un engaño, no una orden de Mostrón; no tiene que cuadrar).
- **La cola:** `full` en E5 (baja 2 · normal 4 · alta 8 sat/vB; 140 vB por pago, como el capítulo 8).

### 11.1 Sats del jugador

Canal de 9 800. "Hueco" = lo que puede recibir por Lightning. Cajita: **A** = aceleró en el capítulo 8 (5 440); **E** = esperó (5 720). **Pequeña** = la wallet de la contraseña de señuelo (E6).

| Momento | Lightning | Hueco | On-chain (teléfono) | Cajita | Pequeña | Fichas |
|---|---|---|---|---|---|---|
| Al empezar | **2 153** | 7 647 | 1 000 | A 5 440 · E 5 720 | — | 500 |
| E3: compra en Mostrón (+5 982) | 8 135 | 1 665 | 1 000 | igual | — | 500 |
| E4: fichas a Naranjita (+498; comisión 2) | 8 633 | 1 167 | 1 000 | igual | — | **0** |
| E5: 6 000 a la cajita, comisión 560 (sale de Lightning) | **2 073** | **7 727** | 1 000 | 6 000 Pendiente | — | 0 |
| E5: `block: 1` | 2 073 | 7 727 | 1 000 | **A 11 440 · E 11 720** | — | 0 |
| E6: 720 a la pequeña, comisión 280 (sale de On-chain, la baja) | 2 073 | 7 727 | **0** | igual | 720 Pendiente | 0 |
| E6: con PIN, Restablecer; las dos, Quitar | 2 073 | 7 727 | 0 | (en la cadena; la cajita, vacía) | (en la cadena) | 0 |
| E11: recuperar (la pequeña ya entró; con la baja, en unas horas) | 2 073 | 7 727 | 0 | **A 11 440 · E 11 720** | 720 | 0 |

- Cuentas: 2 153 + 5 982 = 8 135; + 498 = 8 633; − 6 000 − 560 = 2 073. Hueco: 9 800 − Lightning en cada fila. Cajita: 5 440 + 6 000 = 11 440; 5 720 + 6 000 = 11 720. Pequeña: 1 000 − 280 = 720 (sin cambio: sale todo lo de la cadena).
- **En E5 cabe todo:** antes de la compra hay 7 647 de hueco (5 982 caben); antes de las fichas, 1 665 (498 caben). El orden (primero Mostrón, después fichas) no importa para que quepa; se elige así por la historia (Pedrito escribe después).
- **En el teléfono, al pasar la aduana:** **2 073 sats** (Lightning; la cadena, 0). **Lo que no está en el teléfono:** 11 440 u 11 720 en la de verdad y 720 en la pequeña.
- **Comisiones del capítulo:** 18 (Mostrón) + 2 (fichas) + 560 (cadena, la cajita) + 280 (cadena, la pequeña) = **860**.

## 12. Lo que cuenta el manual del alumno (no la historia)

- **Por qué Bitcoin viaja contigo:** no está en un bolsillo, un banco ni un teléfono; está en la cadena, y la llave son las palabras (y la contraseña extra), que pueden ir en tu cabeza. En una puerta o con un control, no te lo pueden contar ni quitar. Y si alguien te obliga, la vida primero. Ningún servicio que no deja pasar a tu país te lo puede cerrar: la chapa y la memoria funcionan en los dos lados (el servidor de la cajita del capítulo 8). Es lo único que no te pueden quitar.
- **Ordenar antes de un viaje o una mudanza:** pesos → sats con tiempo; fichas y saldos en plataformas → a tu wallet (una mint o una plataforma no viajan contigo); lo grande, a la fortaleza; lo del día, en el teléfono; **los movimientos grandes, días antes, no en el aeropuerto** (las confirmaciones y algunos cambios necesitan tiempo y conexión).
- **Cómo viajan las palabras:** **en la cabeza**, con la contraseña extra de verdad. Lo que va en la cabeza no lo revisa nadie, no se pierde con la maleta y no sale en una foto. Pero **la memoria falla** (con miedo, con cansancio, con los años): apréndetelas días antes, repásalas cada noche y **no sea la única copia**. La chapa y el papel de la contraseña extra **se quedan**, escondidos en **dos casas de confianza**, una lejos de la otra: quien guarda la chapa no tiene la contraseña, y quien guarda el papel no tiene las palabras. Si un día la memoria falla, alguien de confianza te trae la chapa en persona; **nunca** te la manda en una foto ni por un chat. **Nunca** en el teléfono, en la nube ni facturadas. Cada copia más es otra puerta (capítulo 3).
- **Si te preguntan qué es:** la hardware wallet vacía es lo que es, un aparato. La del juego, una placa para cacharrear: en esas placas también se ponen juegos.
- **La wallet señuelo (contraseña extra de señuelo):** las mismas 12 palabras abren **una wallet distinta con cada contraseña extra**. Con la de verdad, la tuya. Con **otra, la de señuelo**, una wallet pequeña, con unos sats dentro para que sea creíble. Y **sin ninguna contraseña**, una tercera, vacía si no la llenaste tú (también existe, aunque no la uses). Si alguien te obliga, das las 12 y la de señuelo: encuentra la pequeña. La de verdad va **solo en tu cabeza** (y su papel, escondido lejos); la de señuelo se puede apuntar, pero bien guardada, no en la cartera ni a la vista. Si te la piden, es la que das.
  - **Cómo se hace:** inventa la de señuelo tan larga y tan al azar como la otra, distinta, y ninguna de las 12 palabras; abre la wallet con ella y mándale unos sats, sin prisa (con la comisión baja; si mandas todo lo que tienes en un sitio, usa el botón de mandar todo, que resta la comisión solo). Que tenga algún movimiento: una wallet sin historia se cree menos. `# REVISAR` cómo lo hace cada hardware wallet real (con la contraseña pedida siempre, se escribe una distinta en cada apertura).
  - **Sus límites, sin adornos:** el señuelo funciona **si se lo creen**. Quien sabe de contraseñas extra puede no creerse la pequeña y seguir pidiendo; no hay forma de demostrar que no existe otra. Si la pequeña tiene muy poco, se nota; si tiene mucho, es dinero que arriesgas. Y si olvidas cuál es cuál, puedes creer que perdiste lo tuyo: apunta la huella de cada una (capítulo 8). **Tu teléfono y la cadena también cuentan:** el historial de tu wallet dice cuánto mandaste y cuándo, y la cadena es pública; quien lo mire puede ver que lo grande fue a otro sitio. Por eso, en un viaje, el teléfono lleva lo del día y nada más.
  - **La vida primero:** el señuelo es para un robo o una amenaza que se puede capear. **Ante un peligro físico real, se da todo.** Tu vida y tu libertad valen más que tus sats. Por eso, además, conviene llevar poco encima: la hardware wallet vacía y el teléfono con lo del día.
  - Y si olvidas la de verdad y pierdes su papel, lo pierdes todo aunque tengas la chapa.
- **La estafa del cebo:** nadie vende ni regala una wallet con sats y sus palabras. Quien te las da también las tiene, y casi siempre **un programa vigila esa wallet y se lleva al instante lo que entra** (por ejemplo, los sats que mandas "para la comisión"). Variantes reales (sección 4.3).
- **Lo que no se ve y lo que sí:** quitar la hardware wallet del teléfono esconde **su saldo**, no tu historia: el historial de tu wallet sigue diciendo que mandaste sats por la cadena, y **la cadena es pública**: quien tenga una dirección o un pago tuyo puede seguirlo. Por eso, en el teléfono, lo del día; y por eso no se publican capturas de tus pagos (capítulo 7).
- **Por qué viajar con la hardware wallet vacía:** no solo por la aduana, sino porque en un viaje te pueden **robar** la maleta, se te puede **perder**, o alguien te puede **obligar** a abrirla. Vacía, nada de eso te cuesta sats. Con PIN, se vacía con **Restablecer**, que también desactiva la contraseña extra (vuelve a activarla antes de recuperar); sin guardar, ya va vacía. La hardware wallet sola no firma sin las palabras y la contraseña extra, y las palabras solas no firman sin un aparato o una wallet donde recuperarlas. Si las llevas en la cabeza, al llegar las escribes en el aparato vacío y vuelve a ser tuyo.
- **La hardware wallet es una caja; la wallet son las palabras.** Una hardware wallet **no sabe su saldo** (no tiene internet): lo ve el teléfono con la llave pública. Una vacía no guarda nada; con la copia (y la contraseña extra), se recupera en otra, incluso de otra marca compatible (BIP-39). Antes de vaciarla, **comprueba la copia entera**: una forma es entrar sin guardar con tus palabras y tu contraseña y mirar que la app la reconoce (la misma huella); con mucho dinero, borra y recupera con poco primero. **"De memoria" en el juego no prueba nada de tu memoria:** si vas a viajar con las palabras en la cabeza, pruébate de verdad, días antes, sin mirar.
- **Ampliar el canal o hacer hueco (la idea de "añadir liquidez", sección 16.2, pregunta 2):** en Lightning, meter más sats tuyos en un canal (abrir otro o **ampliarlo**, *splicing*, que algunas wallets hacen solas; `# REVISAR` cuáles) sirve para **mandar más** por Lightning; no para guardar. Para **recibir** hace falta hueco, y el hueco se hace mandando: al pasar lo grande a la cadena, el cubo se vacía y queda sitio para lo que te llegue. **Ojo:** no todas las wallets lo hacen así. Algunas, como **Phoenix**, mandan a la cadena **sacando del canal** (*splice-out*): el canal se hace más pequeño y no ganas hueco; la próxima vez que recibas, la wallet amplía el canal y te cobra por ello (`# REVISAR` cómo lo explica Phoenix hoy). Antes de un viaje, lo prudente es lo contrario de llenar el canal: dejar en él lo del día.
- **El paso a una wallet de verdad:** "Apps de verdad" del menú; empezar con poco; la web oficial (la dirección entera, capítulo 7); comprobar el sello cuando se pueda; **palabras nuevas** que nacen delante de ti; **nunca** escribir las palabras de una wallet real en este juego ni en ninguna web. Si un día tienes una semilla que otro vio, mueve los sats a una wallet nueva (capítulo 3, P5).
- **Faro y Satoshi:** quien creó Bitcoin firmó como Satoshi Nakamoto y nunca dijo quién era. Su último mensaje en el foro es del 12 de diciembre de 2010; su último correo conocido, del 23 de abril de 2011, a otro programador: *"Me he pasado a otras cosas"* (*"I've moved on to other things"*), y que el proyecto quedaba en buenas manos. Bitcoin siguió sin él: no le hace falta nadie al mando. Faro hace lo mismo.
- **Hal Finney y "Corriendo Bitcoin"** (solo si se usa, pregunta 6): su tuit más conocido, *"Running bitcoin"*, del 10 de enero de 2009, hora de California (comprobado en la revisión).
- **La aduana y la ley:** lo que de verdad dice la norma sobre efectivo y revisiones, con fuente y fecha (`# REVISAR`, sección 8.3).
- **Los sats del juego no tienen valor;** lo aprendido, sí.
- **Lo que el juego simplificó:** la visa en tres días; la cola llena justo ese día; la cajita vacía que el motor recuerda; en "La chapa entera" y al llegar, las 12 palabras se escriben tocando (en la placa, con los dos botones, y lleva un buen rato); en la aduana solo preguntan por el efectivo y nadie pregunta por la cajita ni pide el teléfono (en la vida real, cualquier aparato puede llamar la atención; si te preguntan qué es, es lo que es); "De memoria" y el recuerdo al llegar (el juego no puede saber si te aprendiste las palabras: te las enseña pálidas); la pequeña recibe un pago de la cadena del teléfono, así que en la cadena se ven juntas (con más dinero, mejor que la pequeña no se pueda unir tan fácil a tus otras wallets; `# REVISAR` cómo contarlo sin tecnicismos); el saldo de TuZona; las comisiones.
- **Un guiño en el barrio (obligatorio):** al final del manual, con un "si te fijaste" (la tarja es opcional en el juego, así que el manual la da entera para quien no la tocó), la frase de la tarja del busto (E6b) **tal cual**, entre comillas rectas, igual que en `content/canon/quotes.yaml` (`marti-moneda`), con su fuente: "La Conferencia Monetaria de las Repúblicas de América", *La Revista Ilustrada*, Nueva York, mayo de 1891; *Obras Completas*, tomo 6, página 161. Y **el contexto honesto de 1891**, que no se quita: entre 1889 y 1890, en una conferencia de los países de América en Washington, convocada por Estados Unidos, se recomendó crear una moneda común de plata para el continente, una idea que favorecía a los países que producían plata, como Estados Unidos; en 1891 se reunió en Washington una comisión para decidirlo; Martí fue delegado de Uruguay, estuvo en contra y redactó y leyó el informe del 30 de marzo de 1891, que la declaró inoportuna, porque una moneda impuesta por el país más fuerte ataba a los demás; la comisión se cerró sin crear esa moneda (comprobado el 10 de diciembre de 2026; certeza alta en los hechos generales). Para Martí, una sola moneda para todo el mundo era un ideal lejano que nadie podía imponer; unas líneas más abajo escribe "La moneda del comercio ha de ser aceptable a los países que comercian." y, de la plata, "Forzarla, es depreciarla." (estas dos, solo en el manual). Cierre: Martí murió en 1895 y no conoció Bitcoin; lee el texto entero y saca tus conclusiones. Borrador en `specs/easter-eggs.md` §1.6 (al copiarlo, comillas rectas, no angulares).
- **Glosario:** estafa del cebo, comprobar la copia, restablecer (capítulo 8), contraseña extra (capítulo 8), contraseña de señuelo y wallet señuelo, recuperar, *splicing* (solo manual), y los del curso entero.

## 13. Imágenes necesarias (lista, sin encargar)

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja**, **sin texto** (ni letreros, ni números, ni marcas, ni emblemas, ni pantallas con contenido), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente.** Los personajes que hablan contigo, solo manos y antebrazos por el borde, con su seña. Las manos del protagonista, en tres variantes cuando salen (`-m/-f/-n`). Luz de lámparas crema pálida, nunca ámbar. Numeración propia del capítulo, desde IMG-001.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E2 · fondo de "La maleta" | De día, en primera persona: una cama sencilla con **una maleta abierta, vacía**, algo de ropa doblada al lado, una ventana con persiana. Hueco tranquilo sobre la cama y dentro de la maleta para que el motor ponga las tarjetas y los montoncitos. Nadie. | Ninguno |
| IMG-002 | E7 · la despedida en el portal | De noche, sin corriente, la **lámpara recargable** (crema pálida). El portal de Rolando: una mesita con un termo y **tacitas de café**; **varios antebrazos por los bordes levantan sus tacitas** hacia el centro (Rolando con su manga de cuadros y su taza de peltre; Mayra, Mercy y Yosvany con sus señas del kit). Los cuadernos del capítulo 2, cerrados, a un lado. | Un brillo naranja tenue en una ventana del fondo |
| IMG-003 | E9 · la aduana | Interior frío de un aeropuerto, desaturado, luz de tubo. En primer plano, **un mostrador** visto desde donde está el jugador; detrás, **solo los antebrazos de un funcionario** con manga de uniforme **sin insignias, sin emblemas ni banderas**; en el mostrador, **una bandeja de plástico** con un sobre abierto y billetes estilizados (sin cifras ni rostros), contados en montoncitos, que se quedan en la bandeja. Al fondo, borrosa, una cola de gente con maletas. Ninguna cara. Sin letreros. | Ninguno |
| IMG-004 | E10 · el faro desde el avión | De noche, a través de **una ventanilla de avión** (el borde redondeado en primer plano): abajo, la costa oscura, pocas luces de ciudad, el mar; en la punta, **un faro** sobre una fortaleza de piedra con su **haz naranja**. El haz es el único color vivo. Eco de `00-prologue/IMG-009`. | El haz del faro |
| IMG-005 | E11 · la llegada (**tres variantes**: `-m`, `-f`, `-n`) | (El papel de la contraseña extra no sale en la imagen: lo dibuja el motor en el minijuego.) De día, luz clara. Una mesa de cocina en otra casa (azulejos sencillos, una ventana luminosa; nada que diga qué país). **Por el borde derecho, los antebrazos de Tía Carmen** ponen una taza de café (seña: por decidir). **Las manos del jugador** (según la variante) sobre la mesa: una sostiene **la cajita** (la del kit del capítulo 8, pantalla en blanco); **sin chapa** (se quedó en Cuba; cambio del 10 de diciembre de 2026). Una maleta abierta al fondo. | Un brillo naranja muy tenue en la pantallita |
| IMG-006 | E6b · el último paseo | Viñeta vertical **a la caída de la tarde**, luz cálida pero desaturada, en primera persona desde la acera. El parquecito del barrio: unos bancos de hormigón, un árbol (un flamboyán sin flores o una ceiba joven) y la acera. A un tercio del encuadre, **un busto genérico de José Martí** en su pedestal, de yeso blanco o bronce apagado, de tres cuartos: frente amplia, pelo hacia atrás, bigote poblado, traje oscuro con lazo al cuello. **Pedestal de barrio bien cuidado:** cemento pintado de blanco, limpio, sin descascarar, **una tarja lisa, sin letras ni relieves**, y una jardinerita con plantas cuidadas. Sin copiar ninguna escultura concreta. Sin flores de plástico, banderas, emblemas ni letreros. Hueco arriba para la tarjeta del motor. Nadie, o un vecino lejano de espaldas. El busto no es naranja. | Ninguno, o como mucho una ventana al fondo |
| IMG-007 | E3 · la ventana, a primera hora | De mañana, sol suave filtrado entre las hojas de un árbol, en primera persona desde la acera. Una ventana de reja abierta, con sus persianas de madera, en la fachada desconchada de una casa de barrio. Dentro, un cuarto pequeño y vacío: una pizarra de pared verde, borrada (manchas de tiza, sin letras ni dibujos), una silla de madera, un escritorio sencillo y, encima, un ventilador azul de mesa con la cabeza girada a un lado y las aspas quietas; un saco en el suelo. Nadie dentro ni en la acera. Sin texto, letreros ni símbolos. **Ya hecha y aceptada** (10 de diciembre de 2026). | Ninguno |

**Reutilizadas (sin encargo):** `08-the-fortress/IMG-001` (el taller, E6, **sin** la hoja de calendario del capítulo 8; `# REVISAR` si sirve con dos cajitas o hace falta una variante), `00-prologue/IMG-008` (la ventana naranja, E12), el kit del capítulo 8 (cajita, chapa) para los minijuegos 2 y 3 (en el 3, solo la cajita), las señas de los vecinos y las manos del jugador.

**La portada de este capítulo** es `08-the-fortress/IMG-005` (encargada como provisional): amanecer sobre el barrio con ventanas naranjas y un faro al fondo. **Sirve tal cual para el capítulo 9, "Faro"** (recomendado, pregunta 16).

**No se encargan (lo hace el motor):** las tarjetas de "La maleta", la chapa con sus letras, el recuerdo de las palabras (minijuego 3), el papelito de la de señuelo, las pantallas de la cajita y la tarjeta final. (Ya no hace falta la pantalla del teléfono en manos del funcionario: en la aduana no le piden el teléfono al jugador.)

**Seña de Tía Carmen:** es la primera vez que sale en una viñeta. Hace falta decidir su seña (por ejemplo, una pulsera fina o una manga de blusa de flores).

**Presupuesto:** 7 viñetas (una con tres variantes) ≈ 850–1 150 KB.

## 14. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon.**

1. **Minijuego nuevo `type: luggage`** ("La maleta"): `items: [{ id, label, icon, options: [{ text, correct?, thought }], pile }]`, `piles`, `minimal: [ids]`, `hints`. Lint: una sola opción `correct` por cosa (o ninguna si `pile: later`, como la cajita); cada opción incorrecta lleva `thought`.
2. **La cajita:** se reutilizan las acciones del capítulo 8 (spec 08, sección 15): `hw_unlock` y `hw_passphrase` (E5 con PIN), `hw_temporal` (E5 sin guardar, en su versión mínima con `ellipsis`; "La chapa entera" y E11 sin guardar, con `by_hand: 12` e `input: touch`), `hw_reset` (E6 con PIN), `hw_passphrase_on`, `hw_add` y `hw_pin` (E11 con PIN). **Una acción nueva:** `hw_restore` (Configurar › Empezar › Recuperar wallet, `rows: 12`, `input: touch`, `minimal_rows`; después, la contraseña extra; sin saldo en la cajita). **Se quitan** `hw_verify`, `hw_wipe` y el estado `cajita_state`: comprobar la copia es `hw_temporal` y que Naranjita diga *"Es tu Cajita"*; vaciar es `hw_reset`. Lint: `hw_restore` solo con `cajita_pin_set: false` y `cajita_passphrase_on: true`; tras `hw_restore` o `hw_temporal`, `hw_add` (Naranjita) para ver el saldo; las ramas por `cajita_modo` cubren `stored` y `temporary`. **Nuevo en la quinta versión:** `hw_passphrase` con `role: decoy` (la contraseña de señuelo: distinta de la de verdad y de las 12; pone `senuelo_set`); `hw_add` con `name` (*Pequeña*) para una segunda tarjeta; `memory: true` en `hw_restore` y `hw_temporal` (el recuerdo en lugar de la chapa, minijuego 3); y en "La chapa entera", `memory_rounds: 4` ("De memoria"; `minimal`: 2). Lint: con `role: decoy`, antes `cajita_passphrase_on: true`; `memory: true` solo después de un "De memoria".
3. **Naranjita:** acción `hw_remove` (Quitar), con `name` (Cajita o Pequeña). Lint: después de `hw_remove`, nada que use esa tarjeta hasta un `hw_add`. **Dos tarjetas a la vez** (Cajita y Pequeña), si la 1.5 no lo admite ya (`# REVISAR`).
4. **Susurro:** el estado **"Enviado"** sin respuesta (campo `delivery: sent` en los mensajes del jugador o en el contacto: `silent: true` desde una línea del guion). Opcional: `status: "Corriendo Bitcoin"` del contacto.
5. **TeVeoTodus:** `{contacto}` en E12 (fijo o elegido, según la pregunta 8; si es elegido, `choose_contact: [...]`). Lint: el placeholder solo tras fijarlo.
6. ~~**Prueba final:** `quiz: final`, `same_as: diagnostic` y `compare_with: diagnostic`.~~ **Quitado** (decisión de la persona, 10 de diciembre de 2026): sin prueba final, no hace falta ningún cambio de esquema aquí.
7. **Tarjeta final** fuera de la historia: escena `kind: end_card` con `title`, `body`, botones `real_apps` y `menu`. Lint: solo en el último capítulo de la historia; sin género del jugador; fuera de la regla de inmersión.
8. **`hud: none`** desde una línea (ya existe por escena; aquí, a mitad de escena, tras `tuzona.balance: 0`).
9. **Mostrón:** la compra del capítulo 6 con `amount: 6000`; **alias**: uno de la lista de decorado de la spec 06 §7.11, que ya no lleva guiños (propuesta: **manatí-bonachón**; o **flamenco-elegante**). Pregunta 17.
10. **El anzuelo:** una ronda del minijuego "Los anzuelos" del capítulo 7 con `kind: bait_seed` (el cebo).
11. **Variables:** `inherit: [salto, acelero, cajita_modo]`; locales `senuelo_set` (la contraseña de señuelo, E6), `extra_fallo` (0/1, la contraseña extra mal escrita en E5, E6 o E11) y `contacto` (E12). Se quita `viaja_cabeza`: ya no hay dos respuestas buenas en E6. Con el estado de la cajita viajan `cajita_pin_set` y `cajita_passphrase_on` (spec 08, sección 15, punto 10).
12. ~~**La pantalla del teléfono en manos de otro** (E9).~~ **Quitado** (sexta versión): en la aduana no le piden el teléfono al jugador.
13. **Busto tocable** (E6b; cambiado el 10 de diciembre de 2026): `hotspots` con `quote: marti-moneda`, sin `kit`, con `label` y con `thought` (esquema §8.5, documentado; la línea `quote` queda obsoleta). Pendiente en `lint-content` y en el motor. La frase es larga: la placa crece y, si no cabe, se desplaza (esquema §8.5).

**Canon y documentos:**
- **Hecho en esta versión:** el título del capítulo (hoy "Faro") en `docs/curriculum.md`, `docs/game-design.md`, `specs/menu.md` (capítulo final de la historia) y `specs/08-the-fortress.md` (portada y gancho); la postura del capítulo en `content/canon/tone.md`.
- **Pendiente de decisión** (pregunta 1): el contenido de la fila 9 de `curriculum.md` (objetivo y minijuegos) y la sección **"Mecánica de las 12 palabras"** de `game-design.md`, que este capítulo sustituye por la estafa del cebo. **Marcado en la cuarta versión:** los dos documentos enseñan ya la propuesta de esta spec, como propuesta sin aprobar, y la mecánica de las 12 palabras como sustituida en esa propuesta.
- `glossary.yaml`: **estafa del cebo**, **comprobar la copia**, **recuperar** (si no está), al aprobar. **Contraseña extra**, **restablecer** y **contraseña de señuelo**, ya añadidos.
- `content/canon/apps.yaml`: sin cambios (la tarjeta final abre lo que ya hay).

## 15. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona a ritmo normal (tres personas, Android de gama baja). **Sin techo.**
- [ ] La historia solo avanza sola en un chat a la vista (pausa de lectura; un toque la acorta); la prisa del vuelo no es una cuenta atrás.
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue la sección 4.13 y "Antes de irme" se va tachando.

**Lo que se aprende**
- [ ] Los pesos se cambian en Mostrón con una orden con calificaciones; lo que sobra va a la abuela; TuZona acaba en 0.
- [ ] Las fichas pasan a Naranjita antes del viaje; queda dicho que la mint se queda.
- [ ] Lo grande va a la cajita por la cadena, mirando la cola **de ese momento** y comparando la dirección en la pantallita; con prisa, la normal; en el teléfono, solo lo del día.
- [ ] Queda dicho que el hueco del cubo sirve para recibir; nadie dice "liquidez" en la historia.
- [ ] La chapa y la contraseña extra se comprueban enteras **antes** de viajar (sin guardar, y Naranjita dice *"Es tu Cajita"*) y se repasan "De memoria"; con PIN, la cajita se restablece; en las dos maneras, la cajita y la pequeña se quitan de Naranjita.
- [ ] E5, E6 y E11 funcionan con `cajita_modo: stored` y `temporary`; con PIN, al llegar se vuelve a activar la contraseña extra antes de recuperar y se pone otro PIN.
- [ ] Las palabras nunca están en el teléfono, en una foto, en un chat ni en manos de otro.
- [ ] El cebo se reconoce: queda dicho que quien te da las palabras también las tiene.
- [ ] La cajita se recupera al llegar **de memoria** (el recuerdo, sin la chapa ni el papel), **no enseña saldo**, y al conectarla otra vez por el cable Naranjita enseña el heredado (dos ramas de `acelero`); con la de señuelo, la pequeña (720).
- [ ] Las palabras y la contraseña de verdad viajan en la cabeza. La chapa y el papel se quedan en Cuba, en dos casas de confianza, lejos uno del otro; llevar la chapa (de mano o facturada), una foto o mandarlas por Susurro se frenan.
- [ ] La pequeña: el jugador inventa una contraseña de señuelo distinta, la añade a Naranjita y le manda los 1 000 de la cadena con la baja (720 llegan). La de señuelo puede ir apuntada, bien guardada (ni en la cartera ni a la vista); la de verdad, no.

**Postura y seguridad**
- [ ] La aduana y quienes controlan el dinero se muestran como abusivos **con hechos**; ningún insulto, grosería ni persona, partido o institución real con nombre.
- [ ] **El jugador no miente en la aduana.** Dejar la cajita vacía se motiva por robo, pérdida o coacción, no solo por la aduana. Ningún texto nombra al gobierno; *"Es lo único que no te pueden quitar."* sale en la aduana, como pensamiento.
- [ ] La escena de la aduana no afirma ninguna norma (límite, decomiso) que no esté comprobada. A la señora le cuentan los billetes; al jugador solo le preguntan por el efectivo, no le piden el teléfono y pasa sin llamar la atención. Mis notas no nombra la cajita.
- [ ] Una sola frase política fuerte por personaje.
- [ ] Pedrito (E6) y el manual dicen: si te preguntan qué es la cajita, es lo que es (una plaquita para cacharrear); si te obligan, las 12 y la de señuelo, y sirve si se la creen; **ante un peligro físico real, todo: "Tu vida vale más que tus sats."** Nadie dice "lo que no se ve, no se pide".
- [ ] El manual cuenta los límites del señuelo (quien sabe de contraseñas extra puede no creérselo; el historial y la cadena hablan) y que las 12 sin ninguna contraseña abren una tercera wallet, vacía si no la llenaste tú.
- [ ] Nadie es juzgado por irse ni por quedarse.
- [ ] Las cifras y reglas reales de la aduana no salen en la historia sin `# REVISAR` resuelto.

**Faro y el final**
- [ ] Faro se despide sin revelar quién es y nunca habla de sí con género; después, solo "Enviado".
- [ ] No hay prueba final: Faro se despide sin examinar.
- [ ] El jugador escribe *"Despierta, {contacto}."* y *"Aquí no. Instala Susurro."* a quien decida la persona (pregunta 8).
- [ ] La tarjeta final dice **"Ahora te toca a ti despertar a alguien."**, abre "Apps de verdad" y vuelve al menú con la historia "Terminada".

**Contenido**
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad.
- [ ] Nadie nombra el juego, el Simulador ni la práctica dentro de la historia (la tarjeta final está fuera).
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco, mensajería ni tienda reales en la historia; el Agente con datos `00`, `0000` y `.kvola`.
- [ ] Imágenes sin texto ni emblemas; la aduana sin insignias; ninguna cara.
- [ ] Nadie comenta el precio de bitcoin ni dice que vaya a subir.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

**Técnica**
- [ ] Funciona sin conexión.
- [ ] Jugado suelto: Naranjita 1.5 con 2 153 / 7 647, 1 000 en la cadena (un solo pago, para que la pequeña reciba 720 justos), la cajita con 5 440 (y otra prueba con 5 720), con `cajita_modo: stored` (y otra prueba con `temporary`), `cajita_passphrase_on: true` y una contraseña extra de prueba, 500 fichas, `pin_set`, TuZona con saldo.
- [ ] La semilla de la cajita no sale nunca en el teléfono fuera del teclado de la cajita y la chapa (`FLAG_SECURE`); Restablecer no la pierde para el motor; las dos contraseñas extra, como la semilla; el recuerdo del minijuego 3, también con `FLAG_SECURE`.
- [ ] Las cuentas de la sección 11.1 cuadran en las dos ramas.

## 16. Decisiones

### 16.1 Decididas por la persona (9 de diciembre de 2026)

1. **Título "Faro"** (antes "El faro"; título cambiado el 10 de diciembre de 2026), carpeta `09-the-lighthouse`. Sustituye a "Fuera del Simulador".
2. **Faro se despide y desaparece, como Satoshi:** estará en otras cosas; el jugador ya sabe y no lo necesita. Después, su chat queda en silencio.
3. **El jugador consigue la visa y se va**; en la aduana hay límite de efectivo; antes de irse lo deja todo en orden: pesos → sats en Mostrón; fichas de Marañón → Lightning (la mint es de Pedrito, que se queda); lo grande, a la cajita en la cadena; en Lightning, poco para los primeros días; las palabras, **en la chapa o en la cabeza**, nunca en el teléfono (desde la quinta versión, **en la cabeza**, y la chapa se queda). Nadie le puede quitar su dinero en la aduana.
4. **Postura sin tibieza** contra quienes controlan el dinero, con respeto a quien emigra; dureza sin insultos ni personas reales (sección 8; anotada en `tone.md`).
5. **Matiz para el manual:** si te obligan a dar las palabras, las das (desde la quinta versión: las 12 y la de señuelo; ante un peligro físico real, todo). (La segunda mitad, "lo que no se ve no se pide", la sustituyó la persona el 10 de diciembre de 2026: chocaba con `tone.md`. Ahora, "en un viaje se lleva encima lo mínimo"; cuarta versión, abajo.)
6. **Final:** el jugador entiende que le toca ser el faro de alguien. **"Ahora te toca a ti despertar a alguien."** Enlaza con el menú ("Terminada", portada del Prólogo) y con "Apps de verdad".
7. **La duración no es límite.**

**Aplicado de la revisión del 9 de diciembre de 2026**:
- Al llegar, la cajita recuperada **no sabe su saldo**: se conecta otra vez a Naranjita (*solo mirar · 11 440*).
- En la aduana, el funcionario solo abre **Naranjita y la galería**; Mis notas no nombra la cajita ni la chapa. (Cambiado en la sexta versión: no le piden el teléfono al jugador.)
- *"El teléfono ya no enseña el saldo de la cajita"* (no *"lo que guardo"*), y el manual dice que el historial y la cadena son públicos.
- La chapa es **la única copia**: equipaje de mano; *"Facturada en la maleta"* es incorrecta; Pedrito elogia *"cabeza y chapa"*. (Cambiado en la quinta versión: la chapa se queda en Cuba y las palabras viajan en la cabeza.)
- El freno de *"Dejársela a Pedrito"*: *"¿Y allá con qué firmas? La chapa sola no firma."*
- Phoenix y el *splice-out*, en el manual.
- La aduana no inventa la norma: *"¿Y eso lo declaró?"*, la señora apartada y el sobre en la bandeja, con `# REVISAR` claro.
- *"Se nos va otro / otra / Otra despedida en el barrio."*
- Días: noticia el lunes, todo el miércoles, vuelo el jueves. Alta frenada sin contradecir las etiquetas. *"Más de la mitad"* (56 %). Hal Finney: *"su tuit más conocido"*. Satoshi: último foro, 12 de diciembre de 2010; último correo, 23 de abril de 2011 (*"Me he pasado a otras cosas"*). Prueba final sin diagnóstico previo. P1 y P3 con opciones de largo parecido. El saldo de TuZona lo calcula el motor. El cebo con programa barredor. Faro: *"Está en el código"*. Currículo *"(en rediseño)"*. `tone.md`: *"según decidió la dirección"*.

**Recomendaciones de la revisión aplicadas ya** (las confirmará la persona): borrar la cajita se motiva por **robo, pérdida o coacción** en general, con la aduana solo como confirmación; *"Y no le pedí permiso a nadie"* → *"Me llevo todo lo mío. Y nadie me lo pudo contar."*; **una sola frase política fuerte por personaje** (se quitan *"Durante años te dijeron…"* de Faro y *"Que nadie te cuente los billetes"* de Rolando).

**Decidido en esta spec (propuestas del autor, a confirmar al aprobar):** Tía Carmen espera al llegar; Rolando cuenta lo de su hijo; el cebo sustituye a la "wallet con premio"; ~~la prueba final es la despedida de Faro~~ (sin prueba final, decisión de la persona, 10 de diciembre de 2026).

**Decidido por la persona (10 de diciembre de 2026), guiños** (`specs/easter-eggs.md`): el último paseo (E6b, sección 4.6b), escena nueva y corta entre el taller y la despedida, con el busto de Martí (IMG-006) y la tarja entera (`marti-moneda`), y el pensamiento *"Tantos años pasando por delante. Hoy la leí entera."*; el manual cuenta el contexto honesto de 1891 (sección 12, obligatorio). +0:20. **Cambiado el mismo día:** el busto y su tarja son tocables y opcionales, y el pensamiento sale solo si el jugador la lee; E6b cuenta 0:05 (total en la sección 4.0).

**Decidido por la persona (10 de diciembre de 2026), la ventana:** al empezar E3, la última mañana, una viñeta (IMG-007, sección 4.3) antes de la pantalla de las 9:00, con *"Miércoles, el último día. Temprano, una vuelta por el barrio."* y el pensamiento *"Aquí había gente que decía lo que pensaba."* La imagen ya existe (antes era del capítulo 3, que la deja). +0:10 (total en la sección 4.0).

**Tercera versión (decisiones de la persona, 10 de diciembre de 2026, con la sexta versión de la spec 08):**
- **La cajita llega de dos maneras** (`cajita_modo: stored | temporary`) y **siempre con contraseña extra**. E5 (abrirla para comprobar la dirección), E6 (comprobar la chapa y la contraseña, y dejarla vacía) y E11 (recuperarla y conectarla) tienen una rama para cada manera.
- **Sin "Borrar la cajita" propio:** con PIN se usa **Restablecer**, como en el capítulo 8 y en el programa real; sin guardar, ya va vacía. "Comprobar la copia" no es un menú: se entra sin guardar y Naranjita dice *"Es tu Cajita."*
- **Conectar por cable**, no por QR.
- ~~**La contraseña extra protege la chapa si alguien la encuentra; nunca es un señuelo** ante un control o una aduana (`tone.md`). Pedrito: si te obligan, se da también.~~ **Cambiado en la quinta versión:** se enseña la contraseña extra de señuelo.
- **Rolando**, una línea en E7: Pedrito le dejó la cajita como la suya, sin guardar.
- **Título:** "Faro". **Duración:** ≈ 30 minutos, aceptada.

**Cuarta versión (10 de diciembre de 2026), revisión de la tercera y decisiones de la persona:**
- **"Lo que no se ve, no se pide" se sustituye** (chocaba con `tone.md`). Pedrito: *"Por eso la cajita va vacía. Lo que no llevas, no te lo pueden pedir."* Manual y sección 8.2: *"Por eso conviene llevar poco encima: la cajita vacía y el teléfono con lo del día."* Objetivo 6: *"en un viaje se lleva encima lo mínimo"*. Se mantiene *"Tu vida vale más que tus sats."* (el resto, cambiado en la quinta versión).
- ~~**"Si te preguntan qué es, di la verdad."**: en Pedrito (E6, una línea más) y en el manual.~~ Sustituida en la quinta versión por la línea de la plaquita para cacharrear.
- **Restablecer, con PIN:** primero se desenchufa y se vuelve a enchufar, para cerrar lo abierto sin guardar; después, Opciones › Dispositivo › Restablecer (E6 y su pista).
- Faro sale en E1, E3, E5 y E8; Balsa, preinstalada desde el Prólogo; la línea de Pedrito sin el nombre repetido; el papel, *"en otro bolsillo, lejos de la chapa"*; Hal Finney, 10 de enero de 2009; el huevo de pascua de Faro, como propuesta.
- **Documentos:** `docs/curriculum.md` y `docs/game-design.md` marcan la propuesta de esta spec (pregunta 1), sin aprobarla.
- **Duración:** ≈ 30:28 con PIN y ≈ 29:27 sin guardar (sección 4.0).

**Quinta versión (10 de diciembre de 2026), decisiones de la persona sobre el final:**
- **El mensaje:** *"la idea es que no te entregues, que seas soberano y que bitcoin te ayude a eludir sanciones"*; *"es lo único que no te pueden quitar"*. Las sanciones son dos: el bloqueo de fuera (el servidor de la cajita, capítulo 8; E11 lo recuerda) y los controles de dentro (el límite de efectivo, E1 y E9). **Sin nombrar al gobierno:** lo dice la escena de la aduana y el pensamiento *"Lo mío va en la cabeza. Es lo único que no te pueden quitar."* (E9; elegido ahí, y no en Pedrito, porque llega justo después de ver el sobre de la señora en la bandeja).
- **`tone.md`:** se quita la regla que prohibía enseñar señuelos o *"instrucciones para engañar un control"*; la sustituye la de la contraseña extra de señuelo, con la vida primero y sin nombrar al gobierno.
- **La chapa no viaja:** se queda en Cuba, *"escondida en casa con alguien de confianza"*; **las 12 palabras viajan en la cabeza**. Se rehacen "La maleta" (montón nuevo, "Se queda"), la decisión de E6 (una sola buena; los frenos, con Pedrito delante), el minijuego 2 (paso "De memoria") y el 3 (de memoria, con el recuerdo que dibuja el motor). Quién guarda la chapa y el papel: propuesta en la pregunta 4.
- **La cajita va vacía** y, si preguntan, es lo que es: *"Pedrito: Una cosa más. Si te preguntan qué es la cajita, es lo que es. Una plaquita para cacharrear. Hasta jueguitos le puedes poner."*
- **La contraseña extra de señuelo** (*"aquí enseñamos lo de la palabra señuelo"*), en la versión de **dos contraseñas** (ajuste de la persona el mismo día): las 12 con la de señuelo abren **la pequeña**, con 720 sats; con la de verdad, la cajita. La pequeña se crea y se carga en **E6**, en el taller, con los 1 000 de la cadena del teléfono y la comisión baja. En el capítulo 8, Pedrito solo la anuncia (una línea). Las 12 sin contraseña abren una tercera wallet, vacía (manual).
- **"Tu vida vale más que tus sats"** se mantiene como límite: ante un peligro físico real, la vida primero.
- **Retoques de la revisión final:** los frenos de E6 llevan a Pedrito delante; la numeración de E12.
- **Duración:** ≈ 35:51 con PIN y ≈ 35:24 sin guardar (sección 4.0).

**Sexta versión (10 de diciembre de 2026), revisión de la quinta y decisiones de la persona:**
- **La aduana cambia** (*"en la aduana no revisan el teléfono tan así"*; *"la cosa es pasar desapercibido"*). Al jugador no le piden el teléfono abierto ni le miran la wallet ni las fotos: le preguntan por el efectivo, enseña los billetes del camino y pasa sin llamar la atención. Se mantiene la señora, a la que le cuentan los billetes porque lleva más de lo permitido, y el pensamiento *"Lo mío va en la cabeza. Es lo único que no te pueden quitar."* Se ajustan el resumen, el objetivo 6, la maleta, P1, E11, las secciones 8, 12, 13 y 14 y los criterios.
- **Los mensajes del jugador a Faro en E5 y E8 se quedan como están** (la revisión proponía no decir dónde está la chapa por Susurro; la persona: *"es bueno los consejos de Rolando, pero si no das razón, pues no"*).
- **La chapa se le da a Rolando aparte**, antes de que lleguen los demás (E7).
- **El señuelo, sin prometer de más:** Pedrito dice *"Si se la cree, se lleva…"* (E6, dos líneas); el manual y los criterios, igual.
- **El papel de la de señuelo** no va en la cartera ni a la vista: *"va bien guardada"*. Pedrito: *"Esa sí la puedes apuntar, bien guardada. Si te la piden, es la que das."*
- **La frase fuerte de Rolando** pasa de TeVeoTodus (E1) al portal (E7).
- **Documentos:** `docs/curriculum.md` (fila y objetivo 9) y `docs/game-design.md` (fila 9) enseñan la propuesta al día, sin aprobar. `glossary.yaml`: **contraseña de señuelo** (borrador, capítulo 9, E6) y, en contraseña extra, *"vacía si no la llenaste tú"*.
- **Menores:** sin "prueba final" en la pregunta 1; la cita de la spec 08, literal; desenchufar al final de E5; la nota del botón de mandar todo; "tan al azar"; *"si olvidas la de verdad y pierdes su papel"*; la línea del manual sobre la puerta y la vida primero; *"Se lo dejo esta tarde, de camino."*; E7 y E9 recontadas; sin dos puntos en las líneas de Pedrito.
- **Sin efecto con la aduana nueva:** la pregunta de la revisión sobre la credibilidad de la pequeña frente al historial (pregunta 20) y la de borrar el chat con Faro antes de la aduana. Nadie mira el teléfono, así que el historial no se enseña y el chat no corre peligro en la puerta.
- **Pendiente de la persona, sin aplicar:** la hoja de Naranjita (se queda o viaja; sección 5, tarjeta 8, y E6, paso 9) y la redacción de "esquivar los controles de dentro" (sección 8.1 y `tone.md`).
- **Duración:** ≈ 35:25 con PIN y ≈ 34:58 sin guardar (sección 4.0).

### 16.2 Abiertas (para la persona; con recomendación)

1. **El objetivo y la fila 9 del currículo.** La idea nueva deja fuera "juntar las 12 palabras y mover el premio de una semilla comprometida" (ya estaba en rediseño desde el capítulo 3, decisión 12). **Recomendación:** fila 9 = *"Llevarte tu dinero contigo con todo lo aprendido; la estafa del cebo; el paso a una wallet de verdad"*, minijuegos *"La maleta", "La chapa entera", "Las palabras viajan"*; quitar de `game-design.md` la "Mecánica de las 12 palabras" (o dejarla como idea descartada). Lo de "mover fondos de una semilla comprometida" queda en el manual y en P5 del capítulo 3 (y en la pregunta 7, si se quiere jugable).
2. **"Añadir liquidez al canal".** Técnicamente, *añadir liquidez* puede ser dos cosas: **(a) meter más sats tuyos en el canal** (abrir otro o ampliarlo con *splicing*): sirve para **mandar** más por Lightning, pero pone más dinero en el teléfono, que es justo lo que se revisa y se pierde en un viaje; y en el juego "el cubo no crece" (glosario, capítulo 4). **(b) Tener hueco para recibir** allá: eso sí tiene sentido, y **se consigue solo al mandar lo grande a la cadena**: el cubo se vacía y crece "Puedes recibir" (de 1 167 a 7 727). **Recomendación:** sustituir "añadir liquidez" por **mover lo grande a la cadena**, y enseñar (b) con el pensamiento de E5 y P3; (a), solo en el manual.
3. **La cajita: ¿vacía para viajar?** Con PIN, la decisión de E6 (Restablecer y llevarla vacía ✔; llevarla con su PIN o dejársela a Pedrito, frenadas). Sin guardar, ya va vacía y no hay decisión. **Recomendación:** así; la recuperación al llegar es el clímax del capítulo. `# REVISAR` si un aparato hecho a mano puede llamar la atención en una aduana; la historia no lo muestra.
4. **¿Quién guarda la chapa y quién el papel?** **Decidido** (quinta versión): las palabras viajan en la cabeza y la chapa se queda en Cuba. **Propuesta, a confirmar:** **la chapa, con Rolando** (sabe lo que es, ya esconde la suya y sale en E7 para recibirla: *"Va con la mía, bien escondida. Sin tu contraseña, no abre nada tuyo."*) y **el papel de la contraseña de verdad, con la abuela**, en otra casa (no sale ni habla; un pensamiento en E6). Así ninguno de los dos tiene lo del otro. Alternativa: la chapa, con la abuela (*"en casa"*, que es lo que dijo la persona), y el papel, con Rolando; pero la abuela no sale en la historia y la entrega no se vería.
5. **El Agente del cebo** en este capítulo (no lo pidió la persona). Cierra los ganchos de los capítulos 3 y 7 y encaja con la historia (quien emigra con pesos que no salen es presa fácil). **Recomendación:** dejarlo, corto (≈ 45 s).
6. **Faro: el silencio, quién es y "Corriendo Bitcoin".** **Recomendación:** no revelar nunca quién es; solo "Enviado" sin respuesta. **Abierto para la persona:** el estado *"Corriendo Bitcoin"*; la revisión recomienda usarlo **solo si ya salía antes** en el juego (como huevo de pascua de capítulos anteriores), para que aquí no se lea como un mensaje de Faro.
7. ~~**El teléfono "comprometido" en la aduana.**~~ **Sin efecto** (sexta versión): en la aduana no le piden el teléfono al jugador. (Texto anterior: Estuvo abierto en otras manos; las palabras de Naranjita se pueden ver desde sus Ajustes. ¿Se juega mover lo del teléfono a una wallet nueva al llegar (el antiguo objetivo del capítulo 9)? Coste: ≈ 3 minutos y una wallet nueva con su hoja. **Recomendación:** no jugarlo; un pensamiento en E9 (*"Por eso solo llevaba lo del día"*) y el manual: *"si tu teléfono estuvo abierto en otras manos, mueve lo que tenía a una wallet nueva"*. (Volver a añadir la cajita como "solo mirar" ya está en E11.))
8. **¿A quién despiertas? (abierta, para la persona).** La revisión señala que Yosvany ya tiene Naranjita y sats desde el capítulo 7 y que Mercy usa LaChispa: ninguno está "dormido". Opciones:
    - **El hijo de Rolando:** vive fuera, como el jugador ahora; Rolando lo nombra en E7 (*"Dile a mi hijo…"*) y fue quien perdió los 100 dólares en Happy Pay (capítulo 5). Personaje nuevo que nunca habla antes (se le daría `from` en TeVeoTodus, sin entrar en el canon).
    - **Tía Marta:** en Cuba, presume en el grupo pero no sabe lo que es; su lección pendiente es la privacidad (capítulo 7), y *"Aquí no. Instala Susurro."* le cae justo.
    - **Yosvany, preguntando por la cajita:** ya despierto a medias; el jugador le abre la siguiente puerta (la fortaleza), no la primera. Menos espejo del Prólogo.
    
    **Recomendación del autor:** Tía Marta (el espejo más limpio: está dormida y en Cuba). La de la revisión: decidirlo la persona entre las tres.
9. **La web real de una wallet en el navegador** (pregunta pendiente del capítulo 7): ¿excepción a `.kvola`? **Recomendación:** no. El paso a una wallet real va **fuera de la historia** (tarjeta final, "Apps de verdad" y manual); el navegador del juego sigue sin dominios reales.
10. **La revisión del teléfono en la aduana.** **Decidido por la persona** (10 de diciembre de 2026): no se la hacen al jugador, que pasa sin llamar la atención; a la señora le cuentan los billetes. (Texto anterior: Si no se puede confirmar que pasa (`# REVISAR`), o si la persona la ve arriesgada (pregunta 13). **Recomendación:** dejarla si se confirma que ocurre; si no, que se la hagan a la señora de delante y al jugador solo le cuenten el efectivo.)
11. ~~**La prueba final:** `same_as: diagnostic` en vez de copiar las preguntas.~~ **Cerrada** (decisión de la persona, 10 de diciembre de 2026): no hay prueba final. (Texto anterior: **Recomendación:** sí. **Abierto para la persona:** tras la comparación, una línea por pregunta fallada **"Repasa: capítulo N"** (sin enseñar la respuesta correcta). La revisión la recomienda: orienta sin examinar y lleva al manual de ese capítulo. Coste: una pantalla más del motor.)
12. **El indicador se apaga** al vaciar TuZona (*"Ya no tengo nada que se derrita."*). Cambia una regla fija del juego (el indicador acompaña siempre). **Recomendación:** sí; es el cierre del indicador.
13. **Riesgo de distribución** (lo pide la persona). Un capítulo con crítica dura a la aduana y a quienes controlan el dinero puede (a) **no pasar** la revisión de la tienda cubana de apps, o hacer que retiren el juego entero; (b) **poner en riesgo a quien lo juega** si le revisan el teléfono en la vida real, por ejemplo en una aduana y encuentran un juego que critica el control y enseña a sacar dinero; (c) poner en riesgo a quien lo reparte en talleres. Opciones:
    - **A. Una sola versión, dura, como está.** Fiel a la decisión. Se reparte fuera de la tienda (Zapya, Telegram, USB, GitHub), como ya dice el currículo.
    - **B. La dureza en los hechos, no en los discursos** (lo que ya propone la sección 8.1): la escena de la señora dice más que cualquier frase, y no hay eslóganes que copiar o señalar. Ya aplicado en parte: queda **una frase fuerte por personaje** (Faro en E1 y Rolando en E7); si hiciera falta, se podrían quitar también esas dos sin perder la postura.
    - **C. Dos versiones del APK:** completa (fuera de la tienda) y otra sin el capítulo 9 o con un capítulo 9 suave para la tienda. Doble trabajo y dos verdades.
    - **D. El capítulo 9 como historia descargable** (menú, sección 6) más adelante. Retrasa el final.
    - Además, en cualquier opción: un nombre e icono de la app neutros en el teléfono real; "Borrar la partida" ya existe en el menú; el manual (que es un PDF aparte) puede llevar la parte más política, fuera del APK.
    
    **Recomendación (del autor y de la revisión): A + B,** **abierta para la persona.** Mantener la postura, con los hechos delante y **una sola frase fuerte por personaje** (ya aplicado); repartir fuera de la tienda; nombre e icono neutros; no subir este capítulo a la tienda cubana sin consultarlo. `# REVISAR` la política de contenidos de la tienda y la normativa sobre activos virtuales. Que decida la persona, que conoce el terreno.
14. **Graduación y certificado:** el currículo habla de "graduación" y `architecture.md` de un certificado. **Recomendación:** sin certificado en el APK (se puede saltar); la tarjeta final es la graduación (sin comparación desde el 10 de diciembre de 2026); un certificado, si acaso, en los talleres.
15. **Duración (≈ 35:25 con PIN; ≈ 34:58 sin guardar).** **Aceptada por la persona** la de la tercera versión (≈ 30:17 y ≈ 29:22, 10 de diciembre de 2026); la cuarta sumó 0:11 o 0:05, la quinta, ≈ 5:23 o ≈ 5:57 (la pequeña es lo que más pesa), y la sexta resta 0:26. Si se quiere aligerar, por orden: quitar "De memoria" (0:40; la pequeña no se puede juntar con "La chapa entera", porque cada entrada lleva una sola contraseña extra); después, las versiones mínimas de "La chapa entera" (4 filas) y de "La maleta"; quitar el Agente del cebo; la compra en Mostrón con menos pasos (sin calificar).
16. **La portada** `08-the-fortress/IMG-005` (amanecer, ventanas naranjas, faro al fondo) para el capítulo 9, "Faro". **Recomendación:** dejarla como está.
17. **El alias de Mostrón** de E3: **manatí-bonachón** o **flamenco-elegante** (de la lista de decorado, sin guiños desde el 9 de diciembre de 2026). **Recomendación:** manatí-bonachón.
18. **El faro de la ventanilla (IMG-004):** ¿el Morro reconocible, como `00-prologue/IMG-009` (excepción consciente), o un faro genérico? **Recomendación:** reconocible, con la misma excepción: es el último vistazo y cierra el Prólogo.
19. **¿Tía Carmen se dibuja** por primera vez (antebrazos en IMG-005)? **Recomendación:** sí, con una seña que se decida al encargar la imagen.
20. **Cuánto lleva la pequeña.** Propuesta: **720 sats**, los 1 000 de la cadena del teléfono menos la comisión baja (así no se toca lo del día y se repasa la comisión según la prisa). Es poco frente a 11 440: creíble como "lo que me quedaba", pero quien sepa algo puede sospechar. Alternativa: mandarle 1 500 desde Lightning (por un intercambio, como en E5) y dejar los 1 000 en el teléfono; lo del día bajaría a 293 en Lightning. **Recomendación:** 720; el manual dice que, con dinero de verdad, la pequeña tiene que ser creíble para quien la mire. La duda de la revisión sobre su credibilidad frente al historial del teléfono queda **sin efecto** con la aduana de la sexta versión: nadie mira el teléfono.

### Imágenes necesarias (resumen)

- **IMG-001** · E2 · fondo de "La maleta": la cama con la maleta abierta y vacía, de día.
- **IMG-002** · E7 · la despedida: el portal sin corriente, la lámpara, antebrazos de los vecinos levantando tacitas de café.
- **IMG-003** · E9 · la aduana: mostrador frío, antebrazos de un funcionario sin insignias, bandeja con un sobre de billetes; desaturada.
- **IMG-004** · E10 · desde la ventanilla del avión: la costa de noche y un faro con su haz naranja.
- **IMG-005** · E11 · la llegada (`-m`, `-f`, `-n`): la mesa de Tía Carmen, sus antebrazos con el café, las manos del jugador con la cajita (sin chapa).
- **IMG-006** · E6b · el último paseo: el parquecito a la caída de la tarde, el busto genérico de Martí en un pedestal blanco y cuidado, con la tarja lisa; sin texto ni emblemas.
- **IMG-007** · E3 · la ventana, a primera hora: un cuarto vacío tras una reja abierta, pizarra borrada, silla, escritorio y un ventilador azul quieto (ya hecha).
