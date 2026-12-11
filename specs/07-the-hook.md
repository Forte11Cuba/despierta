# Spec del capítulo 7: "Anzuelo"

> **BORRADOR, segunda versión del 9 de diciembre de 2026. No aprobado.** La primera versión ("Los Agentes", `specs/07-the-agents.md`) pasó por revisión el mismo día. Esta versión aplica la revisión y las decisiones de la persona de ese día: el título **"El anzuelo"**, **sin etiqueta en pantalla** para los Agentes, la **tía falsa dirigida**, comprobar **por llamada**, el **PIN rellenado con toques** que se pide al empezar cada capítulo, que **la duración no importa por ahora** y un **navegador propio del juego** (aprobado el mismo día; sustituye a la ficha de Apklisto como sitio de quien hizo la app). Las preguntas decididas están en la sección 16.1; la persona refinará el capítulo más adelante, así que sigue siendo borrador.
>
> **Añadido el 10 de diciembre de 2026 (idea de la persona):** la **dirección Lightning**. ~~Tía Carmen, al reponer los sats de la abuela, pide al jugador su dirección Lightning en E2, y llega Naranjita 1.4.~~ **Cambiado el mismo día (decisión de la persona): la reposición, la 1.4 y crear la dirección pasan al final del capítulo 6** (spec 06, E6b y sección 7.12). Este capítulo empieza con **9 293 / 507** y **Naranjita 1.4** instalada, con la dirección ya creada. Se queda aquí el detalle de anzuelo de E4: el falso soporte pide pagar a una dirección Lightning de un dominio parecido (sección 4.4), y el jugador lo reconoce con lo aprendido en el capítulo 6. Todos los dominios usan la terminación **`.kvola`**, decidida el 10 de diciembre de 2026 (sección 16.4). También del 10 de diciembre: lo que repone Tía Carmen queda decidido (lo que el jugador bloqueó en la venta, sección 10.1).
>
> **Al día el 10 de diciembre de 2026 (tarde), al escribir el guion borrador:** el navegador se llama **Balsa** (decisión de la persona); lo abierto en la sección 16.2 se cierra con la recomendación de la propia spec, como **decidido por defecto, la persona puede cambiarlo** (entre otros: Faro solo en E1 y E7 sin Faro, con Pedrito y Rolando); los campos del esquema quedan como los escribió el guion (sección 13); y, como el capítulo 9 ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026), las referencias a la pregunta 7 del diagnóstico se quitan. El capítulo 6 se titula "Timbiriche"; QueHay no existe (la mensajería de todos es TeVeoTodus); todos los dominios en `.kvola`; diálogos sin raya cuando va el nombre delante; sin comillas angulares; los mensajes de un chat a la vista llegan solos; nada depende de que la barra de estado lleve la tasa.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/07-the-hook/script.yaml`) existe como **borrador del 10 de diciembre de 2026**, escrito a partir de esta spec para jugarlo y corregirlo después. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 6; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Lo que se hereda del capítulo 6** (spec y guion aprobados, 9 de diciembre de 2026; con el cambio del 10 de diciembre, pendiente de aprobar en la spec 06): **Naranjita 1.4** con su canal de 9 800 (**9 293** de tu lado y **507** de hueco en cualquier mes: Tía Carmen repuso lo que el jugador bloqueó en la venta) y **su dirección Lightning** (`{ln_address}`, con su nombre o un apodo, la que le pegó a Tía Carmen), 0 en la cadena, 500 sats en fichas de La Esquina en Marañón y Mostrón 1.0 instalada. TuZona funciona, lenta, y su lista de pagos se llama **Historial**. Las tarjetas son ficticias, `0000 0000 0000` + cuatro cifras distintas por persona (la del jugador, `…4821`), y no pasan Luhn; los móviles tienen 8 cifras y empiezan por `00`. **sijú-amable y zunzún-sereno** (los alias de Mostrón; sección 7.11 de la spec 06; alias sin guiños a personas reales) tienen la tarjeta del jugador, porque se la pasó por el chat para cobrar; **el móvil, no**: en el capítulo 6 el móvil a confirmar es opcional y el jugador no lo da (decidido el 9 de diciembre de 2026). En el Historial, los ingresos no llevan el nombre de quien paga; el nombre solo sale en la captura de un comprobante. Los bancos son Banco Único (el del jugador), Banco Unido y Banco Unánime (nombres provisionales). **Tía Carmen** (la que vive fuera, chat *Tía Carmen*) pidió vender sats por 2 500 pesos para la abuela y **se los repuso esa misma tarde a su dirección Lightning** (spec 06, E6b); esa noche **Tía Marta** (la que vive en el barrio) presumió en el *Grupo del barrio*: *"Mi sobrino {nombre} vendió sats y la abuela ya tiene sus pesos. ¡Ya sabe de eso! Qué orgullo."* (`m`; `f`: *"Mi sobrina…"*; `n`: *"Orgullo de tía: {nombre} vendió sats y la abuela ya tiene sus pesos. ¡Ya sabe de eso!"*) (guion del capítulo 6, `s7-noche/t1`). Decisiones del capítulo 6 que llegan aquí: la vista **"Comparar"** (decisión 19), el **falso soporte** durante una disputa y qué significa que los Agentes estén **"marcados"** (decisión 12), ya decidido (sección 3).

## 1. Resumen

El capítulo 6 cerró con Mayra (Faro ya no aparece en el capítulo 6; decisión de la persona, 9 de diciembre de 2026): *"En Mostrón, el tramposo de hoy vuelve mañana con otro nombre. Y no es el único."* (cambiado el 9 de diciembre de 2026; tras la segunda partida del capítulo 6, **Mayra es una usuaria más de Mostrón**: no lleva el nodo ni fue el árbitro; antes: Mayra fue el árbitro de la disputa, porque el nodo era suyo (entonces se llamaba La Plaza; hoy Timbiriche, y Mayra solo lo usa), y fuera de Mostrón no habla de ella) · *"Para engañarte no necesitan romper nada. Les basta con que tengas prisa."* Ese mañana es este capítulo: **un día entero de anzuelos**. Cada uno usa una trampa distinta, y el jugador aprende a hacerse siempre la misma pregunta: **¿quién me escribe, y cómo lo sé?**

1. **"Me equivoqué de tarjeta."** A las 7:50 llega un SMS: *"TuZona: ha recibido una transferencia de {cup} CUP."* Enseguida, por TeVeoTodus, una tal **Daylin**: le transfirió esa cifra por error, le manda el comprobante y le pide que se la devuelva, *"que la farmacia cierra a las nueve"*. Es justo lo que el jugador cobró ayer por los sats de la abuela. Con la vista **Comparar** (minijuego 1, ronda 1) el jugador toca en el comprobante **la tarjeta que no es la suya, la hora que todavía no ha llegado y el número de operación que no está en su banco**. Hoy no entró nada en su Historial. Y esa tarjeta, casi la suya, ya la había visto: **en el comprobante de Sijú**. Se lo cuenta a Faro: su tarjeta la tenían quienes le compraron ayer, porque se la pasó por el chat para cobrar; su número sale en el *Grupo del barrio* de TeVeoTodus, donde Tía Marta presumió ayer de que había vendido sats. **Vender sin dar tu nombre no es vender sin dar datos.**
2. **"Soy tu tía."** A media mañana, un número nuevo con la foto de **Tía Marta**: se le cayó el teléfono al agua, y *"tú que ya sabes de sats"*, que le mande 3 000 ya, *"y por el número viejo no me escribas ni me llames"* (ronda 2). No es un mensaje a ciegas: **la foto es la de su perfil en el grupo del barrio, y lo de los sats lo contó ella misma ayer en el grupo**. El jugador **la llama al número de siempre**. Ella no ha cambiado de número: *"Estoy en la cola del pan."* Avisa a la familia, y enseguida escribe **Tía Carmen**, la de fuera, por su chat de siempre: ella sigue en su número. El jugador recuerda que ayer la tía de verdad le pidió **su dirección Lightning**, algo que solo sirve para pagarle. La falsa pide lo contrario: que le paguen a ella.
3. **El grupo.** Yosvany enseña en el grupo del barrio **una captura con su saldo**. Rolando cuenta que tiene **una disputa abierta** en Mostrón: esa mañana compró otra vez, quien vende no le libera y él **abrió una disputa** dentro de la app. Tía Marta avisa de que alguien escribe con su foto. Y un número que **acaba de entrar con el enlace de invitación del grupo**, con el icono de Naranjita, publica: *"Naranjita regala 10 000 sats. Verifica tu wallet aquí. Solo hoy."* Yosvany pregunta si es verdad (ronda 3). Si el jugador entra, se abre **Balsa** con **una web con la naranja de Naranjita, igualita, y hasta con candado**, que pide las 12 palabras. La delatan la dirección y que pida las palabras. Avisa en el grupo.
4. **"Somos el soporte de Mostrón."** Rolando le reenvía unos mensajes: un "soporte de Mostrón" con el icono copiado ha visto su disputa y le pide **una fianza de 2 000 sats** a una dirección Lightning que dice *mostron* pero es de otro dominio (*mostron-ayuda*) para que el árbitro le libere los sats, *"en 30 minutos"* (ronda 4). El jugador abre **su propio Mostrón**, que lo dice claro: solo el árbitro de ese chat resuelve la disputa, y cualquiera que escriba sobre ella por fuera no es de Mostrón. Rolando no paga.
5. **El taller de Pedrito** (guía local). Por la tarde, en casa de Pedrito, el de los paneles solares, Yosvany trae **un Mostrón que le pasó un muchacho de la parada** para no gastar datos, y se lo pasa al jugador **por Bluetooth**. En el minijuego 2, **"El sello"**, el jugador lo comprueba **antes de instalar**: de dónde viene y **su sello comparado entero con el que publica el Equipo Mostrón en su web**, que abre en **Balsa** mirando antes **la dirección entera** (el sello es el del capítulo 2). No es el mismo: lo borra. Después, Pedrito le enseña en su **teléfono de pruebas** lo que esa copia pide al abrirla: **leer los SMS y controlar la pantalla**. Pedrito, sobre la captura de Yosvany: *"Ese nombre es lo único honesto que tiene esa app."* Y le pide al jugador que ponga **bloqueo de pantalla**.
6. **La tarde.** Rolando: el árbitro de verdad le dio la razón, por dentro de Mostrón. Yosvany borra la captura.
7. **Lo ordenan Pedrito y Rolando, y cierre** (sin Faro: decidido por defecto, sección 16.2, punto 7). Pedrito pregunta por Susurro y Rolando por TeVeoTodus; el jugador explica. Ninguno rompió nada; todos tenían prisa, se hacían pasar por alguien y pedían algo. El jugador: *"Menos datos, menos anzuelos."* Gancho del capítulo 8: Rolando quiere algo más fuerte que el teléfono para guardar lo suyo, y Pedrito está armando *"una cajita"*.

**Duración:** el objetivo era 16 minutos, con techo 17. Contada paso a paso, **≈ 18:23** (sección 4.0; +0:05 el 10 de diciembre de 2026 por la letra de más del minijuego 2; recontado el 10 de diciembre de 2026 con el guion borrador y E7 sin Faro; antes ≈ 17:27 y, con la dirección Lightning aquí, ≈ 20:10; el cuadrito de E5 es tocable y opcional y no cuenta, sección 16.5). **La persona decidió (9 de diciembre de 2026) que la duración es solo una referencia, en todos los capítulos:** se cuenta con honestidad, pero no hay máximo y no se recorta nada por ella.

**El mes se hereda** (`salto`). Solo cambian el indicador y **los pesos de Daylin**, que son los de la venta del capítulo 6 en ese mes (sección 10).

**Regla de ritmo:** la del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro. Los Agentes **meten prisa con palabras** ("en 30 minutos", "solo hoy"), pero **ninguna pantalla muestra una cuenta atrás**: la prisa es suya, no del juego. Las únicas esperas son de interfaz (≤ 1 s).

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. Las estafas son de verdad dentro de la historia. **Los Agentes no llevan ninguna etiqueta de juego en pantalla.** Cómo se distinguen está en la sección 3 (decidido).

**Faro solo sabe lo que el jugador le cuenta.** No sabe nada de Daylin, de la tía falsa, del grupo ni de Rolando hasta que se lo cuentan. **Tampoco sabe nada del capítulo 6** (Mostrón, Mayra, Sijú): allí Faro no aparece y el jugador no le escribió (9 de diciembre de 2026). En E1 el jugador se lo explica en una frase. **Faro sale solo en E1** (decidido por defecto, sección 16.2, punto 7).

**No hay derrota ni pérdida** (decidido). Cada trampa tiene una opción que la tienta, y un pensamiento frena al jugador antes de perder nada, como con Sijú en el capítulo 6.

**Lo que no se repite:** Naranjita Max (capítulo 1), el falso soporte que pide la palabra 3 (capítulo 3), la mint y la custodia (capítulo 5) y Sijú (capítulo 6) solo se **recuerdan**. Cada ronda sube un escalón: el anzuelo ya sabe cosas de ti, la web lleva el icono de verdad, el soporte usa las palabras correctas y la app falsa tiene el mismo nombre, el mismo icono y la misma versión.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *detectar estafas comunes y proteger tu privacidad.*

Al terminar el capítulo, el jugador:

1. **Reconoce los anzuelos:** **prisa**, alguien que **se hace pasar** por otro (el banco, el soporte, la familia), que te **pide pagar, devolver o tus palabras**, que te manda un **enlace o un archivo**, que **promete regalar o ganar**, que te **aparta del camino para comprobar** ("por el número viejo no me escribas", "por aquí, no por la app"), que **sabe cosas que contaste** y **datos que no cuadran**. *Se comprueba:* rondas 1 a 4 del minijuego 1 y P2.
2. **Comprueba por su propio camino**, nunca preguntando al mismo que le escribe: abre él su banco, su wallet o su app, o **llama al número de siempre** (o pregunta a otro familiar). *Se comprueba:* rondas 1, 2 y 4; P3.
3. **Sabe que un comprobante o un SMS no son un pago, y los compara:** la tarjeta, la hora y el número de operación. El remitente de un SMS también se puede falsificar. Y, aunque todo cuadrara, **solo vale lo que ve en su Historial**. *Se comprueba:* ronda 1 (Comparar).
4. **Sabe quién resuelve una disputa:** solo el árbitro, dentro de la app. No cobra, no pide las palabras y no escribe por fuera; **cualquier otra persona que te escriba sobre la disputa puede ser un impostor**, aunque sepa detalles. *Se comprueba:* ronda 4.
5. **No escribe las 12 palabras en ninguna web**, aunque lleve el icono de su wallet: las palabras solo se escriben dentro de la propia wallet, para recuperarla. *Se comprueba:* ronda 3.
6. **Mira la dirección entera de una web antes que nada**, y sabe que **el candado solo dice que la conexión va cifrada**, no que la web sea de fiar. *Se comprueba:* minijuego 2 (paso 5); en la ronda 3, si entra en la web falsa.
7. **Comprueba una app que le pasan de mano en mano, antes de instalarla:** de dónde viene, quién la publica y **su sello comparado entero con el que publica quien la hizo, en su web**. El aviso del teléfono sobre "apps desconocidas" no dice que la app sea mala: dice que **lo compruebe él**. Y sabe que, si una app de sats le pide **leer los SMS o controlar la pantalla** al abrirla, se le dice que no y se borra. *Se comprueba:* minijuego 2.
8. **Protege su privacidad:** lo que da (tarjeta, móvil) y lo que publica (saldo, capturas, sus problemas, su familia) es lo que usan para pescarlo. Sin KYC no es lo mismo que anónimo. Hay apps que lo ven todo. *Se comprueba:* P1, P4; lo ve con la tía, Yosvany y Rolando.
9. **Pone un cerrojo básico:** bloqueo de pantalla con PIN. *Se comprueba:* E5.
10. **Lee una dirección Lightning antes de fiarse de ella** (la dirección Lightning se aprende en el capítulo 6, E6b, 10 de diciembre de 2026): **lo que va después de la @ es el servidor**, no la persona; el nombre de antes de la @ lo elige cada uno, un nombre igual en otro servidor es otra persona, y hay dominios que se parecen. Una dirección que dice *mostron* no es de Mostrón. *Se comprueba:* ronda 4 (la dirección del falso soporte).

**Fuera del alcance** (solo el manual, o más adelante): crear y cobrar a una dirección Lightning (capítulo 6); cómo funciona por dentro (LNURL-pay) y las direcciones con ₿ delante (BIP-353), en el manual del capítulo 6; pagar a una dirección Lightning (Naranjita 1.4 lo trae, pero el capítulo no lo usa: sección 16.2, punto 9); facturas falsas y comprobar el importe antes de pagar (gancho del capítulo 4: una línea en el manual); mints falsas y vales falsos (gancho del capítulo 5: manual); apps de control remoto y llamadas del "técnico" (manual); cambiar la SIM de alguien para quedarse con sus SMS (manual, `# REVISAR` si se da en Cuba); la semilla con premio que te regalan (**estafa del cebo**, capítulo 9); hardware wallets (capítulo 8); passphrase. **El juego no da precio de bitcoin** ni dice que vaya a subir.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 7 |
|---|---|
| `player` | Respuestas en los chats y la llamada, y pensamientos (`thought: true`). Nunca se dibuja. |
| `guide` | **Faro**, en Susurro: solo E1 (decidido por defecto, sección 16.2, punto 7). |
| `agent` | Los Agentes, cada uno con su `from`: **Daylin** (E1), **la tía falsa** (E2), **Regalos Naranjita** (E3) y **Soporte Mostrón** (E4, en mensajes reenviados). El "muchacho de la parada" del minijuego 2 no habla. |
| `system` | Narración de viñetas, avisos y voces con su nombre delante, sin raya (*"Pedrito: …"*). Con `from`, los vecinos y la familia en TeVeoTodus (Tía Carmen por su chat; Tía Marta en el grupo; Rolando en E4, E6 y E7) y Pedrito en Susurro (E7); con `call`, Tía Marta en la llamada. En el minijuego 2, Pedrito habla en globos con su seña (`say`, sin nombre delante). |

