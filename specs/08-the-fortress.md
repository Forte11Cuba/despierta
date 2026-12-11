# Spec del capítulo 8: "Fortaleza"

> **BORRADOR, séptima versión del 10 de diciembre de 2026, con un retoque. No aprobado.** **Retoque del mismo día** (sección 17.8): la persona decidió que el capítulo 9 enseña **la contraseña extra de señuelo**; aquí Pedrito solo la anuncia con una línea (E2), se quita el PIN de borrado del manual, y "Sin configurar" enseña Dispositivo (Ajustes, Información). Duración: +0:05 (≈ 38:52).
>
> Aplica entera la revisión de la sexta versión (problemas 1 a 19, sus `# REVISAR` y los documentos), las cuatro decisiones de la persona sobre ella (la VPN no cuenta como burlar un control; los nombres del programa real, solo en la fila Jade de "Proyectos reales" del manual; la contraseña extra, mejor varias palabras al azar; y, en el capítulo 9, "lo que no llevas, no te lo pueden pedir") y Balsa preinstalada desde el Prólogo, con su catálogo común de webs. Detalle en la sección 17.7. **La duración no cambia.**
>
> **Sexta versión** (10 de diciembre de 2026). Aplicó entera la revisión de la quinta versión (problemas 1 a 16 y los `# REVISAR` que cerró), las decisiones de la persona del mismo día sobre esa revisión y la paleta de la pantallita (sección 17.6). Lo más importante:
> - **La contraseña extra es obligatoria.** Antes se llamaba "palabra extra" y era opcional (decisión D3, que se quita). Se llama como en el manual del capítulo 3. La elige y la escribe el jugador en la cajita: minúsculas, **de 8 a 16 letras**, y ninguna de las 12 palabras. Pedrito: *"Que sea larga y que no tenga que ver contigo. Ni tu nombre ni tu fecha."* Se apunta en un papel, aparte de la chapa, y si el jugador la olvida el juego le enseña *"el papel donde la apuntaste"*.
> - **Con PIN no se borra nada; sin guardar, Restablecer.** Restablecer también desactiva la contraseña extra, así que Pedrito enseña a volver a activarla (≈ 0:20). El PIN olvidado solo sale en el diálogo, en el taller: Rolando pregunta y Pedrito contesta que la chapa lo recupera todo.
> - **"Dos botones":** una palabra a mano, la línea *"Cinco minutos después."* y las otras once ya están escritas.
> - **Los botones, fieles al programa real:** arriba, la opción anterior; abajo, la siguiente; los dos a la vez, elegir. En las páginas de palabras, los dos a la vez pasan de página.
> - **El sello es el del código:** Pedrito bajó el código, comparó su sello y armó él mismo el programa, sin el Bluetooth.
> - **El servidor que no contesta:** *"Puede estar caído, o que desde aquí no lo dejen pasar, o que necesites una VPN."* Rolando no cierra su historia aquí.
> - **Paleta "Latón"** para la pantallita (sección 8.1), el logo de Llavecita solo al encender y la dirección que se comprueba empezando en ✗.
> - **Sin referencias al código en la spec.** La sección 8.0 dice cómo funciona la cajita. Se comprobó contra el firmware de un proyecto libre de hardware wallet. Las referencias al código no van en esta spec.
> - **Títulos:** este capítulo es "Fortaleza"; el 9, "Faro"; el 3, "El poder de las palabras".
> - **Duración recontada: ≈ 39 minutos** (sección 4.0).
>
> **Versiones anteriores, en resumen.** La primera y la segunda (9 de diciembre de 2026) trajeron la cajita, la chapa, la cola y Acelerar, y se revisaron (sección 17.1). La tercera (10 de diciembre) hizo de la cajita **una placa de unos 10 dólares** con **un programa libre**, unida al teléfono **por cable**, y añadió la búsqueda en **Balsa** (sección 17.4). La cuarta trajo **las dos maneras** de la cajita, con PIN y sin guardar, y el minijuego "Dos botones" (sección 17.5). La quinta decidió que **las dos maneras valen** (D2), que no hay borrado forzado, que el PIN se pone al conectar y que la cajita se acerca todo lo posible al programa real.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/08-the-fortress/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 7; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Lo que se hereda del capítulo 7** (borrador, sin aprobar): Naranjita **1.4** (con la dirección Lightning del capítulo 6; cambiado el 10 de diciembre de 2026, antes del capítulo 7) con su canal de 9 800 (**9 293** de tu lado, **507** de hueco), **0** en la cadena y **Enviar › On-chain en gris** (*"Llega en una versión próxima."*); **500 sats en fichas** de La Esquina en Marañón; Mostrón 1.0; **bloqueo de pantalla con PIN** (`pin_set`: el PIN se pide al empezar el capítulo); Pedrito en los contactos de Susurro; los Agentes marcados con su anzuelo; **Balsa, el navegador** (preinstalada desde el Prólogo; primer uso guiado en el capítulo 3). El gancho: Rolando quiere *"algo más fuerte que el teléfono para guardar lo mío"*, y Pedrito: *"Mañana pásense por el taller. Estoy armando una cajita."* De capítulos anteriores: la lección de Rolando, que **pagó por la cadena con la comisión más baja y se quedó en "Pendiente"** (capítulo 4, en el taller de Tomás), la caja fuerte de dos llaves de Tomás (capítulo 4), el portal de Rolando con los cuadernos y los dados (capítulo 2), y las promesas de los manuales: el capítulo 2 dejó la **mempool** para aquí; el 3, **las placas de metal, los repartos bien hechos de la semilla y qué dejar dicho por si faltas**; el 4, **cómo acelerar un pago atascado**.

## 1. Resumen

Al día siguiente del capítulo 7, el jugador y Rolando van al taller de Pedrito. **La cajita** es una **hardware wallet** hecha a mano: **una placa de unos 10 dólares**, de las que se venden para cualquier invento, con una pantallita, dos botones (arriba, la opción anterior; abajo, la siguiente; los dos a la vez, elegir) y un puerto para el cable, y dentro **un programa libre** de hardware wallet. Sin internet y sin Bluetooth: Pedrito armó el programa sin él. **El cable** le da corriente y lleva y trae el pago que se firma; **las 12 palabras nacen dentro y no salen nunca**, tampoco por el cable. El teléfono solo puede *mirar* lo que hay en ella. El programa tiene **dos maneras**: **con PIN**, que guarda las palabras dentro, cerradas, y para abrirlas el teléfono pregunta a un servidor por internet; y **sin guardar**, que no necesita a nadie, pero hay que escribirle las palabras cada vez. Y en las dos, **la contraseña extra**: la inventa el jugador, no va en la chapa y, sin ella, las 12 palabras abren otra wallet, vacía. Ese mismo día llega **Naranjita 1.5**, que por fin deja **enviar por la cadena** (*"Por la cadena, a una dirección."*) y **usar una hardware wallet**.

1. **La mañana.** Pantalla de bloqueo con el PIN (seis toques). Apklisto avisa: **Naranjita 1.5**, *"Guardar con una hardware wallet"*. Pedrito: *"Las cajitas están listas."* Por curiosidad, el jugador busca *hardware wallet* en **Balsa**: tres tiendas, tres aparatos, **de 40 a 320 dólares**, y ninguna manda a Cuba. *"La más barata, meses de salario."* · *"Esto es para quien tiene dinero."* Se lo dice a Pedrito, que contesta: *"¿Y quién te dijo que la compré? La tuya costó más o menos lo que un cartón de huevos."* Faro pregunta qué va a guardar ahí y qué va a dejar en el teléfono (P1): **en el teléfono, lo del día; en la fortaleza, lo que ahorras.**
2. **El taller.** Pedrito pone dos placas en el banco, una para Rolando y otra para el jugador. *"Diez dólares. Y el que me la vendió no sabe para qué es."* Lo que la hace fortaleza **es el programa**, y es libre: el jugador mira en Balsa **la web de quien lo hace** (dirección entera, la lista de placas que sirven, **el sello del código** y lo que **no** protege). Pedrito bajó ese código, comparó su sello y armó él mismo el programa. Pregunta por qué fiarse de una placa de diez dólares (decisión D1) y, cuando Rolando pregunta si es igual de buena que las caras, contesta **con los límites**: *"Para un ladrón de guagua, sí. Para alguien con aparatos y tiempo, no."* Cuenta **las dos maneras** de usarla. Rolando pregunta qué pasa si un día se le olvida el PIN, y Pedrito: tres intentos malos borran lo guardado, pero **la chapa lo recupera todo**. Hoy, la cómoda, con PIN. Y **la contraseña extra**, en las dos: la inventa el jugador, larga y que no tenga que ver con él, no va en la chapa y se apunta en un papel aparte. *"Las palabras nacen hoy, delante de ti."* Rolando espera fuera. **Minijuego 1, "La cajita":** activar la contraseña extra, crear la wallet y ver las 12 palabras **en la pantallita**, cuatro por pantalla, nunca en el teléfono, **y sin que nadie más las vea** (Pedrito se da la vuelta). **Minijuego 2, "La chapa":** las palabras se estampan con punzones en **una chapa de acero** sujeta en el tornillo de banco, **las cuatro primeras letras de cada una**, en orden. Se comprueba la chapa en la cajita (cuatro rondas: falta una palabra y se elige entre seis). El jugador escribe su contraseña extra en la cajita y la apunta **en un papel aparte**. Después se **conecta** la cajita a Naranjita con el cable: **ahí se pone el PIN**, y el teléfono pregunta al servidor; la cajita le pasa **solo lo que deja mirar**.
3. **Guardar.** Naranjita › Enviar › On-chain › **a la dirección de la cajita**; antes de enviar, Naranjita le pide a la cajita que enseñe su dirección y lo pegado se compara **con la pantallita** (principio, medio y final). *"Pedrito: Con mucho, se prueba primero con poco. Hoy, con esto, vale."* Antes de elegir la comisión, el jugador mira **la cola** (la mempool) en Balsa: hoy hay poca. **Sin prisa: la baja.** Entra en el siguiente bloque. Rolando hace lo mismo más tarde, también con la baja: *"Esta vez no hay turbina esperando."*
4. **Probar que se puede sacar.** *"Una cajita de la que nunca has sacado, no sabes si te deja sacar."* **Minijuego 3, "La firma":** Naranjita prepara el pago y se lo pasa a la cajita por el cable; la cajita, que se cerró sola al rato sin usarla, pide el PIN y la contraseña extra, **enseña en su pantallita a dónde va de verdad**, el jugador lo firma con los dos botones a la vez y la firma vuelve por el cable a Naranjita, que lo envía. Antes, Pedrito le pone **una trampa en su teléfono de pruebas**: la copia de Mostrón de ayer **cambia la dirección al copiar**. El teléfono miente; la cajita, no. El jugador manda 1 000 sats de vuelta a Naranjita, **con la baja**, sin volver a mirar la cola.
5. **La tarde.** La cola se había llenado a mediodía. El pago de prueba sigue **Pendiente**, y el de Rolando también. *"La miré esta mañana, no ahora."* *"¿Otra vez Pendiente?"* Faro: ¿quién decide qué entra en el bloque? (P2).
6. **El portal, de noche.** Se fue la corriente. En el portal de Rolando, Mayra saca los cuadernos del capítulo 2: **minijuego 4, "La subasta de la mempool"**. La página tiene sitio para pocas líneas. Primero el jugador es **quien escribe la página** y elige qué pagos meter: **se cobra por espacio, no por importe**. Después es **quien paga**: ¿cuánto ofrecer para entrar? Y al final, **"Subir la oferta"**: el mismo pago, con más comisión, sustituye al viejo. En esta cola no hay "último": entra el que más paga por su sitio.
7. **La cajita no abre, y acelerar o esperar.** Volvió la corriente. Rolando escribe que su cajita no abre. La del jugador, tampoco: el PIN está bien, pero **el servidor no contesta**. Nada se ha perdido, y no se gastó ningún intento. Pedrito, por Susurro: *"Puede estar caído, o que desde aquí no lo dejen pasar, o que necesites una VPN."* · *"Por eso la mía no guarda nada."* **Minijuego 5, "Dos botones":** la cajita, **sin guardar**. El jugador escribe la primera palabra de la chapa con los botones (arriba, abajo, los dos a la vez); *"Cinco minutos después."*, las otras once ya están escritas; y después, la contraseña extra. De vuelta en Naranjita, en la tarjeta de la cajita (quien envía), el pago de prueba tiene un botón **Acelerar**. El jugador elige: acelerar (firmar otra vez en la cajita, con más comisión) o esperar (no hay prisa). Las dos valen. Después decide cómo deja la cajita desde mañana (D2), y **las dos respuestas valen**: **con PIN**, la cómoda, sabiendo ya de quién depende, y no se borra nada; o **sin guardar**, y entonces le quita lo guardado con **Restablecer** y vuelve a activar la contraseña extra, que Restablecer también quita. Rolando espera. Y piensa en su hijo: ¿y si un día falta? Le escribe **una carta sin las palabras**: que existe la cajita, dónde está la chapa y a quién preguntar. El jugador decide dónde guarda su chapa, **lejos de la cajita**, y su papel, **lejos de la chapa**. Pasadas las once, la cola baja y entra lo que quedaba pendiente.
8. **Faro lo ordena y cierre.** P3 a P5. *"La cajita se puede romper. La chapa no se puede enseñar."* Gancho del capítulo 9.

**Duración:** contada paso a paso, **≈ 39 minutos** sin guardar y acelerando; **≈ 38** con PIN (sección 4.0). En la quinta versión eran ≈ 36:40 con palabra extra; en la cuarta, ≈ 33; antes de las dos maneras de la cajita, ≈ 29; y antes de la escena de Balsa, ≈ 27. Es el capítulo más largo. **La duración es solo una referencia** (decisión de la persona, 9 de diciembre de 2026): no hay máximo y no se recorta nada por ella. Las versiones mínimas de los minijuegos son solo un respaldo del motor.

**El mes se hereda** (`salto`). Ninguna cifra de este capítulo depende del mes: no se mueven pesos.

**Regla de ritmo:** la del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro. **Los bloques llegan con el guion** (línea `block`), no con un reloj. Las únicas esperas son de interfaz (≤ 1 s).

**Inmersión:** nadie nombra el juego, el Simulador ni la práctica. La cajita, la chapa y la cola son de verdad dentro de la historia. **Nadie nombra el programa real** en que se inspira la cajita: sus textos se traducen y se adaptan, con voz propia.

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
7. **Sabe que las palabras de una hardware wallet tienen que nacer delante de ti, sin que nadie más las vea, y que también se confía en su programa:** una que te llega con palabras ya escritas o "ya configurada" es de otro; el programa, **libre** (su código es público y cualquiera lo puede leer y revisar), sacado **de la web de quien lo hace** (dirección entera) y **con su sello comprobado**, o armado por uno mismo desde ese código, después de comprobar el sello del código. *Se comprueba:* E2 (Balsa, líneas de Pedrito, decisión D1), minijuego 1 (paso 3), manual.
8. **Hace un respaldo duro y lo guarda bien:** en metal, en orden, con las cuatro primeras letras de cada palabra (bastan: no hay dos palabras de la lista con esas cuatro letras iguales); comprobado; **lejos de la cajita** y en un sitio seco que solo sabe él. **La cajita sola no le sirve a un ladrón normal** (con PIN, sin él no abre; sin guardar, no tiene nada dentro). **La chapa sola, sin la contraseña extra, abre otra wallet, vacía**, pero igual se esconde: una contraseña corta o que tenga que ver contigo se adivina (objetivo 14). *Se comprueba:* minijuego 2, E7, P3, P4.
9. **Deja dicho lo necesario por si falta, sin las palabras:** que existe la wallet, dónde está la chapa y a quién preguntar. *Se comprueba:* E7 (la carta de Rolando).
10. **Prueba antes de confiar:** antes de guardar de verdad, comprueba que puede sacar. *Se comprueba:* minijuego 3.
11. **Sabe que la autocustodia no es solo para quien tiene dinero:** las hardware wallets de tienda cuestan meses o años de un salario cubano (y muchas no llegan a Cuba), pero hay **programas libres** que convierten **una placa barata** en una hardware wallet. *Se comprueba:* E1 (Balsa y la respuesta de Pedrito), E2 (decisión D1), manual.
12. **Conoce los límites de una cajita casera, sin adornos:** para a un ladrón normal, pero **no lleva un chip de seguridad** ni arranque seguro: alguien que la tenga en sus manos, con aparatos y tiempo, podría ponerle un programa trucado, que se quede con las palabras la próxima vez que se las escribas, o intentar sacar las que guarde dentro. Por eso no se presta ni se deja por ahí, se mira que siga siendo la tuya, y si te la quitan, se mueven los sats con la chapa y la contraseña extra. *Se comprueba:* E2 (Rolando y Pedrito), E7 (Pedrito), P3, P4, manual.
13. **Conoce las dos maneras de usar la cajita y elige con criterio.** **Con PIN** es cómoda (las palabras se quedan dentro, cerradas), pero para abrirla el teléfono tiene que preguntar a un servidor por internet: si no contesta, no abre aunque el PIN esté bien. **Sin guardar** no depende de nadie ni deja nada dentro si te la quitan, a cambio de escribirle las palabras con dos botones cada vez. **Las dos valen**; lo cómodo depende de alguien más. *Se comprueba:* E2 (las dos maneras), E7 (la cajita no abre, minijuego 5, D2 y Restablecer), manual.
14. **Sabe qué es la contraseña extra (la *passphrase*) y su precio.** **La inventa uno mismo**, no te la da nadie, **no va en la chapa** y se apunta en un papel, lejos de la chapa. Tiene que ser **larga y no tener que ver con uno** (ni el nombre ni la fecha), porque quien encuentre la chapa puede probar las fáciles. Las 12 palabras con la contraseña extra abren tu wallet; **sin ella, o con una letra distinta, abren otra wallet, vacía, y nadie te avisa**. Protege la chapa si alguien la encuentra; si la olvidas, pierdes lo tuyo aunque tengas la chapa. Y si se restablece la cajita, hay que volver a activarla. *Se comprueba:* E2 (Pedrito), minijuegos 1, 3 y 5 (escribirla), E7 (dónde va el papel y volver a activarla tras Restablecer), P3, P4, manual.
15. **Sabe que la chapa lo recupera todo** (con el papel de la contraseña extra). Si olvida el PIN, **tres intentos malos borran lo guardado**; si el servidor no contesta, no abre; si la cajita se rompe o se pierde: en los tres casos, **con las 12 palabras y la contraseña extra** se vuelve a abrir la wallet, en esta cajita o en otra. *Se comprueba:* E2 (Rolando pregunta y Pedrito contesta), E7 (la cajita no abre y minijuego 5), P3.

**Fuera del alcance** (solo el manual, o más adelante): **multifirma** para guardar (varias llaves, por ejemplo dos de tres; recuerda la caja de dos llaves de Tomás), **SLIP-39** (repartir la semilla en partes), la contraseña extra hecha con palabras de la lista, **CPFP** (que quien recibe acelere), **consolidar** pagos pequeños, **montar un nodo propio**, **instalar de verdad el programa en una placa** (hace falta un ordenador; manual), **firmar por QR sin cables** (las placas con cámara cuestan más; manual), comprar una hardware wallet de tienda y comprobar su programa, la **graduación** y la semilla con premio (capítulo 9). **La contraseña extra de señuelo** (otra contraseña que abre una wallet pequeña, para quien te obligue): solo se anuncia aquí (E2, Pedrito); se enseña en el capítulo 9 (decisión de la persona, 10 de diciembre de 2026; `tone.md`). El **PIN de borrado** no sale ni en la historia ni en el manual. **Vender o comprar por la cadena con Mostrón: no** (Mostro solo funciona por Lightning; sección 17.1). **El juego no da precio de bitcoin** ni dice que vaya a subir.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 8 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja; sus manos, sí, con variante por género (esquema §8.0). |
| `guide` | **Faro**, en Susurro: E1, E5 y E8. |
| `system` | Narración de viñetas, avisos y voces con su nombre delante, sin raya (*"Pedrito: …"*). Con `from`, Pedrito en Susurro y Rolando, Mayra y Yosvany en TeVeoTodus. Con `aside`, Pedrito durante los minijuegos 1 a 3 y Mayra en el 4. |

Sin personajes nuevos en el canon.

**Pedrito** (**guía local**, como en el capítulo 7): el de los paneles solares, el de la mint La Esquina y el taller. Práctico y desconfiado con método: *"No te fíes de mí. Fíate de lo que puedes comprobar."* Armó las dos cajitas con **dos placas de unos 10 dólares**, de las que se venden para cualquier invento, y **un programa libre**: bajó el código de la web de quien lo hace, **comparó el sello del código** y armó él mismo el programa, **sin el Bluetooth ni el modo de pruebas** (secciones 8.0 y 8.3). **La suya la usa sin guardar nada**, pero deja que el jugador empiece por la manera cómoda y lo descubra solo. Habla de lo barato con orgullo y de los límites sin esconderlos. Habla en viñetas y en `aside`. **En las viñetas solo se ven sus antebrazos por el borde** (regla de los personajes que hablan contigo: camisa de trabajo arremangada, un destornillador pequeño). **Mientras salen las palabras de la cajita y se estampa la chapa, está de espaldas** y habla sin mirar. Avatar `sign-kiko` (id interno del kit; no cambia, como los demás ids internos).

**Rolando** (taza de peltre; manga de cuadros): el que pidió *"algo más fuerte que el teléfono"*. Guarda lo que compró en Mostrón. Vuelve a elegir **la comisión más baja**, y esta vez está bien: no tiene prisa. Su pago se queda Pendiente toda la tarde y entra por la noche. En el taller pregunta **qué pasa si un día se le olvida el PIN**. **Prepara su cajita después del jugador, a solas**: mientras el jugador ve sus palabras, Rolando espera fuera, en el portal del taller. Esa noche su cajita **tampoco abre**, y su historia no se cierra aquí: Pedrito se la mira al día siguiente, y en el capítulo 9 Rolando cuenta en una línea que Pedrito se la dejó como la suya. Escribe la carta para su hijo, el que le mandó los 100 dólares (capítulo 5). En las viñetas, solo su antebrazo con la manga de cuadros y su taza.

**Mayra** (la de los cuadernos del capítulo 2): monta "La subasta" en el portal y explica sin mandar. **Mercy** y **Yosvany**, en el portal. Yosvany pregunta lo que nadie se atreve: *"¿Y si ofrezco cero?"*

**Voz de Faro:** la de siempre. Pregunta, no explica de más. Nunca habla de sí con género.

**Variantes de género** (ejemplos):
- Pedrito: *"Mira, muchacho."* (`m`) / *"Mira, muchacha."* (`f`) / *"Mira tú."* (`n`).
- Pedrito: *"¿Prisa por mandarte a ti mismo?"* (`m`) / *"¿Prisa por mandarte a ti misma?"* (`f`) / *"¿Prisa por mandar a tu propio teléfono?"* (`n`).
- Rolando: *"Tú que ya sabes de esto, mijo…"* (`m`) / *"…mija…"* (`f`) / *"Tú que ya sabes de esto, {nombre}…"* (`n`).
- Pensamiento: *"Estoy seguro."* (`m`) / *"Estoy segura."* (`f`) / *"No tengo dudas."* (`n`).

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Naranjita | **1.4 → 1.5** (E1, desde Apklisto) | **Enviar › On-chain** activado; la comisión con `sat/vB`; **Acelerar**; **hardware wallet** en modo **solo mirar** y firma por el cable (sección 9). |
| Apklisto | Instalada | E1: la actualización a la 1.5. |
| **Balsa**, el navegador (id `browser`) | Preinstalada desde el Prólogo (primer uso guiado en el capítulo 3) | E1: **la búsqueda** *hardware wallet* y **tres tiendas** con sus precios (sección 9.7). E2: **la web del programa libre** de la cajita (`llavecita.kvola`, sección 9.7). E3 a E5: **La Cola** (`lacola.kvola`), un explorador de bloques: la mempool, tu pago y sus confirmaciones (sección 9.6). |
| Susurro | Instalada | Faro (E1, E5, E8) y Pedrito (E1 y E7, cuando la cajita no abre). |
| TeVeoTodus | Instalada | Rolando (E5, E7, E8), *Grupo del barrio* (Mayra convoca el portal, E5). |
| Marañón | 500 sats en fichas | Sin uso; Pedrito y Faro la nombran (el bolsillo). |
| Mostrón | 1.0 | Sin uso. |
| Ajustes | Instalada | Sin uso nuevo. El PIN del teléfono se pide al empezar (`pin_set`). |

**No son apps** (las dibuja el motor):
- **La cajita** (sección 8): un **segundo aparato** que sale junto al teléfono, como el teléfono de pruebas de Pedrito del capítulo 7: una placa con pantallita, dos botones y un puerto USB-C, **unida al teléfono por un cable**. Tiene su propia pantalla de PIN, su menú y su teclado de dos botones (arriba, la anterior; abajo, la siguiente; los dos a la vez, elegir; sección 8.1). **No tiene cámara.**
- **La chapa** (minijuego 2): una chapa de acero con doce filas numeradas, los punzones y el martillo.
- **El papel de la contraseña extra** (minijuegos 1 y 5): un papelito con la contraseña escrita a mano, que dibuja el motor.
- **El teléfono de pruebas de Pedrito** (minijuego 3), el del capítulo 7.
- **Los cuadernos y los papelitos** del portal (minijuego 4), como en el capítulo 2.

## 4. Flujo completo

```
E0 Pantalla de bloqueo: PIN del teléfono (seis toques)
E1 La mañana: Apklisto → Naranjita 1.5 (Novedades; Enviar › On-chain ya se puede tocar) → Pedrito: "Las cajitas están listas" → Balsa: buscar "hardware wallet" → tres tiendas, de 40 a 320 USD, sin envío a Cuba ("esto es para quien tiene dinero") → Susurro a Pedrito: "La tuya costó más o menos lo que un cartón de huevos" → Faro: P1 (qué guardar dónde)
E2 El taller (IMG-001): dos placas de unos 10 USD; el programa libre → Balsa: la web del programa (dirección entera, placas que sirven, sello del código, lo que no protege) → D1 (¿por qué fiarte de una placa de 10 dólares?) → los límites (Rolando pregunta, Pedrito no los esconde) → las dos maneras (con PIN o sin guardar; Rolando: ¿y si se me olvida el PIN? Pedrito: la chapa lo recupera todo; hoy, con PIN) → la contraseña extra (en las dos; larga y que no tenga que ver contigo; en un papel aparte) → "las palabras nacen delante de ti"; Rolando, fuera → minijuego 1 "La cajita" (cable; Opciones › Contraseña extra › Siempre; Configurar, crear, palabras en la pantallita, cuatro por pantalla; Pedrito de espaldas) → minijuego 2 "La chapa" (cuatro letras, en orden) → comprobar (cuatro rondas, elegir la que falta) → escribir la contraseña extra y apuntarla en un papel aparte → conectar la cajita a Naranjita por el cable: PIN nuevo y repetirlo (el teléfono pregunta al servidor) y la cajita pasa lo que deja mirar
E3 Guardar: Naranjita › Enviar › On-chain → pegar la dirección de la cajita → "Ver la cola" (poca) → comisión baja → Resumen: "Ver en la cajita", lo pegado comparado con la pantallita → Pendiente → un bloque → en la cajita. Rolando, después de comer, también con la baja
E4 Probar que se puede sacar: minijuego 3 "La firma" (la trampa de Pedrito; por el cable a la cajita → se había cerrado sola: PIN y contraseña extra → revisar y firmar con los dos botones → por el cable a Naranjita → enviar) → la cola ya se está llenando, pero el jugador no la mira → 1 000 sats a Naranjita, con la baja (2 sat/vB) → Pendiente
E5 La tarde: la cola, llena ("La miré esta mañana, no ahora"); los bloques de la tarde, sin su pago; los dos pagos, Pendientes; Rolando: "¿Otra vez?"; Mayra convoca el portal → Faro: P2
E6 El portal, sin corriente (02-everyones-ledger/IMG-002) → minijuego 4 "La subasta de la mempool" (escribir la página; ofrecer; subir la oferta)
E7 Volvió la corriente → Rolando: su cajita no abre → la tuya tampoco (el servidor no contesta; ¿reintentar?; no se gasta intento) → Susurro a Pedrito (caído, que no lo dejen pasar o una VPN; lo de Rolando, mañana) → minijuego 5 "Dos botones" (Opciones › Sin guardar; una palabra a mano; "Cinco minutos después."; la contraseña extra) → Acelerar o esperar, desde la tarjeta Cajita (elige el jugador) → D2 (¿cómo la dejas desde mañana? las dos valen; con PIN, no se borra nada; sin guardar → Restablecer y volver a activar la contraseña extra) → la carta de Rolando (IMG-002) → dónde va la chapa y dónde el papel → pasadas las once, la cola baja y entra lo pendiente → desenchufar
E8 Faro lo ordena (P3, P4, P5) → gancho del capítulo 9 → "Fin del capítulo 8" → portada del capítulo 9 (IMG-005)
```

