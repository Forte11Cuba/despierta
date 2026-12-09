# Spec del capítulo 5: "El apagón"

> **Aprobada el 9 de diciembre de 2026** (borrador y revisión del 9 de diciembre de 2026). Las decisiones están en la sección 16. **Cifras recalibradas el 9 de diciembre de 2026** con el nuevo final del capítulo 4 (sección 6, "Cifras del jugador"). **Cambios de la persona del 9 de diciembre de 2026** (sección 16, puntos 16 a 22): Cashu es el héroe del apagón y no se habla del canal; **la mint de Kiko no desaparece**; la pérdida la sufre **Rolando en Happy Pay**, una plataforma de cambio por internet (inventada) que congela los retiros; el jugador carga el teléfono en casa de Kiko; en la cuadra, Yunior primero.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/05-the-blackout/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 4 ([04-the-lightning.md](04-the-lightning.md) también está aprobada); aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Lo que se hereda del capítulo 4** (aprobado): Naranjita 1.3 con Lightning y un canal propio con el nodo de Naranjita de 9 800 sats, todo de su lado: **9 800 sats en Lightning** y **0 en la cadena**. También Tomás, Mercy con LaChispa y la portada `04-the-lightning/IMG-004`. **En este capítulo no se nombran el canal ni el cubo** (decidido el 9 de diciembre de 2026): cargar fichas es pagar una factura con Naranjita y pasar fichas a Naranjita es cobrar una factura. El motor sigue dibujando el cubo en Naranjita, como en el capítulo 4, y las cifras internas cuadran (sección 6), pero ningún texto de la historia lo menciona.

## 1. Resumen

El capítulo 4 cerró con Faro: *"¿Y si un día no hay ni datos?"* Ese día llega esa misma semana: **se cae el sistema eléctrico de todo el país**. Primero la corriente; horas después, cuando se agotan las baterías de las antenas, **los datos**.

1. **La burla** (idea de la persona). Primera noche del apagón, en el portal de Rolando. Mayra cuela en un fogón de carbón el café que vende Mercy. El jugador quiere pagar el suyo con Naranjita: *"Sin conexión"*. Lightning no funciona sin internet, y LaChispa tampoco. **Yosvany y Rolando se ríen**: *"¿Y tu Bitcoin ahora?"*, *"Sin internet eso es un adorno."*, *"Estás loco"* / *"Estás loca"* / *"Eso es una locura"*. El jugador no discute. Entonces **llega Yunior** (guía local, pregunta 1), pide un café y **lo paga con un papelito con un QR**: un **vale de ecash**. Mercy lo mira raro y lo acepta. Nadie gana una discusión: lo ven funcionar.
2. **Una rayita de datos.** A las 6:40 de la mañana (eco del Prólogo) vuelven los datos un rato. Llegan de golpe los mensajes de Faro. El jugador le cuenta lo del vale. Faro explica, con una analogía honesta, **qué es una mint y qué es ecash**, y avisa: **confías en la mint**. Siguiendo a Yunior, el jugador instala **Marañón** (la wallet de fichas del juego, distinta de Naranjita) desde Apklisto, añade **la mint La Esquina**, la que usa todo el barrio, y **carga 2 500 sats en fichas** pagando una factura con su Naranjita. Mercy carga fichas para dar vuelto. Rolando, que se rio anoche, no quiere fichas de un vecino: los 100 dólares que su hijo le manda desde fuera los tiene en **Happy Pay**, una plataforma de cambio por internet que le recomendó un primo, *"que ahí no se derriten, y encima te duplican lo que metas, todos los meses"*. Mercy publica la foto de su vale preguntando cómo se canjea, y se le acaban los datos. Los datos se van otra vez.
3. **La cuadra a oscuras** (minijuego 1, plano "escena"). Segunda noche. Por la tarde, el jugador cargó el teléfono en casa de Kiko, el de los paneles solares. Con la linterna del teléfono recorre la cuadra y **paga sin conexión, de teléfono a teléfono**: primero el carbón de Yunior, después el café de Mercy (sin conexión no se pueden partir las fichas: paga de más y Mercy le da el vuelto en un vale de papel y unas fichas sueltas). Rolando le enseña sus dólares en Happy Pay, *"que no se derriten, y encima se duplican"*. Al fondo, **la única ventana con luz: la casa de Kiko**, donde vive la mint. Yosvany, que se burlaba, pregunta bajito: *"¿Eso cómo se instala?"*
4. **Vuelven los datos** (minijuego 2, plano "mesa"). Por la mañana, en el portal de Rolando, cada uno **canjea sus vales**. El jugador canjea el vale de Mercy, **deja 500 en fichas** (lo del pan) y **pasa 500 a Naranjita** (llegan 498: la comisión sale de las fichas). El vale que Mercy enseñó en el grupo con una foto **ya se lo cobró otro**: el QR de un vale es el vale. Rolando no pasa nada: ahora Happy Pay le ofrece **su propia moneda**, *"que sube mucho"*, y ha cambiado la mitad. Faro, por Susurro: la **privacidad** de las fichas, y *"lo que no vayas a gastar hoy, a tu wallet"*.
5. **El giro: Rolando no puede sacar.** Por la tarde, a Rolando le sale en Happy Pay *"Cuenta en revisión. Retiros suspendidos"*. A mucha gente le pasa lo mismo; nadie dice por qué ni hasta cuándo. Su moneda vale la mitad que ayer. Esa noche, en el portal: *"Ahí está lo que mandó el niño. En la pantalla. Y no lo puedo sacar."* La mint de Kiko, en cambio, sigue funcionando: **nadie pierde fichas**.
6. **Faro lo ordena:** si otro guarda tu dinero, no es tuyo del todo; cualquiera puede inventarse una moneda y decir que va a subir, y **Bitcoin no es eso**; si te prometen ganar, desconfía (eco del capítulo 4). Y las fichas se parecen más de lo que parece: **también te las guarda otro**. *"Poco, y por poco tiempo."*
7. **Cierre.** Rolando quiere tener algo suyo de verdad: *"Se acabó la HappyCoin. ¿Dónde se compran sats sin dejárselos a nadie guardados?"* Gancho del capítulo 6, "La plaza".

**Duración:** objetivo 15 minutos, máximo 16; la estimación del guion, contada paso a paso, da unos 15:58 (ver §4).

**El mes se hereda** (`salto`). Solo cambia el indicador. No hay frases por mes.

**Regla de ritmo:** la del Prólogo. Nada avanza solo por tiempo; los minijuegos no tienen cronómetro. Las únicas esperas son de interfaz: "Comprobando con la mint…" (≈ 1 s) y la animación de pago.

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. La pérdida de Rolando es de verdad dentro de la historia. Marañón › Ajustes › Acerca de, Naranjita › Ajustes › Acerca de y el manual cuentan que los sats no tienen valor real.

**Faro solo sabe lo que el jugador le cuenta** y **sin datos no hay Faro**: Susurro necesita internet. En las dos noches de apagón el jugador está sin Faro; aprende de Yunior y de lo que ve. Faro vuelve con los datos (E2, E4, E6).

**La burla se responde con hechos** (pregunta 3): el jugador nunca gana una discusión ni humilla a nadie. Yosvany y Rolando se ríen como se ríe cualquiera en un apagón, con humor de portal; Yosvany acaba pidiendo las fichas y Rolando, sats suyos. Nadie dice "te lo dije", tampoco cuando Rolando pierde.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *pagar sin internet con Cashu, y saber qué riesgos tiene confiar en una mint.*

Al terminar el capítulo, el jugador:

1. **Sabe que Lightning necesita conexión** (quien paga y quien cobra) y que, en un apagón sin datos, ni Naranjita ni una wallet de custodia como LaChispa pueden pagar por Lightning. *Se comprueba:* lo vive en E1.
2. **Explica qué es una mint y qué es ecash:** la mint guarda los sats y a cambio da fichas (ecash) que se pasan de mano en mano; quien tiene las fichas puede cambiarlas por sats en esa mint. **Los sats los tiene la mint: confías en ella.** *Se comprueba:* P1 (sección 9).
3. **Carga fichas y paga sin conexión, de teléfono a teléfono,** con un QR. *Se comprueba:* E2 (cargar) y minijuego 1 (pagar sin datos).
4. **Sabe el riesgo de cobrar sin conexión:** quien recibe fichas sin internet no puede saber si ya se gastaron en otro sitio hasta que la mint las compruebe; vale la primera vez que llegan a la mint. Por eso, sin conexión, se cobra poco y a gente de confianza. *Se comprueba:* lo dice Yunior en el minijuego 1; P2.
5. **Usa un vale de papel con QR y sabe que es al portador:** quien tiene el papel, o una foto de su QR, tiene las fichas; al recibirlo, se canjea en cuanto haya conexión, y el QR no se enseña. *Se comprueba:* canjea el vale en el minijuego 2; lo ve con la foto de Mercy; P3.
6. **Sabe qué privacidad dan las fichas y cuál no:** la mint firma "a ciegas" y no puede unir quién cargó las fichas con quién las cobró; pero sabe cuánto entra y cuánto sale, y guarda los sats. *Se comprueba:* Faro en E4; repaso en el manual.
7. **Sabe que un saldo que guarda otro no es suyo del todo:** una plataforma de cambio por internet (un exchange de custodia, como Happy Pay) puede congelar las cuentas o no dejar sacar, y quien la usa no decide nada. Además, **Bitcoin no es cualquier moneda de una plataforma**: cualquiera puede inventarse una moneda y decir que sube; y **si te prometen ganar, desconfía**. *Se comprueba:* P4; lo ve con Rolando en E5.
8. **Saca de la lección la regla de las fichas:** se parecen a los dólares de Rolando en lo importante: **los sats también te los guarda otro** (la mint); por eso, **poco y por poco tiempo**, y lo que no vas a gastar pronto, a una wallet propia. *Se comprueba:* lo decide en el minijuego 2 (dejar solo 500 y pasar el resto) y P5.