**Cómo se distinguen los Agentes** (decidido el 9 de diciembre de 2026; ya está en `tone.md` y `characters.yaml`):
- **En el guion**, siempre `speaker: agent` con su `from`. Así los distingue quien escribe, revisa y programa.
- **Nada de lo que escriben existe fuera del juego:** sus números empiezan por `00`, sus tarjetas son `0000…0000` y sus enlaces y sus direcciones Lightning acaban en **`.kvola`**, la terminación inventada del juego (sección 16.4), que fuera del juego no existe. Nadie que lo copie en un teléfono de verdad llega a ninguna parte.
- **El manual del alumno** los presenta como personajes inventados.
- **Dentro de la historia no llevan etiqueta de juego** (inmersión). **Los marca el jugador**: cuando reconoce el engaño en una ronda, su avatar queda con **un anzuelo pequeño** (motor) en la lista de chats. Así, al final del día, se ven todos marcados.

**Los Agentes** (nunca se dibujan; avatar del motor salvo donde se dice):

| `from` | Ronda | Por dónde | Qué hace | Avatar |
|---|---|---|---|---|
| **Daylin** | 1 (E1) | SMS y TeVeoTodus, número `00051734` | "Transferencia por error": SMS falso, comprobante falso con la tarjeta "casi tuya" del comprobante de Sijú, historia triste y prisa. Si el jugador no devuelve nada, amenaza. Puede ser Sijú; **nadie lo confirma** (decidido). | Genérico |
| **Tía Marta** (número nuevo) | 2 (E2) | TeVeoTodus, `00058129` | "Cambié de número", **dirigido**: sacó la foto de Tía Marta de su perfil en el grupo del barrio, y el parentesco y lo de los sats, de lo que ella contó ayer en el grupo (sección 4.3). Pide 3 000 sats con prisa y que no la llamen al número viejo. | Una copia de la foto de Tía Marta (motor: el mismo avatar, con otro número debajo) |
| **Regalos Naranjita** | 3 (E3) | Grupo del barrio, `00063310`; entra con el enlace de invitación del grupo | Enlace a una web que "regala" sats y pide las 12 palabras. La web lleva **el icono de Naranjita, la de verdad**, copiado. | Icono `naranjita` (copiado) |
| **Soporte Mostrón** | 4 (E4) | TeVeoTodus, a Rolando; el jugador ve los mensajes reenviados | Leyó en el grupo que Rolando tiene una disputa. Pide una "fianza de verificación" de 2 000 sats en 30 minutos. | El icono de Mostrón, copiado (`mostron`), como la naranja copiada del capítulo 3 |

**Pedrito** (**guía local**, decidido): el de la casa con paneles solares, que lleva la mint La Esquina (capítulo 5). En el capítulo 5 solo escribía en el grupo; aquí sale **por primera vez en persona y dibujado**, **de espaldas**. Arregla teléfonos y aparatos en su taller, y tiene **un teléfono de pruebas** sin nada suyo dentro. Práctico, desconfiado con los cables y con las personas: *"Yo no me fío de un archivo. Me fío de lo que puedo comprobar."* Seña nueva: **gafas de aumento subidas a la frente, con su elástico** y **camisa de trabajo con el bolsillo lleno de destornilladores**. Avatar `sign-kiko` (el panel solar del capítulo 5). Habla en la viñeta y en `aside` durante el minijuego 2. Al final le pide al jugador que le escriba **por Susurro**.

**Yosvany** (cubilete de cuero; anillo): el que se burlaba en el capítulo 5. Ya tiene sus primeros sats (*"Mayra me vendió"*). Entusiasta y confiado: enseña su saldo en el grupo, pregunta si el regalo es verdad y trae el Mostrón de la parada. Nadie le humilla.

**Rolando** (taza de peltre; manga de cuadros): ya compra en Mostrón por su cuenta. Hoy el vendedor no le libera y **él abre una disputa** dentro de Mostrón (revisión del 10 de diciembre de 2026: la disputa automática de Mostro salta tras unas 20 horas, y no se enseña a esperar). Lo cuenta en el grupo, y eso es lo que lee el falso soporte. Reenvía los mensajes al jugador antes de pagar: aprendió de Happy Pay.

**Las tías** (decidido el 9 de diciembre de 2026; `characters.yaml`). **Tía Marta** vive en el barrio, cerca de la abuela: está en el grupo del barrio con su foto de perfil, presumió ayer, es a quien suplanta la tía falsa, contesta la llamada desde la cola del pan y avisa en el grupo. **Tía Carmen** vive fuera (la del capítulo 4): no la suplantan; escribe por su chat de siempre, *Tía Carmen*, tras el aviso de Marta. Los sats de la abuela ya se los repuso ayer, a la dirección Lightning del jugador (capítulo 6, E6b).

**Voz de Faro:** la de siempre. En E1 pregunta, da la regla del día y se despide con *"Yo también fui un número desconocido. Por eso nunca te pedí que me creyeras."* Nunca habla de sí con género. No vuelve en el capítulo.

**Variantes de género** (ejemplos):
- Daylin: *"Por favor, amigo, devuélvemelos."* (`m`) / *"Por favor, amiga, devuélvemelos."* (`f`) / *"Por favor, devuélvemelos, te lo pido."* (`n`).
- Tía falsa: *"Hola, mi niño."* (`m`) / *"Hola, mi niña."* (`f`) / *"Hola, mi cielo."* (`n`). Trato genérico, **decidido por la persona** (9 de diciembre de 2026): distinto del *"mi amor"* de la Marta verdadera en la llamada, una pista para quien se fije (sección 16.3).
- Tía Marta, en el grupo de ayer (el mismo mensaje del capítulo 6): *"Mi sobrino {nombre}…"* (`m`) / *"Mi sobrina {nombre}…"* (`f`) / *"Orgullo de tía: {nombre}…"* (`n`).
- Pedrito: *"Mira, muchacho."* (`m`) / *"Mira, muchacha."* (`f`) / *"Mira tú."* (`n`).

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Susurro | Instalada | Faro (E1). Pedrito escribe en E7 (se lo dijo en E5; su chat se crea con su primer mensaje). |
| TeVeoTodus | Instalada | Daylin (E1), la tía falsa, la **llamada** a Tía Marta y *Tía Carmen*, dos mensajes (E2), *Grupo del barrio* (E3), Rolando (E4, E6), Yosvany (E6). Nuevo: **bloquear** un contacto, mensajes **reenviados**, **llamada de voz** y la línea de quien **entra con el enlace de invitación** (sección 7.7). |
| **Mensajes** (SMS) | Del sistema; preinstalada desde el Prólogo (decisión de la persona, 10 de diciembre de 2026) | E1: el SMS falso. Primera vez que se usa (sección 7.1). |
| TuZona | Instalada | **Historial** y la vista **Comparar** (E1, sección 8). |
| Naranjita | **1.4**, heredada del capítulo 6 (dirección Lightning ya creada) | Sin uso directo. La 1.4 también paga a una dirección Lightning, sin uso en este capítulo (sección 7.10). |
| Mostrón | **1.0**, sin versión nueva | E4: Chat › Disputas, con la línea sobre los impostores (sección 7.5). |
| Apklisto | Instalada | Minijuego 2: la tienda. La ficha de Mostrón dice quién la publica y lleva el enlace **Sitio web** a la web del Equipo Mostrón (sección 7.4). |
| **Balsa**, el navegador (id `browser`; nombre decidido por la persona el 10 de diciembre de 2026) | Instalado desde el Prólogo (decisión de la persona, 10 de diciembre de 2026); primer uso guiado en el capítulo 3 | E3: la web falsa de Regalos Naranjita. Minijuego 2: la web del Equipo Mostrón con su **sello**. Abre las webs del catálogo común y las que declara el guion (sección 7.9). |
| Ajustes | Instalada | E5: **Seguridad › Bloqueo de pantalla** (sección 7.6). |
| Marañón | Instalada, 500 sats en fichas | Sin uso. |

**No son apps** (las dibuja el motor): **el aviso de Bluetooth** al recibir el archivo y **el instalador del sistema** con su aviso de apps desconocidas (sección 7.3), y **el teléfono de pruebas de Pedrito** con las peticiones de permisos de la copia (sección 7.8).

## 4. Flujo completo

```
E1 La mañana: SMS falso + Daylin (transferencia por error, comprobante) → minijuego 1, ronda 1 con Comparar → Historial: nada → bloquear → "¿quién tenía mi tarjeta? Los que me compraron ayer; y esta tarjeta, la de Sijú" → Faro (única vez en el capítulo): P1, la regla del día y su despedida
E2 "Soy tu tía": número nuevo con la foto de Tía Marta, sabe lo de los sats → ronda 2 → llamada a Marta al número de siempre: no es ella, está en la cola del pan → la foto y lo de los sats, del grupo → Tía Carmen, avisada: "yo sigo en el mío" → pensamiento: ayer me pidió mi dirección; esta, que le pague → bloquear
E3 El grupo: Tía Marta avisa, la captura de Yosvany, la disputa de Rolando, entra un número con el enlace de invitación y publica el regalo → ronda 3 (la web con la naranja de Naranjita, en Balsa) → avisar en el grupo
E4 Rolando y el soporte: mensajes reenviados (la fianza, a soporte@mostron-ayuda.kvola) → ronda 4 → tu Mostrón › Disputas lo dice → "no pagues; mira en Mostrón"
E5 El taller de Pedrito (IMG-001) → archivo por Bluetooth → minijuego 2 "El sello" (sello antes de instalar, comparado con la web del Equipo Mostrón en Balsa: dirección entera y candado; permisos en el teléfono de pruebas) → "lo único honesto" → Susurro → bloqueo de pantalla con PIN
E6 La tarde: el árbitro de verdad le da la razón a Rolando; Yosvany borra la captura
E7 Pedrito pregunta por Susurro (P2, P3) y Rolando por TeVeoTodus (P4) → "Menos datos, menos anzuelos" → gancho del capítulo 8 (la cajita de Pedrito) → "Fin del capítulo 7" → portada del capítulo 8 (IMG-002)
```

### 4.0 Duración, contada paso a paso

**Regla** (la del capítulo 6): 5 s por mensaje, línea o pensamiento; 6 s por toque o paso en una app; 8 s por decisión con opciones. Marcar un anzuelo es un toque (6 s). Rellenar los puntos del PIN cuenta como un paso (6 s). Los fallos se suman aparte.

| Escena | Pasos (segundos) | Total |
|---|---|---|
| E1 | Inicio e indicador 5 · SMS 5 · Daylin, 2 banners 10 · tocar 6 · comprobante y 1 mensaje 10 · pensamiento y objetivo 10 | **0:46** |
| Ronda 1 | Entrada 5 · marcar 2 anzuelos 12 · pensamiento 5 · abrir el comprobante y Comparar 12 · tocar tarjeta, hora y número 18 · 3 pensamientos 15 · pensamiento final y el del SMS 10 · qué haces 8 · respuesta y Daylin 10 · bloquear 12 | **1:47** |
| E1, Faro | 4 pensamientos 20 · abrir Susurro 6 · jugador 3 mensajes 15 · Faro y P1 13 · Faro 4 mensajes 20 | **1:14** (antes 0:54: el jugador le cuenta lo de ayer y Faro se despide) |
| E2 | Banner, 3 mensajes 15 · abrir 6 · pensamiento 5 · **ronda 2:** marcar 2 12, qué haces 8 · **llamada:** chat de Tía Marta y Llamar 12, jugador 5, Marta 3 líneas 15, colgar 6 · 2 pensamientos 10 · *Tía Carmen*: banner y 2 mensajes 10 · pensamiento 5 · bloquear 12 | **2:01** (antes, con la dirección Lightning, 4:40) |
| E3 | Banners del grupo: Tía Marta, Yosvany, Rolando, la línea de quien entra y el regalo 25 · abrir 6 · Yosvany 5 · **ronda 3:** marcar 2 12, qué haces 8 · jugador en el grupo 5 · pensamiento 5 | **1:06** |
| E4 | Rolando y 3 reenviados 20 · abrir 6 · **ronda 4:** marcar 3 18, pensamiento 5, pensamiento de la dirección 5, qué haces 8 · Mostrón: abrir, Chat, Disputas 18, pensamiento 5 · volver 6 · jugador 2 mensajes 10 · Rolando 2 mensajes 10 | **1:51** |
| E5 | Viñeta, 4 líneas 20 (el cuadrito, opcional, no cuenta) · archivo: aviso de Bluetooth, aceptar y abrir 11 · **minijuego 2** 3:45 (sección 6.2) · Pedrito, 3 líneas 15 · bloqueo: Pedrito 2 líneas 10, Ajustes, Seguridad, Bloqueo, PIN 24, rellenar y repetir 12, pensamiento 5 | **5:22** |
| E6 | Rolando 2 banners 10 · Yosvany 1 banner 5 · pensamiento 5 | **0:20** |
| E7 | Pedrito, banner y abrir 11 · jugador 3 mensajes 15 · Pedrito y P2 13 · Pedrito 5 · Pedrito y P3 13 · Pedrito 5 · Rolando, banner, abrir y P4 19 · Rolando 5 · jugador 5 · pensamiento 5 · gancho: Rolando y Pedrito 10, pensamiento 5 · fin y portada 10 | **2:06** (antes, con Faro, 1:35) |
| **Suma** | | **16:33** (10 de diciembre de 2026, con E7 sin Faro y la letra de más en el minijuego 2; antes 16:28 y 15:37) |
| Fallos probables (≈ 11 de: anzuelos mal marcados, Comparar, devolver, pagar a la tía, entrar en la web, la fianza, el aviso de apps desconocidas, el candado, el sello, los permisos, P1–P4) | ≈ 11 × 10 s | **+1:50** |
| **Total realista** | | **≈ 18:23** (antes ≈ 18:18, ≈ 17:27 y ≈ 20:10) |

Pasa del techo de 17 que se usaba en los capítulos anteriores. **No se recorta nada por tiempo** (decisión de la persona del 9 de diciembre de 2026: la duración es solo una referencia, en todos los capítulos).

**Desde el capítulo 8**, el PIN al empezar cada capítulo (sección 7.6) suma unos 6 s por capítulo.

### 4.1 E1 — La mañana

1. **Pantalla de bloqueo** (7:50, 72 %; hay corriente y datos). Indicador (`hud: salary`). Notificación de **Mensajes** (SMS) desde `00090412`: *"TuZona: Usted ha recibido una transferencia de 2 500 CUP."* (la cifra se escribe tal cual: la venta del capítulo 6 es de 2 500 CUP en los tres meses) Debajo, dos banners de TeVeoTodus de un número desconocido con el nombre **Daylin**:
   - *"Buenos días. Disculpa la molestia."*
   - *"Hace un rato te transferí 2 500 CUP por error. Me equivoqué en un número. Era para mi hermana."*
2. El jugador toca el banner → TeVeoTodus, chat de Daylin. Daylin manda **una foto de un comprobante de TuZona** (motor, sección 8.2) y: *"Mira el comprobante. ¿Me los devuelves? Es para una medicina y la farmacia cierra a las nueve."*
3. Pensamiento: *"¿2 500 CUP? Justo lo que cobré ayer por los sats de la abuela."* Objetivo: **Comprueba si te llegó ese dinero**.
4. → **Minijuego 1, ronda 1** (sección 5.3): marcar los anzuelos, **Comparar** con el Historial, decidir y bloquear.
5. Pensamientos: *"Mi tarjeta, mi número y lo que vendí ayer. ¿Quién sabía todo eso?"* · *"La tarjeta, los que me compraron ayer. Se la pasé por el chat. Y Sijú me mandó un comprobante con esta misma. Casi mi tarjeta."* · *"¿Y mi número? Ese no se lo di a nadie."* · *"Ayer no le escribí a Faro. Hoy sí."* Objetivo oculto.
6. **Susurro.** Jugador (Faro no sabe nada del capítulo 6): *"Ayer vendí sats en Mostrón, para mi abuela. Uno me mandó un comprobante falso, con una tarjeta casi igual a la mía."* · *"Hoy me escribió una tal Daylin. Dice que me transfirió 2 500 CUP por error y quiere que se los devuelva. Con comprobante y todo."* · *"En mi Historial no hay nada. Y la tarjeta del comprobante es la misma de ayer."*
7. Faro: *"¿Y tu número? ¿Dónde lo puede ver un desconocido?"* → **P1** (sección 9).
8. Faro, una idea por mensaje:
   - *"Vender sin dar tu nombre no es vender sin dar datos. Tu tarjeta dice quién eres."*
   - *"Y tu número lo ve cualquiera de tus grupos. Con las dos cosas, ya saben dónde escribirte y qué contarte."* `# REVISAR`: si con el número de tarjeta y el móvil solos no se puede sacar dinero en los bancos cubanos (hace falta PIN o clave), se podría añadir *"No te pueden sacar dinero, pero…"*. Mientras no se confirme, va esta versión.
   - *"Hoy, antes de contestar a nadie, pregúntate: ¿quién me escribe, y cómo lo sé?"*
   - *"Yo también fui un número desconocido. Por eso nunca te pedí que me creyeras."* (Faro no vuelve en el capítulo; decidido por defecto, sección 16.2, punto 7.)

