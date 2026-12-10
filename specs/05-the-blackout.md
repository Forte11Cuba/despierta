# Spec del capítulo 5: "El apagón"

> **Aprobada el 9 de diciembre de 2026** (borrador y revisión del 9 de diciembre de 2026). Las decisiones están en la sección 16. **Cifras recalibradas el 9 de diciembre de 2026** con el nuevo final del capítulo 4 (sección 6, "Cifras del jugador"). **Cambios de la persona del 9 de diciembre de 2026** (sección 16, puntos 16 a 22): Cashu es el héroe del apagón y no se habla del canal; **la mint de Pedrito no desaparece**; la pérdida la sufre **Rolando en Happy Pay**, una plataforma de cambio por internet (inventada) que congela los retiros; el jugador carga el teléfono en casa de Pedrito; en la cuadra, Yunior primero. **Marañón como ElCaju y fichas en potencias de dos** (decidido por la persona el 9 de diciembre de 2026, §16.26): Marañón pasa a **Recibir · Enviar**, cada uno con **Fichas** o **Lightning**; la carga llega como la daría una wallet real (2 048 + 256 + 128 + 64 + 4); el carbón se paga con 2 048 y **Yunior da el vuelto** (un vale de 500 y 512 + 32 + 4); el café se paga con 512 y Mercy devuelve 8 + 4. Las cifras finales no cambian.
>
> **El sobre con papel carbón** (decidido por la persona el 10 de diciembre de 2026; sección 17 y §16.28): después de que a Mercy no le valga el vale, el jugador le pregunta a Faro cómo lo supo la mint; Faro lo cuenta con **el banquero de la caseta**, un sobre forrado de papel carbón y un cuaderno, y el jugador se lo imagina en el **minijuego 3, "El sobre"** (cobra Yunior, la foto que trae otro no cobra, un sello falso tampoco). La firma a ciegas pasa de antes de los vales a después del sobre. Escrito en el guion el mismo día (`s4-faro`, `s4-sobre`, `s4-faro2`). **Duración ≈ 19:01.**
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/05-the-blackout/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 4 ([04-the-lightning.md](04-the-lightning.md) también está aprobada); aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Lo que se hereda del capítulo 4** (aprobado): Naranjita 1.3 con Lightning y un canal propio con el nodo de Naranjita de 9 800 sats, todo de su lado: **9 800 sats en Lightning** y **0 en la cadena**. También Tomás, Mercy con LaChispa y la portada `04-the-lightning/IMG-004`. **En este capítulo no se nombran el canal ni el cubo** (decidido el 9 de diciembre de 2026): cargar fichas es pagar una factura con Naranjita y pasar fichas a Naranjita es cobrar una factura. El motor sigue dibujando el cubo en Naranjita, como en el capítulo 4, y las cifras internas cuadran (sección 6), pero ningún texto de la historia lo menciona.

## 1. Resumen

El capítulo 4 cerró con Faro: *"¿Y si un día no hay ni datos?"* Ese día llega esa misma semana: **se cae el sistema eléctrico de todo el país**. Primero la corriente; horas después, cuando se agotan las baterías de las antenas, **los datos**.

1. **La burla** (idea de la persona). Primera noche del apagón, en el portal de Rolando. Mayra cuela en un fogón de carbón el café que vende Mercy. El jugador quiere pagar el suyo con Naranjita: *"Sin conexión"*. Lightning no funciona sin internet, y LaChispa tampoco. **Yosvany y Rolando se ríen**: *"¿Y tu Bitcoin ahora?"*, *"Sin internet eso es un adorno."*, *"Cómprate un Starlink. Ah, no, que aquí está prohibido. ¡La moneda del futuro, jajaja!"*, *"Estás loco"* / *"Estás loca"* / *"Eso es una locura"*. El jugador no discute. Entonces **llega Yunior** (guía local, pregunta 1), pide un café y **lo paga con un papelito con un QR**: un **vale de ecash**. Mercy lo mira raro y lo acepta. Nadie gana una discusión: lo ven funcionar.
2. **Una rayita de datos.** A las 6:40 de la mañana (eco del Prólogo) vuelven los datos un rato. Llegan de golpe los mensajes de Faro. El jugador le cuenta lo del vale. Faro explica, con una analogía honesta, **qué es una mint y qué es ecash**, y avisa: **confías en la mint**. Siguiendo a Yunior, el jugador instala **Marañón** (la wallet de fichas del juego, distinta de Naranjita) desde Apklisto, añade **la mint La Esquina**, la que usa todo el barrio, y **carga 2 500 sats en fichas** pagando una factura con su Naranjita. Mercy carga fichas para dar vuelto. Rolando, que se rio anoche, no quiere fichas de un vecino: los 100 dólares que su hijo le manda desde fuera los tiene en **Happy Pay**, una plataforma de cambio por internet que le recomendó un primo, *"que ahí no se derriten, y encima te duplican lo que metas, todos los meses"*. Mercy publica la foto de su vale preguntando cómo se canjea, y se le acaban los datos. Los datos se van otra vez.
3. **La cuadra a oscuras** (minijuego 1, plano "escena"). Segunda noche. Por la tarde, el jugador cargó el teléfono en casa de Pedrito, el de los paneles solares. Con la linterna del teléfono recorre la cuadra y **paga sin conexión, de teléfono a teléfono**: primero el carbón de Yunior, después el café de Mercy. Sin conexión no se pueden partir las fichas: paga de más las dos veces. Yunior le da el vuelto en un vale de papel y unas fichas sueltas, y Mercy, en fichas. Rolando le enseña sus dólares en Happy Pay, *"que no se derriten, y encima se duplican"*. Al fondo, **la única ventana con luz: la casa de Pedrito**, donde vive la mint. Yosvany, que se burlaba, pregunta bajito: *"¿Eso cómo se instala?"*
4. **Vuelven los datos** (minijuego 2, plano "mesa"). Por la mañana, en el portal de Rolando, cada uno **canjea sus vales**. El jugador canjea el vale del vuelto de Yunior, **deja 500 en fichas** (lo del pan) y **pasa 500 a Naranjita** (llegan 498: la comisión sale de las fichas). El vale que Mercy enseñó en el grupo con una foto **ya se lo cobró otro**: el QR de un vale es el vale. Rolando no pasa nada: ahora Happy Pay le ofrece **su propia moneda**, *"que sube mucho"*, y ha cambiado la mitad. Faro, por Susurro: *"lo que no vayas a gastar hoy, a tu wallet"*. Después, el jugador le pregunta cómo supo la mint que el vale de Mercy ya estaba cobrado: Faro lo cuenta con **el banquero de la caseta**, un **sobre forrado de papel carbón** y su **cuaderno**, y el jugador se lo imagina (minijuego 3, "El sobre"): así firma **a ciegas**, comprueba su sello y no deja cobrar dos veces. La **privacidad**, al final: cuando Yunior cobra tus fichas, la ficha no le dice al banquero que eran tuyas.
5. **El giro: Rolando no puede sacar.** Por la tarde, a Rolando le sale en Happy Pay *"Cuenta en revisión. Retiros suspendidos"*. A mucha gente le pasa lo mismo; nadie dice por qué ni hasta cuándo. Su moneda vale la mitad que ayer. Esa noche, en el portal: *"Ahí está lo que mandó el niño. En la pantalla. Y no lo puedo sacar."* La mint de Pedrito, en cambio, sigue funcionando: **nadie pierde fichas**.
6. **Faro lo ordena:** si otro guarda tu dinero, no es tuyo del todo; cualquiera puede inventarse una moneda y decir que va a subir, y **Bitcoin no es eso**; si te prometen ganar, desconfía (eco del capítulo 4). Y las fichas se parecen más de lo que parece: **también te las guarda otro**. *"Poco, y por poco tiempo."*
7. **Cierre.** Rolando quiere tener algo suyo de verdad: *"Se acabó la HappyCoin. ¿Dónde se compran sats sin dejárselos a nadie guardados?"* Gancho del capítulo 6, "La plaza".

**Duración:** la estimación del guion, contada paso a paso, da unos **19:05** (ver §4; +0:04 por la línea del Starlink, §16.23; +0:12 por Marañón como ElCaju y el vuelto de Yunior, §16.26; +2:47 por el sobre, §17; +0:04 por la línea de E1, §16.29; el cuadrito de "El sobre" es opcional y no cuenta). **La duración es solo una referencia** (decidido por la persona el 9 de diciembre de 2026, para todos los capítulos): no hay máximo y no se recorta nada por tiempo.

**El mes se hereda** (`salto`). Solo cambia el indicador. No hay frases por mes.

**Regla de ritmo:** la del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro. Las únicas esperas son de interfaz: "Comprobando con la mint…" (≈ 1 s) y la animación de pago.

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
6. **Sabe cómo firma la mint y qué privacidad dan las fichas** (ampliado el 10 de diciembre de 2026, §17): la mint firma **a ciegas**, como el banquero que sella por fuera un sobre cerrado forrado de papel carbón; al cobrar, **primero verifica su sello** (que es suyo y de ese valor; uno falso no cobra) y **después mira su cuaderno** de fichas cobradas (así evita el doble gasto). Como nunca vio el secreto, **cuando otra persona cobra la ficha** no puede unirla con quien la cargó; pero sabe cuánto entra y cuánto sale, de qué valor, y guarda los sats. *Se comprueba:* minijuego 3, "El sobre" (sus dos preguntas); Faro en E4 (`s4-faro2`); repaso en el manual.
7. **Sabe que un saldo que guarda otro no es suyo del todo:** una plataforma de cambio por internet (un exchange de custodia, como Happy Pay) puede congelar las cuentas o no dejar sacar, y quien la usa no decide nada. Además, **Bitcoin no es cualquier moneda de una plataforma**: cualquiera puede inventarse una moneda y decir que sube; y **si te prometen ganar, desconfía**. *Se comprueba:* P4; lo ve con Rolando en E5.
8. **Saca de la lección la regla de las fichas:** se parecen a los dólares de Rolando en lo importante: **los sats también te los guarda otro** (la mint); por eso, **poco y por poco tiempo**, y lo que no vas a gastar pronto, a una wallet propia. *Se comprueba:* lo decide en el minijuego 2 (dejar solo 500 y pasar el resto) y P5.

