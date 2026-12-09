# Tono de *Despierta*

Reglas que cumple todo el contenido del juego: guiones, preguntas, manuales y textos de pantalla. Se derivan de [game-design.md](../../docs/game-design.md).

## El enemigo

- **El enemigo es el dinero que se derrite y quien lo controla:** la inflación, la impresión sin límite, los intermediarios, las cuentas congeladas, los pagos bloqueados, las apps que no funcionan, las estafas.
- La política puede aparecer cuando la historia lo pida.
- El humor y la crítica van a cosas cotidianas y reconocibles: la cola del cajero, la app caída, el apagón.

## Marcas y referencias

- **Apps reales:** se pueden nombrar siempre (Mostro, LaChispa, ElCaju, LNbits…). Su logo, su diseño o su código solo se usan dentro del juego **si su licencia lo permite** (y, para el nombre y el logo, su política de marca). Se comprueba antes y se anota en la spec del capítulo.
- Las apps privativas (bancos, mensajería) no lo permiten, así que el juego usa versiones ficticias con nombre, logo y colores propios: **TuZona** para el banco (parodia de EnZona), **QueHay** (WhatsApp), **Susurro** (inspirada en Signal) y **TeVeoTodus** (toDus) para la mensajería, **elTope** (elTOQUE) para la tasa, **Apklisto** (Apklis) para la tienda de apps, y un mapa, unas notas y una cámara propios.
- El arranque recuerda al "despierta" de la película, pero **no se usan nombres, frases literales ni imágenes de la película**.

## Género

- El jugador elige *chico*, *chica* o *prefiero no decirlo*.
- **Todo texto con género tiene tres variantes:** `m`, `f` y `n` (ver [script.md](../schema/script.md)).
- La variante `n` usa frases neutras de verdad, sin "@", "x" ni "e": "te damos la bienvenida" en vez de "bienvenid@".
- El protagonista **nunca se dibuja**: las escenas son en primera persona.

## Seguridad

- **No hay sats reales.** Todo ocurre en el Simulador. El aviso está solo en **Naranjita › Ajustes › Acerca de** (texto del motor: que es una wallet del juego, que los sats son del Simulador y no tienen valor real, y que las palabras son solo para el juego; "No escribas aquí las palabras de una wallet real.") y en el manual; **no lo dicen los personajes** ni sale en las demás pantallas (decidido el 9 de diciembre de 2026: se quitó la banda fija).
- El juego enseña que **la semilla nunca se escribe en una web ni en una app desconocida**. Cuando se escribe dentro del juego, el aviso de que es una app ficticia lo dan "Acerca de" de la wallet y el manual, no los personajes. Además, recuperar en Naranjita solo acepta semillas que generó el propio juego; cualquier otra da "Esas palabras no son de esta wallet."
- Los personajes estafadores (*Los Agentes*) siempre están claramente marcados como parte del juego.

## Inmersión

- **La historia nunca menciona el juego, el Simulador ni la práctica** (decidido el 9 de diciembre de 2026). Ni Faro ni ningún personaje dice "esto es del juego", "son de práctica" o "con sats de verdad". Vale para diálogos, viñetas, avisos y fichas de apps dentro del teléfono.
- Lo que hay que saber fuera de la historia (que los sats no tienen valor, que las cifras son aproximadas) lo dicen textos del motor discretos ("Acerca de" en los ajustes de la wallet, la línea de fuente del indicador) y el manual del alumno.
- Las cifras del indicador (tasas y precios) son **aproximadas**, basadas en fuentes reales; ningún texto las presenta como datos exactos.

## Voz

- Español claro, cercano y sin tecnicismos innecesarios. Cuando aparece un término técnico, se explica la primera vez.
- Frases cortas: se leen en un teléfono.
- Realidad cubana reconocible (CUP, colas, apagones, remesas) sin caricaturizarla.