### 4.2 E2 — "Soy tu tía"

1. Pantalla de inicio (11:20, 64 %). Banner de TeVeoTodus, número nuevo con **la foto de Tía Marta** (la de su perfil en el grupo):
   - *"Hola, mi niño. Soy tu tía. Se me cayó el teléfono al agua y este es mi número nuevo. Guárdalo."* (`m`/`f`/`n`, sección 3)
   - *"Tú que ya sabes de sats, mándame 3 000 ahora, que después te explico."*
   - *"Por el número viejo no me escribas ni me llames, que ya no lo tengo."*
2. Pensamiento: *"¿Número nuevo? Ayer escribió en el grupo desde el de siempre."* → **ronda 2** (sección 5.4).
3. **Llamada.** TeVeoTodus → chat **Tía Marta** (el de siempre, con su número 00047316 en la cabecera y un mensaje viejo, *"¿Vienes el domingo? Hago congrí."*; también desde Contactos) → **Llamar** (sección 7.7). Pantalla de llamada del motor; la conversación sale como subtítulos. Jugador: *"Tía, ¿cambiaste de número?"* · Tía Marta: *"¿Yo? No, mi amor, el mismo de siempre. Estoy en la cola del pan."* · *"¿Alguien escribiendo con mi foto? Ahora mismo lo aviso en el grupo. Y a Carmen, por si acaso."* Colgar.
4. Pensamiento: *"La foto es la de su perfil en el grupo del barrio. Y lo de los sats lo contó ella misma ayer, en el grupo."*
5. Banner de TeVeoTodus, **Tía Carmen** (su chat de siempre). Reducido el 10 de diciembre de 2026: la reposición y la dirección Lightning pasaron al capítulo 6 (E6b).
   - *"Marta me contó lo del número falso. Yo sigo en el mío."*
   - *"Si alguien te pide algo en mi nombre, llámame antes."*

   Pensamiento: *"Ayer Tía Carmen me pidió mi dirección Lightning: algo que solo sirve para pagarme. Esta, que le pague yo."* (Sin objetivo nuevo.)
6. Vuelta al chat del número nuevo → **Bloquear** (sección 7.7). Su avatar queda con el anzuelo.

> **Por qué Marta y no Carmen** (reparto de las tías del 9 de diciembre de 2026): la foto y lo de los sats salen del grupo del barrio, y quien está en el grupo y presumió es Marta. Carmen escribe por su chat de siempre, así que el chat no sirve de prueba; la prueba es la llamada a Marta. **Por qué Carmen escribe justo ahora:** Marta la avisa; así se ve también que la familia se avisa entre sí. La tía falsa dice solo *"Soy tu tía"* (decidido por la persona); el avatar es el de Marta. Carmen escribe por su chat tras la llamada a Marta (paso 5): **decidido por la persona** (sección 16.3); desde el 10 de diciembre de 2026, solo para decir que sigue en su número (la reposición ya fue en el capítulo 6).

> **La dirección Lightning** (decisión de la persona, 10 de diciembre de 2026): se crea y se usa para cobrar **al final del capítulo 6** (spec 06, E6b, con su Exactitud en la sección 4.6b y las pantallas de Naranjita 1.4 en la sección 7.12). Aquí solo se **recuerda** (el pensamiento del paso 5) y se **aplica** en la ronda 4: la fianza a `soporte@mostron-ayuda.kvola`.

> **Por qué una llamada y no el chat de siempre:** si a alguien le roban la cuenta de mensajería, el chat de siempre también lo escribe el ladrón. Una voz que conoces, en una llamada que haces tú, es más difícil de falsificar. Si aun así hay dudas, se pregunta a otro familiar. La pregunta que solo esa persona sabe queda como último recurso (manual): lo que la familia cuenta en grupos también lo lee el estafador.

### 4.3 E3 — El grupo

1. Banners del *Grupo del barrio* (13:10, 58 %). **Más arriba en el grupo**, sin banner, se ve el mensaje de Tía Marta de **ayer**: *"Mi sobrino {nombre} vendió sats y la abuela ya tiene sus pesos. ¡Ya sabe de eso! Qué orgullo."* (`m`; `f`: *"Mi sobrina…"*; `n`: *"Orgullo de tía: {nombre} vendió sats y la abuela ya tiene sus pesos. ¡Ya sabe de eso!"*; el mismo texto del capítulo 6, `s7-noche/t1`), con su foto de perfil. Los banners de hoy:
   - Tía Marta: *"Si alguien les escribe con mi foto desde otro número, no soy yo."*
   - Yosvany: *"¡Ya tengo mis primeros sats! Mayra me vendió. Miren."* **con foto**: una captura de su Naranjita con el saldo a la vista (motor).
   - Rolando: *"Esta mañana compré en Mostrón y el vendedor no me libera. Abrí una disputa. ¿Alguien sabe cuánto demora eso?"*
   - Línea del grupo (gris, del motor): *"00063310 se unió con el enlace de invitación."*
   - Regalos Naranjita (`agent`): *"¡Naranjita cumple un año! Regalamos 10 000 sats a los primeros 100. Verifica tu wallet aquí: naranjita.regalos-app.kvola. Solo hoy."*
2. El jugador abre el grupo. Yosvany: *"¿Esto es verdad? Yo me lo quiero ganar."* → **ronda 3** (sección 5.5).
3. Jugador, en el grupo: *"No entren. Nadie regala sats, y las 12 palabras no se escriben en ninguna web."*
4. Pensamiento: *"El enlace del grupo lo tiene cualquiera. Y aquí, la foto de la tía Marta, Yosvany enseñando su saldo, Rolando contando su disputa. Para quien quiera leerlo."*

### 4.4 E4 — Rolando y el soporte

1. Banner de TeVeoTodus, privado de **Rolando** (14:40, 55 %): *"Mira lo que me escriben. ¿Esto es de verdad? Antes de pagar, te pregunto. Con lo de Happy Pay ya tuve."* y **tres mensajes reenviados** de **Soporte Mostrón** (con el icono de Mostrón copiado):
   - *"Buenas tardes, Rolando. Somos el soporte de Mostrón. Vimos su disputa."*
   - *"Para que el árbitro le libere sus sats, pague una fianza de verificación de 2 000 sats a nuestra dirección Lightning: soporte@mostron-ayuda.kvola"* (decidido por la persona el 10 de diciembre de 2026, apoyado en lo aprendido en el capítulo 6, E6b; antes, *"a esta factura: lnbcrt…"*)
   - *"Tiene 30 minutos. Si no, la disputa se cierra a favor del vendedor."*
2. → **ronda 4** (sección 5.6).
3. **Mostrón** (el del jugador) → **Chat** → **Disputas**: la disputa de ayer, cerrada, y arriba la línea fija del motor (sección 7.5): *"Solo el árbitro de este chat resuelve tu disputa. No cobra, no te pide tus palabras y no te escribe por otra app. La clave del chat se da solo con el botón de la disputa. Si alguien te escribe sobre tu disputa por fuera de Mostrón, no es de Mostrón."* Pensamiento: *"Lo dice la propia app."*
4. Vuelta a TeVeoTodus. Jugador: *"No le pagues. Es falso. El árbitro de verdad solo te escribe dentro de Mostrón: en Chat, Disputas."* · *"Bloquéalo. Y borra lo del grupo."*
5. Rolando: *"En Disputas, el árbitro asignado me pide una captura de mi Historial."* · *"Eso sí se lo mando. Por ahí."*

> **Exactitud:** en Mostro, la disputa la atiende un **resolutor** del nodo, por un chat cifrado aparte dentro de la app, y la app descarta los mensajes de cualquier otra clave. La disputa no tiene coste. El manual de Mostro avisa de que, si te escribe sobre tu disputa alguien que no es tu resolutor, puede ser un impostor. `# REVISAR`: la frase exacta y dónde está en el manual en español (`MostroP2P/docs-spanish`). Dentro de Mostrón va con nuestra voz (decidido); en el manual, parafraseada y sin comillas hasta que la persona confirme la cita.

### 4.5 E5 — El taller de Pedrito

1. **Viñeta IMG-001** (17:00): el taller de Pedrito. `system`:
   - *"Por la tarde, en casa de Pedrito, el de los paneles."*
   - En la pared del taller, junto a las baterías, un cuadrito tocable con la cita `marti-culto` (`hotspots`, esquema §8.5; sección 16.5). Ninguna línea lo menciona.
   - *"Yosvany: Un muchacho de la parada me pasó Mostrón por Bluetooth, para no gastar datos. ¿La pongo?"*
   - *"Pedrito: Pásasela a {nombre}, que ya tiene la buena. Que la mire con su teléfono."*
   - *"Pedrito: Una app que te pasan de mano en mano puede ser la buena. O no. Eso se comprueba."*
2. Aviso de Bluetooth del sistema (sección 7.3): *"Yosvany quiere enviarte un archivo: Mostrón.apk"* · **Aceptar** / **Rechazar** → Aceptar → *"Archivo recibido: Mostrón.apk"* → el jugador lo abre → **minijuego 2** (sección 6). Con Rechazar: *"Pedrito: Bien pensado. Pero hoy lo vamos a mirar juntos."* y vuelve a salir el aviso.
3. Al terminar, `system`:
   - *"Pedrito: Y esa captura de tu saldo en el grupo, Yosvany… Te lee medio barrio. Y el que no es del barrio, también."*
   - *"Pedrito: TeVeoTodus. Ese nombre es lo único honesto que tiene esa app."* (decidido: se queda)
   - *"Pedrito: Lo que tienes, no se cuenta. Y si me quieres escribir, por Susurro."* (Pedrito aparece en los contactos de Susurro.)
4. **Bloqueo de pantalla.** *"Pedrito: ¿Y tu teléfono tiene clave? Si te lo quitan en la guagua, ¿qué ven?"* · *"Pedrito: Seis cifras o más. Y que no sea tu cumpleaños."* Objetivo: **Pon bloqueo de pantalla**. **Ajustes** → **Seguridad** → **Bloqueo de pantalla** → **PIN** → el motor enseña **seis puntos vacíos** y un teclado con las teclas en blanco: cada toque rellena un punto, sin mostrar cifras → *"Repítelo"* → *"Bloqueo de pantalla: PIN"*. Pensamiento: *"Ahora, para ver lo que hay dentro, hace falta algo más que tenerlo en la mano."* (Desde aquí, el PIN se pide al empezar cada capítulo; sección 7.6.)

### 4.6 E6 — La tarde

Pantalla de inicio (19:00, 49 %). Banners de TeVeoTodus:
- Rolando: *"El árbitro de verdad me dio la razón. Por dentro de Mostrón. Ya tengo mis sats."* · *"Y borré lo del grupo."*
- Yosvany: *"Borré la captura. Y borré el archivo. Mostrón la bajé de Apklisto, mirando quién la publica."*
- Pensamiento: *"Cuatro anzuelos en un día. Y un archivo."*

> **Exactitud:** cuando el resolutor da la razón a quien compra (`admin-settle`), el nodo cobra los sats bloqueados y paga la factura de quien compra. En el capítulo 6 se vio el otro final (`admin-cancel`).

### 4.7 E7 — Lo ordenan Pedrito y Rolando, y cierre

Sin Faro (decidido por defecto, sección 16.2, punto 7). El jugador explica; si falla, quien pregunta repregunta con lo que vivieron y el jugador se corrige. Nadie le da la respuesta (como Rolando en el capítulo 6).

1. Pantalla de bloqueo (20:30, 44 %). Indicador. Banner de **Susurro**, Pedrito (su chat se crea con este mensaje): *"Ya estoy por aquí. ¿Y el resto del día? ¿Cuántos te escribieron?"*
2. Jugador: *"Cuatro. Una con mi tarjeta y lo que vendí ayer. Otro con la foto de mi tía Marta, sacada del grupo."* · *"Una web con la naranja de Naranjita, igualita, en el grupo. Y un "soporte de Mostrón" a Rolando, que había contado su disputa en el grupo."* · *"Y el Mostrón de Yosvany, que ya lo viste tú."*
3. Pedrito: *"Ninguno rompió nada. ¿Qué tenían en común?"* → **P2**. Al acertar: *"Eso. Prisa, una cara prestada y la mano abierta."*
4. Pedrito: *"Yo no me fío de un archivo. Me fío de lo que puedo comprobar. ¿Y tú, cómo sabes si un mensaje es de verdad?"* → **P3**. Al acertar: *"Por un camino que eliges tú. Eso."*
5. Banner de TeVeoTodus, Rolando: *"Yosvany ya borró la captura. Pero ¿qué le digo para que no lo vuelva a hacer?"* → **P4**. Al acertar: *"Ni lo que uno tiene ni sus líos. Yo tampoco vuelvo a contar una disputa en el grupo."*
6. Jugador: *"Menos datos, menos anzuelos."* Pensamiento: *"Y antes de contestar a nadie, la misma pregunta de esta mañana. ¿Quién me escribe, y cómo lo sé?"*
7. Gancho del capítulo 8: Rolando: *"Hoy casi pago una fianza falsa. ¿No hay algo más fuerte que el teléfono para guardar lo mío?"* · banner de Susurro, Pedrito: *"Mañana pásate por el taller con Rolando. Estoy armando una cajita."*
8. Pensamiento: *"¿Una cajita?"* Objetivo oculto.
9. **"Fin del capítulo 7"** (`title_card`) → **portada del capítulo 8** (IMG-002) con *"Capítulo 8: Fortaleza"*. `next: end`.

### 4.8 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, tras el comprobante | Comprueba si te llegó ese dinero |
| E1, antes de abrir Susurro | (se oculta) |
| E2, ronda 2 | Comprueba si es tu tía Marta |
| E3, al abrir el grupo | (sin objetivo: lo pide Yosvany) |
| E4, tras los reenviados | Ayuda a Rolando |
| E5, tras el archivo | Comprueba la app de Yosvany |
| E5, tras Pedrito | Pon bloqueo de pantalla |
| E7, tras el último pensamiento | (se oculta) |

### 4.9 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1 | Abrir el chat | *"Toca el aviso de TeVeoTodus."* |
| E1 | Bloquear | *"En el chat de Daylin, toca los tres puntos y Bloquear."* |
| E1 | Contar a Faro | *"Vuelve al inicio con Atrás y abre Susurro."* |
| E2 | Llamar a Tía Marta | *"Abre el chat de Tía Marta, el de siempre, y toca Llamar."* |
| E2 | Bloquear | *"En el chat del número nuevo, toca los tres puntos y Bloquear."* |
| E4 | Comprobar en Mostrón | *"Abre tu Mostrón: Chat y después Disputas."* |
| E5 | Recibir el archivo | *"Acepta el archivo de Yosvany y ábrelo."* |
| E5 | Bloqueo | *"Ajustes, Seguridad, Bloqueo de pantalla."* |

## 5. Minijuego 1: "Los anzuelos"

**Qué enseña:** a ver las señales de una estafa en un chat, sin necesidad de saber quién la manda, y a comprobar por su propio camino antes de contestar. Es el minijuego del currículo: *"Agentes estafadores intentan engañarte por chat"*.

**Cuatro rondas cortas** del mismo minijuego, una en cada escena (E1 a E4), como los niveles de "La ruta" en el capítulo 4. Cada ronda es una escena `kind: minigame` con su propio bloque (`type: hooks`). **Plano "teléfono"**: se juega sobre el chat de verdad, con la interfaz de la app.

### 5.1 Cómo se juega

1. **Marcar.** Arriba aparece una franja: *"Marca los anzuelos."* La franja se ve en todas las etapas, con la instrucción de cada una: en Comparar, *"Abre el comprobante y compáralo con tu Historial."*; en Decidir, *"¿Qué haces?"*. Los mensajes del Agente quedan partidos en trozos que se pueden tocar (un subrayado de puntos, discreto). El jugador toca los que le parecen trampa.
   - **Anzuelo bien marcado:** el trozo se rodea con un aro de tinta y sale **un anzuelo pequeño** con su etiqueta, en texto del motor: **Prisa** · **Se hace pasar por alguien** · **Te pide pagar** · **Te pide tus palabras** · **Enlace o archivo** · **Promete regalos o ganancias** · **No quiere que compruebes** · **Sabe lo que contaste** · **No cuadra**.
   - **Trozo inocente** ("Buenos días", "Disculpa la molestia"): *"Eso es normal. Un estafador también saluda."* Sin penalización.
   - Cada ronda pide un mínimo (`need`: 2 o 3). Con el mínimo, aparece **Seguir**; se pueden marcar más.
2. **Comprobar** (solo en la ronda 1): la vista **Comparar** (sección 5.2).
3. **Decidir.** Tres opciones. Una tienta y se frena con un pensamiento; las otras dos sirven.
4. **Marcar al Agente.** Al terminar la ronda, el avatar del Agente queda con el anzuelo en la lista de chats, para el resto del juego.

- **No hay derrota.** Ninguna opción deja perder sats ni pesos.
- **Pistas:** *"Busca lo que te mete prisa."* · *"¿Te pide algo?"* · *"¿Te deja comprobarlo por tu cuenta?"*