### 4.0 Duración, contada paso a paso

**Regla** (la de los capítulos 6 y 7): 5 s por mensaje, línea o pensamiento; 6 s por toque o paso en una app; 8 s por decisión con opciones. Rellenar un PIN de seis puntos cuenta como un paso (6 s). Un golpe de punzón es un toque, pero los de una misma palabra se cuentan juntos (4 golpes ≈ 8 s). Los fallos se suman aparte. **En la sexta versión, E2 y E7 se recontaron línea a línea.**

| Escena | Pasos (segundos) | Total |
|---|---|---|
| E0 | PIN 6 | **0:06** |
| E1 | Banner de Apklisto 5 · abrir, Actualizar, Abrir 18 · Novedades y Seguir 11 · pensamiento 5 · Pedrito 2 banners 10 · Rolando 1 banner 5 · **Balsa:** pensamiento 5, abrir y buscar 12, mirar las tres tiendas 18, abrir una 6, 3 pensamientos 15 · **Susurro a Pedrito:** jugador 1 mensaje 5, Pedrito 2 mensajes 10 · abrir el chat de Faro 6 · jugador 2 mensajes 10 · Faro y P1 13 · Faro 2 mensajes 10 | **2:44** |
| E2 | Viñeta, 8 líneas 40 · **Balsa:** abrir 6, la dirección entera 6, leer la página 10, el sello 6, Pedrito 3 líneas 15, pensamiento 5 · D1 8, Pedrito 1 línea 5 · los límites, 6 líneas 30 · **las dos maneras y el PIN olvidado, 9 líneas 45** · **la contraseña extra, Pedrito 6 líneas 30** · las palabras delante de ti, 3 líneas 15 · pensamiento 5 · minijuego 1, **4:10** (sección 5) · minijuego 2, 3:20 (sección 6) · conectar por el cable: 4 pasos 24, 3 líneas 15 · el PIN de la cajita: PIN y repetirlo 12, "preguntando al servidor" 5, Pedrito 1 línea 5 · el turno de Rolando 10 | **12:27** |
| E3 | Pedrito 3 líneas 15 · Pedrito, la prisa y el `sat/vB` 10 · Recibir y Copiar en la tarjeta Cajita 12 · Enviar › On-chain, pegar, importe, "Sale de" 30 · "Ver la cola" y volver 18, 2 pensamientos 10 · elegir comisión 8 (+ alta o normal, sección 4.3) · Resumen: "Ver en la cajita", comparar y ✓ 18, línea 5 · Enviar 6 · Pendiente, pensamiento 5 · `block`, línea 5 · cajita: saldo 6, pensamiento 5 · Rolando 3 líneas 15 | **2:48** |
| E4 | Pedrito 2 líneas 10 · minijuego 3, **3:46** (sección 7) · pensamiento 5 | **4:01** |
| E5 | Banners: Rolando 2, Mayra 1 15 · Naranjita: el pendiente 12, "Ver en La Cola" 12, 3 pensamientos 15 · Rolando, jugador y Rolando 15 · Susurro: jugador 2 mensajes 10, Faro y P2 13, Faro 2 mensajes 10 | **1:42** |
| E6 | Viñeta, 4 líneas 20 · minijuego 4, 3:50 (sección 14) | **4:10** |
| E7 | **La cajita no abre:** Rolando 2 banners 10 · cable y PIN 12, la pantallita 5, "¿Reintentar?", reintentar y no 12, 2 pensamientos 10 · Susurro: abrir 6, jugador 1 mensaje 5, **Pedrito 6 mensajes 30** · **minijuego 5, 1:50** (sección 7.2) · Naranjita, tarjeta Cajita: Acelerar o Esperar 8 · con Acelerar: comisión 8, el pago por el cable, ida y vuelta 12, firmar 6, Enviar 6, `block` 5, pensamiento 5 (con Esperar, 3 pensamientos 15) · **D2 8; con "sin guardar", Pedrito 4 líneas 20, Restablecer con su número 24, pensamiento 5 y volver a activar la contraseña extra 20** (Pedrito 1 línea 5; Opciones › Contraseña extra › Siempre 15) · la carta: Rolando 2 banners 10, viñeta 3 líneas 15, qué pone (elegir 2 de 4) 16, Rolando 2 líneas 10 · dónde va la chapa 8, pensamiento 5 · dónde va el papel 8, pensamiento 5 · pasadas las once: `mempool: calm`, `block` y línea 5 · desenchufar y pensamiento 11 | **7:00** |
| E8 | Susurro: jugador 5 mensajes 25 · Faro y P3 13 · P4 13 · P5 13 · Faro 2 mensajes 10 · Rolando banner 5 · pensamiento 5 · fin y portada 10 | **1:34** |
| **Suma** (sin guardar y acelerando) | | **36:32** |
| Fallos probables (≈ 14 de: D1, comisión alta en E3, palabra en el teléfono, letra mal estampada, comprobar la chapa, contraseña extra corta o repetida, firmar la trampa, letra en "Dos botones", contraseña extra mal escrita, el papel en la chapa, papelito por importe, oferta corta, P1–P5) | ≈ 14 × 10 s | **+2:20** |
| **Total realista** | | **≈ 38:52** |

**Con PIN en D2** se quitan ≈ 0:54 (no hay Restablecer ni hay que volver a activar la contraseña extra; Pedrito dice 2 líneas y no 4): **≈ 37:58**. **Con Esperar** en vez de Acelerar se quitan ≈ 0:27 más.

**Es el capítulo más largo** (el 7 era de ≈ 18:15). Frente a la quinta versión (≈ 36:40 con palabra extra) suma ≈ 2:07, sobre todo por recontar E2 línea a línea (≈ 0:45, en especial las líneas de Pedrito en Balsa y el PIN olvidado, que pasa de E7 a E2), la contraseña extra obligatoria y de 8 letras como mínimo (≈ 0:30 entre los minijuegos 1, 3 y 5), volver a activarla tras Restablecer (0:20), un mensaje más de Pedrito y uno más del jugador en E8 (0:10), la cola que baja en las dos ramas (0:05) y un fallo probable más (0:10); quitar D3 resta 0:08. No se recorta por ello. Si la persona quiere aligerarlo, la sección 17.2 (pregunta 20) propone qué partes podrían pasar a la versión corta de cada minijuego o al manual.

### 4.1 E0 y E1 — La mañana

1. **Pantalla de bloqueo** (7:40, 81 %; hay corriente y datos). Seis puntos: el PIN del teléfono (`pin_set`, capítulo 7). Indicador (`hud: salary`).
2. Banner de **Apklisto**: *"Naranjita tiene una actualización."* → ficha: **Versión 1.5**, *"Desarrollador: Equipo Naranjita"*, **Novedades:** *"Enviar por la cadena, eligiendo la comisión. Guardar con una hardware wallet."* → **Actualizar** → **Abrir** → pantalla **Novedades de la versión 1.5** → **Seguir**.
3. Pensamiento: *"Enviar › On-chain ya no está en gris."* (Objetivo oculto.)
4. Banners de **Susurro**, Pedrito: *"Las cajitas están listas. Una para Rolando y otra para ti."* · *"A las diez, en el taller. Trae tu teléfono con batería."*
5. Banner de TeVeoTodus, Rolando: *"¿Tú vas? Yo voy con la taza."*
6. **Balsa, la búsqueda** (sección 9.7). Pensamiento: *"Una hardware wallet. Naranjita lo dice como si todo el mundo tuviera una. A ver qué es."* Objetivo oculto; pista si tarda: *"Abre Balsa y busca hardware wallet."* El jugador abre **Balsa**; en la página de inicio, el cuadro **Buscar** con la búsqueda ya escrita (*hardware wallet*, autocompletada como los importes) → **Buscar** → **tres resultados**, tres tiendas inventadas (`.kvola`), cada una con su aparato dibujado por el motor, su precio en dólares y, debajo, la línea del motor *"≈ N CUP al cambio de hoy"* (calculada con la tasa del mes, sección 11.2):
   - **Llavero Frío** (`llaverofrio.kvola`): **40 USD**. *"La más vendida. Fácil de usar."*
   - **Bóveda Plus** (`bovedaplus.kvola`): **180 USD**. *"Con chip de seguridad y pantalla grande."*
   - **Titanio Max** (`titaniomax.kvola`): **320 USD**. *"Para quien guarda en serio."*
   
   Los nombres son **propuesta** (sección 17.4, decisión 2). Al tocar una, su ficha: foto (dibujo del motor), precio, *"Envío: elige tu país"* → **Cuba** → *"No enviamos a tu país."* (`# REVISAR` que las tiendas de verdad no envían a Cuba; si no se confirma, se quita esta línea y queda solo el precio).
7. Pensamientos (tres, el último ya en la página de resultados): *"La más barata, unos meses de salario. La buena, más de un año."* · *"Y ni siquiera llegan aquí."* · *"Esto de la fortaleza es para quien tiene dinero."*
8. **Susurro**, jugador a Pedrito: *"Pedrito, busqué esas cajitas. La más barata cuesta meses de salario. Y no mandan a Cuba."* · Pedrito: *"¿Y quién te dijo que la compré?"* · *"La tuya costó más o menos lo que un cartón de huevos. Ven y te enseño."* Pensamiento: *"¿Un cartón de huevos?"* (La comparación aguanta los tres meses de `salto`: sección 11.2.)
9. **Susurro**, jugador a Faro: *"Pedrito armó una cajita para guardar sats. Dice que es más fuerte que el teléfono."* · *"Y que cuesta como un cartón de huevos. Hoy vamos Rolando y yo."*
10. Faro: *"¿Y qué vas a guardar ahí? ¿Y qué vas a dejar en el teléfono?"* → **P1** (sección 10).
11. Faro: *"Lo del pan, en el bolsillo. Lo del día, en el teléfono. Lo que ahorras, en una fortaleza."* · *"Y una fortaleza no se le compra a cualquiera. Mira cómo nace."*
12. Objetivo: **Ve al taller de Pedrito**.

> **Por qué así:** el jugador tiene que **creerse** primero que la autocustodia con aparato no es para él, con cifras reconocibles (meses de salario), para que lo de Pedrito sea un descubrimiento y no una lección. Las tiendas no son el enemigo: venden aparatos buenos y caros. Nadie se burla de ellas; lo que pesa es el salario. Precios reales comprobados en la sección 8.0; las cifras de Balsa están redondeadas dentro de ese rango.

### 4.2 E2 — El taller

1. **Viñeta IMG-001** (10:00): el banco de Pedrito con dos cajitas, una chapa de acero, los punzones y un martillo. **En la pared del fondo, una hoja de calendario** (pieza del kit superpuesta, sección 17.3). `system`:
   - *"El taller de Pedrito, por la mañana."*
   - *"Pedrito: Ahí están. Una placa de las que se venden para cualquier invento. Unos diez dólares."*
   - *"Pedrito: Y el que me la vendió no sabe para qué es."*
   - *"Pedrito: Una pantallita, dos botones y aquí entra el cable. Sin internet. El programa lo armé yo, sin el Bluetooth y sin el modo de pruebas."*
   - *"Pedrito: El cable le da corriente y le lleva el pago para firmar. Las palabras no pasan por él. Nacen aquí dentro y de aquí no salen. Ni al teléfono."*
   - *"Rolando: ¿Y con diez dólares se guarda dinero?"*
   - *"Pedrito: Lo que la hace fortaleza no es la caja. Es el programa. Y ese es libre: el código está publicado entero, cualquiera lo puede leer y mucha gente lo revisa."*
   - *"Pedrito: Pero no te lo creas porque lo digo yo. Búscalo."*
2. **Balsa, la web del programa** (sección 9.7). Pista: *"En Balsa, busca el programa que dice Pedrito."* Búsqueda ya escrita (*programa libre hardware wallet*) → resultado **Llavecita** (nombre decidido por la persona, sección 17.4, decisión 5) → `llavecita.kvola`. *"Pedrito: Antes que nada, la dirección. Entera."* (`await: browser_bar`, como en el capítulo 7). La página: *"Programa libre para hardware wallets."* · **Placas que sirven** (tres dibujos del motor: *"Con pantallita y dos botones · unos 10 USD"*, *"Con pantalla más grande · unos 15 USD"*, *"Con cámara, para firmar por QR · unos 50 USD"*) · **Sello del código** (el componente del capítulo 7, aquí con el sello del código publicado) · **Lo que no hace** (*"Estas placas no traen un chip de seguridad. Si alguien se la lleva un rato, puede cambiarle el programa. Guárdala como guardas el dinero."*). *"Pedrito: Ese sello es el del código que bajé. Lo comparé entero, como tú ayer con Mostrón. Después lo armé yo, sin el Bluetooth."* · *"Pedrito: Y mira lo de abajo. Quien lo hace te dice lo que no protege. Eso también da confianza."* Pensamiento: *"Diez dólares. Lo de un cartón de huevos. No es poco, pero no es un año de salario."*

   > **Por qué el sello es el del código** (problema 1 de la revisión de la quinta versión): Pedrito compiló el programa él mismo, sin el Bluetooth ni el modo de pruebas, así que de su archivo no hay sello publicado; la guía "hazlo tú mismo" del proyecto real solo explica compilarlo. Lo que se compara es el código que bajó. El manual explica las dos formas: compilar desde el código con su sello comprobado, o instalar un archivo ya hecho solo si su sello coincide con el que publica el proyecto.
3. **Decisión D1** (Pedrito; sección 10): *"Pedrito: Entonces, ¿por qué te vas a fiar de una placa de diez dólares?"* → opciones (con las de fallo, se vuelve a elegir).
4. **Los límites, sin esconderlos.** `system`:
   - *"Rolando: ¿Y es igual de buena que las de la tienda?"*
   - *"Pedrito: Para un ladrón de guagua, sí. Sin el PIN no le sirve."*
   - *"Pedrito: Pero muchas de las caras traen un chip que se defiende si alguien la abre con aparatos. Esta no. Alguien con medios y tiempo podría ponerle un programa trucado o sacarle las palabras."*
   - *"Pedrito: Por eso no se presta y no se deja tirada. Y si te la quitan, no esperes: con las palabras la levantas en otra y mueves los sats."*
   - *"Rolando: O sea, que la de diez dólares sirve. Pero hay que cuidarla."* · *"Pedrito: Como la cartera. Ni más ni menos."*

   > *"Sacarle las palabras"* exagera hacia lo prudente (con PIN, lo guardado va cifrado y la llave depende también del servidor). Se deja así en la historia y el manual lo matiza (sección 12).
5. **Las dos maneras**, con Rolando todavía delante (`system`):
   - *"Pedrito: Este programa tiene dos maneras de usarla."*
   - *"Pedrito: Una, con PIN. Las palabras se quedan guardadas dentro, cerradas. Para abrirla, tu teléfono le pregunta a un servidor por internet."*
   - *"Pedrito: Y ojo con el PIN. Tres veces mal y se borra lo de dentro."*
   - *"Rolando: ¿Y si un día se me olvida? Con la edad, uno se olvida hasta del café."*
   - *"Pedrito: Entonces, la chapa. Con las palabras la vuelves a llenar. La chapa lo recupera todo."*
   - *"Pedrito: La otra, sin guardar nada. Cada vez que la usas le escribes las palabras, firma y, al apagarla, lo olvida todo."*
   - *"Pedrito: Hoy las ponemos con PIN, que es la cómoda. La otra, cuando haga falta."*
   - Pensamiento: *"¿Y él cuál usa?"* · *"Pedrito: La mía no guarda nada. Ya te contaré."*

   > **Por qué así:** el jugador aprende las dos maneras con una frase cada una, empieza por la cómoda y descubre su precio por la noche (E7), sin que nadie le dé la lección antes. Pedrito no esconde cuál usa él. **El PIN olvidado solo sale aquí, en el diálogo** (decisión de la persona, 10 de diciembre de 2026): Rolando pregunta y Pedrito contesta; no se juega.
6. **La contraseña extra**, en las dos maneras (decisión de la persona, 10 de diciembre de 2026: obligatoria; `system`):
   - *"Pedrito: Y a las dos les ponemos una contraseña extra."*
   - *"Pedrito: Esa la inventas tú. No te la doy yo ni nadie, y no va en la chapa. Las 12 con tu contraseña extra abren tu wallet. Sin ella, o con una letra cambiada, abren otra, vacía. Y la cajita no te avisa."*
   - *"Pedrito: Así, si alguien encuentra la chapa, sin tu contraseña no se lleva nada. Pero si la olvidas tú, tú tampoco."*
   - *"Pedrito: Que sea larga y que no tenga que ver contigo. Ni tu nombre ni tu fecha."*
   - *"Pedrito: Y no me la digas. Apúntala en un papel y guárdalo lejos de la chapa."*
   - *"Pedrito: Y tiene otro uso. Con otra contraseña, las mismas doce abren otra wallet, de señuelo. Eso te lo enseño otro día."*

   > **Por qué así:** la persona quiere la contraseña extra en la historia, obligatoria, elegida y escrita por el jugador. Se activa justo antes de crear, que es cuando el programa real deja hacerlo (sección 8.0), y con su precio a la vista. **Protege la chapa si alguien la encuentra.** Su segundo uso, **la contraseña de señuelo** (las mismas 12 con otra contraseña abren una wallet pequeña, para quien te obligue), solo se anuncia aquí y se juega en el capítulo 9 (decisión de la persona, 10 de diciembre de 2026; `tone.md`).
7. **Las palabras, delante de ti.** `system`:
   - *"Pedrito: Y no te fíes de mí tampoco. Las palabras nacen hoy, delante de ti. Si alguien te da una cajita con las palabras ya puestas, la cajita es suya, no tuya."*
   - *"Pedrito: Ahora, uno por uno. Rolando, espera fuera, que esto no se mira."* · *"Rolando: Voy al portal. Avísame."*
8. Pensamiento: *"Como las 12 de Naranjita. Pero en una caja que nunca toca internet."* Objetivo: **Prepara tu cajita**.
9. → **Minijuego 1, "La cajita"** (sección 5).
10. → **Minijuego 2, "La chapa"** (sección 6).
11. **Conectar con Naranjita** (sección 9.4). *"Pedrito: Ahora, que tu teléfono la vea. Solo verla."* El cable ya está puesto (la cajita lo usa para la corriente desde el minijuego 1) y la pantallita dice *"Abre tu app de wallet. Si hace falta, te pedirá conectar por el cable."* En Naranjita: **Ajustes** › **Hardware wallet** › **Añadir** → *"Conecta tu hardware wallet con el cable."* (ya conectada: sigue sola) → la cajita pide el PIN (paso 12) → en Naranjita: *"¿Cómo la llamas?"* (rellenado: *Cajita*) → **Guardar**. En el inicio de Naranjita aparece una tarjeta nueva: **Cajita · solo mirar · 0 sats**. (No hay *"¿Dejar que este teléfono mire?"*: en el programa real, lo que da permiso al teléfono es el PIN; la cajita no pregunta otra vez para pasar lo que deja mirar. Sección 8.0.)
12. **El PIN de la cajita**, en ese mismo paso. La wallet recién creada **todavía no está guardada**: vive en la memoria de la cajita hasta que se le pone el PIN (si se desenchufa antes, o si pasan diez minutos sin tocarla, se pierde; sección 8.0). En la cajita: **"PIN nuevo"**, seis cifras; en el juego, seis puntos rellenados con toques, como el PIN del teléfono (capítulo 7). Después, **"Repite el PIN"**. *"Pedrito: Otro distinto al del teléfono."* En la cajita, *"Guardando el PIN…"*, y en Naranjita, una línea del motor (≤ 1 s): *"Preguntando al servidor de la cajita…"* → en la cajita, el inicio: **Activa**, con un círculo (guardada con PIN) y su huella. `aside`, Pedrito: *"¿Viste? Para guardar el PIN, tu teléfono ha hablado con un servidor. Hoy hay datos."* (La contraseña extra no se pide aquí: se escribió en el minijuego 1, justo después de las palabras, y la wallet abierta ya es la de las 12 palabras con ella.)
13. `aside`, Pedrito: *"Lo que le pasó al teléfono deja mirar, no gastar. Con eso, tu teléfono ve lo que entra y lo que sale."* · *"Pero tampoco se enseña: quien lo tenga ve todo lo que guardas."*
14. Pensamiento: *"Si me roban el teléfono, ven cuánto tengo en la cajita. Pero no pueden sacarlo."*
15. *"Pedrito: Rolando, tu turno."* Pensamiento: *"Ahora me toca a mí esperar fuera."* (Rolando prepara la suya fuera de cuadro.)

### 4.3 E3 — Guardar

1. *"Pedrito: ¿Cuánto vas a guardar?"* · *"Pedrito: Deja en el teléfono lo del día."* · *"Pedrito: Con mucho, se prueba primero con poco. Hoy, con esto, vale."* Objetivo: **Manda tus ahorros a la cajita**.
2. **La dirección.** Naranjita › tarjeta **Cajita** › **Recibir** → **Copiar**: la dirección, con el principio, un grupo del medio y el final destacados (esquema §2.5, ampliado).
3. **Enviar › On-chain** (ya activo): *"Por la cadena, a una dirección."* → **Pegar** (la dirección de la cajita; el motor la destaca igual) → **Importe: 7 000** (autocompletado, §6 del esquema) → **Sale de:** *On-chain · 0* (gris) / *Lightning · 9 293* ✔, con la línea del motor *"El nodo de Naranjita lo manda por la cadena. Tú se lo pagas por Lightning."* (sección 9.2).
4. **La comisión.** Tres opciones con las etiquetas de la cola tranquila (`mempool: calm`, sección 9.2): **Baja · 1 sat/vB · 140 sats** (*"hoy hay poca cola: entra pronto"*), **Normal · 2 sat/vB · 280** (*"entra pronto"*), **Alta · 4 sat/vB · 560** (*"en el próximo bloque"*) y el enlace **Ver la cola**.
   - *"Pedrito: ¿Tienes prisa?"* Pensamiento: *"No. Son ahorros. Pero antes de elegir, miro la cola."*
   - **Ver la cola** → se abre Balsa en **La Cola** (`lacola.kvola`, sección 9.6): *"Hoy hay poca cola. Para entrar en el próximo bloque basta 1 sat/vB."* Pensamiento: *"Lo mismo que dice Naranjita: con poca cola, hasta la baja entra pronto."* · Atrás.
   - **Baja** ✔. Con **Normal** o **Alta**: *"Pedrito: ¿Pagar de más para llegar antes a guardar? Hoy no hay cola."* y se vuelve a elegir (variable `alta_tentado`).
   - `aside`, Pedrito, la primera vez que se ve `sat/vB`: *"Eso es lo que pagas por cada trocito de espacio que ocupa tu pago en el bloque. Mandes 7 000 o mandes un millón, ocupa lo mismo."*
5. **Resumen:** a quién (la dirección pegada, destacada), importe 7 000, comisión 140, total 7 140. *"Pedrito: Esa es la que pegaste. ¿Y si el teléfono la cambió al copiar? Pídesela a la cajita."* En el Resumen, **Ver en la cajita** → Naranjita se la pide por el cable y la cajita la enseña: **"Comprueba la dirección"**, la dirección en grupos, con **✗** y **✓** debajo. El jugador compara **lo pegado** con la pantallita y elige **✓** (la selección empieza en ✗: abajo para ir a ✓ y los dos botones a la vez; en el juego, también tocando). Con **✗**: *"Mira otra vez: principio, medio y final."* Pensamiento: *"La misma. La que pegué es la de la cajita."* → **Enviar** → movimiento **Enviado · 7 000 · Pendiente**; el agua del cubo baja.
6. Pensamiento: *"Pendiente. Como lo de Rolando con Tomás. Pero hoy nadie espera por esto."*
7. **Línea `block: 1`** (con `system`: *"Un rato después."*): el pago entra. La tarjeta **Cajita** pasa a **7 000 sats** (1 confirmación). Pensamiento: *"En la cajita. Y la llave, dentro."*
8. **Rolando** (`system`, sin viñeta): *"Rolando: Yo lo mando después de almorzar. Con la más baja."* · *"Rolando: ¿Qué me miras? Hoy no hay turbina esperando."* · pensamiento: *"Tiene razón. Esta vez, la baja está bien."*

> **Exactitud:** la comisión on-chain se paga por tamaño (`sat/vB`), no por importe. Un pago sencillo ocupa unos 140 vB (unos 141 vB con una entrada y dos salidas P2WPKH; unos 110 con una salida; comprobado en la revisión). El tiempo depende de la comisión **y de cuántos esperan**: con la cola vacía, hasta la comisión mínima entra en el siguiente bloque. **Que Naranjita mande por la cadena desde Lightning** es un **intercambio atómico** con su nodo (un *submarine swap* inverso): tú pagas una **factura retenida** por Lightning, y el nodo solo puede cobrarla cuando el pago a tu dirección en la cadena se ha hecho; si no, la factura se cancela y no pierdes nada. **O los dos pagos ocurren, o ninguno.** En el juego, el agua del cubo baja y el cubo no cambia de tamaño, así que crece "Puedes recibir" (sección 9.2).

### 4.4 E4 — Probar que se puede sacar

1. *"Pedrito: Una cajita de la que nunca has sacado, no sabes si te deja sacar."* · *"Pedrito: Manda un poco de vuelta a tu teléfono. A la cadena de tu Naranjita."* Objetivo: **Prueba a sacar de la cajita**.
2. → **Minijuego 3, "La firma"** (sección 7): la trampa del teléfono de pruebas; después, la firma de verdad: **1 000 sats** a la dirección **On-chain** de Naranjita, **comisión baja**, firmada en la cajita. A mediodía la cola ya se está llenando (línea `mempool: full` al empezar E4, sin aviso): la baja es ya **2 sat/vB, 280**, con la etiqueta *"puede tardar horas"*, y el jugador no vuelve a mirar la cola (Pedrito: *"Para probar, sin prisa."*).
3. Al terminar: Naranjita, movimiento **Recibiendo 1 000 · Pendiente** en On-chain; la tarjeta **Cajita**: *"5 720 sats · 1 pago pendiente"*. Pensamiento: *"El resto vuelve a la cajita, a otra dirección suya. Ahora, a esperar el bloque."*

