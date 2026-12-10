# Tono de *Despierta*

Reglas que cumple todo el contenido del juego: guiones, preguntas, manuales y textos de pantalla. Se derivan de [game-design.md](../../docs/game-design.md).

## El enemigo

- **El enemigo es el dinero que se derrite y quien lo controla:** la inflación, la impresión sin límite, los intermediarios, las cuentas congeladas, los pagos bloqueados, las apps que no funcionan, las estafas.
- La política puede aparecer cuando la historia lo pida.
- El humor y la crítica van a cosas cotidianas y reconocibles: la cola del cajero, la app caída, el apagón.
- **La postura del capítulo 9, "El faro"** (decisión de la persona, 9 de diciembre de 2026): el juego **toma partido por la libertad de la persona sobre su dinero**. Con respeto a quien emigra y a quien se queda, y **sin tibieza**: si la historia lleva política, **los culpables son quienes controlan el dinero** (imprimen la moneda con la que pagan, la derriten, deciden cuánta puedes sacar y te la cuentan en la puerta). La aduana y quienes controlan el dinero se presentan como **abusivos**, según decidió la dirección del juego. Se escribe **con dureza, pero sin insultos ni groserías en pantalla**, sin nombrar a personas reales y mejor con hechos que con discursos (como mucho, una frase política fuerte por personaje). **Nunca se dan instrucciones para engañar un control** (ni esconder dinero, ni mentir, ni burlar una revisión): el mensaje es que lo tuyo viaja contigo, en tu cabeza o en tu chapa. Las cifras y reglas reales de la aduana se comprueban antes de usarlas (`# REVISAR`). Detalle en `specs/09-the-lighthouse.md`, sección 8.

## Marcas y referencias

- **Apps reales:** se pueden nombrar siempre (Mostro, LaChispa, ElCaju, LNbits…). Su logo, su diseño o su código solo se usan dentro del juego **si su licencia lo permite** (y, para el nombre y el logo, su política de marca). Se comprueba antes y se anota en la spec del capítulo.
- **Mostro y Mostrón** (9 de diciembre de 2026): la app P2P del juego se llama **Mostrón**, una parodia que recuerda a Mostro. El equipo de Mostro dio permiso para imitar su **diseño**: la paleta, la disposición de las pantallas y las etiquetas cortas ("Tomar orden", "Fiat enviado", "Confirmar y liberar sats"; pestañas "Comprar BTC" y "Vender BTC", 9 de diciembre de 2026). No cubre ni se usa: su código (AGPL), su archivo de textos, su mascota ni ninguna otra pieza gráfica; el icono de Mostrón es un dibujo propio. Las frases largas se escriben con voz propia. Mostro se nombra en Mostrón › Ajustes › Acerca de y en el manual. Quien dirige el juego es del equipo de Mostro (9 de diciembre de 2026): el nombre Mostrón y su icono propio no necesitan otro permiso.
- **Alias de Mostrón y guiños al equipo de Mostro** (9 de diciembre de 2026): los alias de Mostrón van en español, en minúsculas y con guion, como los de Mostro: un animal de Cuba y un adjetivo que concuerda (*majá-dormido*, *catey-paciente*). Algunos son un **guiño al equipo que hace Mostro**: **siempre** su handle público de GitHub tal cual, en minúsculas, + un animal de la fauna cubana (*grunch-tocororo*, *catrya-zunzún*); nunca van solos. Equipo autorizado por la persona: grunch, catrya, arkanoider, andreadiazcorreia, matobi98 y forte11cuba. Ningún otro handle ni nombre. Es un guiño autorizado por la persona, que es del equipo. Como en Mostro, **el alias sale al azar y le puede tocar a cualquiera**, honrado o no: un guiño no dice nada de esa persona. Por eso Mostrón lo avisa (texto del motor, junto al alias y al tocarlo): el nombre lo genera la app y no es el nombre de nadie ni dice quién es; lo que sí acompaña a la persona es su reputación. **sijú-amable**, el estafador del capítulo 6, tiene un alias **reservado**: no sale en el decorado ni en el minijuego de Mostrón. Formato, reparto y listas: spec 06, sección 7.11.
- Las apps privativas (bancos, mensajería) no lo permiten, así que el juego usa versiones ficticias con nombre, logo y colores propios: **TuZona** para el banco (parodia de EnZona), **QueHay** (WhatsApp), **Susurro** (inspirada en Signal) y **TeVeoTodus** (toDus) para la mensajería, **elTope** (elTOQUE) para la tasa, **Apklisto** (Apklis) para la tienda de apps, y un mapa, unas notas y una cámara propios.
- **Bancos** (decidido el 9 de diciembre de 2026): en Cuba hay tres bancos y, en el juego, **los tres son del mismo dueño**. Se llaman **Banco Único**, **Banco Unido** y **Banco Unánime**: suenan distintos y no lo son. El chiste está solo en los nombres: ningún personaje lo explica, ningún texto nombra a nadie ni usa los nombres de los bancos reales. Salen en TuZona (Recientes, Historial, Detalles, comprobantes). El del jugador es el Banco Único. **Los tres nombres son provisionales** (9 de diciembre de 2026): se usan hasta que la persona elija otros.
- **Plataformas inventadas para criticar:** **Happy Pay** (capítulo 5) es una plataforma de cambio por internet inventada, sátira de los exchanges de custodia: lema *"Paga feliz, paga fácil. No autocustodies, es muy complicado."*, logo "HP" (decidido el 9 de diciembre de 2026: letras grandes y chillonas con destellos, sin naranja; colores que no recuerden ni a la marca de ordenadores HP, sin su azul ni su círculo, ni a plataformas de pago cubanas reales como QvaPay o TropiPay; comprobar sus colores antes de dibujarlo), su "dólar" **HappyT** y su moneda **HappyCoin**. No se parece a ninguna empresa real ni la acusa: **ningún texto, tampoco el manual, dice que Happy Pay o el HappyT imiten a una empresa o una moneda concreta**, ni nombra monedas estables reales.
- **Marcas que no son apps:** **Starlink** se nombra una vez, en el capítulo 5, como burla de Yosvany (*"Cómprate un Starlink. Ah, no, que aquí está prohibido."*): la ironía es que en Cuba no está autorizado (y entrar el equipo está prohibido) y casi nunca hay internet (decisión de la persona, 9 de diciembre de 2026). El juego no lo recomienda, nadie recoge la idea y no sale en imágenes ni pantallas. Cualquier otra marca que no sea una app se consulta antes con la persona.
- El arranque recuerda al "despierta" de la película, pero **no se usan nombres, frases literales ni imágenes de la película**.