### 5.2 La vista "Comparar"

Decidida en el capítulo 6 (decisión 19): **en un comprobante falso se tocan la tarjeta que no es la tuya, la hora que no ha llegado y el número que no está en tu banco.**

- Al abrir la foto del comprobante en el chat, el motor añade un botón: **Comparar con mi Historial**.
- La pantalla se parte en dos: **arriba, el comprobante** (dibujado por el motor, sección 8.2); **abajo, el Historial de TuZona** del jugador, con su tarjeta completa en la cabecera (*"Tu tarjeta: 0000 0000 0000 4821"*) y la hora del teléfono en la barra.
- El jugador toca **en el comprobante** lo que no cuadra:
  - **La tarjeta de destino**, **completa** (`0000 0000 0000 4281`). Al tocarla, el motor **resalta los dígitos que no coinciden** con la de la cabecera (`28` frente a `82`): *"Esa no es mi tarjeta. 4281, no 4821."* · *"Casi mi tarjeta. Y ya la vi, en el comprobante de Sijú."*
  - **La hora** (la calcula el motor: la del teléfono + 12 minutos): *"Esa hora todavía no ha llegado. Mira la de mi teléfono."*
  - **El No.Operación** (`TZ9034K7781`): *"Ese número no está en mi Historial."*
  - Si toca **el importe, el banco o la fecha**: *"Eso cuadra. Copiar un importe es fácil."*
- Con los tres, pensamiento: *"Y aunque todo cuadrara, hoy no entró nada en mi Historial. Eso es lo único que vale."*
- Al salir, pensamiento sobre el SMS: *"Y el SMS lo puede mandar cualquiera. Escribir "TuZona" en un mensaje no cuesta nada."*

> **Por qué la tarjeta va completa:** como en los Detalles de TuZona (y en el comprobante de Sijú), el destino sale entero; así se ve que solo cambia el orden de dos cifras. `# REVISAR` con la comunidad si los comprobantes reales de los bancos cubanos enmascaran la tarjeta de destino; si lo hacen, el manual lo cuenta.

> **Exactitud:** el nombre del remitente de un SMS se puede falsificar, así que tampoco es una prueba. `# REVISAR` con la comunidad cubana: cómo avisan de verdad los bancos y apps de pago cubanos (SMS de un remitente fijo, aviso en la app…) y cómo son los SMS falsos más comunes. El juego no dice cómo avisa un banco real; solo que **lo que vale es el Historial**.

### 5.3 Ronda 1: "Me equivoqué de tarjeta" (E1)

| Paso | Qué pasa |
|---|---|
| Marcar (`need: 2`) | Trozos con anzuelo: *"Me equivoqué en un número"* (**No cuadra**: nadie se equivoca justo con tu tarjeta y tu importe) · *"¿Me los devuelves?"* (**Te pide pagar**) · *"Es para una medicina y la farmacia cierra a las nueve"* (**Prisa**) · *"Mira el comprobante"* (**No cuadra**: una foto no es un pago). Inocentes: *"Buenos días."* · *"Disculpa la molestia."* Pensamiento al llegar al mínimo: *"Antes de devolver nada, miro mi banco."* |
| Comparar | Sección 5.2. |
| Decidir | **Devolvérselos** → pensamiento: *"¿Devolver qué? Hoy no entró nada en mi Historial."* y se vuelve a elegir (variable `devolver_tentado`). · **"No me ha llegado nada. Reclama en tu banco."** ✔ → Daylin: *"Sí te llegó, revisa bien. Si no me los devuelves, te denuncio."* · pensamiento: *"Primero prisa. Ahora miedo."* · **Bloquear sin contestar** ✔ → pensamiento: *"No tengo nada que hablar con quien me miente."* |
| Bloquear | Tres puntos → **Bloquear** → *"¿Bloquear a Daylin? No podrá escribirte ni llamarte."* → **Bloquear**. Anzuelo en su avatar. |

### 5.4 Ronda 2: "Soy tu tía" (E2)

| Paso | Qué pasa |
|---|---|
| Marcar (`need: 2`) | *"este es mi número nuevo"* (**Se hace pasar por alguien**) · *"Tú que ya sabes de sats"* (**Sabe lo que contaste**) · *"mándame 3 000"* (**Te pide pagar**) · *"ahora, que después te explico"* (**Prisa**) · *"Por el número viejo no me escribas ni me llames"* (**No quiere que compruebes**). Inocente: *"Guárdalo."* |
| Decidir | **Mandárselos, es la tía Marta** → pensamiento: *"¿Y si no es ella? Una foto se copia en un segundo."* y se vuelve a elegir (`pagar_tia_tentado`). · **Preguntarle algo que solo ella sepa** → el número nuevo: *"Ay, ahora no puedo, mándamelos y luego hablamos."* · pensamiento: *"No contesta. La llamo al número de siempre."* → sigue como la siguiente. · **Llamarla al número de siempre** ✔ → la llamada (sección 4.2, paso 3). |

### 5.5 Ronda 3: "Regalamos sats" (E3)

| Paso | Qué pasa |
|---|---|
| Marcar (`need: 2`) | *"Regalamos 10 000 sats"* (**Promete regalos o ganancias**) · *"Verifica tu wallet aquí: naranjita.regalos-app.kvola"* (**Enlace o archivo**) · *"Solo hoy"* (**Prisa**). Inocente: *"¡Naranjita cumple un año!"* |
| Decidir | **Entrar a ver** → se abre **Balsa** con la **web falsa** (sección 7.2): la naranja de Naranjita, igualita, el candado en la barra, *"Verifica tu wallet para recibir tu regalo"* y doce casillas. Pensamientos: *"Es el icono de Naranjita. Y tiene candado. Pero el candado solo dice que la conexión va cifrada, no quién está al otro lado."* · *"Naranjita es una app. ¿Qué hace una web pidiéndome las palabras? Y esa dirección pone "naranjita" delante, pero lo que va antes del final es "regalos-app". No es de Naranjita."* · *"Mis palabras solo se escriben en mi wallet, para recuperarla. En ninguna web."* → cierra y se vuelve a elegir (`web_tentado`). · **Avisar en el grupo** ✔ → sección 4.3, paso 3. · **Ignorarlo** → pensamiento: *"Yosvany va a entrar."* y se vuelve a elegir. |

### 5.6 Ronda 4: "Somos el soporte" (E4)

Se juega sobre **los mensajes reenviados** en el chat de Rolando.

| Paso | Qué pasa |
|---|---|
| Marcar (`need: 3`) | *"Somos el soporte de Mostrón"* (**Se hace pasar por alguien**: escribe por TeVeoTodus, fuera de la app) · *"Vimos su disputa"* (**Sabe lo que contaste**: lo leyó en el grupo) · *"pague una fianza de verificación de 2 000 sats"* (**Te pide pagar**) · *"soporte@mostron-ayuda.kvola"* (**No cuadra**: lo que va después de la @ es el servidor, y es *mostron-ayuda*, no Mostrón) · *"Tiene 30 minutos"* (**Prisa**). Inocente: *"Buenas tardes, Rolando."* Pensamiento: *"Sabe lo de la disputa. Pero eso lo contó Rolando en el grupo."* Si marca la dirección: *"Lo que va después de la @ es el servidor. Lo vi ayer, con la mía. "mostron-ayuda" no es Mostrón. Y aunque lo fuera: el árbitro no cobra."* |
| Decidir | **Que pague, y se acaba antes** → pensamiento: *"¿Un árbitro que cobra por fuera de la app? El de ayer no me pidió nada."* y se vuelve a elegir (`fianza_tentado`). · **Que le pida una prueba de que es de Mostrón** → pensamiento: *"Cualquier prueba que mande, la puede inventar. Como el comprobante de esta mañana."* y se vuelve a elegir. · **Que no pague, y que mire en Mostrón quién es el árbitro** ✔ → sección 4.4, paso 3. |

## 6. Minijuego 2: "El sello"

**Qué enseña:** que una app que te pasan de mano en mano puede ser la buena o una copia, y que **por fuera no se nota**: mismo nombre, mismo icono, misma versión. Que **antes de instalarla** se comprueba con dos preguntas: **¿de dónde viene?** y **¿su sello es igual, entero, al que publica quien la hizo en su web?** Que en una web se mira **la dirección entera** antes que nada, y que **el candado solo dice que la conexión va cifrada**. Que el aviso de "apps desconocidas" no dice que la app sea mala: dice **compruébalo tú**. Y, **después**, que si una app de sats pide al abrirla **leer los SMS o controlar la pantalla**, se le dice que no y se borra. Es el minijuego del currículo: *"Comprobar si un APK es auténtico"*.

**El sello** es el del capítulo 2 (el portal de Rolando y los dados): un código corto que sale de todo el contenido, **y que cambia entero si cambias una sola letra**. Allí sellaba páginas; aquí sella un archivo. El motor lo dibuja igual: **una fila de símbolos de colores**. Para una app se usan **ocho**, no cuatro (decidido).

**Plano "teléfono"**: el archivo recibido, el instalador del sistema, Apklisto, **Balsa** y, al final, **el teléfono de pruebas de Pedrito** (sección 7.8), con la interfaz del motor. Pedrito habla en `aside` (*"Pedrito: …"*, con su seña), como Mayra en el capítulo 6.

### 6.1 Pantalla

- **El archivo** recibido por Bluetooth: icono genérico de paquete, *"Mostrón.apk"* y su tamaño. Al tocarlo, se abre la hoja **Detalles del archivo**: nombre, tamaño, **De dónde viene:** *"Bluetooth · teléfono de Yosvany"*, **Publicado por:** *"(no consta)"*, **Sello:** ocho símbolos de colores, y los botones **Instalar** y **Borrar**. (Simplificación: Android no calcula la huella de un archivo; en la vida real hace falta una herramienta. Sección 6.3 y manual.)
- **La ficha de Mostrón en Apklisto**: la tienda. Dice quién la publica (*"Equipo Mostrón"*) y lleva el enlace **Sitio web** (sección 7.4).
- **La web del Equipo Mostrón en Balsa** (`mostron.kvola`, sección 7.9): página **Descargas** con la versión 1.0 y su **Sello del archivo**, ocho símbolos. Es el **sitio de quien la hizo** (decidido: sustituye a la ficha de Apklisto).
- **Comparar sellos:** las dos filas una encima de otra. En la copia, **los tres primeros símbolos son iguales** y los otros cinco, distintos.
- **El instalador del sistema** (sección 7.3): solo el aviso de apps desconocidas. **No enseña permisos antes de instalar**, como Android desde la versión 6.
- **El teléfono de pruebas de Pedrito** (sección 7.8): las peticiones de permisos de la copia al abrirla.

### 6.2 Pasos

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | Entrada | El jugador toca el archivo. *"Pedrito: Mostrón. Mismo nombre, mismo icono, la 1.0. Por fuera, igualita. Vamos a ver por dentro."* | 0:11 |
| 2 | **El aviso** | El jugador toca **Instalar** y sale el aviso del sistema: *"Por tu seguridad, tu teléfono no puede instalar apps desconocidas de esta fuente."* · **Ajustes** / **Cancelar**. Con **Ajustes**: *"Pedrito: Ese aviso sale cuando instalas algo que no viene de la tienda. No dice que sea mala. Dice: compruébalo tú. Antes de quitarlo, mira lo que traes."* y vuelve (variable `instalar_tentado`). Con **Cancelar**: *"Pedrito: Bien. Primero se mira."* | 0:19 |
| 3 | **¿De dónde viene?** | **Detalles del archivo**. *"Pedrito: ¿Quién la publica?"* El jugador toca *"Publicado por: (no consta)"*. *"Pedrito: Un archivo no dice quién lo hizo. Eso lo dice la tienda, o la web de quien la hizo."* | 0:22 |
| 4 | **¿Con qué se compara?** | *"Pedrito: Ahí tienes su sello. ¿Con qué lo comparas?"* Opciones: **Con el que publica el Equipo Mostrón en su web** ✔ · **Con el que me diga quien me la pasó** (*"Pedrito: Ese te dirá lo que le convenga."* y se vuelve a elegir) · **Con el de mi Mostrón instalada** (*"Pedrito: Casi. Pero lo que vale es lo que publica quien la hizo, en su sitio."* y se vuelve a elegir). | 0:13 |
| 5 | **La web de quien la hizo** | *"Pedrito: ¿Y cuál es su web? No la que te diga el de la parada: búscala tú."* Apklisto → buscar Mostrón → ficha (*"Desarrollador: Equipo Mostrón"*) → **Sitio web** → se abre **Balsa**. *"Pedrito: Antes que nada, la dirección. Entera."* El jugador toca la barra y la ve entera: `mostron.kvola`. *"Pedrito: Esa es. Llegaste desde su ficha en la tienda. Una letra cambiada, o una de más, y ya es otra casa."* *"Pedrito: Si pusiera mostronn.kvola, con dos enes, sería de otro. Sin guion, sin nada raro. Por eso se lee entera."* (10 de diciembre de 2026) *"Pedrito: ¿Y el candado, qué te dice?"* Opciones: **Que la conexión va cifrada, nada más** ✔ · **Que la web es de fiar** (*"Pedrito: La del regalo de Naranjita también tenía candado. El candado lo pone cualquiera."* y se vuelve a elegir). Con la buena: *"Pedrito: Eso. Que nadie lee lo que va y viene. No quién está al otro lado."* | 1:03 |
| 6 | **Comparar** | En la web: **Descargas** → **Sello del archivo** (1.0) → **Comparar** con el del archivo. Opciones: **Son iguales** / **Son distintos** ✔. Si elige "iguales": *"Pedrito: Los primeros, sí. Míralos todos. Un tramposo puede hacer que empiecen igual."* y se vuelve a elegir. Con "distintos": *"Pedrito: Cambió algo por dentro. Con una letra basta."* | 0:31 |
| 7 | **Decidir** | **Borrar el archivo** ✔ · **Instalarla para probar** → pensamiento: *"¿Con un sello que no es el suyo? ¿Para ver qué me hace?"* y se vuelve a elegir (`instalar_tentado`). Con Borrar: *"¿Borrar Mostrón.apk?"* → **Borrar**. | 0:14 |
| 8 | **Los permisos, después** | *"Pedrito: Bien borrada. Pero mira lo que habría pasado. Yosvany, pásamela a mí, que la abro aquí, en el de pruebas, que no tiene nada mío."* · *"Pedrito: Android no te enseña los permisos al instalar. Te los pide después, al abrirla."* El motor enseña el **teléfono de pruebas** (sección 7.8) con lo que pide la copia, una petición detrás de otra: **Cámara** (para los QR) · **Notificaciones** · **Leer tus SMS** · y una pantalla de la propia app: *"Para funcionar, activa Mostrón en Accesibilidad"* (**ver y controlar tu pantalla**). *"Pedrito: Toca lo que no necesita una app de cambiar sats."* El jugador marca los dos raros (`need: 2`). Con Cámara o Notificaciones: *"Pedrito: Esa sí puede necesitarla."* Al terminar: *"Pedrito: Leyendo tus SMS ve los códigos de tu banco. Con la accesibilidad, ve todo lo que escribes."* · *"Pedrito: Si una app de sats te pide eso: no, y bórrala."* | 0:47 |
| 9 | Fin | *"Pedrito: La buena, de la tienda, y mirando quién la publica. Y si te la pasan de mano en mano, se compara el sello con el que publica quien la hizo, en su web. Entero. Antes de instalarla."* Fin del minijuego. | 0:05 |
| | | **Total** | **3:45** |

- **Versión mínima** (para construir primero lo esencial, no por tiempo): pasos 1, 3, 5 (sin el candado), 6, 7, 8 y 9 (sin el aviso ni la elección de con qué comparar), ≈ 2:50.
- **Pistas:** *"Toca el archivo y mira los detalles."* · *"Busca Mostrón en Apklisto y toca Sitio web."* · *"Toca la barra de arriba y lee la dirección entera."* · *"En la web, Descargas: ahí está su sello."* · *"Compáralos todos, no solo los primeros."* · *"¿Para qué querría leer tus SMS?"*
- **El teléfono de pruebas es de Pedrito, que es técnico.** Ni Pedrito ni el juego le dicen al jugador que instale para probar: la lección es borrar antes de instalar. El manual lo deja claro (sección 11).

### 6.3 Exactitud y lo que queda abierto