### 4.5 E5 — La tarde

1. Pantalla de inicio (17:30, 52 %). Banners de TeVeoTodus:
   - Rolando: *"Lo mío sigue en Pendiente. ¿El tuyo?"* · *"Otra vez lo mismo. Con la más baja."*
   - *Grupo del barrio*, Mayra: *"Esta noche cortan la luz otra vez. Pasamos el rato en el portal de Rolando. Traigan los cuadernos."*
2. **Naranjita** › tarjeta **Cajita**: el pago de prueba, **Pendiente**. En su detalle: *"Comisión: 2 sat/vB"* y **Ver en La Cola** → Balsa: **la cola llena** (sección 9.6): *"Para entrar en el próximo bloque: desde 4 sat/vB."*, **los bloques de la tarde, sin tu pago**, y *"Tu pago: ofrece 2 sat/vB. Delante tiene muchos que ofrecen más."* Pensamientos: *"Esta mañana con 1 entraba. Ahora hacen falta 4."* · *"La miré esta mañana, no ahora. Antes de pagar, se mira la cola de ese momento."* · *"Ya han salido tres bloques, y ninguno me llevó. Los que pagan más le pasan por delante."*
3. **TeVeoTodus**, Rolando: *"¿Lo perdí?"* · jugador: *"No. Sigue en la cola. No es pagado, pero tampoco perdido."* · Rolando: *"Pues que espere. Hoy no le debo a nadie."*
4. **Susurro.** Jugador: *"Mandé por la cadena una prueba con la comisión baja. Miré la cola por la mañana, cuando estaba vacía, y no la volví a mirar. Ahora está llena y mi pago no entra."* · *"A Rolando le pasa igual."*
5. Faro: *"¿Y quién decide qué entra en el bloque?"* → **P2**.
6. Faro: *"Es una cola. Pero en esta cola no se pregunta quién es el último."* · *"Esta noche, en el portal, míralo con los cuadernos."*

### 4.6 E6 — El portal

1. **Viñeta** `02-everyones-ledger/IMG-002` (reutilizada: el portal de Rolando, sin corriente, la lámpara recargable y los cuadernos). 20:30. `system`:
   - *"Sin corriente. En el portal de Rolando, la lámpara y los cuadernos."*
   - *"Mayra: Aquí se fue la luz. La cadena sigue."*
   - *"Mayra: Vamos a jugar a la cola de los pagos. Pero la página solo tiene sitio para ocho líneas."*
   - *"Yosvany: ¿Y quién es el último?"* · *"Mayra: Aquí no hay último. Ya verás."*
2. → **Minijuego 4, "La subasta de la mempool"** (sección 14).

### 4.7 E7 — La cajita no abre, acelerar o esperar, la carta y la chapa

**La cajita no abre** (línea `cajita_server: down` al empezar E7; sección 15):

1. Pantalla de inicio (21:30, 42 %). `system`: *"En casa. Volvió la corriente."* Banners de TeVeoTodus, Rolando: *"Fui a mirar la cajita y no abre. Y el PIN lo puse bien, te lo juro."* · *"¿La tuya abre?"* Objetivo: **Mira si abre tu cajita**.
2. Plano "teléfono + cajita". El jugador conecta el cable → la cajita enciende (el destello y el logo) en su inicio, **Guardada**, con **Conectar** · **Opciones** → en Naranjita, la tarjeta Cajita pide abrirla → en la cajita, **"Abrir la cajita"**: PIN (seis toques) → *"Comprobando…"* y, en Naranjita, *"Preguntando al servidor de la cajita…"* → en la cajita: **"Error de red. No se pudo hablar con el servidor. ¿Reintentar?"** con **No** y **Sí**. El jugador elige **Sí** → *"Reintentando…"* → otra vez la misma pregunta → **No** → *"Error de red o del servidor."* y vuelve al inicio. (Con **No** a la primera, lo mismo, sin el segundo intento.) La pantallita no dice nada de intentos. Pensamientos: *"El PIN está bien. Y no abre."* · *"¿Y lo que hay dentro?"*
3. **Susurro**, jugador a Pedrito: *"Pedrito, la cajita no abre. El PIN está bien. A Rolando le pasa igual."* · Pedrito:
   - *"No es la cajita. Es el servidor, que esta noche no contesta. Puede estar caído, o que desde aquí no lo dejen pasar, o que necesites una VPN."*
   - *"No perdiste nada. Lo de dentro sigue ahí, y tus palabras están en la chapa."*
   - *"Y no gastaste intentos. Sin respuesta del servidor, la cajita ni siquiera prueba tu PIN."*
   - *"Por eso la mía no guarda nada. Opciones, Sin guardar. Le escribes las palabras con los botones, firma y, al apagarla, se le olvidan."*
   - *"Coge la chapa y tu papel. La primera vez se tarda."*
   - *"Lo de Rolando se lo miro mañana en el taller."*

   > **El servidor** (decisión de la persona, 10 de diciembre de 2026): la línea dice lo que puede pasar, **sin afirmar que lo bloqueen**. Son **dos causas y una salida**: que el servidor esté caído o que desde aquí no se llegue a él, y una VPN como salida posible. El bloqueo, si lo hay, puede estar de cualquiera de los dos lados: también puede ser el servidor el que no deje entrar desde Cuba, por las sanciones (hipótesis). `# REVISAR`: no está comprobado que ese servidor no se alcance desde Cuba ni, si no se alcanza, de qué lado está el bloqueo; el programa real conoce también una dirección suya en la red Tor. **La VPN no se recomienda sin matices:** Pedrito la nombra como salida posible y la solución que da es la otra manera, sin guardar; el manual explica qué es una VPN, su precio y cómo elegirla (sección 12). **Usar una VPN no cuenta como burlar un control** (decisión de la persona, 10 de diciembre de 2026; sección 17.7). **Rolando no cierra su historia aquí:** su cajita sigue sin abrir esta noche, Pedrito se la mira al día siguiente y en el capítulo 9 Rolando dice en una línea que Pedrito se la dejó como la suya.
4. → **Minijuego 5, "Dos botones"** (sección 7.2). Al terminar, la cajita: **Activa**, con un reloj de arena (sin guardar), y Naranjita la reconoce: *"Es tu Cajita."* Pensamiento: *"Sin servidor y sin PIN. La chapa, mi papel y yo."*

**Acelerar o esperar:**

5. **Naranjita** (21:40, 40 %) › tarjeta **Cajita** (quien envía): el pago de prueba, **Pendiente**. En su detalle, el botón **Acelerar** (sección 9.3). En la parte de On-chain de Naranjita (quien recibe), el mismo pago sale como *"Recibiendo 1 000 · Pendiente"*, **sin** Acelerar. Pensamiento: *"Como en el portal: el mismo pago, con más comisión."* Decisión:
   - **Acelerar** → las opciones de la cola llena, solo las mayores que la que tiene: **Normal · 4 sat/vB · 560** ✔ y **Alta · 8 sat/vB · 1 120** (con Alta: pensamiento *"¿El doble, para mandarme 1 000 a mí? Con 4 entra."* y se vuelve a elegir). La **Baja** (2, la que ya tiene) no sale. → *"Firmar con la cajita"* (sin PIN: la cajita ya tiene las palabras desde el minijuego 5) → el pago pasa por el cable → la cajita enseña *"Envías 1 000 sats a: bcrt1q…"* y, al final, **"Firmar el pago"** con *"Comisión: 560"* (que sustituye al pendiente y el cambio, 5 440, los dice Naranjita en su Resumen; sección 7) → **✓** con los dos botones a la vez → la firma vuelve por el cable → **Enviar**. Línea `block: 1` (la cola sigue llena, y 4 sat/vB llega a la raya): entra. Pensamiento: *"Firmado otra vez. Y la llave sin salir de la cajita."* (`acelero: 1`)
   - **Esperar** → pensamientos: *"No tengo prisa. Es mío y va a mi teléfono."* · *"Cuando baje la cola, entra."* · *"Por lo menos ya sé que abre sin el servidor."* (`acelero: 0`). Entra pasadas las once (paso 13).
   - Las dos valen. No hay pensamiento que corrija ninguna.

**Cómo la dejas desde mañana:**

6. Pensamiento: *"¿Y mañana? ¿La dejo con PIN o sin guardar?"* → **Decisión D2** (sección 10; decidido por la persona el 10 de diciembre de 2026: **las dos valen**): **Con PIN, como esta mañana** ✔ · **Sin guardar nada: cada vez, con la chapa, mi papel y los dos botones** ✔.
7. **Con PIN** (`cajita_modo: stored`). Pedrito por Susurro: *"Vale. Es la cómoda. Pero ya sabes de quién depende."* · *"Si otra noche no abre, Opciones, Sin guardar, la chapa y tu papel."* Pensamiento: *"Cuando la desenchufe, se olvida lo de esta noche. Lo guardado sigue dentro, con su PIN."* **No se borra nada**, y la contraseña extra sigue activada.
8. **Sin guardar** (`cajita_modo: temporary`). Pedrito: *"Eso. Más lenta, pero no le pides permiso a nadie."* · *"Pero quítale lo guardado. Si no, sigue dentro, cerrado, y quien se la lleve tiene algo que intentar."* · *"Opciones, Dispositivo, Restablecer. Te pide un número, para que no lo hagas sin querer."* · *"Y no la dejes por ahí. Si alguien le cambia el programa, la próxima vez que le escribas las palabras se las lleva."* **Restablecer**, como en el programa real: en la cajita, **Opciones** › **Dispositivo** › **Restablecer** → *"¿Borrar el PIN y la wallet de esta cajita? No se puede deshacer."* → **Sí** → la cajita enseña un número de seis cifras al azar y el jugador lo escribe (en el juego, tocando las cifras) → la cajita se reinicia → el destello, el logo y el inicio **Sin configurar**, con **Configurar** · **Opciones**. Como reiniciar también olvida lo escrito sin guardar, va después de acelerar o esperar. Pensamiento: *"Dentro, nada. Las palabras, en la chapa."*
   - **Volver a activar la contraseña extra** (decisión de la persona, opción A de la revisión): *"Pedrito: Restablecer también le quita lo de la contraseña extra. Opciones, Contraseña extra, Siempre."* → en la cajita, **Opciones** › **Contraseña extra** › **Frecuencia**: **Desactivada** → **Siempre** (`cajita_passphrase_on: true`). Pista si tarda: *"En la cajita: Opciones, Contraseña extra, Siempre."* Sin este paso, la próxima vez la cajita no la pediría y las 12 solas abrirían la otra wallet, vacía; en el juego no se puede saltar (el motor espera la acción).
   - La variable `cajita_modo` se hereda al capítulo 9 (sección 15).

   > **Decidido por la persona (10 de diciembre de 2026):** no hay borrado forzado; con PIN no se borra nada; sin guardar, Restablecer es la consecuencia de elegirlo. **Tres PIN malos borran lo guardado, pero no el ajuste de la contraseña extra; Restablecer borra las dos cosas** (sección 8.0).

**La carta y la chapa:**

9. Banner de Rolando: *"El mío no lo toco. Que entre cuando quiera."* · *"Oye, {nombre}, ¿y si un día me pasa algo? Mi hijo no sabe nada de esto."*
10. **Viñeta IMG-002**: la mano de Rolando escribiendo una carta junto a su taza, a la luz de la lámpara. `system`: *"Rolando: Le voy a dejar una carta, cerrada."* · *"Rolando: ¿Qué le pongo?"*
11. **Qué pone la carta** (elegir al menos dos; decisión con varias opciones válidas): **Que hay una cajita con sats, y para qué sirve** ✔ · **Dónde está la chapa** ✔ · **Que pregunte a Pedrito cómo se usa** ✔ · **Las 12 palabras, por si acaso** → pensamiento: *"Entonces la carta es otra chapa. Y una carta se abre."* y no se marca. Con dos o más buenas: *"Rolando: Que exista y dónde buscar. Las palabras, no."* · *"Rolando: Y la carta, en casa de mi hermana. La chapa, en otro sitio."*
12. **Tu chapa.** Pensamiento: *"¿Y la mía, dónde?"* Opciones: **En la misma bolsa que la cajita** → pensamiento: *"Si se llevan una, se llevan las dos. Y la chapa es la mitad de mi wallet."* y se vuelve a elegir · **Lejos de la cajita, en un sitio seco que solo sepa yo** ✔ · **En casa de Rolando, que es de confianza** → pensamiento: *"Cada sitio más es otra puerta. Y Rolando ya tiene bastante con la suya."* y se vuelve a elegir. Con la buena: *"En una bolsa de nailon, que no la toque la humedad. La saco cuando tenga que firmar. Y la cajita, en otro sitio."*
12b. **El papel de la contraseña extra.** Pensamiento: *"¿Y el papel?"* Opciones: **Lejos de la chapa, en otro sitio** ✔ · **Estampada en la chapa, debajo de las palabras** → pensamiento: *"Entonces la chapa sola lo abre todo otra vez."* y se vuelve a elegir · **Solo en mi cabeza, sin papel** → pensamiento: *"¿Y si un día se me olvida? Sin ella, las 12 abren otra wallet, vacía."* y se vuelve a elegir. Con la buena: *"En la cabeza y en el papel. Y el papel, donde no esté la chapa."*
13. **Pasadas las once** (las dos ramas; problema 9 de la revisión). Líneas `mempool: calm` y `block: 1` con `system`: *"Pasadas las once de la noche, la cola baja."* Entran los pagos que quedaban pendientes: el de Rolando y, con Esperar, el de prueba (pensamiento: *"Entró. Sin tocar nada."*).
14. **Desenchufar.** El jugador quita el cable: la pantallita se apaga. Pensamiento, según `cajita_modo`: `temporary`, *"Apagada. Y dentro, nada."*; `stored`, *"Apagada. Lo de esta noche, olvidado. Lo guardado, con su PIN."*

> **Por qué así:** el fallo llega en el peor momento posible para la cajita y sin culpa del jugador, que tiene el PIN bien y datos en el teléfono: lo que falta es **otro**, el servidor. Así la lección no se confunde con "sin internet no se puede pagar". Nada se pierde y nadie se asusta de más: la cajita pregunta si reintentar y Pedrito dice que no se gastó ningún intento (en el programa real, sin respuesta del servidor ni se prueba el PIN; la pantallita no lo dice). La manera sin guardar se aprende **porque hace falta**, con una sola palabra a mano. Y al final el jugador elige con lo que ha visto: las dos maneras valen, y la chapa, con su papel, es lo que no se puede perder.

### 4.8 E8 — Faro lo ordena y cierre

Susurro (23:30, 33 %). El jugador escribe primero:
- *"Ya tengo cajita. Las palabras nacieron dentro y las estampé en una chapa de acero."*
- *"Y le puse una contraseña extra. Está en un papel, lejos de la chapa."*
- *"Mandé mis ahorros por la cadena, con la baja: había poca cola. Y saqué una prueba firmando en la cajita, sin volver a mirar la cola."*
- `acelero: 1`: *"La prueba se quedó atascada y la aceleré."* / `acelero: 0`: *"La prueba se quedó atascada. Esperé y entró."*
- *"Y esta noche la cajita no abría con el PIN, porque un servidor no contestaba."* y, según `cajita_modo`: `temporary`, *"Ahora no guarda nada: le escribo las palabras cuando la uso."*; `stored`, *"La dejé con PIN. Pero ya sé abrirla sin servidor, con la chapa y mi papel."*

1. Faro: *"Si mañana se rompe la cajita, ¿qué pierdes?"* → **P3**.
2. Faro: *"¿Y si alguien encuentra la chapa?"* → **P4**.
3. Faro: *"¿Y para qué firmar en la cajita y no en el teléfono?"* → **P5**.
4. Faro: *"La cajita se puede romper. La chapa no se puede enseñar."* · *"Ya sabes recibir, enviar, guardar y desconfiar. Te queda lo último."*
5. Banner de Rolando: *"Entró. Pasadas las once de la noche. Sin turbina y sin prisa."*
6. Pensamiento: *"¿Lo último?"* Objetivo oculto.
7. **"Fin del capítulo 8"** (`title_card`) → **portada del capítulo 9** (IMG-005) con *"Capítulo 9: Faro"* (título decidido por la persona; antes "Fuera del Simulador" y, hasta el 10 de diciembre de 2026, "El faro"; sección 17.2, pregunta 12). `next: end`.

### 4.9 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, tras Faro | Ve al taller de Pedrito |
| E2, tras la viñeta | Prepara tu cajita |
| E3, tras Pedrito | Manda tus ahorros a la cajita |
| E4, tras Pedrito | Prueba a sacar de la cajita |
| E5 | (se oculta) |
| E7, tras Rolando | Mira si abre tu cajita |
| E7, tras Pedrito | Usa la cajita sin guardar |
| E7, al abrir Naranjita | Decide qué haces con tu pago atascado |
| E7, con "sin guardar" en D2 | Restablece tu cajita y vuelve a activar la contraseña extra |
| E8, tras el último pensamiento | (se oculta) |

### 4.10 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1 | Actualizar | *"Toca el aviso de Apklisto y Actualizar."* |
| E1 | Buscar | *"Abre Balsa y busca hardware wallet."* |
| E2 | La web del programa | *"En Balsa, busca el programa que dice Pedrito. Mira la dirección entera."* |
| E2 | Conectar | *"En Naranjita, Ajustes, Hardware wallet, Añadir. En la cajita, pon un PIN nuevo."* |
| E3 | Copiar la dirección | *"En la tarjeta Cajita: Recibir y Copiar."* |
| E3 | Enviar | *"En Naranjita: Enviar, On-chain, y pega la dirección de la cajita."* |
| E3 | La cola | *"Toca Ver la cola antes de elegir."* |
| E3 | Comparar | *"En el Resumen, Ver en la cajita. Compara lo que pegaste con la pantallita."* |
| E5 | Ver el pendiente | *"Abre la tarjeta Cajita, el pago pendiente, y toca Ver en La Cola."* |
| E7 | Abrir la cajita | *"Conecta el cable y pon el PIN de la cajita."* |
| E7 | Sin guardar | *"En la cajita: Opciones, Sin guardar."* |
| E7 | Acelerar | *"En la tarjeta Cajita, el pago pendiente: Acelerar o Esperar."* |
| E7 | Restablecer (D2 sin guardar) | *"En la cajita: Opciones, Dispositivo, Restablecer. Escribe el número que te enseña."* |
| E7 | Contraseña extra, otra vez (tras Restablecer) | *"En la cajita: Opciones, Contraseña extra, Siempre."* |

## 5. Minijuego 1: "La cajita"

**Qué enseña:** que una hardware wallet **crea sus propias palabras dentro**, delante de ti y **de nadie más**, y que **nunca las enseña al teléfono**; que las palabras **se comprueban antes de seguir**; y que **la contraseña extra la escribes tú** y la apuntas aparte. Es la primera mitad del minijuego del currículo: *"Firmar con una hardware wallet en el Simulador"*.

**Plano "teléfono + cajita":** el teléfono del jugador se encoge a un lado y **la cajita** (sección 8) ocupa el otro, como "Tu hoja" del capítulo 3. La pantallita mide al menos 220 dp de ancho (sección 8.1). Pedrito habla en `aside`.

**Cómo se maneja** (sección 8.1): botón de arriba, la opción anterior; botón de abajo, la siguiente; **los dos a la vez, elegir**. En las páginas de palabras, **los dos a la vez sobre Siguiente pasan de página**, como en el programa real. En el juego también se puede tocar la opción en la pantallita (simplificado), salvo en "Dos botones" (sección 7.2). El orden de las pantallas sigue el del programa real (sección 8.0).

### 5.1 Pasos

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | Encender | La placa no lleva batería: se enciende al darle corriente. *"Pedrito: El cable, a tu teléfono."* El jugador arrastra el cable del banco al teléfono (o toca **Conectar el cable**). La pantallita: un destello naranja tenue, **el logo de Llavecita** (una llave antigua de perfil, con el nombre debajo; solo al encender) y el inicio, **Sin configurar**, con **Configurar** · **Opciones**. | 0:12 |
| 1b | Contraseña extra | *"Pedrito: Primero, lo de tu contraseña extra."* **Opciones** › **Contraseña extra** › **Frecuencia**: **Desactivada** → **Siempre** (arriba y abajo pasan de una a otra; los dos a la vez, elegir) → atrás. Pensamiento: *"Que me la pida siempre. Cada vez que la abra."* (En el programa real hay una tercera, *solo la próxima vez*, y dos métodos; el juego deja solo "Siempre" y escribirla a mano. Sección 8.0.) | 0:23 |
| 2 | Configurar | **Configurar** → **Empezar** (la otra, **Avanzado**, sale en gris: *"Pedrito: Lo avanzado, otro día."*) → **Crear wallet nueva** · **Recuperar wallet** → *"Pedrito: Nueva. Que nazca aquí."* (Con **Recuperar**: *"Pedrito: ¿Recuperar qué? Esta todavía no tiene nada. Nueva."*) → **12 palabras** · **24 palabras** → *"Pedrito: Doce, como las de Naranjita."* (con 24: *"Pedrito: Con doce basta. Doce."* y se vuelve a elegir). **El PIN no va aquí:** se pone al conectar con Naranjita (E2, paso 12), como en el programa real. | 0:18 |
| 3 | Aviso | La pantallita: *"Estas palabras son tu wallet. Guárdalas protegidas y sin conexión."* · **Seguir**. *"Pedrito: Las ves aquí. No en el teléfono. Y el teléfono, boca abajo."* El teléfono del jugador se pone **boca abajo** (el motor lo atenúa). *"Pedrito: Y yo me doy la vuelta. Tus palabras no las ve nadie. Ni yo."* Pensamiento: *"Rolando, fuera. Pedrito, de espaldas. Solo yo."* | 0:26 |
| 4 | **Las palabras** | **Cuatro palabras por pantalla**, cada una con su número (*"5:  river"*), tres pantallas. Arriba, dos opciones pequeñas: **Anterior** y **Siguiente** (en la primera pantalla, **Salir**; en la última, **Comprobar**), con la selección en **Siguiente**. **Los dos botones a la vez pasan de página**; arriba y abajo cambian la selección. Con **Salir**: *"Pedrito: ¿Salir? Si sales, esas palabras se pierden y hay que crear otras. Sigue."* y no sale (simplificación: en el programa real, salir abandona la wallet recién creada). Las genera el motor (sección 8.3). No se escriben aquí: se estampan en el minijuego 2, con la pantalla a la vista y la palabra que toca resaltada (ayuda del juego). Si el jugador intenta tocar el teléfono: pensamiento *"¿Una foto? No. Ni una foto ni una nota."* (`foto_tentado`) | 1:00 |
| 5 | Antes de estampar | *"Pedrito: Ahora no las apuntes en papel. Van directas a la chapa."* | 0:05 |
| — | → minijuego 2 | | |
| 6 | Comprobar | En la última pantalla de palabras, **Comprobar**. La cajita hace **cuatro rondas**, una por cada grupo de tres palabras (1–3, 4–6, 7–9, 10–12): enseña dos con su número y **la que falta**, por ejemplo *"Confirma la palabra 7"*, con una de **seis opciones**; arriba y abajo pasan de una opción a otra y los dos a la vez eligen. El jugador busca en **la chapa** la fila que pide: sus cuatro letras bastan para reconocer la palabra entera. *"Pedrito: ¿Ves? Con cuatro letras, la reconoces."* (lo dice de espaldas, sin mirar). Si elige otra: *"Incorrecto. Mira tus palabras y vuelve a intentarlo."* y, como en el programa real, la cajita vuelve a enseñar las palabras desde la primera pantalla (en el juego, un toque salta a **Comprobar** otra vez). | 0:53 |
| 6b | **La contraseña extra** | **"Escribe tu contraseña extra"**: un teclado de letras en la pantallita (en el juego, tocando las letras; **solo minúsculas, de 8 a 16, y ninguna de las 12 palabras**; sección 8.3). La elige el jugador; nadie se la da ni se la sugiere. Si es corta, la línea del motor bajo el teclado: *"Mínimo 8 letras."*; si es una de las 12: *"Esa ya está en tu chapa. Inventa otra."* (cuentan como fallo; `extra_corta`). Después, **"Confirma la contraseña extra"** con lo escrito y **No** · **Sí**. *"Pedrito: No me la digas. Y no la estampes."* · *"Pedrito: Apúntala en un papel, con tu letra."* El motor enseña **un papelito** con la contraseña escrita a mano (con `FLAG_SECURE`; sección 8.3). Pensamiento: *"Las 12 en el acero. La contraseña, en el papel. Y cada uno en su sitio."* | 0:45 |
| 7 | Lista | *"Abre tu app de wallet. Si hace falta, te pedirá conectar por el cable."* Sigue en E2, paso 11. | 0:08 |
| | | **Total** (sin la chapa) | **4:10** |

- **Versión mínima** (respaldo del motor): pasos 1, 1b, 2, 4 y 7; la comprobación, de una sola ronda; el paso 6b, entero (no tiene versión corta: la escribe el jugador).
- **Pistas:** *"En la cajita: Opciones, Contraseña extra, Siempre."* · *"Configurar, Empezar y Crear wallet nueva."* · *"Arriba y abajo para moverte; los dos a la vez para elegir."* · *"Los dos botones a la vez, sobre Siguiente, pasan de página."* · *"Las palabras, en la pantallita. No en el teléfono."* · *"Busca en la chapa la fila que te pide y elige esa palabra."* · *"Inventa tu contraseña extra. Larga, y que no tenga que ver contigo."*

## 6. Minijuego 2: "La chapa"

**Qué enseña:** que el papel se moja, se quema y se pudre, y que **el metal aguanta**; que bastan **las cuatro primeras letras** de cada palabra (en la lista no hay dos palabras con esas cuatro letras iguales; las de tres letras, enteras); que van **en orden y numeradas**; que en metal **no se borra**, así que se mira antes de golpear; que **nadie más la ve mientras se hace**; y que la chapa **es** la mitad de la wallet: quien la tenga y adivine la contraseña extra, la tiene.

**Plano "escena":** fondo **IMG-003** (las manos del jugador con el punzón y el martillo sobre una chapa en blanco, en variante por género; sección 13). El motor dibuja encima **la chapa** con doce filas numeradas y, al lado, **la pantallita de la cajita** con su pantalla de cuatro palabras y la que toca resaltada (sección 5, paso 4). **La chapa la sujeta un tornillo de banco.** Pedrito está **de espaldas** y habla en `aside` sin mirar.

### 6.1 Cómo se juega

