# Spec del capítulo 5: "El apagón"

> **Aprobada el 9 de diciembre de 2026** (borrador y revisión del 9 de diciembre de 2026). Las decisiones están en la sección 16.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/05-the-blackout/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 4 ([04-the-lightning.md](04-the-lightning.md) es también borrador); aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Depende del capítulo 4, todavía sin aprobar.** Lo que se hereda de él (Naranjita 1.3 con Lightning, unos 5 500 sats en Lightning y 10 000 en la cadena, Tomás, Mercy con LaChispa, la portada `04-the-lightning/IMG-004`) va marcado con `# REVISAR cap. 4` y se ajusta cuando se apruebe.

## 1. Resumen

El capítulo 4 cerró con Faro: *"¿Y si un día no hay ni datos?"* Ese día llega esa misma semana: **se cae el sistema eléctrico de todo el país**. Primero la corriente; horas después, cuando se agotan las baterías de las antenas, **los datos**.

1. **La burla** (idea de la persona). Primera noche del apagón, en el portal de Rolando. Mayra cuela en un fogón de carbón el café que vende Mercy. El jugador quiere pagar el suyo con Naranjita: *"Sin conexión"*. Lightning no funciona sin internet, y LaChispa tampoco. **Yosvany y Rolando se ríen**: *"¿Y tu Bitcoin ahora?"*, *"Sin internet eso es un adorno."*, *"Estás loco"* / *"Estás loca"* / *"Eso es una locura"*. El jugador no discute. Entonces **llega Yunior** (guía local, pregunta 1), pide un café y **lo paga con un papelito con un QR**: un **vale de ecash**. Mercy lo mira raro y lo acepta. Nadie gana una discusión: lo ven funcionar.
2. **Una rayita de datos.** A las 6:40 de la mañana (eco del Prólogo) vuelven los datos un rato. Llegan de golpe los mensajes de Faro. El jugador le cuenta lo del vale. Faro explica, con una analogía honesta, **qué es una mint y qué es ecash**, y avisa: **confías en la mint**. Siguiendo a Yunior, el jugador instala **Marañón** (la wallet de fichas del juego, distinta de Naranjita) desde Apklisto, añade **la mint La Esquina**, la que usa todo el barrio, y **carga 2 500 sats en fichas** pagando una factura con su Naranjita. Mercy carga fichas para dar vuelto. Rolando, que se rio anoche, recibe en "dólares en fichas" los 100 dólares que su hijo le manda desde fuera pagando la factura de Kiko. Mercy publica la foto de su vale preguntando cómo se canjea, y se le acaban los datos. Los datos se van otra vez.
3. **La cuadra a oscuras** (minijuego 1, plano "escena"). Segunda noche. Con la linterna del teléfono, el jugador recorre la cuadra y **paga sin conexión, de teléfono a teléfono**: el carbón de Yunior y el café de Mercy (sin conexión no se pueden partir las fichas: paga de más y Mercy le da el vuelto en un vale de papel y unas fichas sueltas). Rolando le enseña sus "dólares que no se derriten". Al fondo, **la única ventana con luz: la casa de Kiko**, el de los paneles solares, donde vive la mint. Yosvany, que se burlaba, pregunta bajito: *"¿Eso cómo se instala?"*
4. **Vuelven los datos** (minijuego 2, plano "mesa"). Por la mañana, en el portal de Rolando, cada uno **canjea sus vales**. El jugador canjea el vale de Mercy y **pasa 500 de sus fichas a Naranjita** (llegan 498: la comisión sale de las fichas); deja 500, para el pan. El vale que Mercy enseñó en el grupo con una foto **ya se lo cobró otro**: el QR de un vale es el vale. Faro, por Susurro: la **privacidad** de las fichas, y *"lo que no vayas a gastar hoy, a tu wallet"*.
5. **El giro: la mint desaparece.** Por la tarde, Marañón no conecta con La Esquina. La ventana de Kiko está a oscuras; su puerta, cerrada. Nadie sabe por qué. **Rolando pierde sus 100 dólares en fichas.** Yunior pierde lo que cobró esa mañana: poquito. El jugador, los 500 del pan.
6. **Faro lo ordena:** las fichas fueron útiles de verdad en el apagón, y **eran promesas de la mint**. *"Poco, y por poco tiempo."* Los "dólares en fichas" (stable sats) valían lo mismo en dólares **mientras Kiko pagara**.
7. **Cierre.** Rolando quiere tener algo suyo de verdad: *"¿Y dónde se compran sats sin dejárselos guardados a nadie?"* Gancho del capítulo 6, "La plaza".

**Duración:** objetivo 15 minutos; la estimación da unos 15:30–16:00 (ver §4).

**El mes se hereda** (`salto`). Solo cambia el indicador. No hay frases por mes.

**Regla de ritmo:** la del Prólogo. Nada avanza solo por tiempo; los minijuegos no tienen cronómetro. Las únicas esperas son de interfaz: "Comprobando con la mint…" (≈ 1 s) y la animación de pago.

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. Las pérdidas son de verdad dentro de la historia. Marañón › Ajustes › Acerca de, Naranjita › Ajustes › Acerca de y el manual cuentan que los sats no tienen valor real.

**Faro solo sabe lo que el jugador le cuenta** y **sin datos no hay Faro**: Susurro necesita internet. En las dos noches de apagón el jugador está sin Faro; aprende de Yunior y de lo que ve. Faro vuelve con los datos (E2, E4, E6).

**La burla se responde con hechos** (pregunta 3): el jugador nunca gana una discusión ni humilla a nadie. Yosvany y Rolando se ríen como se ríe cualquiera en un apagón, con humor de portal; los dos acaban usando las fichas. Nadie dice "te lo dije", tampoco cuando Rolando pierde.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *pagar sin internet con Cashu, y saber qué riesgos tiene confiar en una mint.*

Al terminar el capítulo, el jugador:

1. **Sabe que Lightning necesita conexión** (quien paga y quien cobra) y que, en un apagón sin datos, ni Naranjita ni una wallet de custodia como LaChispa pueden pagar por Lightning. *Se comprueba:* lo vive en E1.
2. **Explica qué es una mint y qué es ecash:** la mint guarda los bitcoins y a cambio da fichas (ecash) que se pasan de mano en mano; quien tiene las fichas puede cambiarlas por bitcoins en esa mint. **Los bitcoins los tiene la mint: confías en ella.** *Se comprueba:* P1 (sección 9).
3. **Carga fichas y paga sin conexión, de teléfono a teléfono,** con un QR. *Se comprueba:* E2 (cargar) y minijuego 1 (pagar sin datos).
4. **Sabe el riesgo de cobrar sin conexión:** quien recibe fichas sin internet no puede saber si ya se gastaron en otro sitio hasta que la mint las compruebe; vale la primera vez que llegan a la mint. Por eso, sin conexión, se cobra poco y a gente de confianza. *Se comprueba:* lo dice Yunior en el minijuego 1; P2.
5. **Usa un vale de papel con QR y sabe que es al portador:** quien tiene el papel, o una foto de su QR, tiene las fichas; al recibirlo, se canjea en cuanto haya conexión, y el QR no se enseña. *Se comprueba:* canjea el vale en el minijuego 2; lo ve con la foto de Mercy; P3.
6. **Sabe qué privacidad dan las fichas y cuál no:** la mint firma "a ciegas" y no puede unir quién cargó las fichas con quién las cobró; pero sabe cuánto entra y cuánto sale, y guarda los bitcoins. *Se comprueba:* Faro en E4; repaso en el manual.
7. **Sabe qué son los "dólares en fichas" (stable sats) y su riesgo:** fichas que la mint promete pagar por su valor en dólares; no se derriten con el precio, pero dependen por completo de que la mint pague. *Se comprueba:* P4.
8. **Saca de la lección la regla:** en fichas, **poco y por poco tiempo**; lo que no vas a gastar pronto, a una wallet propia. Si la mint desaparece, sus fichas no valen nada y nadie las devuelve. *Se comprueba:* lo decide en el minijuego 2 (dejar solo 500 y pasar el resto) y P5.