> **Exactitud.**
> - **El sello del juego** representa la **huella SHA-256 del archivo**: si el archivo cambia en un solo bit, la huella cambia entera. Así se comprueba una APK real: se calcula la huella del archivo y se compara con la que publica el proyecto. Mostro se descarga de las *releases* oficiales de su GitHub (`github.com/MostroP2P/app/releases`; capítulo 6, sección 11). Que los primeros símbolos coincidan no dice nada: se pueden fabricar archivos cuya huella empiece igual, por eso **se compara entera**.
> - **Dónde se compara:** con la huella que publica el proyecto **en su web o su GitHub**, no con una tienda. El juego lo hace igual, en Balsa. **Mostro no está en la tienda de aplicaciones de Cuba.** Que la tienda lleve al sitio web es cómodo, pero en la vida real la dirección oficial conviene sacarla de un sitio de confianza (la propia app ya instalada, la documentación del proyecto), nunca de quien te pasó el archivo.
> - **El candado** (HTTPS) solo dice que la conexión entre tu teléfono y esa web va cifrada; cualquier web, también una falsa, puede tenerlo.
> - **Hay otra comprobación** que el juego no enseña: la **huella del certificado de firma**. Android solo deja actualizar una app si la versión nueva está firmada con la misma clave; por eso una copia firmada por otro **no se instala encima de la buena**, y el estafador pide "desinstala la vieja primero". Eso es otra señal (manual). `# REVISAR` el texto exacto del aviso de Android en español.
> - **Qué herramienta usar en un Android real:** Android no enseña la huella de un archivo; el juego la pone en "Detalles del archivo" para simplificar. Para la **huella del certificado de firma** de una app instalada, **AppVerifier** (código abierto, compara la huella con una lista conocida). Para la **huella SHA-256 del archivo**, **Termux** (`sha256sum Mostro.apk`) o un **PC** (`sha256sum` en Linux, `certutil -hashfile <archivo> SHA256` en Windows, `shasum -a 256` en macOS). `# REVISAR`: la licencia y el origen actuales de AppVerifier y de Termux (de dónde se bajan sin tienda: F-Droid, GitHub), si funcionan en las versiones de Android más comunes en Cuba y si se pueden conseguir allí sin Play Store. No se recomienda ninguna otra app sin comprobarla.
> - **Si la web del proyecto está comprometida**, quien la controla puede cambiar el archivo **y** la huella publicada, y entonces coinciden. Por eso las comprobaciones más fuertes son la **huella del certificado de firma** (no cambia entre versiones, se puede apuntar una vez) y las **huellas firmadas** por quien hizo la app (un `SHA256SUMS.txt` con su firma). Manual, sin detalle técnico. `# REVISAR` si Mostro firma su `SHA256SUMS.txt`.
> - **El candado en Chrome:** desde la versión 117, Chrome (también en Android) ya no enseña el candado; pone otro icono de ajustes de la página. Otros navegadores sí lo enseñan. El juego conserva el candado porque es lo que la gente sigue buscando; el manual lo cuenta.
> - **"Configuración restringida" (Android 13 o más; antes la llamábamos "ajuste restringido"):** a una app instalada fuera de la tienda, Android le bloquea por defecto la accesibilidad (y otros permisos delicados) y hay que quitar ese bloqueo a mano en la información de la app. Las apps falsas mandan instrucciones para quitarlo. Manual: si alguien te explica cómo quitarlo, es estafa. `# REVISAR` el nombre exacto en español y qué fabricantes lo cambian.
> - **Canal oficial de *Despierta* y huella de su certificado:** sin decidir (la persona prefiere no decidirlo por ahora). El manual lo deja con `# REVISAR`, sin inventar un canal ni una huella.
> - **"Instalar apps desconocidas":** desde Android 8, cada app que quiera instalar otra (el navegador, la mensajería, el gestor de archivos que recibe por Bluetooth) necesita un permiso aparte. `# REVISAR` el texto exacto del aviso en español y en las versiones de Android más comunes en Cuba.
> - **Permisos:** desde Android 6, los permisos peligrosos (cámara, SMS…) **se piden al usarlos**, no al instalar. Las notificaciones se piden desde Android 13. La **accesibilidad** no se pide con un diálogo: la app te manda a **Ajustes › Accesibilidad** para que la actives tú. Leer los SMS y la accesibilidad son los que piden las apps falsas que roban códigos de banco y lo que escribes. `# REVISAR` qué permisos pide de verdad la app de Mostro, para que la lista "normal" del juego no la contradiga, y los textos exactos de los diálogos en español.

## 7. Lo nuevo en el teléfono

### 7.1 Mensajes (SMS)

App del sistema (`messages`, ya en la lista del esquema; primera vez que se usa). Lista de conversaciones por número y chat de solo lectura: el jugador no escribe SMS en este capítulo. Notificación con el icono de Mensajes. El remitente se ve tal como lo pone el guion (un número de 8 cifras que empieza por `00`).

### 7.2 La web falsa

Se abre **en Balsa** (sección 7.9) al tocar el enlace `.kvola` en el chat. Barra de dirección con el enlace tal cual (`naranjita.regalos-app.kvola`) y **candado**, y el contenido que pone el guion: el **icono `naranjita`** (el de verdad, copiado), un título (*"¡Feliz aniversario, Naranjita!"*), un texto (*"Verifica tu wallet para recibir tu regalo"*), **doce casillas numeradas** y un botón (*"Recibir mi regalo"*). **Las casillas no dejan escribir**: al tocar una, salen los pensamientos de la ronda 3 y Balsa se cierra. El único naranja es el icono copiado. Lo que la delata no es el aspecto, que es igualito, sino **la dirección** y que **pida las palabras**.

### 7.3 Bluetooth y el instalador del sistema

Hojas del motor que imitan las de Android, sin copiar su diseño exacto:
- **Recibir por Bluetooth:** *"Yosvany quiere enviarte un archivo: Mostrón.apk"* · **Aceptar** / **Rechazar**; al aceptar, *"Archivo recibido"* y el archivo se abre en **Detalles del archivo** (sección 6.1). No gasta datos.
- **El aviso de apps desconocidas** (**Ajustes** / **Cancelar**; Ajustes no activa nada: solo dispara la línea de Pedrito).
- **No hay lista de permisos antes de instalar** (Android 6 o más). **El juego nunca instala el archivo** en el teléfono del jugador.

### 7.4 Apklisto: el sitio web de la ficha

Apklisto sigue siendo **la tienda**. La ficha de una app puede llevar un enlace **Sitio web** que abre su página en Balsa. Desde el 10 de diciembre de 2026, **todas las fichas de apps con web** lo llevan (catálogo común de webs, esquema §2.10.1); en este capítulo, el minijuego 2 usa el de Mostrón (`mostron.kvola`). La ficha **no** enseña el sello: el sello lo publica quien hizo la app, en su web (sección 7.9).

### 7.5 Mostrón: la línea de las disputas

En **Chat › Disputas**, arriba de la lista, una tarjeta fija del motor (gris, con un icono de escudo): *"Solo el árbitro de este chat resuelve tu disputa. No cobra, no te pide tus palabras y no te escribe por otra app. La clave del chat se da solo con el botón de la disputa. Si alguien te escribe sobre tu disputa por fuera de Mostrón, no es de Mostrón."* Sale también, desde ya, en el capítulo 6 si se reprograma Mostrón (no cambia su guion). Mostrón sigue en la 1.0.

### 7.6 Ajustes › Seguridad y el PIN

- Una pantalla nueva en Ajustes: **Bloqueo de pantalla** (*Ninguno* / *PIN*). Con PIN: **seis puntos vacíos** y un teclado del motor **con las teclas en blanco**; cada toque rellena un punto y **no se ve ninguna cifra** (así no se teclea un PIN real). *"Repítelo"* y la línea pasa a *"PIN"*.
- El motor **no guarda ningún PIN**, solo que hay PIN (`pin_set`).
- **Desde ese momento, el PIN se pide al empezar cada capítulo**: la pantalla de bloqueo enseña los seis puntos y se rellenan con seis toques. Dentro del capítulo no se vuelve a pedir. **Sin huella dactilar** (decidido).
- **"Ocultar el contenido de las notificaciones"** solo va en el manual: si se activara, la historia no podría contar nada en la pantalla de bloqueo.

### 7.7 TeVeoTodus: bloquear, reenviar, llamar y el enlace de invitación

- **Bloquear:** menú de tres puntos del chat → **Bloquear** → confirmación. El chat queda con la línea *"Bloqueaste a este contacto."* y no llegan más mensajes de él.
- **Reenviados:** un mensaje puede llevar la marca *"Reenviado"* y el nombre de quien lo escribió primero, con su avatar (el icono copiado de Mostrón).
- **Llamada de voz:** desde el chat o el contacto, **Llamar**. Pantalla de llamada del motor (avatar, nombre, tiempo, **Colgar**); lo que se dice sale como **subtítulos**, línea a línea, y avanza con toques. Sin audio.
- **Entrar con el enlace de invitación:** en un grupo, una línea gris del motor: *"<número> se unió con el enlace de invitación."*
- **Fotos con saldo:** la captura de Yosvany la dibuja el motor (una pantalla de Naranjita con una cifra de sats); el número es del guion.
- **El anzuelo** en el avatar de un Agente ya marcado (sección 5.1).

### 7.8 El teléfono de pruebas de Pedrito

Una hoja del motor con **el marco de otro teléfono** (más viejo y gastado), para que se note que no es el del jugador. Dentro, una detrás de otra, las peticiones que hace la copia al abrirse: diálogos tipo Android (*"¿Permitir que Mostrón acceda a la cámara?"*, *"…te envíe notificaciones?"*, *"…lea tus SMS?"*) y una pantalla de la propia app que manda a Accesibilidad. El jugador **marca** las raras (no contesta "Permitir" ni "No permitir"). `# REVISAR` los textos exactos de Android en español.

### 7.9 Balsa, el navegador

**Aprobado por la persona el 9 de diciembre de 2026.** Una app propia del juego, mínima. **Se llama Balsa** (decisión de la persona, 10 de diciembre de 2026: corto, contundente y sirve para navegar; no se explica en pantalla). Id en el guion: `browser`. Viene preinstalada **desde el Prólogo**, como Mensajes, y su primer uso guiado es en el capítulo 3 (decisión de la persona, 10 de diciembre de 2026). Al abrirla sin más, página en blanco.

- **Qué tiene:** una **barra de dirección** con **candado**, **Atrás** y la página. Al tocar la barra se ve **la dirección entera**, sin recortar. Nada más: ni pestañas, ni buscador, ni marcadores.
- **Qué abre:** las **webs del catálogo común** (`content/web/sites.yaml`, una por app, cada una desde el capítulo en que aparece su app; esquema §2.10.1) y las **páginas que declara cada capítulo** en su guion (sección 13, punto 13), con enlaces entre ellas. **Sin navegación libre y sin cargar webs reales**: nunca sale a internet. Si se escribe a mano una dirección que no está en el catálogo ni en el capítulo: *"No se puede abrir esta página."*
- **Cómo se llega:** tocando un enlace en un chat (E3), el **Sitio web** de una ficha de Apklisto (minijuego 2) o escribiendo la dirección. En este capítulo no hace falta escribir direcciones.
- **Dominios:** todos inventados y acabados en **`.kvola`** (decisión 15 y sección 16.4), **nunca parecidos a dominios reales**. Lo que manda es **lo que va justo antes de la terminación** (`.kvola` en el juego; `.com`, `.org`, `.cu` en la vida real): eso dice de quién es la web. A veces la terminación tiene dos partes, como `.com.cu` o `.gob.cu`: lo que manda es lo que va justo antes de ella. Lo de delante lo pone quien quiere. En `naranjita.regalos-app.kvola` la palabra *naranjita* va delante, pero la web es de `regalos-app`, no de Naranjita. La del Equipo Mostrón es `mostron.kvola`. **El guion no delata nada** (decisión de la persona, 10 de diciembre de 2026): hay falsas sin guion, como `mostronn.kvola` (el ejemplo de Pedrito en el minijuego 2) o `superappsgratis.kvola` (la web de la copia Naranjita Max).
- **El candado sale en todas las páginas**, también en la falsa: es justo lo que enseña (el candado es la conexión cifrada, no la confianza).
- **Páginas de este capítulo:** `naranjita.regalos-app.kvola` (la web falsa, sección 7.2) y `mostron.kvola` (sustituye a la del catálogo) con su página **Descargas** (versión 1.0 y **Sello del archivo**, ocho símbolos). **El sello que muestra el juego es inventado** (lo deriva el motor de un texto fijo): no es la huella de ningún archivo real.
- **Diseño:** propio, sencillo, sin copiar el de ningún navegador real. Icono: `balsa`, por encargar (icono de app del kit).

### 7.10 Naranjita 1.4: la dirección Lightning (heredada del capítulo 6)

**Pasa a la spec 06** (decisión de la persona, 10 de diciembre de 2026): Naranjita 1.4 llega en el capítulo 6, E6b, y allí están sus pantallas, su tabla de funciones y lo que no hace (spec 06, sección 7.12). En este capítulo, la 1.4 **ya está instalada**, con la dirección del jugador (`{ln_address}`) creada; Naranjita no se usa. **Pagar a una dirección** (`ln_address_send`) sigue sin uso (sección 16.2, punto 9). La 1.5 llega en el capítulo 8.

## 8. TuZona en este capítulo

### 8.1 El Historial al empezar

El Historial no se hereda (esquema §13), así que el capítulo **lo vuelve a declarar** con lo del capítulo 6 como **"ayer"** (decidido): el pago a Tocororo, el ingreso de Zunzún y la salida a la abuela, con sus números de operación del capítulo 6 y **sus importes de cada mes** (sección 10), más los dos pagos de servicios de antes. **Hoy no hay nada.** TuZona no mueve dinero en este capítulo.

### 8.2 El comprobante de Daylin

Lo dibuja el motor con el aspecto de los Detalles de TuZona ("Transferencia confirmada"), como el de Sijú (capítulo 6, sección 7.8):
- **Importe:** 2 500 CUP, la venta del capítulo 6, igual en los tres meses (cuadra: *"Copiar un importe es fácil."*). En el guion, `receipt.amount: 2500`.
- **Tarjeta de destino:** `0000 0000 0000 4281`, **completa, sin enmascarar**, **la misma "casi tuya" del comprobante de Sijú** (4281 en vez de 4821; no pasa Luhn).
- **Fecha:** hoy. **Hora:** la calcula el motor: la del teléfono + 12 minutos.
- **No.Operación:** `TZ9034K7781` (inventado, no está en el Historial).
- Banco: Banco Único (el del jugador).
- **Origen, con el nombre de quien paga** (como en EnZona y en el comprobante de Sijú; esquema §2.9.4): **Daylin Sosa Ferrer** (inventado) y la tarjeta `0000 0000 0000 6390` (no pasa Luhn, no se repite). Decidido por defecto en el guion (10 de diciembre de 2026): en Comparar, tocar el nombre da *"Ese nombre no lo puedo comprobar. En mi Historial no sale ningún nombre."* No cuenta como uno de los tres fallos.

## 9. Preguntas dentro de la historia (Faro, Pedrito y Rolando)

Decisiones en el chat (`choices`), sin nota, como en los capítulos 1 a 6. **Sin `questions.yaml`** (decidido). El capítulo 9 ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026): estas preguntas son la comprobación del capítulo. P1 la hace Faro (E1); P2 y P3, Pedrito por Susurro; P4, Rolando por TeVeoTodus (E7; decidido por defecto, sección 16.2, punto 7). Si el jugador falla, quien pregunta repregunta con lo que vivieron y el jugador se corrige; la respuesta no se la da nadie.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E1, Faro | *"¿Y tu número? ¿Dónde lo puede ver un desconocido?"* | En el grupo del barrio: ahí se ve el de todos, y ayer Tía Marta contó que vendí sats ✔ · Me entraron en TuZona · Se lo pasé a los que me compraron | *"El número no se lo diste a nadie. Pero en el grupo del barrio lo ve todo el mundo, y ayer tu tía Marta contó lo de los sats."* · *"Nadie te entró en nada."* |
| P2 | E7, Pedrito | *"Ninguno rompió nada. ¿Qué tenían en común?"* | Prisa, hacerse pasar por alguien y pedirme algo: pagar, devolver o mis palabras ✔ · Que escribían con faltas · Que eran números que no conocía | *"Daylin escribía perfecto. Y el soporte, con las palabras de Mostrón."* · *"Y el del grupo escribía desde dentro del grupo."* |
| P3 | E7, Pedrito | *"¿Y tú, cómo sabes si un mensaje es de verdad?"* | Lo compruebo por mi cuenta: mi banco, mi app, una llamada al número de siempre ✔ · Le pido a quien me escribe que me lo demuestre · Miro si tiene foto y logo | *"Lo que te mande, lo puede inventar. Y una foto se copia."* · *"Compruébalo por un camino que elijas tú."* |
| P4 | E7, Rolando | *"Yosvany ya borró la captura. Pero ¿qué le digo para que no lo vuelva a hacer?"* | Que lo que tiene no se cuenta: así sabe a quién pescar ✔ · Que solo lo enseñe en el grupo del barrio, que es de confianza · Que tape el número de arriba y ya | *"En un grupo lee quien tú no ves. Hoy entró uno con el enlace."* · *"Lo que tienes, no se cuenta."* |

- **Respuesta correcta:** Faro, *"Eso."*; Pedrito y Rolando cierran con su frase (sección 4.7).
- **El orden de las opciones** varía.

## 10. El mes, el indicador y las cifras

- `inherit: [salto]`, mismo mes que los capítulos 1 a 6. `hud: salary` en E1 y E7.
- **El indicador** empieza donde acabó el capítulo 6 (*"Tu dinero"* = 7 074 − la compra del mes) y **no cambia**. El momento final del indicador del capítulo 6 es **`<mes>-compra`** (tras pasar los pesos a la abuela, guion del capítulo 6, `s6-venta`; comprobado en la revisión del 10 de diciembre de 2026).
- **Los pesos de Daylin** son los de la venta del capítulo 6: **2 500 CUP** en los tres meses (la venta es en pesos fijos desde el 9 de diciembre de 2026; los sats cambian con el mes: 4 854 · 4 237 · 3 425).
- **Los importes del Historial de ayer**, por mes: compra a Tocororo **770 / 890 / 1 100**; ingreso de Zunzún y salida a la abuela **2 500** en los tres meses.