1. *"Pedrito: El papel se moja, se quema y se lo comen las cucarachas. El acero, no."* · *"Pedrito: Y no hace falta la palabra entera. Con las cuatro primeras letras basta: en la lista no hay dos con esas cuatro letras iguales. Las de tres letras, enteras."* · *"Pedrito: La chapa está en el tornillo. Yo sigo de espaldas."*
2. La cajita enseña la primera pantalla (palabras 1 a 4), con la **1** resaltada. Debajo de la chapa, **la caja de punzones**: las letras de la A a la Z (en orden, sin la Ñ: la lista es inglesa). El jugador toca la letra; un golpe (sonido corto) la estampa en la fila 1. Cuatro golpes, y se resalta la palabra 2. Tras la 4, el jugador pasa a la pantalla siguiente **con los dos botones a la vez sobre Siguiente** (o tocándolo), como en el aparato real. Las palabras de **tres letras** van enteras (tres golpes).
3. **Una letra equivocada:** el motor **no deja golpear** la letra que no toca; el punzón tiembla y sale el pensamiento *"Quieto. Mira antes de golpear: en el acero no se borra."* (cuenta como fallo; `golpe_tentado`). Pedrito no lo ve: está de espaldas. Así la chapa siempre sale bien y nadie se queda con una chapa estropeada.
4. Si sale una palabra de tres letras, pensamiento: *"Esta tiene tres. Entera."* En la quinta, Pedrito, sin mirar: *"Pedrito: El número de cada fila va delante, ¿no? Sin orden, no sirve."*
5. Al terminar las doce: la chapa completa, en grande. *"Pedrito: Ahora, la prueba."* → vuelve a la cajita (minijuego 1, paso 6).
6. Después de la comprobación: *"Pedrito: Esta chapa, con tu papel, es tu wallet. La cajita la puedes perder. Esto no lo puede ver nadie."*

**Tiempo:** entrada 0:20 · doce palabras × 4 golpes (≈ 8 s por palabra, más la lectura) ≈ 2:30 · cierre 0:30 → **≈ 3:20**.

- **Versión mínima** (respaldo del motor): el jugador estampa las palabras 1 a 3; las demás se estampan con una animación rápida, sin texto de Pedrito (él no puede verlas).
- **Pistas:** *"Toca la primera letra de la palabra que enseña la cajita."* · *"Cuatro letras por palabra. Las de tres, enteras."* · *"Los dos botones a la vez, sobre Siguiente, pasan de página."*
- **Seguridad del motor:** la pantalla de la chapa y la de las palabras se protegen contra capturas (`FLAG_SECURE`), como en el capítulo 3; la chapa estampada **no se guarda como imagen** y no sale en "Mis notas" ni en ningún otro sitio después del minijuego.
- **En la vida real, la placa se reinicia sola** si pasan diez minutos sin tocarla con una wallet recién creada y sin PIN, y la olvida (sección 8.0). Estampar doce palabras lleva más que eso. En el juego no pasa; el manual dice que se toque un botón de vez en cuando o se suba ese tiempo en los ajustes.

> **Exactitud:** la lista BIP-39 en inglés está hecha para que **las cuatro primeras letras identifiquen cada palabra** sin dudas; algunas palabras tienen solo tres letras. Las placas de metal para semillas existen y muchas usan justo eso, cuatro letras por palabra. El acero inoxidable aguanta un incendio de casa mucho mejor que el aluminio, que se funde antes (comprobado en la revisión); el manual lo dice sin cifras. Estampar con punzones es un método real y barato.

## 7. Minijuego 3: "La firma"

**Qué enseña:** cómo se gasta desde una hardware wallet sin que la llave salga nunca: **el teléfono prepara el pago sin firmar**, se lo pasa a la cajita **por el cable**, **la cajita enseña en su pantallita a dónde va, cuánto y la comisión**, se firma **con los dos botones a la vez**, y la firma vuelve al teléfono **por el mismo cable**, que lo envía. Por el cable solo pasan el pago sin firmar y la firma; la llave, nunca. Y por qué eso protege: **el teléfono puede mentir; la pantallita, no**. Es la segunda mitad del minijuego del currículo.

**Plano "teléfono + cajita"**, como el minijuego 1. Al principio, **el teléfono de pruebas de Pedrito** (el del capítulo 7) ocupa el lugar del del jugador.

### 7.1 Pasos

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | **La trampa** | *"Pedrito: Antes, mira esto. En mi teléfono de pruebas sigue la copia de Mostrón de ayer. Y esta es mi cajita de pruebas."* · *"Pedrito: Te mando 500 a tu Naranjita. Mándame tu dirección por Susurro."* El jugador la copia él mismo (Naranjita › Recibir › On-chain › **Copiar**) y se la manda a Pedrito por Susurro; la dirección se queda a la vista en su chat. En el teléfono de pruebas, Pedrito la copia del chat, la pega y prepara el pago; **su** cajita de pruebas, conectada por su cable, lo recibe y enseña: *"Envías 500 sats a: bcrt1q…"* con una dirección **casi igual: los primeros grupos coinciden, los últimos no**. | 0:35 |
| 2 | ¿Firmas? | *"Pedrito: Tú decides. ¿Le doy?"* Opciones: **Firmar** → *"Pedrito: Mira el final. Compáralo con la que mandaste."* y se vuelve a elegir (`trampa_tentado`) · **Rechazar** ✔. Al rechazar, el motor pone las dos direcciones una encima de otra y resalta los grupos distintos (como "Comparar" del capítulo 7). | 0:20 |
| 3 | Por qué | *"Pedrito: La copia de ayer hace eso: cuando copias una dirección, la cambia por la suya."* · *"Pedrito: El teléfono te puede enseñar lo que quiera. La cajita te enseña lo que vas a firmar de verdad."* · *"Pedrito: Por eso se mira aquí. Siempre. Principio, medio y final. O entera."* | 0:15 |
| 4 | Preparar | Ahora, con el teléfono del jugador. El jugador copia él mismo su dirección: Naranjita › **Recibir** › **On-chain** › **Copiar** (la siguiente, sin usar). Después, tarjeta **Cajita** › **Enviar** → **Pegar** → **Importe: 1 000** → **Comisión** (la cola ya se llena, pero aquí no se mira): **Baja · 2 sat/vB · 280 · puede tardar horas** ✔ (*"Pedrito: Para probar, sin prisa."*; con Normal o Alta: *"Pedrito: ¿Prisa por mandarte a ti mismo?"* (`m`) / *"¿Prisa por mandarte a ti misma?"* (`f`) / *"¿Prisa por mandar a tu propio teléfono?"* (`n`), y se vuelve a elegir) → **Resumen** → botón **Firmar con la cajita**. | 0:50 |
| 5 | Por el cable | Naranjita: *"Mira tu hardware wallet."* (el cable ya está puesto). La cajita **se cerró sola** al rato sin usarla (en el programa real, a los diez minutos por defecto; sección 8.0): *"Pedrito: Se cierra sola cuando no la usas. Mejor así."* En la cajita: **"Abrir la cajita"**, PIN (seis toques) → *"Comprobando…"*; en Naranjita, *"Preguntando al servidor de la cajita…"* (≤ 1 s). Después del PIN: **"Escribe tu contraseña extra"** y **"Confirma la contraseña extra"** (como en el minijuego 1, paso 6b). | 0:53 |
| 6 | **Lo que enseña la cajita** | Una pantalla por salida que no es suya: *"Envías 1 000 sats a: bcrt1q…"* (la dirección entera, en grupos); y al final, **"Firmar el pago"**, con *"Comisión: 280 sats"* y **✗** · **✓**. *"Pedrito: ¿Es tu dirección?"* El jugador compara el principio, un grupo del medio y el final con su Naranjita (Recibir). *"Pedrito: ¿Y el cambio, lo que sobra? Ese no te lo enseña: comprueba ella sola que vuelve a una dirección suya. Naranjita sí te lo dice: 5 720."* | 0:30 |
| 7 | Firmar | **✓**, con los dos botones a la vez. La cajita firma y vuelve a su inicio. | 0:08 |
| 8 | De vuelta | Naranjita: *"Firma recibida."* → **Enviar**. *"Enviado · Pendiente."* | 0:10 |
| 9 | Fin | *"Pedrito: La llave no salió de la cajita. Salió una firma, y una firma solo sirve para ese pago."* | 0:05 |
| | | **Total** | **3:46** |

- **Versión mínima** (respaldo del motor): pasos 4 a 9, sin la trampa (la contraseña extra, entera).
- **Pistas:** *"Compara la dirección con la que mandaste: principio, medio y final."* · *"En Naranjita: la tarjeta Cajita, Enviar."* · *"Tu contraseña extra está en tu papel."* · *"Mira la pantallita de la cajita y firma: los dos botones a la vez en el ✓."* · *"En Naranjita, Enviar."*
- **La trampa no hace perder nada:** es la cajita de pruebas de Pedrito, con su propia wallet, y el pago nunca se firma. Ni el teléfono de pruebas ni la cajita de pruebas ven la wallet del jugador.

> **Exactitud:** el pago sin firmar es una **PSBT** (BIP-174, *Partially Signed Bitcoin Transaction*); el manual la nombra una vez. Aquí va **por el cable USB**, como en las placas sin cámara (sección 8.0). Pasarla por QR, sin cables, es lo que se llama **air-gapped**: hace falta una cámara en el aparato, y esas placas cuestan más; las hardware wallets con cámara suelen usar QR animados (formato UR) cuando el pago no cabe en uno (comprobado en la revisión). Con cable, el teléfono y la cajita hablan directamente: la protección sigue siendo **mirar la pantallita antes de firmar**, pero se le abre una puerta más al aparato (manual). La cajita enseña las salidas y la comisión porque **firma justo eso**; el **cambio** vuelve a una dirección de la propia cajita, y una buena hardware wallet comprueba que de verdad es suya. El programa real **no enseña el cambio que ya comprobó** y termina con una pantalla de firma con la comisión (sección 8.0). El malware que **cambia direcciones en el portapapeles** existe y es común. Una hardware wallet no sabe a dónde *querías* mandar: por eso se compara su pantalla con la dirección que te dio quien cobra.

### 7.2 Minijuego 5: "Dos botones" (E7)

**Qué enseña:** que la cajita **se puede usar sin guardar nada**: se le escriben las palabras de la chapa, firma y al apagarse lo olvida; que no necesita PIN, ni servidor, ni internet; y cuál es su precio, **escribir con dos botones**. El teclado ayuda: **solo enciende las letras que pueden seguir** y, cuando quedan diez palabras posibles o menos, **las enseña en una lista** para elegir. Y que **sin la contraseña extra, o mal escrita, las mismas 12 palabras abren otra wallet**.

**Plano "teléfono + cajita"**, con **la chapa** al lado (la dibuja el motor con las 12 filas del minijuego 2, con `FLAG_SECURE`) y **el papelito** del minijuego 1. Nadie habla: el jugador está solo en casa.

**Los botones, de verdad** (aquí no se toca la pantallita; sección 8.1): **arriba**, la letra o la opción anterior; **abajo**, la siguiente; **los dos a la vez**, elegir. Si se mantiene apretado uno, el cursor corre solo.

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | Sin guardar | En la cajita, en su inicio (**Guardada**): **Opciones** › **Sin guardar** → *"¿Entrar sin guardar, con tus palabras?"* → **Seguir** → **Recuperar wallet**: **12 palabras** → **Cómo escribirlas**: **Palabra** · **Número** → **Palabra**. (Con **Número**, pensamiento: *"¿El número de cada palabra en la lista? No lo tengo. Tengo las letras."* y se vuelve a elegir.) | 0:24 |
| 2 | **La palabra 1** | **"Escribe la palabra 1"**. Debajo, el teclado en tres filas, **A–J**, **K–S** y **T–Z**, con una tecla de borrar. **Solo se encienden las letras con las que puede empezar o seguir una palabra de la lista**; el cursor salta las apagadas y **empieza en una letra al azar** (como el programa real). El jugador busca la primera letra de la fila 1 de la chapa con arriba y abajo y la elige con los dos. Cuando quedan diez palabras posibles o menos, la cajita pasa a **"Elige la palabra 1"**: una lista que se recorre con arriba y abajo, con borrar al final, y el jugador elige la de su chapa. Si elige otra: *"Esa no es la de la fila 1. Mira la chapa."* (no se avanza; simplificación del juego). | 0:35 |
| 3 | **Cinco minutos después** | Pensamiento: *"Once más, igual. Despacio."* Línea `system`: *"Cinco minutos después."* La pantallita ya tiene las 12 escritas: el tiempo pasa con la elipsis, sin animación (decisión de la persona, 10 de diciembre de 2026). `# REVISAR`: cuánto se tarda de verdad en una placa; si son bastante más de cinco minutos, la línea dice lo medido. | 0:10 |
| 3b | La contraseña extra | **"Escribe tu contraseña extra"** (tocando las letras, como en el minijuego 1; con los botones serían varios minutos) → **"Confirma la contraseña extra"**, **Sí**. Si la escribe distinta de la del minijuego 1, la cajita no se queja (no puede saberlo) y **Naranjita no la reconoce**: *"Esta no es tu Cajita. 0 sats. ¿Escribiste bien la contraseña extra?"* Pensamiento: *"Las mismas 12 palabras. Y otra wallet, vacía."* → **Volver a escribirla** (simplificación: en el aparato real se sale y se empieza otra vez) o **Miro el papel** (el motor enseña *"el papel donde la apuntaste"*, el papelito; pensamiento: *"Por eso está apuntada."*). (`extra_fallo`) | 0:30 |
| 4 | Lista | La cajita, en su inicio: **Activa**, con un reloj de arena (sin guardar) y su huella (sección 8.2). Naranjita: *"Es tu Cajita."* (la misma llave pública que la tarjeta). Pensamiento: *"Doce así es un buen rato. Pero no le pido permiso a nadie."* | 0:11 |
| | | **Total** | **1:50** |

- **Versión mínima** (respaldo del motor): solo los pasos 1, 3 y 4, y el 3b entero.
- **Pistas:** *"En la cajita: Opciones, Sin guardar."* · *"Arriba y abajo para moverte; los dos a la vez para elegir."* · *"Busca en la lista la palabra de la fila 1 de tu chapa."* · *"Tu contraseña extra está en tu papel."*
- **Seguridad del motor:** como en los minijuegos 1 y 2, `FLAG_SECURE` en la chapa, el papelito y el teclado; nada se guarda como imagen. Lo que se escribe en la cajita sin guardar **no se guarda en ningún sitio** del motor más allá de la semilla y la contraseña extra que ya tiene (sección 8.3).
- **Si las palabras no coinciden** (no puede pasar en el juego: la palabra 1 se frena y las demás las pone el motor): en la vida real, otra palabra daría otra wallet, con otra llave pública, y la app no la reconocería; además, la última palabra lleva una comprobación y el programa avisa si las 12 no forman una frase válida. El manual lo dice.

> **Exactitud** (programa real; sección 8.0): con una wallet guardada y cerrada, **Opciones** ofrece **sin guardar** **sin pedir el PIN** y sin servidor; las claves se calculan solo en la memoria y se olvidan al apagar **o al reiniciarse** (con el cable puesto, a los diez minutos sin tocarla; en el juego no pasa, y Acelerar llega antes). El camino real es el del paso 1: pregunta, **Recuperar wallet**, 12 o 24 palabras y, como en esta manera el programa entra en modo avanzado, **Palabra** o **Número**. El teclado de palabras tiene tres filas en orden alfabético, **solo activa las letras posibles** de la lista BIP-39, empieza en una letra al azar y, con diez candidatas o menos, las enseña en una lista. Al terminar, comprueba que las 12 forman una frase válida y avisa si no. Si la contraseña extra está activada, la pide justo después. En una placa sin cámara, las palabras se escriben así; las que tienen cámara pueden leerlas de un QR. Escribir las 12 con dos botones lleva, según una estimación, **de 10 a 20 minutos** (`# REVISAR`: estimación sin confirmar; ni la historia ni el manual dan la cifra hasta comprobarla en una placa, y la elipsis del paso 3 se ajusta a lo medido).

## 8. La cajita (motor)

### 8.0 La cajita en la vida real (comprobado el 10 de diciembre de 2026)

Esto es la base de la historia, del manual y de los límites. **En la historia no sale ningún nombre real**: ni de la placa, ni del programa, ni de las tiendas. Los textos de la cajita se traducen y se adaptan de los del programa real, con voz propia y sin nombrarlo. **Cómo funciona la cajita se comprobó contra el firmware de un proyecto libre de hardware wallet. Las referencias al código no van en esta spec.** Esta sección solo dice qué hace.

**El mundo real** (para el manual, sección 12):

- **El programa.** **Blockstream Jade** es una hardware wallet cuyo programa es **libre** (licencia **MIT**, código en GitHub). Su repositorio trae una **guía "hazlo tú mismo"** para instalarlo en placas ESP32 de uso general. La propia guía avisa: **no** instalar el programa casero en un Jade oficial ni el oficial en una placa casera. Otros proyectos libres parecidos, en la sección 12 ("Proyectos reales").
- **Las placas que sirven** (según esa guía, con su precio aproximado):
  - **LilyGO T-Display** (ESP32): **unos 10 USD**, pantallita de 1,14", **dos botones**, sin batería (tiene conector), **sin carcasa** de serie y **sin cámara**. Se conecta por USB-C. Es la de la portada del capítulo (`07-the-hook/IMG-002`). Otra guía de la comunidad da **8 a 11 USD**. Que las apps la reconozcan por USB depende del **chip USB-serie** de cada placa, porque los identificadores USB salen de ese chip (`# REVISAR` con la placa concreta).
  - **LilyGO T-Display S3**: unos 15 USD, también sin cámara (las apps pueden no reconocerla por USB sin ajustes).
  - **Con cámara** (para firmar por QR): LilyGO **T-Display S3 Pro Camera**, unos 50 USD; LilyGO T-Camera Plus, 30 a 50 USD con soldadura; montajes con ESP32-CAM o ESP32-S3 con cámara aparte, de 10 a 25 USD con cables y algo de maña. M5Stack y Waveshare tienen otras, de 16 a 60 USD.
  - `# REVISAR`: el precio de hoy de cada placa en la tienda de LilyGO (la web no se pudo leer; las cifras son las de la guía de Jade) y si se consiguen en Cuba.
- **Cómo se instala.** Hace falta **un ordenador** y el cable USB: se compila el programa con las herramientas de Espressif (ESP-IDF) o con la imagen de Docker del proyecto, o con **guiones de la comunidad** que lo hacen casi solos (por ejemplo, `epiccurious/jade-diy`, para Linux, macOS y ChromeOS). **No hay instalador web oficial** para las placas caseras (comprobado: la guía solo explica compilarlo). Si alguien da un archivo ya hecho, hay que comprobar su sello, como en el capítulo 7. Compilarlo uno mismo desde el código oficial, con el sello del código comprobado, es en sí una forma de comprobarlo. El firmware oficial de los Jade de tienda es **reproducible** (cualquiera puede rehacerlo y comparar), pero eso es para los aparatos de la marca, no para las placas.
- **Lo que trae de serie la versión casera:** **Bluetooth encendido** y **modo de depuración**. La guía explica cómo **quitar el Bluetooth** (y toda radio), quitar la depuración y activar el **arranque seguro con cifrado de la memoria** (*secure boot*), que imita lo de un Jade de tienda pero **no tiene vuelta atrás** y obliga a guardar una llave propia para firmar las actualizaciones. **Pedrito compiló el programa sin Bluetooth y sin el modo de depuración** (en E2: *"sin el Bluetooth y sin el modo de pruebas"*) y **no activó el arranque seguro** (decidido el 10 de diciembre de 2026): es uno de los límites que se dicen en la historia (sección 4.2), y el manual explica cómo se activa y por qué no tiene vuelta atrás. **Como lo compiló él, de su archivo no hay sello publicado:** lo que comparó es el sello del código que bajó (E2).
- **Límites honestos frente a una de tienda:** sin chip de seguridad y, si no se activa el arranque seguro, **quien la tenga en sus manos un rato puede cambiarle el programa** por uno que robe (el ataque de "la criada malvada"; sin guardar, el programa trucado se llevaría las palabras la próxima vez que se escriban) o **cambiarte la placa por otra igual**. Lo guardado con PIN va cifrado, y la llave depende también del servidor, así que sacarlo no es fácil; aun así, hay ataques físicos publicados incluso contra el Jade de tienda (una guía de la comunidad enlaza uno, de la empresa Ledger). Por eso: **controlar quién la toca**, guardarla, y si se pierde, mover los sats con la chapa y la contraseña extra. A cambio, tiene una ventaja: **quien vende la placa no sabe que es para Bitcoin** (no hay lista de compradores de hardware wallets que robar).
- **Otros programas libres en placas baratas:** **SeedSigner** (Raspberry Pi Zero con cámara y pantalla; no guarda la semilla y firma por QR), **Krux** (placas Kendryte K210 con cámara) y **Specter DIY** (placa de desarrollo STM32 con pantalla táctil). En ESP32 hay otros proyectos pequeños (por ejemplo, el *Bowser* de LNbits, **archivado desde 2022**) que **no** conviene recomendar. Detalle en la sección 12.
- **Precios de las de tienda** (webs oficiales, 10 de diciembre de 2026, en USD, sin envío): Blockstream Jade **Core 99** y **Plus 149** (con rebaja, 78 y 118); el Jade clásico, 67; Trezor **Safe 3, 39**, **Safe 5, 79**, **Safe 7, 179** (pueden ser precios de rebaja); Coldcard **Mk5, 219** (antes 269) y **Q, 319** (antes 369). `# REVISAR` qué tiendas envían a Cuba (lo normal es que no) y los precios antes de publicar el manual.
- **Qué es eso para un salario cubano:** con el salario del juego (7 074 CUP) y la tasa de cada mes (515, 590 o 730 CUP por dólar), el salario vale de **9,69 a 13,73 USD**. La placa de 10 USD cuesta **de 0,7 a 1 salario**; una de 40 USD, de 3 a 4 salarios; una de 150 USD, de 11 a 15; una de 320 USD, de 23 a 33 (sección 11.2).
- **Fuentes:** `github.com/Blockstream/Jade` (README, guía "hazlo tú mismo", `REPRODUCIBLE.md`, `CHANGELOG.md` con la versión 1.0.42 del 25 de noviembre de 2026, y la configuración de la T-Display); `help.blockstream.com/blockstream-jade/add-more-security-functionality/use-cases-for-temporary-signer` y `…/set-up-a-personal-blind-oracle`; `blockstream.com/jade` (precios y preguntas sobre el oráculo y el chip de seguridad); `store.blockstream.com`; `trezor.io` (datos de producto de Safe 3, 5 y 7); `store.coinkite.com`; `github.com/epiccurious/jade-diy`; `seedsigner.com`; `github.com/selfcustody/krux`; `github.com/cryptoadvance/specter-diy`; `github.com/arcbtc/bowser-bitcoin-hardware-wallet` (archivado).

#### 8.0.1 Cómo funciona la cajita (comprobado en el firmware)

Lo que hace el programa real, contado con los nombres del juego. La base de E2, E7 y los minijuegos 1, 3 y 5.

- **Con PIN (semilla guardada).** No hay chip de seguridad. Guarda **cifrado** lo que sale de las palabras con una llave que sale del PIN, de un secreto del aparato y de **un servidor remoto**, un "oráculo ciego" que no ve ni el PIN ni la wallet. El servidor tiene una dirección normal y otra en la red Tor. La placa no tiene internet: **la consulta la hace la app** del teléfono o del ordenador. El PIN tiene **seis cifras**, y cada una se elige con los botones, empezando en una cifra al azar y sin enseñarla. Se puede poner **un servidor propio**, pero tiene que estar encendido y al alcance cada vez que se abre la cajita.
- **El PIN se pone al conectar con la app, no al crear.** Al crear, la wallet queda **solo en la memoria** y la placa enseña que se abra la app de wallet, que pedirá conectar por el cable. Cuando la app se conecta y pide abrirla, el programa pide el PIN nuevo y repetirlo, enseña que lo está guardando y habla con el servidor. **Poner el PIN también pasa por el servidor.** **Si se desenchufa antes de conectar, o si se reinicia a los diez minutos sin tocarla, la wallet recién creada se pierde** (comprobado en la revisión).
- **Sin Bluetooth y sin cámara no hay pantalla de elegir conexión:** el programa da por hecho el cable.
- **Abrir la cajita.** Con la wallet guardada, el inicio dice que está guardada y ofrece **Conectar** y **Opciones**. Cuando la app pide abrirla: PIN, "comprobando" y consulta al servidor. **Con la contraseña extra activada, la pide después del PIN, en cada apertura.** Abierta, el inicio dice que está activa, con un círculo lleno (con PIN) o un reloj (sin guardar) y la **huella** de la wallet en ocho caracteres.
- **Si el servidor no contesta**, el programa pregunta si reintentar y, si se dice que no, da un error de red o del servidor. **No gasta intento:** el contador de intentos del aparato solo baja cuando ya hay respuesta del servidor y se prueba a descifrar. (El servidor lleva también su propia cuenta; por eso el manual dice que ese intento *normalmente* no cuenta.)
- **Si el PIN está mal:** avisa de que es incorrecto, de que quedan dos intentos y del último intento. Hay **tres intentos** y, al agotarlos, **borra lo guardado** (no borra el ajuste de la contraseña extra). La placa queda sin configurar y se vuelve a llenar con **Recuperar wallet**, las 12 palabras y la contraseña extra (y otro PIN, que otra vez pasa por el servidor), o se usa sin guardar.
- **Se cierra sola:** a los **diez minutos** sin tocarla, por defecto (se cambia en los ajustes; antes avisa unos segundos). Sin corriente se apaga. **Con el cable puesto y una wallet abierta, se reinicia**: con PIN, al volver pide el PIN; **sin guardar, o con una wallet recién creada y sin PIN, lo olvida todo**. Por eso en el minijuego 3 vuelve a pedir el PIN.
- **Sin guardar.** Está en **Opciones** sin wallet y con la wallet cerrada. Pregunta si se quiere entrar con las palabras, va directa a **Recuperar wallet** en modo avanzado (así que pregunta **Palabra** o **Número**), calcula las claves **solo en la memoria**, **se salta el PIN**, **no habla con el servidor** y todo se olvida al apagar o al reiniciarse.
- **Crear y comprobar.** **Configurar** › **Empezar** (o **Avanzado**) › **Crear wallet nueva** · **Recuperar wallet** › **12 palabras** · **24 palabras**. Un aviso de que esas palabras son la wallet y hay que guardarlas protegidas y sin conexión. Las palabras salen **de cuatro en cuatro**, con su número. **Arriba, dos opciones: la anterior (en la primera página, salir) y la siguiente (en la última, comprobar), con la selección en la siguiente; arriba y abajo cambian la selección y los dos a la vez pasan de página.** El programa pone un "ruido" de fondo detrás de cada palabra para que no se lea de reojo (el juego no lo pone: sección 8.1). Comprobación: **por cada grupo de tres, una palabra al azar** que se elige **entre seis opciones** (ocho con 24 palabras); si se falla, avisa y vuelve a enseñar las palabras desde el principio.
- **El teclado de palabras:** tres filas, A–J, K–S y T–Z, más borrar; **solo activa las letras posibles** y empieza en una al azar; con **diez candidatas o menos**, las enseña en lista. Al final valida la frase.
- **La contraseña extra** (en el programa, *BIP39 Passphrase*). Está en **Opciones** sin wallet y con la wallet cerrada, no con la cajita abierta. Tiene **Frecuencia** (desactivada, solo la próxima vez, siempre) y **Método** (a mano, texto libre; o con palabras de la lista). **Viene desactivada.** **El ajuste se guarda en la placa: Restablecer lo borra** (vuelve a desactivada) y **tres PIN malos no**. La pide **justo después de las palabras**, al crear, al recuperar o al entrar sin guardar, y, con la wallet guardada, **después de cada PIN**. Se escribe en la placa con un teclado de minúsculas, mayúsculas y símbolos, **de hasta 100 caracteres y sin mínimo**, y se confirma en una pantalla que la enseña con **No** y **Sí**. **No se guarda nunca**: con PIN, lo que se guarda cifrado son las palabras, y la contraseña extra se pide cada vez. **El programa no puede saber si está bien**: con otra, sale otra wallet, con otra huella.
- **Firmar:** una pantalla por salida que no es suya, **el cambio que comprobó no se enseña**, y al final una pantalla de firma con la comisión. **Comprobar una dirección:** la pide la app y la placa la enseña para aceptarla o no; **la selección empieza en rechazar**. Pasar la llave pública **no pide confirmación** en la placa (comprobado en la revisión).
- **Restablecer.** **Opciones › Dispositivo › Restablecer** pregunta si borrar todo el PIN y la wallet, avisa de que no se puede deshacer, pide escribir **un número de seis cifras al azar** que enseña la pantalla, **lo borra todo** sin pedir el PIN (también el ajuste de la contraseña extra) y reinicia la placa, así que también se olvida lo escrito sin guardar.
- `# REVISAR`: que Green (la app de Blockstream) funcione con la T-Display por USB-C con OTG en Android y que firme sin sincronizar; el juego no lo necesita, pero el manual lo menciona.