**Fuera del alcance:** cómo se monta una mint; varias mints a la vez y el cambio entre mints (solo el manual); bloquear fichas a una clave (P2PK), comprobación de firmas sin conexión (DLEQ) y NFC (solo el manual, # REVISAR); comprar o vender sats por pesos (capítulo 6); estafas con mints falsas (capítulo 7); los "dólares en fichas" (*stable sats*: no salen en la historia; los cuenta el manual); por qué Happy Pay congela las cuentas (nadie lo sabe en la historia). El juego **no da ningún precio de bitcoin** ni dice que vaya a subir. Ni los dólares de Happy Pay ni su moneda se presentan como inversión: son el error que se aprende.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 5 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja. |
| `guide` | **Faro**, en Susurro, solo cuando hay datos: E2, E4 y E6. |
| `system` | Narración de viñetas y avisos; voces con su nombre delante, sin raya (*"Yunior: …"*). Con `from`, los vecinos y Pedrito en TeVeoTodus. |

**Yunior** (**guía local**, pregunta 1): el del pollo del capítulo 1. Ahora vende carbón y lo que aparezca en su portal, y desde hace meses **cobra en fichas** cuando no hay datos. Práctico, sin teoría: *"Yo cobro en fichas. Poquitas. Y en cuanto hay datos, las paso a mi wallet."* Es el primero que dice la regla del capítulo y el que menos pierde. Hace vales de papel (el de la primera noche) y lleva fichas sueltas para dar vuelto: en la cuadra, explica en dos frases por qué las fichas valen 1, 2, 4, 8… Seña de siempre: **gorra de visera doblada** y **reloj de pulsera barato**; sus manos ya están en el kit con las posturas de entrega. De espaldas o de perfil en las viñetas.

**Pedrito** (nuevo, **no sale nunca**): el de la casa con paneles solares, al fondo de la cuadra. Lleva **la mint La Esquina**: como nunca se le va la luz, su servidor sigue encendido en los apagones, y deja cargar los teléfonos de la cuadra (así carga el suyo el jugador antes de E3). Escribe en el grupo solo en E2 (`system` con `from: Pedrito`) y después, nada. **La mint no desaparece** (decidido el 9 de diciembre de 2026): sigue funcionando todo el capítulo y nadie pierde fichas. Aun así, es custodia: Faro lo recuerda con calma. Avatar en el grupo: un panel solar como icono plano gris (`sign-kiko`, pregunta 11).

**Vecinos** (por su seña):
- **Yosvany** (cubilete de cuero; anillo): el bromista. Se burla en E1 (*"Sin internet, eso es un adorno."*) y en E3 pregunta bajito cómo se instala. En E7 vuelve a preguntar, por privado, y el jugador le da la regla.
- **Rolando** (taza de peltre; manga de cuadros): se burla en E1 desde la desconfianza (*"Yo, lo mío, en dólares."*). No le confía nada a un vecino con paneles, y sí a una empresa que no conoce porque se la recomendó un primo: los 100 dólares que su hijo le manda desde fuera los tiene en **Happy Pay**, *"que ahí no se derriten, y encima te duplican lo que metas, todos los meses"*. En E4 ha cambiado la mitad por **la moneda de Happy Pay** (*"la HappyCoin"*), *"que sube mucho"*. En E5 Happy Pay congela los retiros y la HappyCoin vale la mitad. **Entró sin entender lo que usaba**: esa es la crítica (a las plataformas de custodia usadas desde la ignorancia, a las monedas inventadas que prometen subir), no Rolando. Se le trata con respeto: nadie le culpa ni le dice "te lo dije".
- **Mercy** (jaba de malla; uñas pintadas): cuela y vende café. Usa LaChispa (capítulo 4), que sin datos tampoco le funciona. Acepta el vale de Yunior en E1; en E2 instala Marañón y carga fichas para dar vuelto. Publica la foto del vale de Yunior preguntando cómo se canjea y se queda sin datos: alguien se lo cobra. En E5 le invita a Rolando a un café.
- **Mayra** (libreta con elástico; pulsera de cuentas; moño): en E1 cuela en el fogón del portal de Rolando el café que vende Mercy (así sale en IMG-002, ya aceptada); no habla en esa viñeta. En el grupo, la noticia del apagón y, en E5, que a mucha gente le pasa lo mismo con Happy Pay.

**Happy Pay** ("paga feliz"; nuevo, **inventado**, decidido por la persona el 9 de diciembre de 2026; no sale en el teléfono del jugador): una plataforma de cambio por internet, con su app, que guarda dólares de sus usuarios, promete duplicar la inversión cada mes y guarda los dólares en **su propio "dólar", el HappyT** (*"un HappyT, un dólar"*: sátira de las monedas estables de las plataformas, que valen lo que valga la promesa de quien las emite) y ofrece además **su propia moneda, la HappyCoin**, *"que sube mucho"*. En la historia no se nombra ninguna moneda real. **Lema:** *"Paga feliz, paga fácil. No autocustodies, es muy complicado."* Sale en E2 (Rolando lo copia en el grupo), en E5 (debajo del aviso de retiros suspendidos: ironía que nadie subraya) y en E6 (el jugador se lo cuenta a Faro, que contesta con calma). **Logo:** "HP" en letras grandes, colores chillones y destellos, que **no se parezca al de la marca de ordenadores HP** (otra tipografía, sin círculo, sin su azul) y **sin naranja** (el naranja es Bitcoin); lo dibuja el motor en la pantalla del teléfono de Rolando, la única donde se ve. **Logo decidido por la persona (9 de diciembre de 2026): se queda "HP"**, letras grandes y chillonas con destellos, **sin naranja**, con colores que no recuerden ni a la marca de ordenadores HP (sin su azul y sin su círculo) ni a plataformas de pago cubanas reales como QvaPay o TropiPay (sin sus colores característicos; # REVISAR antes de dibujarlo cuáles son, porque no los tengo confirmados). Es claramente una plataforma inventada: ningún texto la relaciona con empresas reales. # REVISAR antes de publicar: existen o han existido empresas y criptomonedas con nombres parecidos ("HappyPay", "HappyCoin"); comprobar que no hay confusión y, si la hay, añadir un detalle que la distinga (es decisión de la persona). **No se acusa de nada:** congela los retiros y nadie dice por qué ni hasta cuándo. La palabra *shitcoin* no sale en la historia ("su propia moneda", "una moneda inventada"); el manual la explica.

**Voz de Faro:** la de siempre. Llega tarde, con mensajes acumulados, y no consuela de más. En E6 no culpa a Rolando ni a su primo, ni acusa a Happy Pay: ordena, con calma y sin humillar. Nunca habla de sí con género.

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Susurro | Instalada (heredada) | Solo con datos: E2, E4, E6. Sin datos, los mensajes del jugador se quedan con el reloj de "sin enviar" (sección 8). |
| TeVeoTodus | Instalada | Grupo del barrio: el apagón (E1), Pedrito y la mint (E2), Rolando y Happy Pay (E2), la foto del vale de Mercy (E2), "¿a alguien le abre Happy Pay?" (E5), la pregunta de Rolando (E7). Privado de Yosvany (E7). |
| Apklisto | Instalada | E2: instalar **Marañón** (solo con datos). |
| **Naranjita** | Heredada **1.3** (Lightning), sin cambios; 9 800 en Lightning | E1: Enviar › Lightning → *"Sin conexión"*. E2: paga la factura de la mint para cargar fichas. E4: cobra la factura con la que el jugador pasa sus fichas. Sin hablar del canal ni del cubo. |
| **Marañón** (nueva) | Se instala en E2 | La wallet de ecash, dispuesta como ElCaju: **Recibir** y **Enviar**, cada uno con **Fichas** o **Lightning**. Cargar es Recibir › Lightning; pagar sin conexión con QR, Enviar › Fichas; pasar a tu wallet, Enviar › Lightning. Sección 7. |
| TuZona, Ajustes | Instaladas | No hacen falta. TuZona, sin conexión, como siempre. |

**ElCaju y Cashu:** Cashu es el protocolo real de ecash y **ElCaju** es una wallet real de Cashu: los dos se nombran en el manual. **Marañón** es la wallet de fichas del juego, distinta de Naranjita: sigue los flujos de una wallet Cashu, con nombre, icono y diseño propios (decidido, pregunta 2). En la historia nadie dice "Cashu": se dice "fichas" y, una vez, "ecash" (Faro, E2). **Licencia de ElCaju** (comprobada el 9 de diciembre de 2026, versión 0.3.0): MIT. Marañón **imita la disposición** de sus pantallas (la mint activa arriba, el saldo, Recibir y Enviar con Escanear en medio, y en cada uno la elección entre fichas y Lightning); **no usa su logo, sus recursos gráficos, sus textos ni su código**. El vocabulario es el del juego ("fichas", "factura", "Comisión"), no el de ElCaju ("token", "invoice", "Fee").

## 4. Flujo completo

```
E1 Primera noche (IMG-001 → IMG-002) → Naranjita "Sin conexión" → la burla → Yunior paga el café con un vale de papel
E2 Una rayita de datos (6:40) → Faro: mint y ecash, P1 → grupo: Pedrito y La Esquina → instalar Marañón → añadir la mint → cargar 2 500 con Naranjita → Rolando y Happy Pay → la foto del vale de Mercy → se van los datos
E3 Segunda noche (cargó el teléfono en casa de Pedrito) → minijuego 1 "La cuadra a oscuras" (IMG-003): Yunior (carbón con 2 048, vuelto en vale y fichas, las potencias de dos, P2 de Yunior) y después Mercy (café con 512, vuelto en fichas), Rolando (Happy Pay), la ventana de Pedrito, Yosvany
E4 Vuelven los datos → Faro ("lo que no vayas a gastar hoy, a tu wallet") → minijuego 2 "Los vales" (mesa): canjear el vale, el vale de Mercy ya cobrado, P3, "¿cómo supo la mint…?", dejar 500, Rolando y la HappyCoin → pasar 500 a Naranjita a mano (llegan 498) → Faro: el banquero, el sobre y el cuaderno → minijuego 3 "El sobre" (mesa, imaginado) → Faro: la firma a ciegas (privacidad)
E5 Rolando no puede sacar → grupo: "Retiros suspendidos"; La Esquina, funcionando → viñeta IMG-002 (el portal de Rolando, otra noche)
E6 Faro lo ordena: P4 (custodia, monedas inventadas, promesas de ganar), P5 (las fichas también las guarda otro), "poco y por poco tiempo"
E7 Cierre: Yosvany vuelve a preguntar → Rolando, el gancho → "Fin del capítulo 5" → portada del capítulo 6 (IMG-006)
```

Duración, contada paso a paso en el guion (≈ 3,5 s por globo o recuadro corto, ≈ 5 s por mensaje largo, acciones aparte): E1 1:58 · E2 3:44 · E3 3:40 (minijuego) · E4 5:48 (minijuego 2 1:29, minijuego 3 2:00) · E5 1:15 · E6 1:55 · E7 0:45. **Total ≈ 19:05** con todas las paradas opcionales (el cuadrito de "El sobre", opcional, no cuenta; antes de §16.29, 19:01; antes del sobre, 16:14; antes de Marañón como ElCaju, 16:02; antes de la línea del Starlink, 15:58); sin ellas, ≈ 18:26. Es una referencia, no un límite.

**Sin recortes por tiempo** (decisión de la persona, 9 de diciembre de 2026). Las paradas de Rolando, Pedrito y Yosvany en la cuadra siguen siendo opcionales para el jugador, no por tiempo. (Antes había un orden de recorte si las pruebas pasaban de 16; ya no se aplica.)

No hay derrota ni bucle. Los minijuegos no se pierden. **Las pérdidas son fijas** (pregunta 6, cambiada el 9 de diciembre de 2026): el jugador **no pierde nada** (acaba con 7 798 en Naranjita y 500 en fichas); Rolando no puede sacar sus 100 dólares de Happy Pay y su moneda vale la mitad; Mercy pierde su primer vale (Yunior se lo repone).

### 4.1 E1 — Primera noche

1. **Viñeta IMG-001** (prescindible): la cuadra al atardecer; se apagan a la vez las ventanas, las del barrio y las del fondo. `system`: *"Esta semana se cayó el sistema eléctrico. El de todo el país."* · *"Con transformador o sin él, la cuadra se quedó a oscuras, como todas."* · *"Y a lo lejos, cacerolas."* (decisión 29; sin comentario) (callback del capítulo 4: al final llega la brigada y pone el transformador, pero ahora cae el sistema eléctrico de todo el país)
2. **Pantalla de inicio** (19:40, 52 %). Indicador. Banner de TeVeoTodus, *Grupo del barrio*, Mayra: *"Dicen que es todo el país. Que no hay para cuándo."* · Yunior: *"Tengo carbón. Paso por el portal de Rolando."* Pensamiento: *"Café, aunque sea. Mercy vende en el portal de Rolando."*
3. **Viñeta IMG-002**: el portal de Rolando de noche, con la lámpara recargable (la del capítulo 1); Mayra cuela en un fogón de carbón; Yosvany y Rolando sentados (de espaldas o de perfil, por su seña). Mercy, que vende el café, está en el portal pero fuera del encuadre: sus líneas siguen siendo suyas. `system`:
   - *"Mercy: Café, 500 sats. Por LaChispa… si hubiera datos."* (mismo precio las dos noches; sin precio en pesos, para no dar un cambio de bitcoin)
   - *"—Te lo pago con Naranjita."*
4. **Naranjita** → Enviar → Lightning → *"Sin conexión. Lightning necesita internet para pagar y para cobrar."* (texto del motor). Pensamiento: *"Ni una rayita."*
5. Viñeta IMG-002 otra vez, **la burla** (sin `await`, todo `system`):
   - *"Yosvany: ¿Y tu Bitcoin ahora? Sin internet, eso es un adorno."*
   - *"Yosvany: Cómprate un Starlink. Ah, no, que aquí está prohibido. ¡La moneda del futuro, jajaja!"* (pedido por la persona; Starlink se nombra como burla por decisión suya, §16.23)
   - *"Rolando: Yo, lo mío, en dólares. Esos no se derriten."*
   - *"Yosvany: Estás loco con eso."* (`m`) / *"Estás loca con eso."* (`f`) / *"Eso es una locura."* (`n`)
   - *"Mercy: A mí LaChispa tampoco me abre. Ni pa' cobrar."*
   - Pensamiento: *"No digo nada. Ahora mismo, tienen razón."* (pregunta 3: no hay opción de discutir)
6. **Yunior llega** (misma viñeta, su gorra entra por el borde):
   - *"Yunior: Mercy, ponme un café."* · *"Yunior: Te lo pago con esto."*
   - *"Un papelito doblado. Con un cuadrito de puntos negros: un QR."* (el motor dibuja el vale sobre la viñeta, sección 13, punto 6)
   - *"Mercy: ¿Un papel? ¿Y eso qué es?"*
   - *"Yunior: Un vale. Fichas, 500 sats. Mañana, cuando haya datos, te las pasas al teléfono."*
   - *"Mercy: ¿Y si no valen?"* · *"Yunior: Si no valen, te pago en pesos. Tú me conoces."*
   - *"Mercy lo mira. Lo guarda en la jaba. Mayra le sirve el café."*
   - *"Yosvany: …"* (silencio, sin texto: un globo vacío con puntos suspensivos)
7. Pensamiento: *"Sin internet. Y pagó."* · *"Mañana, si hay datos, se lo cuento a Faro."* Objetivo: **Averigua cómo pagó Yunior**.

> **Exactitud:** un vale de papel es una ficha de ecash (un token de Cashu) impreso como QR. Quien lo tiene puede canjearlo en la mint; no hace falta teléfono para recibirlo, pero sí para canjearlo. Mercy acepta sin saber si ya se gastó porque conoce a Yunior: es justo el riesgo de cobrar sin conexión (sección 2, objetivo 4). # REVISAR con ElCaju si sus vales de papel siguen el formato de token estándar y qué tamaño de QR dan. **El QR que dibuja el motor es un token `cashuB…` con formato válido pero falso** (no se puede canjear en ninguna mint); **nunca un token real** en imágenes, textos ni guion (sección 13, punto 6).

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
6. Banner de TeVeoTodus, *Grupo del barrio*: Yunior: *"Al que quiera fichas: Marañón, en Apklisto. Mint La Esquina, la de Pedrito."* · Pedrito: *"La Esquina funcionando. Con los paneles no se me va la luz."*
7. Jugador a Faro: *"La lleva Pedrito, uno de la cuadra con paneles solares."* · Faro: *"¿Lo conoces?"* · *"De vista."* · Faro: *"Entonces, poquito. Lo que vayas a gastar en el apagón."* Objetivo: **Instala Marañón y carga fichas**.
8. **Apklisto** → Marañón: mira quién la publica (`Equipo Marañón`) → **Instalar**. Pensamiento: *"Rápido, que la rayita se va."*
9. **Marañón** (sección 7): bienvenida → **Añadir una mint** → desde el enlace del mensaje de Yunior (`await: add_mint`); pensamiento: *"Es el de Yunior. Lo conozco."* → *"La Esquina · Fichas en sats"* (la dirección de la mint, ficticia en la terminación `.kvola` del juego: `https://mint.laesquina.kvola`). Aviso del motor (sección 7.2): *"La mint guarda los sats de tus fichas. Si la mint desaparece, tus fichas no valen nada."*
10. **Recibir** › **Lightning** → **2 500 sats** → **Crear factura** → *"Paga esta factura"* → **Copiar** → **Naranjita** → Enviar › Lightning → **Pegar factura** → Resumen: *"2 500 sats · Fichas La Esquina · Comisión: 0"* (el nodo de Naranjita sigue sin cobrar por pasar pagos, como en el capítulo 4) → **Pagar** → vuelve a Marañón: *"Fichas recibidas: 2 500 sats"* y, debajo, en gris, *"Tus fichas: 2 048 · 256 · 128 · 64 · 4"* (`await: mint_tokens`; las fichas, fijadas en el guion: sección 7.3). Pensamiento: *"2 500 en fichas de La Esquina. Una grande, de 2 048, y cuatro pequeñas."* Ningún texto habla del canal ni del cubo (Naranjita lo dibuja como en el capítulo 4, pero no se comenta).
11. Banners del grupo (sin `await` salvo el primero): Rolando: *"¿Fichas de un vecino? No, gracias. El niño me mandó 100 dólares a Happy Pay. Allí son HappyT: un HappyT, un dólar."* · Rolando: *"Me la recomendó mi primo. Ahí no se derriten, y encima te duplican lo que metas, todos los meses."* · Rolando: *"Y lo dicen claro: "Paga feliz, paga fácil. No autocustodies, es muy complicado"."* · Yunior: *"¿El doble cada mes? ¿Y de dónde sale eso?"* (nadie le contesta) · Pensamiento: *"Duplicar. Como prometía Naranjita Max."* (eco del capítulo 1, sin sorna) · Mercy: *"Ya tengo fichas para dar vuelto."* · Mercy: *"¿Y esto cómo se canjea?"* **con foto** del vale de Yunior de anoche: el QR se ve entero (`photo`, motor, sección 13, punto 6) · Mercy: *"Se me acabaron los datos. Después…"*
12. Pensamiento, mirando la foto: *"Se ve el QR entero."* · **se van los datos** (una sola línea `network: offline`, antes de la decisión; sección 13, punto 1): *"Y se fue la rayita."* Barra de estado: sin rayita. Opciones: **Escribirle a Mercy igual** (*"Mercy, borra esa foto y canjéalo en cuanto tengas datos: con el QR, cualquiera lo cobra."*, se queda con el reloj de "sin enviar") · **Dejarlo** (variable `aviso_mercy`).
13. Pensamiento: *"Otra vez sin nada."* · *"Pero tengo fichas."*

> **Exactitud:** cargar fichas (en Cashu, *mint*) es pagar una factura Lightning a la mint; la mint firma fichas por ese importe (NUT-04). Qué fichas llegan lo elige la wallet y la mint las firma: ElCaju (CDK, `SplitTarget::None`) pide la división en potencias de dos con las menos fichas posibles, así que 2 500 llegan como 2 048 + 256 + 128 + 64 + 4 (comprobado en CDK 0.16 por la revisión del 9 de diciembre de 2026). Quien paga pone la comisión de ruta, si la hay; aquí es 0 porque el juego mantiene la regla del capítulo 4 (el nodo de Naranjita no cobra por pasar pagos), y la mint no cobra por cargar. # REVISAR qué comisión muestra ElCaju al cargar (para el manual). Por dentro, pagar 2 500 pasa 2 500 al otro lado del canal del jugador, y ese hueco es el que deja cobrar los 498 en E4 (las cifras cuadran, sección 6), pero **no se cuenta en la historia** (decidido el 9 de diciembre de 2026). Una ficha publicada en una foto la puede cobrar cualquiera que lea el QR: es un token al portador. Happy Pay es inventada: una plataforma de cambio por internet que guarda los dólares de sus usuarios (custodia) y tiene su propia moneda; cómo le llegan los dólares del hijo no se cuenta.

### 4.3 E3 — La cuadra a oscuras

Pantalla de inicio (20:15, 58 %), segunda noche, sin datos. Pensamientos: *"Segunda noche a oscuras. Ni corriente ni datos."* · *"Por la tarde cargué el teléfono en casa de Pedrito. Con los paneles, deja cargar los teléfonos a media cuadra."* (así se explica que la batería suba; decidido el 9 de diciembre de 2026). El minijuego, entero en la sección 5.

### 4.4 E4 — Vuelven los datos

1. **Pantalla de bloqueo** (7:30, 41 %), dos rayitas. Banner de Susurro (Faro): *"¿Sigues sin datos?"* El mensaje a Mercy (si lo escribió) se envía solo: doble marca.
2. Susurro. Jugador: *"Anoche pagué el carbón y el café sin internet. De teléfono a teléfono."* · *"El vuelto me lo dieron en un vale de papel y fichas sueltas."* · *"Yunior dice que a desconocidos no les cobra así."*
3. Faro: *"Yunior sabe."* · *"Sin datos, nadie puede preguntar a la mint si esas fichas ya se gastaron."*
4. (La **privacidad** ya no va aquí: pasa al final de E4, después del sobre, paso 10. Así Faro no destripa el vale de Mercy; decidido el 10 de diciembre de 2026, §17.)
5. Faro: *"Ahora que hay datos: lo que no vayas a gastar hoy, a tu wallet."* · *"Y ese vale de papel, canjéalo ya."* Objetivo: **Canjea el vale y pasa fichas a Naranjita**.
6. Pensamiento: *"En el portal de Rolando hay sombra. Y todo el mundo con su teléfono."* → **minijuego 2** (sección 6).
7. Al terminar, pensamiento: *"En fichas, 500. Lo del pan."* · *"En Naranjita, 498 más."* · *"Lo del vale de Mercy no se me va de la cabeza. Se lo pregunto a Faro."* Objetivo: **Pregúntale a Faro por el vale de Mercy**.
8. **El sobre** (§17; `s4-faro`, 7:50, 40 %): Abrir Susurro. Jugador: *"A Mercy no le valió el vale de Yunior. Puso la foto en el grupo y alguien lo cobró antes."* · *"¿Cómo supo la mint que ya estaba cobrado?"* · Faro: *"Por su cuaderno. Antes, mira su sello."* · *"¿Te acuerdas de la caseta? Dentro hay un banquero, con un cuaderno y un sello para cada valor: 1, 2, 4, 8…"* · *"Para hacer una ficha, escribes un secreto en un papelito y lo metes en un sobre forrado de papel carbón. En el teléfono, el secreto lo inventa la wallet sola, al azar."* · *"El banquero lo sella por fuera, sin abrirlo. El papel carbón pasa el sello al papelito."* · *"Al cobrarlo, el banquero comprueba que el sello es suyo y mira su cuaderno. Imagínatelo."* (el objetivo se oculta).
9. **Minijuego 3, "El sobre"** (`s4-sobre`; §17.6).
10. **La firma a ciegas** (`s4-faro2`, 7:58, 40 %; vuelve a Susurro sin pantalla de bloqueo): jugador: *"Entonces el banquero nunca vio mi secreto."* · Faro: *"Eso es la firma a ciegas."* · *"Cuando Yunior cobra tus fichas, la ficha no le dice al banquero que eran tuyas."* · *"Ni sabe que compraste carbón, ni a quién."* · *"Pero sabe cuánto entra y cuánto sale. Y tiene los sats."* · pensamiento: *"Papel carbón. Esta semana todo es carbón."*

### 4.5 E5 — Rolando no puede sacar

**La mint no desaparece** (decidido el 9 de diciembre de 2026): nadie pierde fichas. La pérdida es de Rolando, en Happy Pay.

1. **Pantalla de inicio** (18:10, 26 %). Banner de TeVeoTodus, *Grupo del barrio* (sin `await` salvo el primero): Rolando: *"¿A alguien le abre Happy Pay? Me sale "Cuenta en revisión. Retiros suspendidos"."* · Mayra: *"No es solo a ti. A mucha gente le sale lo mismo. Nadie dice hasta cuándo."* · Rolando: *"Y el HappyT ya no es un dólar: me sale "1 HappyT = 0,40 USD". La HappyCoin, a la mitad."* (al congelar, el "dólar" de la plataforma deja de valer un dólar) · Yunior: *"La Esquina, funcionando. Acabo de pasar lo de hoy a mi wallet."* (el contraste, sin "te lo dije") · Pensamiento: *"Esta noche paso por el portal de Rolando."*
2. **Viñeta IMG-002** (reutilizada: el portal de Rolando de noche; el sitio de la burla). `system`: *"Esa noche, en el portal de Rolando. Sin corriente. Datos, a ratos."* · *"Rolando: Ahí están mis HappyT, en la pantalla. Lo que mandó el niño. Y no lo puedo sacar."* · *"Rolando: Los puse ahí para que no se derritieran."* · *"Rolando: Y la mitad, en HappyCoin. Mi primo dice que ya subirá."* · *"Yosvany: …"* (silencio) · *"Mercy: Toma, Rolando. Este café va por la casa."*
3. Pensamiento: *"Debajo del aviso, el lema de siempre: "Paga feliz, paga fácil"."* · *"Ahí están, en su pantalla. Y no son suyos."* · *"Se lo cuento a Faro."* Objetivo: **Cuéntaselo a Faro**.

> **Exactitud:** que una plataforma de custodia suspenda los retiros (por "revisión", por problemas propios o porque quiebra) es un riesgo real de cualquier exchange centralizado; el usuario solo tiene un saldo en la pantalla, no el dinero. Las monedas propias de una plataforma (*tokens* de exchange, *shitcoins* en general) valen lo que la gente quiera pagar por ellas y suelen caer con la plataforma. El juego no da la razón del cierre ni acusa a nadie, y no nombra ninguna plataforma ni moneda real.

### 4.6 E6 — Faro lo ordena

Susurro (21:40, 24 %). Indicador. Faro no culpa a Rolando ni a su primo, ni acusa a Happy Pay: ordena, con calma y sin humillar. Solo sabe lo que el jugador le cuenta.

1. Jugador: *"Rolando no puede sacar sus dólares. Los 100 que le mandó su hijo."* · *"Los tenía en Happy Pay, una app de cambio por internet, en HappyT, su dólar. Se la recomendó un primo. Le prometían duplicarlo cada mes."* · *"Y le ofrecieron su propia moneda, que iba a subir. Cambió la mitad. Hoy vale la mitad."* · *"Ahora le sale "Retiros suspendidos". Y el HappyT, a 0,40 dólares. Nadie dice hasta cuándo."* · *"Y su lema era "No autocustodies, es muy complicado"."*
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
3. Banner del grupo, Rolando: *"Se acabó la HappyCoin. ¿Dónde se compran sats sin dejárselos a nadie guardados?"* · Mayra, en el grupo: *"Entre personas, Rolando. Sin dejarle nada guardado a nadie. Mañana te enseño en mi portal."* (Antes respondía Faro por Susurro; cambiado con su retirada, que empieza en el capítulo 6: Faro no sabe nada de la plaza. Así está en el guion.)
4. Pensamiento: *"Sin datos, comimos caliente. Y todos aprendimos algo."* Objetivo oculto (`objective: null`).
5. **"Fin del capítulo 5"** (`title_card`) → **portada del capítulo 6**: IMG-006 con *"Capítulo 6: Timbiriche"*. `next: end`.

### 4.8 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, al final | Averigua cómo pagó Yunior |
| E2, tras "Entonces, poquito." | Instala Marañón y carga fichas |
| E3, al entrar en la escena | Consigue carbón y café para esta noche |
| E4, tras Faro | Canjea el vale y pasa fichas a Naranjita |
| E4, tras pasar a Naranjita | Pregúntale a Faro por el vale de Mercy |
| E4, al decir Faro "Imagínatelo." | (se oculta) |
| E5, al final de la viñeta | Cuéntaselo a Faro |
| E6, en el primer mensaje del jugador | (se oculta) |

### 4.9 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1 | Pagar con Naranjita | *"Abre Naranjita y toca Enviar."* · *"Toca Enviar y elige Lightning."* |
| E2 | Leer a Faro | *"Toca el aviso de arriba para leer el mensaje."* |
| E2 | Instalar Marañón | *"Abre Apklisto, busca Marañón, mira quién la publica y toca Instalar."* |
| E2 | Añadir la mint | *"Vuelve al grupo y toca el enlace de Yunior."* |
| E2 | Cargar fichas | *"En Marañón, toca Recibir y elige Lightning. Pon 2 500 y copia la factura."* · *"En Naranjita, toca Enviar, elige Lightning y toca Pegar factura."* |
| E4 | Preguntarle a Faro (`s4-faro`) | *"Abre Susurro."* |
| E5 | Leer el grupo | *"Toca el aviso de TeVeoTodus, arriba."* |
| E6 | Abrir Susurro | *"Abre Susurro."* |

## 5. Minijuego 1: "La cuadra a oscuras"

**Qué enseña:** que las fichas se pagan de teléfono a teléfono sin internet; que las fichas valen 1, 2, 4, 8… y con una de cada sale cualquier número, pero sin conexión nadie parte fichas (se paga con las fichas que tienes, y el vuelto puede llegar en un vale); que quien cobra sin conexión asume un riesgo (no sabe si esas fichas ya se gastaron), por eso cobra poco y a quien conoce; y que la mint es un lugar concreto, la casa de Pedrito.

**Plano "escena"** (el único del capítulo, como decidió el informe de estilo): la cuadra de noche, en primera persona, sobre **IMG-003**. El motor la cubre con **una máscara oscura con un círculo de luz** (la linterna del teléfono) que sigue al dedo: un `CustomPainter` con degradado radial, sin desenfoque. Lo que ilumina la linterna se puede tocar.

### 5.1 Pantalla (vertical)

- **Fondo:** IMG-003, pintada legible (luz de luna); el motor la oscurece casi del todo.
- **La linterna:** círculo de luz blanca fría de unos 140 dp, con borde suave. Arrastrar mueve la luz; tocar dentro de la luz un sitio tocable lo activa. El círculo **no es naranja**.
- **Lo que brilla solo:** la lámpara de Rolando (halo crema pálido, del motor) y, al fondo, **la ventana de Pedrito**: un rectángulo de luz blanca fría pintado por el motor sobre la ventana de la imagen (la casa con paneles: la única con luz).
- **Sitios tocables** (zonas en coordenadas relativas, definidas en el guion): el portal de **Yunior** (sacos de carbón), el portal de **Mercy** (el fogón), el portal de **Rolando** (la lámpara), **la ventana de Pedrito**, y una sombra en un muro: **Yosvany** (su cubilete en la mano, de espaldas).
- **Globos** desde el sitio de quien habla, con su nombre y su seña en miniatura (informe de estilo, §4). Pensamientos del jugador en globo de pensamiento.
- **El teléfono para pagar:** al pagar, el teléfono del jugador sube desde abajo (Marañón dentro, interfaz real del motor) y la escena se ve detrás, oscurecida.
- **Entrega:** la mini viñeta de entrega del capítulo 1 (`handover`) sobre el umbral de `01-melting-money/IMG-007`, **oscurecido y con la luz de la linterna**: tus manos (según tu género) y las del vecino con su seña.
- **Arriba a la izquierda**, pequeño: *"En fichas: 2 500 sats"* (cambia al pagar) y **la batería** del teléfono.
- **Accesibilidad:** con animaciones reducidas, la máscara se aclara y lo tocable se señala con un contorno que respira (escala 1,00 → 1,04). Siempre se señala con ese contorno cuando la linterna pasa por encima.

### 5.2 Pasos

**Yunior primero, después Mercy** (decidido el 9 de diciembre de 2026; antes era libre): la ficha de 512 con la que se paga el café llega en el vuelto de Yunior. Si se visitara a Mercy antes, solo se podría dar la de 2 048 (sin ella se juntan como mucho 452) y Mercy no tendría vuelto para tanto. Si el jugador toca a Mercy antes de tiempo: *"Mercy: Trae carbón primero, que el fogón se me apaga."* y la parada sigue sin hacer (campo `after: yunior` con `not_yet`, esquema §12.10). Rolando, Pedrito y Yosvany son opcionales y se pueden visitar en cualquier momento (pregunta 9). Se termina con el carbón y el café en la jaba.

| Sitio | Qué pasa |
|---|---|
| Entrada | Pensamiento: *"Sin luz y sin datos. Carbón y café, y a casa."* Pista visual: la linterna se enciende sola en el centro. |
| **Yunior** (carbón) | *"Yunior: Un saquito, 1 000 sats en fichas."* → teléfono: Marañón → **Enviar** › **Fichas** → 1 000 → *"Sin conexión. Solo puedes dar fichas que ya tienes."*, la lista *"Tus fichas: 2 048 · 256 · 128 · 64 · 4"* con la de 2 048 marcada y *"No tienes fichas para 1 000 exactos. Puedes dar 2 048."* (sección 7.3) → pensamiento *"¿2 048 por un saquito de 1 000?"* → **Dar 2 048** → QR en pantalla → entrega: las manos de Yunior acercan su teléfono → *"Yunior: Llegó. 2 048. El vuelto te lo doy yo."* |
| Yunior, las fichas y el vuelto | *"Yunior: Las fichas van así: 1, 2, 4, 8, 16… Cada una, el doble de la anterior."* · *"Yunior: Con una de cada, sale cualquier número. Con datos, la mint te las parte. Sin datos, das las que tengas."* · *"Yunior: Te debo 1 048. Toma un vale de 500…"* · *"Yunior: …y 548 en fichas, que cargué sueltas para el vuelto."* → Yunior da **un vale de papel de 500** y el carbón, y le pasa **512 + 32 + 4** de teléfono a teléfono (Marañón, sin datos: *"Guardada. Sin datos no se puede saber si ya se gastó."*). El vale entra en la jaba como papel, con su QR. Pensamiento: *"Un papel con 500. Como el de anoche."* |
| Yunior, la regla | *"Yunior: A ti te lo cojo así porque te conozco."* · *"Yunior: Sin datos no sé si esas fichas ya las gastaste en otro lado. Lo sabré cuando las pase a la mint."* · *"Yunior: Al primero que llega a la mint le vale. Al segundo, no."* · *"Yunior: Por eso, sin datos, normalmente cobro poquito. Y a gente que conozco."* ("normalmente": acaba de aceptar 2 048 sin poder comprobarlos) · Pensamiento: *"Como Yosvany con los cuadernos. Pero aquí el único cuaderno es el de la mint."* (callback del capítulo 2) |
| **Mercy** (café; después de Yunior) | *"Mercy: Échale un puñito de ese carbón. Ahora sí revive."* · *"Mercy: El café, 500, como anoche."* → Marañón → Enviar › Fichas → **500** → *"No tienes fichas para 500 exactos. Puedes dar 512."* (sección 7.3) → pensamiento *"La de 512 que me dio Yunior. Solo 12 de más."* → **Dar 512** → entrega → *"Mercy: Te debo 12. Toma: 8 y 4."* → Mercy da el café y le pasa **8 + 4** de teléfono a teléfono. |
| **Rolando** (opcional) | *"Rolando: Mira."* (su teléfono: el motor dibuja la pantalla de Happy Pay, con su logo "HP" chillón, sin naranja, y el último saldo que vio: *"100,00 HappyT · Happy Pay"* y debajo *"1 HappyT = 1 dólar · Tu inversión se duplica cada mes"*) · *"Rolando: Los dólares del niño. El peso se derrite; esto no. Y encima se duplican."* · Opciones: **"¿Y quién te los guarda?"** (*"Rolando: Happy Pay. Una empresa grande, no un vecino con paneles."*) · **"Qué bien."** (*"Rolando: Ya era hora de algo que no se derrita."*). Rolando no cambia de idea en ninguna rama (pregunta 5). |
| **La ventana de Pedrito** (opcional) | Pensamiento: *"La casa de Pedrito. La única con luz en toda la cuadra."* · *"Ahí está la mint. Y los sats de las fichas de todo el barrio."* |
| **Yosvany** (opcional) | *"Yosvany: Oye… ¿eso cómo se instala?"* · *"Yosvany: No es que me crea nada, eh. Es por el café."* · Pensamiento: *"Cuando haya datos, le enseño."* |
| Fin | Con carbón y café: pensamiento *"Comí caliente. Sin internet."* · *"En el teléfono, 500 en fichas. En la jaba, un vale de 500."* Fin del minijuego. |

> **Exactitud (# REVISAR con alguien que use ElCaju a diario):** (1) Pagar sin conexión en Cashu es posible porque una ficha es un dato que se copia: el teléfono que paga crea el token con las fichas que ya tiene y lo muestra como QR (o lo pasa por NFC, si la wallet lo soporta); quien recibe lo guarda y lo canjea en la mint al tener datos. (2) **Sin conexión no se puede partir una ficha:** las fichas tienen valores fijos (potencias de 2: 1, 2, 4… 512, 1 024…) y partirlas requiere a la mint; por eso, sin datos, a veces solo se puede pagar de más. Lo que hace ElCaju, en el punto 6. # REVISAR si ElCaju permite preparar fichas sueltas antes, con datos. (3) Quien recibe sin conexión puede comprobar sin datos que la mint firmó esas fichas si la wallet usa pruebas DLEQ (NUT-12), pero **no** puede saber si ya se gastaron (eso lo responde la mint, NUT-07). # REVISAR si ElCaju hace esa comprobación sin conexión. (4) Las cifras (1 000 el carbón, 500 el café) son del juego. (5) Yunior recibe 2 048 y devuelve 500 en un vale ya hecho más 512 + 32 + 4 en fichas que ya tenía ("que cargué sueltas para el vuelto"); Mercy devuelve 8 + 4 que ya tenía: nadie parte fichas sin conexión. (6) **ElCaju sin conexión** (comprobado por la revisión del 9 de diciembre de 2026): no calcula nada; abre "Envío offline" y el usuario **elige a mano** las fichas que da, con el total a la vista. Que Marañón sugiera la ficha con la lista visible es una ayuda del juego (§16.26). Con datos, ElCaju hace *swap* para dar el importe exacto. (7) **La ficha de 512 sin canjear** (decidido, §16.26): el jugador paga a Mercy con la ficha que le acaba de dar Yunior, sin que haya pasado por la mint. El protocolo lo permite (las fichas son al portador), pero ElCaju guarda lo recibido sin conexión como pendiente y no lo deja dar hasta canjearlo. Se mantiene y lo explica el manual: si Yunior ya hubiera gastado esa ficha, la perdería Mercy.

**Pistas** (globo tras unos 15 s o con "?"): *"Mueve la luz con el dedo. Busca los sacos de carbón."* · *"El fogón de Mercy está a la derecha."* · *"Toca Enviar, elige Fichas y toca Dar."* · *"Sin datos no se parten las fichas: da la que te diga Marañón."*

**Duración:** 3:00–3:30. **Versión mínima viable:** sin máscara de linterna (la imagen oscurecida y los sitios señalados con contorno), sin Rolando, Pedrito ni Yosvany; entrega sin animación.

## 6. Minijuego 2: "Los vales"

**Qué enseña:** que un vale se canjea en cuanto hay datos, porque es al portador; que el QR de un vale es el vale (la foto de Mercy); que la mint decide qué ficha vale (la primera que llega); y que las fichas que no vas a gastar pronto se pasan a una wallet propia, dejando solo un poco.

**Plano "mesa"**, de día: la mesa del portal de Rolando, cenital, con luz gris de mañana (`kit/mesa-noche` aclarada por el motor, como en el capítulo 3, o IMG-005 si se encarga). Las manos del jugador según su género; en los otros sitios, las manos de Mercy, Rolando y Yunior con su seña y su teléfono.

### 6.1 Pantalla (vertical)

- **Abajo, delante de tus manos:** tu teléfono (objeto del kit, el motor dibuja Marañón dentro) y **tu vale**, el del vuelto de Yunior (kit, `vale`; el motor dibuja el QR y *"500"* a mano).
- **Arriba y a los lados:** los sitios de Mercy, Rolando y Yunior, cada uno con su teléfono.
- **Globos** desde cada sitio. Botones grandes abajo, con aspecto de papel.
- **El naranja:** solo cuando las fichas llegan a Naranjita (el icono de Naranjita en tu teléfono recibe un brillo naranja tenue). Las fichas y los vales, nunca naranjas: no son bitcoin en tu poder, son promesas de la mint (pregunta 10).

### 6.2 Pasos

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Entrada | Pensamiento: *"Todo el mundo canjeando a la vez, antes de que se vayan los datos."* |
| 2 | **Escanear el vale** | Toque en el vale → el teléfono lo escanea → *"Comprobando con La Esquina…"* (≈ 1 s) → *"500 sats canjeados."* Con los datos, Marañón canjea a la vez, sin decir nada más, las fichas sueltas que recibiste sin conexión (32 + 4 de Yunior y 8 + 4 de Mercy): la pantalla muestra solo *"500 sats canjeados."* El vale se arruga y se aparta. Pensamiento: *"Ahora ya no lo cobra nadie más."* · *"Los sats de mis fichas los guarda la mint hasta que los paso a mi wallet."* (Canjear cambia el token por fichas nuevas que solo conoce tu wallet, NUT-03: ya nadie con una foto del vale puede cobrarlo. Sigue siendo custodia de la mint.) |
| 3 | **El vale de Mercy** | Mercy escanea el vale de Yunior → su teléfono: *"Esta ficha ya se gastó."* · *"Mercy: ¿Cómo que gastada? ¡Si lo tengo aquí!"* · *"Yunior: ¿Pusiste la foto en el grupo?"* · *"Mercy: …Ay."* · Si `aviso_mercy`: *"Mercy: Y tú me avisaste. Lo leí tarde."* · *"Yunior: Alguien leyó el QR de la foto y lo cobró primero."* · *"Yunior: Te lo pago yo, que te lo di sin explicarte."* (Yunior paga a Mercy 500 sats en fichas, de teléfono a teléfono). |
| 4 | **P3** (dentro del minijuego, pensamiento con opciones) | *"¿Por qué no le valió a Mercy?"* · **Quien llevó primero el QR a la mint, cobró** ✔ · La mint se equivocó · Yunior la engañó. Fallo: Yunior lo aclara: *"El papel no es el dinero: el QR sí. Quien lo lleve primero a la mint, cobra."* Después, pensamiento: *"¿Y cómo supo la mint que ya se había cobrado?"* (lo responde el sobre, §17; 10 de diciembre de 2026). |
| 5 | **¿Cuánto dejas en fichas?** | Tu teléfono: *"En fichas: 1 000 sats."* (500 de anoche, con las sueltas de Yunior y de Mercy, + 500 del vale). Tres montones de fichas dibujados por el motor sobre la mesa y la pregunta (pensamiento): *"Si mañana sigue el apagón, ¿cuánto dejo en fichas?"* · **Todo, por si acaso** · **Lo del pan: 500** ✔ · **Nada** |
| 6 | Respuesta | **500 ✔:** *"Yunior: Eso hago yo. Lo de un día."* **Todo ✗:** *"Yunior: ¿Todo en la mint de Pedrito? Yo no duermo con más de lo de un día."* y se vuelve a elegir. **Nada ✗** (suave): *"Yunior: ¿Y si mañana no hay datos? El pan, ¿con qué?"* y se vuelve a elegir. |
| 7 | Rolando y la HappyCoin | *"Rolando: Yo no tengo que pasar nada. Lo mío está en Happy Pay."* · *"Rolando: Y ahora me ofrecen su moneda, la HappyCoin. Dicen que sube mucho."* · Opciones: **"¿Y tú sabes qué es eso, Rolando?"** · **"Tú sabrás."** · *"Rolando: Me lo recomendó mi primo. Él sabe de eso. Ya cambié la mitad."* (no cambia de idea, pregunta 5). Fin del minijuego; el paso 8 va fuera, en el teléfono a pantalla completa (escena `s4-pasar`). |
| 8 | **Pasar a Naranjita, a mano** (decidido, como en el capítulo 4) | El teléfono sube a pantalla completa: Marañón › Enviar › Lightning › *"¿Cuánto quieres pasar a tu wallet?"* → 500 → *"Para pasar 500 en fichas, la comisión será de unos 2: pide 498."* (estimación; en Cashu la cotización se pide sobre una factura ya creada, NUT-05, y el manual cuenta el orden real) → **Naranjita** → Recibir › Lightning → **498** → Crear factura → **Copiar** (`await: create_invoice`) → **Marañón** → Enviar › Lightning → **Pegar factura** → Resumen: *"498 sats · Comisión: 2 · Salen 500 en fichas"* → **Pagar** (`await: melt`) → *"Pagando por Lightning…"* → *"Pagado"* → Naranjita: *"Recibidos 498 sats por Lightning"* y el brillo naranja. Sin hablar del canal ni del cubo. Pensamiento: *"Estos ya no dependen de nadie."* (# REVISAR la reserva de comisión al pasar fichas a Lightning, NUT-05: en una wallet real se reserva más y se devuelve lo que sobra.) |

**Cifras del jugador** (fichas concretas, comprobadas a mano; sección 7.3). Llega del capítulo 4 con **9 800 en Lightning** y **0 en la cadena**. La cadena no se toca en todo el capítulo. La última columna es **interna** (el canal por dentro: lo que el motor dibuja en Naranjita y lo que comprueba el lint); **ningún texto de la historia la nombra** (decidido el 9 de diciembre de 2026).

| Momento | Fichas en el teléfono | Fichas (total) | Papel | Naranjita, Lightning (interno: puedes enviar · puedes recibir) |
|---|---|---|---|---|
| Llega del capítulo 4 | — | 0 | — | 9 800 · 0 |
| E1: intenta pagar el café | — | 0 | — | 9 800 · 0 (*"Sin conexión"*: no sale nada) |
| Carga (E2), comisión 0 | 2 048, 256, 128, 64, 4 | **2 500** | — | 9 800 − 2 500 = **7 300** · **2 500** |
| Paga el carbón (1 000; no hay exacto: da 2 048) | 256, 128, 64, 4 | 2 500 − 2 048 = **452** | — | 7 300 · 2 500 |
| Vuelto de Yunior: 1 048 = vale de 500 + 512, 32, 4 | 256, 128, 64, 4 · 512, 32, 4 | 452 + 548 = **1 000** | vale de 500 | 7 300 · 2 500 |
| Paga el café (500; no hay exacto: da 512) y recibe 8 + 4 | 256, 128, 64, 4 · 32, 4 · 8, 4 | 1 000 − 512 + 12 = **500** | vale de 500 | 7 300 · 2 500 |
| Canjea el vale (E4) | lo anterior + 256, 128, 64, 32, 16, 4 | 500 + 500 = **1 000** | — | 7 300 · 2 500 |
| Pasa 500 a Naranjita (498 + 2 de comisión; salen las del vale) | 256, 128, 64, 4 · 32, 4 · 8, 4 | 1 000 − 500 = **500** | — | 7 300 + 498 = **7 798** · 2 500 − 498 = **2 002** |
| E5–E7 (la mint sigue funcionando) | las mismas | **500**, valen | — | **7 798** · 2 002 |

<!--
Comprobación de sumas (9 de diciembre de 2026):
- Capítulo 4: 10 000 (cadena) − 200 (comisión de apertura) = 9 800 (canal, cubo lleno).
  9 800 − 8 000 (Tomás, comisión 0) = 1 800; 1 800 + 8 000 (la tía) = 9 800. Hueco: 0.
- Carga (9 dic 2026, como ElCaju: las menos fichas posibles): 2 048 + 256 + 128 + 64 + 4 = 2 500.
  Naranjita: 9 800 − 2 500 − 0 = 7 300; hueco 9 800 − 7 300 = 2 500.
- Carbón: 1 000 no se junta exacto (sin la de 2 048, el máximo es 256 + 128 + 64 + 4 = 452).
  Da 2 048. Quedan 452. Yunior devuelve 1 048 = vale de 500 + 512 + 32 + 4. Fichas: 452 + 548 = 1 000.
- Café: 500 no se junta exacto (sin la de 512, el máximo es 256 + 128 + 64 + 32 + 4 + 4 = 488;
  no hay ficha de 16 ni de 8). Da 512. Mercy devuelve 12 = 8 + 4. Fichas: 1 000 − 512 + 12 = 500. Papel: 500.
- Canje del vale: 256 + 128 + 64 + 32 + 16 + 4 = 500. Fichas: 500 + 500 = 1 000.
- Pasar: salen las del vale (500); 498 a Naranjita + 2 de comisión = 500. Fichas: 1 000 − 500 = 500.
  Naranjita: 7 300 + 498 = 7 798; hueco 2 500 − 498 = 2 002. Cabe (498 ≤ 2 500).
  Mandar + recibir = 7 798 + 2 002 = 9 800 = capacidad del canal (el cubo no crece).
- Gastado en la cuadra: 1 000 (carbón: 2 048 − 1 048 de vuelto) + 500 (café: 512 − 12 de vuelto) = 1 500.
- Quedan en fichas: 256, 128, 64, 4 · 32, 4 · 8, 4 = 500 (las del final; `maranon.fallback` del capítulo 6).
  Cuadre total desde la carga: 2 500 = 1 500 (gastado) + 498 (a Naranjita) + 2 (comisión) + 500 (en fichas).
- Final del capítulo: Lightning 7 798 · cadena 0 · fichas 500 en La Esquina (valen).
-->

En el paso 8 salen de Marañón las fichas del vale canjeado (256 + 128 + 64 + 32 + 16 + 4 = 500). Naranjita gana **498** en Lightning (por dentro caben, porque la carga de E2 dejó sitio; no se cuenta). El jugador acaba el capítulo con **7 798 en Lightning**, **500 en fichas de La Esquina** y **0 en la cadena**.

**Pistas:** *"Toca el vale para escanearlo."* · *"¿Cuánto gastas en un día de apagón?"* · *"Toca Enviar y elige Lightning."*

**Duración:** minijuego 1:25 y pasar a Naranjita 0:50. **Versión mínima:** pasos 2, 3 (sin la rama de `aviso_mercy`), 5, 6 y 8; la HappyCoin de Rolando se cuenta en E5.

## 7. Marañón: la wallet de fichas

### 7.1 Instalarla

Desde Apklisto, solo con datos. Ficha: **Desarrollador: Equipo Marañón** · *"Wallet de ecash. Paga sin conexión."* · Novedades: no aplica (instalación nueva). Mismos hábitos: buscarla, mirar quién la publica. **No hay copia falsa** en este capítulo (las mints falsas son del capítulo 7).

### 7.2 Pantallas (textos del motor)

**Disposición como ElCaju** (decidido por la persona el 9 de diciembre de 2026, §16.26; ElCaju es MIT: se imita la disposición, no el logo, los recursos ni los textos, §3). Todo está en dos botones, **Recibir** y **Enviar**, y en cada uno se elige **Fichas** o **Lightning**, como en Naranjita (Recibir/Enviar › On-chain/Lightning). **Lightning va siempre segundo**, en el mismo sitio en las dos apps. "Cargar" y "pasar a tu wallet" siguen siendo las palabras de la historia, del manual y del glosario: describen lo que hacen Recibir › Lightning y Enviar › Lightning, pero no son botones.

**Vocabulario en pantalla** (el del juego, no el de ElCaju): "fichas" (no "token" ni "notas"), "factura" (no "invoice"), "la mint" ("Mint activa"), "Comisión" (no "Fee"). "Cashu" no sale en ninguna pantalla; "ecash" sale solo en la ficha de Apklisto (*"Wallet de ecash. Paga sin conexión."*) y en la bienvenida (*"Marañón. Fichas de ecash."*), y en la historia, una vez, en boca de Faro (corrige lo que decía §16.13).

1. **Bienvenida:** el icono de Marañón, **en color** (`app/assets/icons/maranon.webp`: la fruta naranja y roja, hoja verde, semilla marrón, gafas de sol, fondo azul muy oscuro; decisión de la persona, §16.27) y *"Marañón. Fichas de ecash."* El resto de la interfaz, sin el naranja de Bitcoin. Botón **Añadir una mint**.
2. **Añadir una mint:** desde un enlace o escaneando un QR. Ficha de la mint: nombre (*"La Esquina"*), unidades (*"sats"*) y el aviso: *"La mint guarda los sats de tus fichas. Si la mint desaparece, tus fichas no valen nada. Guarda aquí solo lo que vayas a gastar."* Botón **Añadir**. # REVISAR qué aviso muestra ElCaju.
3. **Inicio:** arriba, el chip de la mint activa, *"● La Esquina"* (punto gris claro; sin datos, gris oscuro; **nunca naranja**), y el engranaje de **Ajustes**. En medio, el saldo grande, *"2 500 sats"*, y debajo, pequeño, *"En fichas"*. Abajo, una fila: **Recibir ↘ · (Escanear) · Enviar ↗** (Escanear, botón redondo en medio). Una línea fija abajo: *"Los sats de tus fichas los guarda la mint hasta que los pasas a tu wallet."* **Sin Historial** en la 1.0 (§16.26).
4. **Recibir** (hoja con dos opciones):
   - **Fichas** · *"Pega o escanea fichas o un vale."* → Pegar o Escanear. Con datos: *"Comprobando con La Esquina…"* → *"500 sats canjeados."* (con el importe) o *"Esta ficha ya se gastó."* Sin datos: *"Guardada. Sin datos no se puede saber si ya se gastó."* Al canjear un vale con datos, Marañón canjea a la vez las fichas que recibiste sin conexión, **sin otro mensaje** (la pantalla dice solo *"500 sats canjeados."*).
   - **Lightning** · *"Carga fichas con una factura."* → importe → **Crear factura** → *"Paga esta factura"*, QR y **Copiar** → al pagarla: *"Fichas recibidas: 2 500 sats"* y, debajo, en gris, *"Tus fichas: 2 048 · 256 · 128 · 64 · 4"*. Es **cargar** (`mint_tokens`).
5. **Enviar** (hoja con dos opciones):
   - **Fichas** · *"Paga con un QR, también sin conexión."* → importe. **Con datos**, la mint parte las fichas y se da el importe exacto (QR). **Sin datos:** *"Sin conexión. Solo puedes dar fichas que ya tienes."*, la lista *"Tus fichas: …"* con las que Marañón sugiere marcadas (borde gris claro, nunca naranja) y, si no suman justo, *"No tienes fichas para N exactos. Puedes dar M."* (M = la suma más pequeña de tus fichas que pasa de N) → **Dar M** → QR grande → entrega. Debajo, el aviso fijo: *"Quien las recibe no puede saber si ya se gastaron hasta tener datos."* Si hay fichas que suman justo N, el botón es **Dar N**. Marañón **sugiere**; no hay selector a mano (ElCaju sí lo tiene; puede ser un reto del manual o de un capítulo posterior).
   - **Lightning** · *"Paga una factura con tus fichas."* Sirve para cualquier factura; en este capítulo, la de tu wallet: es **pasar a tu wallet** (`melt_quote` y `melt`). **Pegar factura** y **Escanear** se ven siempre; encima, un campo opcional para la estimación: *"¿Cuánto quieres pasar a tu wallet?"* → importe → *"Para pasar N en fichas, la comisión será de unos F: pide N − F."* → **Pegar factura** (o Escanear; la factura se crea a mano en Naranjita, como en el capítulo 4) → Resumen: *"498 sats · Comisión: 2 · Salen 500 en fichas"* → **Pagar** → *"Pagando por Lightning…"* → *"Pagado"*.
6. **Sin datos:** Recibir › Lightning y Enviar › Lightning salen en gris con *"Sin conexión"*. Enviar › Fichas y Recibir › Fichas funcionan, y Escanear guarda lo que lee.
7. **Escanear** (botón redondo): con una factura, abre Enviar › Lightning con ella pegada; con fichas o un vale, Recibir › Fichas. En el capítulo 5, el vale se escanea en la mesa (minijuego 2), donde el motor hace Recibir › Fichas › Escanear por ti.
8. **Ajustes:** **Mints** (la lista, con la activa marcada *"Mint activa"*, y **Añadir una mint**), *"Versión 1.0"* y **Acerca de** (texto del motor: que es una wallet del juego, que los sats son del Simulador y no tienen valor real). Así queda preparado el capítulo 7, con sus mints falsas.
9. **Sin semilla en este capítulo.** Marañón 1.0 no muestra 12 palabras: si se pierde el teléfono, se pierden las fichas (lo dice el manual; # REVISAR si ElCaju tiene copia de seguridad o recuperación por semilla, NUT-13).

### 7.3 Fichas y cambio sin conexión

Las fichas son **potencias de 2**, como en Cashu, y **las fija el guion** (no el motor). **Al cargar 2 500 llegan 2 048, 256, 128, 64, 4**: las que daría ElCaju (la wallet pide la división en potencias de dos con las menos fichas posibles y la mint las firma; CDK `SplitTarget::None`, comprobado). Con ellas:
- **El carbón (1 000)** no sale exacto: sin la de 2 048 se juntan como mucho 452. Se da **2 048**, y Yunior devuelve 1 048: **un vale de 500** y **512 + 32 + 4** en fichas que ya tenía.
- **El café (500)** tampoco: sin la de 512 se juntan como mucho 488 (no hay ficha de 16 ni de 8). Se da **512**, la que acaba de dar Yunior, y Mercy devuelve **8 + 4**.
- Por eso Mercy va después de Yunior (sección 5.2): antes, solo podría darse la de 2 048.
- El canje del vale de 500 da **256, 128, 64, 32, 16, 4**.

Ver la tabla de cifras en la sección 6. El orden de la cuadra y los vueltos sí son del juego; las fichas de la carga, no.

### 7.4 Si la mint desapareciera

**En este capítulo no pasa** (decidido el 9 de diciembre de 2026: la mint de Pedrito sigue funcionando). El esquema conserva la línea `mint_down` para capítulos posteriores: desde ella, **Recibir › Lightning**, **Recibir › Fichas** con datos y **Enviar › Lightning** dan *"No se puede conectar con La Esquina."* y el saldo se ve en gris, con *"Mint sin respuesta"*. Faro lo cuenta como riesgo (P5) y el manual lo explica.

> **Modo Simulador real** (más adelante): la mint del Simulador (Nutshell o similar en regtest) y, en talleres, una wallet Cashu real (ElCaju si funciona con regtest, # REVISAR) contra esa mint. El giro se puede hacer de verdad: apagar la mint del taller.

## 8. Sin datos

- **Línea `network: offline | online`** (sección 13, punto 1). Sin datos: la barra de estado sin rayitas; **Susurro y TeVeoTodus** dejan los mensajes del jugador con el reloj de "sin enviar" y no reciben nada; **Naranjita**: Lightning da *"Sin conexión"* (la cadena tampoco, pero no se usa); **Apklisto**: *"Sin conexión"*; **Marañón**: solo **Enviar › Fichas**, **Recibir › Fichas** y **Escanear** (guardan lo que reciben, sin saber si ya se gastó); las opciones de Lightning, en gris con *"Sin conexión"*.
- Al volver a `online`: los mensajes pendientes se envían, llegan los acumulados, y Marañón **no** canjea solo (lo hace el jugador).
- **La batería** (decidido el 9 de diciembre de 2026): 52 y 50 (E1), 31 y 30 (E2), **58** en E3 (por la tarde cargó el teléfono en casa de Pedrito, que tiene paneles; lo dice un pensamiento), 41 y 40 (E4), 26 (E5), 24 (E6), 23 (E7). La linterna no gasta batería por tiempo (regla de ritmo).

## 9. Preguntas de Faro (comprobación dentro de la historia)

Decisiones en el chat (`choices`), sin nota, como en los capítulos 1–4. No hay `questions.yaml` en este capítulo (pregunta 12).

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E2 | *"Si le das 2 500 sats a la mint y te da fichas, ¿dónde están los sats?"* | Los guarda la mint; yo tengo fichas ✔ · En mis fichas, en mi teléfono · En la cadena, a mi nombre | *"Tus fichas son una promesa. Los sats, los tiene la caseta."* |
| P2 | E3 (Yunior, en el minijuego) | Lo dice Yunior, no se pregunta: *"Sin datos no sé si esas fichas ya las gastaste en otro lado."* | — | — |
| P3 | E4 (minijuego 2) | *"¿Por qué no le valió a Mercy?"* | Quien llevó primero el QR a la mint, cobró ✔ · La mint se equivocó · Yunior la engañó | *"El papel no es el dinero: el QR sí."* |
| P4 | E6 | *"¿Por qué no puede sacar sus dólares?"* | Porque se los guardaba otro, y ese otro decide ✔ · Porque se le derritieron, como el peso · Por el apagón: sin datos no salen | *"No es como el peso, que se derrite poco a poco. Es que no los puede sacar, y ese "dólar" vale lo que diga quien lo guarda."* · *"Hoy hay datos. Es Happy Pay la que no le deja sacar."* |
| P5 | E6 | *"Tus fichas, ¿en qué se parecen a los dólares de Rolando?"* | Los sats también me los guarda otro: Pedrito ✔ · En nada: Pedrito es de la cuadra · En nada: las fichas están en mi teléfono | *"Que lo conozcas ayuda. Pero los sats los tiene él."* · *"En tu teléfono tienes fichas. Los sats, los tiene la mint."* |
| P6 | E4 (minijuego 3, "El sobre") | *"¿Ha visto el banquero mi secreto?"* | No: selló el sobre cerrado ✔ · Sí: para sellar hay que leer | *"El sobre estaba cerrado. Lo selló por fuera, sin leer nada."* |
| P7 | E4 (minijuego 3) | *"¿Sabe el banquero que el papelito que trajo Yunior lo sellé yo?"* | No: selló un sobre cerrado, como muchos ✔ · Sí: el sello lleva mi nombre | *"El sello no lleva nombre, y el secreto es al azar: no dice nada de mí. Lo vio por primera vez cuando lo trajo Yunior."* |

- **Respuesta correcta:** *"Eso."*, *"Exacto."*
- **El orden de las opciones** varía.

## 10. El mes y el indicador

- `inherit: [salto]`, mismo mes que los capítulos 1–4.
- `hud: salary` en E1 (pantalla de inicio), E6 y E7. Sin indicador en las viñetas, los minijuegos ni las apps de wallet.
- **El indicador no cuenta sats ni fichas**, ni los dólares de Rolando.

## 11. Lo que cuenta el manual del alumno (no la historia)

- **Cashu** es un protocolo abierto de ecash para Bitcoin; **ElCaju** es una wallet de Cashu hecha en Cuba # REVISAR (autoría y descripción). Otras wallets Cashu existen. **Marañón** es la versión del juego.
- **Mint y ecash:** la mint recibe sats (por Lightning) y firma fichas por ese valor; las fichas se pasan como texto o QR; quien las tiene las cambia por sats en esa mint. **Es custodia:** la mint tiene los sats. Más extremo que una wallet de custodia como LaChispa: las fichas no van a tu nombre y no hay cuenta que reclamar.
- **Privacidad:** **firma a ciegas** (NUT-00; el sobre con papel carbón, §17): **cuando quien carga y quien cobra son personas distintas**, la mint no puede unirlos por la ficha. Sí ve importes, horas y, si no te proteges, tu conexión; si cargas y cobras tú, te ve las dos veces. **En una mint pequeña**, con pocos usuarios y pocos movimientos, es más fácil adivinar quién es quién: la privacidad es menor. Detalle técnico en §17.3.
- **La mint necesita conexión:** los paneles de Pedrito mantenían encendido su servidor, pero la mint solo responde a quien tiene datos; sin datos en el barrio, nadie podía canjear ni cargar.
- **Sin conexión:** se puede pagar con las fichas que ya tienes; quien cobra no puede saber si ya se gastaron hasta tener datos (doble gasto); cobra poco y a quien conoce. Sin conexión, nadie parte fichas. Algunas wallets comprueban sin datos que la mint firmó (DLEQ) o bloquean fichas a la clave de quien cobra (P2PK, NUT-11); no es para empezar. NFC, si la wallet lo trae. # REVISAR todo con ElCaju.
- **Vales de papel:** un vale es una ficha impresa; es al portador; se canjea en cuanto se recibe; nunca se publica ni se fotografía su QR; se guarda como dinero en efectivo. **Quien hizo el vale puede cobrarlo hasta que lo canjees**: aceptar un vale es fiarte de quien lo hizo hasta que pase por la mint.
- **Stable sats** ("dólares en fichas"; no salen en la historia): fichas en dólares que la mint promete pagar por su valor en dólares; para hacerlo, la mint tiene que cubrir el cambio. Dos riesgos: que la mint desaparezca y que no pueda cubrir si el bitcoin cae mucho. No es un dólar en tu mano. # REVISAR cómo lo implementan las mints que lo ofrecen y si ElCaju lo usa.
- **Exchanges de custodia (Happy Pay):** una plataforma de cambio por internet que guarda tu dinero es custodia: en la pantalla ves un saldo, pero el dinero lo tiene ella, y puede congelar las cuentas, suspender los retiros o cerrar. Sin acusar a nadie: le ha pasado a plataformas grandes y conocidas. **"Si no tienes las llaves, no es tuyo del todo."** Usarlas sin saber cómo funcionan, porque te lo recomendó alguien, es el error de Rolando.
- **Monedas estables ("dólares digitales"):** monedas que una empresa promete cambiar siempre por un dólar. No son dólares: valen lo que valga la promesa y las reservas de quien las emite, que puede congelarlas o dejar de cambiarlas; si además las guarda una plataforma, se suman dos riesgos. El HappyT de Happy Pay es la versión inventada del juego. **No se nombra ninguna moneda estable real**, ni en la historia ni en el manual (decidido por la persona el 9 de diciembre de 2026).
- **Shitcoins y promesas de ganar:** cualquiera puede crear una moneda (las plataformas sacan "su propia moneda") y decir que va a subir; en inglés se les llama *shitcoins*. Bitcoin no es eso: no lo emite ninguna empresa y sus reglas no las cambia nadie por su cuenta. **Una promesa de ganar ("te duplicamos tu inversión cada mes") o una moneda "que sube mucho" son señales de alarma:** las estafas te prometen ganar (capítulo 4; Naranjita Max ya prometía duplicar en el capítulo 1). El juego no nombra ninguna plataforma ni moneda real.
- **Si la mint desaparece** (en la historia no pasa, pero puede pasar): las fichas no valen nada y nadie las devuelve. **Regla:** poco y por poco tiempo; varias mints reparten el riesgo pero no lo quitan; lo que no vas a gastar pronto, a tu wallet (Lightning o la cadena).
- **Copia de seguridad:** depende de la wallet; algunas recuperan fichas con una semilla (NUT-13) y otras no # REVISAR. **Unas 12 palabras de una wallet de fichas no son autocustodia:** te protegen si pierdes el teléfono, no de la mint.
- **Lo que el juego simplificó:** el orden de la cuadra y los vueltos, elegidos para la lección (las fichas de la carga son las de una wallet real); que Marañón sugiera qué fichas dar sin conexión (en ElCaju se eligen a mano); que Marañón deje dar la ficha de 512 de Yunior sin canjearla (en ElCaju quedaría guardada hasta tener datos; si Yunior ya la hubiera gastado, la perdería Mercy); la mint del barrio con una sola persona; comisiones redondeadas; que todo el mundo use la misma mint.
- **Potencias de dos:** las fichas valen 1, 2, 4, 8…; con una de cada sale cualquier número, pero sin datos solo cuentan las que tienes. Con datos, la mint las parte (*swap*, NUT-03).

## 12. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja** (como mucho, sus manos; en los minijuegos, según su género, del kit), **sin texto** (ni letreros, ni números, ni marcas, ni códigos QR: el QR lo pinta el motor), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente** (de perfil vale); **los vecinos se reconocen por su seña**. **La luz de las lámparas y de la ventana de Pedrito, crema pálida o blanca fría, nunca ámbar ni naranja.** Numeración propia del capítulo, desde IMG-001 en orden de aparición. Los objetos de los minijuegos siguen el lenguaje visual común: cenitales, en lámina, fondo transparente (o blanco puro), misma escala y luz que el kit aceptado.

**Portada de este capítulo (sin encargo aquí):** `04-the-lightning/IMG-004`, que se encarga con el capítulo 4 (mesa de noche en apagón, vales de papel en blanco y un teléfono apagado). Los vales van **sin naranja** y sin ningún QR dibujado (pregunta 10), como ya dice ese encargo.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 *(prescindible)* | E1 · se va todo | La cuadra al atardecer vista desde un portal, en primera persona: las ventanas de enfrente y las del barrio del fondo, **todas apagándose a la vez** (unas con luz, otras ya oscuras); un ventilador parándose en un portal; el cielo aún con algo de luz. Nadie de frente. | Ninguno |
| IMG-002 | E1 · el portal de Rolando (**ya aceptada**) | De noche, en apagón. El portal de Rolando alumbrado por **la lámpara recargable** (la del capítulo 1) sobre una mesita, con su halo crema pálido. A un lado, **un fogón de carbón** con una cafetera y **Mayra colando**, reconocible por su seña (**moño** y **pulsera de cuentas**), de espaldas o de perfil. Mercy, que vende el café, no sale en la imagen. Sentados: **Rolando** de espaldas (camisa de cuadros remangada, su taza de peltre) y **Yosvany** de perfil perdido (su cubilete de cuero en la mano). Por el borde derecho, entrando, **una gorra de visera doblada** (Yunior). Espacio vacío en el centro de la mesa (el motor pone el vale). | Ninguno |
| IMG-003 | Minijuego 1 · la cuadra a oscuras (fondo de escena) | La cuadra **de noche, en apagón, desde la acera**, en primera persona, **pintada legible, como a la luz de la luna** (el motor la oscurece). De cerca a lejos: a la izquierda, el portal de **Yunior** con **sacos de carbón** apilados; a la derecha, el portal de **Mercy** con un **fogón de carbón** encendido (brasas pequeñas, rojo apagado); más allá, el portal de **Rolando** con su lámpara (la luz la añade el motor: pintar la lámpara apagada); junto a un muro, **una figura de espaldas** con un cubilete (Yosvany); **al fondo de la calle, una casa con paneles solares en la azotea** y una ventana grande (pintarla **apagada**: el motor pone la luz). Calle con baches, tendederas, un poste. Sitios bien separados y grandes (se tocan a 360 dp). Nadie de frente. 9:16, 720×1280. | Ninguno |
| IMG-004 *(sin uso)* | ~~E5 · la puerta de Pedrito~~ | **Ya hecha y aceptada; sin uso desde el 9 de diciembre de 2026** (la mint ya no desaparece y la puerta con candado diría que cerró). Se conserva, sin borrar. E5 reutiliza IMG-002. Al atardecer. La fachada de la casa de Pedrito: puerta de reja cerrada con un candado, persianas cerradas, los paneles solares en la azotea, la ventana grande apagada. Delante, de espaldas, dos vecinos (gorra de Yunior, manga de cuadros de Rolando). | Ninguno |
| IMG-005 *(prescindible)* | Minijuego 2 · fondo | **La mesa del portal de Rolando vista desde arriba, de día**: madera gris parduzca gastada, vacía (sin objetos ni manos), luz gris de mañana desde un lado. Centro con poco detalle. 9:16, 720×1280. Si no se hace, el motor usa `kit/mesa-noche` aclarada. | Ninguno |
| IMG-006 | E7 · portada del capítulo 6 ("Timbiriche") | **Personas solas, cada una en un sitio distinto del barrio**, al atardecer, vistas desde un poco alto como en un corte de varias casas: una en **su balcón**, otra en **una parada de guagua**, otra en **su cocina**, otra en una azotea; cada una de espaldas o de perfil, **con su teléfono en la mano**. **Hilos finos de luz naranja** salen de los teléfonos y los unen entre sí, cruzando calles y tejados (como los hilos de la portada del capítulo 4); alguno sale del encuadre, hacia otros barrios. Nadie está con nadie: se comercia a distancia. Ni mostrador, ni ventanilla, ni nadie en medio. **Nadie de frente.** Parte de abajo con poco detalle (va el título). | Los hilos entre los teléfonos |
| IMG-007 *(kit)* | Minijuegos 1 y 2 · piezas | **Lámina "vales"**, cenital, fondo transparente: **un vale de papel en blanco**, rectangular, del tamaño de media cuartilla, con el borde recortado a tijera (`vale`; el motor pone el QR y la cifra); **el mismo vale doblado en dos** (`vale-doblado`); **un vale arrugado** (`vale-arrugado`); **un saquito de carbón** de tela, atado (`carbon`); **una cafetera italiana pequeña** (`cafetera`); **un teléfono de vecino** visto desde arriba, pantalla negra vacía (`telefono-vecino`). Misma escala y luz que `pagina` y `telefono-viejo`. Sin letras ni códigos. **Los tres vales los sustituye IMG-009** (9 dic). | Ninguno |
| IMG-008 *(kit común)* | Minijuegos y chats · manos y avatar | **Manos de Mercy y de Rolando** en su gris del kit, con su seña, en las dos posturas que les faltan: **entregando un objeto** y **recibiendo un objeto** (palma arriba, vacía), y **sujetando un teléfono** (pantalla negra). Más **el avatar-seña de Pedrito**: un panel solar como icono plano gris, trazo simple (se ve a 40 dp). Cenitales, antebrazos cortados por el marco. | Ninguno |
| IMG-009 *(kit)* | E1 y minijuegos 1 y 2 · el vale de Marañón | **Nueva** (9 dic; encargo de imagen; espera a ICON-maranon). **Sustituye a los vales de IMG-007** (`vale`, `vale-doblado`, `vale-arrugado`, mismos nombres: el motor no cambia de piezas). Lámina: vale apaisado de papel crema grisáceo impreso en negro y grises, marco de billete antiguo con trama, medallones con la semilla del marañón, la mascota de Marañón con una ficha **en grises** (el vale es una fotocopia en blanco y negro, aunque el icono sea en color, §16.27); tres huecos blancos vacíos (QR, importe y "La Esquina", que pone el motor); doblado y arrugado. Inspirado en los billetes de cashu-brrr, sin copiar nada. Sin letras, números, ₿ ni QR. Hasta que llegue, en `s1-burla/y3` el vale sale en una tarjeta en primer plano (sin `screen`). | Ninguno |
| IMG-010 *(kit)* | Minijuego 3 · "El sobre": objetos | **Nueva** (10 dic; encargo de imagen IMG-010). Lámina cenital, fondo transparente, misma escala, luz y trazo que el kit: **`kit/sobre-cerrado`** (un sobre cerrado), **`kit/sobre-carbon`** (el sobre abierto con el forro negro azulado del papel carbón a la vista), **`kit/papelito`** (un papelito pequeño en blanco) y **`kit/ventanilla-abierta`** (la ventanilla de la caseta abierta vista desde el mostrador, con el hueco oscuro y una caja de madera dentro, sin nadie). Sin letras, números ni sellos con texto. Hasta que llegue: `tarjeta-anuncio`, `sobre` y `caseta`. | Ninguno |
| IMG-011 *(kit)* | Minijuego 3 · "El sobre": manos | **Nueva** (10 dic; encargo de imagen IMG-011). Manos y antebrazos cortados por el marco, en gris, sin seña, nunca una cara: **`kit/hands-banquero-sello`** (la mano del banquero sujetando un sello de goma sin marca: la cifra la pinta el motor), **`kit/hands-anonimo-telefono`** (una mano anónima sujetando un teléfono, pantalla negra: ahí el motor pone la foto del papelito) y **`kit/hands-anonimo-entrega`** (una mano anónima entregando un papelito: el del sello falso). Hasta que llegue: `sello-estrella`, `telefono-vecino` y una mano del kit pasada a gris por el motor. | Ninguno |
| ICON-maranon | App Marañón · icono (y mascota del vale) | **Nuevo** (9 dic; encargo de imagen). **Hecho y colocado** (`app/assets/icons/maranon.webp`). **En color, tal como se generó** (decisión de la persona, 9 de diciembre de 2026, §16.27): la fruta naranja y roja, hoja verde, semilla marrón, gafas de sol, fondo azul muy oscuro. Sin letras ni ₿. (Antes se pedía en gris plateado: sustituido.) | La fruta (es su color natural; no marca Bitcoin) |

**Reutilizadas (sin encargo):** IMG-002 en E5 (el portal de Rolando, otra noche); `01-melting-money/IMG-007` (el umbral del portal) como fondo de la entrega, oscurecido; `04-the-lightning/IMG-004` como portada (encargada en el capítulo 4).

**Del kit, sin encargo:** `hands-jugador-<m|f|n>-*`, `hands-yunior-entrega`, `-recibe` y `-sujeta`, `jaba`, `mesa-noche`, `lampara-mesa`, `telefono-viejo`, `sign-*` de los vecinos.

**No se encargan (lo hace el motor):** la máscara de la linterna y su círculo de luz, la luz de la ventana de Pedrito y la de la lámpara de Rolando, los QR, las cifras de los vales, los montones de fichas de la mesa, las pantallas de Marañón y de los teléfonos de los vecinos, el globo vacío del silencio.

**Prescindibles:** IMG-001 e IMG-005 (y, para la versión mínima de "El sobre", IMG-011: el motor usa placeholders). **Presupuesto:** 4 viñetas (una de ellas fondo de escena) ≈ 600–850 KB, más la lámina y las manos ≈ 120–180 KB. El minijuego de escena queda en unos 250 KB (objetivo del informe de estilo).

## 13. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon:** Yunior, Mercy, Rolando, Yosvany y Pedrito hablan con `system` (nombre delante o `from`).

1. **Línea `network: offline | online`** (sección 8). Lint: alterna (no dos `offline` seguidos); un `await` que necesita datos (instalar, Lightning, `add_mint`, `mint_tokens`, `melt`) después de `offline` sin `online` en medio es error.
2. **App `maranon`** con su bloque arriba del guion: `version: "1.0"`, `mints` (`id`, `name`, `url` en la terminación `.kvola`, `units: [sat]` en este capítulo; el esquema admite también `usd`), y `fallback` para jugar el capítulo suelto (Naranjita 1.3 con 9 800 en Lightning, el cubo lleno, y 0 en la cadena). **Las fichas las fija el guion:** `mint_tokens` lleva la lista (`tokens: [2048, 256, 128, 64, 4]`, desde el 9 de diciembre de 2026, §16.26), igual que los canjes y el vuelto. Lint: cada ficha es potencia de 2 y la lista suma el importe; en `pay_offline`, si no hay subconjunto exacto, el texto *"Puedes dar M"* debe llevar la M correcta (la suma más pequeña que pasa del importe) y el pago debe usar esas fichas; las fichas que se gastan tienen que estar en el teléfono en ese momento.
3. **Acciones nuevas (`await`):** `add_mint: <id>`, `mint_tokens: <importe>` (cargar pagando con Naranjita: necesita `naranjita.version` ≥ "1.3"), `pay_offline: <importe>` (con `tokens` si el guion fija cuáles), `receive_offline: <tokens>` (el vuelto en fichas de Yunior y de Mercy), `scan_voucher: <id>`, `melt: <importe>` (paga una factura de Naranjita pegada a mano; comisión en el guion: `fee: 2`). Lint: `pay_offline` solo tras `offline`; `melt` y `scan_voucher` con canje solo con `online`.
4. **Línea `mint_down: <id>`**: desde ahí, esa mint no responde (sección 7.4). Lint: después de algún `mint_tokens` de esa mint. **El capítulo 5 ya no la usa** (9 de diciembre de 2026); queda en el esquema para capítulos posteriores.
5. **Pantallas de los vecinos:** `show` en una parada (esquema §12.10) dibuja el teléfono de un vecino: con `mint`, su Marañón; con `name`, otra app que no está en el teléfono del jugador (Happy Pay de Rolando, con su logo), y `note`, una línea debajo. Solo para mirar; el motor no las lleva como wallets.
6. **Vales:** objeto `voucher` (`id`, `amount`, `mint`, `spent_by_other: true|false`) que el motor dibuja con su QR: **un token `cashuB…` de formato válido pero falso**, que no se puede canjear en ninguna mint; nunca un token real. Se dibuja en viñetas (`overlays`), en mensajes con foto (`photo`) y en la mesa. El de la foto de Mercy y el de Yunior son el mismo `id`.
7. **Minijuego `type: blackout`** ("La cuadra a oscuras"): `images.background`, `torch` (radio en dp), `lights` (zonas que brillan solas: `id`, rectángulo relativo, color `cream` | `cold`, y si se apagan con `mint_down`), `spots` (`id`, rectángulo relativo, `speaker`, `lines`, y una acción opcional: `pay` con `amount`, `exact: false` para el vuelto, `gives` con un `voucher` o un objeto del kit, `handover`), `required` (los `id` que cierran el minijuego), `goal` (objetos en la jaba), `hints`.
   - **Orden entre paradas** (9 de diciembre de 2026): `after: <id de parada>` y `not_yet: {name, text}` en una parada (Mercy, después de Yunior: *"Trae carbón primero, que el fogón se me apaga."*). Lint: `after` existe y no hace ciclos; con `after`, `not_yet` obligatorio; error si dos paradas obligatorias que pagan pueden ir en otro orden y entonces no cuadra un `give` (esquema §12.10).
8. **Minijuego `type: vouchers`** ("Los vales"): `seats` (vecinos y sus manos), `vouchers`, `steps` (escanear, el canje fallido de otro vecino con sus líneas, una pregunta con opciones, `keep` con `options` y una `correct`, `melt`), `hints`. Lint: una sola opción `correct` en cada pregunta; los `voucher` existen.
9. **Mensaje con globo vacío** (silencio): `silence: true` en una línea de viñeta o minijuego, sin `text`. O se resuelve con *"…"*; # REVISAR si hace falta campo nuevo.
10. **Variables:** `aviso_mercy` (0/1), local del capítulo.
11. **Minijuego 3, "El sobre"** (10 de diciembre de 2026, §17): **vista `view: envelope` de `type: vouchers`** (esquema §12.11.1): `amount`, `images.kit`, `labels` (`paid`, `spent`, `forged`, `finish`), `seats`, pasos `write`, `seal`, `stamp`, `open`, `give`, `redeem` (con `by`, `result`, `photo`, `forged`) y los de siempre (`think`, `say`, `ask`, `finish`). Pendiente en `lint-content` y en el motor.
12. **Nada más.** Instalar, alias, copiar, pegar, factura, `photo`, `handover`, `from`, imágenes de otro capítulo, `inherit`, `hud`, `title_card` ya existen o los trae el capítulo 4 (`create_invoice`, `scan`, `pay_invoice`).

**Notas para el canon (no se añade sin decisión):** glosario: **mint** (femenino, "la mint"; no "casa de moneda"), **ecash** (se explica una vez), **fichas** (preferido en la historia para ecash), **vale** (ficha en papel), **cargar** (preferido para *mint* como acción; en pantalla, Recibir › Lightning), **pasar a tu wallet** (para *melt*; en pantalla, Enviar › Lightning), **stable sats** solo en el manual ("dólares en fichas" en la historia). **Cargar** y **pasar a tu wallet** se añadieron al glosario el 9 de diciembre de 2026 (decisión de la persona, §16.26); **firma a ciegas**, el 10 de diciembre de 2026 (§17). Personaje: Pedrito, solo si llega a hablar fuera del grupo.

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona a ritmo normal; la estimación es de unos 19:01 (referencia; no es un límite) (tres personas, Android de gama baja).
- [ ] La historia solo avanza sola en un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro; la linterna no gasta batería por tiempo.
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue §4.8.

**La burla**
- [ ] Los vecinos se burlan con humor de portal y variantes `m`/`f`/`n`; el jugador no tiene opción de discutir ni gana una discusión.
- [ ] La respuesta es un hecho (Yunior paga con un vale); Yosvany acaba pidiendo las fichas y Rolando, sats suyos; nadie dice "te lo dije", tampoco cuando Rolando pierde.

**Sin datos y Cashu**
- [ ] Sin datos, Naranjita (Lightning), Susurro, TeVeoTodus y Apklisto no funcionan; en Marañón solo funcionan Enviar › Fichas, Recibir › Fichas y Escanear, y guarda lo que recibe sin saber si ya se gastó.
- [ ] Marañón tiene Recibir · Enviar (con Escanear en medio), cada uno con Fichas y Lightning, en el mismo orden que Naranjita; sin botones "Cargar" ni "Pasar a una wallet".
- [ ] Faro no escribe sin datos; sus mensajes llegan juntos al volver.
- [ ] Faro dice con la analogía que la mint guarda los sats y que se confía en ella, antes de cargar.
- [ ] **El sobre** (§17): la firma a ciegas no se nombra antes de que a Mercy no le valga el vale; el jugador pregunta a Faro cómo lo supo la mint, y Faro lo cuenta con el banquero de la caseta (sin cara ni nombre), el sobre forrado de papel carbón y el cuaderno.
- [ ] En "El sobre", el banquero sella por fuera sin abrir; al cobrar, **primero verifica su sello** y **después mira su cuaderno**: Yunior cobra, la foto que trae otro no cobra y el sello falso tampoco; P6 y P7 se responden.
- [ ] Ningún texto dice que cualquiera pueda comprobar el sello a simple vista: lo reconoce el banquero (en Cashu, la mint con su clave, o cualquiera con DLEQ).
- [ ] "El sobre" no toca Marañón ni las fichas del jugador; sin naranja; el secreto y el cuaderno, garabatos ilegibles; la foto y el sello falso se distinguen por la forma, no solo por el color, y todas las piezas llevan etiqueta para el lector de pantalla.
- [ ] El jugador carga fichas pagando con Naranjita, paga sin conexión con un QR y recibe un vale de vuelto.
- [ ] Yunior dice que sin datos no se sabe si las fichas ya se gastaron y que cobra poco y a quien conoce.
- [ ] El vale de Mercy publicado en foto aparece como ya gastado; Yunior se lo repone.
- [ ] Las fichas las fija el guion, son potencias de 2 y cuadran con la tabla de la sección 6; la carga llega como 2 048 + 256 + 128 + 64 + 4; el carbón obliga a dar 2 048 y el café, 512; Yunior explica las potencias de dos y da el vuelto en un vale; Mercy solo se juega después de Yunior.
- [ ] El jugador canjea su vale, deja 500 y pasa 500 a Naranjita a mano (Naranjita › Recibir › Lightning → Copiar → Marañón › Enviar › Lightning → Pegar → Pagar); llegan 498.
- [ ] Ningún QR ni texto lleva un token real; la mint usa la terminación `.kvola` del juego.
- [ ] La mint de Pedrito funciona todo el capítulo; nadie pierde fichas; el jugador acaba con 7 798 en Naranjita y 500 en fichas.
- [ ] Ningún texto de la historia nombra el canal ni el cubo de Naranjita.
- [ ] Happy Pay congela los retiros pase lo que pase; nadie dice por qué, ni con rumores, ni se acusa a ninguna empresa real.
- [ ] El lema de Happy Pay sale en E2, E5 y E6; nadie lo subraya con sorna; Faro contesta con calma.

**Contenido y seguridad**
- [ ] Se explican la primera vez: mint, ecash/fichas, vale, cargar, pasar a tu wallet, firma a ciegas.
- [ ] Ni los dólares de Happy Pay, ni la HappyCoin, ni los "dólares en fichas" (solo en el manual) se presentan como inversión ni como algo seguro; la palabra *shitcoin* no sale en la historia (solo en el manual).
- [ ] Ningún precio de bitcoin ni promesa de ganancias (las de Happy Pay son el error que se aprende).
- [ ] El logo "HP" de Happy Pay no se parece al de la marca de ordenadores HP y no lleva naranja.
- [ ] El naranja solo para lo que es Bitcoin en tu poder (Naranjita, los hilos de la portada); las fichas, los vales y la interfaz de Marañón, no. El icono y la mascota de Marañón van en color (§16.27); en el vale impreso, la mascota sale en grises.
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

- **Capítulo 6 (Timbiriche):** Rolando, con sus dólares congelados en Happy Pay y su HappyCoin a la mitad, quiere sats suyos que no le guarde nadie: comprar entre personas con Mostro. Mayra, en el grupo: *"Mañana te enseño en mi portal."* El jugador llega con **7 798 sats en Lightning, 500 en fichas de La Esquina y nada en la cadena** (sección 6). **Aviso para la spec del capítulo 6:** Rolando ya no perdió "100 dólares en fichas", y Pedrito no cerró.
- **Capítulo 7 (Los Agentes):** mints falsas, vales falsos, "recuperamos tus fichas de La Esquina" (los estafadores leen el grupo, como en el capítulo 3).
- **Pedrito:** sigue con su mint. Puede servir más adelante (la línea `mint_down` queda en el esquema). IMG-004 (su puerta con candado) está hecha y sin uso.
- **Hoja de ruta de Naranjita:** sin versión nueva en este capítulo (sigue la 1.3 del capítulo 4). Marañón 1.0 es aparte.

## 16. Decisiones

**Aprobada por la persona el 9 de diciembre de 2026**, con las recomendaciones del borrador revisado y estas respuestas. Los números son los que citan las demás secciones ("pregunta N").

1. **Guía local:** Yunior, que cobra en fichas en su portal.
2. **La wallet de fichas se llama Marañón** y es una wallet aparte: Naranjita llega hasta Lightning y no hace ecash. Nota: si algún día se habla con los autores de ElCaju, comentárselo (Marañón es casi la traducción de su nombre).
3. **La burla:** Yosvany y Rolando se ríen, el jugador no discute y lo responde un hecho (Yunior paga con un vale). Rolando, que se burla, es también quien más pierde; nadie dice "te lo dije".
4. **La mint desaparece y nadie sabe por qué**, sin rumores.
5. **Rolando no cambia de idea** aunque el jugador le avise.
6. **Pérdidas fijas:** el jugador pierde siempre los 500 del pan.
7. **Cifras:** las de la tabla de la sección 6 y la sección 7.3 (carga 2 500; desde el 9 de diciembre de 2026, §16.26: carbón pagado con 2 048 y vuelto de Yunior en un vale de 500 y 512 + 32 + 4; café pagado con 512 y vuelto de 8 + 4; antes, café con 1 024 y vuelto de Mercy; pasa 500 a Naranjita y llegan 498; pierde 500). Rolando, 100 dólares que paga su hijo desde fuera. **Recalibrado el 9 de diciembre de 2026** con el nuevo final del capítulo 4 (9 800 en Lightning, cubo lleno, 0 en la cadena): las fichas no cambian; la carga cuesta 0 de comisión, el cubo baja a 7 300 y deja el hueco por el que vuelven los 498; el jugador acaba con 7 798 en Lightning.
8. **Dos noches y dos mañanas** de historia.
9. **Paradas de la escena:** Yunior y Mercy obligatorias; Rolando, Pedrito y Yosvany opcionales.
10. **Fichas, vales e icono de Marañón en gris**, nunca en naranja. (**Sustituido en parte por §16.27**: el icono y la mascota van en color; las fichas, los vales y la interfaz siguen sin el naranja de Bitcoin.)
11. **Avatar de Pedrito:** un panel solar (`sign-kiko`).
12. **Sin `questions.yaml`.** ~~Se propone a quien lleve la prueba final una pregunta sobre el riesgo de confiar en una mint.~~ El juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026).
13. **"Fichas"** en la historia, "ecash" una vez (Faro), "token" nunca. Las entradas del glosario (§13) se proponen aparte.
14. **Duración:** 15–16 minutos, con el orden de recorte de §4. (Sustituido el 9 de diciembre de 2026: la duración es solo una referencia y no se recorta nada por tiempo.)
15. **Portada del capítulo 6:** personas solas en lugares distintos, cada una con su teléfono, unidas por hilos naranjas, porque Mostro funciona a distancia (IMG-006).

**Cambios de la persona del 9 de diciembre de 2026** (sustituyen a lo que digan arriba los puntos 3, 4, 6, 7 y 9 donde choquen):

16. **Cashu es el héroe del apagón: pagar sin conexión.** En este capítulo no se nombran el canal ni el cubo de Naranjita: cargar fichas es pagar una factura y pasar fichas es cobrar una. Las cifras internas siguen (sección 6).
17. **La mint de Pedrito no desaparece.** Faro avisa con calma de que la mint guarda los sats y que por eso, poco y por poco tiempo; nadie pierde fichas. El jugador conserva sus 500 del pan: acaba con **7 798 en Naranjita y 500 en fichas** (sustituye a los puntos 4 y 6, y a "pierde 500" del punto 7).
18. **La pérdida la sufre Rolando en Happy Pay**, una plataforma de cambio por internet **inventada** (nombre, lema y logo decididos por la persona: "Paga feliz, paga fácil. No autocustodies, es muy complicado."; logo "HP" chillón que no se parezca al de la marca de ordenadores). Le prometía guardar sus dólares en HappyT, su propio "dólar" (sátira de las monedas estables, que no se nombran ni en la historia ni en el manual), duplicarle la inversión cada mes y su propia moneda, la HappyCoin, "que sube mucho"; entró sin entender nada porque se lo recomendó un primo, y un día congela los retiros. **Crítica clara a los exchanges centralizados, a las monedas inventadas que prometen subir (*shitcoins*, palabra que solo sale en el manual) y a usar plataformas de custodia desde la ignorancia**, sin acusar a ninguna empresa real. Faro lo explica con calma y sin humillar: si otro guarda tu dinero, no es tuyo del todo; Bitcoin no es cualquier moneda de una plataforma; si te prometen ganar, desconfía (eco del capítulo 4). Pedrito ya no ofrece "dólares en fichas" (quitado para no abrir ese tema junto al HappyT; La Esquina solo da fichas en sats).
19. **Batería:** el jugador carga el teléfono en casa de Pedrito (paneles solares) antes de la segunda noche; un pensamiento lo dice (sección 8).
20. **En la cuadra, Yunior primero** (`after: yunior`); Mercy, antes de tiempo: *"Trae carbón primero, que el fogón se me apaga."* (sustituye al "orden libre" de la sección 5.2).
21. **Revisión del capítulo rehecho** (9 de diciembre de 2026) aplicada: Rolando en E1 "Esos no se derriten" (sin colchón); P4 y P5 corregidas; el 0,40 del HappyT lo cuenta el jugador; "la mint no sabe"; Yunior presenta el vale; el transformador del capítulo 4 sin contradecirlo; Pedrito sin "dólares en fichas". **Revisión del guion** anterior también aplicada: "bitcoin" sin plural ("sats"), "Quien lo lleve primero a la mint, cobra", estimación de la comisión al pasar, "Canjeadas" (quitado el 9 de diciembre de 2026: la pantalla dice solo "500 sats canjeados.", §16.26), un solo `network: offline`, zonas de la cuadra sin solaparse, objetivo de E5 oculto en E6.
22. **IMG-004 queda sin uso** (no se borra): la puerta de Pedrito con candado diría que la mint cerró. E5 reutiliza IMG-002 (el portal de Rolando, otra noche: el sitio de la burla). La historia pasa a tener **tres noches** (E5 es la tarde y la noche del tercer día; matiza el punto 8).
23. **Yosvany y el Starlink** (pedido por la persona tras jugarlo; **decidido el 9 de diciembre de 2026**): en la burla de E1, tras *"Sin internet, eso es un adorno."*, Yosvany añade *"Cómprate un Starlink. Ah, no, que aquí está prohibido. ¡La moneda del futuro, jajaja!"* (`s1-burla/l1b`). **Starlink se nombra, como burla** (decisión de la persona, anotada en tone.md): la ironía es que en Cuba casi nunca hay internet y Starlink no está autorizado (y entrar el equipo está prohibido); en boca de Yosvany, "prohibido" vale. Un solo "jajaja" (revisión del mismo día). El juego no lo recomienda ni nadie recoge la idea; Starlink no sale en ninguna imagen ni pantalla. **Duración:** +0:04 en E1; total ≈ 16:02 con todas las paradas opcionales, 2 segundos por encima del máximo, aceptado por la persona (§16.25). (Después, el mismo día: la duración es solo una referencia, sin máximo; §16.26.)
24. **Enviar en lugar de Pagar en Naranjita** (decisión de la persona, 9 de diciembre de 2026; spec 04 §16.40): el aviso *"Sin conexión. Lightning necesita internet para pagar y para cobrar."* de E1 sale al tocar **Enviar** y elegir **Lightning** (`await: try_pay`); en E2, la factura de la mint se paga por Enviar › Lightning › Pegar factura; en E4, Recibir › Lightning. El botón del Resumen sigue siendo **Pagar**.
25. **Duración (decidido por la persona, 9 de diciembre de 2026):** la estimación de 16:02 con todas las paradas opcionales pasa del máximo de 16 por 2 segundos y **se acepta**, como en el capítulo 4 (spec 04 §16.30): no se recorta nada para compensarlo. (Después, el mismo día: la duración es solo una referencia en todos los capítulos y ya no hay orden de recorte.)
26. **Marañón como ElCaju y fichas en potencias de dos** (decidido por la persona el 9 de diciembre de 2026, tras jugarlo; propuesta y revisión del mismo día):
    - **Interfaz (D1):** Marañón con **Recibir · Enviar** (D2: el mismo orden que Naranjita) y Escanear en medio; en cada uno, **Fichas** o **Lightning**. Fuera los botones "Cargar", "Pagar", "Pagar sin conexión" y "Pasar a una wallet"; "cargar" y "pasar a tu wallet" siguen siendo las palabras de la historia y del manual (D6: entran en el glosario). Se mantiene la estimación *"pide 498"* dentro de Enviar › Lightning (D3); el Resumen confirma con **Pagar** (D4); sin Historial en la 1.0 (D5). ElCaju es MIT: se imita la disposición, no el logo ni los recursos (§3).
    - **Fichas (opción B):** la carga llega como la daría ElCaju (2 048 + 256 + 128 + 64 + 4); el carbón se paga con 2 048 y Yunior da de vuelto un vale de 500 y 512 + 32 + 4 (*"que cargué sueltas para el vuelto"*); el café se paga con 512 y Mercy devuelve 8 + 4. Las cifras finales no cambian (7 798 en Naranjita y 500 en fichas); en el capítulo 6 solo cambia la lista de `maranon.fallback`.
    - **Quién explica las potencias de dos (P2):** Yunior, con dos frases en la cuadra; además, la lista *"Tus fichas"* de Marañón y el manual. Faro no.
    - **Marañón sugiere** la ficha que se da sin conexión, con la lista visible (P3); en ElCaju se eligen a mano.
    - **La ficha de 512 sin canjear** (opción a): el jugador paga a Mercy con la ficha que le acaba de dar Yunior. Se mantiene y lo explica el manual (sección 4 y "Lo que el juego simplificó"): en ElCaju quedaría guardada hasta tener datos; si Yunior ya la hubiera gastado, la perdería Mercy.
    - **Regla de Yunior:** *"Por eso, sin datos, normalmente cobro poquito. Y a gente que conozco."* ("normalmente": acaba de aceptar 2 048 sin poder comprobarlos).
    - Mercy ya no compra vales a Yunior (P4: fuera *"Y dos vales de 500 que me vendió Yunior."*); el vale del jugador pasa a ser el del vuelto de Yunior (P5: `vale-mercy` → `vale-vuelto`). En la mesa, la pantalla dice solo *"500 sats canjeados."*: las fichas sueltas se canjean a la vez, sin otro mensaje.
    - **Duración:** +0:12 (≈ 16:14 con todas las paradas opcionales); es una referencia: no se recorta nada por tiempo.
27. **El icono de Marañón, en color** (decisión de la persona, 9 de diciembre de 2026; sustituye en parte a la decisión 10): el icono se queda tal como se generó, ya colocado en `app/assets/icons/maranon.webp` (la fruta naranja y roja, hoja verde, semilla marrón, gafas de sol, fondo azul muy oscuro). **El icono y la mascota van en color.** **La interfaz de Marañón y las fichas siguen sin el naranja de Bitcoin:** el chip de la mint, el saldo y las fichas, en gris. **El vale impreso es una fotocopia en blanco y negro:** la mascota sale en grises (IMG-009).
28. **El sobre con papel carbón** (idea y decisión de la persona, 10 de diciembre de 2026; propuesta, revisión `2026-12-10-revision-cap5-sobre-carbon` y aprobación el mismo día): la mint se explica con **el banquero de la caseta** (*"el banquero"*, sin cara ni nombre), un secreto en un sobre forrado de papel carbón, su sello por fuera y su cuaderno. **Opción B:** chat corto de Faro y **minijuego 3, "El sobre"** (vista `envelope` de `type: vouchers`), con **Yunior cobrando** y la copia como **foto que trae otra persona**; con el **sello falso** (el banquero lo rechaza); al cobrar, el banquero **verifica su sello antes de mirar el cuaderno**. **Va después de que a Mercy no le valga el vale**: la pregunta sale en "Los vales" y se responde tras pasar a Naranjita (`s4-faro`, `s4-sobre`, `s4-faro2`); la privacidad pasa del principio de E4 al final. **"Firma a ciegas"** entra en el glosario. El manual cita a Chaum con su ejemplo de la votación secreta (# REVISAR hasta comprobar el PDF). Duración ≈ 19:01 (+2:47). Detalle en la sección 17.

29. **Dos detalles del barrio** (decididos por la persona, 10 de diciembre de 2026):
    - **E1, `s1-apagon`:** una línea más al final, *"Y a lo lejos, cacerolas."*, sin comentario y sin explicación en el manual. Cuando el juego tenga sonido: cacerolas lejanas, muy bajas, solo en las noches de apagón de este capítulo (E1 y E3). +0:04.
    - **E4, "El sobre":** un cuadrito en la pared de la caseta, detrás del banquero, como en cualquier ventanilla (pieza del kit `cuadrito-pared`). **Es tocable y opcional** (cambio de la persona, 10 de diciembre de 2026): ningún paso lo anuncia y el minijuego no lo espera. Se puede tocar en cualquier paso; si el jugador lo toca, se abre la placa con la frase de José Martí `marti-conocer` (*"Conocer es resolver."*; José Martí, "Nuestra América", 1891) y su firma, y el minijuego sigue en el mismo paso (`hotspots`, esquema §12.11.1). Sin comentario. El manual lo cuenta en "Un guiño en el barrio", con un "si te fijaste". No suma a la duración.
    - **Sin busto de Martí** en este capítulo.

## 17. Cómo funciona la mint: el sobre con papel carbón (decidido el 10 de diciembre de 2026)

> **Decidido el 10 de diciembre de 2026** (§16.28). Idea de la persona: *"Explicar el funcionamiento de la mint y de las firmas ciegas, con ejemplos. Tipo: el banquero recibe un sobre… el sobre adentro tiene un secreto. Él lo firma, la firma pasa al secreto (papel carbón) y firma por una x cantidad de dinero. Luego, cuando ese sobre se reclame, el banquero ve si no se ha reclamado antes; si no, lo marca y devuelve el dinero; si sí, no permite el doble gasto."* Propuesta, revisión (`2026-12-10-revision-cap5-sobre-carbon`, problemas 1 a 15 aplicados) y aprobación el mismo día, con dos cambios de la persona: **"el banquero"** y **la verificación del sello** al cobrar. **Escrito en el guion** (`s4-faro`, `minigames.sobre` / `s4-sobre`, `s4-faro2`); el minijuego está pendiente en el motor (esquema §12.11.1) y en `lint-content`.

### 17.1 Qué se añade y por qué

Antes, el capítulo decía **qué** hace la mint (la caseta, E2) y **que** firma a ciegas (Faro, E4, una frase), pero no **cómo**. Con el sobre, el jugador entiende tres cosas de una vez:

1. **Cómo firma sin ver:** la mint sella por fuera un sobre cerrado; el papel carbón de dentro pasa el sello al secreto.
2. **Cómo comprueba la ficha y evita el doble gasto** (a petición de la persona): al cobrar, la mint **primero verifica su firma**: reconoce que el sello es suyo de verdad y de qué valor (el de 512 solo vale 512); un sello falso o de otra caseta no cobra. **Después** mira su cuaderno de fichas ya cobradas. Si no está, la apunta y paga; si ya está, no paga. (Es el "único cuaderno" que nombra el jugador en la cuadra, §5.2, y lo que le pasa al vale de Mercy, §6.)
3. **Por qué no sabe quién pagó a quién:** cuando **otra persona** (Yunior) le trae el secreto, la mint lo ve **por primera vez**. Selló un sobre cerrado, como muchos con el mismo sello, y no puede saber a quién se lo selló. Lo que protege la firma a ciegas es **la relación entre quien carga y quien cobra cuando son personas distintas**: si cargas y cobras tú, el banquero te ve las dos veces.

Y lo honesto, que el sobre no cambia: **la mint guarda los sats** (si cierra o se va, los papelitos no valen nada) y **ve cuánto sella y cuánto cobra**, de qué valor y cuándo.

**El banquero de la caseta** (decidido por la persona el 10 de diciembre de 2026: se dice **"el banquero"**, no "la caseta"). La mint sigue siendo **la caseta La Esquina** de la analogía de Faro (E2); quien sella y cobra dentro es **el banquero**: *"el banquero de la caseta"* la primera vez en cada bloque y luego *"el banquero"*. **Sin cara ni nombre:** no se dibuja; en el minijuego solo se ve **su mano** con el sello (gris, sin seña). No es un personaje del canon ni habla: sus avisos son texto del motor. No es un banco de TuZona: es quien guarda los sats de la mint.

**Sello en lugar de firma, solo en la metáfora.** En Cashu la mint usa **una clave distinta para cada valor** (1, 2, 4, 8…). Un **sello para cada valor** lo cuenta tal cual y se ve mejor que "una firma por 512". La palabra del canon sigue siendo **"firma a ciegas"**: el sello es su dibujo. (El kit ya tiene `kit/sello-estrella`.)

### 17.2 La explicación, paso a paso (la voz)

1. **Escribes un secreto** en un papelito. Solo tú lo sabes. *(Lo hace tu wallet, sola, al azar: no dice nada de ti.)*
2. **Lo metes en un sobre forrado de papel carbón** y lo cierras.
3. **Llevas el sobre a la caseta y pagas al banquero de la caseta** el valor de la ficha que quieres, por ejemplo 512 sats.
4. **El banquero sella el sobre por fuera, sin abrirlo,** con su sello de 512. Tiene un sello para cada valor: el de 1, el de 2, el de 4… **El papel carbón pasa el sello al papelito.**
5. **Abres el sobre y lo tiras.** Te queda el papelito: **tu secreto con el sello del banquero. Eso es una ficha.** El sello dice cuánto vale.
6. **Pagas dando el papelito.** Por dentro, una ficha es un dato: se puede copiar (por eso el vale es al portador). Y **tú sigues sabiendo el secreto**: hasta que quien lo recibe lo cobra, podrías cobrarlo tú antes. Por eso, sin conexión, quien cobra se fía de quien paga.
7. **Quien lo cobra lo lleva a la caseta.** El banquero lee el secreto y hace dos comprobaciones. **Primero, su sello:** ¿lo puso él, y por cuánto? El de 512 solo vale 512; un sello falso, o de otra caseta, no cobra. Solo el banquero puede comprobarlo, porque solo él tiene su sello (su clave). **Después, su cuaderno:** si esa ficha no está, **la apunta y paga**; si ya está, **no paga**. Así nadie cobra con un sello falso ni gasta dos veces la misma ficha.
8. **El banquero nunca vio el secreto al sellar.** Cuando Yunior se lo trae, no sabe a quién se lo selló.
9. **Pero los sats, los tiene el banquero.** Y sabe cuántos sobres de cada valor sella y cuántos papelitos cobra, y cuándo.

**Canjear, con el sobre** (para el manual; explica por qué la foto del vale deja de valer): al canjear llevas el papelito viejo **y sobres nuevos cerrados**, con secretos nuevos. El banquero apunta el viejo en su cuaderno y sella los nuevos. Desde ese momento, el viejo (y cualquier foto suya) ya no cobra, y los nuevos solo los conoces tú.

### 17.3 Exactitud técnica

**De dónde viene.** La firma a ciegas es de **David Chaum** (*Blind Signatures for Untraceable Payments*, Advances in Cryptology: Proceedings of Crypto 82, Plenum, 1983, págs. 199–203), y él mismo la explicó con **un sobre forrado de papel carbón**, aplicado a **una votación secreta**: quien vota mete su papeleta en el sobre y quien comprueba el censo firma por fuera sin ver el voto. La idea de la persona es la explicación clásica. Comprobado el 10 de diciembre de 2026: la analogía de los sobres con papel carbón y la votación secreta ("an election by secret ballot") están en el artículo (certeza alta); empieza en la pág. 199 (certeza media sobre el corte con la 200). Cashu no usa la firma RSA de Chaum, sino el **intercambio Diffie-Hellman a ciegas de David Wagner (1996)**, que Cashu usa sobre la curva secp256k1, tal como lo describió **Ruben Somsen** (*BDHKE*, NUT-00).

**Correspondencia metáfora ↔ Cashu:**

| En el sobre | En Cashu | NUT |
|---|---|---|
| El secreto del papelito | `secret` (`x`): una cadena al azar que crea la wallet (o que se deriva de la semilla, NUT-13). Para la mint, el punto `Y = hash_to_curve(x)` | 00, 13 |
| El sobre con papel carbón | El factor de cegado `r`: la wallet manda `B_ = Y + r·G` (el *mensaje cegado*). La mint no puede sacar `Y` de `B_` | 00 |
| Un sello para cada valor | Un *keyset*: una clave privada `k` por cada valor (lo habitual, en Nutshell y CDK, son potencias de dos; el protocolo no lo obliga) y su pública `K = k·G`. El valor va a la vista en cada mensaje cegado | 01, 02 |
| Pagar y que sellen el sobre | Cargar: se paga una factura Lightning (cotización, `quote`) y la mint devuelve `C_ = k·B_` (*firma ciega*) | 04 |
| Abrir el sobre y tirarlo | Quitar el cegado: `C = C_ − r·K = k·Y`. La prueba (*proof*) es `{amount, id, secret, C}`: secreto + firma | 00 |
| Pagar con el papelito | Pasar el token (las pruebas), como texto o QR | 00 |
| El banquero lee el secreto y verifica su sello (que es suyo y de ese valor) | La mint toma la clave privada `k` del *keyset* (`id`) y del valor (`amount`) de la prueba y comprueba `k·hash_to_curve(x) == C`. Si el `id` no es de un *keyset* suyo o la cuenta no da, rechaza la prueba: no hay forma de "subir" un 512 a 1 024 sin su clave. Solo lo comprueba la mint (o cualquiera, con la prueba DLEQ) | 00, 02, 03, 12 |
| El cuaderno de fichas cobradas | La mint guarda las pruebas gastadas (con su secreto) y las busca por `Y`; con NUT-07 cualquiera puede preguntar por `Y` si una ficha está `UNSPENT`, `PENDING` o `SPENT`, sin enseñar el secreto | 07 |
| "La apunta y paga" | La mint marca la prueba como gastada y, a cambio, firma fichas nuevas (*swap*) o paga una factura Lightning (*melt*) | 03, 05 |
| Canjear con sobres nuevos | *Swap*: entradas (pruebas viejas) y salidas (mensajes cegados nuevos) en la misma petición | 03 |
| Comprobar el sello sin el banquero | Solo con prueba DLEQ, si la wallet la usa | 12 |

**Lo que se simplifica (y no es mentira):**

1. **No hay sobres ni papel carbón: es matemática.** El "sobre" es un número al azar que tapa el secreto; "abrir el sobre" es quitarlo.
2. **El sello no lo comprueba cualquiera.** En Cashu, la firma solo la puede comprobar la mint con su clave privada (no es una firma pública como la de una transacción). Sin la mint, solo con una prueba DLEQ (NUT-12). En la metáfora el sello se ve a simple vista: en el juego nadie más que el banquero comprueba sellos, así que no choca.
3. **El cuaderno:** el banquero busca en su cuaderno por **una huella del secreto** (`Y`), y así cualquiera puede preguntar si una ficha ya se cobró sin enseñar el secreto (NUT-07). La mint sí guarda la prueba entera, con el secreto, al cobrarla.
4. **"Paga" al cobrar** no es dinero en mano: son fichas nuevas (*swap*) o un pago por Lightning (*melt*). En la historia ya se dice "canjear" y "pasar a tu wallet".
5. **Una ficha, un sobre.** Cargar 2 500 son cinco sobres (2 048 + 256 + 128 + 64 + 4), cada uno con su secreto. La metáfora enseña uno.
6. **"Pagas y te sellan":** de verdad, primero se pide una cotización, se paga la factura y después se mandan los mensajes cegados (NUT-04).
7. **Las potencias de dos** son lo habitual en las mints (Nutshell y CDK las usan), no una regla del protocolo: el *keyset* dice qué valores tiene. Para el juego, potencias de dos (§7.3).
8. **Comisiones por ficha** (NUT-02, `input_fee_ppk`): algunas mints cobran algo por cada papelito que se les entrega; la metáfora no lo cuenta (el manual ya lo dice en su sección 7).

**Privacidad, con precisión.** La mint **sí ve** el valor de cada sobre que sella (porque usa el sello de ese valor), cuándo, la factura que se paga y, si no te proteges, tu conexión. **No ve** el secreto hasta que vuelve. Con muchos sobres del mismo valor, no puede unir uno con otro; con pocos usuarios o valores raros (una ficha de 2 048 en una mint de barrio), puede adivinar (ya está en el manual, §6). Si quien carga y quien cobra son la misma persona, el banquero la ve las dos veces: la firma a ciegas no lo tapa. **El sello marcado:** un banquero tramposo podría usar con una sola persona un sello que no usa con nadie más (un *keyset* propio) y reconocer después sus fichas; las wallets lo evitan usando solo los *keysets* que la mint publica para todos y cuyo id sale de sus claves (NUT-01, NUT-02). Nada de esto contradice a Faro en E4 (*"la mint no sabe que eran tuyas"*).

### 17.4 Dónde va

**Quién lo explica: Faro**, que en el capítulo enseña la mint (la caseta, E2); Yunior es práctico y "sin teoría" (§3). **Cuándo: después de que a Mercy no le valga el vale** (con la aprobación de la persona): en "Los vales", tras P3, el jugador piensa *"¿Y cómo supo la mint que ya se había cobrado?"*; al terminar de pasar 500 a Naranjita, se lo pregunta a Faro. Así la firma a ciegas no se nombra antes (Faro no destripa el vale) y el sobre responde a una pregunta que el jugador ya tiene. La privacidad (*"la mint las firma a ciegas…"*), que antes iba al principio de E4, pasa al final, tras el minijuego (§4.4, pasos 4 y 10).

**Flujo de E4:** `s4-datos` (Faro, sin la privacidad) → `s4-vales` (minijuego 2, con el pensamiento nuevo) → `s4-pasar` (pasar a Naranjita; al final, *"Se lo pregunto a Faro."* y el objetivo) → **`s4-faro`** (Susurro: el banquero, el sobre, el cuaderno; *"Imagínatelo."*) → **`s4-sobre`** (minijuego 3) → **`s4-faro2`** (`app: susurro`, sin pantalla de bloqueo: la firma a ciegas) → `s5-happypay`. Textos en §4.4.

**No se hizo:** contarlo solo por chat (opción A) o solo en el manual (opción C); ponerlo en E2, antes de usar las fichas.

### 17.5 Minijuego 3: "El sobre"

**Qué enseña:** que el banquero sella sin ver el secreto; que la ficha es el secreto con el sello; que al cobrar el banquero **primero verifica su sello** (un sello falso no cobra) y **después mira su cuaderno** (la segunda vez no paga: doble gasto); que por eso, cuando otro cobra tu ficha, no sabe que era tuya; y que los sats siguen con el banquero.

**Cómo entra en la historia (inmersión).** Faro no está en el portal: escribe por Susurro. El jugador **se lo imagina** tras *"Imagínatelo."* (como en el capítulo 4 recuerda su patio mientras habla Tomás). Las voces son **pensamientos del jugador**, los avisos del banquero (texto del motor, `labels`) y los globos de Yunior.

**Plano "mesa", cenital.** Arriba, **la ventanilla de la caseta**, abierta, con el mostrador; dentro, **la mano del banquero** con el sello (solo la mano, gris, sin seña; nunca su cara) y su **cuaderno abierto**. Abajo, las manos del jugador según su género; a un lado, las de Yunior con su seña. Fondo: `kit/mesa-noche` aclarada. **Sin naranja** (§16.10). El papel carbón, negro azulado. El secreto y las líneas del cuaderno, **garabatos ilegibles** del motor; la cifra del sello (*"512"*), del motor. No toca Marañón ni las fichas del jugador.

| # | Paso (`steps`) | Qué hace el jugador | Qué pasa (textos de pantalla) |
|---|---|---|---|
| 1 | `think` | — | *"A ver si lo entiendo. Un papelito, un sobre con papel carbón y el banquero de la caseta."* |
| 2 | `write` | Toca el papelito | Las manos escriben; garabato. *"Mi secreto. Al azar: en el teléfono, lo hace la wallet sola."* |
| 3 | `seal` | Arrastra el papelito al sobre abierto (se ve el forro negro del papel carbón) | El sobre se cierra. *"Cerrado. Por dentro, el papel carbón."* |
| 4 | `stamp` | Arrastra el sobre a la ventanilla | *"512 sats"* entra con el sobre; la mano del banquero baja el sello: marca *"512"* por fuera. *"Pido una ficha de 512. Y se la pago al banquero."* |
| 5 | `ask` (P6) | Elige | *"¿Ha visto el banquero mi secreto?"* · **No: selló el sobre cerrado.** ✔ · Sí: para sellar hay que leer. Fallo: *"El sobre estaba cerrado. Lo selló por fuera, sin leer nada."* |
| 6 | `open` | Toca el sobre | Se rasga: el papelito con el garabato **y el sello de 512 en gris carbón**; el sobre se arruga y se aparta. *"El sello pasó por el papel carbón. Mi secreto, sellado: una ficha de 512."* · *"El sobre ya no hace falta."* |
| 7 | `give` | Arrastra el papelito a las manos de Yunior | *"Yunior: Gracias. Voy a cobrarlo a la caseta."* |
| 8 | `redeem` (Yunior, `paid`) | Toca el papelito | Las manos de Yunior lo llevan a la ventanilla. **El banquero superpone su sello al del papelito: coinciden.** Después, el cuaderno: no está; apunta una línea. Aviso: *"Sello del banquero: 512. No estaba en el cuaderno. Pagado: 512 sats."* · *"Primero, que el sello es suyo. Luego, el cuaderno. La apunta y le paga."* |
| 9 | `redeem` (otro, foto, `spent`) | Toca la foto | Una **mano anónima** (gris, sin seña) trae **una foto del papelito** en un teléfono. Sello: coincide. Cuaderno: ya está (la línea se marca). Aviso: *"Ya está en el cuaderno. Ya se cobró."* · *"Como la foto del vale de Mercy: al segundo, no le vale."* |
| 10 | `redeem` (otro, sello falso, `forged`) | Toca el papelito | Otra mano anónima trae **un papelito con un sello dibujado a mano** (torcido, borde irregular, un *"1 024"* mal hecho). **No coincide**; el banquero no abre el cuaderno. Aviso: *"Este sello no es del banquero. No se cobra."* · *"Sin su sello de verdad, no vale. Y ese sello solo lo tiene el banquero."* |
| 11 | `ask` (P7) | Elige | El cuaderno, lleno de líneas con el mismo sello de 512. *"¿Sabe el banquero que el papelito que trajo Yunior lo sellé yo?"* · **No: selló un sobre cerrado, como muchos.** ✔ · Sí: el sello lleva mi nombre. Fallo: *"El sello no lleva nombre, y el secreto es al azar: no dice nada de mí. Lo vio por primera vez cuando lo trajo Yunior."* |
| 12 | `think` ×2, `finish` | Toca Terminar | La ventanilla abierta y, dentro, la caja de madera. *"No sabe que era mío. Pero sabe cuántos de 512 selló, y cuándo."* · *"Y los sats, los tiene el banquero."* |

**El cuadrito de la pared** (§16.29): en la pared de la caseta, detrás del banquero, un cuadrito que se puede tocar en cualquier paso. Abre la placa con `marti-conocer` y el minijuego sigue en el mismo paso. Ningún paso lo menciona.

Las opciones van en orden variable (§9); con un fallo se vuelve a elegir. **Pistas:** *"Toca el papelito para escribir tu secreto."* · *"Arrastra el papelito al sobre."* · *"Lleva el sobre a la ventanilla."* · *"Piensa en el sobre cerrado."* · *"Toca el sobre para abrirlo."* · *"Dale el papelito a Yunior."* · *"Toca lo que llevan a la ventanilla."* · *"Toca Terminar."*

**Accesibilidad:** cada arrastre, también con dos toques (pieza y destino). **La foto y el sello falso no se distinguen solo por el color:** la foto va dentro de un teléfono (marco, esquinas redondeadas, sello cortado por el borde); el sello falso, con borde irregular y torcido; contraste suficiente sobre la mesa. Etiquetas para el lector de pantalla (`Semantics`): *"Papelito con tu secreto"*, *"Sobre cerrado"*, *"Sobre sellado: 512"*, *"Ventanilla de la caseta"*, *"Cuaderno del banquero"*, *"Foto del papelito"*, *"Papelito con un sello falso"*. Con animaciones reducidas, el sello y el rasgado son cortes.

**Duración:** ≈ 2:00 (1:30 de base, +0:15 con Yunior, +0:15 con el sello falso; el cuadrito de la pared, tocable en cualquier paso, §16.29, no cuenta). **Versión mínima viable:** toques en lugar de arrastres, sin la animación del sello y sin el paso 10.

### 17.6 Objetivos, glosario y preguntas

- **Objetivo de aprendizaje 6** ampliado en §2. **Objetivos visibles** en §4.8: *"Pregúntale a Faro por el vale de Mercy"* (al final de `s4-pasar`), que se oculta con *"Imagínatelo."*.
- **Glosario:** **firma a ciegas** añadida a `content/canon/glossary.yaml` el 10 de diciembre de 2026 (`avoid: [blind signature]`; definición: *"La forma en que la mint firma tus fichas sin verlas, como quien sella por fuera un sobre cerrado forrado de papel carbón. Por eso, cuando otro las cobra, no sabe que eran tuyas."*; `learned_in: s4-faro2`). **Secreto** y **banquero** no son términos del glosario: viven dentro de la metáfora.
- **Preguntas en la historia:** P6 y P7 (§9), dentro del minijuego.
- ~~**Para quien lleve la prueba final**~~ (el juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026); se quedan como ideas para un taller o un repaso, sin uso en el juego):
  1. *"Una mint te firma las fichas "a ciegas". ¿Qué quiere decir?"* · **Que las firma sin ver cuáles son, y por eso, cuando otro las cobra, no sabe que eran tuyas** ✔ · Que firma sin comprobar si pagaste · Que nadie sabe quién lleva la mint.
  2. *"Alguien lleva a la mint una ficha que ya se cobró. ¿Qué pasa?"* · **La mint mira su lista de fichas cobradas, la encuentra y no paga** ✔ · La mint paga otra vez · La mint paga la mitad.
  3. *"Alguien lleva a la mint una ficha con una firma que la mint no hizo. ¿Qué pasa?"* · **La mint comprueba su firma, ve que no es suya y no paga** ✔ · La mint paga, porque la ficha tiene una firma · La mint paga si nadie la cobró antes.

### 17.7 Motor e imágenes

- **Motor:** **vista `view: envelope` de `type: vouchers`** (recomendación de la revisión), documentada en el esquema §12.11.1, con el bloque `minigames.sobre` del guion. Mecánica: arrastrar con alternativa de dos toques; el sello que baja; la marca que aparece en el papelito al abrir; al cobrar, el sello del banquero superpuesto al del papelito (coincide o no) y después el cuaderno (pasa página, apunta o marca); la foto en un teléfono; el sello falso dibujado por el motor; garabatos ilegibles; `Semantics`. Pendiente en `lint-content` (reglas en §12.11.1). `s4-faro2` es `app: susurro` (vuelve al chat sin pantalla de bloqueo).
- **Imágenes:** dos encargos de imagen (§12). **IMG-010** (objetos): `kit/sobre-cerrado`, `kit/sobre-carbon`, `kit/papelito` y `kit/ventanilla-abierta`. **IMG-011** (manos): `kit/hands-banquero-sello`, `kit/hands-anonimo-telefono` y `kit/hands-anonimo-entrega`. **Placeholders hasta que lleguen** (en `minigames.sobre.images.kit`, con un comentario de la pieza que los sustituye): `tarjeta-anuncio` → `papelito`; `sobre` → `sobre-cerrado` y `sobre-carbon`; `sello-estrella` → `hands-banquero-sello` (la estrella se ve; aceptable como placeholder); `caseta` → `ventanilla-abierta`; `telefono-vecino` → `hands-anonimo-telefono`; `cuaderno-abierto` se queda. Las manos del jugador (`escribe`, `tira`, `ofrece`) y las de Yunior (`recibe`, `sujeta`) ya están en el kit; la mano anónima que trae el sello falso, hasta `hands-anonimo-entrega`, es una mano del kit pasada a gris por el motor.

### 17.8 Manual

`content/chapters/05-the-blackout/student-manual.md`, sección 6 ("Lo que sabe la mint"): "Cómo firma sin mirar: el sobre con papel carbón" (el banquero, el sello y su verificación, el cuaderno, la privacidad cuando cobra otro, canjear con sobres nuevos y "Cómo es de verdad", con Chaum y su votación secreta, Wagner y Somsen; fuente comprobada el 10 de diciembre de 2026), una línea en "Lo que sí ve la mint", el punto 6 de "Qué aprendiste", la actividad 6 de "Compruébalo tú" (sobres de verdad), la pregunta 6 de repaso y la entrada del glosario del capítulo.

### 17.9 Duración

E4 pasa de 3:01 a **5:48**: −0:14 (la privacidad sale de `s4-datos`), +0:04 (pensamiento en "Los vales"), +0:07 (final de `s4-pasar`), +0:30 (`s4-faro`), +2:00 (minijuego), +0:20 (`s4-faro2`). **Total ≈ 19:01** con todas las paradas opcionales (≈ 18:22 sin ellas). Con la línea de E1 (§16.29, 10 de diciembre de 2026), el total es **≈ 19:05** (≈ 18:26 sin ellas); el cuadrito de "El sobre" es opcional y no cuenta. Es una referencia (§16.25): no se recorta nada.