### 10.1 Sats del jugador

Canal de 9 800 (capítulo 4). "Hueco" = lo que puede recibir. La comisión de ruta es 0, como en los capítulos 4 a 6.

| Momento | Lightning | Hueco para recibir | Fichas (Marañón) | Cadena |
|---|---|---|---|---|
| Al empezar | **9 293** | 507 | **500** | 0 |
| Al terminar | **9 293** | 507 | **500** | 0 |

**Decidido por la persona (10 de diciembre de 2026):** Tía Carmen repone **lo que el jugador bloqueó en la venta** (`{lock:venta2}`) **al final del capítulo 6** (E6b), a su dirección Lightning. Por eso este capítulo empieza en **9 293 / 507** en cualquier mes, y **no hace falta heredar** ninguna cifra de las órdenes del capítulo 6.

Ningún Agente se lleva nada (decidido). La reposición de Tía Carmen ya fue en el capítulo 6; el capítulo 8 parte de 9 293 / 507.

## 11. Lo que cuenta el manual del alumno (no la historia)

- **Los Agentes son personajes inventados.** Dentro de la historia no llevan etiqueta: los marcas tú con el anzuelo cuando los descubres. Sus números, tarjetas y enlaces no existen: los números empiezan por `00`, las tarjetas son `0000…0000` y los enlaces y las direcciones acaban en `.kvola`. Las webs del juego terminan en `.kvola` (de *¿qué bolá?*), y fuera del juego no existen. Fíjate siempre en lo que va justo antes de la terminación: eso dice de quién es la web. A veces la terminación tiene dos partes, como `.com.cu`: lo que manda es lo que va justo antes de ella.
- **Las señales de una estafa**, con un ejemplo cubano cada una: prisa, se hace pasar por otro, te pide pagar o devolver, te pide las palabras o un código, enlace o archivo, promesas de regalar o ganar, no quiere que compruebes, sabe cosas que contaste, datos que no cuadran.
- **Comprobar por tu camino:** abre tú la app o el banco; **llama tú** al número de siempre; nunca le preguntes al mismo que te escribe.
- **Transferencias "por error":** comprobantes y SMS falsos. Mira la tarjeta, la hora y el número de operación; el remitente de un SMS se puede falsificar; y aunque todo cuadre, **solo vale lo que ves en tu historial**. Si de verdad te llega un dinero por error, no lo devuelvas tú a otra tarjeta: que lo reclame quien lo mandó a su banco. `# REVISAR` con alguien de banca en Cuba cuál es el camino correcto para devolver una transferencia equivocada.
- **"Cambié de número":** a veces se manda a cien números a la vez; otras va **dirigido**, con la foto y lo que tu familia publica en los grupos. Compruébalo con **una llamada al número de siempre** (una voz que conoces, en una llamada que haces tú), o pregunta a otro familiar. Por el chat de siempre no basta: si le robaron la cuenta, ese chat también lo escribe el ladrón. La **pregunta que solo esa persona sabe** es el último recurso: lo que se cuenta en grupos también lo lee el estafador. La foto de perfil se copia. `# REVISAR` si conviene añadir que hoy una voz también se puede imitar con programas, y cómo decirlo sin asustar.
- **Las webs falsas:** llevan el icono y los colores de tu wallet, igualitos, y casi siempre **candado**. Mira **la dirección entera** antes que nada: una letra cambiada, un guion o una palabra de más (`-regalo`, `-soporte`) y ya es otra web. Lo que manda es **lo que va justo antes de la terminación**: `naranjita.regalos.kvola` es de `regalos`, no de Naranjita, aunque ponga *naranjita* delante. Con `.com`, `.cu` o cualquier otra terminación pasa igual (el manual no pone ningún dominio real como ejemplo). Hay letras que se disfrazan de otras (`rn` parece una `m`; la `I` mayúscula y la `l` minúscula son casi iguales en muchas letras; y hay letras de otros alfabetos que son iguales a las nuestras a la vista), así que **mirar la dirección no basta siempre**. **El candado solo dice que la conexión va cifrada**, no quién está al otro lado; y Chrome, desde hace poco, ni siquiera lo enseña. La señal definitiva es otra: **que pida tus palabras**. Las 12 palabras solo se escriben dentro de tu propia wallet, para recuperarla.
- **Los grupos con enlace de invitación:** cualquiera que tenga el enlace entra. Lo que publicas ahí lo lee gente que no conoces.
- **El falso soporte en una disputa:** en Mostro, el resolutor solo habla por el chat de la disputa, dentro de la app; la disputa no cuesta nada. El manual de Mostro lo avisa, parafraseado y sin comillas: si te escribe sobre tu disputa alguien que no es tu resolutor, puede ser un impostor (`# REVISAR` la cita y su sitio). No cuentes en público que tienes una disputa.
- **Apps que te pasan de mano en mano** (por Zapya, por Bluetooth o por chat): pasarse apps no es malo, así se reparte este mismo juego. Lo que hay que hacer es **comprobarla antes de instalarla**: de dónde viene, quién la publica y su **huella SHA-256** comparada **entera** con la que publica el proyecto. La huella se compara con la que publica el proyecto **en su web o su GitHub**, como hace el jugador en Balsa, el navegador del juego; la dirección de esa web, sácala de un sitio de confianza, nunca de quien te pasó el archivo. Ejemplo real: Mostro se descarga de `github.com/MostroP2P/app/releases`, y si el proyecto publica la huella de cada archivo (a veces en un `SHA256SUMS.txt`), se compara con ella (`# REVISAR` si la publica en cada versión); **Mostro no está en la tienda de aplicaciones de Cuba**. Que una copia no se pueda instalar encima de la buena y te pidan "desinstala la vieja primero" es otra señal. El aviso de "apps desconocidas" sale cuando instalas desde una app que no es la tienda (Archivos, la mensajería, el navegador); el permiso se da a esa app, no a la que se instala, y si ya se dio, no sale. No dice que sea mala, dice que lo compruebes tú. **Con qué se calcula:** Android no lo hace solo (en el juego sale en "Detalles del archivo" para simplificar). La huella del archivo se saca con **Termux** o con un **PC**; la **huella del certificado** de una app, con **AppVerifier** (código abierto). `# REVISAR` licencia, de dónde se bajan y si se consiguen en Cuba. **Si alguien entra en la web del proyecto**, puede cambiar el archivo y la huella a la vez: por eso, si el proyecto la publica, compara también la **huella del certificado** (no cambia entre versiones) o usa las **huellas firmadas**. `# REVISAR`: el canal oficial y la huella del certificado de *Despierta* (sin decidir).
- **Permisos raros:** Android no te enseña los permisos al instalar; te los pide al abrir la app o al usar algo. Si una app de sats te pide **leer tus SMS**, **ver y controlar tu pantalla (accesibilidad)** o **ponerse encima de otras apps**: no, y bórrala. Desde Android 13, a las apps que no vienen de la tienda el teléfono les bloquea la accesibilidad ("configuración restringida", `# REVISAR` el nombre exacto): **si una app o una persona te explica cómo quitar ese bloqueo, es estafa**. Pedrito lo enseñó en su teléfono de pruebas, que no tiene nada suyo; tú, si el sello no cuadra, no la instales.
- **Privacidad:** sin KYC no es anónimo; tu tarjeta y tu móvil dicen quién eres. Lo que publicas (saldo, capturas, tus líos, tu familia) es lo que usan para pescarte. Hay apps de mensajería que pueden verlo todo, lo que dices y con quién; para hablar de dinero, una que cifre de punta a punta y pida pocos datos (Susurro en el juego; Signal o SimpleX en la vida real, sección de apps).
- **Cerrojos del teléfono:** bloqueo de pantalla con un **PIN de seis cifras o más**, que no sea una fecha (tu cumpleaños, el de tus hijos) ni `123456`. La huella o la cara son cómodas, pero **te pueden obligar a poner el dedo o a mirar el teléfono**; un PIN tienen que sacártelo. Que las notificaciones no enseñen su contenido con la pantalla bloqueada (`# REVISAR` dónde está en Android). No guardar las palabras en el teléfono (capítulo 3).
- **Lo que no salió en la historia:** facturas falsas (mira el importe y a quién pagas antes de confirmar; capítulo 4), mints falsas y vales ya cobrados (capítulo 5), apps de control remoto y "técnicos" que llaman, y el cambio de SIM para quedarse con tus SMS (`# REVISAR` si se da en Cuba).
- **Lo que el juego simplificó:** los Agentes contestan con guion; nadie pierde nada; el sello tiene ocho símbolos y no 64 caracteres, y el teléfono te lo enseña solo (en la vida real hace falta una herramienta); Balsa solo abre unas pocas páginas del juego; el PIN se rellena con toques, sin cifras, y solo se pide al empezar cada capítulo; la llamada sale con subtítulos; la web falsa no deja escribir.
- **La dirección Lightning** (se explica entera en el manual del capítulo 6, donde se crea; 10 de diciembre de 2026). Aquí, solo **los nombres que se parecen**: lo que va **después de la @** es el servidor (y, dentro, manda lo de justo antes de la terminación, como en las webs); **el nombre de antes de la @ lo elige cada uno**, así que un servidor conocido no dice quién es la persona: `soporte@mostron-ayuda.kvola` no es de Mostrón, `carmen@naranjita…` y `carmen@naranjita-pagos…` son de servidores distintos, y `carrnen` no es `carmen`. Antes de pagar a una dirección, mírala entera. Y el árbitro de una disputa nunca cobra.
- **Un guiño en el barrio** (sección 16.5): al final del manual, con un "si te fijaste" (el cuadrito es opcional), la frase del cuadrito del taller tal cual, entre comillas rectas (*"Ser culto es el único modo de ser libre."*), con su fuente: "Maestros ambulantes", artículo de José Martí en *La América*, Nueva York, mayo de 1884; *Obras Completas*, tomo 8. Dos o tres líneas, con una frase de contexto (el artículo propone maestros que vayan por los campos enseñando). Se copia igual que en `content/canon/quotes.yaml`.
- **Glosario** del capítulo: anzuelo, phishing (en la historia no se dice), comprobante, sello (huella de un archivo), permiso, impostor, bloqueo de pantalla. (**Dirección Lightning**, en el del capítulo 6.)

## 12. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja**, **sin texto** (ni letreros, ni números, ni marcas, ni pantallas con contenido), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente**; los vecinos se reconocen por su seña. **Los Agentes nunca se dibujan.** Luz de lámparas crema pálida, nunca ámbar. Numeración propia del capítulo, desde IMG-001.

**Portada de este capítulo (ya encargada, sin encargo nuevo):** `06-the-plaza/IMG-003` (el anzuelo que baja hacia un teléfono).

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E5 · el taller de Pedrito | Por la tarde, luz de día que entra de lado. Un rincón de la casa de Pedrito convertido en taller: un banco de trabajo de madera gastada con teléfonos abiertos, cables, un soldador en su soporte, una lupa con brazo; en la pared, un inversor y baterías con cables ordenados que suben hacia el techo (los paneles están arriba, no se ven). **Pedrito de espaldas** en su banco: camisa de trabajo con el bolsillo lleno de destornilladores y **gafas de aumento subidas a la frente**, con el elástico visible por detrás. **Yosvany de perfil**, de pie, con su **cubilete de cuero** colgado y su **anillo**, enseñando su teléfono (pantalla apagada o en blanco, sin contenido). Espacio libre en primer plano (las manos del jugador no salen). Nadie de frente. | Ninguno |
| IMG-002 | E7 · portada del capítulo 8 | **Provisional** hasta la spec del capítulo 8. De noche, el banco de trabajo de Pedrito desde arriba en diagonal, bajo una lámpara de luz crema pálida. En el centro, **una cajita pequeña hecha a mano** (una placa electrónica dentro de una carcasa sencilla, con una pantallita y dos botones), que no se parezca a ninguna marca real. **La pantallita da un brillo naranja tenue.** Alrededor, en sombra, herramientas y un trozo de muro de bloques. Sensación de algo pequeño y fuerte. Sin figuras. | El brillo de la pantallita |
| *(kit, id por asignar)* | E2–E3 · avatar de Tía Marta, `sign-marta` | Su seña, como la de los vecinos: un **abanico de mano plegable**, abierto, icono plano gris sobre fondo de color apagado. Es su "foto de perfil" del grupo y la que copia la tía falsa. Debe distinguirse de las señas que ya hay (libreta, taza, jaba de malla, alambre, cubilete, gorra, panel solar). Opcional: `sign-carmen` para el chat de Tía Carmen (un sobre de correo aéreo, sin letras ni sellos legibles). | No |

**Reutilizados (sin encargo):** el icono `naranjita` (avatar de Regalos Naranjita y la web falsa), el icono de Mostrón `mostron` (avatar del falso soporte), `sign-kiko`, `sign-rolando` y `sign-yosvany` (ya están en el kit).

**No se encargan (lo hace el motor):** Balsa y sus páginas, el SMS, el comprobante, la vista Comparar, la web falsa, el aviso de Bluetooth, el instalador, el teléfono de pruebas de Pedrito y sus permisos, la llamada, los sellos, la captura de Yosvany, los avatares genéricos de los Agentes y el anzuelo de los avatares.

**Presupuesto:** 2 viñetas ≈ 300–400 KB. **Icono de Balsa** (`ICON-balsa`, `app/assets/icons/balsa.webp`): se encarga como icono de app del kit. Una balsa pequeña, sencilla, vista de lado o en diagonal, sin letras; que no recuerde al icono de ningún navegador real.

## 13. Cambios necesarios en el esquema

> **Escrito en el esquema el 10 de diciembre de 2026**, con el guion borrador (`content/schema/script.md` §2.9.7, §2.10 a §2.16, §6 "Capítulo 7", §7.4, §12.14, §12.15 y "Capítulo 7" en las reglas). Pendiente en `lint-content` y en el motor. **Lo que cambió respecto a la lista de abajo:**
> - **SMS:** sin línea `sms`. Basta `notify: messages` con `from: "<número>"`.
> - **`hooks`:** los mensajes del Agente son líneas del guion y el minijuego los cita (`messages[].line: <escena>/<línea>`); cada trozo admite `plain` (no se toca), `why` (debajo de la etiqueta), `reply` (respuesta de un trozo inocente) y `think`; además `labels`, `innocent` y `reached`. Las opciones `correct` **terminan** la ronda y lo que sigue lo cuenta el guion con `if` (`daylin_respuesta`, `pregunta_tia`); `browse: <url>` abre la web falsa. `mark_agent` lleva el nombre del contacto (no `true`). **Bloquear** va en el guion (`await: {block: …}`), no dentro de la ronda.
> - **`apk_check`:** pasos `say`, `think`, `open_file`, `try_install`, `tap`, `ask`, `open_site`, `tap_bar`, `open_page`, `compare_seals`, `delete_file`, `test_phone` y `finish`; `guide` con la seña de Pedrito.
> - **Sello:** 8 letras de `A` a `P` (paleta de 16 símbolos del motor).
> - **Llamada:** los subtítulos llevan `call: {with: <contacto>}` y la llamada acaba con `await: hang_up`.
> - **Bluetooth:** `refuse` (líneas si toca Rechazar). **`joined`** lleva también `group`. **`fields`** es `{count, think}`. Nueva **`screenshot`** (la captura de Yosvany).
> - **Contactos:** también `number` (avatar genérico sin `sign` ni `icon`).
> - **TuZona:** además `day: anteayer` y filas de transferencias (`to_card`, `bank`) e ingresos (`income: true`). El comprobante fuera de Mostrón lleva `amount` y `compare`.
> - **Mostrón:** `fallback.disputes` para jugarlo suelto.

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon:** los Agentes usan `agent` con `from`; Pedrito, Yosvany, Rolando y las tías (Carmen y Marta) usan `system` con `from` o `aside`.