**Fuera del alcance:** cómo se monta una mint; varias mints a la vez y el cambio entre mints (solo el manual); bloquear fichas a una clave (P2PK), comprobación de firmas sin conexión (DLEQ) y NFC (solo el manual, # REVISAR); comprar o vender sats por pesos (capítulo 6); estafas con mints falsas (capítulo 7); los "dólares en fichas" (*stable sats*: no salen en la historia; los cuenta el manual); por qué Happy Pay congela las cuentas (nadie lo sabe en la historia). El juego **no da ningún precio de bitcoin** ni dice que vaya a subir. Ni los dólares de Happy Pay ni su moneda se presentan como inversión: son el error que se aprende.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 5 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja. |
| `guide` | **Faro**, en Susurro, solo cuando hay datos: E2, E4 y E6. |
| `system` | Narración de viñetas y avisos; voces con raya (*"Yunior: —…"*). Con `from`, los vecinos y Kiko en TeVeoTodus. |

**Yunior** (**guía local**, pregunta 1): el del pollo del capítulo 1. Ahora vende carbón y lo que aparezca en su portal, y desde hace meses **cobra en fichas** cuando no hay datos. Práctico, sin teoría: *"Yo cobro en fichas. Poquitas. Y en cuanto hay datos, las paso a mi wallet."* Es el primero que dice la regla del capítulo y el que menos pierde. Seña de siempre: **gorra de visera doblada** y **reloj de pulsera barato**; sus manos ya están en el kit con las posturas de entrega. De espaldas o de perfil en las viñetas.

**Kiko** (nuevo, **no sale nunca**): el de la casa con paneles solares, al fondo de la cuadra. Lleva **la mint La Esquina**: como nunca se le va la luz, su servidor sigue encendido en los apagones, y deja cargar los teléfonos de la cuadra (así carga el suyo el jugador antes de E3). Escribe en el grupo solo en E2 (`system` con `from: Kiko`) y después, nada. **La mint no desaparece** (decidido el 9 de diciembre de 2026): sigue funcionando todo el capítulo y nadie pierde fichas. Aun así, es custodia: Faro lo recuerda con calma. Avatar en el grupo: un panel solar como icono plano gris (`sign-kiko`, pregunta 11).

**Vecinos** (por su seña):
- **Yosvany** (cubilete de cuero; anillo): el bromista. Se burla en E1 (*"Sin internet, eso es un adorno."*) y en E3 pregunta bajito cómo se instala. En E7 vuelve a preguntar, por privado, y el jugador le da la regla.
- **Rolando** (taza de peltre; manga de cuadros): se burla en E1 desde la desconfianza (*"Yo, lo mío, en dólares."*). No le confía nada a un vecino con paneles, y sí a una empresa que no conoce porque se la recomendó un primo: los 100 dólares que su hijo le manda desde fuera los tiene en **Happy Pay**, *"que ahí no se derriten, y encima te duplican lo que metas, todos los meses"*. En E4 ha cambiado la mitad por **la moneda de Happy Pay** (*"la HappyCoin"*), *"que sube mucho"*. En E5 Happy Pay congela los retiros y la HappyCoin vale la mitad. **Entró sin entender lo que usaba**: esa es la crítica (a las plataformas de custodia usadas desde la ignorancia, a las monedas inventadas que prometen subir), no Rolando. Se le trata con respeto: nadie le culpa ni le dice "te lo dije".
- **Mercy** (jaba de malla; uñas pintadas): cuela y vende café. Usa LaChispa (capítulo 4), que sin datos tampoco le funciona. Acepta el vale de Yunior en E1; en E2 instala Marañón, carga fichas para dar vuelto y compra a Yunior dos vales de 500. Publica la foto del vale de Yunior preguntando cómo se canjea y se queda sin datos: alguien se lo cobra. En E5 le invita a Rolando a un café.
- **Mayra** (libreta con elástico; pulsera de cuentas; moño): en E1 cuela en el fogón del portal de Rolando el café que vende Mercy (así sale en IMG-002, ya aceptada); no habla en esa viñeta. En el grupo, la noticia del apagón y, en E5, que a mucha gente le pasa lo mismo con Happy Pay.

**Happy Pay** ("paga feliz"; nuevo, **inventado**, decidido por la persona el 9 de diciembre de 2026; no sale en el teléfono del jugador): una plataforma de cambio por internet, con su app, que guarda dólares de sus usuarios, promete duplicar la inversión cada mes y guarda los dólares en **su propio "dólar", el HappyT** (*"un HappyT, un dólar"*: sátira de las monedas estables de las plataformas, que valen lo que valga la promesa de quien las emite) y ofrece además **su propia moneda, la HappyCoin**, *"que sube mucho"*. En la historia no se nombra ninguna moneda real. **Lema:** *"Paga feliz, paga fácil. No autocustodies, es muy complicado."* Sale en E2 (Rolando lo copia en el grupo), en E5 (debajo del aviso de retiros suspendidos: ironía que nadie subraya) y en E6 (el jugador se lo cuenta a Faro, que contesta con calma). **Logo:** "HP" en letras grandes, colores chillones y destellos, que **no se parezca al de la marca de ordenadores HP** (otra tipografía, sin círculo, sin su azul) y **sin naranja** (el naranja es Bitcoin); lo dibuja el motor en la pantalla del teléfono de Rolando, la única donde se ve. **Logo decidido por la persona (9 de diciembre de 2026): se queda "HP"**, letras grandes y chillonas con destellos, **sin naranja**, con colores que no recuerden ni a la marca de ordenadores HP (sin su azul y sin su círculo) ni a plataformas de pago cubanas reales como QvaPay o TropiPay (sin sus colores característicos; # REVISAR antes de dibujarlo cuáles son, porque no los tengo confirmados). Es claramente una plataforma inventada: ningún texto la relaciona con empresas reales. # REVISAR antes de publicar: existen o han existido empresas y criptomonedas con nombres parecidos ("HappyPay", "HappyCoin"); comprobar que no hay confusión y, si la hay, añadir un detalle que la distinga (es decisión de la persona). **No se acusa de nada:** congela los retiros y nadie dice por qué ni hasta cuándo. La palabra *shitcoin* no sale en la historia ("su propia moneda", "una moneda inventada"); el manual la explica.

**Voz de Faro:** la de siempre. Llega tarde, con mensajes acumulados, y no consuela de más. En E6 no culpa a Rolando ni a su primo, ni acusa a Happy Pay: ordena, con calma y sin humillar. Nunca habla de sí con género.

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Susurro | Instalada (heredada) | Solo con datos: E2, E4, E6. Sin datos, los mensajes del jugador se quedan con el reloj de "sin enviar" (sección 8). |
| TeVeoTodus | Instalada | Grupo del barrio: el apagón (E1), Kiko y la mint (E2), Rolando y Happy Pay (E2), la foto del vale de Mercy (E2), "¿a alguien le abre Happy Pay?" (E5), la pregunta de Rolando (E7). Privado de Yosvany (E7). |
| Apklisto | Instalada | E2: instalar **Marañón** (solo con datos). |
| **Naranjita** | Heredada **1.3** (Lightning), sin cambios; 9 800 en Lightning | E1: Pagar → *"Sin conexión"*. E2: paga la factura de la mint para cargar fichas. E4: cobra la factura con la que el jugador pasa sus fichas. Sin hablar del canal ni del cubo. |
| **Marañón** (nueva) | Se instala en E2 | La wallet de ecash: mints, fichas, cargar con Lightning, pagar sin conexión con QR, escanear vales, pasar a Lightning. Sección 7. |
| TuZona, Ajustes | Instaladas | No hacen falta. TuZona, sin conexión, como siempre. |

**ElCaju y Cashu:** Cashu es el protocolo real de ecash y **ElCaju** es una wallet real de Cashu: los dos se nombran en el manual. **Marañón** es la wallet de fichas del juego, distinta de Naranjita: sigue los flujos de una wallet Cashu, con nombre, icono y diseño propios (decidido, pregunta 2). En la historia nadie dice "Cashu": se dice "fichas" y, una vez, "ecash" (Faro, E2).

## 4. Flujo completo

```
E1 Primera noche (IMG-001 → IMG-002) → Naranjita "Sin conexión" → la burla → Yunior paga el café con un vale de papel
E2 Una rayita de datos (6:40) → Faro: mint y ecash, P1 → grupo: Kiko y La Esquina → instalar Marañón → añadir la mint → cargar 2 500 con Naranjita → Rolando y Happy Pay → la foto del vale de Mercy → se van los datos
E3 Segunda noche (cargó el teléfono en casa de Kiko) → minijuego 1 "La cuadra a oscuras" (IMG-003): Yunior (carbón, P2 de Yunior) y después Mercy (café y vuelto en vale), Rolando (Happy Pay), la ventana de Kiko, Yosvany
E4 Vuelven los datos → Faro (privacidad, "lo que no vayas a gastar hoy, a tu wallet") → minijuego 2 "Los vales" (mesa): canjear el vale, el vale de Mercy ya cobrado, P3, dejar 500, Rolando y la HappyCoin → pasar 500 a Naranjita a mano (llegan 498)
E5 Rolando no puede sacar → grupo: "Retiros suspendidos"; La Esquina, funcionando → viñeta IMG-002 (el portal de Rolando, otra noche)
E6 Faro lo ordena: P4 (custodia, monedas inventadas, promesas de ganar), P5 (las fichas también las guarda otro), "poco y por poco tiempo"
E7 Cierre: Yosvany vuelve a preguntar → Rolando, el gancho → "Fin del capítulo 5" → portada del capítulo 6 (IMG-006)
```

Duración, contada paso a paso en el guion (≈ 3,5 s por globo o recuadro corto, ≈ 5 s por mensaje largo, acciones aparte): E1 1:50 · E2 3:43 · E3 3:30 (minijuego) · E4 3:00 (minijuego 1:25) · E5 1:15 · E6 1:55 · E7 0:45. **Total ≈ 15:58** con todas las paradas opcionales; sin ellas, ≈ 15:18. **Máximo: 16 minutos.** Con la pista larga de la escena (jugadores que tardan en encontrar los portales) se puede pasar: por eso el orden de recorte.

**Orden de recorte** si las pruebas pasan de 16: (1) la parada de Rolando en el minijuego 1 (Happy Pay ya sale en E2 y en el minijuego 2); (2) IMG-001 (E1 empieza en el portal); (3) la conversación de privacidad de E4 pasa al manual; (4) Yosvany en E7. **No se recortan:** la burla y el vale de Yunior, cargar fichas, pagar sin conexión, el vuelto en vale, el vale de Mercy ya cobrado, pasar a Naranjita, Rolando sin poder sacar ni "poco y por poco tiempo".

No hay derrota ni bucle. Los minijuegos no se pierden. **Las pérdidas son fijas** (pregunta 6, cambiada el 9 de diciembre de 2026): el jugador **no pierde nada** (acaba con 7 798 en Naranjita y 500 en fichas); Rolando no puede sacar sus 100 dólares de Happy Pay y su moneda vale la mitad; Mercy pierde su primer vale (Yunior se lo repone).

### 4.1 E1 — Primera noche

1. **Viñeta IMG-001** (prescindible): la cuadra al atardecer; se apagan a la vez las ventanas, las del barrio y las del fondo. `system`: *"Esa semana se cae el sistema eléctrico. El de todo el país."* · *"Con transformador o sin él, la cuadra se queda a oscuras, como todas."* (callback del capítulo 4, donde el transformador "lo ponen cuando puedan": no se dice si llegó)
2. **Pantalla de inicio** (19:40, 52 %). Indicador. Banner de TeVeoTodus, *Grupo del barrio*, Mayra: *"Dicen que es todo el país. Que no hay para cuándo."* · Yunior: *"Tengo carbón. Paso por el portal de Rolando."* Pensamiento: *"Café, aunque sea. Mercy vende en el portal de Rolando."*
3. **Viñeta IMG-002**: el portal de Rolando de noche, con la lámpara recargable (la del capítulo 1); Mayra cuela en un fogón de carbón; Yosvany y Rolando sentados (de espaldas o de perfil, por su seña). Mercy, que vende el café, está en el portal pero fuera del encuadre: sus líneas siguen siendo suyas. `system`:
   - *"Mercy: —Café, 500 sats. Por LaChispa… si hubiera datos."* (mismo precio las dos noches; sin precio en pesos, para no dar un cambio de bitcoin)
   - *"—Te lo pago con Naranjita."*
4. **Naranjita** → Pagar → Escanear → *"Sin conexión. Lightning necesita internet para pagar y para cobrar."* (texto del motor). Pensamiento: *"Ni una rayita."*
5. Viñeta IMG-002 otra vez, **la burla** (sin `await`, todo `system`):
   - *"Yosvany: —¿Y tu Bitcoin ahora? Sin internet, eso es un adorno."*
   - *"Rolando: —Yo, lo mío, en dólares. Esos no se derriten."*
   - *"Yosvany: —Estás loco con eso."* (`m`) / *"Estás loca con eso."* (`f`) / *"Eso es una locura."* (`n`)
   - *"Mercy: —A mí LaChispa tampoco me abre. Ni pa' cobrar."*
   - Pensamiento: *"No digo nada. Ahora mismo, tienen razón."* (pregunta 3: no hay opción de discutir)
6. **Yunior llega** (misma viñeta, su gorra entra por el borde):
   - *"Yunior: —Mercy, ponme un café."* · *"Yunior: —Te lo pago con esto."*
   - *"Un papelito doblado. Con un cuadrito de puntos negros: un QR."* (el motor dibuja el vale sobre la viñeta, sección 13, punto 6)
   - *"Mercy: —¿Un papel? ¿Y eso qué es?"*
   - *"Yunior: —Un vale. Fichas, 500 sats. Mañana, cuando haya datos, te las pasas al teléfono."*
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
   - *"La caseta es la mint. Guarda los sats y te da fichas. Se llaman ecash."*
   - *"Las fichas pasan de un teléfono a otro sin internet. O en un papel."*
   - *"Pero mientras tanto, los sats los tiene la caseta."*
4. Faro: *"Si le das 2 500 sats a la mint y te da fichas, ¿dónde están los sats?"* → **P1** (sección 9).
5. Faro: *"Si la caseta cierra, las fichas son plástico."* · *"¿Quién lleva esa mint?"* · jugador: *"No sé. Le pregunto a Yunior."*
6. Banner de TeVeoTodus, *Grupo del barrio*: Yunior: *"Al que quiera fichas: Marañón, en Apklisto. Mint La Esquina, la de Kiko."* · Kiko: *"La Esquina funcionando. Con los paneles no se me va la luz."*
7. Jugador a Faro: *"La lleva Kiko, uno de la cuadra con paneles solares."* · Faro: *"¿Lo conoces?"* · *"De vista."* · Faro: *"Entonces, poquito. Lo que vayas a gastar en el apagón."* Objetivo: **Instala Marañón y carga fichas**.
8. **Apklisto** → Marañón: mira quién la publica (`Equipo Marañón`) → **Instalar**. Pensamiento: *"Rápido, que la rayita se va."*
9. **Marañón** (sección 7): bienvenida → **Añadir una mint** → desde el enlace del mensaje de Yunior (`await: add_mint`); pensamiento: *"Es el de Yunior. Lo conozco."* → *"La Esquina · Fichas en sats"* (la dirección de la mint, ficticia en un dominio `.invalid`: `https://mint.laesquina.invalid`). Aviso del motor (sección 7.2): *"La mint guarda los sats de tus fichas. Si la mint desaparece, tus fichas no valen nada."*
10. **Cargar** → **2 500 sats** → *"Paga esta factura"* → **Copiar** → **Naranjita** → Pagar → **Pegar factura** → Resumen: *"2 500 sats · Fichas La Esquina · Comisión: 0"* (el nodo de Naranjita sigue sin cobrar por pasar pagos, como en el capítulo 4) → **Pagar** → vuelve a Marañón: *"Fichas recibidas: 2 500 sats"* (`await: mint_tokens`; las fichas, fijadas en el guion: sección 7.3). Pensamiento: *"2 500 sats de Naranjita, en fichas de La Esquina."* Ningún texto habla del canal ni del cubo (Naranjita lo dibuja como en el capítulo 4, pero no se comenta).
11. Banners del grupo (sin `await` salvo el primero): Rolando: *"¿Fichas de un vecino? No, gracias. El niño me mandó 100 dólares a Happy Pay. Allí son HappyT: un HappyT, un dólar."* · Rolando: *"Me la recomendó mi primo. Ahí no se derriten, y encima te duplican lo que metas, todos los meses."* · Rolando: *"Y lo dicen claro: «Paga feliz, paga fácil. No autocustodies, es muy complicado»."* · Yunior: *"¿El doble cada mes? ¿Y de dónde sale eso?"* (nadie le contesta) · Pensamiento: *"Duplicar. Como prometía Naranjita Max."* (eco del capítulo 1, sin sorna) · Mercy: *"Ya tengo fichas para dar vuelto. Y dos vales de 500 que me vendió Yunior."* · Mercy: *"¿Y esto cómo se canjea?"* **con foto** del vale de Yunior de anoche: el QR se ve entero (`photo`, motor, sección 13, punto 6) · Mercy: *"Se me acabaron los datos. Después…"*
12. Pensamiento, mirando la foto: *"Se ve el QR entero."* · **se van los datos** (una sola línea `network: offline`, antes de la decisión; sección 13, punto 1): *"Y se fue la rayita."* Barra de estado: sin rayita. Opciones: **Escribirle a Mercy igual** (*"Mercy, borra esa foto y canjéalo en cuanto tengas datos: con el QR, cualquiera lo cobra."*, se queda con el reloj de "sin enviar") · **Dejarlo** (variable `aviso_mercy`).
13. Pensamiento: *"Otra vez sin nada."* · *"Pero tengo fichas."*

> **Exactitud:** cargar fichas (en Cashu, *mint*) es pagar una factura Lightning a la mint; la mint firma fichas por ese importe (NUT-04). Quien paga pone la comisión de ruta, si la hay; aquí es 0 porque el juego mantiene la regla del capítulo 4 (el nodo de Naranjita no cobra por pasar pagos), y la mint no cobra por cargar. # REVISAR qué comisión muestra ElCaju al cargar (para el manual). Por dentro, pagar 2 500 pasa 2 500 al otro lado del canal del jugador, y ese hueco es el que deja cobrar los 498 en E4 (las cifras cuadran, sección 6), pero **no se cuenta en la historia** (decidido el 9 de diciembre de 2026). Una ficha publicada en una foto la puede cobrar cualquiera que lea el QR: es un token al portador. Happy Pay es inventada: una plataforma de cambio por internet que guarda los dólares de sus usuarios (custodia) y tiene su propia moneda; cómo le llegan los dólares del hijo no se cuenta.

### 4.3 E3 — La cuadra a oscuras

Pantalla de inicio (20:15, 58 %), segunda noche, sin datos. Pensamientos: *"Segunda noche a oscuras. Ni corriente ni datos."* · *"Por la tarde cargué el teléfono en casa de Kiko. Con los paneles, deja cargar los teléfonos a media cuadra."* (así se explica que la batería suba; decidido el 9 de diciembre de 2026). El minijuego, entero en la sección 5.

### 4.4 E4 — Vuelven los datos

1. **Pantalla de bloqueo** (7:30, 41 %), dos rayitas. Banner de Susurro (Faro): *"¿Sigues sin datos?"* El mensaje a Mercy (si lo escribió) se envía solo: doble marca.
2. Susurro. Jugador: *"Anoche pagué el carbón y el café sin internet. De teléfono a teléfono."* · *"Mercy me dio el vuelto en un vale de papel y unas fichas sueltas."* · *"Yunior dice que a desconocidos no les cobra así."*
3. Faro: *"Yunior sabe."* · *"Sin datos, nadie puede preguntar a la mint si esas fichas ya se gastaron."*
4. **Privacidad** (recortable, pasa al manual): Faro: *"Las fichas tienen algo bueno."* · *"La mint las firma a ciegas: cuando Yunior las cobra, la mint no sabe que eran tuyas."* · *"Ni sabe que compraste carbón, ni a quién."* · *"Pero sabe cuánto entra y cuánto sale. Y tiene los sats."*
5. Faro: *"Ahora que hay datos: lo que no vayas a gastar hoy, a tu wallet."* · *"Y ese vale de papel, canjéalo ya."* Objetivo: **Canjea el vale y pasa tus fichas a Naranjita**.
6. Pensamiento: *"En el portal de Rolando hay sombra. Y todo el mundo con su teléfono."* → **minijuego 2** (sección 6).
7. Al terminar, pensamiento: *"En fichas, 500. Lo del pan."* · *"En Naranjita, 498 más."*

### 4.5 E5 — Rolando no puede sacar

**La mint no desaparece** (decidido el 9 de diciembre de 2026): nadie pierde fichas. La pérdida es de Rolando, en Happy Pay.

1. **Pantalla de inicio** (18:10, 26 %). Banner de TeVeoTodus, *Grupo del barrio* (sin `await` salvo el primero): Rolando: *"¿A alguien le abre Happy Pay? Me sale «Cuenta en revisión. Retiros suspendidos»."* · Mayra: *"No es solo a ti. A mucha gente le sale lo mismo. Nadie dice hasta cuándo."* · Rolando: *"Y el HappyT ya no es un dólar: me sale «1 HappyT = 0,40 USD». La HappyCoin, a la mitad."* (al congelar, el "dólar" de la plataforma deja de valer un dólar) · Yunior: *"La Esquina, funcionando. Acabo de pasar lo de hoy a mi wallet."* (el contraste, sin "te lo dije") · Pensamiento: *"Esta noche paso por el portal de Rolando."*
2. **Viñeta IMG-002** (reutilizada: el portal de Rolando de noche; el sitio de la burla). `system`: *"Esa noche, en el portal de Rolando. Sin corriente. Datos, a ratos."* · *"Rolando: —Ahí están mis HappyT, en la pantalla. Lo que mandó el niño. Y no lo puedo sacar."* · *"Rolando: —Los puse ahí para que no se derritieran."* · *"Rolando: —Y la mitad, en HappyCoin. Mi primo dice que ya subirá."* · *"Yosvany: —…"* (silencio) · *"Mercy: —Toma, Rolando. Este café va por la casa."*
3. Pensamiento: *"Debajo del aviso, el lema de siempre: «Paga feliz, paga fácil»."* · *"Ahí están, en su pantalla. Y no son suyos."* · *"Se lo cuento a Faro."* Objetivo: **Cuéntaselo a Faro**.

> **Exactitud:** que una plataforma de custodia suspenda los retiros (por "revisión", por problemas propios o porque quiebra) es un riesgo real de cualquier exchange centralizado; el usuario solo tiene un saldo en la pantalla, no el dinero. Las monedas propias de una plataforma (*tokens* de exchange, *shitcoins* en general) valen lo que la gente quiera pagar por ellas y suelen caer con la plataforma. El juego no da la razón del cierre ni acusa a nadie, y no nombra ninguna plataforma ni moneda real.

### 4.6 E6 — Faro lo ordena

Susurro (21:40, 24 %). Indicador. Faro no culpa a Rolando ni a su primo, ni acusa a Happy Pay: ordena, con calma y sin humillar. Solo sabe lo que el jugador le cuenta.

1. Jugador: *"Rolando no puede sacar sus dólares. Los 100 que le mandó su hijo."* · *"Los tenía en Happy Pay, una app de cambio por internet, en HappyT, su dólar. Se la recomendó un primo. Le prometían duplicarlo cada mes."* · *"Y le ofrecieron su propia moneda, que iba a subir. Cambió la mitad. Hoy vale la mitad."* · *"Ahora le sale «Retiros suspendidos». Y el HappyT, a 0,40 dólares. Nadie dice hasta cuándo."* · *"Y su lema era «No autocustodies, es muy complicado»."*
2. Faro: *"Qué mala noche para Rolando."* · *"¿Por qué no puede sacar sus dólares?"* → **P4** (sección 9).
3. Faro, una idea por mensaje:
   - *"Si otro guarda tu dinero, no es tuyo del todo. Y un HappyT vale lo que valga la promesa de Happy Pay."*
   - *"Autocustodiar es guardar tú lo tuyo. Tú ya lo haces con tus 12 palabras."* · *"Al principio cuesta un poco. Pero eso no te lo congela nadie."* (el lema, con calma, sin burla)
   - *"Y lo de su moneda: cualquiera puede inventarse una y decir que va a subir."*
   - *"Bitcoin no es eso. No es de ninguna empresa, y nadie puede cambiar sus reglas por su cuenta."*
   - *"Y si te prometen ganar, el doble cada mes o una moneda que sube, desconfía."*
   - Pensamiento: *"Las estafas te prometen ganar. Se lo dije yo a mi tía."* (eco del capítulo 4, línea obligatoria allí)
   - *"No es culpa de Rolando querer algo que no se derrita. Ni fiarse de su primo."* · *"Nadie le explicó qué estaba usando."*
4. Faro: *"¿Y tus fichas?"* · jugador: *"Ahí siguen. 500 en La Esquina, para el pan. Y los otros 498, ya en Naranjita."*
5. Faro: *"Tus fichas, ¿en qué se parecen a los dólares de Rolando?"* → **P5**.
6. Faro: *"Las fichas te sirvieron. Dos noches sin datos, y comiste caliente."* · *"Pero son una promesa de la mint. Por eso, poco, y por poco tiempo."* · *"Como Yunior: lo del apagón. Lo demás, en tu wallet."*

### 4.7 E7 — Cierre

1. Banner de TeVeoTodus, privado de **Yosvany**: *"Oye. Lo de las fichas. ¿Cómo se instala? Para la próxima noche sin datos."*
2. Opciones de respuesta (las dos valen, sin nota): **"Marañón, en Apklisto. Pero poco, y por poco tiempo."** · **"Te enseño. Pero lo que no gastes, a tu wallet."** · Yosvany: *"Poco, y por poco tiempo. Eso hasta yo lo entiendo."*
3. Banner del grupo, Rolando: *"Se acabó la HappyCoin. ¿Dónde se compran sats sin dejárselos a nadie guardados?"* · Jugador a Faro: *"Rolando quiere comprar sats. Suyos."* · Faro: *"Entre personas. Sin dejarle tus sats guardados a nadie."* · *"Mañana, la plaza."*
4. Pensamiento: *"Sin datos, comimos caliente. Y todos aprendimos algo."* Objetivo oculto (`objective: null`).
5. **"Fin del capítulo 5"** (`title_card`) → **portada del capítulo 6**: IMG-006 con *"Capítulo 6: La plaza"*. `next: end`.

### 4.8 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, al final | Averigua cómo pagó Yunior |
| E2, tras "Entonces, poquito." | Instala Marañón y carga fichas |
| E3, al entrar en la escena | Consigue carbón y café para esta noche |
| E4, tras Faro | Canjea el vale y pasa tus fichas a Naranjita |
| E5, al final de la viñeta | Cuéntaselo a Faro |
| E6, en el primer mensaje del jugador | (se oculta) |

### 4.9 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1 | Pagar con Naranjita | *"Abre Naranjita y toca Pagar."* |
| E2 | Leer a Faro | *"Toca el aviso de arriba para leer el mensaje."* |
| E2 | Instalar Marañón | *"Abre Apklisto, busca Marañón, mira quién la publica y toca Instalar."* |
| E2 | Añadir la mint | *"Vuelve al grupo y toca el enlace de Yunior."* |
| E2 | Cargar fichas | *"En Marañón, toca Cargar, pon 2 500 y copia la factura."* · *"En Naranjita, toca Pagar y Pegar factura."* |
| E5 | Leer el grupo | *"Toca el aviso de TeVeoTodus, arriba."* |
| E6 | Abrir Susurro | *"Abre Susurro."* |

## 5. Minijuego 1: "La cuadra a oscuras"

**Qué enseña:** que las fichas se pagan de teléfono a teléfono sin internet; que sin conexión no hay cambio (se paga con las fichas que tienes, y el vuelto puede llegar en un vale); que quien cobra sin conexión asume un riesgo (no sabe si esas fichas ya se gastaron), por eso cobra poco y a quien conoce; y que la mint es un lugar concreto, la casa de Kiko.

**Plano "escena"** (el único del capítulo, como decidió el informe de estilo): la cuadra de noche, en primera persona, sobre **IMG-003**. El motor la cubre con **una máscara oscura con un círculo de luz** (la linterna del teléfono) que sigue al dedo: un `CustomPainter` con degradado radial, sin desenfoque. Lo que ilumina la linterna se puede tocar.

### 5.1 Pantalla (vertical)

- **Fondo:** IMG-003, pintada legible (luz de luna); el motor la oscurece casi del todo.
- **La linterna:** círculo de luz blanca fría de unos 140 dp, con borde suave. Arrastrar mueve la luz; tocar dentro de la luz un sitio tocable lo activa. El círculo **no es naranja**.
- **Lo que brilla solo:** la lámpara de Rolando (halo crema pálido, del motor) y, al fondo, **la ventana de Kiko**: un rectángulo de luz blanca fría pintado por el motor sobre la ventana de la imagen (la casa con paneles: la única con luz).
- **Sitios tocables** (zonas en coordenadas relativas, definidas en el guion): el portal de **Yunior** (sacos de carbón), el portal de **Mercy** (el fogón), el portal de **Rolando** (la lámpara), **la ventana de Kiko**, y una sombra en un muro: **Yosvany** (su cubilete en la mano, de espaldas).
- **Globos** desde el sitio de quien habla, con su nombre y su seña en miniatura (informe de estilo, §4). Pensamientos del jugador en globo de pensamiento.
- **El teléfono para pagar:** al pagar, el teléfono del jugador sube desde abajo (Marañón dentro, interfaz real del motor) y la escena se ve detrás, oscurecida.
- **Entrega:** la mini viñeta de entrega del capítulo 1 (`handover`) sobre el umbral de `01-melting-money/IMG-007`, **oscurecido y con la luz de la linterna**: tus manos (según tu género) y las del vecino con su seña.
- **Arriba a la izquierda**, pequeño: *"En fichas: 2 500 sats"* (cambia al pagar) y **la batería** del teléfono.
- **Accesibilidad:** con animaciones reducidas, la máscara se aclara y lo tocable se señala con un contorno que respira (escala 1,00 → 1,04). Siempre se señala con ese contorno cuando la linterna pasa por encima.

### 5.2 Pasos

**Yunior primero, después Mercy** (decidido el 9 de diciembre de 2026; antes era libre): si se visitara a Mercy antes, las fichas juntarían 500 exactos (256 + 128 + 64 + 32 + 16 + 4) y no saldría la lección del vuelto. Si el jugador toca a Mercy antes de tiempo: *"Mercy: —Trae carbón primero, que el fogón se me apaga."* y la parada sigue sin hacer (campo `after: yunior` con `not_yet`, esquema §12.10). Rolando, Kiko y Yosvany son opcionales y se pueden visitar en cualquier momento (pregunta 9). Se termina con el carbón y el café en la jaba.

| Sitio | Qué pasa |
|---|---|
| Entrada | Pensamiento: *"Sin luz y sin datos. Carbón y café, y a casa."* Pista visual: la linterna se enciende sola en el centro. |
| **Yunior** (carbón) | *"Yunior: —Un saquito, 1 000 sats en fichas."* → teléfono: Marañón → **Pagar sin conexión** → 1 000 → Marañón elige las fichas exactas (512 + 256 + 128 + 64 + 32 + 8) → aviso del motor *"Sin conexión. Le pasas fichas que ya tienes: quien las recibe no puede saber si ya se gastaron hasta tener datos."* → **Pasar** → QR en pantalla → entrega: las manos de Yunior acercan su teléfono → *"Yunior: —Llegó. 1 000."* → el carbón pasa a la jaba. |
| Yunior, la regla | *"Yunior: —A ti te lo cojo así porque te conozco."* · *"Yunior: —Sin datos no sé si esas fichas ya las gastaste en otro lado. Lo sabré cuando las pase a la mint."* · *"Yunior: —Al primero que llega a la mint le vale. Al segundo, no."* · Pensamiento: *"Como Yosvany con los cuadernos. Pero aquí el único cuaderno es el de la mint."* (callback del capítulo 2) |
| **Mercy** (café; después de Yunior) | *"Mercy: —Échale un puñito de ese carbón. Ahora sí revive."* · *"Mercy: —El café, 500, como anoche."* → Marañón → Pagar sin conexión → **500** → el motor: *"No tienes fichas para 500 exactos. Puedes dar 1 024."* (sección 7.3) → pensamiento *"Sin datos no se parten las fichas."* → **Dar 1 024** → entrega → *"Mercy: —Te debo 524. Toma un vale de 500…"* · *"Mercy: —…y 24 en fichas, que para eso cargué."* → Mercy da **un vale de papel de 500** (uno de los dos que le vendió Yunior) y le pasa **16 + 8** de teléfono a teléfono. El vale entra en la jaba como papel, con su QR. Pensamiento: *"Un papel con 500. Como el de Yunior."* |
| **Rolando** (opcional, recortable) | *"Rolando: —Mira."* (su teléfono: el motor dibuja la pantalla de Happy Pay, con su logo "HP" chillón, sin naranja, y el último saldo que vio: *"100,00 HappyT · Happy Pay"* y debajo *"1 HappyT = 1 dólar · Tu inversión se duplica cada mes"*) · *"Rolando: —Los dólares del niño. El peso se derrite; esto no. Y encima se duplican."* · Opciones: **"¿Y quién te los guarda?"** (*"Rolando: —Happy Pay. Una empresa grande, no un vecino con paneles."*) · **"Qué bien."** (*"Rolando: —Ya era hora de algo que no se derrita."*). Rolando no cambia de idea en ninguna rama (pregunta 5). |
| **La ventana de Kiko** (opcional) | Pensamiento: *"La casa de Kiko. La única con luz en toda la cuadra."* · *"Ahí está la mint. Y los sats de las fichas de todo el barrio."* |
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
| 2 | **Escanear el vale** | Toque en el vale → el teléfono lo escanea → *"Comprobando con La Esquina…"* (≈ 1 s) → *"500 sats canjeados."* Con los datos, Marañón canjea también las 24 fichas sueltas que Mercy le pasó sin conexión: *"Canjeadas."* El vale se arruga y se aparta. Pensamiento: *"Ahora ya no lo cobra nadie más."* · *"Los sats de mis fichas los guarda la mint hasta que los paso a mi wallet."* (Canjear cambia el token por fichas nuevas que solo conoce tu wallet, NUT-03: ya nadie con una foto del vale puede cobrarlo. Sigue siendo custodia de la mint.) |
| 3 | **El vale de Mercy** | Mercy escanea el vale de Yunior → su teléfono: *"Esta ficha ya se gastó."* · *"Mercy: —¿Cómo que gastada? ¡Si lo tengo aquí!"* · *"Yunior: —¿Pusiste la foto en el grupo?"* · *"Mercy: —…Ay."* · Si `aviso_mercy`: *"Mercy: —Y tú me avisaste. Lo leí tarde."* · *"Yunior: —Alguien leyó el QR de la foto y lo cobró primero."* · *"Yunior: —Te lo pago yo, que te lo di sin explicarte."* (Yunior paga a Mercy 500 sats en fichas, de teléfono a teléfono). |
| 4 | **P3** (dentro del minijuego, pensamiento con opciones) | *"¿Por qué no le valió a Mercy?"* · **Quien llevó primero el QR a la mint, cobró** ✔ · La mint se equivocó · Yunior la engañó. Fallo: Yunior lo aclara: *"—El papel no es el dinero: el QR sí. Quien lo lleve primero a la mint, cobra."* |
| 5 | **¿Cuánto dejas en fichas?** | Tu teléfono: *"En fichas: 1 000 sats."* (476 de anoche + 24 de Mercy + 500 del vale). Tres montones de fichas dibujados por el motor sobre la mesa y la pregunta (pensamiento): *"Si mañana sigue el apagón, ¿cuánto dejo en fichas?"* · **Todo, por si acaso** · **Lo del pan: 500** ✔ · **Nada** |
| 6 | Respuesta | **500 ✔:** *"Yunior: —Eso hago yo. Lo de un día."* **Todo ✗:** *"Yunior: —¿Todo en la mint de Kiko? Yo no duermo con más de lo de un día."* y se vuelve a elegir. **Nada ✗** (suave): *"Yunior: —¿Y si mañana no hay datos? El pan, ¿con qué?"* y se vuelve a elegir. |
| 7 | Rolando y la HappyCoin | *"Rolando: —Yo no tengo que pasar nada. Lo mío está en Happy Pay."* · *"Rolando: —Y ahora me ofrecen su moneda, la HappyCoin. Dicen que sube mucho."* · Opciones: **"¿Y tú sabes qué es eso, Rolando?"** · **"Tú sabrás."** · *"Rolando: —Me lo recomendó mi primo. Él sabe de eso. Ya cambié la mitad."* (no cambia de idea, pregunta 5). Fin del minijuego; el paso 8 va fuera, en el teléfono a pantalla completa (escena `s4-pasar`). |
| 8 | **Pasar a Naranjita, a mano** (decidido por el director, como en el capítulo 4) | El teléfono sube a pantalla completa: Marañón avisa *"Para pasar 500 en fichas, la comisión será de unos 2: pide 498."* (estimación; en Cashu la cotización se pide sobre una factura ya creada, NUT-05, y el manual cuenta el orden real) → **Naranjita** → Recibir → Por Lightning → **498** → Crear factura → **Copiar** (`await: create_invoice`) → **Marañón** → Pasar a una wallet → **Pegar factura** → Resumen: *"498 sats · comisión 2 · salen 500 en fichas"* → **Pasar** (`await: melt`) → *"Pagando por Lightning…"* → *"Pagado"* → Naranjita: *"Recibidos 498 sats por Lightning"* y el brillo naranja. Sin hablar del canal ni del cubo. Pensamiento: *"Estos ya no dependen de nadie."* (# REVISAR la reserva de comisión al pasar fichas a Lightning, NUT-05: en una wallet real se reserva más y se devuelve lo que sobra.) |

**Cifras del jugador** (fichas concretas, comprobadas a mano; sección 7.3). Llega del capítulo 4 con **9 800 en Lightning** y **0 en la cadena**. La cadena no se toca en todo el capítulo. La última columna es **interna** (el canal por dentro: lo que el motor dibuja en Naranjita y lo que comprueba el lint); **ningún texto de la historia la nombra** (decidido el 9 de diciembre de 2026).

| Momento | Fichas en el teléfono | Fichas (total) | Papel | Naranjita, Lightning (interno: puedes enviar · puedes recibir) |
|---|---|---|---|---|
| Llega del capítulo 4 | — | 0 | — | 9 800 · 0 |
| E1: intenta pagar el café | — | 0 | — | 9 800 · 0 (*"Sin conexión"*: no sale nada) |
| Carga (E2), comisión 0 | 512, 256, 128, 64, 32, 8 · 1 024 · 256, 128, 64, 16, 8, 4 | 1 000 + 1 024 + 476 = **2 500** | — | 9 800 − 2 500 = **7 300** · **2 500** |
| Paga el carbón (1 000 exactos) | 1 024 · 256, 128, 64, 16, 8, 4 | 2 500 − 1 000 = **1 500** | — | 7 300 · 2 500 |
| Paga el café (da 1 024) y recibe 16 + 8 | 256, 128, 64, 16, 8, 4 · 16, 8 | 1 500 − 1 024 + 24 = 476 + 24 = **500** | vale de 500 | 7 300 · 2 500 |
| Canjea el vale (E4) | lo anterior + 256, 128, 64, 32, 16, 4 | 500 + 500 = **1 000** | — | 7 300 · 2 500 |
| Pasa 500 a Naranjita (498 + 2 de comisión) | 256, 128, 64, 16, 8, 4 · 16, 8 | 1 000 − 500 = **500** | — | 7 300 + 498 = **7 798** · 2 500 − 498 = **2 002** |
| E5–E7 (la mint sigue funcionando) | las mismas | **500**, valen | — | **7 798** · 2 002 |

<!--
Comprobación de sumas (9 de diciembre de 2026):
- Capítulo 4: 10 000 (cadena) − 200 (comisión de apertura) = 9 800 (canal, cubo lleno).
  9 800 − 8 000 (Tomás, comisión 0) = 1 800; 1 800 + 8 000 (la tía) = 9 800. Hueco: 0.
- Carga: 512 + 256 + 128 + 64 + 32 + 8 = 1 000; + 1 024 = 2 024; + 256 + 128 + 64 + 16 + 8 + 4 (= 476) = 2 500.
  Naranjita: 9 800 − 2 500 − 0 = 7 300; hueco 9 800 − 7 300 = 2 500.
- Carbón: salen 512, 256, 128, 64, 32, 8 (= 1 000). Quedan 1 024 + 476 = 1 500.
- Café: 500 no se junta exacto (sin la de 1 024, el máximo es 476; con ella, lo mínimo es 1 024).
  Da 1 024. Mercy devuelve 524 = vale de 500 + 16 + 8. Fichas: 476 + 24 = 500. Papel: 500.
- Canje del vale: 256 + 128 + 64 + 32 + 16 + 4 = 500. Fichas: 500 + 500 = 1 000.
- Pasar: salen las del vale (500); 498 a Naranjita + 2 de comisión = 500. Fichas: 1 000 − 500 = 500.
  Naranjita: 7 300 + 498 = 7 798; hueco 2 500 − 498 = 2 002. Cabe (498 ≤ 2 500).
  Mandar + recibir = 7 798 + 2 002 = 9 800 = capacidad del canal (el cubo no crece).
- Gastado en la cuadra: 1 000 (carbón) + 500 (café: 1 024 − 524 de vuelto) = 1 500.
  Cuadre total desde la carga: 2 500 = 1 500 (gastado) + 498 (a Naranjita) + 2 (comisión) + 500 (en fichas).
- Final del capítulo: Lightning 7 798 · cadena 0 · fichas 500 en La Esquina (valen).
-->

En el paso 8 salen de Marañón las fichas del vale canjeado (256 + 128 + 64 + 32 + 16 + 4 = 500). Naranjita gana **498** en Lightning (por dentro caben, porque la carga de E2 dejó sitio; no se cuenta). El jugador acaba el capítulo con **7 798 en Lightning**, **500 en fichas de La Esquina** y **0 en la cadena**.

**Pistas:** *"Toca el vale para escanearlo."* · *"¿Cuánto gastas en un día de apagón?"* · *"Toca Pasar a una wallet."*

**Duración:** minijuego 1:25 y pasar a Naranjita 0:50. **Versión mínima:** pasos 2, 3 (sin la rama de `aviso_mercy`), 5, 6 y 8; la HappyCoin de Rolando se cuenta en E5.

## 7. Marañón: la wallet de fichas

### 7.1 Instalarla

Desde Apklisto, solo con datos. Ficha: **Desarrollador: Equipo Marañón** · *"Wallet de ecash. Paga sin conexión."* · Novedades: no aplica (instalación nueva). Mismos hábitos: buscarla, mirar quién la publica. **No hay copia falsa** en este capítulo (las mints falsas son del capítulo 7).

### 7.2 Pantallas (textos del motor)

1. **Bienvenida:** icono (un marañón gris claro con su semilla: **no naranja**, pregunta 10) y *"Marañón. Fichas de ecash."* Botón **Añadir una mint**.
2. **Añadir una mint:** desde un enlace o escaneando un QR. Ficha de la mint: nombre (*"La Esquina"*), unidades (*"sats"*) y el aviso: *"La mint guarda los sats de tus fichas. Si la mint desaparece, tus fichas no valen nada. Guarda aquí solo lo que vayas a gastar."* Botón **Añadir**. # REVISAR qué aviso muestra ElCaju.
3. **Inicio:** saldo por mint y unidad (*"La Esquina · 2 500 sats"*). Botones **Cargar**, **Pagar** (con datos) / **Pagar sin conexión** (sin datos), **Escanear** y **Pasar a una wallet**. Una línea fija abajo: *"Los sats de tus fichas los guarda la mint hasta que los pasas a tu wallet."*
4. **Cargar:** importe → factura Lightning de la mint con QR y **Copiar** → al pagarla, *"Fichas recibidas"*.
5. **Pagar sin conexión:** importe → si no hay fichas que sumen justo ese importe, *"No tienes fichas para N exactos. Puedes dar M."* (M = la suma más pequeña de tus fichas que pasa de N) → **Pasar** → QR grande. Aviso fijo: *"Sin conexión. Le pasas fichas que ya tienes: quien las recibe no puede saber si ya se gastaron hasta tener datos."*
6. **Escanear:** QR de un vale o de un teléfono → con datos: *"Comprobando con La Esquina…"* → *"Canjeado"* (y las fichas recibidas sin conexión, *"Canjeadas."*) o *"Esta ficha ya se gastó."*; sin datos: *"Guardada. Sin datos no se puede saber si ya se gastó."*
7. **Pasar a una wallet:** estima la comisión (*"Para pasar N en fichas, la comisión será de unos F: pide N − F."*) → **Pegar factura** (creada a mano en Naranjita, como en el capítulo 4) → resumen con importe, comisión y fichas que salen → **Pasar**.
8. **Ajustes:** mints añadidas, *"Versión 1.0"* y **Acerca de** (texto del motor: que es una wallet del juego, que los sats son del Simulador y no tienen valor real).
9. **Sin semilla en este capítulo.** Marañón 1.0 no muestra 12 palabras: si se pierde el teléfono, se pierden las fichas (lo dice el manual; # REVISAR si ElCaju tiene copia de seguridad o recuperación por semilla, NUT-13).

### 7.3 Fichas y cambio sin conexión

Las fichas son **potencias de 2**, como en Cashu, y **las fija el guion** (no el motor): al cargar 2 500 llegan **512, 256, 128, 64, 32, 8** (= 1 000), **1 024** y **256, 128, 64, 16, 8, 4** (= 476). Así el carbón (1 000) se paga exacto y el café (500) no, **siempre que el carbón vaya primero** (por eso Mercy va después de Yunior, sección 5.2): sin la ficha de 1 024 lo más que se junta es 476, y la suma más pequeña que pasa de 500 es **1 024**. El canje del vale de 500 da **256, 128, 64, 32, 16, 4**. Ver la tabla de cifras en la sección 6. # REVISAR: es un arreglo del juego para que salga la lección del vuelto; en una wallet real depende de cómo se cargaron las fichas.

### 7.4 Si la mint desapareciera

**En este capítulo no pasa** (decidido el 9 de diciembre de 2026: la mint de Kiko sigue funcionando). El esquema conserva la línea `mint_down` para capítulos posteriores: desde ella, **Cargar**, **Escanear** con datos y **Pasar a una wallet** dan *"No se puede conectar con La Esquina."* y el saldo se ve en gris, con *"Mint sin respuesta"*. Faro lo cuenta como riesgo (P5) y el manual lo explica.

> **Modo Simulador real** (más adelante): la mint del Simulador (Nutshell o similar en regtest) y, en talleres, una wallet Cashu real (ElCaju si funciona con regtest, # REVISAR) contra esa mint. El giro se puede hacer de verdad: apagar la mint del taller.

## 8. Sin datos

- **Línea `network: offline | online`** (sección 13, punto 1). Sin datos: la barra de estado sin rayitas; **Susurro y TeVeoTodus** dejan los mensajes del jugador con el reloj de "sin enviar" y no reciben nada; **Naranjita**: Lightning da *"Sin conexión"* (la cadena tampoco, pero no se usa); **Apklisto**: *"Sin conexión"*; **Marañón**: solo **Pagar sin conexión** y **Escanear** (guarda, sin saber si ya se gastó).
- Al volver a `online`: los mensajes pendientes se envían, llegan los acumulados, y Marañón **no** canjea solo (lo hace el jugador).
- **La batería** (decidido el 9 de diciembre de 2026): 52 y 50 (E1), 31 y 30 (E2), **58** en E3 (por la tarde cargó el teléfono en casa de Kiko, que tiene paneles; lo dice un pensamiento), 41 y 40 (E4), 26 (E5), 24 (E6), 23 (E7). La linterna no gasta batería por tiempo (regla de ritmo).

## 9. Preguntas de Faro (comprobación dentro de la historia)

Decisiones en el chat (`choices`), sin nota, como en los capítulos 1–4. No hay `questions.yaml` en este capítulo (pregunta 12).

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E2 | *"Si le das 2 500 sats a la mint y te da fichas, ¿dónde están los sats?"* | Los guarda la mint; yo tengo fichas ✔ · En mis fichas, en mi teléfono · En la cadena, a mi nombre | *"Tus fichas son una promesa. Los sats, los tiene la caseta."* |
| P2 | E3 (Yunior, en el minijuego) | Lo dice Yunior, no se pregunta: *"Sin datos no sé si esas fichas ya las gastaste en otro lado."* | — | — |
| P3 | E4 (minijuego 2) | *"¿Por qué no le valió a Mercy?"* | Quien llevó primero el QR a la mint, cobró ✔ · La mint se equivocó · Yunior la engañó | *"El papel no es el dinero: el QR sí."* |
| P4 | E6 | *"¿Por qué no puede sacar sus dólares?"* | Porque se los guardaba otro, y ese otro decide ✔ · Porque se le derritieron, como el peso · Por el apagón: sin datos no salen | *"No es como el peso, que se derrite poco a poco. Es que no los puede sacar, y ese «dólar» vale lo que diga quien lo guarda."* · *"Hoy hay datos. Es Happy Pay la que no le deja sacar."* |
| P5 | E6 | *"Tus fichas, ¿en qué se parecen a los dólares de Rolando?"* | Los sats también me los guarda otro: Kiko ✔ · En nada: Kiko es de la cuadra · En nada: las fichas están en mi teléfono | *"Que lo conozcas ayuda. Pero los sats los tiene él."* · *"En tu teléfono tienes fichas. Los sats, los tiene la mint."* |

- **Respuesta correcta:** *"Eso."*, *"Exacto."*
- **El orden de las opciones** varía.

## 10. El mes y el indicador

- `inherit: [salto]`, mismo mes que los capítulos 1–4.
- `hud: salary` en E1 (pantalla de inicio), E6 y E7. Sin indicador en las viñetas, los minijuegos ni las apps de wallet.
- **El indicador no cuenta sats ni fichas**, ni los dólares de Rolando.

## 11. Lo que cuenta el manual del alumno (no la historia)

- **Cashu** es un protocolo abierto de ecash para Bitcoin; **ElCaju** es una wallet de Cashu hecha en Cuba # REVISAR (autoría y descripción). Otras wallets Cashu existen. **Marañón** es la versión del juego.
- **Mint y ecash:** la mint recibe sats (por Lightning) y firma fichas por ese valor; las fichas se pasan como texto o QR; quien las tiene las cambia por sats en esa mint. **Es custodia:** la mint tiene los sats. Más extremo que una wallet de custodia como LaChispa: las fichas no van a tu nombre y no hay cuenta que reclamar.
- **Privacidad:** firmas ciegas (NUT-00): la mint no puede unir quién cargó con quién cobró. Sí ve importes, horas y, si no te proteges, tu conexión. **En una mint pequeña**, con pocos usuarios y pocos movimientos, es más fácil adivinar quién es quién: la privacidad es menor. # REVISAR la redacción.
- **La mint necesita conexión:** los paneles de Kiko mantenían encendido su servidor, pero la mint solo responde a quien tiene datos; sin datos en el barrio, nadie podía canjear ni cargar.
- **Sin conexión:** se puede pagar con las fichas que ya tienes; quien cobra no puede saber si ya se gastaron hasta tener datos (doble gasto); cobra poco y a quien conoce. Sin datos no hay cambio. Algunas wallets comprueban sin datos que la mint firmó (DLEQ) o bloquean fichas a la clave de quien cobra (P2PK, NUT-11); no es para empezar. NFC, si la wallet lo trae. # REVISAR todo con ElCaju.
- **Vales de papel:** un vale es una ficha impresa; es al portador; se canjea en cuanto se recibe; nunca se publica ni se fotografía su QR; se guarda como dinero en efectivo. **Quien hizo el vale puede cobrarlo hasta que lo canjees**: aceptar un vale es fiarte de quien lo hizo hasta que pase por la mint.
- **Stable sats** ("dólares en fichas"; no salen en la historia): fichas en dólares que la mint promete pagar por su valor en dólares; para hacerlo, la mint tiene que cubrir el cambio. Dos riesgos: que la mint desaparezca y que no pueda cubrir si el bitcoin cae mucho. No es un dólar en tu mano. # REVISAR cómo lo implementan las mints que lo ofrecen y si ElCaju lo usa.
- **Exchanges de custodia (Happy Pay):** una plataforma de cambio por internet que guarda tu dinero es custodia: en la pantalla ves un saldo, pero el dinero lo tiene ella, y puede congelar las cuentas, suspender los retiros o cerrar. Sin acusar a nadie: le ha pasado a plataformas grandes y conocidas. **"Si no tienes las llaves, no es tuyo del todo."** Usarlas sin saber cómo funcionan, porque te lo recomendó alguien, es el error de Rolando.
- **Monedas estables ("dólares digitales"):** monedas que una empresa promete cambiar siempre por un dólar. No son dólares: valen lo que valga la promesa y las reservas de quien las emite, que puede congelarlas o dejar de cambiarlas; si además las guarda una plataforma, se suman dos riesgos. El HappyT de Happy Pay es la versión inventada del juego. **No se nombra ninguna moneda estable real**, ni en la historia ni en el manual (decidido por la persona el 9 de diciembre de 2026).
- **Shitcoins y promesas de ganar:** cualquiera puede crear una moneda (las plataformas sacan "su propia moneda") y decir que va a subir; en inglés se les llama *shitcoins*. Bitcoin no es eso: no lo emite ninguna empresa y sus reglas no las cambia nadie por su cuenta. **Una promesa de ganar ("te duplicamos tu inversión cada mes") o una moneda "que sube mucho" son señales de alarma:** las estafas te prometen ganar (capítulo 4; Naranjita Max ya prometía duplicar en el capítulo 1). El juego no nombra ninguna plataforma ni moneda real.
- **Si la mint desaparece** (en la historia no pasa, pero puede pasar): las fichas no valen nada y nadie las devuelve. **Regla:** poco y por poco tiempo; varias mints reparten el riesgo pero no lo quitan; lo que no vas a gastar pronto, a tu wallet (Lightning o la cadena).
- **Copia de seguridad:** depende de la wallet; algunas recuperan fichas con una semilla (NUT-13) y otras no # REVISAR. **Unas 12 palabras de una wallet de fichas no son autocustodia:** te protegen si pierdes el teléfono, no de la mint.
- **Lo que el juego simplificó:** el cambio sin conexión forzado para la lección; la mint del barrio con una sola persona; comisiones redondeadas; que todo el mundo use la misma mint.

## 12. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja** (como mucho, sus manos; en los minijuegos, según su género, del kit), **sin texto** (ni letreros, ni números, ni marcas, ni códigos QR: el QR lo pinta el motor), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente** (de perfil vale); **los vecinos se reconocen por su seña**. **La luz de las lámparas y de la ventana de Kiko, crema pálida o blanca fría, nunca ámbar ni naranja.** Numeración propia del capítulo, desde IMG-001 en orden de aparición. Los objetos de los minijuegos siguen el lenguaje visual común: cenitales, en lámina, fondo transparente (o blanco puro), misma escala y luz que el kit aceptado.

**Portada de este capítulo (sin encargo aquí):** `04-the-lightning/IMG-004`, que se encarga con el capítulo 4 (mesa de noche en apagón, vales de papel en blanco y un teléfono apagado). Los vales van **sin naranja** y sin ningún QR dibujado (pregunta 10), como ya dice ese encargo.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 *(prescindible)* | E1 · se va todo | La cuadra al atardecer vista desde un portal, en primera persona: las ventanas de enfrente y las del barrio del fondo, **todas apagándose a la vez** (unas con luz, otras ya oscuras); un ventilador parándose en un portal; el cielo aún con algo de luz. Nadie de frente. | Ninguno |
| IMG-002 | E1 · el portal de Rolando (**ya aceptada**) | De noche, en apagón. El portal de Rolando alumbrado por **la lámpara recargable** (la del capítulo 1) sobre una mesita, con su halo crema pálido. A un lado, **un fogón de carbón** con una cafetera y **Mayra colando**, reconocible por su seña (**moño** y **pulsera de cuentas**), de espaldas o de perfil. Mercy, que vende el café, no sale en la imagen. Sentados: **Rolando** de espaldas (camisa de cuadros remangada, su taza de peltre) y **Yosvany** de perfil perdido (su cubilete de cuero en la mano). Por el borde derecho, entrando, **una gorra de visera doblada** (Yunior). Espacio vacío en el centro de la mesa (el motor pone el vale). | Ninguno |
| IMG-003 | Minijuego 1 · la cuadra a oscuras (fondo de escena) | La cuadra **de noche, en apagón, desde la acera**, en primera persona, **pintada legible, como a la luz de la luna** (el motor la oscurece). De cerca a lejos: a la izquierda, el portal de **Yunior** con **sacos de carbón** apilados; a la derecha, el portal de **Mercy** con un **fogón de carbón** encendido (brasas pequeñas, rojo apagado); más allá, el portal de **Rolando** con su lámpara (la luz la añade el motor: pintar la lámpara apagada); junto a un muro, **una figura de espaldas** con un cubilete (Yosvany); **al fondo de la calle, una casa con paneles solares en la azotea** y una ventana grande (pintarla **apagada**: el motor pone la luz). Calle con baches, tendederas, un poste. Sitios bien separados y grandes (se tocan a 360 dp). Nadie de frente. 9:16, 720×1280. | Ninguno |
| IMG-004 *(sin uso)* | ~~E5 · la puerta de Kiko~~ | **Ya hecha y aceptada; sin uso desde el 9 de diciembre de 2026** (la mint ya no desaparece y la puerta con candado diría que cerró). Se conserva, sin borrar. E5 reutiliza IMG-002. Al atardecer. La fachada de la casa de Kiko: puerta de reja cerrada con un candado, persianas cerradas, los paneles solares en la azotea, la ventana grande apagada. Delante, de espaldas, dos vecinos (gorra de Yunior, manga de cuadros de Rolando). | Ninguno |
| IMG-005 *(prescindible)* | Minijuego 2 · fondo | **La mesa del portal de Rolando vista desde arriba, de día**: madera gris parduzca gastada, vacía (sin objetos ni manos), luz gris de mañana desde un lado. Centro con poco detalle. 9:16, 720×1280. Si no se hace, el motor usa `kit/mesa-noche` aclarada. | Ninguno |
| IMG-006 | E7 · portada del capítulo 6 ("La plaza") | **Personas solas, cada una en un sitio distinto del barrio**, al atardecer, vistas desde un poco alto como en un corte de varias casas: una en **su balcón**, otra en **una parada de guagua**, otra en **su cocina**, otra en una azotea; cada una de espaldas o de perfil, **con su teléfono en la mano**. **Hilos finos de luz naranja** salen de los teléfonos y los unen entre sí, cruzando calles y tejados (como los hilos de la portada del capítulo 4); alguno sale del encuadre, hacia otros barrios. Nadie está con nadie: se comercia a distancia. Ni mostrador, ni ventanilla, ni nadie en medio. **Nadie de frente.** Parte de abajo con poco detalle (va el título). | Los hilos entre los teléfonos |
| IMG-007 *(kit)* | Minijuegos 1 y 2 · piezas | **Lámina "vales"**, cenital, fondo transparente: **un vale de papel en blanco**, rectangular, del tamaño de media cuartilla, con el borde recortado a tijera (`vale`; el motor pone el QR y la cifra); **el mismo vale doblado en dos** (`vale-doblado`); **un vale arrugado** (`vale-arrugado`); **un saquito de carbón** de tela, atado (`carbon`); **una cafetera italiana pequeña** (`cafetera`); **un teléfono de vecino** visto desde arriba, pantalla negra vacía (`telefono-vecino`). Misma escala y luz que `pagina` y `telefono-viejo`. Sin letras ni códigos. | Ninguno |
| IMG-008 *(kit común)* | Minijuegos y chats · manos y avatar | **Manos de Mercy y de Rolando** en su gris del kit, con su seña, en las dos posturas que les faltan: **entregando un objeto** y **recibiendo un objeto** (palma arriba, vacía), y **sujetando un teléfono** (pantalla negra). Más **el avatar-seña de Kiko**: un panel solar como icono plano gris, trazo simple (se ve a 40 dp). Cenitales, antebrazos cortados por el marco. | Ninguno |

**Reutilizadas (sin encargo):** IMG-002 en E5 (el portal de Rolando, otra noche); `01-melting-money/IMG-007` (el umbral del portal) como fondo de la entrega, oscurecido; `04-the-lightning/IMG-004` como portada (encargada en el capítulo 4).

**Del kit, sin encargo:** `hands-jugador-<m|f|n>-*`, `hands-yunior-entrega`, `-recibe` y `-sujeta`, `jaba`, `mesa-noche`, `lampara-mesa`, `telefono-viejo`, `sign-*` de los vecinos.

**No se encargan (lo hace el motor):** la máscara de la linterna y su círculo de luz, la luz de la ventana de Kiko y la de la lámpara de Rolando, los QR, las cifras de los vales, los montones de fichas de la mesa, las pantallas de Marañón y de los teléfonos de los vecinos, el globo vacío del silencio.

**Prescindibles:** IMG-001 e IMG-005. **Presupuesto:** 4 viñetas (una de ellas fondo de escena) ≈ 600–850 KB, más la lámina y las manos ≈ 120–180 KB. El minijuego de escena queda en unos 250 KB (objetivo del informe de estilo).

## 13. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon:** Yunior, Mercy, Rolando, Yosvany y Kiko hablan con `system` (raya o `from`).

1. **Línea `network: offline | online`** (sección 8). Lint: alterna (no dos `offline` seguidos); un `await` que necesita datos (instalar, Lightning, `add_mint`, `mint_tokens`, `melt`) después de `offline` sin `online` en medio es error.
2. **App `maranon`** con su bloque arriba del guion: `version: "1.0"`, `mints` (`id`, `name`, `url` en un dominio `.invalid`, `units: [sat]` en este capítulo; el esquema admite también `usd`), y `fallback` para jugar el capítulo suelto (Naranjita 1.3 con 9 800 en Lightning, el cubo lleno, y 0 en la cadena). **Las fichas las fija el guion:** `mint_tokens` lleva la lista (`tokens: [512, 256, 128, 64, 32, 8, 1024, 256, 128, 64, 16, 8, 4]`), igual que los canjes y el vuelto. Lint: cada ficha es potencia de 2 y la lista suma el importe; en `pay_offline`, si no hay subconjunto exacto, el texto *"Puedes dar M"* debe llevar la M correcta (la suma más pequeña que pasa del importe) y el pago debe usar esas fichas; las fichas que se gastan tienen que estar en el teléfono en ese momento.
3. **Acciones nuevas (`await`):** `add_mint: <id>`, `mint_tokens: <importe>` (cargar pagando con Naranjita: necesita `naranjita.version` ≥ "1.3"), `pay_offline: <importe>` (con `tokens` si el guion fija cuáles), `receive_offline: <tokens>` (las 16 + 8 de Mercy), `scan_voucher: <id>`, `melt: <importe>` (paga una factura de Naranjita pegada a mano; comisión en el guion: `fee: 2`). Lint: `pay_offline` solo tras `offline`; `melt` y `scan_voucher` con canje solo con `online`.
4. **Línea `mint_down: <id>`**: desde ahí, esa mint no responde (sección 7.4). Lint: después de algún `mint_tokens` de esa mint. **El capítulo 5 ya no la usa** (9 de diciembre de 2026); queda en el esquema para capítulos posteriores.
5. **Pantallas de los vecinos:** `show` en una parada (esquema §12.10) dibuja el teléfono de un vecino: con `mint`, su Marañón; con `name`, otra app que no está en el teléfono del jugador (Happy Pay de Rolando, con su logo), y `note`, una línea debajo. Solo para mirar; el motor no las lleva como wallets.
6. **Vales:** objeto `voucher` (`id`, `amount`, `mint`, `spent_by_other: true|false`) que el motor dibuja con su QR: **un token `cashuB…` de formato válido pero falso**, que no se puede canjear en ninguna mint; nunca un token real. Se dibuja en viñetas (`overlays`), en mensajes con foto (`photo`) y en la mesa. El de la foto de Mercy y el de Yunior son el mismo `id`.
7. **Minijuego `type: blackout`** ("La cuadra a oscuras"): `images.background`, `torch` (radio en dp), `lights` (zonas que brillan solas: `id`, rectángulo relativo, color `cream` | `cold`, y si se apagan con `mint_down`), `spots` (`id`, rectángulo relativo, `speaker`, `lines`, y una acción opcional: `pay` con `amount`, `exact: false` para el vuelto, `gives` con un `voucher` o un objeto del kit, `handover`), `required` (los `id` que cierran el minijuego), `goal` (objetos en la jaba), `hints`.
   - **Orden entre paradas** (9 de diciembre de 2026): `after: <id de parada>` y `not_yet: {name, text}` en una parada (Mercy, después de Yunior: *"—Trae carbón primero, que el fogón se me apaga."*). Lint: `after` existe y no hace ciclos; con `after`, `not_yet` obligatorio; error si dos paradas obligatorias que pagan pueden ir en otro orden y entonces no cuadra un `give` (esquema §12.10).
8. **Minijuego `type: vouchers`** ("Los vales"): `seats` (vecinos y sus manos), `vouchers`, `steps` (escanear, el canje fallido de otro vecino con sus líneas, una pregunta con opciones, `keep` con `options` y una `correct`, `melt`), `hints`. Lint: una sola opción `correct` en cada pregunta; los `voucher` existen.
9. **Mensaje con globo vacío** (silencio): `silence: true` en una línea de viñeta o minijuego, sin `text`. O se resuelve con *"…"*; # REVISAR si hace falta campo nuevo.
10. **Variables:** `aviso_mercy` (0/1), local del capítulo.
11. **Nada más.** Instalar, alias, copiar, pegar, factura, `photo`, `handover`, `from`, imágenes de otro capítulo, `inherit`, `hud`, `title_card` ya existen o los trae el capítulo 4 (`create_invoice`, `scan`, `pay_invoice`).

**Notas para el canon (no se añade sin decisión):** glosario: **mint** (femenino, "la mint"; no "casa de moneda"), **ecash** (se explica una vez), **fichas** (preferido en la historia para ecash), **vale** (ficha en papel), **cargar** (preferido para *mint* como acción), **pasar a tu wallet** (para *melt*), **stable sats** solo en el manual ("dólares en fichas" en la historia). Personaje: Kiko, solo si llega a hablar fuera del grupo.

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Una persona a ritmo normal termina en 16 minutos o menos (tres personas, Android de gama baja).
- [ ] Nada avanza solo por tiempo; los minijuegos no tienen cronómetro; la linterna no gasta batería por tiempo.
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue §4.8.

**La burla**
- [ ] Los vecinos se burlan con humor de portal y variantes `m`/`f`/`n`; el jugador no tiene opción de discutir ni gana una discusión.
- [ ] La respuesta es un hecho (Yunior paga con un vale); Yosvany acaba pidiendo las fichas y Rolando, sats suyos; nadie dice "te lo dije", tampoco cuando Rolando pierde.

**Sin datos y Cashu**
- [ ] Sin datos, Naranjita (Lightning), Susurro, TeVeoTodus y Apklisto no funcionan; Marañón solo paga sin conexión y guarda lo que recibe sin saber si ya se gastó.
- [ ] Faro no escribe sin datos; sus mensajes llegan juntos al volver.
- [ ] Faro dice con la analogía que la mint guarda los sats y que se confía en ella, antes de cargar.
- [ ] El jugador carga fichas pagando con Naranjita, paga sin conexión con un QR y recibe un vale de vuelto.
- [ ] Yunior dice que sin datos no se sabe si las fichas ya se gastaron y que cobra poco y a quien conoce.
- [ ] El vale de Mercy publicado en foto aparece como ya gastado; Yunior se lo repone.
- [ ] Las fichas las fija el guion, son potencias de 2 y cuadran con la tabla de la sección 6; el café obliga a dar 1 024; Mercy solo se juega después de Yunior.
- [ ] El jugador canjea su vale, deja 500 y pasa 500 a Naranjita a mano (Recibir → Copiar → Pegar); llegan 498.
- [ ] Ningún QR ni texto lleva un token real; la mint usa un dominio `.invalid`.
- [ ] La mint de Kiko funciona todo el capítulo; nadie pierde fichas; el jugador acaba con 7 798 en Naranjita y 500 en fichas.
- [ ] Ningún texto de la historia nombra el canal ni el cubo de Naranjita.
- [ ] Happy Pay congela los retiros pase lo que pase; nadie dice por qué, ni con rumores, ni se acusa a ninguna empresa real.
- [ ] El lema de Happy Pay sale en E2, E5 y E6; nadie lo subraya con sorna; Faro contesta con calma.

**Contenido y seguridad**
- [ ] Se explican la primera vez: mint, ecash/fichas, vale, cargar, pasar a tu wallet.
- [ ] Ni los dólares de Happy Pay, ni la HappyCoin, ni los "dólares en fichas" (solo en el manual) se presentan como inversión ni como algo seguro; la palabra *shitcoin* no sale en la historia (solo en el manual).
- [ ] Ningún precio de bitcoin ni promesa de ganancias (las de Happy Pay son el error que se aprende).
- [ ] El logo "HP" de Happy Pay no se parece al de la marca de ordenadores HP y no lleva naranja.
- [ ] El naranja solo para lo que es Bitcoin en tu poder (Naranjita, los hilos de la portada); las fichas y los vales, no.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Nadie nombra el juego, el Simulador ni la práctica.
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco ni mensajería real; ElCaju solo se muestra si su licencia lo permite.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

**Técnica**
- [ ] Funciona sin conexión (la del teléfono real también: todo es simulado).
- [ ] Jugado suelto, el capítulo instala Naranjita 1.3 con 9 800 en Lightning y 0 en la cadena (`fallback`).
- [ ] Por dentro, el canal cuadra con la sección 6 (7 300 · 2 500 tras cargar; 7 798 · 2 002 al final), aunque no se nombre.
- [ ] La máscara de la linterna va fluida en un Android de 2–3 GB (sin `BackdropFilter`, sin shaders); con animaciones reducidas se juega con la máscara aclarada.
- [ ] Si se cierra la app a mitad de un minijuego, se retoma al principio con las mismas fichas.

## 15. Ganchos para capítulos futuros

- **Capítulo 6 (La plaza):** Rolando, con sus dólares congelados en Happy Pay y su HappyCoin a la mitad, quiere sats suyos que no le guarde nadie: comprar entre personas con Mostro. Faro: *"Mañana, la plaza."* El jugador llega con **7 798 sats en Lightning, 500 en fichas de La Esquina y nada en la cadena** (sección 6). **Aviso para la spec del capítulo 6:** Rolando ya no perdió "100 dólares en fichas", y Kiko no cerró.
- **Capítulo 7 (Los Agentes):** mints falsas, vales falsos, "recuperamos tus fichas de La Esquina" (los estafadores leen el grupo, como en el capítulo 3).
- **Kiko:** sigue con su mint. Puede servir más adelante (la línea `mint_down` queda en el esquema). IMG-004 (su puerta con candado) está hecha y sin uso.
- **Hoja de ruta de Naranjita:** sin versión nueva en este capítulo (sigue la 1.3 del capítulo 4). Marañón 1.0 es aparte.

## 16. Decisiones

**Aprobada por la persona el 9 de diciembre de 2026**, con las recomendaciones del borrador revisado y estas respuestas. Los números son los que citan las demás secciones ("pregunta N").

1. **Guía local:** Yunior, que cobra en fichas en su portal.
2. **La wallet de fichas se llama Marañón** y es una wallet aparte: Naranjita llega hasta Lightning y no hace ecash. Nota: si algún día se habla con los autores de ElCaju, comentárselo (Marañón es casi la traducción de su nombre).
3. **La burla:** Yosvany y Rolando se ríen, el jugador no discute y lo responde un hecho (Yunior paga con un vale). Rolando, que se burla, es también quien más pierde; nadie dice "te lo dije".
4. **La mint desaparece y nadie sabe por qué**, sin rumores.
5. **Rolando no cambia de idea** aunque el jugador le avise.
6. **Pérdidas fijas:** el jugador pierde siempre los 500 del pan.
7. **Cifras:** las de la tabla de la sección 6 y la sección 7.3 (carga 2 500; café pagado con 1 024; vuelto en un vale de 500 y 16 + 8 en fichas; pasa 500 a Naranjita y llegan 498; pierde 500). Rolando, 100 dólares que paga su hijo desde fuera. **Recalibrado el 9 de diciembre de 2026** con el nuevo final del capítulo 4 (9 800 en Lightning, cubo lleno, 0 en la cadena): las fichas no cambian; la carga cuesta 0 de comisión, el cubo baja a 7 300 y deja el hueco por el que vuelven los 498; el jugador acaba con 7 798 en Lightning.
8. **Dos noches y dos mañanas** de historia.
9. **Paradas de la escena:** Yunior y Mercy obligatorias; Rolando, Kiko y Yosvany opcionales.
10. **Fichas, vales e icono de Marañón en gris**, nunca en naranja.
11. **Avatar de Kiko:** un panel solar (`sign-kiko`).
12. **Sin `questions.yaml`.** Se propone a quien lleve la prueba final una pregunta sobre el riesgo de confiar en una mint.
13. **"Fichas"** en la historia, "ecash" una vez (Faro), "token" nunca. Las entradas del glosario (§13) se proponen aparte.
14. **Duración:** 15–16 minutos, con el orden de recorte de §4.
15. **Portada del capítulo 6:** personas solas en lugares distintos, cada una con su teléfono, unidas por hilos naranjas, porque Mostro funciona a distancia (IMG-006).

**Cambios de la persona del 9 de diciembre de 2026** (sustituyen a lo que digan arriba los puntos 3, 4, 6, 7 y 9 donde choquen):

16. **Cashu es el héroe del apagón: pagar sin conexión.** En este capítulo no se nombran el canal ni el cubo de Naranjita: cargar fichas es pagar una factura y pasar fichas es cobrar una. Las cifras internas siguen (sección 6).
17. **La mint de Kiko no desaparece.** Faro avisa con calma de que la mint guarda los sats y que por eso, poco y por poco tiempo; nadie pierde fichas. El jugador conserva sus 500 del pan: acaba con **7 798 en Naranjita y 500 en fichas** (sustituye a los puntos 4 y 6, y a "pierde 500" del punto 7).
18. **La pérdida la sufre Rolando en Happy Pay**, una plataforma de cambio por internet **inventada** (nombre, lema y logo decididos por la persona: "Paga feliz, paga fácil. No autocustodies, es muy complicado."; logo "HP" chillón que no se parezca al de la marca de ordenadores). Le prometía guardar sus dólares en HappyT, su propio "dólar" (sátira de las monedas estables, que no se nombran ni en la historia ni en el manual), duplicarle la inversión cada mes y su propia moneda, la HappyCoin, "que sube mucho"; entró sin entender nada porque se lo recomendó un primo, y un día congela los retiros. **Crítica clara a los exchanges centralizados, a las monedas inventadas que prometen subir (*shitcoins*, palabra que solo sale en el manual) y a usar plataformas de custodia desde la ignorancia**, sin acusar a ninguna empresa real. Faro lo explica con calma y sin humillar: si otro guarda tu dinero, no es tuyo del todo; Bitcoin no es cualquier moneda de una plataforma; si te prometen ganar, desconfía (eco del capítulo 4). Kiko ya no ofrece "dólares en fichas" (quitado para no abrir ese tema junto al HappyT; La Esquina solo da fichas en sats).
19. **Batería:** el jugador carga el teléfono en casa de Kiko (paneles solares) antes de la segunda noche; un pensamiento lo dice (sección 8).
20. **En la cuadra, Yunior primero** (`after: yunior`); Mercy, antes de tiempo: *"—Trae carbón primero, que el fogón se me apaga."* (sustituye al "orden libre" de la sección 5.2).
21. **Revisión del capítulo rehecho** (9 de diciembre de 2026) aplicada: Rolando en E1 "Esos no se derriten" (sin colchón); P4 y P5 corregidas; el 0,40 del HappyT lo cuenta el jugador; "la mint no sabe"; Yunior presenta el vale; el transformador del capítulo 4 sin contradecirlo; Kiko sin "dólares en fichas". **Revisión del guion** anterior también aplicada: "bitcoin" sin plural ("sats"), "Quien lo lleve primero a la mint, cobra", estimación de la comisión al pasar, "Canjeadas", un solo `network: offline`, zonas de la cuadra sin solaparse, objetivo de E5 oculto en E6.
22. **IMG-004 queda sin uso** (no se borra): la puerta de Kiko con candado diría que la mint cerró. E5 reutiliza IMG-002 (el portal de Rolando, otra noche: el sitio de la burla). La historia pasa a tener **tres noches** (E5 es la tarde y la noche del tercer día; matiza el punto 8).