## Género

- El jugador elige *chico*, *chica* o *prefiero no decirlo*.
- **Todo texto con género tiene tres variantes:** `m`, `f` y `n` (ver [script.md](../schema/script.md)).
- La variante `n` usa frases neutras de verdad, sin "@", "x" ni "e": "te damos la bienvenida" en vez de "bienvenid@".
- El protagonista **nunca se dibuja**: las escenas son en primera persona.

## Seguridad

- **No hay sats reales.** Todo ocurre en el Simulador. El aviso está solo en **Naranjita › Ajustes › Acerca de** (texto del motor: que es una wallet del juego, que los sats son del Simulador y no tienen valor real, y que las palabras son solo para el juego; "No escribas aquí las palabras de una wallet real.") y en el manual; **no lo dicen los personajes** ni sale en las demás pantallas (decidido el 9 de diciembre de 2026: se quitó la banda fija).
- El juego enseña que **la semilla nunca se escribe en una web ni en una app desconocida**. Cuando se escribe dentro del juego, el aviso de que es una app ficticia lo dan "Acerca de" de la wallet y el manual, no los personajes. Además, recuperar en Naranjita solo acepta semillas que generó el propio juego; cualquier otra da "Esas palabras no son de esta wallet."
- **Los Agentes** (los personajes estafadores) se distinguen así (decidido el 9 de diciembre de 2026, capítulo 7): en el guion siempre son `speaker: agent` con su `from`; **nada de lo que escriben existe fuera del juego** (sus números empiezan por `00`, sus tarjetas son `0000 0000 0000` y cuatro cifras, como todas las del juego, y sus enlaces acaban en `.invalid`, un dominio reservado que no lleva a ninguna web); el manual del alumno los presenta como personajes inventados; y **dentro de la historia no llevan ninguna etiqueta de juego** (inmersión): es el jugador quien los marca con un anzuelo cuando reconoce el engaño.

## Inmersión

- **La historia nunca menciona el juego, el Simulador ni la práctica** (decidido el 9 de diciembre de 2026). Ni Faro ni ningún personaje dice "esto es del juego", "son de práctica" o "con sats de verdad". Vale para diálogos, viñetas, avisos y fichas de apps dentro del teléfono.
- Lo que hay que saber fuera de la historia (que los sats no tienen valor, que las cifras son aproximadas) lo dicen textos del motor discretos ("Acerca de" en los ajustes de la wallet, la línea de fuente del indicador) y el manual del alumno.
- Las cifras del indicador (tasas y precios) son **aproximadas**, basadas en fuentes reales; ningún texto las presenta como datos exactos.

## Voz

- Español claro, cercano y sin tecnicismos innecesarios. Cuando aparece un término técnico, se explica la primera vez.
- Frases cortas: se leen en un teléfono.
- Realidad cubana reconocible (CUP, colas, apagones, remesas) sin caricaturizarla.