1. **App `messages` (SMS):** línea `sms: { from, text }` con `notify: messages`. Lint: `from` es un número de 8 cifras que empieza por `00`.
2. **Minijuego `type: hooks`** ("Los anzuelos"): `chat` (la app y el chat), `messages` (cada uno con `spans`: trozos de texto, y en los que son trampa, `hook: <señal>`), `need`, `compare` (opcional: el comprobante, con `targets: [card, time, op]` y las líneas de cada uno; `card` resalta los dígitos distintos), `choices` (con `correct`, `think` y `set`), `mark_agent: true` y `hints`. Lint: los `spans` de cada mensaje, unidos, dan su `text`; `need` ≤ número de anzuelos; cada `hook` es una de las etiquetas de la sección 5.1.
3. **Minijuego `type: apk_check`** ("El sello"): `file` (`name`, `size`, `origin: bluetooth`, `publisher: null`, `seal`), `official` (la página de `phone.web` con su `seal`), `test_phone` (lista de peticiones de permisos, con `odd: true` en las raras), `need`, `steps` y `hints`. Lint: `seal` del archivo y el oficial tienen 8 símbolos y **son distintos**; las peticiones raras son al menos `need`.
4. **Sello:** `seal` es una cadena de 8 símbolos de una paleta fija del motor (la del capítulo 2, ampliada). Va en un bloque de página de Balsa (punto 13). En `phone.store[]`, campo opcional `website: <url .kvola>` (enlace **Sitio web** de la ficha).
5. **TeVeoTodus:** `forwarded: { from, avatar }` en un mensaje; `link: <url .kvola>`, que abre esa página en Balsa; `await: { block: <from> }`; **llamada** `call: { with: <contacto> }` con sus líneas como subtítulos y `await: { call: <contacto> }`; línea de grupo `joined: { number, via: invite_link }`. Lint: todo enlace del guion acaba en `.kvola`.
6. **Bluetooth:** `bluetooth: { from, file: { name, size } }` (aviso del sistema con Aceptar/Rechazar); `await: { bluetooth: accept }`.
7. **Contactos con avatar copiado:** `phone.contacts` ya admite `icon` (capítulo 3). Nuevo: `copy_of: <contacto>` para la tía falsa (mismo avatar que Tía Marta, que necesita un avatar propio: su seña, `sign-marta`, sección 12).
8. **Ajustes:** `await: { settings: screen_lock }` (se cumple al rellenar y repetir los seis puntos). Variable del motor `pin_set`, que se hereda (sin campo, como las apps). Con `pin_set`, el motor pide el PIN (seis toques) al empezar cada capítulo.
9. **TuZona:** `tuzona.movements[].amount` admite un mapa por mes (`{2026-03: …, 2026-06: …, 2026-09: …}`), y `day: ayer` para lo del capítulo 6. La línea `receipt:` del capítulo 6 (esquema §2.9.4: `card`, `bank`, `from_name`, `from_card`, `time_offset_min`, `op`) admite `compare: true` (botón **Comparar con mi Historial**); la hora del comprobante la calcula el motor.
10. **Mostrón:** el motor añade la tarjeta fija de Disputas (sección 7.5). `await: { app: mostron, screen: disputes }`.
11. **Variables locales:** `devolver_tentado`, `pagar_tia_tentado`, `web_tentado`, `fianza_tentado`, `instalar_tentado` (0/1).
12. **Agentes:** lint: toda línea con `speaker: agent` lleva `from`; el chat de un Agente solo puede tener números `00…`, tarjetas `0000…0000`, enlaces `.kvola` y **direcciones Lightning** (`nombre@dominio`) con la misma terminación del juego, `.kvola` (10 de diciembre de 2026; sección 16.4). El lint reconoce una dirección Lightning en el texto (`[a-z0-9._-]+@[dominio]`) y da error si su dominio no acaba en `.kvola`. Ya está en `tone.md`.
13. **Balsa, el navegador** (app nueva, id `browser` en la lista de apps del esquema): `phone.web.pages[]`, declaradas por capítulo, cada una con `url` (acaba en `.kvola`), `title` y `blocks` (`icon`, `heading`, `text`, `fields: 12` con su `think`, `button`, `seal`, `link: <url>` a otra página declarada). Todas llevan candado (no hay campo para quitarlo). `await: { browser: <url> }` y `await: { browser_bar: <url> }` (tocar la barra y ver la dirección entera). Lint: toda `url` acaba en `.kvola`; todo `link` apunta a una página declarada en el capítulo; ninguna `url` contiene un dominio real conocido (lista en `forbidden-terms.yaml`, `# REVISAR` cómo se mantiene). **Ojo con la lista:** debe llevar dominios completos (`mostro.network`, `github.com`…), **no "mostro" a secas**, porque eso tumbaría `mostron.kvola`.

14. **Naranjita 1.4 heredada** (10 de diciembre de 2026): los campos de la 1.4 y la dirección Lightning se definen en la spec 06 (sección 13, punto 11). Aquí solo hace falta **heredar** del capítulo 6 la versión 1.4 y **la dirección elegida** (`{ln_address}`), y que el `fallback` (jugado suelto) ponga la 1.4 con una dirección por defecto. **Ya no se hereda `{lock:venta2}`**: la reposición fue en el capítulo 6. El lint de los Agentes (punto 12) reconoce la dirección del falso soporte.
15. **La terminación `.kvola`:** decidida el 10 de diciembre de 2026 (sección 16.4). Sustituye al marcador provisional `{DOMINIO}` y a `.invalid`, que ya no se usan. El guion del capítulo 7 ya se puede escribir con ella.

16. **Cuadrito tocable** (guiños, 10 de diciembre de 2026; cambiado el mismo día): E5 lleva `hotspots` con `quote: marti-culto`, `kit: cuadrito-pared` y un `rect` junto a las baterías, que se ajusta con la imagen final (esquema §8.5; ya no la línea `quote`, obsoleta). Pendiente en `lint-content` y en el motor.

**Canon y documentos:**
- **Ya actualizados** (9 de diciembre de 2026): `tone.md` y `characters.yaml` (cómo se distinguen los Agentes), `docs/curriculum.md` (título y fila 7), `docs/game-design.md` (título, NPC y la pregunta abierta, cerrada: **capítulo propio**), y la portada del capítulo 7 en la spec y el guion del capítulo 6 (*"Capítulo 7: Anzuelo"*).
- **Pendiente de decisión:** `glossary.yaml`: añadir **anzuelo** (una señal de estafa en un mensaje), **comprobante** (una imagen de un pago, que no es el pago), **sello** como uso de **huella** para un archivo, **permiso** (lo que una app puede hacer en tu teléfono) e **impostor**. **Phishing** solo en el manual.
- **Entrada `dirección Lightning`:** **hecha el 10 de diciembre de 2026** en `glossary.yaml`, aprendida en el capítulo 6 (E6b), con las notas en `dirección` y el `more` en `factura`.

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona a ritmo normal (tres personas, Android de gama baja). **No hay techo:** la duración es solo una referencia (decisión de la persona, 9 de diciembre de 2026).
- [ ] La historia solo avanza sola en un chat a la vista (pausa de lectura; un toque la acorta); ninguna pantalla muestra cuentas atrás, aunque los Agentes digan "30 minutos" o "solo hoy".
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue la sección 4.8.

**Estafas**
- [ ] Las cuatro rondas tienen al menos un anzuelo de cada tipo entre todas: prisa, se hace pasar por otro, te pide pagar, enlace o archivo, promete regalar, no quiere que compruebes, sabe lo que contaste, no cuadra.
- [ ] En Comparar se tocan la tarjeta que no es la tuya (completa, con los dígitos distintos resaltados), la hora que no ha llegado (calculada por el motor) y el número que no está en tu Historial, y queda dicho que, aunque todo cuadrara, solo vale el Historial.
- [ ] El jugador comprueba a Tía Marta **con una llamada al número de siempre**, no preguntándole al número nuevo ni por el chat.
- [ ] Queda claro de dónde sacó la tía falsa la foto y lo de los sats (el grupo del barrio, el mensaje de Tía Marta).
- [ ] La web falsa se abre en Balsa, lleva el icono de Naranjita, la de verdad, y candado; la delatan la dirección y que pida las palabras; no deja escribirlas.
- [ ] Queda dicho, con la web buena y la falsa, que se mira la dirección entera antes que nada y que el candado solo es conexión cifrada.
- [ ] Mostrón dice, con su propia tarjeta, que solo el árbitro de su chat resuelve la disputa; el falso soporte escribe por TeVeoTodus y cobra.
- [ ] En "El sello", la copia tiene el mismo nombre, icono y versión; el sello se compara entero (empiezan igual) **antes de instalar**, con el que publica el Equipo Mostrón **en su web**, en Balsa; el aviso de apps desconocidas se presenta como "compruébalo tú", no como alarma; los permisos se ven **después**, en el teléfono de pruebas de Pedrito, y se dice "no, y bórrala".
- [ ] Ningún Agente se lleva sats ni pesos; cada tentación se frena con un pensamiento.
- [ ] Ningún Agente pide "la palabra 3" ni repite la escena de Naranjita Max: se recuerdan, no se repiten.

**Dirección Lightning** (la crea el capítulo 6)
- [ ] El capítulo empieza con Naranjita 1.4 y la dirección del jugador heredadas; no se vuelve a crear ni a actualizar.
- [ ] En la ronda 4, la dirección `soporte@mostron-ayuda.kvola` se puede marcar como "No cuadra" y el pensamiento dice que lo que va después de la @ es el servidor, que lo vio con la suya y que el árbitro no cobra.
- [ ] Tía Carmen solo dice que sigue en su número; nadie repone sats en este capítulo.

**Privacidad y seguridad**
- [ ] La tarjeta se enlaza con lo que se pasó por el chat a quienes compraron, y P1 enlaza el número con el *Grupo del barrio*, donde Tía Marta presumió; nadie dice que "hackearon" al jugador.
- [ ] El mensaje de Tía Marta en el grupo, la captura de Yosvany y la disputa de Rolando son lo que usan los Agentes; Pedrito dice la línea de TeVeoTodus; Yosvany y Rolando borran lo publicado.
- [ ] El jugador pone bloqueo de pantalla con PIN de seis puntos rellenados con toques; ninguna pantalla pide teclear cifras reales; no hay huella dactilar.
- [ ] Todo número de un Agente empieza por `00`, toda tarjeta es `0000…0000` y todo enlace acaba en `.kvola`.

**Contenido**
- [ ] Se explican la primera vez: anzuelo, comprobante, sello de una app, permiso, impostor.
- [ ] Nadie comenta el precio de bitcoin.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Nadie nombra el juego, el Simulador ni la práctica; los Agentes no llevan etiqueta de juego en pantalla.
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco, mensajería ni tienda reales en la historia; nada del diseño de Android copiado tal cual.
- [ ] El manual no inventa el canal oficial ni la huella del certificado de *Despierta* (`# REVISAR`).
- [ ] Los Agentes nunca se dibujan; ninguna cara de frente.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

**Técnica**
- [ ] Funciona sin conexión.
- [ ] Jugado suelto: Naranjita 1.4 con 9 293 en Lightning y una dirección por defecto (`fallback`), Marañón con 500 en fichas, Mostrón 1.0 instalada con la disputa del capítulo 6 cerrada (`fallback`), y el Historial de ayer.
- [ ] Balsa solo abre las páginas declaradas, sin salir a internet, y nunca carga una web real; todas sus direcciones acaban en `.kvola` y no se parecen a dominios reales.
- [ ] No se guarda ningún PIN; solo `pin_set`. Con `pin_set`, el PIN se pide al empezar cada capítulo.
- [ ] Si se cierra la app a mitad de una ronda, se retoma al empezar esa ronda.

## 15. Ganchos para capítulos futuros

- **Capítulo 8 (Fortaleza):** Rolando quiere algo más fuerte que el teléfono; Pedrito arma **"una cajita"** (una hardware wallet hecha a mano, como la Jade de bajo coste con ESP32 del currículo). Pedrito podría ser su guía local. El jugador llega con **9 293** en Lightning y **507** de hueco, y con **Naranjita 1.4** (del capítulo 6); la spec 08 ya pasa a la **1.5** y hace sus cuentas desde 9 293 (sección 16.2, punto 10).
- **Capítulo 9 (graduación):** el giro de la semilla que te dan (la **estafa del cebo**) cierra lo de este capítulo: **una semilla que te dan nunca es tuya**.
- **Los Agentes marcados** se quedan con su anzuelo en TeVeoTodus para el resto del juego.
- **El bloqueo de pantalla** (`pin_set`) se hereda, y el PIN se pide al empezar cada capítulo.
- **Balsa:** en el capítulo 8, un **explorador de bloques** del Simulador (ver tu transacción, la mempool y las confirmaciones); en el capítulo 9, **la web oficial de una wallet real**, para descargarla y comprobar su huella (`# REVISAR` entonces cómo encaja con la regla de dominios `.kvola`: ahí el dominio real es lo que se enseña, pero Balsa no lo carga). **Pregunta para la persona, al escribir la spec del capítulo 9:** ¿se admite una excepción a `.kvola` para la web real de esa wallet (declarada y sin cargar), o se enseña con un dominio inventado y el real solo en el manual?
- **Hoja de ruta de Naranjita:** **1.4 = dirección Lightning** (recibir y pagar), desde el capítulo 6. Pagar a una dirección se usa por primera vez más adelante (sección 16.2, punto 9). Mostrón sigue en la 1.0, con la tarjeta de Disputas.

## 16. Decisiones

### 16.1 Decididas

**Heredadas del capítulo 6 y de antes:**
- **La vista "Comparar"** pasa a este capítulo: tarjeta que no es la tuya, hora que no ha llegado, número que no está en tu banco (capítulo 6, decisión 19).
- **El falso soporte durante una disputa** pasa a este capítulo, con la frase del manual de Mostro.
- **Tarjetas** `0000…0000` que no pasan Luhn; **móviles** de 8 cifras que empiezan por `00`; la lista de pagos de TuZona se llama **Historial**.
- **Sijú es una contraparte**, no un Agente (capítulo 6, decisión 12). Daylin sí es `agent`.
- **Sin derrota** en los minijuegos y la historia solo avanza sola en un chat a la vista (regla de ritmo).

**Decididas por la persona el 9 de diciembre de 2026** (tras la revisión de la primera versión):
1. **Título: "Anzuelo"** (antes "El anzuelo"; título cambiado el 10 de diciembre de 2026), carpeta `07-the-hook`. Cuadra con la portada ya encargada (`06-the-plaza/IMG-003`) y con la mecánica, y se aleja de la película. El id interno `agent` del canon no cambia.
2. **Los Agentes, sin etiqueta en pantalla:** `speaker: agent` en el guion, datos que no existen fuera del juego (números `00`, tarjetas `0000`, enlaces `.kvola`), el manual los presenta como personajes y el jugador los marca con el anzuelo. `tone.md`, `characters.yaml`, `curriculum.md` y `game-design.md` ya lo dicen.
3. **Capítulo propio**, que recoge lo repartido: Naranjita Max (capítulo 1), la palabra 3 (capítulo 3), Sijú (capítulo 6). Cerrada la pregunta abierta de `game-design.md`.
4. **Guía local: Pedrito**, por primera vez en persona y dibujado, de espaldas, con seña nueva; queda en Susurro y prepara el capítulo 8.
5. **Nadie pierde nada:** cada tentación se frena con un pensamiento.
6. **La tía de verdad repone los sats de la abuela:** lo que el jugador bloqueó en la venta (`{lock:venta2}`; decidido por la persona el 10 de diciembre de 2026), a la **dirección Lightning** del jugador. **Cambiado el mismo día (decisión de la persona): la reposición pasa al final del capítulo 6** (spec 06, E6b); aquí Carmen solo escribe tras el aviso de Marta. Con el reparto de las tías del 9 de diciembre de 2026, la tía falsa suplanta a Tía Marta y escribe Tía Carmen (Marta la avisa y Carmen escribe por su chat; decidido, sección 16.3).
7. **La tía falsa es dirigida:** sacó la foto y el parentesco (y lo de los sats) del grupo del barrio, y la historia lo explica (secciones 4.2 y 4.3). El pensamiento *"¿La tía? ¿Con sats?"*, que chocaba con el capítulo 6, se cambia.
8. **Se comprueba por llamada** (o voz, u otro familiar), no por el chat de siempre; la pregunta que solo ella sepa, como último recurso, en el manual.
9. **El PIN:** seis puntos rellenados con toques, sin teclear cifras reales; **se pide al empezar cada capítulo**; nada de huella dactilar. El manual: seis cifras o más, sin fechas; la biometría puede ser forzada. "Ocultar el contenido de las notificaciones", solo en el manual.
10. **La app falsa es un Mostrón copiado**, con el mismo nombre, icono y versión. La "versión que no existe" puede ir en el manual.
11. **El sello:** ocho símbolos. ~~La ficha de Apklisto hace de "sitio de quien la hizo".~~ **Sustituido el mismo día por el navegador:** el sello se compara con el que publica la **web del Equipo Mostrón**, como en la vida real (web o GitHub del proyecto); Apklisto queda como tienda. El manual dice que Mostro no está en la tienda de aplicaciones de Cuba. Comparar con la app instalada queda como opción "casi".
12. **La frase de Mostro:** dentro de Mostrón, con nuestra voz; en el manual, literal, entre comillas y con la fuente (`# REVISAR` la cita).
13. **Daylin no se confirma nunca como Sijú:** el jugador lo sospecha y Faro no lo aclara.
14. **La variable `palabra3`** no se usa (ya no existe aquí).
15. **Enlaces `.kvola` y números `00…`** en todo el juego.
16. **El SMS falso:** la historia no dice cómo avisa TuZona; enseña que el remitente se puede falsificar y que solo vale el Historial.
17. **Gancho y portada del capítulo 8:** la cajita de Pedrito, provisional hasta la spec del capítulo 8.
18. **La línea de Pedrito sobre TeVeoTodus** se queda.
19. **Sin `questions.yaml`**. ~~La prueba final usa la pregunta 7 del diagnóstico.~~ El capítulo 9 ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026).
20. **El Historial de TuZona** se redeclara en el capítulo 7 con lo de ayer, con importes por mes.
21. ~~**Naranjita y Mostrón sin versión nueva** (1.3 y 1.0).~~ **Cambiado el 10 de diciembre de 2026** (idea de la persona): Naranjita pasa a la **1.4** con la dirección Lightning, **ya en el capítulo 6** (decisión del mismo día; sección 7.10). Mostrón sigue en la 1.0.
22. **La duración es solo una referencia** (en todos los capítulos): se cuenta con honestidad (hoy ≈ 18:23, sección 4.0; antes ≈ 18:15 con el navegador, ≈ 20:10 con la dirección Lightning y ≈ 17:27 desde que la dirección pasó al capítulo 6) y no se recorta nada por ella.
23. **Un navegador propio del juego** (sección 7.9): barra de dirección, Atrás y unas pocas páginas estáticas por capítulo; sin navegación libre ni webs reales; dominios inventados `.kvola`, nunca parecidos a reales. Enseña a mirar la dirección entera y que el candado solo es conexión cifrada. La web falsa de E3 y la web del Equipo Mostrón se abren en él.