**Fuera del alcance:** cómo se monta una mint; varias mints a la vez y el cambio entre mints (solo el manual); bloquear fichas a una clave (P2PK), comprobación de firmas sin conexión (DLEQ) y NFC (solo el manual, # REVISAR); comprar o vender sats por pesos (capítulo 6); estafas con mints falsas (capítulo 7). El juego **no da ningún precio de bitcoin** ni dice que vaya a subir. Los "dólares en fichas" no se presentan como inversión.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 5 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja. |
| `guide` | **Faro**, en Susurro, solo cuando hay datos: E2, E4 y E6. |
| `system` | Narración de viñetas y avisos; voces con raya (*"Yunior: —…"*). Con `from`, los vecinos y Kiko en TeVeoTodus. |

**Yunior** (**guía local**, pregunta 1): el del pollo del capítulo 1. Ahora vende carbón y lo que aparezca en su portal, y desde hace meses **cobra en fichas** cuando no hay datos. Práctico, sin teoría: *"Yo cobro en fichas. Poquitas. Y en cuanto hay datos, las paso a mi wallet."* Es el primero que dice la regla del capítulo y el que menos pierde. Seña de siempre: **gorra de visera doblada** y **reloj de pulsera barato**; sus manos ya están en el kit con las posturas de entrega. De espaldas o de perfil en las viñetas.

**Kiko** (nuevo, **no sale nunca**): el de la casa con paneles solares, al fondo de la cuadra. Lleva **la mint La Esquina**: como nunca se le va la luz, su servidor sigue encendido en los apagones. Escribe en el grupo solo en E2 (`system` con `from: Kiko`) y después, nada. **No es un Agente ni se presenta como estafador**: **nadie sabe por qué desaparece** (decidido por el director; pregunta 4). Avatar en el grupo: un panel solar como icono plano gris (`sign-kiko`, pregunta 11).

**Vecinos** (por su seña):
- **Yosvany** (cubilete de cuero; anillo): el bromista. Se burla en E1 (*"Sin internet, eso es un adorno."*) y en E3 pregunta bajito cómo se instala. En E7 vuelve a preguntar, después del giro, y el jugador le da la regla.
- **Rolando** (taza de peltre; manga de cuadros): se burla en E1 desde la desconfianza (*"Yo, lo mío, en dólares."*). En E2, su hijo le manda 100 dólares desde fuera **pagando la factura de Kiko**, y Rolando los guarda en "dólares en fichas" de La Esquina, porque *"no se derriten"*. Lo pierde todo en E5. Se le trata con respeto: nadie le culpa.
- **Mercy** (jaba de malla; uñas pintadas): cuela y vende café. Usa LaChispa (capítulo 4, # REVISAR cap. 4), que sin datos tampoco le funciona. Acepta el vale de Yunior en E1; en E2 instala Marañón, carga fichas para dar vuelto y compra a Yunior dos vales de 500. Publica la foto del vale de Yunior preguntando cómo se canjea y se queda sin datos: alguien se lo cobra.
- **Mayra** (libreta con elástico; pulsera de cuentas; moño): en E1 cuela en el fogón del portal de Rolando el café que vende Mercy (así sale en IMG-002, ya aceptada); no habla en esa viñeta. En el grupo, la noticia del apagón y, en E5, pregunta por Kiko.

**Voz de Faro:** la de siempre. Llega tarde, con mensajes acumulados, y no consuela de más. En E6 no culpa ni a Kiko ni a Rolando: ordena. Nunca habla de sí con género.

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Susurro | Instalada (heredada) | Solo con datos: E2, E4, E6. Sin datos, los mensajes del jugador se quedan con el reloj de "sin enviar" (sección 8). |
| TeVeoTodus | Instalada | Grupo del barrio: el apagón (E1), Kiko y la mint (E2), la foto del vale de Mercy (E2), "¿alguien sabe de Kiko?" (E5). |
| Apklisto | Instalada | E2: instalar **Marañón** (solo con datos). |
| **Naranjita** | Heredada **1.3** (Lightning), sin cambios | E1: Pagar → *"Sin conexión"*. E2: paga la factura para cargar fichas. E4: recibe las fichas que el jugador pasa a ella. # REVISAR cap. 4 |
| **Marañón** (nueva) | Se instala en E2 | La wallet de ecash: mints, fichas, cargar con Lightning, pagar sin conexión con QR, escanear vales, pasar a Lightning. Sección 7. |
| TuZona, Ajustes | Instaladas | No hacen falta. TuZona, sin conexión, como siempre. |

**ElCaju y Cashu:** Cashu es el protocolo real de ecash y **ElCaju** es una wallet real de Cashu: los dos se nombran en el manual. **Marañón** es la wallet de fichas del juego, distinta de Naranjita: sigue los flujos de una wallet Cashu, con nombre, icono y diseño propios (decidido, pregunta 2). En la historia nadie dice "Cashu": se dice "fichas" y, una vez, "ecash" (Faro, E2).

## 4. Flujo completo

```
E1 Primera noche (IMG-001 → IMG-002) → Naranjita "Sin conexión" → la burla → Yunior paga el café con un vale de papel
E2 Una rayita de datos (6:40) → Faro: mint y ecash, P1 → grupo: Kiko y La Esquina → instalar Marañón → añadir la mint → cargar 2 500 con Naranjita → Mercy carga fichas para el vuelto → Rolando, los dólares del hijo → la foto del vale de Mercy → se van los datos
E3 Segunda noche → minijuego 1 "La cuadra a oscuras" (IMG-003): Yunior (carbón, P2 de Yunior), Mercy (café y vuelto en vale), Rolando (dólares en fichas), la ventana de Kiko, Yosvany
E4 Vuelven los datos → Faro (privacidad, "lo que no vayas a gastar hoy, a tu wallet") → minijuego 2 "Los vales" (mesa): canjear el vale, el vale de Mercy ya cobrado, P3, dejar 500, pasar 500 a Naranjita a mano (llegan 498)
E5 La mint no contesta → grupo: "¿alguien sabe de Kiko?" → viñeta IMG-004 (la puerta de Kiko) → Rolando
E6 Faro lo ordena: P4, P5, "poco y por poco tiempo"
E7 Cierre: Yosvany vuelve a preguntar → Rolando, el gancho → "Fin del capítulo 5" → portada del capítulo 6 (IMG-006)
```

Duración orientativa: E1 2:15 · E2 3:15 · E3 3:30 (minijuego) · E4 3:00 (minijuego 2:15) · E5 1:15 · E6 1:30 · E7 0:45. **Total ≈ 15:30.** Con la pista larga de la escena (jugadores que tardan en encontrar los portales), hasta 16:30.

**Orden de recorte** si las pruebas pasan de 16: (1) la parada de Rolando en el minijuego 1 (sus dólares en fichas se cuentan solo en E2); (2) IMG-001 (E1 empieza en el portal); (3) la conversación de privacidad de E4 pasa al manual; (4) Yosvany en E7. **No se recortan:** la burla y el vale de Yunior, cargar fichas, pagar sin conexión, el vuelto en vale, el vale de Mercy ya cobrado, pasar a Naranjita, la desaparición de la mint ni "poco y por poco tiempo".

No hay derrota ni bucle. Los minijuegos no se pierden. **Las pérdidas son fijas** (pregunta 6): el jugador pierde siempre los 500 del pan; Rolando, sus 100 dólares en fichas; Mercy, su primer vale (Yunior se lo repone).

### 4.1 E1 — Primera noche

1. **Viñeta IMG-001** (prescindible): la cuadra al atardecer; se apagan a la vez las ventanas, las del barrio y las del fondo. `system`: *"Esa semana se cae el sistema eléctrico. El de todo el país."* · *"La cuadra que arregló el transformador se queda a oscuras como todas."* (callback del capítulo 4, # REVISAR cap. 4)
2. **Pantalla de inicio** (19:40, 52 %). Indicador. Banner de TeVeoTodus, *Grupo del barrio*, Mayra: *"Dicen que es todo el país. Que no hay para cuándo."* · Yunior: *"Tengo carbón. Paso por el portal de Rolando."* Pensamiento: *"Café, aunque sea. Mercy vende en el portal de Rolando."*
3. **Viñeta IMG-002**: el portal de Rolando de noche, con la lámpara recargable (la del capítulo 1); Mayra cuela en un fogón de carbón; Yosvany y Rolando sentados (de espaldas o de perfil, por su seña). Mercy, que vende el café, está en el portal pero fuera del encuadre: sus líneas siguen siendo suyas. `system`:
   - *"Mercy: —Café, 500 sats. Por LaChispa… si hubiera datos."* (mismo precio las dos noches; sin precio en pesos, para no dar un cambio de bitcoin)
   - *"—Te lo pago con Naranjita."*
4. **Naranjita** → Pagar → Escanear → *"Sin conexión. Lightning necesita internet para pagar y para cobrar."* (texto del motor). Pensamiento: *"Ni una rayita."*
5. Viñeta IMG-002 otra vez, **la burla** (sin `await`, todo `system`):
   - *"Yosvany: —¿Y tu Bitcoin ahora? Sin internet, eso es un adorno."*
   - *"Rolando: —Yo, lo mío, en dólares. Debajo del colchón no se va la señal."*
   - *"Yosvany: —Estás loco con eso."* (`m`) / *"Estás loca con eso."* (`f`) / *"Eso es una locura."* (`n`)
   - *"Mercy: —A mí LaChispa tampoco me abre. Ni pa' cobrar."*
   - Pensamiento: *"No digo nada. Ahora mismo, tienen razón."* (pregunta 3: no hay opción de discutir)
6. **Yunior llega** (misma viñeta, su gorra entra por el borde):
   - *"Yunior: —Mercy, ponme un café."* · *"Yunior: —Te lo pago con esto."*
   - *"Un papelito doblado. Con un cuadrito de puntos negros: un QR."* (el motor dibuja el vale sobre la viñeta, sección 13, punto 6)
   - *"Mercy: —¿Un papel? ¿Y eso qué es?"*
   - *"Yunior: —Fichas. 500 sats. Mañana, cuando haya datos, te las pasas al teléfono."*
   - *"Mercy: —¿Y si no valen?"* · *"Yunior: —Si no valen, te pago en pesos. Tú me conoces."*
   - *"Mercy lo mira. Lo guarda en la jaba. Mayra le sirve el café."*
   - *"Yosvany: —…"* (silencio, sin texto: un globo vacío con puntos suspensivos)
7. Pensamiento: *"Sin internet. Y pagó."* · *"Mañana, si hay datos, se lo cuento a Faro."* Objetivo: **Averigua cómo pagó Yunior**.

> **Exactitud:** un vale de papel es una ficha de ecash (un token de Cashu) impreso como QR. Quien lo tiene puede canjearlo en la mint; no hace falta teléfono para recibirlo, pero sí para canjearlo. Mercy acepta sin saber si ya se gastó porque conoce a Yunior: es justo el riesgo de cobrar sin conexión (sección 2, objetivo 4). # REVISAR con ElCaju si sus vales impresos siguen el formato de token estándar y qué tamaño de QR dan. **El QR que dibuja el motor es un token `cashuB…` con formato válido pero falso** (no se puede canjear en ninguna mint); **nunca un token real** en imágenes, textos ni guion (sección 13, punto 6).

### 4.2 E2 — Una rayita de datos

**App en pantalla:** pantalla de bloqueo (6:40, 31 %), con una rayita de cobertura. Sin indicador hasta Susurro.

1. Llueven banners (sin `await` salvo el último): Susurro, Faro, de anoche: *"¿Estás?"* · *"Se cayó todo, ¿no?"* · *"Cuando vuelvas, escribe."*
2. Susurro. Jugador: *"Anoche, sin datos, Naranjita no pagaba."* · *"Y Yunior le pagó un café a Mercy con un papel con un QR."* · *"Dijo que eran fichas."*
3. Faro, una idea por mensaje (la **analogía honesta**):
   - *"¿Has jugado en un parque de diversiones con fichas?"*
   - *"Das el dinero en la caseta y te dan fichas. Dentro, pagas con fichas, de mano en mano."*
   - *"Cuando te vas, devuelves las fichas y te dan el dinero."*
   - *"Eso es una mint. Guarda los bitcoins y te da fichas. Se llaman ecash."*
   - *"Las fichas pasan de un teléfono a otro sin internet. O en un papel."*
   - *"Pero mientras tanto, los bitcoins los tiene la caseta."*
4. Faro: *"Si le das 2 500 sats a la mint y te da fichas, ¿dónde están los bitcoins?"* → **P1** (sección 9).
5. Faro: *"Si la caseta cierra, las fichas son plástico."* · *"¿Quién lleva esa mint?"* · jugador: *"No sé. Le pregunto a Yunior."*
6. Banner de TeVeoTodus, *Grupo del barrio*: Yunior: *"Al que quiera fichas: Marañón, en Apklisto. Mint La Esquina, la de Kiko."* · Kiko: *"La Esquina funcionando. Con los paneles no se me va la luz. Fichas en sats y en dólares."*
7. Jugador a Faro: *"La lleva Kiko, uno de la cuadra con paneles solares."* · Faro: *"¿Lo conoces?"* · *"De vista."* · Faro: *"Entonces, poquito. Lo que vayas a gastar en el apagón."* Objetivo: **Instala Marañón y carga fichas**.
8. **Apklisto** → Marañón: mira quién la publica (`Equipo Marañón`) → **Instalar**. Pensamiento: *"Rápido, que la rayita se va."*
9. **Marañón** (sección 7): bienvenida → **Añadir una mint** → desde el enlace del mensaje de Yunior (`await: add_mint`); pensamiento: *"Es el de Yunior. Lo conozco."* → *"La Esquina · Fichas en sats y en dólares"* (la dirección de la mint, ficticia en un dominio `.invalid`: `https://mint.laesquina.invalid`). Aviso del motor (sección 7.2): *"La mint guarda los bitcoins de tus fichas. Si la mint desaparece, tus fichas no valen nada."*
10. **Cargar** → **2 500 sats** → *"Paga esta factura"* → **Copiar** → **Naranjita** → Pagar → **Pegar factura** → Resumen (2 500 sats, comisión pequeña, # REVISAR) → **Pagar** → vuelve a Marañón: *"Fichas recibidas: 2 500 sats"* (`await: mint_tokens`; las fichas, fijadas en el guion: sección 7.3). Pensamiento: *"2 500 sats de Naranjita, en fichas de La Esquina."*
11. Banners del grupo (sin `await`): Rolando: *"Kiko, el niño me quiere mandar 100 dólares desde fuera. ¿Lo de los dólares cómo es?"* · Kiko: *"Le paso una factura, la paga, y te los guardo en dólares. Valen lo mismo en dólares aunque el bitcoin suba o baje."* · Rolando: *"Ya la pagó. 100 dólares que no se derriten."* · Mercy: *"Ya tengo fichas para dar vuelto. Y dos vales de 500 que me vendió Yunior."* · Mercy: *"¿Y esto cómo se canjea?"* **con foto** del vale de Yunior de anoche: el QR se ve entero (`photo`, motor, sección 13, punto 6) · Mercy: *"Se me acabaron los datos. Después…"*
12. Pensamiento, mirando la foto: *"Se ve el QR entero."* Opciones: **Escribirle a Mercy** (*"Mercy, borra esa foto. Con el QR, cualquiera cobra el vale. Se canjea con Escanear."*) · **Dejarlo** (variable `aviso_mercy`). En las dos, el mensaje se queda con el reloj: **se van los datos** (línea `network: offline`, sección 13, punto 1). Barra de estado: sin rayita.
13. Pensamiento: *"Otra vez sin nada."* · *"Pero tengo fichas."*

> **Exactitud:** cargar fichas (en Cashu, *mint*) es pagar una factura Lightning a la mint; la mint firma fichas por ese importe (NUT-04). # REVISAR qué comisión muestra ElCaju al cargar. Una ficha publicada en una foto la puede cobrar cualquiera que lea el QR: es un token al portador. Los 100 dólares de Rolando entran así: Kiko le pasa una factura Lightning, el hijo la paga desde fuera y la mint apunta a Rolando fichas en dólares por ese valor. # REVISAR cómo fija el cambio una mint con unidad `usd`.

### 4.3 E3 — La cuadra a oscuras

Entero en la sección 5. Empieza a las 20:15 (48 %), segunda noche, sin datos.

### 4.4 E4 — Vuelven los datos

1. **Pantalla de bloqueo** (7:30, 23 %), dos rayitas. Banner de Susurro (Faro): *"¿Sigues sin datos?"* El mensaje a Mercy (si lo escribió) se envía solo: doble marca.
2. Susurro. Jugador: *"Anoche pagué el carbón y el café sin internet. De teléfono a teléfono."* · *"Mercy me dio el vuelto en un vale de papel y unas fichas sueltas."* · *"Yunior dice que a desconocidos no les cobra así."*
3. Faro: *"Yunior sabe."* · *"Sin datos, nadie puede preguntar a la mint si esas fichas ya se gastaron."*
4. **Privacidad** (recortable, pasa al manual): Faro: *"Las fichas tienen algo bueno."* · *"La mint las firma a ciegas: cuando Yunior las cobra, no sabe que eran tuyas."* · *"Ni sabe que compraste carbón, ni a quién."* · *"Pero sabe cuánto entra y cuánto sale. Y tiene los bitcoins."*
5. Faro: *"Ahora que hay datos: lo que no vayas a gastar hoy, a tu wallet."* · *"Y ese vale de papel, canjéalo ya."* Objetivo: **Canjea el vale y pasa tus fichas a Naranjita**.
6. Pensamiento: *"En el portal de Rolando hay sombra. Y todo el mundo con su teléfono."* → **minijuego 2** (sección 6).
7. Al terminar, pensamiento: *"En fichas, 500. Lo del pan."* · *"En Naranjita, 498 más."*

### 4.5 E5 — La mint no contesta

1. **Pantalla de inicio** (17:50, 64 %: hubo corriente unas horas). Marañón: banner del motor: *"No se puede conectar con La Esquina."* El saldo se ve en gris: *"500 sats · Mint sin respuesta"* (sección 7.4).
2. *Grupo del barrio* (banners, sin `await` salvo el primero): Mayra: *"¿A alguien le funciona la mint de Kiko?"* · Yunior: *"Desde el mediodía, nada."* · Mercy: *"Fui a su casa. Cerrada, con candado."* · Yosvany: *"Nadie sabe nada de Kiko. Ni los de su cuadra."* · Rolando: *"Kiko, contesta."* (sin respuesta: el chat de Kiko, con su último mensaje de E2)
3. **Viñeta IMG-004**: la puerta de Kiko al atardecer, con candado; en la azotea, los paneles. Delante, de espaldas, la gorra de Yunior y la manga de cuadros de Rolando. `system`: *"La ventana que nunca se apagaba, apagada."*
4. *"Rolando: —Los 100 dólares del niño. En fichas que ya no son nada."* · *"Yunior: —Yo perdí lo que cobré esta mañana. Poquito. Lo tenía contado."* · *"Rolando: —Yo lo puse ahí para que no se derritiera."* Silencio (globo vacío).
5. Pensamiento: *"Quinientos. Lo del pan."* · *"Se lo cuento a Faro."*

### 4.6 E6 — Faro lo ordena

Susurro (18:20, 60 %). Indicador.

1. Jugador: *"La mint de Kiko desapareció."* · *"Yo perdí 500. Rolando, los 100 dólares que le mandó su hijo."* · *"Pasé 500 a Naranjita esta mañana. Llegaron 498."*
2. Faro: *"¿Y esos 498?"* · jugador: *"Ahí siguen."* · Faro: *"Esos no dependían de Kiko."*
3. Faro, una idea por mensaje:
   - *"Las fichas te sirvieron. Dos noches sin datos, y comiste caliente."*
   - *"Pero cada ficha era una promesa de Kiko."*
   - *"No sabemos por qué cerró. Y da igual: las fichas valen lo que valga la mint."*
4. Faro: *"¿Y los dólares de Rolando?"* → **P4** (sección 9).
5. Faro: *"Huyó del peso que se derrite. Y se lo dejó guardado a otro."* · *"No es culpa suya querer algo que no se derrita."*
6. Faro: *"Entonces, ¿qué haces con las fichas desde hoy?"* → **P5**.
7. Faro: *"Poco, y por poco tiempo."* · *"Como Yunior: lo que se gasta en el apagón. Lo demás, en tu wallet."* · *"Y con una mint que conozcas, y poco. Conocer no es garantía."*

### 4.7 E7 — Cierre

1. Banner de TeVeoTodus, privado de **Yosvany**: *"Oye. Lo de las fichas. Con todo y lo de Kiko… ¿cómo se instala?"*
2. Opciones de respuesta (las dos valen, sin nota): **"Marañón, en Apklisto. Pero poco, y por poco tiempo."** · **"Te enseño. Pero lo que no gastes, a tu wallet."** · Yosvany: *"Poco, y por poco tiempo. Eso hasta yo lo entiendo."*
3. Banner del grupo, Rolando: *"¿Y dónde se compran sats sin dejárselos a nadie guardados?"* · Jugador a Faro: *"Rolando quiere comprar sats. Suyos."* · Faro: *"Entre personas. Sin dejarle tus sats guardados a nadie."* · *"Mañana, la plaza."*
4. Pensamiento: *"Dos noches comimos caliente. Y todos aprendimos lo mismo."* Objetivo oculto (`objective: null`).
5. **"Fin del capítulo 5"** (`title_card`) → **portada del capítulo 6**: IMG-006 con *"Capítulo 6: La plaza"*. `next: end`.

### 4.8 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, al final | Averigua cómo pagó Yunior |
| E2, tras "Entonces, poquito." | Instala Marañón y carga fichas |
| E3, al entrar en la escena | Consigue carbón y café para esta noche |
| E4, tras Faro | Canjea el vale y pasa tus fichas a Naranjita |
| E5 | (sin cambio) |
| E7, tras el último pensamiento | (se oculta) |

### 4.9 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1 | Pagar con Naranjita | *"Abre Naranjita y toca Pagar."* |
| E2 | Leer a Faro | *"Toca el aviso de arriba para leer el mensaje."* |
| E2 | Instalar Marañón | *"Abre Apklisto, busca Marañón, mira quién la publica y toca Instalar."* |
| E2 | Añadir la mint | *"Vuelve al grupo y toca el enlace de Yunior."* |
| E2 | Cargar fichas | *"En Marañón, toca Cargar, pon 2 500 y copia la factura."* · *"En Naranjita, toca Pagar y Pegar factura."* |
| E5 | Abrir Marañón | *"Toca el aviso de Marañón."* |

## 5. Minijuego 1: "La cuadra a oscuras"

**Qué enseña:** que las fichas se pagan de teléfono a teléfono sin internet; que sin conexión no hay cambio (se paga con las fichas que tienes, y el vuelto puede llegar en un vale); que quien cobra sin conexión asume un riesgo (no sabe si esas fichas ya se gastaron), por eso cobra poco y a quien conoce; y que la mint es un lugar concreto, la casa de Kiko.

**Plano "escena"** (el único del capítulo, como decidió el informe de estilo): la cuadra de noche, en primera persona, sobre **IMG-003**. El motor la cubre con **una máscara oscura con un círculo de luz** (la linterna del teléfono) que sigue al dedo: un `CustomPainter` con degradado radial, sin desenfoque. Lo que ilumina la linterna se puede tocar.

### 5.1 Pantalla (vertical)

- **Fondo:** IMG-003, pintada legible (luz de luna); el motor la oscurece casi del todo.
- **La linterna:** círculo de luz blanca fría de unos 140 dp, con borde suave. Arrastrar mueve la luz; tocar dentro de la luz un sitio tocable lo activa. El círculo **no es naranja**.
- **Lo que brilla solo:** la lámpara de Rolando (halo crema pálido, del motor) y, al fondo, **la ventana de Kiko**: un rectángulo de luz blanca fría pintado por el motor sobre la ventana de la imagen (así puede apagarse en E5 sin otra imagen).
- **Sitios tocables** (zonas en coordenadas relativas, definidas en el guion): el portal de **Yunior** (sacos de carbón), el portal de **Mercy** (el fogón), el portal de **Rolando** (la lámpara), **la ventana de Kiko**, y una sombra en un muro: **Yosvany** (su cubilete en la mano, de espaldas).
- **Globos** desde el sitio de quien habla, con su nombre y su seña en miniatura (informe de estilo, §4). Pensamientos del jugador en globo de pensamiento.
- **El teléfono para pagar:** al pagar, el teléfono del jugador sube desde abajo (Marañón dentro, interfaz real del motor) y la escena se ve detrás, oscurecida.
- **Entrega:** la mini viñeta de entrega del capítulo 1 (`handover`) sobre el umbral de `01-melting-money/IMG-007`, **oscurecido y con la luz de la linterna**: tus manos (según tu género) y las del vecino con su seña.
- **Arriba a la izquierda**, pequeño: *"En fichas: 2 500 sats"* (cambia al pagar) y **la batería** del teléfono.
- **Accesibilidad:** con animaciones reducidas, la máscara se aclara y lo tocable se señala con un contorno que respira (escala 1,00 → 1,04). Siempre se señala con ese contorno cuando la linterna pasa por encima.

### 5.2 Pasos

El orden de Yunior y Mercy es libre; Rolando, Kiko y Yosvany son opcionales salvo que el guion pida lo contrario (pregunta 9). Se termina con el carbón y el café en la jaba.

| Sitio | Qué pasa |
|---|---|
| Entrada | Pensamiento: *"Sin luz, sin datos, y con la batería justa. Carbón y café, y a casa."* Pista visual: la linterna se enciende sola en el centro. |
| **Yunior** (carbón) | *"Yunior: —Un saquito, 1 000 sats en fichas."* → teléfono: Marañón → **Pagar sin conexión** → 1 000 → Marañón elige las fichas exactas (512 + 256 + 128 + 64 + 32 + 8) → aviso del motor *"Sin conexión. Le pasas fichas que ya tienes: quien las recibe no puede saber si ya se gastaron hasta tener datos."* → **Pasar** → QR en pantalla → entrega: las manos de Yunior acercan su teléfono → *"Yunior: —Llegó. 1 000."* → el carbón pasa a la jaba. |
| Yunior, la regla | *"Yunior: —A ti te lo cojo así porque te conozco."* · *"Yunior: —Sin datos no sé si esas fichas ya las gastaste en otro lado. Lo sabré cuando las pase a la mint."* · *"Yunior: —Al primero que llega a la mint le vale. Al segundo, no."* · Pensamiento: *"Como Yosvany con los cuadernos. Pero aquí el único cuaderno es el de la mint."* (callback del capítulo 2) |
| **Mercy** (café) | *"Mercy: —El café, 500, como anoche."* → Marañón → Pagar sin conexión → **500** → el motor: *"No tienes fichas para 500 exactos. Puedes dar 1 024."* (sección 7.3) → pensamiento *"Sin datos no se parten las fichas."* → **Dar 1 024** → entrega → *"Mercy: —Te debo 524. Toma un vale de 500…"* · *"Mercy: —…y 24 en fichas, que para eso cargué."* → Mercy da **un vale de papel de 500** (uno de los dos que le vendió Yunior) y le pasa **16 + 8** de teléfono a teléfono. El vale entra en la jaba como papel, con su QR. Pensamiento: *"Un papel con 500. Como el de Yunior."* |
| **Rolando** (opcional, recortable) | *"Rolando: —Mira."* (su teléfono, el motor dibuja la pantalla: *"100,00 USD · La Esquina"*) · *"Rolando: —Ahí están los dólares que mandó el niño. El peso se derrite; esto no."* · Opciones: **"¿Y si Kiko cierra?"** (*"Rolando: —¿Kiko? Si tiene paneles."*) · **"Qué bien."** (*"Rolando: —Ya era hora de algo que no se derrita."*). Rolando no cambia de idea en ninguna rama (pregunta 5). |
| **La ventana de Kiko** (opcional) | Pensamiento: *"La casa de Kiko. La única con luz en toda la cuadra."* · *"Ahí está la mint. Y los bitcoins de las fichas de todo el barrio."* |
| **Yosvany** (opcional) | *"Yosvany: —Oye… ¿eso cómo se instala?"* · *"Yosvany: —No es que me crea nada, eh. Es por el café."* · Pensamiento: *"Cuando haya datos, le enseño."* |
| Fin | Con carbón y café: pensamiento *"Comí caliente. Sin internet."* · *"En el teléfono, 500 en fichas. En la jaba, un vale de 500."* Fin del minijuego. |

> **Exactitud (# REVISAR con alguien que use ElCaju a diario):** (1) Pagar sin conexión en Cashu es posible porque una ficha es un dato que se copia: el teléfono que paga crea el token con las fichas que ya tiene y lo muestra como QR (o lo pasa por NFC, si la wallet lo soporta); quien recibe lo guarda y lo canjea en la mint al tener datos. (2) **Sin conexión no se puede partir una ficha:** las fichas tienen valores fijos (potencias de 2: 1, 2, 4… 512, 1 024…) y partirlas requiere a la mint; por eso, sin datos, a veces solo se puede pagar de más. # REVISAR qué hace ElCaju en ese caso (¿avisa, sobrepaga, se niega?) y si permite preparar fichas sueltas antes. (3) Quien recibe sin conexión puede comprobar sin datos que la mint firmó esas fichas si la wallet usa pruebas DLEQ (NUT-12), pero **no** puede saber si ya se gastaron (eso lo responde la mint, NUT-07). # REVISAR si ElCaju hace esa comprobación sin conexión. (4) Las cifras (1 000 el carbón, 500 el café) son del juego. (5) Mercy recibe 1 024 y devuelve 500 en un vale ya hecho más 16 + 8 en fichas que ya tenía: tampoco ella parte fichas sin conexión.

**Pistas** (globo tras unos 15 s o con "?"): *"Mueve la luz con el dedo. Busca los sacos de carbón."* · *"El fogón de Mercy está a la derecha."* · *"Toca Pagar sin conexión y enséñale el QR."* · *"Sin datos no se parten las fichas: da 1 024."*

**Duración:** 3:00–3:30. **Versión mínima viable:** sin máscara de linterna (la imagen oscurecida y los sitios señalados con contorno), sin Rolando, Kiko ni Yosvany; entrega sin animación.

## 6. Minijuego 2: "Los vales"

**Qué enseña:** que un vale se canjea en cuanto hay datos, porque es al portador; que el QR de un vale es el vale (la foto de Mercy); que la mint decide qué ficha vale (la primera que llega); y que las fichas que no vas a gastar pronto se pasan a una wallet propia, dejando solo un poco.

**Plano "mesa"**, de día: la mesa del portal de Rolando, cenital, con luz gris de mañana (`kit/mesa-noche` aclarada por el motor, como en el capítulo 3, o IMG-005 si se encarga). Las manos del jugador según su género; en los otros sitios, las manos de Mercy, Rolando y Yunior con su seña y su teléfono.

### 6.1 Pantalla (vertical)

- **Abajo, delante de tus manos:** tu teléfono (objeto del kit, el motor dibuja Marañón dentro) y **el vale de Mercy** (kit, `vale`; el motor dibuja el QR y *"500"* a mano).
- **Arriba y a los lados:** los sitios de Mercy, Rolando y Yunior, cada uno con su teléfono.
- **Globos** desde cada sitio. Botones grandes abajo, con aspecto de papel.
- **El naranja:** solo cuando las fichas llegan a Naranjita (el icono de Naranjita en tu teléfono recibe un brillo naranja tenue). Las fichas y los vales, nunca naranjas: no son bitcoin en tu poder, son promesas de la mint (pregunta 10).

### 6.2 Pasos

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Entrada | Pensamiento: *"Todo el mundo canjeando a la vez, antes de que se vayan los datos."* |
| 2 | **Escanear el vale** | Toque en el vale → el teléfono lo escanea → *"Comprobando con La Esquina…"* (≈ 1 s) → *"500 sats canjeados."* Con los datos, Marañón comprueba también las 24 fichas sueltas de Mercy: *"Comprobadas."* El vale se arruga y se aparta. Pensamiento: *"Ahora ya no lo cobra nadie más."* · *"Los bitcoins de mis fichas los guarda la mint hasta que los paso a mi wallet."* (Canjear cambia el token por fichas nuevas que solo conoce tu wallet, NUT-03: ya nadie con una foto del vale puede cobrarlo. Sigue siendo custodia de la mint.) |
| 3 | **El vale de Mercy** | Mercy escanea el vale de Yunior → su teléfono: *"Esta ficha ya se gastó."* · *"Mercy: —¿Cómo que gastada? ¡Si lo tengo aquí!"* · *"Yunior: —¿Pusiste la foto en el grupo?"* · *"Mercy: —…Ay."* · Si `aviso_mercy`: *"Mercy: —Y tú me avisaste. Lo leí tarde."* · *"Yunior: —Alguien leyó el QR de la foto y lo cobró primero."* · *"Yunior: —Te lo pago yo, que te lo di sin explicarte."* (Yunior paga a Mercy 500 sats en fichas, de teléfono a teléfono). |
| 4 | **P3** (dentro del minijuego, pensamiento con opciones) | *"¿Por qué no le valió a Mercy?"* · **Quien llevó primero el QR a la mint, cobró** ✔ · La mint se equivocó · Yunior la engañó. Fallo: Yunior lo aclara: *"—El papel no es el dinero: el QR sí. Quien lo tenga primero, cobra."* |
| 5 | **¿Cuánto dejas en fichas?** | Tu teléfono: *"En fichas: 1 000 sats."* (476 de anoche + 24 de Mercy + 500 del vale). Tres montones de fichas dibujados por el motor sobre la mesa y la pregunta (pensamiento): *"Si mañana sigue el apagón, ¿cuánto dejo en fichas?"* · **Todo, por si acaso** · **Lo del pan: 500** ✔ · **Nada** |
| 6 | Respuesta | **500 ✔:** *"Yunior: —Eso hago yo. Lo de un día."* **Todo ✗:** *"Yunior: —¿Todo en la mint de Kiko? Yo no duermo con más de mil en fichas."* y se vuelve a elegir. **Nada ✗** (suave): *"Yunior: —¿Y si mañana no hay datos? El pan, ¿con qué?"* y se vuelve a elegir. |
| 7 | **Pasar a Naranjita, a mano** (decidido por el director, como en el capítulo 4) | El teléfono sube a pantalla completa: Marañón avisa *"Para pasar 500 en fichas, la comisión es 2: puedes recibir 498."* → **Naranjita** → Recibir → Por Lightning → **498** → Crear factura → **Copiar** (`await: copy_invoice`, # REVISAR nombre con el cap. 4) → **Marañón** → Pasar a una wallet → **Pegar factura** → Resumen: *"498 sats · comisión 2 · salen 500 en fichas"* → **Pasar** (`await: melt`) → *"Pagando por Lightning…"* → *"Pagado"* → Naranjita: *"Recibidos 498 sats por Lightning"* y el brillo naranja. Pensamiento: *"Estos ya no dependen de nadie."* (# REVISAR la reserva de comisión al pasar fichas a Lightning, NUT-05: en una wallet real se reserva más y se devuelve lo que sobra.) |
| 8 | Rolando | *"Rolando: —¿Y yo paso mis dólares?"* · Opciones: **"Pasa algo, Rolando. Por si acaso."** · **"Tú sabrás."** · *"Rolando: —¿Y que se me vuelvan sats, que suben y bajan? No. Ahí están en dólares."* (no cambia de idea, pregunta 5) |
| 9 | Fin | Fin del minijuego. |

**Cifras del jugador** (fichas concretas, comprobadas a mano; sección 7.3):

| Momento | Fichas en el teléfono | Total | Papel |
|---|---|---|---|
| Carga (E2) | 512, 256, 128, 64, 32, 8 · 1 024 · 256, 128, 64, 16, 8, 4 | 1 000 + 1 024 + 476 = **2 500** | — |
| Paga el carbón | 1 024 · 256, 128, 64, 16, 8, 4 | **1 500** | — |
| Paga el café (1 024) y recibe 16 + 8 | 256, 128, 64, 16, 8, 4 · 16, 8 | 476 + 24 = **500** | vale de 500 |
| Canjea el vale (E4) | lo anterior + 256, 128, 64, 32, 16, 4 | 500 + 500 = **1 000** | — |
| Pasa 500 a Naranjita (498 + 2 de comisión) | 256, 128, 64, 16, 8, 4 · 16, 8 | **500** | — |
| La mint desaparece (E5) | las mismas, sin valor | **500 perdidos** | — |

En el paso 7 salen de Marañón las fichas del vale canjeado (256 + 128 + 64 + 32 + 16 + 4 = 500). Naranjita gana **498** en Lightning.

**Pistas:** *"Toca el vale para escanearlo."* · *"¿Cuánto gastas en un día de apagón?"* · *"Toca Pasar a una wallet."*

**Duración:** 2:00–2:15. **Versión mínima:** pasos 2, 3 (sin la rama de `aviso_mercy`), 5–7; Rolando se cuenta en E5.

## 7. Marañón: la wallet de fichas

### 7.1 Instalarla

Desde Apklisto, solo con datos. Ficha: **Desarrollador: Equipo Marañón** · *"Wallet de ecash. Paga sin conexión."* · Novedades: no aplica (instalación nueva). Mismos hábitos: buscarla, mirar quién la publica. **No hay copia falsa** en este capítulo (las mints falsas son del capítulo 7).

### 7.2 Pantallas (textos del motor)

1. **Bienvenida:** icono (un marañón gris claro con su semilla: **no naranja**, pregunta 10) y *"Marañón. Fichas de ecash."* Botón **Añadir una mint**.
2. **Añadir una mint:** desde un enlace o escaneando un QR. Ficha de la mint: nombre (*"La Esquina"*), unidades (*"sats · dólares"*) y el aviso: *"La mint guarda los bitcoins de tus fichas. Si la mint desaparece, tus fichas no valen nada. Guarda aquí solo lo que vayas a gastar."* Botón **Añadir**. # REVISAR qué aviso muestra ElCaju.
3. **Inicio:** saldo por mint y unidad (*"La Esquina · 2 500 sats"*). Botones **Cargar**, **Pagar** (con datos) / **Pagar sin conexión** (sin datos), **Escanear** y **Pasar a una wallet**. Una línea fija abajo: *"Los bitcoins de tus fichas los guarda la mint hasta que los pasas a tu wallet."*
4. **Cargar:** importe → factura Lightning de la mint con QR y **Copiar** → al pagarla, *"Fichas recibidas"*.
5. **Pagar sin conexión:** importe → si no hay fichas que sumen justo ese importe, *"No tienes fichas para N exactos. Puedes dar M."* (M = la suma más pequeña de tus fichas que pasa de N) → **Pasar** → QR grande. Aviso fijo: *"Sin conexión. Le pasas fichas que ya tienes: quien las recibe no puede saber si ya se gastaron hasta tener datos."*
6. **Escanear:** QR de un vale o de un teléfono → con datos: *"Comprobando con La Esquina…"* → *"Canjeado"* o *"Esta ficha ya se gastó."*; sin datos: *"Guardada. Sin datos no se puede saber si ya se gastó."*
7. **Pasar a una wallet:** muestra cuánto puedes recibir con la comisión (*"Puedes recibir N"*) → **Pegar factura** (creada a mano en Naranjita, como en el capítulo 4) → resumen con importe, comisión y fichas que salen → **Pasar**.
8. **Ajustes:** mints añadidas, *"Versión 1.0"* y **Acerca de** (texto del motor: que es una wallet del juego, que los sats son del Simulador y no tienen valor real).
9. **Sin semilla en este capítulo.** Marañón 1.0 no muestra 12 palabras: si se pierde el teléfono, se pierden las fichas (lo dice el manual; # REVISAR si ElCaju tiene copia de seguridad o recuperación por semilla, NUT-13).

### 7.3 Fichas y cambio sin conexión

Las fichas son **potencias de 2**, como en Cashu, y **las fija el guion** (no el motor): al cargar 2 500 llegan **512, 256, 128, 64, 32, 8** (= 1 000), **1 024** y **256, 128, 64, 16, 8, 4** (= 476). Así el carbón (1 000) se paga exacto y el café (500) no: sin la ficha de 1 024 lo más que se junta es 476, y la suma más pequeña que pasa de 500 es **1 024**. El canje del vale de 500 da **256, 128, 64, 32, 16, 4**. Ver la tabla de cifras en la sección 6. # REVISAR: es un arreglo del juego para que salga la lección del vuelto; en una wallet real depende de cómo se cargaron las fichas.

### 7.4 Cuando la mint desaparece

Desde la línea `mint_down` (sección 13): **Cargar**, **Escanear** con datos y **Pasar a una wallet** dan *"No se puede conectar con La Esquina."* El saldo sigue a la vista, en gris, con *"Mint sin respuesta"*: las fichas están en el teléfono, pero ya nadie las cambia por bitcoins. **No hay botón de "recuperar"**: no existe.

> **Modo Simulador real** (más adelante): la mint del Simulador (Nutshell o similar en regtest) y, en talleres, una wallet Cashu real (ElCaju si funciona con regtest, # REVISAR) contra esa mint. El giro se puede hacer de verdad: apagar la mint del taller.

## 8. Sin datos

- **Línea `network: offline | online`** (sección 13, punto 1). Sin datos: la barra de estado sin rayitas; **Susurro y TeVeoTodus** dejan los mensajes del jugador con el reloj de "sin enviar" y no reciben nada; **Naranjita**: Lightning da *"Sin conexión"* (la cadena tampoco, pero no se usa); **Apklisto**: *"Sin conexión"*; **Marañón**: solo **Pagar sin conexión** y **Escanear** (guarda, sin saber si ya se gastó).
- Al volver a `online`: los mensajes pendientes se envían, llegan los acumulados, y Marañón **no** canjea solo (lo hace el jugador).
- **La batería** baja de escena en escena (52, 31, 48, 23, 64, 60: cargó cuando volvió la corriente un rato). La linterna no gasta batería por tiempo (regla de ritmo).

## 9. Preguntas de Faro (comprobación dentro de la historia)

Decisiones en el chat (`choices`), sin nota, como en los capítulos 1–4. No hay `questions.yaml` en este capítulo (pregunta 12).

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E2 | *"Si le das 2 500 sats a la mint y te da fichas, ¿dónde están los bitcoins?"* | Los guarda la mint; yo tengo fichas ✔ · En mis fichas, en mi teléfono · En la cadena, a mi nombre | *"Tus fichas son una promesa. Los bitcoins, los tiene la caseta."* |
| P2 | E3 (Yunior, en el minijuego) | Lo dice Yunior, no se pregunta: *"Sin datos no sé si esas fichas ya las gastaste en otro lado."* | — | — |
| P3 | E4 (minijuego 2) | *"¿Por qué no le valió a Mercy?"* | Quien llevó primero el QR a la mint, cobró ✔ · La mint se equivocó · Yunior la engañó | *"El papel no es el dinero: el QR sí."* |
| P4 | E6 | *"¿Y los dólares de Rolando?"* | Valían lo mismo en dólares, pero dependían de que Kiko pagara ✔ · Se le derritieron, como el peso · Los perdió por pagar sin conexión | *"No se derritieron: desaparecieron con quien los guardaba."* · *"Pagar sin conexión no tuvo nada que ver: los tenía guardados."* |
| P5 | E6 | *"¿Qué haces con las fichas desde hoy?"* | Poco y por poco tiempo; lo demás, a mi wallet ✔ · Nada: las fichas no sirven · Repartirlas en varias mints y ya están seguras | *"Te sirvieron dos noches. Sirven, pero para poco."* · *"Repartir ayuda. Pero cada mint es otra Kiko."* |

- **Respuesta correcta:** *"Eso."*, *"Exacto."*
- **El orden de las opciones** varía.

## 10. El mes y el indicador

- `inherit: [salto]`, mismo mes que los capítulos 1–4.
- `hud: salary` en E1 (pantalla de inicio), E6 y E7. Sin indicador en las viñetas, los minijuegos ni las apps de wallet.
- **El indicador no cuenta sats ni fichas**, ni los dólares de Rolando.

## 11. Lo que cuenta el manual del alumno (no la historia)

- **Cashu** es un protocolo abierto de ecash para Bitcoin; **ElCaju** es una wallet de Cashu hecha en Cuba # REVISAR (autoría y descripción). Otras wallets Cashu existen. **Marañón** es la versión del juego.
- **Mint y ecash:** la mint recibe sats (por Lightning) y firma fichas por ese valor; las fichas se pasan como texto o QR; quien las tiene las cambia por sats en esa mint. **Es custodia:** la mint tiene los bitcoins. Más extremo que una wallet de custodia como LaChispa: las fichas no van a tu nombre y no hay cuenta que reclamar.
- **Privacidad:** firmas ciegas (NUT-00): la mint no puede unir quién cargó con quién cobró. Sí ve importes, horas y, si no te proteges, tu conexión. **En una mint pequeña**, con pocos usuarios y pocos movimientos, es más fácil adivinar quién es quién: la privacidad es menor. # REVISAR la redacción.
- **La mint necesita conexión:** los paneles de Kiko mantenían encendido su servidor, pero la mint solo responde a quien tiene datos; sin datos en el barrio, nadie podía canjear ni cargar.
- **Sin conexión:** se puede pagar con las fichas que ya tienes; quien cobra no puede saber si ya se gastaron hasta tener datos (doble gasto); cobra poco y a quien conoce. Sin datos no hay cambio. Algunas wallets comprueban sin datos que la mint firmó (DLEQ) o bloquean fichas a la clave de quien cobra (P2PK, NUT-11); no es para empezar. NFC, si la wallet lo trae. # REVISAR todo con ElCaju.
- **Vales de papel:** un vale es una ficha impresa; es al portador; se canjea en cuanto se recibe; nunca se publica ni se fotografía su QR; se guarda como dinero en efectivo. **Quien hizo el vale puede cobrarlo hasta que lo canjees**: aceptar un vale es fiarte de quien lo hizo hasta que pase por la mint.
- **Stable sats** ("dólares en fichas"): fichas en dólares que la mint promete pagar por su valor en dólares; para hacerlo, la mint tiene que cubrir el cambio. Dos riesgos: que la mint desaparezca y que no pueda cubrir si el bitcoin cae mucho. No es un dólar en tu mano. # REVISAR cómo lo implementan las mints que lo ofrecen y si ElCaju lo usa.
- **Si la mint desaparece:** las fichas no valen nada y nadie las devuelve. **Regla:** poco y por poco tiempo; varias mints reparten el riesgo pero no lo quitan; lo que no vas a gastar pronto, a tu wallet (Lightning o la cadena).
- **Copia de seguridad:** depende de la wallet; algunas recuperan fichas con una semilla (NUT-13) y otras no # REVISAR. **Unas 12 palabras de una wallet de fichas no son autocustodia:** te protegen si pierdes el teléfono, no de la mint.
- **Lo que el juego simplificó:** el cambio sin conexión forzado para la lección; la mint del barrio con una sola persona; comisiones redondeadas; que todo el mundo use la misma mint.

## 12. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja** (como mucho, sus manos; en los minijuegos, según su género, del kit), **sin texto** (ni letreros, ni números, ni marcas, ni códigos QR: el QR lo pinta el motor), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente** (de perfil vale); **los vecinos se reconocen por su seña**. **La luz de las lámparas y de la ventana de Kiko, crema pálida o blanca fría, nunca ámbar ni naranja.** Numeración propia del capítulo, desde IMG-001 en orden de aparición. Los objetos de los minijuegos siguen el lenguaje visual común: cenitales, en lámina, fondo transparente (o blanco puro), misma escala y luz que el kit aceptado.

**Portada de este capítulo (sin encargo aquí):** `04-the-lightning/IMG-004`, que se encarga con el capítulo 4 (mesa de noche en apagón, vales de papel en blanco y un teléfono apagado). # REVISAR cap. 4: **quitar el brillo naranja de los vales** en ese encargo (las fichas y los vales son promesas de la mint, no bitcoin en tu poder: pregunta 10); que siga sin ningún QR dibujado.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 *(prescindible)* | E1 · se va todo | La cuadra al atardecer vista desde un portal, en primera persona: las ventanas de enfrente y las del barrio del fondo, **todas apagándose a la vez** (unas con luz, otras ya oscuras); un ventilador parándose en un portal; el cielo aún con algo de luz. Nadie de frente. | Ninguno |
| IMG-002 | E1 · el portal de Rolando (**ya aceptada**) | De noche, en apagón. El portal de Rolando alumbrado por **la lámpara recargable** (la del capítulo 1) sobre una mesita, con su halo crema pálido. A un lado, **un fogón de carbón** con una cafetera y **Mayra colando**, reconocible por su seña (**moño** y **pulsera de cuentas**), de espaldas o de perfil. Mercy, que vende el café, no sale en la imagen. Sentados: **Rolando** de espaldas (camisa de cuadros remangada, su taza de peltre) y **Yosvany** de perfil perdido (su cubilete de cuero en la mano). Por el borde derecho, entrando, **una gorra de visera doblada** (Yunior). Espacio vacío en el centro de la mesa (el motor pone el vale). | Ninguno |
| IMG-003 | Minijuego 1 · la cuadra a oscuras (fondo de escena) | La cuadra **de noche, en apagón, desde la acera**, en primera persona, **pintada legible, como a la luz de la luna** (el motor la oscurece). De cerca a lejos: a la izquierda, el portal de **Yunior** con **sacos de carbón** apilados; a la derecha, el portal de **Mercy** con un **fogón de carbón** encendido (brasas pequeñas, rojo apagado); más allá, el portal de **Rolando** con su lámpara (la luz la añade el motor: pintar la lámpara apagada); junto a un muro, **una figura de espaldas** con un cubilete (Yosvany); **al fondo de la calle, una casa con paneles solares en la azotea** y una ventana grande (pintarla **apagada**: el motor pone la luz). Calle con baches, tendederas, un poste. Sitios bien separados y grandes (se tocan a 360 dp). Nadie de frente. 9:16, 720×1280. | Ninguno |
| IMG-004 | E5 · la puerta de Kiko | Al atardecer. La fachada de la casa de Kiko: **puerta de reja cerrada con un candado**, persianas cerradas, **los paneles solares en la azotea**, la ventana grande apagada. Delante, de espaldas, **dos vecinos**: uno con **gorra de visera doblada** (Yunior) y otro con **camisa de cuadros remangada** (Rolando), mirando la puerta. Calma, sin dramatismo. | Ninguno |
| IMG-005 *(prescindible)* | Minijuego 2 · fondo | **La mesa del portal de Rolando vista desde arriba, de día**: madera gris parduzca gastada, vacía (sin objetos ni manos), luz gris de mañana desde un lado. Centro con poco detalle. 9:16, 720×1280. Si no se hace, el motor usa `kit/mesa-noche` aclarada. | Ninguno |
| IMG-006 | E7 · portada del capítulo 6 ("La plaza") | **Personas solas, cada una en un sitio distinto del barrio**, al atardecer, vistas desde un poco alto como en un corte de varias casas: una en **su balcón**, otra en **una parada de guagua**, otra en **su cocina**, otra en una azotea; cada una de espaldas o de perfil, **con su teléfono en la mano**. **Hilos finos de luz naranja** salen de los teléfonos y los unen entre sí, cruzando calles y tejados (como los hilos de la portada del capítulo 4); alguno sale del encuadre, hacia otros barrios. Nadie está con nadie: se comercia a distancia. Ni mostrador, ni ventanilla, ni nadie en medio. **Nadie de frente.** Parte de abajo con poco detalle (va el título). | Los hilos entre los teléfonos |
| IMG-007 *(kit)* | Minijuegos 1 y 2 · piezas | **Lámina "vales"**, cenital, fondo transparente: **un vale de papel en blanco**, rectangular, del tamaño de media cuartilla, con el borde recortado a tijera (`vale`; el motor pone el QR y la cifra); **el mismo vale doblado en dos** (`vale-doblado`); **un vale arrugado** (`vale-arrugado`); **un saquito de carbón** de tela, atado (`carbon`); **una cafetera italiana pequeña** (`cafetera`); **un teléfono de vecino** visto desde arriba, pantalla negra vacía (`telefono-vecino`). Misma escala y luz que `pagina` y `telefono-viejo`. Sin letras ni códigos. | Ninguno |
| IMG-008 *(kit común)* | Minijuegos y chats · manos y avatar | **Manos de Mercy y de Rolando** en su gris del kit, con su seña, en las dos posturas que les faltan: **entregando un objeto** y **recibiendo un objeto** (palma arriba, vacía), y **sujetando un teléfono** (pantalla negra). Más **el avatar-seña de Kiko**: un panel solar como icono plano gris, trazo simple (se ve a 40 dp). Cenitales, antebrazos cortados por el marco. | Ninguno |

**Reutilizadas (sin encargo):** `01-melting-money/IMG-007` (el umbral del portal) como fondo de la entrega, oscurecido; `04-the-lightning/IMG-004` como portada (encargada en el capítulo 4).

**Del kit, sin encargo:** `hands-jugador-<m|f|n>-*`, `hands-yunior-entrega`, `-recibe` y `-sujeta`, `jaba`, `mesa-noche`, `lampara-mesa`, `telefono-viejo`, `sign-*` de los vecinos.

**No se encargan (lo hace el motor):** la máscara de la linterna y su círculo de luz, la luz de la ventana de Kiko y la de la lámpara de Rolando, los QR, las cifras de los vales, los montones de fichas de la mesa, las pantallas de Marañón y de los teléfonos de los vecinos, el globo vacío del silencio.

**Prescindibles:** IMG-001 e IMG-005. **Presupuesto:** 4 viñetas (una de ellas fondo de escena) ≈ 600–850 KB, más la lámina y las manos ≈ 120–180 KB. El minijuego de escena queda en unos 250 KB (objetivo del informe de estilo).

## 13. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon:** Yunior, Mercy, Rolando, Yosvany y Kiko hablan con `system` (raya o `from`).

1. **Línea `network: offline | online`** (sección 8). Lint: alterna (no dos `offline` seguidos); un `await` que necesita datos (instalar, Lightning, `add_mint`, `mint_tokens`, `melt`) después de `offline` sin `online` en medio es error.
2. **App `maranon`** con su bloque arriba del guion: `version: "1.0"`, `mints` (`id`, `name`, `url` en un dominio `.invalid`, `units: [sat, usd]`), y `fallback` para jugar el capítulo suelto. **Las fichas las fija el guion:** `mint_tokens` lleva la lista (`tokens: [512, 256, 128, 64, 32, 8, 1024, 256, 128, 64, 16, 8, 4]`), igual que los canjes y el vuelto. Lint: cada ficha es potencia de 2 y la lista suma el importe; en `pay_offline`, si no hay subconjunto exacto, el texto *"Puedes dar M"* debe llevar la M correcta (la suma más pequeña que pasa del importe) y el pago debe usar esas fichas; las fichas que se gastan tienen que estar en el teléfono en ese momento.
3. **Acciones nuevas (`await`):** `add_mint: <id>`, `mint_tokens: <importe>` (cargar pagando con Naranjita: necesita `naranjita.version` ≥ "1.3"), `pay_offline: <importe>` (con `tokens` si el guion fija cuáles), `receive_offline: <tokens>` (las 16 + 8 de Mercy), `scan_voucher: <id>`, `melt: <importe>` (paga una factura de Naranjita pegada a mano; comisión en el guion: `fee: 2`). Lint: `pay_offline` solo tras `offline`; `melt` y `scan_voucher` con canje solo con `online`.
4. **Línea `mint_down: <id>`**: desde ahí, esa mint no responde (sección 7.4). Lint: después de algún `mint_tokens` de esa mint.
5. **Vecinos con fichas:** saldos de los vecinos (Rolando en `usd`) como datos del guion, solo para mostrarlos en sus teléfonos; el motor no los lleva como wallets.
6. **Vales:** objeto `voucher` (`id`, `amount`, `mint`, `spent_by_other: true|false`) que el motor dibuja con su QR: **un token `cashuB…` de formato válido pero falso**, que no se puede canjear en ninguna mint; nunca un token real. Se dibuja en viñetas (`overlays`), en mensajes con foto (`photo`) y en la mesa. El de la foto de Mercy y el de Yunior son el mismo `id`.
7. **Minijuego `type: blackout`** ("La cuadra a oscuras"): `images.background`, `torch` (radio en dp), `lights` (zonas que brillan solas: `id`, rectángulo relativo, color `cream` | `cold`, y si se apagan con `mint_down`), `spots` (`id`, rectángulo relativo, `speaker`, `lines`, y una acción opcional: `pay` con `amount`, `exact: false` para el vuelto, `gives` con un `voucher` o un objeto del kit, `handover`), `required` (los `id` que cierran el minijuego), `goal` (objetos en la jaba), `hints`.
8. **Minijuego `type: vouchers`** ("Los vales"): `seats` (vecinos y sus manos), `vouchers`, `steps` (escanear, el canje fallido de otro vecino con sus líneas, una pregunta con opciones, `keep` con `options` y una `correct`, `melt`), `hints`. Lint: una sola opción `correct` en cada pregunta; los `voucher` existen.
9. **Mensaje con globo vacío** (silencio): `silence: true` en una línea de viñeta o minijuego, sin `text`. O se resuelve con *"…"*; # REVISAR si hace falta campo nuevo.
10. **Variables:** `aviso_mercy` (0/1), local del capítulo.
11. **Nada más.** Instalar, alias, copiar, pegar, factura, `photo`, `handover`, `from`, imágenes de otro capítulo, `inherit`, `hud`, `title_card` ya existen o los trae el capítulo 4 (# REVISAR cap. 4: `pay_invoice`, `scan`).

**Notas para el canon (no se añade sin decisión):** glosario: **mint** (femenino, "la mint"; no "casa de moneda"), **ecash** (se explica una vez), **fichas** (preferido en la historia para ecash), **vale** (ficha en papel), **cargar** (preferido para *mint* como acción), **pasar a tu wallet** (para *melt*), **stable sats** solo en el manual ("dólares en fichas" en la historia). Personaje: Kiko, solo si llega a hablar fuera del grupo.

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Una persona a ritmo normal termina en unos 15–16 minutos (tres personas, Android de gama baja).
- [ ] Nada avanza solo por tiempo; los minijuegos no tienen cronómetro; la linterna no gasta batería por tiempo.
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue §4.8.

**La burla**
- [ ] Los vecinos se burlan con humor de portal y variantes `m`/`f`/`n`; el jugador no tiene opción de discutir ni gana una discusión.
- [ ] La respuesta es un hecho (Yunior paga con un vale) y los que se burlaron acaban usando fichas; nadie dice "te lo dije", tampoco cuando Rolando pierde.

**Sin datos y Cashu**
- [ ] Sin datos, Naranjita (Lightning), Susurro, TeVeoTodus y Apklisto no funcionan; Marañón solo paga sin conexión y guarda lo que recibe sin saber si ya se gastó.
- [ ] Faro no escribe sin datos; sus mensajes llegan juntos al volver.
- [ ] Faro dice con la analogía que la mint guarda los bitcoins y que se confía en ella, antes de cargar.
- [ ] El jugador carga fichas pagando con Naranjita, paga sin conexión con un QR y recibe un vale de vuelto.
- [ ] Yunior dice que sin datos no se sabe si las fichas ya se gastaron y que cobra poco y a quien conoce.
- [ ] El vale de Mercy publicado en foto aparece como ya gastado; Yunior se lo repone.
- [ ] Las fichas las fija el guion, son potencias de 2 y cuadran con la tabla de la sección 6; el café obliga a dar 1 024.
- [ ] El jugador canjea su vale, deja 500 y pasa 500 a Naranjita a mano (Recibir → Copiar → Pegar); llegan 498.
- [ ] Ningún QR ni texto lleva un token real; la mint usa un dominio `.invalid`.
- [ ] La mint desaparece pase lo que pase; el jugador pierde 500, Rolando sus dólares en fichas; lo pasado a Naranjita sigue ahí.
- [ ] Nadie afirma por qué desapareció la mint, ni con rumores.

**Contenido y seguridad**
- [ ] Se explican la primera vez: mint, ecash/fichas, vale, cargar, pasar a tu wallet, "dólares en fichas".
- [ ] Los "dólares en fichas" no se presentan como inversión ni como algo seguro.
- [ ] Ningún precio de bitcoin ni promesa de ganancias.
- [ ] El naranja solo para lo que es Bitcoin en tu poder (Naranjita, los hilos de la portada); las fichas y los vales, no.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Nadie nombra el juego, el Simulador ni la práctica.
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco ni mensajería real; ElCaju solo se muestra si su licencia lo permite.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

**Técnica**
- [ ] Funciona sin conexión (la del teléfono real también: todo es simulado).
- [ ] Jugado suelto, el capítulo instala Naranjita 1.3 con saldo en Lightning (`fallback`).
- [ ] La máscara de la linterna va fluida en un Android de 2–3 GB (sin `BackdropFilter`, sin shaders); con animaciones reducidas se juega con la máscara aclarada.
- [ ] Si se cierra la app a mitad de un minijuego, se retoma al principio con las mismas fichas.

## 15. Ganchos para capítulos futuros

- **Capítulo 6 (La plaza):** Rolando quiere sats suyos, sin caseta en medio: comprar entre personas con Mostro. Faro: *"Mañana, la plaza."* El jugador tiene sats en Naranjita (cadena y Lightning) para vender o comprar.
- **Capítulo 7 (Los Agentes):** mints falsas, vales falsos, "recuperamos tus fichas de La Esquina" (los estafadores leen el grupo, como en el capítulo 3).
- **Kiko:** puede volver (o no) en un capítulo posterior; el capítulo no cierra por qué se fue.
- **Hoja de ruta de Naranjita:** sin versión nueva en este capítulo (sigue la 1.3 del capítulo 4). Marañón 1.0 es aparte.

## 16. Decisiones

**Aprobada por la persona el 9 de diciembre de 2026**, con las recomendaciones del borrador revisado y estas respuestas. Los números son los que citan las demás secciones ("pregunta N").

1. **Guía local:** Yunior, que cobra en fichas en su portal.
2. **La wallet de fichas se llama Marañón** y es una wallet aparte: Naranjita llega hasta Lightning y no hace ecash. Nota: si algún día se habla con los autores de ElCaju, comentárselo (Marañón es casi la traducción de su nombre).
3. **La burla:** Yosvany y Rolando se ríen, el jugador no discute y lo responde un hecho (Yunior paga con un vale). Rolando, que se burla, es también quien más pierde; nadie dice "te lo dije".
4. **La mint desaparece y nadie sabe por qué**, sin rumores.
5. **Rolando no cambia de idea** aunque el jugador le avise.
6. **Pérdidas fijas:** el jugador pierde siempre los 500 del pan.
7. **Cifras:** las de la tabla de la sección 6 y la sección 7.3 (carga 2 500; café pagado con 1 024; vuelto en un vale de 500 y 16 + 8 en fichas; pasa 500 a Naranjita y llegan 498; pierde 500). Rolando, 100 dólares que paga su hijo desde fuera. # REVISAR con los saldos finales del capítulo 4.
8. **Dos noches y dos mañanas** de historia.
9. **Paradas de la escena:** Yunior y Mercy obligatorias; Rolando, Kiko y Yosvany opcionales.
10. **Fichas, vales e icono de Marañón en gris**, nunca en naranja.
11. **Avatar de Kiko:** un panel solar (`sign-kiko`).
12. **Sin `questions.yaml`.** Se propone a quien lleve la prueba final una pregunta sobre el riesgo de confiar en una mint.
13. **"Fichas"** en la historia, "ecash" una vez (Faro), "token" nunca. Las entradas del glosario (§13) se proponen aparte.
14. **Duración:** 15–16 minutos, con el orden de recorte de §4.
15. **Portada del capítulo 6:** personas solas en lugares distintos, cada una con su teléfono, unidas por hilos naranjas, porque Mostro funciona a distancia (IMG-006).