### 8.1 Cómo se ve

**Como en la portada del capítulo** (`07-the-hook/IMG-002`, ya aceptada): **una placa desnuda**, sin carcasa, hecha para inventos, que no lleva marca a la vista: la placa oscura con sus contactos dorados por los bordes, **pantallita a color** alargada (la dibuja el motor con la paleta "Latón", abajo), **dos botones** pequeños junto al **puerto USB-C** y **un cable** corto que va al teléfono. **Sin cámara.** La pieza del kit es IMG-004 (sección 13). El motor dibuja la pantalla dentro y el cable entre la placa y el teléfono.

**Paleta "Latón"** (decidida por la persona, 10 de diciembre de 2026, sobre una propuesta de paleta): fondo negro carbón, letra crema y **acento latón** (dorado pálido, como los contactos de la placa). **El naranja solo sale en el destello de arranque y en el punto del logo.** Así la pantallita no se confunde con Naranjita cuando salen juntas, justo cuando el juego enseña a comprobar la dirección en la cajita y no en el teléfono.

| Papel | Hex | Contraste |
|---|---|---|
| Fondo | `#101214` (negro frío) | |
| Botón sin foco, caja de texto, tecla borrar | `#1C1F22` | |
| Texto | `#EEE7D7` (crema) | 15,2 (13,4 sobre botón) |
| Secundario (títulos, números de palabra, huella) | `#9C978B` | 6,4 (5,7 sobre botón) |
| Apagado (letras imposibles, "Avanzado") | `#45484C` | 2,0 (a propósito: desactivado) |
| Foco (relleno de lo elegido) | `#E0C070` (latón), con tinta `#15130D` encima | 10,7; tinta, 10,6 |
| ✓ | `#8CCB7A` | 9,8 |
| ✗ y avisos | `#F07A6B` | 6,9 |
| Logo | llave latón `#E0C070` con un punto naranja `#F7931A` en el ojo | |
| Destello de arranque | `#F37112` al 35 %, que se funde en 0,4 s | |
| Placa | negra mate `#17181A`, contactos `#C9A24A`, botones `#B8B2A6`, USB-C `#8E8A82` | |

- **La opción elegida, rellena** de latón con su texto en tinta oscura. **✓ y ✗ se distinguen por la forma**, no solo por el color; con foco, el símbolo pasa a tinta sobre el latón. Los avisos que no tienen vuelta atrás (Restablecer, último intento, error de red), en coral y con un triángulo delante. Latón y naranja nunca van uno sobre otro.
- **Letra:** la del sistema para menús y botones; **monoespaciada** del sistema para las palabras, la dirección, la huella y el teclado. **Ninguna fuente nueva** en el APK.
- **Sin barra de estado ni nombre** en las pantallas de uso; el título de cada pantalla, pequeño, en el color secundario.
- **Logo de Llavecita:** **una llave antigua de ojo redondo, de perfil**, en latón, con el punto naranja en el ojo y **"Llavecita"** debajo (y la versión en gris). **Solo al encender**, después del destello. `# REVISAR` antes de publicar que no se parezca a los logos de otras wallets con "llave" en el nombre.
- **Sin "ruido" detrás de las palabras** (el programa real lo pone; en una pantalla tan pequeña costaría leerlas). Nadie las ve igual: Pedrito, de espaldas; Rolando, fuera.
- **Tamaño:** en el plano "teléfono + cajita", **la pantallita mide al menos 220 dp de ancho**; si no cabe, la letra mínima sube a **11 sp**, aunque quepan menos cosas. `# REVISAR` en un teléfono de 2–3 GB de RAM.
- **Animaciones reducidas:** sin destello.
- **En viñetas futuras**, si la cajita sale encendida, el encargo dirá "pantallita oscura con un detalle dorado pálido, no naranja".
- El manual puede decir que en una placa de verdad los colores pueden ser otros: el programa real deja elegir tema.

**Los dos botones, tres acciones** (decisión de la persona, 10 de diciembre de 2026, fiel al programa real; sección 8.0.1). Con la placa tumbada y la pantallita a lo ancho, un botón queda **arriba** y otro **abajo**, a un lado del puerto:
- **Arriba:** la opción, letra o cifra **anterior**.
- **Abajo:** la **siguiente**.
- **Los dos a la vez:** **elegir** (el programa lo cuenta al soltarlos). **En las páginas de palabras, los dos a la vez sobre Siguiente pasan de página.**
- **Mantener apretado** uno: el cursor corre solo.

En la placa de 10 dólares, **girar la pantalla** en los ajustes intercambia los botones para que sigan el lado físico. `# REVISAR` en una placa cuál queda arriba con la pantalla sin girar; el juego dibuja arriba el de "anterior" y lo dice el manual.

Las pantallas no tienen botones "Rechazar" ni "Firmar" físicos: **✗** y **✓** son opciones en la pantallita; se va a una con arriba o abajo y se elige con los dos.

### 8.2 Pantallas

Inspiradas en las del programa real (sección 8.0.1), con textos propios en español y sin su nombre. El motor las dibuja.

1. **Encendido:** destello naranja tenue (con animaciones reducidas, sin destello) y **el logo**: la llave de latón con *"Llavecita"* debajo y la versión en gris (sección 8.1). Es la única pantalla con nombre.
2. **Inicio.** Arriba, dos opciones grandes, la elegida rellena; abajo, una línea de estado:
   - **Sin configurar:** **Configurar** · **Opciones**.
   - **Guardada** (con wallet y PIN, cerrada): **Conectar** · **Opciones**. Al tocar Conectar: *"Abre tu app de wallet. Si hace falta, te pedirá conectar por el cable."*
   - **Activa** (abierta): **Sesión** (**Salir**, **Apagar**) · **Opciones**. Abajo, **un círculo** (con PIN) o **un reloj de arena** (sin guardar) y **la huella** de la wallet, ocho letras y cifras (en el juego, derivada de la semilla y de la contraseña extra; nadie la comenta en la historia; el manual la explica).
3. **Opciones**, según el estado:
   - Sin configurar: **Sin guardar** · **Contraseña extra** · **Dispositivo** (**Ajustes**, **Información**). (Retoque de la revisión final, 10 de diciembre de 2026: antes, **Ajustes** suelto, y desde aquí no se llegaba a Información. Restablecer no sale: no hay nada que borrar. `# REVISAR` en el programa real qué enseña Dispositivo sin wallet.)
   - Guardada (cerrada): **Contraseña extra** · **Dispositivo** (**Ajustes**, **Restablecer**, **Información**) · **Sin guardar**. Todas funcionan **sin PIN y sin servidor**.
   - **Información** (en Dispositivo): la versión, en gris, y un texto del motor, como el "Acerca de" de Naranjita: *"Aparato del juego. No escribas aquí las palabras ni la contraseña extra de una wallet real."* Nadie lo nombra en la historia.
   - Activa: **Wallet** · **Dispositivo** · **Seguridad**. En el capítulo no se usan; si se tocan, *"Pedrito: Eso no hace falta hoy."*
4. **Contraseña extra:** **Frecuencia** (**Desactivada** · **Siempre**) y **Método** (**A mano**, fijo). El juego no enseña *solo la próxima vez* ni *palabras de la lista* (manual).
5. **Configurar:** **Empezar** · **Avanzado** (gris) → **Crear wallet nueva** · **Recuperar wallet** → **12 palabras** · **24 palabras**.
6. **Palabras:** cuatro por pantalla, *"1:  river"*, en monoespaciada, sin ruido de fondo. Arriba, **Anterior** (en la primera, **Salir**) y **Siguiente** (en la última, **Comprobar**), con la selección en **Siguiente**; **los dos botones a la vez pasan de página**.
7. **Comprobar:** *"Confirma la palabra N"*: las dos vecinas con su número y, en medio, una de seis opciones que se cambia con arriba y abajo. Cuatro rondas.
8. **Teclado de palabras:** *"Escribe la palabra N"*, tres filas (A–J, K–S, T–Z) y borrar; solo se encienden las letras posibles; el cursor empieza en una al azar. Con diez candidatas o menos, *"Elige la palabra N"*: una lista con borrar al final.
9. **Teclado de la contraseña extra:** *"Escribe tu contraseña extra"*, letras minúsculas (en el juego, solo de la a a la z, sin acentos ni ñ, **de 8 a 16**; sección 8.3), con la línea del motor *"Mínimo 8 letras."* mientras sea corta, y **"Confirma la contraseña extra"** con lo escrito y **No** · **Sí**.
10. **PIN:** *"PIN nuevo"* y *"Repite el PIN"* al conectar; *"Abrir la cajita"* al abrirla. Seis puntos que, en el juego, se rellenan con toques, **sin cifras** (simplificación; en la placa, cada cifra se elige con los botones). El motor no guarda ningún PIN; solo que la cajita lo tiene. Después, *"Guardando el PIN…"* o *"Comprobando…"*, y Naranjita enseña *"Preguntando al servidor de la cajita…"* (≤ 1 s). Según la línea `cajita_server` (sección 15), la cajita se abre o dice **"Error de red. No se pudo hablar con el servidor. ¿Reintentar?"** (**No** · **Sí**) y, con No, *"Error de red o del servidor."* Con `up`, un PIN mal puesto (no pasa en el juego) diría *"PIN incorrecto"*, avisaría *"Quedan dos intentos"* y *"Último intento"* y, al tercero, borraría lo guardado.
11. **Sin guardar:** *"¿Entrar sin guardar, con tus palabras?"* → **Recuperar wallet** → **12 palabras** → **Cómo escribirlas**: **Palabra** · **Número** → el teclado de palabras.
12. **Comprobar una dirección** (la pide Naranjita): *"Comprueba la dirección"*, la dirección en grupos de cuatro, en monoespaciada, con el principio, un grupo del medio y el final destacados en crema sobre una caja gris (ayuda del juego) y el resto en secundario, y **✗** · **✓**. **La selección empieza en ✗**, como en el programa real: para aceptar hay que moverse a ✓.
13. **Revisar y firmar** (lo pide Naranjita): una pantalla por salida que no es de la cajita (*"Envías 1 000 sats a: bcrt1q…"*), y al final **"Firmar el pago"**, con la comisión, y **✗** · **✓**. **El cambio no sale**: la cajita comprueba sola que vuelve a una dirección suya (Naranjita sí lo enseña en su Resumen). Que sustituye a un pago pendiente también lo dice Naranjita.
14. **Restablecer:** *"¿Borrar el PIN y la wallet de esta cajita? No se puede deshacer."* (**No** · **Sí**, en coral con su triángulo) → *"Para confirmar, escribe: 4 8 1 0 5 7"* (seis cifras al azar; en el juego, se tocan) → se reinicia, **Sin configurar**, y la contraseña extra vuelve a **Desactivada**.
15. **Sin cable:** la pantallita apagada (la placa no tiene batería). Al quitar el cable se olvida lo que no estaba guardado.

### 8.3 La semilla de la cajita y la seguridad del motor

- **Otra semilla**, distinta de la de Naranjita: BIP-39, 12 palabras, lista inglesa, generada **en el teléfono** con un generador aleatorio seguro, como la de Naranjita (esquema §2.5). Direcciones BIP-84 en regtest (`bcrt1q…`), cuenta `m/84'/1'/0'`. **La wallet de la cajita sale siempre de las 12 palabras más la contraseña extra** (BIP-39), y su llave pública y su huella son las de esa wallet.
- **Se guarda solo en el almacenamiento privado de la app**, excluida de la copia automática de Android, nunca en registros, como la de Naranjita (esquema, notas de seguridad del capítulo 3). Las pantallas de palabras, de la chapa y del papelito, con `FLAG_SECURE`.
- **La contraseña extra, en el motor.** La escribe el jugador: **solo minúsculas de la a a la z, de 8 a 16 letras**, y **ninguna de las 12 palabras de la cajita**. Mientras sea corta, *"Mínimo 8 letras."*; si es una de las 12, *"Esa ya está en tu chapa. Inventa otra."*. Se guarda **como la semilla** (almacenamiento privado, fuera de la copia de Android, nunca en registros), porque el motor la necesita para firmar y para **enseñar el papelito** si el jugador no la recuerda (*"el papel donde la apuntaste"*; minijuego 5, paso 3b). Que el motor la guarde no se dice en la historia; el manual lo cuenta en lo que el juego simplificó, y avisa de que se invente una solo para el juego. Cada vez que la cajita la pide, el motor deriva la wallet con lo escrito: si no coincide, sale **otra wallet** (Naranjita: *"Esta no es tu Cajita."*), sin otro aviso.
- **El ajuste de la contraseña extra** es un estado aparte de la cajita, `cajita_passphrase_on` (sección 15): lo pone `hw_passphrase_on` y lo quita `hw_reset`. Tres PIN malos no lo tocan (no pasa en el juego).
- **Naranjita no la conoce:** solo recibe la **llave pública extendida** (sección 9.4). El motor mantiene esa separación también por dentro, para que el código enseñe lo mismo que la historia (la firma la hace el módulo de la cajita).
- **Recuperar en la cajita** solo acepta semillas que generó el propio juego (como Naranjita: *"Esas palabras no son de esta wallet."*). En este capítulo no se usa.
- **Si se cierra la app** a mitad del minijuego 1, 2 o 5, se retoma al principio de ese minijuego **con la misma semilla** (y la chapa, en la palabra donde iba; la contraseña extra, si ya se había confirmado).
- **Las dos maneras, en el motor.** El motor guarda la semilla de la cajita **siempre** (la necesita para firmar en todos los capítulos); lo que cambia es **el estado de la cajita** que se enseña (`cajita_modo`, sección 15): `stored` (con PIN: abre con el PIN si `cajita_server: up`) o `temporary` (sin guardar: hay que pasar por el minijuego 5, o su versión mínima, antes de firmar o de comprobar una dirección). Desde E7, **las dos pueden llegar al capítulo 9** (D2). Tras **Restablecer**, la cajita está sin configurar (`cajita_pin_set: false`, `cajita_passphrase_on: false` hasta que se vuelve a activar) y se usa sin guardar. Que el motor guarde la semilla por dentro no se dice en la historia; el manual lo cuenta en lo que el juego simplificó.
- **El motor no reinicia la cajita a los diez minutos** (simplificación; manual).

> **Exactitud:** una hardware wallet real guarda la semilla en su memoria (a veces en un chip seguro) y la protege con el PIN; algunas **no guardan nada** y leen la semilla de un QR cada vez (comprobado en la revisión: SeedSigner no guarda la semilla, funciona por QR y deja crear la semilla con dados). La cajita del juego enseña los dos modelos: por la mañana guarda y pide PIN; la noche de E7, sin guardar, leyendo las palabras con dos botones en vez de un QR; y el jugador elige con cuál se queda. **El PIN para a un ladrón normal, no a quien tenga un laboratorio:** sobre todo en un aparato hecho a mano, sin chip seguro, alguien con medios podría intentar sacar lo que guarda o cambiarle el programa; por eso, si te la quitan, se mueven los sats con la chapa y la contraseña extra (lo dice Pedrito en E2). Las hardware wallets **hechas a mano con una placa ESP32** existen y están comprobadas en la sección 8.0 (placas, precios, cámara, servidor y límites). **La confianza está también en el programa:** que sea libre y que el sello de su código coincida con el que publica quien lo hace (Pedrito lo dice en E2). Nada de esto sale en la historia con nombres: Pedrito no nombra marcas ni placas.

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

- **Ajustes › Hardware wallet › Añadir** → *"Conecta tu hardware wallet con el cable."* → la cajita pide un **PIN nuevo** (la primera vez; E2, paso 12) o abrirse (con PIN y contraseña extra, o sin guardar) → Naranjita recibe la llave pública sin que la cajita pregunte nada más (en el programa real, pasar la llave pública no pide confirmación) → *"¿Cómo la llamas?"* (rellenado desde el guion, `hw.name`) → **Guardar**.
- **Inicio:** una tarjeta más bajo On-chain y Lightning: **Cajita · solo mirar**, con su saldo y *"N pagos pendientes"* si los hay.
- **Dentro de la tarjeta:** saldo, movimientos (cada uno en su bloque; los pagos que salen de la cajita y siguen pendientes, con **Acelerar**), **Recibir** (la siguiente dirección, con **Copiar**, la línea *"Compruébala también en la cajita."* y el botón **Ver en la cajita**, que se la pide por el cable) y **Enviar** (termina en **Firmar con la cajita**).
- **Lo que no hay:** ver las palabras de la cajita (Naranjita no las tiene), firmar sin la cajita.
- **El servidor de la cajita.** Cuando la cajita con PIN se abre, Naranjita hace la consulta y lo enseña en una línea del motor (*"Preguntando al servidor de la cajita…"*, ≤ 1 s). Si no contesta (`cajita_server: down`): *"El servidor de la cajita no contesta."* Naranjita no propone nada más: la salida la cuenta Pedrito.
- **¿Es tu Cajita?** Cada vez que la cajita se abre (con PIN y contraseña extra, o sin guardar), Naranjita compara su llave pública con la de la tarjeta: *"Es tu Cajita."* Si no coincide: *"Esta no es tu Cajita. 0 sats. ¿Escribiste bien la contraseña extra?"* Es lo que hace una app real: la placa no sabe cuál es "tu" wallet; la app, sí.