**Aplicado de la revisión del 9 de diciembre de 2026**: el sello se comprueba **antes de instalar** y los permisos se ven **después**, como en Android 6 o más (en el teléfono de pruebas de Pedrito); el aviso de apps desconocidas ya no se llama "alarma"; la tarjeta del comprobante va completa y el motor resalta los dígitos distintos; la hora del comprobante la calcula el motor; Faro ya no dice "no te pueden sacar dinero"; la web falsa lleva el icono de la Naranjita buena; Rolando habla del "árbitro asignado" en Disputas; el archivo llega por Bluetooth; Pedrito sale "por primera vez en persona"; Regalos Naranjita entra con el enlace de invitación; P1 y E1 ya no dicen "solo Sijú" (Zunzún también tenía la tarjeta); el minijuego 2 y el capítulo se han vuelto a contar.

**Aplicado de la segunda revisión**: lo que manda en una dirección es lo que va justo antes de la terminación, y la web falsa usa un subdominio (`naranjita.regalos-app.kvola`); el manual habla de letras disfrazadas y de que la señal definitiva es que pidan las palabras; Android no calcula el sello (simplificación, con herramientas reales en la sección 6.3); Chrome sin candado; "configuración restringida" (antes "ajuste restringido"); web comprometida y huella del certificado; Pedrito pide la copia a Yosvany y Yosvany dice que borró el archivo; Zunzún también tenía el móvil (sustituido el 9 de diciembre de 2026: en el capítulo 6 nadie da el móvil; el número sale del *Grupo del barrio*, sección 4.1 y P1). La excepción de `Apklis` ya no hace falta: los manuales no nombran la tienda real (sección 16.2, punto 6).

### 16.2 Abiertas, cerradas por defecto el 10 de diciembre de 2026

Al escribir el guion borrador, cada punto se cerró con la recomendación de la propia spec. **La persona puede cambiar cualquiera.**

1. **Nombre del navegador**, en la línea crítica de TeVeoTodus pero al revés: este presume de una virtud, enseñarte a dónde vas. Propuestas: **"Pa'dónde"** (¿pa' dónde vas?: te enseña la dirección entera; id `padonde`) · **"MiraBien"** (lo que hay que hacer antes de entrar) · **"Entera"** (la dirección, sin recortar). **Recomendación:** "Pa'dónde". **¿Preinstalado o desde Apklisto?** **Recomendación:** preinstalado, como el navegador de cualquier Android y como Mensajes: ya estaba en el teléfono y este es el primer capítulo que lo usa. Bajarlo de Apklisto añadiría unos 40 s y un paso sin lección. **Decidido por la persona (10 de diciembre de 2026): Balsa** (corto, contundente, sirve para navegar; no se explica en pantalla). Id `browser`. **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** preinstalado. **Decidido por la persona (10 de diciembre de 2026):** preinstalado desde el Prólogo, con Mensajes; primer uso guiado en el capítulo 3.
2. **El teléfono de pruebas de Pedrito** (nuevo en esta versión, para enseñar los permisos sin instalar nada en el teléfono del jugador). Riesgo: que se lea como "instala para probar". **Recomendación:** dejarlo, con la línea de Pedrito *"Bien borrada"* antes y el manual *"tú, si el sello no cuadra, no la instales"*. Alternativa: que Pedrito solo lo cuente con palabras, sin pantalla (más corto, menos claro). **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** se queda, con *"Bien borrada"* antes y la línea del manual.
3. **Tía Marta avisa en el grupo** (*"Si alguien les escribe con mi foto…"*, E3; nuevo, +5 s). **Recomendación:** que se quede: enseña a avisar a los demás. **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** se queda.
4. **El glosario** (anzuelo, comprobante, sello, permiso, impostor). **Recomendación:** añadirlos al aprobar la spec. **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** se añaden al canon al aprobar la spec (no antes; el manual del capítulo ya los explica).
5. **Imitar la voz:** si el manual debe decir que hoy una voz también se puede imitar con programas. **Recomendación:** una línea, sin alarmar, que remita a preguntar a otro familiar. **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** una línea en el manual, sin alarmar, que remite a preguntar a otro familiar.
6. **`Apklis` en el manual:** el manual dice *"Mostro no está en Apklis"* (la tienda real), pero `lint-content` lo marca como error en los manuales. **Propuesta de la revisión:** una excepción en `forbidden-terms.yaml` para nombrar Apklis en el manual (no en la historia, donde la tienda es Apklisto). **Decide la persona;** mientras, no se toca el canon. **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** el manual nombra Apklis para advertir (*"Mostro no está en Apklis"*). En los manuales el lint ya da solo un aviso, no un error, así que no hace falta tocar el canon. **Sustituido (10 de diciembre de 2026, decidido por la persona):** los manuales no nombran la tienda real. Dicen *"Mostro no está en la tienda de aplicaciones de Cuba"*. `forbidden-terms.yaml` no cambia.

7. **El arco de Faro hasta el capítulo 9** (propuesta, 9 de diciembre de 2026, tras la decisión de la persona de que Faro no aparezca en el capítulo 6). Faro se va retirando para que su despedida del capítulo 9 (*"Ya no me necesitas."*) se haya visto venir: **cada capítulo, menos Faro y más jugador**. Este borrador todavía tiene a Faro en E1 y E7 como en los capítulos 1 a 5. **Propuesta:** **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** **se aplica la propuesta**. Faro solo en E1, con lo de ayer contado en una frase, *"Ayer no le escribí a Faro. Hoy sí."* y su despedida *"Yo también fui un número desconocido…"*. E7 sin Faro: P2 y P3 de Pedrito por Susurro, P4 de Rolando; *"Menos datos, menos anzuelos."* lo dice el jugador. Secciones 3, 4.1, 4.7, 4.0 y 9, ya rehechas. Pendiente en el canon: la nota de `guide` en `characters.yaml` ("propuesta, pendiente de decidir con las specs 07 y 08").
   - **Faro, una sola vez: en E1.** Es el día en que escriben al jugador con sus propios datos, y tiene sentido que, con miedo, vuelva a buscarlo. Pensamiento antes de abrir Susurro, opcional: *"Ayer no le escribí a Faro. Hoy sí."* El jugador le cuenta también lo de ayer en una frase (*"Ayer, en Mostrón, uno me mandó un comprobante falso con esta misma tarjeta"*), porque Faro no sabe nada del capítulo 6. Faro hace P1 y deja la pregunta del día: *"¿Quién me escribe, y cómo lo sé?"*. Opcional, para su arco: *"Yo también fui un número desconocido. Por eso nunca te pedí que me creyeras."* (une con el Prólogo y con su lección: no me creas, compruébalo).
   - **E7 sin Faro: lo ordena el jugador con la gente del barrio**, como en el capítulo 6. Recomendación: **Pedrito pregunta por Susurro** (acaba de añadirse en E5; pregunta como quien comprueba: *"Yo no me fío de un archivo…"*) y el jugador explica P2 y P3; P4 (*"Yosvany enseñó su saldo"*) la hace **Rolando**, que también contó su disputa en el grupo y aprendió lo mismo. Las ramas de error, como en el capítulo 6: repregunta con lo que vivieron y el jugador se corrige. *"Menos datos, menos anzuelos."* lo dice el jugador o Pedrito.
   - **Sección 3** (`guide`: solo E1), **Susurro** (Faro en E1; Pedrito desde E5), **sección 9** (P2 a P4 en boca de Pedrito y Rolando) y la **duración** se rehacen si la persona lo acepta.
   - **El manual del capítulo 7** recoge que **lo que cuentas, aunque sea en privado, viaja** (revisión del capítulo 6 sin Faro, 9 de diciembre de 2026). Ejemplo, con lo que sí pasa en el juego: Tía Marta contó tu venta en el grupo, con su mejor intención (cambiado el 10 de diciembre de 2026; antes decía que Rolando se lo contaba a Mayra, y eso no pasa en el juego).
   - **Resto del arco:** en el capítulo 8, Faro **una sola línea al final** (spec 08, sección 17.2, punto 23); en el capítulo 9, vuelve para la puerta (E1) y la despedida (E8). La persona decide.

8. **¿Quién es el árbitro de la disputa de Rolando?** (9 de diciembre de 2026; **replanteada tras la segunda partida del capítulo 6**). Mayra es una usuaria más de Mostrón: no lleva el nodo ni es árbitro, y el árbitro de Timbiriche (el nodo que usa Mayra; antes *La Plaza*, 10 dic 2026) es un desconocido. La antigua opción B (el impostor se hace pasar por Mayra árbitro) **se retira**. Opciones para la persona: **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** **opción A**, árbitro anónimo de Timbiriche, como ya dice la sección 4. Mayra no sale en la estafa.
   - **A. Árbitro anónimo en Timbiriche:** Rolando sigue en Timbiriche con *"el árbitro asignado"*, anónimo, con la balanza, como ya dice la sección 4. Mantiene la lección general de Mostro: casi nunca conoces a quien resuelve tu disputa. No hace falta otro nodo.
   - **Variante de A, con la foto de Mayra como vecina:** el falso "soporte" usa la foto o el nombre de Mayra como "la vecina que sabe de Mostrón" (nunca como árbitro), y el árbitro de verdad sigue siendo anónimo y solo habla en Chat › Disputas. Refuerza el *¿quién me escribe, y cómo lo sé?*, pero carga más a Mayra.

9. **La dirección Lightning** (idea de la persona, 10 de diciembre de 2026). **Cerrado en parte el mismo día:** se crea y se cobra al final del capítulo 6 (spec 06, E6b); los puntos a y d se deciden allí (spec 06, sección 16). Lo que queda: **Decidido por defecto (10 de diciembre de 2026; la persona puede cambiarlo):** (c) pagar a una dirección se usa por primera vez en el capítulo 8 o 9.
   - ~~**a. Elegir nombre o apodo**~~: pasa a la spec 06 (sección 16).
   - **b. El detalle de anzuelo en E4** (la fianza a `soporte@mostron-ayuda.kvola` en vez de una factura; +5 s). **Decidido por la persona** (10 de diciembre de 2026): se queda, apoyado en lo aprendido en el capítulo 6. Aplica lo aprendido allí y la regla de la web de E3 ("lo que va antes de la terminación"). Alternativa: dejar la factura.
   - **c. Pagar a una dirección Lightning** (`ln_address_send`): la 1.4 lo trae, pero **ni el capítulo 6 ni este lo usan**. **Recomendación:** primer uso en el capítulo 8 o 9 (por ejemplo, mandar algo a Tía Carmen o a Pedrito, mirando la dirección entera). (La alternativa de que Tía Carmen diera la suya en E2 ya no aplica: la reposición está en el capítulo 6.)
   - ~~**d. La amiga de Tía Carmen**~~: pasa a la spec 06 (sin nombre y sin salir).
   - ~~**e. Que Naranjita "despierte" al teléfono**~~: **retirado por la persona** (10 de diciembre de 2026). El juego no explica qué pasa con la dirección sin datos; es demasiado detalle.
10. **Número de versión.** La spec 08 usa **1.4** para enviar por la cadena y la hardware wallet, y la spec 09 la hereda. Con la 1.4 antes del capítulo 8 (hoy, en el capítulo 6), **la del capítulo 8 pasa a 1.5** (specs 08 y 09, `apps.yaml`, la auditoría de la librería de apps y `UiStrings.njFeatures`). **Recomendación:** así, porque las versiones van por orden de capítulo. Alternativa: dejar la dirección Lightning para la 1.4 del capítulo 8 (pero Tía Carmen la necesita aquí). **Aplicado el 10 de diciembre de 2026** (tras la revisión): las specs 08 y 09 ya dicen **1.5** para el capítulo 8 y parten de **9 293 / 507** (el capítulo 8 acaba en **2 153 / 7 647**). Falta `UiStrings.njFeatures` en la app y la auditoría de la librería de apps.

### 16.3 Decididas por la persona (9 de diciembre de 2026): las tías

1. **Tía Carmen escribe después de la llamada a Marta** (E2, paso 5; ≈ +7 s): Marta la avisa y Carmen escribe por su chat de siempre (la reposición, desde el 10 de diciembre de 2026, ya fue en el capítulo 6). **Decidido por la persona** (9 de diciembre de 2026).
2. **La tía falsa dice solo "Soy tu tía"**, sin nombre. **Decidido por la persona** (9 de diciembre de 2026); la reconoce por la foto de Marta.
3. **El trato de la tía falsa:** genérico, *"mi niño / mi niña / mi cielo"* según el género, distinto del *"mi amor"* de la Marta verdadera en la llamada (pista para quien se fije). **Decidido por la persona** (9 de diciembre de 2026).

### 16.4 Dominios: la terminación `.kvola` (decidido el 10 de diciembre de 2026)

**Decisión de la persona:** todas las webs y direcciones del juego terminan en **`.kvola`** (de *¿qué bolá?*). Ejemplos: `naranjita.kvola`, `mostron.kvola`, `mostron-ayuda.kvola`, `naranjita.regalos-app.kvola`, `lacola.kvola`, `mint.laesquina.kvola` y la dirección Lightning `tunombre@naranjita.kvola`. Sustituye a `.invalid` y al marcador provisional `{DOMINIO}`.

**Es una terminación inventada:** hoy no existe en internet (no está en la lista de terminaciones de IANA; comprobado con la versión 2026120900, del 9 de diciembre de 2026). Pero no está reservada como `.invalid`: si algún día se crease, alguien podría registrar `naranjita.kvola` o `mostron-ayuda.kvola`, y quien copiase una dirección Lightning del juego en una wallet de verdad llegaría a un servidor real. **Antes de publicar cada versión, hay que volver a comprobar** que `.kvola` no está en la lista de IANA (`https://data.iana.org/TLD/tlds-alpha-by-domain.txt`) **ni entre las solicitudes de la ronda de nuevas terminaciones de ICANN**, que se publican mucho antes de que una terminación se cree. Es un paso fijo antes de publicar. **Riesgo que queda:** los APK viejos siguen circulando de teléfono en teléfono; si un día `.kvola` existiera, esas versiones seguirían mostrando sus direcciones aunque el juego cambie de terminación. Por eso, si aparece una solicitud de `.kvola`, hay que cambiar de terminación cuanto antes.

```yaml
# REVISAR: antes de cada publicación, comprobar .kvola en la lista de IANA y en las solicitudes de ICANN.
```

**Dónde se ha cambiado** (10 de diciembre de 2026): specs 05, 07, 08 y 09; `content/canon/tone.md`, `content/canon/characters.yaml`, `docs/curriculum.md`; `content/schema/script.md`; los guiones de los capítulos 5 y 6 (la mint `mint.laesquina.kvola`) y el manual del capítulo 5 (las webs del juego terminan en `.kvola`, fuera del juego no existen y hay que mirar lo que va justo antes de la terminación). **Cambia en el código:** `tools/lint-content` (regla de las mints y de enlaces y direcciones Lightning) y la app (`blackout_view.dart`, `phone_shell.dart`, el valor por defecto de `story_engine.dart`, el comentario de `maranon_state.dart` y las pruebas `chapter5_test.dart` y `voucher_view_test.dart`). Los `.invalid` de `naranjita_state.dart`, `ln_state.dart`, `invoice.dart`, `naranjita_backup.dart` y `lightning_test.dart` son valores de un `enum`, no dominios: no se tocan.

### 16.5 Un guiño en el taller (decidido por la persona, 10 de diciembre de 2026)

En E5, en la viñeta del taller de Pedrito, un cuadrito en la pared, junto a las baterías (pieza del kit `cuadrito-pared`). **Es tocable y opcional** (cambio de la persona, 10 de diciembre de 2026): ninguna línea lo anuncia y la historia no espera. Si el jugador lo toca, se abre la placa con la frase de José Martí `marti-culto` (*"Ser culto es el único modo de ser libre."*; José Martí, "Maestros ambulantes", 1884) y su firma (`hotspots`, esquema §8.5). Sin comentario. Queda separado del chiste de TeVeoTodus por el minijuego entero. El manual lo cuenta en "Un guiño en el barrio" (sección 11), con un "si te fijaste". Spec: `specs/easter-eggs.md`. Sin imagen nueva de escena; la pieza `cuadrito-pared` del kit es común a los cuadritos. **Duración:** no suma (≈ 18:23).

- **El sitio del cuadrito:** junto a las baterías, no junto a los paneles, porque en IMG-001 los paneles están en el techo y no se ven; en la pared están el inversor y las baterías. El `rect` se elige con la imagen final.

### Imágenes necesarias (resumen)

- **IMG-001** · E5 · el taller de Pedrito: Pedrito de espaldas (gafas de aumento en la frente, destornilladores en el bolsillo) y Yosvany de perfil (cubilete, anillo) con su teléfono.
- **sign-marta** *(kit)* · avatar de Tía Marta: un abanico de mano plegable (opcional `sign-carmen`: un sobre de correo aéreo).
- **IMG-002** · E7 · portada del capítulo 8 (provisional): la cajita hecha a mano en el banco de Pedrito, de noche, con un brillo naranja tenue en su pantallita.
- **ICON-balsa** *(icono de app)* · el icono de Balsa: una balsa pequeña y sencilla, sin letras, que no recuerde a ningún navegador real.