> **Exactitud:** lo que la cajita pasa al conectar es la **llave pública extendida** de la cuenta (un *xpub*/*zpub* o, mejor, un *descriptor*; `# REVISAR` el formato que usa cada aparato real). Con ella se ven todas las direcciones y saldos de esa wallet, pero no se puede gastar. Por eso **es privada aunque no sea secreta**.

### 9.5 Ajustes de Naranjita 1.5

*"Versión 1.5 · …"* · **Canales** · **Hardware wallet** (la cajita, con **Quitar**: deja de mirarla; no borra nada en la cajita) · copia de seguridad (como en la 1.3) · **Acerca de**.

### 9.6 La Cola, el explorador (en Balsa)

**Recomendado:** una página de Balsa, **La Cola**, en `lacola.kvola` (sección 17.2, pregunta 7). La mempool, en la historia, es **la cola de los pagos**: en Cuba todo el mundo sabe lo que es una cola, y lo gracioso es que en esta **no se pregunta quién es el último**.

- **Qué tiene:** arriba, **la cola**: los pagos que esperan, como una pila de franjas, **ordenados por lo que ofrecen por cada trocito de espacio**, y la raya de **lo que cabe en el próximo bloque**; el texto del motor *"Para entrar en el próximo bloque: desde N sat/vB."* y *"Pagos esperando: muchos / pocos"* (sin cifras que parezcan exactas). Debajo, **los últimos bloques** (como "Ver el bloque" de Naranjita 1.1). Y, si se abre desde un pago, **Tu pago**: *"En la cola · ofrece 2 sat/vB · Delante tiene muchos que ofrecen más."* o *"En el bloque N · M confirmaciones"*. Los bloques que salen mientras tu pago espera se ven en la lista, **sin tu pago**.
- **Estados de la cola** (los pone el guion con la línea `mempool`, sección 15): `calm` (poca cola; basta 1) y `full` (llena; desde 4). La cola se llena al empezar E4 (sin aviso: el jugador no la mira) y vuelve a `calm` pasadas las once de la noche; entonces el pago de prueba, si no se aceleró, entra.
- **Diseño propio**, sencillo, **sin copiar el de ningún explorador real** (mempool.space es de código abierto con licencia AGPL; no se copia ni su código ni su aspecto).
- **Privacidad:** no sale en la historia más que en una línea del manual (abajo). Pedrito puede decirla en E3 si la persona lo quiere (pregunta 7).

### 9.7 Balsa: la búsqueda, las tiendas y la web del programa libre

Lo nuevo de Balsa en este capítulo, además de La Cola. Todo funciona sin conexión. Balsa abre las webs del **catálogo común** (`content/web/sites.yaml`), cada una desde su capítulo, y las páginas que declara **el guion** (esquema §2.10.1). **Las de este capítulo van en el guion:** las tiendas y La Cola dependen de la escena, y `llavecita.kvola` usa bloques nuevos (`boards`, `limits`) que el catálogo todavía no admite. Cuando existan, Llavecita puede pasar al catálogo con `chapter: 8`, sin `app` (la cajita no es una app del teléfono), porque no depende de ninguna escena; así seguiría abierta en el capítulo 9.

- **La búsqueda** (nueva): al abrirla sin más, Balsa sigue enseñando **la página en blanco** de siempre; **el cuadro Buscar** sale en ella **desde el capítulo 8**, o en cualquier capítulo cuyo guion declare búsquedas. El guion declara cada búsqueda con su texto (se **autocompleta** al tocar el cuadro, como los importes) y la página de resultados que abre. Una búsqueda que el guion no declara no existe: el cuadro solo ofrece las declaradas. Resultados: una lista de tarjetas con el nombre, la dirección `.kvola` y una línea.
- **Las tres tiendas** (E1): cada una, una página con **el aparato dibujado por el motor** (formas sencillas y genéricas: un rectángulo con pantallita, uno más grande con pantalla táctil, uno con tapa de metal; **ninguno recuerda a un aparato real**: ni rueda, ni teclado, ni formas de marca), el nombre, una línea de la tienda, el **precio en USD** y, debajo, la línea del motor *"≈ N CUP al cambio de hoy"*, con la tasa del mes (`salto`, sección 11.2), en gris y redondeada a la centena. Botón **Envío** → lista de países → **Cuba** → *"No enviamos a tu país."* (`# REVISAR`, sección 4.1). **Comprar** no hace nada más que eso.
- **La web del programa libre** (E2): `llavecita.kvola` (nombre decidido, sección 17.4), con el componente **Sello** del capítulo 7 (aquí, *"Sello del código"*: el del código publicado), la lista **Placas que sirven** (tres tarjetas con dibujo del motor y precio aproximado) y el bloque **Lo que no hace**. Sin enlaces de descarga que hagan nada: es para leer y comparar.
- **Tono de las tiendas:** son tiendas normales, con aparatos buenos y caros. **Nadie se burla de ellas** y ningún texto dice que imiten a una marca real (como Happy Pay, `tone.md`). Lo que pesa es el salario.

## 10. Preguntas de Faro (comprobación dentro de la historia)

Decisiones en el chat (`choices`), sin nota, como en los capítulos 1 a 7. **Sin `questions.yaml`** (recomendado; pregunta 18). El juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026): estas preguntas son la comprobación del capítulo.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E1 | *"¿Y qué vas a guardar ahí? ¿Y qué vas a dejar en el teléfono?"* | Lo que ahorro, en la cajita; lo del día, en el teléfono ✔ · Todo en la cajita, que es más segura · Todo en el teléfono, que es más cómodo | *"¿Y para el pan sacas de la fortaleza?"* · *"El teléfono se pierde, se rompe y te lo quitan. Ya te pasó."* |
| P2 | E5 | *"¿Y quién decide qué entra en el bloque?"* | Quien escribe el bloque, el minero: mete primero los pagos que más ofrecen por cada trocito de espacio ✔ · El que llegó primero a la cola · Los que mandan más sats | *"En esta cola no cuenta quién llegó antes. Esta tarde salieron tres bloques y tu pago seguía esperando."* · *"Rolando mandó más que tú, y espera igual."* |
| P3 | E8 | *"Si mañana se rompe la cajita, ¿qué pierdes?"* | Nada: con la chapa y mi contraseña extra, la uso en otra ✔ · Todo lo que tenía dentro · Lo que no tenía confirmado | *"Lo que importa está en la chapa y en tu papel. La cajita se cambia por otra."* |
| P4 | E8 | *"¿Y si alguien encuentra la chapa?"* | Sin mi contraseña extra abre una wallet vacía. Igual va escondida: una contraseña fácil se adivina ✔ · Nada: sin el PIN de la cajita no puede · Se lo lleva todo, aunque no tenga mi contraseña extra | *"El PIN es de la cajita. Con las palabras, se hace otra."* · *"Las 12 sin tu contraseña extra abren otra wallet. Lo viste esta noche."* (con `extra_fallo: 1`; si no, *"…Te lo dijo Pedrito."*) |
| P5 | E8 | *"¿Y para qué firmar en la cajita y no en el teléfono?"* | Porque la llave nunca sale de la cajita, y su pantalla me enseña a dónde va el pago de verdad ✔ · Porque es más rápido · Porque así no se paga comisión | *"Más rápido no es. Y comisión pagaste."* · *"Acuérdate de la trampa de Pedrito."* |

- **Respuesta correcta:** *"Eso."*, *"Exacto."*
- **El orden de las opciones** varía.
- **P4 habla de la chapa encontrada:** la contraseña extra la protege, y aun así la chapa se esconde. El señuelo no entra en P4 (capítulo 9).

**Decisión D1** (la hace **Pedrito** en el taller, E2; no es de Faro; con el mismo formato de `choices`):

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| D1 | E2 | *"Pedrito: Entonces, ¿por qué te vas a fiar de una placa de diez dólares?"* | Por el programa: es libre, el código salió de su web de verdad y su sello coincide ✔ · Porque la armaste tú, Pedrito · Porque es tan barata que nadie la va a querer robar | *"Pedrito: No te fíes de mí. Fíate de lo que puedes comprobar."* · *"Pedrito: Al ladrón le da igual lo que costó la cajita. Le importa lo que guarda."* |

Con la buena: *"Pedrito: Eso. La caja es barata. Lo que vale es lo que lleva dentro, y eso lo puede revisar cualquiera."*

**Decisión D2** (la hace el jugador consigo mismo, E7, después de acelerar o esperar; formato de `choices`). **Decidido por la persona (10 de diciembre de 2026): las dos valen.**

| # | Cuándo | Pregunta | Opciones (✔ = vale) | Qué pasa |
|---|---|---|---|---|
| D2 | E7 | Pensamiento: *"¿Y mañana? ¿La dejo con PIN o sin guardar?"* | Con PIN, como esta mañana ✔ · Sin guardar nada: cada vez, con la chapa, mi papel y los dos botones ✔ | Con PIN: `cajita_modo: stored`; Pedrito recuerda de quién depende y que la chapa lo arregla; no se borra nada. Sin guardar: `cajita_modo: temporary`, Restablecer y volver a activar la contraseña extra (E7, paso 8). Ninguna se corrige. |

Con PIN **no es un error** (con buena conexión, es lo normal; el manual lo dice), y sin guardar tampoco: cada una tiene su precio, y el jugador ya los ha visto los dos. El capítulo 9 se escribe para las dos (spec 09, tercera versión).

**Decisión D3: quitada** (decisión de la persona, 10 de diciembre de 2026). La contraseña extra es obligatoria; ya no se elige.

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

- Cuenta: 9 293 − 7 000 − 140 = 2 153; 507 + 7 140 = 7 647. Cajita: 7 000 − 1 000 − 280 = 5 720 (o, acelerando, 7 000 − 1 000 − 560 = 5 440). El reemplazo cumple la regla de RBF con holgura: tiene que pagar al menos la comisión vieja más un mínimo por su tamaño. Con el mínimo de hoy (0,1 sat/vB; `# REVISAR` desde qué versión de Bitcoin Core: la revisión apunta a la 29.1, sin confirmar), 280 + 14 = 294; con el antiguo (1 sat/vB), 280 + 140 = 420. Los 560 cumplen las dos.
- **Comisiones pagadas en el día:** 420 (con Esperar) o 700 (con Acelerar), de 9 778 sats en total. El manual lo usa: con poco dinero, la cadena cuesta; por eso lo del día va por Lightning (pregunta 16).
- **El capítulo 9 recibe** dos estados posibles de la cajita (5 440 o 5 720). El motor lleva los saldos; el guion del capítulo 9 no debería escribir la cifra de la cajita (o usar `acelero`).

### 11.2 Precios de Balsa (E1 y E2)

Cifras redondeadas **dentro del rango real** de la sección 8.0 (de 39 a 369 USD en las de tienda; unos 10 USD la placa). El salario es 7 074 CUP; la tasa, la del mes heredado (`salto`).

| Aparato | USD | Marzo (515) | Junio (590) | Septiembre (730) | Salarios |
|---|---|---|---|---|---|
| Llavero Frío | 40 | ≈ 20 600 CUP | ≈ 23 600 | ≈ 29 200 | 2,9 a 4,1 |
| Bóveda Plus | 180 | ≈ 92 700 | ≈ 106 200 | ≈ 131 400 | 13,1 a 18,6 |
| Titanio Max | 320 | ≈ 164 800 | ≈ 188 800 | ≈ 233 600 | 23,3 a 33 |
| La placa (web del programa) | 10 | ≈ 5 150 | ≈ 5 900 | ≈ 7 300 | 0,7 a 1 |

- Los pensamientos valen para los tres meses: *"La más barata, unos meses de salario. La buena, más de un año."* (2,9 a 4,1 y 13,1 a 18,6).
- **El cartón de huevos** (Pedrito, E1; el jugador, E2): 30 huevos a 140, 180 o 240 CUP son 4 200, 5 400 o 7 200 CUP; la placa, 5 150, 5 900 o 7 300. **Más o menos un cartón** en los tres meses (de 1,2 a 1 cartón). Por eso nadie dice "menos de un salario": en septiembre la placa cuesta un poco más que el salario entero.
- El motor calcula la línea *"≈ N CUP"* con la tasa del mes y la redondea a la centena; el guion no escribe CUP.

## 12. Lo que cuenta el manual del alumno (no la historia)

- **Bolsillo, cartera y fortaleza:** fichas (poco y por poco tiempo), Lightning (lo del día), la cadena con una hardware wallet (lo que ahorras). Con poco dinero, una wallet de autocustodia en el teléfono, con buena copia, basta; la fortaleza se piensa cuando lo que guardas importa.
- **Enviar por la cadena:** comprueba la dirección entera o, al menos, el principio, un trozo del medio y el final; mira el importe y la comisión en el Resumen; un pago on-chain **no se puede deshacer**.
- **La comisión:** por espacio (`sat/vB`), no por importe; depende de la cola **de ese momento**: mírala justo antes de elegir (la de esta mañana no vale para esta tarde); sin prisa, la baja; con prisa, más. Con poco dinero, la comisión puede ser una parte grande: en el juego, mover 7 000 y probar con 1 000 costó 420 o 700 sats. Hay una comisión mínima por debajo de la cual los nodos ni pasan el pago (es muy baja; no se da la cifra, porque cambia con las versiones).
- **La mempool:** la cola de los pagos que esperan. No es una sola: cada nodo tiene la suya, y casi siempre se parecen mucho. Quien mina mete primero lo que más paga por espacio. Cuando el premio del bloque sea casi nada (el halving del capítulo 2), los mineros vivirán de las comisiones.
- **Pendiente no es pagado, ni perdido.** Confirmaciones: para cantidades grandes se suelen esperar varias (la costumbre es 6). Si un pago nunca entra, los nodos lo olvidan y los sats siguen donde estaban; pero **olvidado no es cancelado**: el pago firmado sigue valiendo y puede entrar más tarde. Para anularlo, se gastan esos sats en otro pago (acelerando hacia ti).
- **Acelerar:** RBF (el mismo pago con más comisión, firmado otra vez) y CPFP (quien recibe gasta el pago pendiente con mucha comisión). No todas las wallets dejan hacerlo.
- **Mandar desde Lightning a la cadena:** un **intercambio atómico** con un nodo (*submarine swap* inverso): pagas una factura retenida por Lightning y el nodo solo la cobra cuando te ha pagado en la cadena; o salen los dos pagos, o ninguno. Estos servicios cobran su comisión además de la de la cadena (`# REVISAR` ejemplos reales, como Boltz o Lightning Loop, antes de nombrarlos). En el juego, gratis, por simplificar.
- **Hardware wallets:** qué son; que firmen dentro y enseñen en su pantalla a dónde va el pago; **que las palabras nazcan delante de ti**; nunca una que llegue con palabras escritas, "ya configurada" o de segunda mano sin borrarla; compra solo a quien la hace o a quien él indica; comprueba su programa (el sello del capítulo 7) cuando se pueda. Ejemplos reales, sin recomendar, en **"Proyectos reales de hardware wallet hazlo tú mismo"** (abajo) y en "Apps de verdad".
- **La autocustodia no es solo para quien tiene dinero** (lo nuevo de este capítulo): las de tienda cuestan, a diciembre de 2026, **de unos 40 a más de 300 USD** sin envío, de 3 meses a casi 3 años de un salario medio cubano, y muchas tiendas no envían a Cuba (`# REVISAR`). Hay programas libres para **placas de unos 10 USD** (pantallita, dos botones, USB-C, sin cámara) y de unos 15 a 60 USD con pantalla más grande o cámara. **Qué hace falta:** la placa, un cable USB y **un ordenador** para instalar el programa (se compila desde el código oficial o con un guion de la comunidad; **no hay instalador web oficial**). Si alguien te da el archivo ya hecho, **compara su sello** con el que publica el proyecto, o no lo uses; si lo compilas tú, compara antes el sello del código. Al instalarlo, **quítale el Bluetooth** (la guía explica cómo; viene encendido) y el modo de depuración. Con poco dinero, una wallet en el teléfono con buena copia sigue bastando.
- **Programa libre (open source):** el código está publicado y cualquiera puede leerlo, revisarlo, compilarlo y comparar. No es una garantía mágica: es lo que **permite** comprobar. Se saca **de la web o el repositorio oficial** (dirección entera, sacada de un sitio de confianza), nunca de quien te pasó el archivo.
- **Los límites, sin adornos:** una placa casera **no lleva chip de seguridad**. Para a un ladrón normal (con PIN, sin él no abre; sin guardar, no tiene nada dentro), pero quien la tenga en sus manos un rato, con aparatos y tiempo, puede **cambiarle el programa** por uno que robe (sin guardar, se llevaría las palabras la próxima vez que las escribas) o **cambiártela por otra igual**, sobre todo si no se activó el arranque seguro (que no tiene vuelta atrás y es para quien sabe lo que hace). **Sacarle las palabras guardadas** con PIN no es fácil (van cifradas, y la llave depende también del servidor), pero hay ataques físicos publicados incluso contra hardware wallets de tienda; en la historia, Pedrito lo dice por el lado prudente. Por eso: no la prestes, no la dejes por ahí, guárdala lejos de la chapa, y si la pierdes o te la quitan, **mueve los sats con la chapa y la contraseña extra a una wallet nueva**. Por cable, el teléfono habla directamente con la placa; con cámara y QR (*air-gapped*) no hay cable, pero esas placas cuestan más. Y una ventaja: **quien te vende la placa no sabe que es para Bitcoin**.
- **Las dos maneras de usar la cajita** (datos de la sección 8.0). Una tabla corta, sin tecnicismos de más:
  - **Con PIN**. Cómoda: la enciendes, pones el PIN y la contraseña extra, y firmas. El PIN **se pone al conectarla por primera vez con la app**, no al crearla; **si la desenchufas antes, o se reinicia, la wallet recién creada se pierde** (vuelve a crearla). La semilla se guarda cifrada con ayuda de **un servidor por internet** (un "oráculo ciego", que no ve ni tu PIN ni tu wallet), y **la app del teléfono tiene que preguntarle al ponerlo y cada vez que la abres**. Si no hay datos o ese servidor no contesta, **no abre aunque el PIN esté bien**; ese intento normalmente no cuenta (la placa no lo cuenta; el servidor lleva su propia cuenta). **Tres PIN malos borran lo guardado** (no el ajuste de la contraseña extra). Nada se pierde si tienes tu copia: **con las 12 palabras y la contraseña extra la vuelves a llenar** (Recuperar) o la usas sin guardar.
  - **Si el servidor no contesta:** puede estar caído, o puede que no se llegue a él desde tu red; el bloqueo puede estar de tu lado o del lado del servidor. Una **VPN** saca tu conexión por otro sitio y a veces lo arregla, pero tiene su precio: es otra empresa que ve por dónde navegas, y no siempre funciona. Bájala de su tienda o su web oficial y comprueba su sello, como en el capítulo 7. Nunca una que te pasen por Zapya. Desconfía de las gratis: alguien paga por ellas, a menudo con tus datos. (`# REVISAR` antes de publicar: la situación legal de las VPN en Cuba, con fuente y fecha.) El servidor tiene también una dirección en la red Tor (`# REVISAR` qué apps la usan y si llega desde Cuba). Y siempre te queda la otra manera, sin guardar.
  - **Sin guardar**. Le escribes las palabras y la contraseña extra cada vez, firma y al apagarla lo olvida. **No necesita PIN, ni servidor, ni internet**, y si te la quitan no hay nada dentro. Si antes la usaste con PIN, bórrale lo guardado con **Restablecer**, y después **vuelve a activar la contraseña extra** (Opciones, Contraseña extra, Siempre): Restablecer la deja desactivada, y sin ella la cajita no te la pediría y abriría la otra wallet, vacía. El precio: escribir las 12 palabras con dos botones cada vez (el teclado ayuda, solo enciende las letras posibles y propone la palabra) y sacar la copia cada vez que vas a firmar, lejos de cámaras y de gente. Es la que usa Pedrito. **Las dos valen**; donde internet falla o se bloquea, sin guardar te quita una dependencia.
  - **Se reinicia sola.** Si pasan diez minutos sin tocarla con el cable puesto, la placa se reinicia: con PIN, te lo vuelve a pedir; **sin guardar, o con una wallet recién creada y sin PIN, lo olvida todo**. Mientras estampas la chapa (lleva más de diez minutos), toca un botón de vez en cuando, o sube ese tiempo en los ajustes antes de empezar. En el juego no pasa.
  - **Los botones** de la placa de 10 dólares: uno va a la opción anterior, otro a la siguiente, y **los dos a la vez eligen**; en las páginas de palabras, los dos a la vez pasan de página; mantener uno apretado corre más rápido. Si giras la pantalla en los ajustes, se intercambian.
  - **Lo común:** la copia (la chapa y el papel de la contraseña extra) es la wallet; sin chip de seguridad; programa compilado **sin modo de depuración y sin Bluetooth**; y, sin arranque seguro, quien tenga la placa podría ponerle un programa trucado.
  - **Opción avanzada, un servidor propio:** el proyecto explica cómo montar tu propio servidor de PIN y apuntar la placa a él (con su guía oficial). Quita la dependencia de un servidor ajeno, pero ese servidor tiene que estar encendido y a tu alcance cada vez que abres la cajita. Solo para quien ya lleva un servidor.
  - **Las placas con cámara** pueden recibir las palabras por un QR (SeedQR) y abrir el PIN por QR, sin cable; la de 10 USD no.
  - **En tu placa, los colores pueden ser otros:** el programa real deja elegir tema.
  - Las fuentes y los nombres del programa real van en la fila Jade de "Proyectos reales" (abajo). `# REVISAR` antes de publicar: el tiempo de escribir 12 palabras con dos botones (no se da cifra hasta medirlo).
- **Proyectos reales de hardware wallet hazlo tú mismo** (decisión de la persona, 10 de diciembre de 2026). Sin recomendar ninguno, con el enlace oficial, la placa y lo que necesita cada uno. **Todos los enlaces y los precios, `# REVISAR` antes de publicar**; los precios son aproximados, sin envío, y cambian. Antes de instalar cualquiera: el código o el archivo, de su web oficial, y su sello comprobado.

  | Proyecto | Enlace oficial | Placa | Cómo habla con el teléfono | Qué necesita |
  |---|---|---|---|---|
  | **Jade, versión hazlo tú mismo** (Blockstream; licencia MIT) | `blockstream.com/jade`; código y guía en `github.com/Blockstream/Jade` | ESP32 de uso general, por ejemplo LilyGO T-Display (unos 10 USD; pantallita y dos botones, sin cámara) o T-Display S3 (unos 15) | **Por cable** (USB). Las placas con cámara pueden también por QR | La placa, un cable USB y un ordenador para compilarlo (o un guion de la comunidad). Con PIN, el servidor del proyecto; o sin guardar. **Nombres en el programa real** (solo aquí; decisión de la persona, 10 de diciembre de 2026): con PIN, la semilla guardada con el servidor *Blind Oracle* de Blockstream (se puede montar uno propio); sin guardar, *Temporary Signer*; la contraseña extra, *BIP39 Passphrase* (Options › BIP39 Passphrase: *Disabled*, *Next Login Only* o *Always Ask*); restablecer, *factory reset*. Ayuda oficial: `help.blockstream.com/blockstream-jade/add-more-security-functionality/use-cases-for-temporary-signer` y `…/set-up-a-personal-blind-oracle`. App del proyecto: Green (`# REVISAR` que funcione con la T-Display por cable en Android) |
  | **SeedSigner** | `seedsigner.com`; código en `github.com/SeedSigner/seedsigner` | Raspberry Pi Zero (versión 1.3, sin wifi), una pantallita de 1,3" con botones y una cámara pequeña; "menos de 50 USD" según su web | **Por QR**, con la cámara; sin cable de datos | Las piezas, una tarjeta microSD y un ordenador para grabar la imagen. No guarda nada: la semilla se lee de un QR (SeedQR) o se escribe cada vez |
  | **Krux** | `selfcustody.github.io/krux`; código en `github.com/selfcustody/krux` | Placas Kendryte K210 con cámara y pantalla (por ejemplo M5StickV, Maix Amigo o Yahboom; unos 30 a 70 USD) | **Por QR**, con la cámara | La placa y un ordenador para instalarlo (tiene su instalador). Puede no guardar nada o guardar la semilla cifrada |
  | **Specter DIY** | Código y guía en `github.com/cryptoadvance/specter-diy` | Placa de desarrollo STM32F469 Discovery, con pantalla táctil (unos 60 a 90 USD) y, si se quiere, un lector de QR aparte | **Por QR** (con el lector), por cable USB o por tarjeta SD | La placa, un ordenador para grabar el programa y, para QR, el lector. `# REVISAR` si sigue mantenido |

  En "Apps de verdad", la propuesta es una ficha de **la cajita** con estos cuatro como equivalentes reales (sección 15, "Canon y documentos").
- **La llave pública (solo mirar):** no deja gastar, pero enseña todo; no se comparte.
- **PSBT:** el nombre del "pago sin firmar" que va y viene por el cable (o por QR, en los aparatos con cámara). Una línea.
- **El malware que cambia direcciones:** al copiar y pegar, la dirección puede no ser la que copiaste. Compara siempre en la pantalla de la hardware wallet: entera o, al menos, principio, medio y final (los estafadores fabrican direcciones que empiezan y acaban igual).
- **Respaldos duros:** metal (acero mejor que aluminio), cuatro letras por palabra (las de tres letras, enteras), en orden y numeradas; comprobados; **lejos de la hardware wallet**; en sitio seco; **una chapa vale lo mismo que la wallet** si no hay contraseña extra, y con ella, la mitad. Más de una copia, en sitios distintos, con más dinero; cada copia es otra puerta (capítulo 3).
- **Repartos bien hechos** (lo prometido en el capítulo 3): **multifirma** (por ejemplo, dos de tres: tres llaves en tres sitios y bastan dos; como la caja de dos llaves de Tomás, pero para guardar) y **SLIP-39** (la semilla repartida en partes, y bastan algunas; no es compatible con las 12 palabras BIP-39 y solo la usan algunos aparatos). Nunca partir las 12 palabras a mano (capítulo 3).
- **La contraseña extra (passphrase)** (obligatoria en la historia desde la sexta versión; el capítulo 3 la presentó en su manual): una contraseña que **inventas tú**, que no te da nadie y que **no va en la chapa**. Las 12 palabras más la contraseña extra abren tu wallet; **las 12 solas, o con una letra distinta, abren otra wallet, vacía, sin ningún aviso**.
  - **Puede ser una frase. Mejor varias palabras al azar.** Larga y que no tenga que ver contigo: ni tu nombre, ni tu fecha, ni una frase famosa. Quien encuentre la chapa puede probar las fáciles.
  - **En la vida real, mayúsculas, espacios y acentos cuentan:** "Casa", "casa" y "casá" abren tres wallets distintas. Escríbela siempre igual, y apúntala tal cual. (`# REVISAR`: algunas wallets tratan distinto los acentos y la ñ; si la vas a usar en varias, mejor sin ellos.)
  - **Apunta la huella de la wallet** (los ocho caracteres que enseña la hardware wallet al abrirse): si un día escribes la contraseña y sale otra huella, te equivocaste al escribirla. La huella no abre nada; se puede apuntar junto al papel.
  - **Se apunta en un papel aparte, lejos de la chapa.** Protege la chapa si alguien la encuentra; si la olvidas, pierdes lo tuyo aunque tengas la chapa.
  - **Tiene un segundo uso, el señuelo** (capítulo 9): con otra contraseña, las mismas 12 abren una wallet pequeña, para dársela a quien te obligue. Siempre con la vida primero: ante un peligro físico real, se da todo.
  - **En las hardware wallets de verdad** se activa en las opciones, antes de crear la wallet o con el aparato cerrado; se puede pedir siempre o solo la próxima vez, y escribir a mano o con palabras de la lista; se pide después de las palabras o del PIN y no se guarda nunca. **Restablecer la desactiva**: hay que volver a activarla. Cómo se llama en el programa real, en la fila Jade de "Proyectos reales".
  - **En el juego**, solo minúsculas, de 8 a 16 letras; **inventa una solo para el juego**, nunca la de una wallet real (lo recuerda también la cajita, en Opciones › Dispositivo › Información).
- **Si un día faltas** (lo prometido en el capítulo 3): una carta cerrada **sin las palabras ni la contraseña extra**: que existe la wallet, de qué tipo es (12 palabras, BIP-39, con contraseña extra), dónde está la copia, a quién preguntar. La carta y la copia, en sitios distintos. Con más dinero, hay formas mejores (multifirma con alguien de confianza; `# REVISAR` si se nombran servicios).
- **Exploradores de bloques y privacidad:** mempool.space (se nombra) y otros; buscar tu dirección o tu pago en una web ajena le dice a esa web qué te interesa. Mejor tu propio nodo, o el de alguien de confianza (capítulo 2).
- **Mostro y la cadena:** Mostro solo funciona por Lightning; para guardar lo que compras, pásalo después a tu wallet on-chain o a tu hardware wallet.
- **Lo que el juego simplificó:** el nodo de Naranjita no cobra por el cambio; los pagos siempre ocupan 140 vB; los bloques llegan cuando lo dice la historia; la cola tiene dos estados; la cajita es una pantalla en el teléfono; el PIN se rellena con toques; la chapa no deja golpear una letra equivocada; se mandaron los ahorros antes de probar a sacar (con mucho dinero, se prueba antes con poco, como dice Pedrito); si el servidor de la cajita contesta o no lo decide la historia; en "Dos botones" se escribe una palabra y, *"cinco minutos después"*, las otras once ya están escritas (en la placa de verdad, las doce, a mano, y lleva un buen rato); el motor guarda la semilla de la cajita, y la contraseña extra, aunque la cajita "no guarde nada", para poder seguir la historia y enseñarte tu papel si la olvidas; la cajita se maneja también tocando la pantalla, salvo en "Dos botones", y el PIN y la contraseña extra se escriben tocando (en la placa de verdad, todo con los dos botones); la contraseña extra del juego solo admite minúsculas, de 8 a 16 (la de verdad admite mayúsculas, espacios y símbolos, y no tiene mínimo); la cajita del juego no se reinicia a los diez minutos ni pone ruido detrás de las palabras; "Salir" en la primera página de palabras no abandona la wallet; los textos de la cajita están en español y escritos a nuestra manera; Pedrito ya tenía el programa instalado (hace falta un ordenador); las tiendas y Llavecita son inventadas, y sus precios, redondeados.
- **Quién ve las palabras:** nadie. Ni quien te vende o te arma la hardware wallet, ni quien te ayuda: se dan la vuelta o salen, como Pedrito y Rolando.
- **Glosario** del capítulo: hardware wallet, mempool (la cola), `sat/vB`, comisión, Pendiente, confirmación, acelerar (RBF), firmar, solo mirar (llave pública), cambio, PSBT, respaldo en metal, multifirma, SLIP-39, contraseña extra (passphrase), huella, programa libre (open source), placa, con PIN, sin guardar, restablecer, VPN.

## 13. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja**, **sin texto** (ni letreros, ni números, ni letras estampadas, ni marcas, ni pantallas con contenido), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente.** **Los personajes que hablan contigo, solo manos y antebrazos por el borde**, con su seña. **Las manos del protagonista, en tres variantes** (`IMG-NNN-m/f/n`, esquema §8.0). Luz de lámparas crema pálida, nunca ámbar. Numeración propia del capítulo, desde IMG-001.

**La cajita tiene que ser la misma en todas:** la de la portada ya aceptada (`07-the-hook/IMG-002`): **una placa desnuda**, sin carcasa, oscura con contactos dorados por los bordes, pantallita alargada, dos botones pequeños y un puerto USB-C, **sin cámara** y sin marcas ni letras legibles. Se adjunta como referencia en todos los encargos donde salga (sección 17.4, decisión 1; la pregunta 21 queda resuelta: sin cámara). Si una viñeta enseña la cajita encendida, la pantallita va oscura con un detalle **dorado pálido**, no naranja (paleta "Latón", sección 8.1).

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E2 · el taller por la mañana | Luz de día que entra de lado. El banco de trabajo de Pedrito, de madera gastada, visto desde donde está el jugador. En el centro, **dos placas iguales** como la de la portada (sección 8.1), con la pantallita apagada y **un cable USB corto** enrollado al lado; al lado, **una chapa de acero en blanco**, una cajita de **punzones de letras** y un **martillo** pequeño; al fondo del banco, un soldador y teléfonos abiertos. **Por el borde izquierdo**, los antebrazos de Pedrito: camisa de trabajo arremangada, un destornillador pequeño en la mano. **Por el borde derecho**, el antebrazo de Rolando con su **manga de cuadros** y su **taza de peltre** apoyada en el banco. Nadie más. **Detrás del banco, un trozo de pared encalada y gastada, con un clavo y un hueco libre** del tamaño de una hoja de cuaderno, a la altura de los ojos y sin nada colgado: ahí el motor pone una pieza del kit (sección 17.3). | Un brillo naranja muy tenue en las pantallitas |
| *(kit)* `calendario-pared` | E2 · sobre IMG-001 | Pieza suelta, con fondo transparente: **una hoja de calendario de pared, vieja**, de papel amarillento, con las esquinas gastadas, colgada de un clavo. Arriba, una franja **vacía** (ahí el motor escribe el mes). Debajo, una **cuadrícula de 7 columnas y 5 filas, vacía**: sin letras ni números. **Una sola casilla marcada, la primera de la tercera fila** (la semana empieza en domingo), con un **círculo de rotulador rojo oscuro** hecho deprisa y, pegada al círculo, **una pequeña marca de yema de dedo del mismo color**; sin gotas ni salpicaduras. Sin año, sin dibujos ni publicidad. Misma luz que IMG-001. | Ninguno |
| IMG-002 | E7 · la carta de Rolando | De noche, sin corriente, a la luz de la **lámpara recargable** (crema pálida). Una mesa: **el antebrazo de Rolando entra por el borde derecho** (manga de cuadros; no se ve nada más de él) y su mano escribe en una hoja con un bolígrafo; **la hoja sin letras legibles** (solo trazos). Su **taza de peltre** al lado y un sobre abierto. Sin cajita ni chapa a la vista. Sin cara. | Ninguno |
| IMG-003 | E2 · fondo del minijuego 2 "La chapa" (**tres variantes**: `-m`, `-f`, `-n`) | Primer plano en primera persona sobre el banco: **un tornillo de banco** sujeta **una chapa de acero en blanco** (sin ninguna letra ni número). **Las manos del jugador**: una sujeta **un punzón de letra** vertical sobre la chapa; la otra, **un martillo** levantado. **Nadie más en el cuadro** (ni manos ni antebrazos de otros: mientras se estampa, nadie mira). Las manos del jugador según la variante (como las del kit `hands-jugador-<m|f|n>-…`). Hueco libre en la chapa para que el motor dibuje las letras. | Ninguno |
| IMG-004 *(kit)* | Minijuegos 1 a 3 · lámina | Piezas sueltas sobre fondo liso: **la cajita** de frente (la placa de la portada, pantalla **en blanco**, dos botones, puerto USB-C), **la cajita de espaldas** (el reverso de la placa, sin cámara), **un cable USB-C corto** con su adaptador para el teléfono, **la chapa de acero en blanco** (rectangular, con dos agujeros para atornillar), **un punzón** y **un martillo**. Sin letras ni números ni marcas. Piezas `kit/cajita-frente`, `kit/cajita-espalda`, `kit/cable-usb`, `kit/chapa`, `kit/punzon`, `kit/martillo`. | Ninguno (la pantalla la pinta el motor) |
| IMG-005 | E8 · portada del capítulo 9, "Faro" | **Provisional** hasta aprobar la spec del capítulo 9 (`specs/09-the-lighthouse.md` propone dejarla tal cual, su pregunta 16). Amanecer sobre el barrio, visto desde una azotea: tejados, tanques de agua, antenas; muchas ventanas con un **brillo naranja** tenue (el barrio que se ha ido volviendo naranja). Al fondo, en la costa, **un faro**. Sin figuras. | Las ventanas y la luz del faro |

**Reutilizados (sin encargo):** `02-everyones-ledger/IMG-002` (el portal con la lámpara y los cuadernos, E6 y fondo del minijuego 4); el teléfono de pruebas de Pedrito (motor, capítulo 7); `sign-kiko`, `sign-rolando`, `sign-mayra`, `sign-yosvany`, `sign-mercy` (kit); las manos del jugador del kit, si el motor las pone junto a la cajita.

**Nadie ve las palabras:** ninguna imagen enseña a otra persona mirando la cajita encendida o la chapa estampada.

**No se encargan (lo hace el motor):** las pantallas de la cajita y de Naranjita 1.5, el cable entre la cajita y el teléfono (con la pieza `kit/cable-usb`), Balsa con la búsqueda, las tres tiendas y sus aparatos (dibujos sencillos del motor, sección 9.7), la web del programa libre con sus placas, La Cola, la chapa con sus letras, el papelito de la contraseña extra (con la letra del jugador, dibujada por el motor), los papelitos y la página del minijuego 4, el PIN.

**Presupuesto:** 3 viñetas (una con tres variantes) ≈ 450–650 KB; la lámina del kit ≈ 60–100 KB.

## 14. Minijuego 4: "La subasta de la mempool"

**Qué enseña:** que el espacio del bloque es limitado; que quien escribe la página **mete primero lo que más paga por cada línea**, no lo que más paga en total ni lo que mueve más dinero; que si ofreces poco, esperas; y que **se puede subir la oferta** del mismo pago. Es el minijuego del currículo: *"La subasta de la mempool"*.

**Plano "escena":** fondo `02-everyones-ledger/IMG-002`. Encima, el motor dibuja **la mesa del capítulo 2**: **la página** (con **8 líneas**) y, a un lado, **la cola**: **papelitos** con el nombre de quien paga, el importe que manda, **cuántas líneas ocupa** (1, 2 o 3) y **lo que ofrece** en total. Al tocar un papelito, el motor enseña también **lo que ofrece por línea**. Mayra habla en `aside`.

| Ronda | Qué pasa | Tiempo |
|---|---|---|
| **1. Tú escribes la página** | *"Mayra: Hoy escribes tú la página. El premio es lo que ofrecen los papelitos que metas."* La cola tiene 10 papelitos (14 líneas); caben 8. Entre ellos: **Yosvany manda 1 000 000** (2 líneas, ofrece 2: **1 por línea**; *importe enorme, oferta mínima*), **un papelito grande** (3 líneas, ofrece 8: menos de 3 por línea), varios pequeños que ofrecen más por línea y **Rolando** (1 línea, ofrece 1: **1 por línea**). El jugador arrastra papelitos a la página hasta llenarla; un contador enseña el premio. **Meta:** el premio máximo (el motor lo calcula; `goal` en el guion). Si mete a Yosvany por su importe: *"Mercy: ¿Y a ti qué te da que mande un millón? Te paga 1."* Si deja fuera el grande y mete pequeños que pagan más por línea, bien. Al llegar a la meta: *"Mayra: ¿Ves? Rolando se queda fuera. No por llegar tarde. Por ofrecer poco."* | 1:30 |
| **2. Tú pagas** | Tu papelito (1 línea). La cola enseña lo que ofrecen los demás. *"Mayra: ¿Cuánto ofreces para entrar en la próxima página?"* Opciones: **1** → la página se llena sin ti: *"Mayra: Te quedaste en la cola. Para la próxima, o la otra."* y se vuelve a elegir · **4** ✔ (justo lo que pide la raya) · **10** → entra, y *"Mayra: Entraste. Pero con 4 bastaba. Mira la cola antes."* (vale, sin volver a elegir) | 0:45 |
| **3. Subir la oferta** | Tu papelito de antes (1 línea, ofrece 1: 1 por línea) sigue en la cola. Llegan papelitos nuevos que ofrecen más y lo empujan hacia abajo. Botón **Subir la oferta**: el motor **tacha el papelito viejo** y pone **uno nuevo, del mismo pago, con 4** (4 por línea). *"Mayra: El mismo pago. No se cobra dos veces: el viejo se rompe."* Entra en la página siguiente. Yosvany: *"¿Y si ofrezco cero?"* · Mayra: *"Con cero, ni te ponen en la cola. Nadie te apunta."* | 1:05 |
| Cierre | Mercy: *"¿Y el premio del dado, el de los 25?"* · Mayra: *"Cada vez es menos. Algún día, el que escribe la página vivirá de esto."* · Rolando: *"Pues que el mío espere. Hoy no hay turbina."* | 0:30 |
| | **Total** | **3:50** |

- **Sin dados** esta vez (ya se jugó en el capítulo 2): *"Mayra: Supón que ganaste la tirada."*
- **Versión mínima** (respaldo del motor): ronda 1 con 5 papelitos y la ronda 3.
- **Pistas:** *"Toca un papelito: mira lo que ofrece por línea."* · *"Lo que manda no importa. Importa lo que te paga por su sitio."* · *"Mira dónde está la raya de la página."* · *"Toca Subir la oferta en tu papelito."*
- **Cifras de la ronda 1** (propuesta, comprobada a mano; el lint comprueba que `goal` es el máximo y es único): página de **8 líneas**. Papelitos (líneas / oferta): A 1/6 · B 1/5 · C 1/5 · D 2/8 · F 1/4 · G 1/3 · Mercy 1/2 · **E (el grande) 3/8** · **Yosvany 2/2** (manda 1 000 000) · **Rolando 1/1**. Máximo único: **A, B, C, D, F, G y Mercy = 8 líneas, premio 33**. Las alternativas con E dan 32 o menos (A, B, C, D, E = 32; A, B, C, E, F, G = 31); Yosvany nunca mejora nada. Quedan fuera E, Yosvany y Rolando.

> **Exactitud:** quien mina elige las transacciones por **comisión por vbyte** (en la práctica, por paquetes con sus padres e hijos); el bloque tiene un límite de peso; por debajo de una comisión mínima, los nodos ni pasan el pago (*"ni te ponen en la cola"*). Ese mínimo era 1 sat/vB y Bitcoin Core lo bajó a 0,1 sat/vB (`# REVISAR` en qué versión; la revisión apunta a la 29.1); el manual no da la cifra. En el juego, "líneas" = vbytes, y la página de 8 líneas es un bloque de juguete.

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
4. **Acciones nuevas (`await`):** `send_onchain: { to: cajita | naranjita, amount, source: lightning | onchain, fee: low | normal | high }` (el guion fija la comisión buena; las otras disparan los `thoughts`); `hw_cable` (enchufar el cable: arrastrarlo o tocar **Conectar el cable**; enciende la cajita); `hw_add` (Añadir hardware wallet por el cable; la cajita pide PIN nuevo, abrirse o las palabras, sin "Dejar"); `hw_receive_check` (**Ver en la cajita** y elegir **✓**; la selección empieza en ✗); `sign: { device: cajita }` (el pago va por el cable, PIN y contraseña extra si la cajita está cerrada, revisar, **✓**, la firma vuelve y Enviar); `accelerate: { fee }` (solo desde quien envía: la On-chain de Naranjita o la tarjeta de la cajita; lint: `fee` mayor que la del pendiente y con la regla de RBF) y la rama de esperar; `browser: lacola.kvola` (ya existe en el capítulo 7); `browser_search: <id>` (tocar **Buscar** con la búsqueda declarada) y `browser_bar: <url>` (ya existe).
5. **`naranjita.thoughts`** admite claves nuevas: `fee_too_high`, `wrong_source`… (textos de pantalla, como en la 1.2).
6. **Movimientos on-chain salientes** y el **cambio**: `block` confirma los pagos pendientes (entrantes y salientes) **que ofrecen al menos la raya de la cola** en ese momento (`calm`: 1 sat/vB; `full`: 4); los demás siguen Pendientes y La Cola enseña esos bloques sin ellos. Con `accelerate`, el pendiente viejo se sustituye. Lint: cada pago pendiente que el guion da por confirmado entra en un `block` con la cola a su favor (en E7, las dos ramas pasan por `mempool: calm` y `block` antes de E8).
7. **Minijuegos nuevos:** `type: hw_setup` ("La cajita": `create`, `words_per_screen: 4`, `verify_rounds: 4` con `verify_options: 6`, `passphrase: { min: 8, max: 16 }` (siempre; antes `from_var`), `hints`); `type: plate` ("La chapa": `letters: 4`, `rows: 12`, `minimal_rows: 3`, `hints`); `type: sign` ("La firma": `trap: { from: Pedrito, amount: 500, differ: tail }` opcional, `amount`, `fee`, `hints`); `type: hw_temporal` ("Dos botones", sección 7.2: `by_hand: 1` palabras escritas a mano con los botones; `ellipsis: "Cinco minutos después."`, la línea que pasa el tiempo y deja las demás escritas; `minimal_by_hand: 0`; la contraseña extra, siempre entera; `hints`). Lint: `by_hand` entre 1 y 12; con `by_hand` menor que 12, `ellipsis` obligatorio. `type: auction` ya existe (§12.4, la imprenta) y **no** se reutiliza: `type: mempool` ("La subasta": `lines: 8`, `slips: [{ who, amount, lines, offer }]`, `goal`, `your_offer_options`, `bump_to`, `hints`). Lint: en `mempool`, `goal` es el máximo de la mochila y deja fuera a quien diga el guion (`left_out: Rolando`).
8. **Balsa:** página **La Cola**, en el guion (depende de la escena), con bloques dinámicos del motor: `blocks: [{ mempool: true }, { recent_blocks: true }, { your_tx: true }]`. Hasta ahora las páginas eran estáticas: las del guion (§2.10) y las del catálogo común (§2.10.1), donde lo único que cambia solo es el bloque `version`, que enseña la versión **publicada** de una app. Esto es lo primero dinámico. **Al escribir el guion**, el catálogo añade en `published` la entrada `naranjita: { 8: "1.5" }`, para que la web de Naranjita enseñe la 1.5 desde que Apklisto la ofrece.

8b. **Balsa, lo nuevo** (sección 9.7):
    - **Búsquedas:** `phone.web.searches: [{ id, query, results: [<url>] }]`. El cuadro **Buscar** sale en la página de inicio (en blanco) desde el capítulo 8 o cuando el guion declara búsquedas; solo ofrece las declaradas y las autocompleta. Lint: cada `results` apunta a páginas declaradas.
    - **Bloques de página nuevos:** `product: { name, tagline, price_usd, device: small | touch | metal, ships_to_cuba: false }` (el motor dibuja el aparato, añade *"≈ N CUP al cambio de hoy"* con la tasa del mes redondeada a la centena, y el botón **Envío** con su respuesta); `boards: [{ device: small | large | camera, label, price_usd }]` (las placas que sirven); `limits: <texto>` (el bloque **Lo que no hace**). El `seal` del capítulo 7 se reutiliza, con su título como texto (*"Sello del código"*).
    - Lint: `price_usd` es un entero positivo; ninguna página de tienda lleva un nombre de la lista de marcas de `forbidden-terms.yaml` (`# REVISAR` añadir ahí las marcas de hardware wallets reales: Trezor, Ledger, Coldcard, BitBox, Jade, Keystone, Foundation, SeedSigner, Krux, Specter…, como aviso en manuales y error en guiones).
9. **Variables locales:** `alta_tentado`, `foto_tentado`, `golpe_tentado`, `trampa_tentado`, `d1_fallo`, `extra_corta` (0/1; la contraseña extra era corta o una de las 12) y `extra_fallo` (0/1; se equivocó al escribirla en "Dos botones"). **Heredables al capítulo 9:** **`acelero`** (0/1) y **`cajita_modo`**. **En el guion del capítulo 9** (no en el de este): `inherit: [salto, acelero, cajita_modo]`. **`palabra_extra` desaparece** (D3 quitada: la contraseña extra va siempre) y `d2_fallo` también (D2 no tiene opción mala).

9b. **Las dos maneras de la cajita** (secciones 4.2, 4.7, 7.2 y 8.2):
    - **Línea `cajita_server: up | down`** (por defecto `up`): desde esa línea, abrir la cajita con PIN funciona o da *"Error de red. No se pudo hablar con el servidor. ¿Reintentar?"* (y, con No, *"Error de red o del servidor."*), y Naranjita dice *"El servidor de la cajita no contesta."* Ningún intento se gasta. No cambia nada más: Susurro, TeVeoTodus, La Cola y los pagos siguen funcionando (el fallo es de ese servidor, no de internet). Lint: con `down`, ningún `sign` ni `hw_receive_check` de la cajita en estado `stored` hasta que vuelva `up` o el estado pase a `temporary`.
    - **Estado de la cajita.** El motor lleva tres cosas: si tiene algo guardado (`cajita_pin_set: true | false`), si ahora mismo está abierta sin guardar (hasta desenchufar) y **si pide la contraseña extra (`cajita_passphrase_on: true | false`)**. `hw_pin` (PIN nuevo al conectar, E2; consulta el servidor) pone `cajita_pin_set: true`; `hw_temporal` la abre sin guardar hasta desenchufar; `hw_passphrase_on` pone `cajita_passphrase_on: true`; `hw_reset` (**Restablecer**) pone `cajita_pin_set: false` y `cajita_passphrase_on: false`, y olvida lo abierto.
    - **Variable `cajita_modo: stored | temporary`**, heredable (antes `temporal`; problema 15 de la revisión: identificadores en inglés): la fija D2 (`stored` con PIN; `temporary` sin guardar, tras `hw_reset`). Al empezar un capítulo, `stored` abre con PIN (si `cajita_server: up`) y `temporary` se usa con "Dos botones". Lint: con `temporary`, `cajita_pin_set` es `false`.
    - **La contraseña extra, siempre.** Con `cajita_passphrase_on: true`, toda apertura (con PIN o sin guardar) y toda recuperación pide la contraseña extra (`hw_passphrase`). Lint: después de un `hw_reset`, un `hw_passphrase_on` antes de la siguiente apertura, recuperación o fin de capítulo (si no, el motor abriría la otra wallet, vacía).
    - **Acciones nuevas (`await`):** `hw_passphrase_on` (Opciones › Contraseña extra › Siempre), `hw_passphrase` (escribirla y confirmarla; de 8 a 16 minúsculas, ninguna de las 12; si no coincide, otra wallet; con `hint: paper`, el papelito), `hw_pin` (PIN y repetirlo; línea de Naranjita), `hw_unlock` (PIN y contraseña extra; el resultado depende de `cajita_server`; con `down`, la pregunta de reintentar), `hw_reset` (Opciones › Dispositivo › Restablecer, Sí y el número).
10. **La cajita se hereda** como Naranjita (§13): su semilla, su contraseña extra, su estado (`cajita_modo`, `cajita_pin_set` y `cajita_passphrase_on`), sus direcciones y su saldo; y la tarjeta de Naranjita. **El cable** es parte de la vista de la cajita (`device: cajita`, `link: cable`); no hay QR ni cámara en la cajita.
11. **Imágenes con variantes** (§8.0): IMG-003 como fondo de minijuego con `-m/-f/-n`.
12. **Piezas del kit sobre la viñeta** (`props`, esquema §8.6, ya documentado; pendiente en `lint-content` y en el motor): en `s2-taller` (o como se llame la escena de IMG-001 en E2), la hoja de calendario de la sección 17.3:
    ```yaml
    props:
      - kit: calendario-pared
        rect: [0.70, 0.08, 0.18, 0.22]   # Provisional: se mide cuando llegue IMG-001
        calendar: { month: Julio, first_column: 5, days: 31 }
    ```
    La semana empieza en **domingo** (decidido por la persona, 10 de diciembre de 2026). Julio empieza en jueves (`first_column: 5`), así que el 11 cae en la primera columna de la tercera fila, la casilla marcada de la pieza.
13. **La pantallita** (sección 8.1): una clase de colores propia de la cajita con los hex de la paleta "Latón"; ancho mínimo de 220 dp en el plano "teléfono + cajita" o letra mínima de 11 sp. No es esquema: es del motor.

**Canon y documentos:**
- **Hecho (10 de diciembre de 2026, decisión de la persona):** `glossary.yaml` añade **contraseña extra** (*passphrase* solo en el manual; se evita "palabra extra") y **restablecer**, con `learned_in` de esta spec como borrador.
- `glossary.yaml`, pendiente de aprobar la spec: **VPN** (qué es y su precio, en el manual; en la historia solo la nombra Pedrito), **hardware wallet** (evitar *billetera fría*, *monedero de hardware*, *cold wallet*), **mempool** (se explica como "la cola de los pagos"), **sat/vB**, **acelerar** (RBF solo en el manual), **firmar**, **solo mirar**, **cambio** (lo que vuelve a tu wallet), **chapa** / **respaldo en metal**, **programa libre** (preferido en pantalla; *open source* se explica en el manual), **placa**, **huella**.
- `content/canon/apps.yaml`, **propuesta sin aplicar**: una ficha `cajita` (capítulo 8) con los cuatro proyectos de la sección 12 como `real_life` (`custody: self`, `layer: [onchain]`). La cajita no es una app del teléfono, así que la ficha estira un poco el archivo ("las apps del juego"); se aplica si la persona lo aprueba.
- `docs/curriculum.md` y `docs/game-design.md`: ya dicen "La subasta de la mempool" y "Firmar con una hardware wallet en el Simulador"; añadir que la hardware wallet del juego es **la cajita**, quitar las marcas de la fila 8 si la persona quiere que las marcas solo estén en los manuales, y poner el título nuevo, **"Fortaleza"**.
- `docs/architecture.md` §5: nombra Jade y SeedSigner como modelos de flujo; puede quedarse (no es contenido del juego).
- `specs/09-the-lighthouse.md`: **rehecha en su tercera versión** (10 de diciembre de 2026): Conectar por cable, la cajita en sus dos maneras (`cajita_modo`), la contraseña extra siempre, sin "Borrar la cajita" propio (se usa Restablecer) y la línea de Rolando. En su quinta versión (10 de diciembre de 2026), con la contraseña de señuelo y las palabras en la cabeza.
- `specs/01-melting-money.md` §15 (tabla con "3.0" y "4.0"), `specs/02-everyones-ledger.md` decisión 7 ("4.0") y `content/canon/apps.yaml` (`naranjita.does`): actualizar a **1.5** cuando se decida.
- `specs/06-the-plaza.md` §15: **hecho** (9 de diciembre de 2026): el gancho del capítulo 8 ya no dice "vender o comprar por la cadena" (Mostro solo funciona por Lightning).

## 16. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona a ritmo normal (tres personas, Android de gama baja). **Sin techo.**
- [ ] La historia solo avanza sola en un chat a la vista (pausa de lectura; un toque la acorta); los bloques llegan por el guion.
- [ ] Cada acción esperada tiene pista; el panel de objetivos sigue la sección 4.9.

**On-chain y comisiones**
- [ ] Enviar › On-chain dice *"Por la cadena, a una dirección."*; la dirección **pegada** se compara con la pantallita de la cajita (principio, medio y final), y el jugador copia él mismo sus direcciones.
- [ ] Cada comisión enseña su tasa en `sat/vB` y su total; queda dicho que se paga por espacio, no por importe.
- [ ] El jugador mira la cola antes de elegir en E3; en E4 no la mira y en E5 descubre que la cola de la mañana ya no valía. Las etiquetas de comisión de Naranjita dicen lo mismo que La Cola en cada momento.
- [ ] Un bloque solo confirma los pagos que ofrecen al menos la raya; La Cola enseña los bloques de la tarde sin el pago de prueba.
- [ ] Las dos ramas de E7 (Acelerar y Esperar) pasan por `mempool: calm` y un `block` antes de E8, y el pago de Rolando entra pasadas las once.
- [ ] Pendiente se presenta como "ni pagado ni perdido"; el manual dice que olvidado no es cancelado.
- [ ] Acelerar solo sale del lado de quien envía (la tarjeta Cajita), sustituye al pago viejo y pide firmar otra vez; Alta se frena con un pensamiento; esperar también vale.

**Hardware wallet y respaldos**
- [ ] Las palabras de la cajita **solo** salen en la pantallita y en la chapa; nunca en el teléfono, ni en una foto, ni en una nota; pantallas con `FLAG_SECURE`.
- [ ] Queda dicho que las palabras tienen que nacer delante de ti y que el programa de la cajita es libre; Pedrito comparó el sello del código y armó él el programa.
- [ ] **Nadie más ve las palabras ni la chapa:** Rolando espera fuera, Pedrito está de espaldas, la chapa la sujeta un tornillo de banco y ninguna imagen enseña a otra persona mirando.
- [ ] La chapa lleva cuatro letras por palabra (las de tres, enteras), en orden y numerada, y se comprueba en la cajita: cuatro rondas, eligiendo la palabra que falta entre seis.
- [ ] Naranjita solo mira la cajita y no puede firmar sin ella; queda dicho que la llave pública es privada.
- [ ] En "La firma", la cajita enseña destino, importe y comisión (el cambio lo enseña Naranjita), y la trampa de la dirección cambiada se rechaza comparando con Naranjita.
- [ ] La chapa se guarda lejos de la cajita y el papel lejos de la chapa; la carta de Rolando no lleva las palabras.

**La cajita barata y el programa libre**
- [ ] En E1, el jugador ve en Balsa tres hardware wallets de tienda con su precio en USD y su equivalente en CUP del mes, y piensa que no es para él; ningún nombre, forma ni texto recuerda a una marca real, y nadie se burla de las tiendas.
- [ ] Pedrito dice que la placa cuesta unos 10 dólares y que la fortaleza es el programa, que es libre; el jugador mira la web del programa con la dirección entera, el sello del código y lo que no protege.
- [ ] D1: la respuesta buena es el programa comprobable, no la confianza en Pedrito ni lo barato.
- [ ] Los límites se dicen sin adornos (sin chip de seguridad; quien la tenga en las manos con medios puede cambiarle el programa o intentar sacar las palabras) y con qué hacer (no prestarla, guardarla, mover los sats con la chapa y la contraseña extra si se pierde).
- [ ] La cajita es la placa de la portada (sin carcasa, sin cámara, USB-C) y se conecta por cable; por el cable nunca pasan las palabras.
- [ ] Las cifras de precio cuadran en los tres meses (sección 11.2); el manual da los precios reales con fecha y fuente, con `# REVISAR` antes de publicar.

**Cómo se ve la cajita**
- [ ] Paleta "Latón": fondo negro carbón, letra crema, foco latón con tinta oscura; el naranja solo en el destello de arranque y en el punto del logo.
- [ ] El logo de Llavecita (la llave antigua de perfil, con el nombre debajo) sale solo al encender; ninguna otra pantalla lleva nombre ni barra de estado.
- [ ] "Comprueba la dirección" empieza con la selección en ✗; ✓ y ✗ se distinguen por la forma.
- [ ] Sin ruido detrás de las palabras.
- [ ] La pantallita mide al menos 220 dp de ancho en el plano "teléfono + cajita", o la letra mínima es de 11 sp (se comprueba en un teléfono de 2–3 GB).

**Las dos maneras de la cajita**
- [ ] En E2, Pedrito cuenta las dos maneras en una frase cada una (con PIN, que pregunta a un servidor por internet; sin guardar, que hay que escribirle las palabras cada vez) y avisa de que tres PIN malos borran lo guardado; Rolando pregunta qué pasa si olvida el PIN y Pedrito contesta que la chapa lo recupera todo. El PIN olvidado no se juega.
- [ ] El PIN de la cajita se pone al conectarla con Naranjita (no al crear), y Naranjita enseña que pregunta al servidor.
- [ ] En E7 la cajita no abre con el PIN bueno mientras el teléfono **sí** tiene datos (Rolando y Pedrito escriben); la pantallita no dice nada de intentos y Pedrito dice que no se gastó ninguno; nadie dice que se haya perdido nada.
- [ ] Pedrito da dos causas posibles del servidor (caído, o que desde aquí no lo dejen pasar) y una salida (una VPN), sin afirmar que lo bloqueen; el manual dice que el bloqueo puede estar de cualquiera de los dos lados y matiza la VPN (de su tienda o su web oficial, con su sello; nunca por Zapya; cuidado con las gratis).
- [ ] "Dos botones": una palabra a mano con el teclado de tres filas que solo enciende letras posibles y propone la lista con diez o menos; después, *"Cinco minutos después."* y las otras once ya escritas; Naranjita reconoce que es la misma cajita.
- [ ] Acelerar, después de "Dos botones", firma sin PIN.
- [ ] D2: las dos opciones valen y ninguna se corrige; con "sin guardar" se hace Restablecer, con su número, y se vuelve a activar la contraseña extra; con "con PIN" no se borra nada. Queda dicho el precio de cada una y el riesgo que queda sin guardar (un programa trucado se llevaría las palabras).
- [ ] La cajita, sin servidor, pregunta si reintentar; nadie dice que se haya gastado un intento (Pedrito dice que no).
- [ ] Los dos botones: arriba, la anterior; abajo, la siguiente; los dos a la vez, elegir; en las páginas de palabras, los dos a la vez pasan de página; en "Dos botones" no se toca la pantallita.
- [ ] Comprobar la chapa son cuatro rondas, eligiendo la palabra que falta entre seis; las palabras salen de cuatro en cuatro.
- [ ] La cajita no pide permiso para pasar lo que deja mirar (el PIN es el permiso) y no enseña el cambio al firmar (lo enseña Naranjita).
- [ ] Rolando no cierra su historia: su cajita no abre esa noche y Pedrito se la mira mañana.

**La contraseña extra**
- [ ] Es obligatoria (no hay D3). Pedrito explica que la inventa uno, que tiene que ser larga y no tener que ver con uno (ni el nombre ni la fecha), que no va en la chapa, que sin ella las 12 abren otra wallet vacía sin aviso y que se apunta en un papel aparte.
- [ ] Nadie le da ni le sugiere una al jugador; el motor solo acepta minúsculas de 8 a 16 y ninguna de las 12 de la cajita.
- [ ] La cajita la pide tras comprobar la chapa, tras cada PIN y tras las palabras sin guardar; si no coincide, Naranjita dice que no es su Cajita, y el juego enseña "el papel donde la apuntaste".
- [ ] Tras Restablecer, Pedrito enseña a volver a activarla y el jugador lo hace (`cajita_passphrase_on`).
- [ ] El papel va lejos de la chapa (E7); el papelito y el teclado, con `FLAG_SECURE`.
- [ ] Pedrito anuncia en una línea (E2) que con otra contraseña las 12 abren una wallet de señuelo; el señuelo se juega en el capítulo 9. El PIN de borrado no sale.
- [ ] El manual explica las dos maneras, la contraseña extra (puede ser una frase; mayúsculas, espacios y acentos cuentan; apuntar la huella), el servidor propio como opción avanzada, los proyectos reales y las fuentes; ningún texto de la historia nombra Jade, Blockstream ni SeedSigner, y en el manual los nombres del programa real (Jade, Blockstream, Temporary Signer, Blind Oracle, BIP39 Passphrase, factory reset) solo salen en la fila Jade de "Proyectos reales".
- [ ] Las cuentas de la sección 11.1 no cambian.

**Contenido**
- [ ] Se explican la primera vez: hardware wallet, mempool (la cola), `sat/vB`, acelerar, solo mirar, cambio, contraseña extra.
- [ ] Ninguna marca de hardware wallet ni de placa en la historia (tampoco en Balsa); las reales, en el manual (decisión de la persona), sin recomendar y con `# REVISAR` donde falte confirmar.
- [ ] Ninguna frase promete que el PIN protege de todo: para a un ladrón normal, no a un laboratorio.
- [ ] Nadie comenta el precio de bitcoin.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Nadie nombra el juego, el Simulador ni la práctica (el título del capítulo 9 es "Faro").
- [ ] Ningún nombre, frase ni imagen de la película; ningún banco, mensajería ni tienda reales en la historia; La Cola no copia el diseño de ningún explorador real.
- [ ] Imágenes: sin texto, sin letras en la chapa ni en la carta, solo antebrazos de quien habla contigo, manos del jugador en tres variantes.
- [ ] `lint-content` pasa sin errores (salvo los campos nuevos, pendientes).

**Técnica**
- [ ] Funciona sin conexión.
- [ ] Jugado suelto: Naranjita 1.4 con el canal de 9 800 (9 293 de tu lado), 0 en la cadena, copia comprobada; Marañón con 500 fichas; `pin_set`.
- [ ] La semilla de la cajita se genera con un generador seguro, no se guarda en la copia automática de Android, no sale en registros y Naranjita no la conoce.
- [ ] Si se cierra la app a mitad de un minijuego, se retoma al principio de ese minijuego con la misma semilla.
- [ ] `cajita_server: down` solo afecta a abrir la cajita con PIN; el resto del teléfono funciona. `cajita_modo` se hereda; la contraseña extra se guarda como la semilla (nunca en registros ni en la copia de Android); `cajita_passphrase_on` viaja con la cajita.
- [ ] Las cuentas de la sección 11.1 cuadran en las dos ramas (Acelerar y Esperar).

## 17. Ganchos y decisiones

### 17.0 Ganchos para el capítulo 9

- La **cajita**, la **chapa** y **el papel de la contraseña extra** se heredan; el jugador sabe **enviar por la cadena, firmar y acelerar**. El capítulo 9, "Faro", manda lo grande a la cajita antes de emigrar y la recupera con la chapa y el papel al llegar; el cebo sustituye a la semilla con premio (spec 09).
- **La semilla que te dan nunca es tuya** (capítulo 7, estafa del cebo): Pedrito ya lo dijo aquí de las cajitas (*"si alguien te da una cajita con las palabras ya puestas, es suya"*).
- **Las 12 palabras del premio:** este capítulo no da ninguna (decisión 12 del capítulo 3: la mecánica se rediseña aparte).
- **Hoja de ruta de Naranjita:** 1.5 = enviar por la cadena y hardware wallet.
- **La cajita llega al capítulo 9 de una de dos maneras** (`cajita_modo: stored` o `temporary`, D2) y **siempre con contraseña extra**. La spec 09 (tercera versión) rehízo E5, E6 y E11 para las dos.
- **Rolando:** su cajita no abre esta noche y Pedrito se la mira al día siguiente. En el capítulo 9, una línea: Pedrito se la dejó como la suya, sin guardar.

### 17.1 Decididas (heredadas)

- **Enviar › On-chain** llega en este capítulo con *"Por la cadena, a una dirección."* (decisión del 9 de diciembre de 2026, capítulo 4).
- **La duración es solo una referencia**; la versión mínima, solo respaldo del motor.
- **Manos del protagonista** con variante por género (esquema §8.0); **personajes que hablan contigo**, solo manos y antebrazos por el borde.
- **Sin marcas reales de hardware wallets en la historia** (tampoco de placas; en Balsa, tiendas y programa inventados).
- **El PIN del teléfono** se pide al empezar (capítulo 7).
- **Sin derrota**, y la historia solo avanza sola en un chat a la vista.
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
- ~~**Comprobar la chapa:** autocompletar a la cuarta letra y **Listo** para las palabras de tres.~~ **Superado en la quinta versión:** comprobar es elegir la palabra que falta entre seis, en cuatro rondas, como el programa real.
- **"Con esas cuatro letras iguales"** en lugar de "que empiecen igual".
- **Pedrito dice que el programa de la cajita es libre y que comprobó el sello** (E2; desde la sexta versión, el sello del código). Los dados, a la pregunta 5.
- **Olvidado no es cancelado** (secciones 9.3 y 12).
- Menores: "cable de datos"; el PIN para a un ladrón normal, no a un laboratorio; "1 por línea" en los papelitos; P2 con "el minero" y "por cada trocito de espacio"; Acelerar con Alta se frena y la Baja no sale; ~~la cajita enseña el cambio (5 440) al acelerar~~ el cambio (5 440) lo enseña Naranjita al acelerar (desde la quinta versión, la cajita no enseña el cambio que comprobó, como el programa real); "pasadas las once de la noche"; comparar principio, medio y final (o entera); el jugador copia sus direcciones él mismo; `sign-kiko` se queda; IMG-002 con el antebrazo de Rolando por el borde; el mínimo de comisión (0,1 sat/vB) no se cifra en el manual.
- **Línea de Pedrito** (E3): *"Con mucho, se prueba primero con poco. Hoy, con esto, vale."*
- **Mostrón por la cadena, fuera:** Mostro solo funciona por Lightning; quitado también del gancho de la spec 06.
- `# REVISAR` resueltos por la revisión: 141/110 vB, RBF completo por defecto en Bitcoin Core 28, olvido a las 336 horas, la costumbre de 6 confirmaciones, SLIP-39 incompatible con BIP-39, Mostro solo Lightning, acero mejor que aluminio, SeedSigner (no guarda la semilla, QR, dados), PSBT por QR animado UR. **Resueltos el 10 de diciembre de 2026, con fuentes y en el firmware (sección 8.0):** qué placas ESP32 sirven, cuáles llevan cámara, la protección (servidor, sin chip de seguridad) y sus límites; la placa casera usa el mismo servidor; sin respuesta del servidor no se abre (y no gasta intentos); tres PIN malos borran; sin guardar no usa ni PIN ni servidor; poner el PIN pasa por el servidor y se hace al conectar con la app; qué hace cada botón; cómo se crea, se comprueba y se escribe; la contraseña extra; Restablecer; el cierre a los diez minutos. **Cerrados por la revisión de la quinta versión:** una wallet recién creada sin PIN se pierde al desenchufar (y al reiniciarse a los diez minutos); no hay instalador web oficial para las placas caseras; la llave pública pasa sin confirmación en la placa. **Siguen abiertos:** el tiempo real de escribir 12 palabras con dos botones (y con él, la elipsis *"Cinco minutos después."*), qué botón queda arriba en la placa, los identificadores USB según el chip de cada placa, Green con la T-Display por cable en Android, el precio de hoy de las placas, el envío a Cuba, la versión de Bitcoin Core que bajó el mínimo a 0,1 sat/vB (¿la 29.1?), si el servidor se alcanza desde Cuba (tiene también una dirección en Tor) y, si no, de qué lado está el bloqueo (hipótesis: el servidor no deja entrar por las sanciones), la situación legal de las VPN en Cuba, los ejemplos reales de *swaps* (Boltz, Lightning Loop), la equivalencia en CUP de 7 000 sats, los enlaces y precios de los proyectos de la sección 12, y que el logo de Llavecita no se parezca a otro.

### 17.2 Abiertas (para la persona; con la recomendación de la revisión cuando la hay)

1. **Nombre de la versión: "1.5" o "4.0".** Las specs 01 y 02 decían "4.0" (y "3.0" para Lightning, que acabó siendo 1.3). Esta spec recomendaba "1.4"; desde el 10 de diciembre de 2026 la 1.4 es la de la dirección Lightning (capítulo 6, E6b; primero se pensó para el capítulo 7), así que la de este capítulo pasa a **1.5**. **Recomendación: 1.5**; actualizar la tabla de la spec 01, la decisión 7 de la spec 02 y `apps.yaml`.
2. **De dónde salen los sats para la cadena:** Enviar › On-chain "sale de Lightning" con un intercambio atómico con el nodo de Naranjita (el agua del cubo baja y vuelve el hueco). Alternativas: cerrar el canal o que alguien pague por la cadena. **Recomendación (y de la revisión): el intercambio atómico.**
3. **Comisión del nodo por el intercambio: 0** en el juego, con `swap_note`, como la comisión de ruta de los capítulos 4 a 7. **Recomendación (y de la revisión): 0, y el manual dice que en la vida real se cobra.**
4. **"La cajita"** como nombre en la historia y `jade` → `cajita` en el esquema. **Recomendación:** sí a las dos cosas (`jade` es una marca real).
5. **Crear la semilla de la cajita con dados**, como deja SeedSigner (une con los dados del capítulo 2 y enseña que el azar se puede comprobar). Costaría unas 50 tiradas, o una versión corta. **La revisión lo propone.** **Mi recomendación:** en el manual por ahora; si la persona lo quiere en la historia, como paso opcional del minijuego 1 con una versión corta.
6. **Comprobar el programa de la cajita con el sello, como paso jugable.** El jugador ya **ve** la web del programa en Balsa, con la dirección entera y el sello del código, y Pedrito dice que lo comparó y que armó él el programa; compararlo otra vez sería repetir el minijuego del capítulo 7. **Recomendación:** dejarlo así.
7. **El explorador "La Cola"** (`lacola.kvola`) en Balsa, con bloques dinámicos del motor. **Recomendación (y de la revisión): sí.** La línea de privacidad de Pedrito, solo en el manual.
8. **Acelerar a elección** (Acelerar o Esperar, las dos valen). **Recomendación (y de la revisión): sí.** Coste: dos saldos posibles de la cajita (5 440 o 5 720) para el capítulo 9.
9. ~~**Marcas de hardware wallets en el manual.**~~ **Decidido por la persona (10 de diciembre de 2026):** en el manual, el apartado "Proyectos reales de hardware wallet hazlo tú mismo" (Jade, SeedSigner, Krux y Specter DIY) con su enlace oficial, su placa y lo que necesita, sin recomendar (sección 12). Nunca en la historia.
10. **La trampa de la dirección cambiada** en "La firma". **Recomendación (y de la revisión): dejarla.**
11. **Guardar antes de probar a sacar**, con la línea de Pedrito *"Con mucho, se prueba primero con poco. Hoy, con esto, vale."* (ya puesta). **Recomendación (y de la revisión): sí.**
12. ~~**El título "Fuera del Simulador"**~~ **Decidido por la persona:** el capítulo 9 se llama **"Faro"** (antes "El faro"; cambiado el 10 de diciembre de 2026). Este capítulo, **"Fortaleza"**, y el 3, **"El poder de las palabras"**.
13. **"La chapa": las 12 palabras a golpes** (≈ 48 toques) **o 3 y el resto animado.** **Recomendación:** las 12; la versión mínima, 3.
14. **Comprobar la chapa:** cuatro rondas en la cajita, como el programa real, o borrarla y recuperarla entera. **Recomendación:** las cuatro rondas; el manual dice que con mucho dinero se prueba a recuperar entera.
15. **La carta de Rolando** (herencia) en la historia. **Recomendación:** sí, corta.
16. **Las cifras de comisión** (1/2/4 y 2/4/8 sat/vB, 140 vB): el día cuesta 420 o 700 sats sobre 9 778, entre un 4 % y un 7 %. **Recomendación:** mantenerlas.
17. **Guía local: Pedrito** otra vez, y Mayra en el portal. **Recomendación:** sí.
18. **`questions.yaml`: no**, como los capítulos 4 a 7. El juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026); las preguntas de la historia son la comprobación.
19. **Glosario** (sección 15). **Hecho:** contraseña extra y restablecer. **Recomendación:** añadir el resto al aprobar la spec.
20. **Duración (≈ 38:52; retoque del 10 de diciembre de 2026, +0:05).** Desde el 10 de diciembre de 2026, con la escena de Balsa (≈ 29:15), las dos maneras de la cajita (≈ 33:15), la quinta versión (≈ 36:40) y la sexta (≈ 38:47 sin guardar y acelerando; ≈ 37:53 con PIN). **Recomendación:** aceptarla. Si se quiere aligerar, por orden: la versión corta de "La chapa", sin la trampa de "La firma", sin la ronda 2 de "La subasta" y "Dos botones" sin la palabra a mano.
21. ~~**La cámara de la cajita.**~~ **Superada (10 de diciembre de 2026):** la portada aceptada es una placa sin cámara, y la cajita se conecta por cable (sección 17.4, decisión 1).
22. **Una hardware wallet para 7 000 sats.** En la vida real nadie la compra para tan poco; en la historia es una parte grande de un salario (`# REVISAR` la equivalencia en CUP). **Recomendación:** aceptarlo, con la línea del manual *"la fortaleza se piensa cuando lo que guardas importa"*. Con la placa de unos 10 USD (de 0,7 a 1 salario, sección 11.2) la escena tiene más sentido: la fortaleza cuesta lo que un cartón de huevos, no un año.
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

### 17.4 Decisiones: la cajita de 10 dólares (10 de diciembre de 2026)

Idea de la persona del 10 de diciembre de 2026: la cajita es una placa LilyGO con ESP32 de unos 10 USD con un programa libre de hardware wallet, y el jugador descubre en Balsa que las de tienda son carísimas antes de que Pedrito le enseñe las baratas. Lo comprobado está en la sección 8.0.

1. **Cable o cámara.** La placa de unos 10 USD (la de la portada) **no tiene cámara**, así que no puede leer QR: habla con el teléfono **por el cable USB**. **Recomendación, ya aplicada en toda la spec: cable.** Es la idea de la persona, encaja con la portada aceptada y deja la cifra fuerte (10 USD). El *air-gapped* por QR pasa al manual.
2. **Las tiendas de Balsa.** Propuesta: **Llavero Frío** (40 USD), **Bóveda Plus** (180) y **Titanio Max** (320), con dominios `.kvola` y aparatos dibujados por el motor que no recuerdan a ninguno real. **Recomendación: nombres inventados sin parecido**, como Happy Pay: las tiendas no son el enemigo, las parodias de marcas reales que no son apps hay que consultarlas una a una (`tone.md`) y no hace falta reconocerlas para que el precio duela.
3. **"No enviamos a tu país."** Una línea en la ficha de cada tienda al elegir Cuba. `# REVISAR`: no está comprobada la política de envío de cada fabricante. **Recomendación:** dejarla, y quitarla si la revisión no lo confirma para la mayoría.
4. **Precios reales en el manual.** **Recomendación:** en el manual, **rangos con fecha y fuente** (*"a diciembre de 2026, de unos 40 a más de 300 USD; la placa, unos 10"*), sin una tabla de marca por marca, y volver a comprobarlos antes de publicar. Los proyectos hazlo tú mismo, con su precio aproximado y `# REVISAR` (sección 12).
5. **El programa en Balsa: "Llavecita"** (`llavecita.kvola`). **Decidido por la persona (10 dic): Llavecita.** En el manual se dice que se inspira en proyectos reales como Jade (guía "hazlo tú mismo"), sin decir que es una copia.
6. **Hasta dónde llegan los límites en la historia.** Pedrito dice que no lleva chip de seguridad y que alguien con aparatos y tiempo podría ponerle un programa trucado o sacarle las palabras (exagera hacia lo prudente; el manual lo matiza); que armó el programa sin el Bluetooth ni el modo de pruebas; y, en E7, que un programa trucado se llevaría las palabras la próxima vez que se escriban. El servidor del PIN sale en la historia como "un servidor", sin nombre. La palabra "oráculo" y el arranque seguro, solo en el manual.
7. ~~**El PIN que necesita internet.**~~ **Decidido:** la cajita enseña **las dos maneras** (sección 17.5).
8. ~~**Arranque seguro.**~~ **Decidido:** Pedrito no lo activó; el manual explica qué es y por qué no tiene vuelta atrás.
9. **D1, la decisión de Pedrito** (¿por qué fiarte de una placa de 10 dólares?). **Recomendación: sí.** Es la comprobación de los objetivos 7 y 11 y cuesta 8 s.
10. **El cartón de huevos.** Pedrito compara la placa con un cartón de huevos (cuadra en los tres meses, sección 11.2). **Recomendación: sí.**
11. **La placa sin carcasa**, como en la portada. **Recomendación:** sin carcasa en todo el capítulo; si un día hace falta, Pedrito puede darle una funda en el capítulo 9.
12. **Duración:** ver la pregunta 20.

### 17.5 Decisiones: las dos maneras de la cajita (10 de diciembre de 2026)

**Decidido por la persona** (cuarta, quinta y sexta versión; datos comprobados en el firmware, sección 8.0):

1. **D2, las dos valen.** El jugador deja la cajita con PIN o sin guardar (`cajita_modo: stored | temporary`), ninguna se corrige y el capítulo 9 contempla las dos.
2. **Nada de borrado forzado; la chapa lo recupera todo.** Con PIN no se borra nada; sin guardar, Restablecer. El PIN olvidado solo en el diálogo: Rolando pregunta en el taller y Pedrito contesta que la chapa lo recupera todo.
3. **"Dos botones":** una palabra a mano y una elipsis, *"Cinco minutos después."*; las otras once, ya escritas.
4. **El servidor que no contesta:** *"Puede estar caído, o que desde aquí no lo dejen pasar, o que necesites una VPN."*, sin afirmar que lo bloquean: dos causas y una salida; la VPN, con sus matices en el manual, y usarla no cuenta como burlar un control.
5. **El capítulo 9, en las dos maneras y con la contraseña extra siempre:** hecho en la spec 09, tercera versión.
6. **Rolando:** no se cierra en este capítulo; una línea en el capítulo 9.
7. **El PIN se pone al conectar, no al crear**, y el flujo entero sigue al programa real.
8. **El papel de la contraseña extra.** El motor la guarda y, si el jugador no la recuerda, le enseña *"el papel donde la apuntaste"*.
9. **Restablecer con "sin guardar"**, como consecuencia de elegirlo, y después volver a activar la contraseña extra (opción A de la revisión).
10. **Los botones, fieles al programa real**, también en las páginas de palabras. Sigue `# REVISAR` qué botón queda arriba en una placa.
11. **Los textos de la cajita**, traducidos y adaptados del programa real, con voz propia y **sin nombrarlo nunca dentro del juego** (ni Jade ni SeedSigner).
12. **Glosario:** contraseña extra y restablecer, añadidos.
13. **Duración:** ≈ 39 minutos (sección 4.0).

### 17.6 Sexta versión: lo aplicado (10 de diciembre de 2026)

**Decisiones de la persona** (todas firmes):
- **La contraseña extra es obligatoria** y se llama así, como en el manual del capítulo 3 (antes "palabra extra"). Se quitan D3 y la variable `palabra_extra`. Reglas del motor: minúsculas, de 8 a 16, ninguna de las 12. Pedrito: *"Que sea larga y que no tenga que ver contigo. Ni tu nombre ni tu fecha."* Si se olvida, el juego enseña el papel. El papel se guarda aparte de la chapa. Manual: puede ser una frase, mayúsculas, espacios y acentos cuentan en la vida real, y se apunta la huella.
- **Borrado, Restablecer y la contraseña extra después** (sección 17.5, puntos 2 y 9), con el estado `cajita_passphrase_on` aparte.
- **"Dos botones", botones fieles, servidor, Rolando, textos de la cajita** (sección 17.5, puntos 3, 4, 6, 10 y 11).
- **Paleta "Latón"** y lo que va con ella (sección 8.1): el naranja solo en el arranque y el logo; el logo, una llave antigua de perfil con "Llavecita" debajo, solo al encender; "Comprueba la dirección" empieza en ✗; sin ruido detrás de las palabras; pantallita de al menos 220 dp de ancho (o letra mínima de 11 sp; `# REVISAR` en el teléfono).
- **Proyectos reales** en el manual (sección 12) y una ficha propuesta para "Apps de verdad" (sección 15).
- **Las referencias al código salen de la spec:** la sección 8.0 solo dice cómo funciona la cajita.
- **El capítulo 9:** la contraseña extra protege la chapa si alguien la encuentra, nunca como señuelo ante un control o una aduana. (Cambiado el mismo día, sección 17.8: el capítulo 9 enseña la contraseña de señuelo.)
- **Títulos:** "Fortaleza" (8), "Faro" (9), "El poder de las palabras" (3).
- **Glosario:** contraseña extra y restablecer.

**Revisión de la quinta versión, aplicada entera:**
1. **El sello es el del código** (E2, sección 3, sección 8.0, D1 y criterios): *"Ese sello es el del código que bajé. Lo comparé entero, como tú ayer con Mostrón. Después lo armé yo, sin el Bluetooth."*
2. **Restablecer borra también el ajuste de la contraseña extra:** opción A (paso en E7, ≈ 0:20) y estado `cajita_passphrase_on`; tres PIN malos no lo borran.
3. **Contraseña extra de 8 a 16**, con la línea de Pedrito y el manual.
4. **Criterios de aceptación** al día (comprobar entre seis; la cajita no enseña el cambio; la pantallita no habla de intentos; el cambio lo enseña Naranjita al acelerar).
5. *"¿Prisa por mandarte a ti mismo?"* con sus tres variantes.
6. *"Pero muchas de las caras traen un chip…"*.
7. **Páginas de palabras fieles:** los dos botones a la vez pasan de página.
8. **Identificadores USB:** dependen del chip USB-serie de cada placa (`# REVISAR`).
9. **La rama Acelerar también pasa por `mempool: calm` y `block`** antes de E8 (E7, paso 13).
10. *"La chapa no se puede enseñar."* y sin comas de más.
11. **El `inherit` es del guion del capítulo 9** (sección 15, punto 9).
12. **Regla de RBF con el mínimo de hoy** (sección 11.1).
13. **P3 con la chapa y el papel.**
14. **El servidor lleva su propia cuenta de intentos:** el manual dice "normalmente no cuenta".
15. **`stored | temporary`.**
16. **El cierre a los diez minutos reinicia la placa** y olvida lo que no está guardado, también una wallet recién creada sin PIN (secciones 6 y 8.0, y manual).
- **Decisiones de la revisión:** *"sacarle las palabras"* se deja en la historia y el manual lo matiza; el capítulo 9 nunca usa la contraseña extra como señuelo (cambiado después, sección 17.8); "contraseña extra"; Restablecer, opción A; botones, fieles.

### 17.7 Séptima versión: lo aplicado (10 de diciembre de 2026)

**Decisiones de la persona sobre la revisión de la sexta versión:**
- **La VPN no cuenta como burlar un control.** Pedrito puede nombrarla y el manual explica qué es, su precio y cómo elegirla: de su tienda o su web oficial, con su sello comprobado, como en el capítulo 7; nunca una que te pasen por Zapya; y cuidado con las gratis, porque alguien paga por ellas, a menudo con tus datos (sección 12). `# REVISAR` la situación legal de las VPN en Cuba antes de publicar el manual.
- **Los nombres del programa real** (Jade, Blockstream, Temporary Signer, Blind Oracle, BIP39 Passphrase, factory reset) **solo en la fila Jade** del apartado "Proyectos reales" del manual. El resto del manual habla de "con PIN", "sin guardar", "contraseña extra" y "restablecer". La sección 8.0 es la base de esta spec y no es texto del manual.
- **La contraseña extra:** el manual añade *"Mejor varias palabras al azar."*
- **Capítulo 9:** "lo que no se ve, no se pide" se sustituye (spec 09, cuarta versión).

**Revisión de la sexta versión, aplicada entera:**
1. Sin referencias a dónde están las del código (cabecera y sección 8.0).
2. (Capítulo 9.)
3. Nombres reales, a la fila Jade (secciones 12 y 16).
4. La VPN en el manual, con el texto de seguridad y su `# REVISAR`.
5. **Dos causas y una salida:** caído o sin paso desde aquí, y la VPN como salida; el bloqueo puede estar del lado del servidor (hipótesis: sanciones; `# REVISAR`). Secciones 4.7, 16 y 17.5.
6. "La revisión" en lugar de quien la hizo (sección 17.2) y "una propuesta de paleta" (sección 8.1).
7. Sin el nombre del guion del servidor propio (sección 12).
8. Balsa preinstalada desde el Prólogo, con el primer uso guiado en el capítulo 3 (cabecera y sección 3).
9. a 12. (Capítulo 9.)
13. *"…con la chapa y mi papel."* (E8, con PIN).
14. El objetivo de E7, con "sin guardar", incluye volver a activar la contraseña extra (sección 4.9).
15. (Glosario: `restablecer` se desbloquea en el capítulo 9, E6.)
16. **Información** de la cajita, con su aviso (secciones 8.2 y 12).
17. VPN, a la lista pendiente del glosario (sección 15).
18. y 19. (Capítulo 9.)

**Balsa:** la cola se mira en Balsa; las webs salen del catálogo común (`content/web/sites.yaml`, esquema §2.10.1) y del guion; la página de inicio está en blanco y el cuadro Buscar aparece desde este capítulo o cuando el guion declara búsquedas; el bloque `version` del catálogo enseña la versión publicada, y al escribir el guion se añade la 1.5 de Naranjita a `published` (secciones 9.6, 9.7 y 15). `llavecita.kvola` sigue en el guion hasta que existan sus bloques nuevos.

**`# REVISAR` de la revisión:** la versión de Bitcoin Core que bajó el mínimo a 0,1 sat/vB (¿la 29.1?), por confirmar; si el servidor se alcanza desde Cuba, abierto, con la hipótesis de las sanciones; el resto necesita una placa o una fuente oficial (sección 17.1).

**Documentos:** `docs/curriculum.md` (fila y objetivo 8 sin marcas; fila y objetivo 9, marcados como propuesta de la spec 09) y `docs/game-design.md` (fila 9 y "Mecánica de las 12 palabras", marcada como sustituida en la propuesta de la spec 09).

**Duración:** sin cambio, ≈ 38:47 sin guardar y acelerando; ≈ 37:53 con PIN.

### 17.8 Retoque de la séptima versión (10 de diciembre de 2026)

- **La contraseña extra de señuelo** (decisión de la persona sobre el capítulo 9; `tone.md`): una línea más de Pedrito en E2, *"Y tiene otro uso. Con otra contraseña, las mismas doce abren otra wallet, de señuelo. Eso te lo enseño otro día."*; "Fuera del alcance", la nota de E2, la de P4, el manual y los criterios dejan de decir que nunca es un señuelo. La wallet pequeña se crea y se carga en el capítulo 9 (E6); aquí no cambian ni los saldos ni las escenas.
- **El PIN de borrado sale del manual** (decisión de la persona): se quita de "Fuera del alcance", de la sección 8.0 y del manual.
- **"Sin configurar" enseña Dispositivo (Ajustes, Información)** (revisión final, problema 2), para que el aviso de Información se alcance también en ese estado.
- **Duración:** +0:05 (la línea de Pedrito): ≈ 38:52 sin guardar y acelerando; ≈ 37:58 con PIN.

### Imágenes necesarias (resumen)

- **IMG-001** · E2 · el taller por la mañana: dos placas como la de la portada y un cable, chapa, punzones y martillo; antebrazos de Pedrito (izquierda) y de Rolando con su taza (derecha); detrás, un trozo de pared con un clavo y un hueco libre.
- **`kit/calendario-pared`** *(kit)* · E2 · una hoja de calendario de pared vieja y amarillenta, cuadrícula vacía de 7 × 5, la semana empieza en domingo; una casilla (la primera de la tercera fila) marcada con un círculo de rotulador rojo oscuro y una pequeña marca de yema de dedo del mismo color pegada al círculo; sin año; fondo transparente.
- **IMG-002** · E7 · la carta de Rolando: su antebrazo por el borde derecho, la mano escribiendo a la luz de la lámpara, hoja sin letras, taza de peltre.
- **IMG-003** · E2 · fondo de "La chapa" (`-m`, `-f`, `-n`): la chapa en blanco en un tornillo de banco y las manos del jugador con punzón y martillo; nadie más en el cuadro.
- **IMG-004** *(kit)* · lámina: cajita de frente y de espaldas (la placa de la portada, sin cámara), cable USB-C corto, chapa en blanco, punzón, martillo.
- **IMG-005** · E8 · portada del capítulo 9, "Faro" (provisional): amanecer sobre el barrio con ventanas naranjas y un faro al fondo.
