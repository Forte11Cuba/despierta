# Spec del capítulo 8: "La fortaleza"

> **BORRADOR, segunda versión del 9 de diciembre de 2026. No aprobado.** **Revisado el mismo día** y corregido (sección 17.1). Las preguntas abiertas para la persona, con una recomendación en cada una, están en la sección 17.2.
>
> **Tercera versión, 10 de diciembre de 2026 (idea de la persona; sin revisar):** **la cajita es una placa de unos 10 dólares**, de las que se venden para cualquier invento (pantallita, dos botones, puerto USB-C), con un **programa libre de hardware wallet**. Escena nueva en E1: el jugador busca hardware wallets en **Balsa**, ve que las de tienda cuestan meses o años de salario y piensa que la autocustodia no es para él; en E2, Pedrito le enseña que hay opciones libres, baratas y seguras, **con sus límites**. Como esas placas baratas no tienen cámara, **la cajita se conecta al teléfono con un cable** y no por QR (recomendado; sección 17.4). Lo comprobado con fuentes está en la sección 8.0. Las decisiones nuevas, en la sección 17.4.
>
> **Cuarta versión, 10 de diciembre de 2026 (decisión de la persona; sin revisar):** la cajita enseña **sus dos maneras de usarse**. Por la mañana se guarda **con PIN**, la manera cómoda, que para abrirse necesita que el teléfono pregunte a un servidor por internet. Por la noche ese servidor no contesta y la cajita no abre aunque el PIN esté bien. Nada se pierde. Pedrito le enseña la otra manera, **sin guardar**: las palabras se escriben en la cajita con sus dos botones, firma y al apagarse lo olvida todo. Desde esa noche, la cajita del jugador **no guarda nada** (D2). Cambian E2, E7 y E8, el minijuego 1, el minijuego nuevo "Dos botones" (sección 7.2), la sección 8 y el manual. Las decisiones nuevas, en la sección 17.5.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/08-the-fortress/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en las specs de los capítulos 0 a 7; aquí solo se repite lo que cambia o se añade. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Lo que se hereda del capítulo 7** (borrador, sin aprobar): Naranjita **1.4** (con la dirección Lightning del capítulo 6; cambiado el 10 de diciembre de 2026, antes del capítulo 7) con su canal de 9 800 (**9 293** de tu lado, **507** de hueco), **0** en la cadena y **Enviar › On-chain en gris** (*"Llega en una versión próxima."*); **500 sats en fichas** de La Esquina en Marañón; Mostrón 1.0; **bloqueo de pantalla con PIN** (`pin_set`: el PIN se pide al empezar el capítulo); Pedrito en los contactos de Susurro; los Agentes marcados con su anzuelo; **Balsa, el navegador** (capítulo 7). El gancho: Rolando quiere *"algo más fuerte que el teléfono para guardar lo mío"*, y Pedrito: *"Mañana pásense por el taller. Estoy armando una cajita."* De capítulos anteriores: la lección de Rolando, que **pagó por la cadena con la comisión más baja y se quedó en "Pendiente"** (capítulo 4, en el taller de Tomás), la caja fuerte de dos llaves de Tomás (capítulo 4), el portal de Rolando con los cuadernos y los dados (capítulo 2), y las promesas de los manuales: el capítulo 2 dejó la **mempool** para aquí; el 3, **las placas de metal, los repartos bien hechos de la semilla y qué dejar dicho por si faltas**; el 4, **cómo acelerar un pago atascado**.

## 1. Resumen

Al día siguiente del capítulo 7, el jugador y Rolando van al taller de Pedrito. **La cajita** es una **hardware wallet** hecha a mano: **una placa de unos 10 dólares**, de las que se venden para cualquier invento, con una pantallita, dos botones y un puerto para el cable, y dentro **un programa libre** de hardware wallet. Sin internet y sin Bluetooth (Pedrito se lo quitó al poner el programa). **El cable** le da corriente y lleva y trae el pago que se firma; **las 12 palabras nacen dentro y no salen nunca**, tampoco por el cable. El teléfono solo puede *mirar* lo que hay en ella. El programa tiene **dos maneras**: **con PIN**, que guarda las palabras dentro, cerradas, y para abrirlas el teléfono pregunta a un servidor por internet; y **sin guardar**, que no necesita a nadie, pero hay que escribirle las palabras cada vez. Ese mismo día llega **Naranjita 1.5**, que por fin deja **enviar por la cadena** (*"Por la cadena, a una dirección."*) y **usar una hardware wallet**.

1. **La mañana.** Pantalla de bloqueo con el PIN (seis toques). Apklisto avisa: **Naranjita 1.5**, *"Guardar con una hardware wallet"*. Pedrito: *"Las cajitas están listas."* Por curiosidad, el jugador busca *hardware wallet* en **Balsa**: tres tiendas, tres aparatos, **de 40 a 320 dólares**, y ninguna manda a Cuba. *"La más barata, meses de salario."* · *"Esto es para quien tiene dinero."* Se lo dice a Pedrito, que contesta: *"¿Y quién te dijo que la compré? La tuya costó más o menos lo que un cartón de huevos."* Faro pregunta qué va a guardar ahí y qué va a dejar en el teléfono (P1): **en el teléfono, lo del día; en la fortaleza, lo que ahorras.**
2. **El taller.** Pedrito pone dos placas en el banco, una para Rolando y otra para el jugador. *"Diez dólares. Y el que me la vendió no sabe para qué es."* Lo que la hace fortaleza **es el programa**, y es libre: el jugador mira en Balsa **la web de quien lo hace** (dirección entera, la lista de placas que sirven, el sello y lo que **no** protege). Pedrito pregunta por qué fiarse de una placa de diez dólares (decisión D1) y, cuando Rolando pregunta si es igual de buena que las caras, contesta **con los límites**: *"Para un ladrón de guagua, sí. Para alguien con aparatos y tiempo, no."* *"No te fíes de mí: las palabras nacen hoy, delante de ti."* Pedrito cuenta las dos maneras de usarla y, para empezar, la cómoda, con PIN. **Minijuego 1, "La cajita":** crear la wallet, ver las 12 palabras **en la pantallita**, nunca en el teléfono, **y sin que nadie más las vea** (Pedrito se da la vuelta; Rolando espera fuera su turno). **Minijuego 2, "La chapa":** las palabras se estampan con punzones en **una chapa de acero** sujeta en el tornillo de banco, **las cuatro primeras letras de cada una**, en orden. Se comprueba la chapa en la cajita. Después se **conecta** la cajita a Naranjita con el cable, la cajita le pasa **solo lo que deja mirar** y se le pone el PIN (el teléfono pregunta al servidor).
3. **Guardar.** Naranjita › Enviar › On-chain › **a la dirección de la cajita**; antes de enviar, lo pegado se compara **con la pantallita** (principio, medio y final). *"Pedrito: Con mucho, se prueba primero con poco. Hoy, con esto, vale."* Antes de elegir la comisión, el jugador mira **la cola** (la mempool) en el navegador: hoy hay poca. **Sin prisa: la baja.** Entra en el siguiente bloque. Rolando hace lo mismo más tarde, también con la baja: *"Esta vez no hay turbina esperando."*
4. **Probar que se puede sacar.** *"Una cajita de la que nunca has sacado, no sabes si te deja sacar."* **Minijuego 3, "La firma":** Naranjita prepara el pago y se lo pasa a la cajita por el cable; la cajita **enseña en su pantallita a dónde va de verdad**, el jugador lo firma con el botón y la firma vuelve por el cable a Naranjita, que lo envía. Antes, Pedrito le pone **una trampa en su teléfono de pruebas**: la copia de Mostrón de ayer **cambia la dirección al copiar**. El teléfono miente; la cajita, no. El jugador manda 1 000 sats de vuelta a Naranjita, **con la baja**, sin volver a mirar la cola.
5. **La tarde.** La cola se había llenado a mediodía. El pago de prueba sigue **Pendiente**, y el de Rolando también. *"La miré esta mañana, no ahora."* *"¿Otra vez Pendiente?"* Faro: ¿quién decide qué entra en el bloque? (P2).
6. **El portal, de noche.** Se fue la corriente. En el portal de Rolando, Mayra saca los cuadernos del capítulo 2: **minijuego 4, "La subasta de la mempool"**. La página tiene sitio para pocas líneas. Primero el jugador es **quien escribe la página** y elige qué pagos meter: **se cobra por espacio, no por importe**. Después es **quien paga**: ¿cuánto ofrecer para entrar? Y al final, **"Subir la oferta"**: el mismo pago, con más comisión, sustituye al viejo. En esta cola no hay "último": entra el que más paga por su sitio.
7. **La cajita no abre, y acelerar o esperar.** Volvió la corriente. Rolando escribe que su cajita no abre. La del jugador, tampoco: el PIN está bien, pero **el servidor no contesta**. Nada se ha perdido. Pedrito, por Susurro: *"Por eso la mía no guarda nada."* **Minijuego 5, "Dos botones":** la cajita, **sin guardar**; el jugador escribe la primera palabra de la chapa con los dos botones y las otras once se escriben solas. De vuelta en Naranjita, en la tarjeta de la cajita (quien envía), el pago de prueba tiene un botón **Acelerar**. El jugador elige: acelerar (firmar otra vez en la cajita, con más comisión) o esperar (no hay prisa). Las dos valen. Después decide cómo deja la cajita desde mañana (D2): **sin guardar nada**, y borra lo guardado. Rolando espera. Y piensa en su hijo: ¿y si un día falta? Le escribe **una carta sin las palabras**: que existe la cajita, dónde está la chapa y a quién preguntar. El jugador decide dónde guarda su chapa: **lejos de la cajita**.
8. **Faro lo ordena y cierre.** P3 a P5. *"La cajita se puede romper. La chapa, no se puede enseñar."* Gancho del capítulo 9.

**Duración:** contada paso a paso, **≈ 33 minutos** (sección 4.0; antes de las dos maneras de la cajita eran ≈ 29, y antes de la escena de Balsa, ≈ 27). Es el capítulo más largo. **La duración es solo una referencia** (decisión de la persona, 9 de diciembre de 2026): no hay máximo y no se recorta nada por ella. Las versiones mínimas de los minijuegos son solo un respaldo del motor.

**El mes se hereda** (`salto`). Ninguna cifra de este capítulo depende del mes: no se mueven pesos.

**Regla de ritmo:** la del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); los minijuegos no tienen cronómetro. **Los bloques llegan con el guion** (línea `block`), no con un reloj. Las únicas esperas son de interfaz (≤ 1 s).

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
7. **Sabe que las palabras de una hardware wallet tienen que nacer delante de ti, sin que nadie más las vea, y que también se confía en su programa:** una que te llega con palabras ya escritas o "ya configurada" es de otro; el programa, **libre** (su código es público y cualquiera lo puede leer y revisar), sacado **de la web de quien lo hace** (dirección entera) y **con su sello comprobado**, o armado por uno mismo desde ese código. *Se comprueba:* E2 (Balsa, líneas de Pedrito, decisión D1), minijuego 1 (paso 3), manual.
8. **Hace un respaldo duro y lo guarda bien:** en metal, en orden, con las cuatro primeras letras de cada palabra (bastan: no hay dos palabras de la lista con esas cuatro letras iguales); comprobado; **lejos de la cajita** y en un sitio seco que solo sabe él. **La cajita sola no le sirve a un ladrón normal (con PIN, sin él no abre; sin guardar, no tiene nada dentro); la chapa sola, sí.** *Se comprueba:* minijuego 2, E7, P3, P4.
9. **Deja dicho lo necesario por si falta, sin las palabras:** que existe la wallet, dónde está la chapa y a quién preguntar. *Se comprueba:* E7 (la carta de Rolando).
10. **Prueba antes de confiar:** antes de guardar de verdad, comprueba que puede sacar. *Se comprueba:* minijuego 3.
11. **Sabe que la autocustodia no es solo para quien tiene dinero:** las hardware wallets de tienda cuestan meses o años de un salario cubano (y muchas no llegan a Cuba), pero hay **programas libres** que convierten **una placa barata** en una hardware wallet. *Se comprueba:* E1 (Balsa y la respuesta de Pedrito), E2 (decisión D1), manual.
12. **Conoce los límites de una cajita casera, sin adornos:** para a un ladrón normal, pero **no lleva un chip de seguridad** ni arranque seguro: alguien que la tenga en sus manos, con aparatos y tiempo, podría ponerle un programa trucado, que se quede con las palabras la próxima vez que se las escribas, o sacar las que guarde dentro. Por eso no se presta ni se deja por ahí, se mira que siga siendo la tuya, y si te la quitan, se mueven los sats con la chapa. *Se comprueba:* E2 (Rolando y Pedrito), E7 (Pedrito), P3, P4, manual.
13. **Conoce las dos maneras de usar la cajita y elige con criterio.** **Con PIN** es cómoda (las palabras se quedan dentro, cerradas), pero para abrirla el teléfono tiene que preguntar a un servidor por internet: si no contesta, no abre aunque el PIN esté bien, y tres PIN malos borran lo guardado. **Sin guardar** no depende de nadie ni deja nada dentro si te la quitan, a cambio de escribirle las palabras con dos botones cada vez. En los dos casos, **lo que no se pierde es la chapa**. Lo cómodo depende de alguien más. *Se comprueba:* E2 (las dos maneras), E7 (la cajita no abre, minijuego 5 y D2), manual.

**Fuera del alcance** (solo el manual, o más adelante): **multifirma** para guardar (varias llaves, por ejemplo dos de tres; recuerda la caja de dos llaves de Tomás), **SLIP-39** (repartir la semilla en partes), la **passphrase**, **CPFP** (que quien recibe acelere), **consolidar** pagos pequeños, **montar un nodo propio**, **instalar de verdad el programa en una placa** (hace falta un ordenador; manual), **firmar por QR sin cables** (las placas con cámara cuestan más; manual), comprar una hardware wallet de tienda y comprobar su programa, la **graduación** y la semilla con premio (capítulo 9). **Vender o comprar por la cadena con Mostrón: no** (Mostro solo funciona por Lightning; sección 17.1). **El juego no da precio de bitcoin** ni dice que vaya a subir.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 8 |
|---|---|
| `player` | Respuestas en los chats y pensamientos (`thought: true`). Nunca se dibuja; sus manos, sí, con variante por género (esquema §8.0). |
| `guide` | **Faro**, en Susurro: E1, E5 y E8. |
| `system` | Narración de viñetas, avisos y voces con su nombre delante, sin raya (*"Pedrito: …"*). Con `from`, Pedrito en Susurro y Rolando, Mayra y Yosvany en TeVeoTodus. Con `aside`, Pedrito durante los minijuegos 1 a 3 y Mayra en el 4. |

Sin personajes nuevos en el canon.

**Pedrito** (**guía local**, como en el capítulo 7): el de los paneles solares, el de la mint La Esquina y el taller. Práctico y desconfiado con método: *"No te fíes de mí. Fíate de lo que puedes comprobar."* Armó las dos cajitas con **dos placas de unos 10 dólares**, de las que se venden para cualquier invento, y **un programa libre** que bajó de la web de quien lo hace; comprobó su sello y, al ponerlo, le quitó el Bluetooth y el modo de pruebas (secciones 8.0 y 8.3). **La suya la usa sin guardar nada**, pero deja que el jugador empiece por la manera cómoda y lo descubra solo. Habla de lo barato con orgullo y de los límites sin esconderlos. Habla en viñetas y en `aside`. **En las viñetas solo se ven sus antebrazos por el borde** (regla de los personajes que hablan contigo: camisa de trabajo arremangada, un destornillador pequeño). **Mientras salen las palabras de la cajita y se estampa la chapa, está de espaldas** y habla sin mirar. Avatar `sign-kiko` (id interno del kit; no cambia, como los demás ids internos).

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
| Naranjita | **1.4 → 1.5** (E1, desde Apklisto) | **Enviar › On-chain** activado; la comisión con `sat/vB`; **Acelerar**; **hardware wallet** en modo **solo mirar** y firma por el cable (sección 9). |
| Apklisto | Instalada | E1: la actualización a la 1.5. |
| **Balsa**, el navegador (id `browser`, capítulo 7) | Instalado (capítulo 7) | E1: **la búsqueda** *hardware wallet* y **tres tiendas** con sus precios (sección 9.7). E2: **la web del programa libre** de la cajita (`llavecita.kvola`, nombre por decidir, sección 9.7). E3 a E5: **La Cola** (`lacola.kvola`), un explorador de bloques: la mempool, tu pago y sus confirmaciones (sección 9.6). |
| Susurro | Instalada | Faro (E1, E5, E8) y Pedrito (E1 y E7, cuando la cajita no abre). |
| TeVeoTodus | Instalada | Rolando (E5, E7, E8), *Grupo del barrio* (Mayra convoca el portal, E5). |
| Marañón | 500 sats en fichas | Sin uso; Pedrito y Faro la nombran (el bolsillo). |
| Mostrón | 1.0 | Sin uso. |
| Ajustes | Instalada | Sin uso nuevo. El PIN del teléfono se pide al empezar (`pin_set`). |

**No son apps** (las dibuja el motor):
- **La cajita** (sección 8): un **segundo aparato** que sale junto al teléfono, como el teléfono de pruebas de Pedrito del capítulo 7: una placa con pantallita, dos botones y un puerto USB-C, **unida al teléfono por un cable**. Tiene su propia pantalla de PIN, su menú y su teclado de dos botones. **No tiene cámara.**
- **La chapa** (minijuego 2): una chapa de acero con doce filas numeradas, los punzones y el martillo.
- **El teléfono de pruebas de Pedrito** (minijuego 3), el del capítulo 7.
- **Los cuadernos y los papelitos** del portal (minijuego 4), como en el capítulo 2.

## 4. Flujo completo

```
E0 Pantalla de bloqueo: PIN del teléfono (seis toques)
E1 La mañana: Apklisto → Naranjita 1.5 (Novedades; Enviar › On-chain ya se puede tocar) → Pedrito: "Las cajitas están listas" → Balsa: buscar "hardware wallet" → tres tiendas, de 40 a 320 USD, sin envío a Cuba ("esto es para quien tiene dinero") → Susurro a Pedrito: "La tuya costó más o menos lo que un cartón de huevos" → Faro: P1 (qué guardar dónde)
E2 El taller (IMG-001): dos placas de unos 10 USD; el programa libre → Balsa: la web del programa (dirección entera, placas que sirven, sello, lo que no protege) → D1 (¿por qué fiarte de una placa de 10 dólares?) → los límites (Rolando pregunta, Pedrito no los esconde) → "las palabras nacen delante de ti" → las dos maneras (con PIN o sin guardar; hoy, con PIN) → minijuego 1 "La cajita" (cable, crear, palabras en la pantallita; Pedrito de espaldas, Rolando fuera) → minijuego 2 "La chapa" (cuatro letras, en orden; comprobar 3 palabras) → conectar la cajita a Naranjita por el cable (solo mirar) y ponerle el PIN (el teléfono pregunta al servidor)
E3 Guardar: Naranjita › Enviar › On-chain → pegar la dirección de la cajita → "Ver la cola" (poca) → comisión baja → Resumen: lo pegado, comparado con la pantallita → Pendiente → un bloque → en la cajita. Rolando, después de comer, también con la baja
E4 Probar que se puede sacar: minijuego 3 "La firma" (la trampa de Pedrito; por el cable a la cajita → firmar → por el cable a Naranjita → enviar) → la cola ya se está llenando, pero el jugador no la mira → 1 000 sats a Naranjita, con la baja (2 sat/vB) → Pendiente
E5 La tarde: la cola, llena ("La miré esta mañana, no ahora"); los bloques de la tarde, sin su pago; los dos pagos, Pendientes; Rolando: "¿Otra vez?"; Mayra convoca el portal → Faro: P2
E6 El portal, sin corriente (02-everyones-ledger/IMG-002) → minijuego 4 "La subasta de la mempool" (escribir la página; ofrecer; subir la oferta)
E7 Volvió la corriente → Rolando: su cajita no abre → la tuya tampoco (el servidor no contesta) → Susurro a Pedrito → minijuego 5 "Dos botones" (sin guardar; una palabra) → Acelerar o esperar, desde la tarjeta Cajita (elige el jugador) → D2 (¿cómo la dejas desde mañana?) → borrar lo guardado → la carta de Rolando (IMG-002) → dónde va la chapa
E8 Faro lo ordena (P3, P4, P5) → gancho del capítulo 9 → "Fin del capítulo 8" → portada del capítulo 9 (IMG-005)
```

### 4.0 Duración, contada paso a paso

**Regla** (la de los capítulos 6 y 7): 5 s por mensaje, línea o pensamiento; 6 s por toque o paso en una app; 8 s por decisión con opciones. Rellenar un PIN de seis puntos cuenta como un paso (6 s). Un golpe de punzón es un toque, pero los de una misma palabra se cuentan juntos (4 golpes ≈ 8 s). Los fallos se suman aparte.

| Escena | Pasos (segundos) | Total |
|---|---|---|
| E0 | PIN 6 | **0:06** |
| E1 | Banner de Apklisto 5 · abrir, Actualizar, Abrir 18 · Novedades y Seguir 11 · pensamiento 5 · Pedrito 2 banners 10 · Rolando 1 banner 5 · **Balsa:** pensamiento 5, abrir y buscar 12, mirar las tres tiendas 18, abrir una 6, 3 pensamientos 15 · **Susurro a Pedrito:** jugador 1 mensaje 5, Pedrito 2 mensajes 10 · abrir el chat de Faro 6 · jugador 2 mensajes 10 · Faro y P1 13 · Faro 2 mensajes 10 | **2:44** |
| E2 | Viñeta, 13 líneas 65 · **Balsa:** abrir 6, la dirección entera 6, leer la página 10, el sello 6 · D1 8 · **las dos maneras, 7 líneas 35** · minijuego 1, 3:04 (sección 5) · minijuego 2, 3:20 (sección 6) · conectar por el cable: 5 pasos 30, 3 líneas 15 · **el PIN de la cajita: PIN y repetirlo 12, "preguntando al servidor" 5, Pedrito 1 línea 5** · el turno de Rolando 10 | **9:57** |
| E3 | Pedrito 3 líneas 15 · Pedrito, la prisa y el `sat/vB` 10 · Recibir y Copiar en la tarjeta Cajita 12 · Enviar › On-chain, pegar, importe, "Sale de" 30 · "Ver la cola" y volver 18, 2 pensamientos 10 · elegir comisión 8 (+ alta o normal, sección 4.3) · Resumen: Recibir en la cajita y Coinciden 18, línea 5 · Enviar 6 · Pendiente, pensamiento 5 · `block`, línea 5 · cajita: saldo 6, pensamiento 5 · Rolando 3 líneas 15 | **2:48** |
| E4 | Pedrito 2 líneas 10 · minijuego 3, 3:11 (sección 7) · pensamiento 5 | **3:26** |
| E5 | Banners: Rolando 2, Mayra 1 15 · Naranjita: el pendiente 12, "Ver en La Cola" 12, 3 pensamientos 15 · Rolando, jugador y Rolando 15 · Susurro: jugador 2 mensajes 10, Faro y P2 13, Faro 2 mensajes 10 | **1:42** |
| E6 | Viñeta, 4 líneas 20 · minijuego 4, 3:50 (sección 14) | **4:10** |
| E7 | **La cajita no abre:** Rolando 2 banners 10 · cable y PIN 12, la pantallita 5, 2 pensamientos 10 · Susurro: abrir 6, jugador 1 mensaje 5, Pedrito 4 mensajes 20 · **minijuego 5, 1:07** (sección 7.2) · Naranjita, tarjeta Cajita: Acelerar o Esperar 8 · con Acelerar: comisión 8, el pago por el cable, ida y vuelta 12, firmar 6, Enviar 6 (con Esperar, 2 pensamientos 10) · `block` 5 · **D2 8, Pedrito 2 líneas 10, borrar lo guardado 12, pensamiento 5** · Rolando 3 líneas 15 · carta (IMG-002): viñeta 3 líneas 15, qué pone (elegir 2 de 4) 16, Rolando 2 líneas 10 · dónde va la chapa 8, pensamiento 5 · desenchufar y pensamiento 11 | **4:55** |
| E8 | Susurro: jugador 4 mensajes 20 · Faro y P3 13 · P4 13 · P5 13 · Faro 2 mensajes 10 · Rolando banner 5 · pensamiento 5 · fin y portada 10 | **1:29** |
| **Suma** | | **31:17** |
| Fallos probables (≈ 12 de: D1, D2, comisión alta en E3, palabra en el teléfono, letra mal estampada, comprobar la chapa, firmar la trampa, letra en "Dos botones", papelito por importe, oferta corta, P1–P5) | ≈ 12 × 10 s | **+2:00** |
| **Total realista** | | **≈ 33:15** |

**Es el capítulo más largo** (el 7 era de ≈ 18:15). La escena de Balsa (E1) y la web del programa libre con los límites (E2) suman ≈ 2:10; el cable en vez del QR quita ≈ 0:25; **las dos maneras de la cajita suman ≈ 4:00** (E2 ≈ 0:40, E7 ≈ 2:55, E8 y fallos ≈ 0:25). No se recorta por ello. Si la persona quiere aligerarlo, la sección 17.2 (pregunta 20) y la 17.5 proponen qué partes podrían pasar a la versión corta de cada minijuego o al manual.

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
   - *"Pedrito: Una pantallita, dos botones y aquí entra el cable. Sin internet. El Bluetooth y el modo de pruebas se los quité al ponerle el programa."*
   - *"Pedrito: El cable le da corriente y le lleva el pago para firmar. Las palabras no pasan por él. Nacen aquí dentro y de aquí no salen. Ni al teléfono."*
   - *"Rolando: ¿Y con diez dólares se guarda dinero?"*
   - *"Pedrito: Lo que la hace fortaleza no es la caja. Es el programa. Y ese es libre: el código está publicado entero, cualquiera lo puede leer y mucha gente lo revisa."*
   - *"Pedrito: Pero no te lo creas porque lo digo yo. Búscalo."*
2. **Balsa, la web del programa** (sección 9.7). Pista: *"En Balsa, busca el programa que dice Pedrito."* Búsqueda ya escrita (*programa libre hardware wallet*) → resultado **Llavecita** (nombre propuesto, sección 17.4, decisión 5) → `llavecita.kvola`. *"Pedrito: Antes que nada, la dirección. Entera."* (`await: browser_bar`, como en el capítulo 7). La página: *"Programa libre para hardware wallets."* · **Placas que sirven** (tres dibujos del motor: *"Con pantallita y dos botones · unos 10 USD"*, *"Con pantalla más grande · unos 15 USD"*, *"Con cámara, para firmar por QR · unos 50 USD"*) · **Sello del archivo** (el componente del capítulo 7) · **Lo que no hace** (*"Estas placas no traen un chip de seguridad. Si alguien se la lleva un rato, puede cambiarle el programa. Guárdala como guardas el dinero."*). *"Pedrito: Ese sello es el del archivo que le puse. Lo comparé entero, como tú ayer con Mostrón."* · *"Pedrito: Y mira lo de abajo. Quien lo hace te dice lo que no protege. Eso también da confianza."* Pensamiento: *"Diez dólares. Lo de un cartón de huevos. No es poco, pero no es un año de salario."*
3. **Decisión D1** (Pedrito; sección 10): *"Pedrito: Entonces, ¿por qué te vas a fiar de una placa de diez dólares?"* → opciones (con las de fallo, se vuelve a elegir).
4. **Los límites, sin esconderlos.** `system`:
   - *"Rolando: ¿Y es igual de buena que las de la tienda?"*
   - *"Pedrito: Para un ladrón de guagua, sí. Sin el PIN no le sirve."*
   - *"Pedrito: Pero las caras traen un chip que se defiende si alguien la abre con aparatos. Esta no. Alguien con medios y tiempo podría ponerle un programa trucado o sacarle las palabras."*
   - *"Pedrito: Por eso no se presta y no se deja tirada. Y si te la quitan, no esperes: con las palabras la levantas en otra y mueves los sats."*
   - *"Rolando: O sea, que la de diez dólares sirve. Pero hay que cuidarla."* · *"Pedrito: Como la cartera. Ni más ni menos."*
5. **Las palabras, delante de ti.** `system`:
   - *"Pedrito: Y no te fíes de mí tampoco. Las palabras nacen hoy, delante de ti. Si alguien te da una cajita con las palabras ya puestas, la cajita es suya, no tuya."*
   - *"Pedrito: Ahora, uno por uno. Rolando, espera fuera, que esto no se mira."* · *"Rolando: Voy al portal. Avísame."*
6. **Las dos maneras** (Pedrito, ya a solas con el jugador; `system`):
   - *"Pedrito: Este programa tiene dos maneras de usarla."*
   - *"Pedrito: Una, con PIN. Las palabras se quedan guardadas dentro, cerradas. Para abrirla, tu teléfono le pregunta a un servidor por internet."*
   - *"Pedrito: Y ojo con el PIN. Tres veces mal y se borra lo de dentro. Para eso está la chapa."*
   - *"Pedrito: La otra, sin guardar nada. Cada vez que la usas le escribes las palabras, firma y, al apagarla, lo olvida todo."*
   - *"Pedrito: Hoy la ponemos con PIN, que es la cómoda. La otra te la enseño cuando haga falta."*
   - Pensamiento: *"¿Y él cuál usa?"* · *"Pedrito: La mía no guarda nada. Ya te contaré."*

   > **Por qué así:** el jugador aprende las dos maneras con una frase cada una, empieza por la cómoda y descubre su precio por la noche (E7), sin que nadie le dé la lección antes. Pedrito no esconde cuál usa él.
7. Pensamiento: *"Como las 12 de Naranjita. Pero en una caja que nunca toca internet."* Objetivo: **Prepara tu cajita**.
8. → **Minijuego 1, "La cajita"** (sección 5).
9. → **Minijuego 2, "La chapa"** (sección 6).
10. **Conectar con Naranjita** (sección 9.4). *"Pedrito: Ahora, que tu teléfono la vea. Solo verla."* El cable ya está puesto (la cajita lo usa para la corriente desde el minijuego 1). En Naranjita: **Ajustes** › **Hardware wallet** › **Añadir** → *"Conecta tu hardware wallet con el cable."* (ya conectada: sigue sola) → en la cajita: *"¿Dejar que este teléfono mire tu wallet? Podrá ver, no gastar."* → botón derecho, **Dejar** → en Naranjita: *"¿Cómo la llamas?"* (rellenado: *Cajita*) → **Guardar**. En el inicio de Naranjita aparece una tarjeta nueva: **Cajita · solo mirar · 0 sats**.
11. **El PIN de la cajita.** En la cajita: *"Pon un PIN para guardar tu wallet aquí."* Seis puntos, rellenados con toques en los dos botones, como el PIN del teléfono (capítulo 7), y *"Repítelo."* *"Pedrito: Otro distinto al del teléfono."* En Naranjita, una línea del motor (≤ 1 s): *"Preguntando al servidor de la cajita…"* → en la cajita: *"Guardada con PIN."* `aside`, Pedrito: *"¿Viste? Para el PIN, tu teléfono ha hablado con un servidor. Hoy hay datos."*
12. `aside`, Pedrito: *"Lo que le pasó al teléfono deja mirar, no gastar. Con eso, tu teléfono ve lo que entra y lo que sale."* · *"Pero tampoco se enseña: quien lo tenga ve todo lo que guardas."*
13. Pensamiento: *"Si me roban el teléfono, ven cuánto tengo en la cajita. Pero no pueden sacarlo."*
14. *"Pedrito: Rolando, tu turno."* Pensamiento: *"Ahora me toca a mí esperar fuera."* (Rolando prepara la suya fuera de cuadro.)

### 4.3 E3 — Guardar

1. *"Pedrito: ¿Cuánto vas a guardar?"* · *"Pedrito: Deja en el teléfono lo del día."* · *"Pedrito: Con mucho, se prueba primero con poco. Hoy, con esto, vale."* Objetivo: **Manda tus ahorros a la cajita**.
2. **La dirección.** Naranjita › tarjeta **Cajita** › **Recibir** → **Copiar**: la dirección, con el principio, un grupo del medio y el final destacados (esquema §2.5, ampliado).
3. **Enviar › On-chain** (ya activo): *"Por la cadena, a una dirección."* → **Pegar** (la dirección de la cajita; el motor la destaca igual) → **Importe: 7 000** (autocompletado, §6 del esquema) → **Sale de:** *On-chain · 0* (gris) / *Lightning · 9 293* ✔, con la línea del motor *"El nodo de Naranjita lo manda por la cadena. Tú se lo pagas por Lightning."* (sección 9.2).
4. **La comisión.** Tres opciones con las etiquetas de la cola tranquila (`mempool: calm`, sección 9.2): **Baja · 1 sat/vB · 140 sats** (*"hoy hay poca cola: entra pronto"*), **Normal · 2 sat/vB · 280** (*"entra pronto"*), **Alta · 4 sat/vB · 560** (*"en el próximo bloque"*) y el enlace **Ver la cola**.
   - *"Pedrito: ¿Tienes prisa?"* Pensamiento: *"No. Son ahorros. Pero antes de elegir, miro la cola."*
   - **Ver la cola** → se abre el navegador en **La Cola** (`lacola.kvola`, sección 9.6): *"Hoy hay poca cola. Para entrar en el próximo bloque basta 1 sat/vB."* Pensamiento: *"Lo mismo que dice Naranjita: con poca cola, hasta la baja entra pronto."* · Atrás.
   - **Baja** ✔. Con **Normal** o **Alta**: *"Pedrito: ¿Pagar de más para llegar antes a guardar? Hoy no hay cola."* y se vuelve a elegir (variable `alta_tentado`).
   - `aside`, Pedrito, la primera vez que se ve `sat/vB`: *"Eso es lo que pagas por cada trocito de espacio que ocupa tu pago en el bloque. Mandes 7 000 o mandes un millón, ocupa lo mismo."*
5. **Resumen:** a quién (la dirección pegada, destacada), importe 7 000, comisión 140, total 7 140. *"Pedrito: Esa es la que pegaste. ¿Y si el teléfono la cambió al copiar? Pídesela a la cajita."* En la cajita: **Recibir** → la dirección en la pantallita. El jugador compara **lo pegado** con la pantallita y toca **Coinciden** (con **No coinciden**: *"Mira otra vez: principio, medio y final."*). Pensamiento: *"La misma. La que pegué es la de la cajita."* → **Enviar** → movimiento **Enviado · 7 000 · Pendiente**; el agua del cubo baja.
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
2. **Naranjita** › tarjeta **Cajita**: el pago de prueba, **Pendiente**. En su detalle: *"Comisión: 2 sat/vB"* y **Ver en La Cola** → el navegador: **la cola llena** (sección 9.6): *"Para entrar en el próximo bloque: desde 4 sat/vB."*, **los bloques de la tarde, sin tu pago**, y *"Tu pago: ofrece 2 sat/vB. Delante tiene muchos que ofrecen más."* Pensamientos: *"Esta mañana con 1 entraba. Ahora hacen falta 4."* · *"La miré esta mañana, no ahora. Antes de pagar, se mira la cola de ese momento."* · *"Ya han salido tres bloques, y ninguno me llevó. Los que pagan más le pasan por delante."*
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
2. Plano "teléfono + cajita". El jugador conecta el cable → PIN de la cajita (seis toques) → en Naranjita, *"Preguntando al servidor de la cajita…"* → en la cajita: *"No se pudo abrir. El servidor no contesta. No se gastó ningún intento."* Pensamientos: *"El PIN está bien. Y no abre."* · *"¿Y lo que hay dentro?"*
3. **Susurro**, jugador a Pedrito: *"Pedrito, la cajita no abre. El PIN está bien. A Rolando le pasa igual."* · Pedrito:
   - *"No es la cajita. Es el servidor, que esta noche no contesta. Puede estar caído, o que desde aquí no lo dejen pasar."*
   - *"No perdiste nada. Lo de dentro sigue ahí, y tus palabras están en la chapa."*
   - *"Por eso la mía no guarda nada. Ajustes, Sin guardar. Le escribes las palabras con los botones, firma y, al apagarla, se le olvidan."*
   - *"Coge la chapa. La primera vez se tarda."*
4. → **Minijuego 5, "Dos botones"** (sección 7.2). Al terminar, la cajita: *"Wallet lista · sin guardar"*, y Naranjita la reconoce: *"Es tu Cajita."* Pensamiento: *"Sin servidor y sin PIN. Solo la chapa y yo."*

**Acelerar o esperar:**

5. **Naranjita** (21:40, 40 %) › tarjeta **Cajita** (quien envía): el pago de prueba, **Pendiente**. En su detalle, el botón **Acelerar** (sección 9.3). En la parte de On-chain de Naranjita (quien recibe), el mismo pago sale como *"Recibiendo 1 000 · Pendiente"*, **sin** Acelerar. Pensamiento: *"Como en el portal: el mismo pago, con más comisión."* Decisión:
   - **Acelerar** → las opciones de la cola llena, solo las mayores que la que tiene: **Normal · 4 sat/vB · 560** ✔ y **Alta · 8 sat/vB · 1 120** (con Alta: pensamiento *"¿El doble, para mandarme 1 000 a mí? Con 4 entra."* y se vuelve a elegir). La **Baja** (2, la que ya tiene) no sale. → *"Firmar con la cajita"* (sin PIN: la cajita ya tiene las palabras desde el minijuego 5) → el pago pasa por el cable → la cajita enseña *"Sustituye a un pago pendiente. Envías 1 000. Comisión: 560. Vuelve a esta cajita: 5 440 sats."* → **Firmar** → la firma vuelve por el cable → **Enviar**. Línea `block: 1`: entra. Pensamiento: *"Firmado otra vez. Y la llave sin salir de la cajita."* (`acelero: 1`)
   - **Esperar** → pensamientos: *"No tengo prisa. Es mío y va a mi teléfono."* · *"Cuando baje la cola, entra."* Más tarde, líneas `mempool: calm` y `block: 1` con `system`: *"Pasadas las once de la noche, la cola baja. Entra."* (`acelero: 0`)
   - Las dos valen. No hay pensamiento que corrija ninguna. Con **Esperar**, un pensamiento más: *"Por lo menos ya sé que abre sin el servidor."*

**Cómo la dejas desde mañana:**

6. Pensamiento: *"¿Y mañana? ¿La vuelvo a guardar con PIN?"* → **Decisión D2** (sección 10): **Sin guardar nada: cada vez, con la chapa y los dos botones** ✔ · **Con PIN, que es más cómodo** (se vuelve a elegir, con el pensamiento de la sección 10).
7. Con la buena, Pedrito por Susurro: *"Eso. Más lenta, pero no le pides permiso a nadie. Y si te la quitan, está vacía."* · *"Lo único, no la dejes por ahí. Si alguien le cambia el programa, la próxima vez que le escribas las palabras se las lleva."*
8. **Borrar lo guardado.** En la cajita: **Ajustes** › **Borrar la cajita** → *"Se borran las palabras de esta cajita. Sin la copia, no se pueden recuperar."* → **Borrar** → la cajita se reinicia → *"No hay nada guardado."* Pensamiento: *"Ahora solo las tiene la chapa."* (Variable `cajita_modo: temporal`, que se hereda al capítulo 9.)

**La carta y la chapa:**

9. Banner de Rolando: *"El mío no lo toco. Que entre cuando quiera."* · *"Oye, {nombre}, ¿y si un día me pasa algo? Mi hijo no sabe nada de esto."*
10. **Viñeta IMG-002**: la mano de Rolando escribiendo una carta junto a su taza, a la luz de la lámpara. `system`: *"Rolando: Le voy a dejar una carta, cerrada."* · *"Rolando: ¿Qué le pongo?"*
11. **Qué pone la carta** (elegir al menos dos; decisión con varias opciones válidas): **Que hay una cajita con sats, y para qué sirve** ✔ · **Dónde está la chapa** ✔ · **Que pregunte a Pedrito cómo se usa** ✔ · **Las 12 palabras, por si acaso** → pensamiento: *"Entonces la carta es otra chapa. Y una carta se abre."* y no se marca. Con dos o más buenas: *"Rolando: Que exista y dónde buscar. Las palabras, no."* · *"Rolando: Y la carta, en casa de mi hermana. La chapa, en otro sitio."*
12. **Tu chapa.** Pensamiento: *"¿Y la mía, dónde?"* Opciones: **En la misma bolsa que la cajita** → pensamiento: *"Si se llevan una, se llevan las dos. Y la chapa sola ya vale."* y se vuelve a elegir · **Lejos de la cajita, en un sitio seco que solo sepa yo** ✔ · **En casa de Rolando, que es de confianza** → pensamiento: *"Cada sitio más es otra puerta. Y Rolando ya tiene bastante con la suya."* y se vuelve a elegir. Con la buena: *"En una bolsa de nailon, que no la toque la humedad. La saco cuando tenga que firmar. Y la cajita, en otro sitio."*
13. **Desenchufar.** El jugador quita el cable: la pantallita se apaga. Pensamiento: *"Apagada. Y dentro, nada."*

> **Por qué así:** el fallo llega en el peor momento posible para la cajita y sin culpa del jugador, que tiene el PIN bien y datos en el teléfono: lo que falta es **otro**, el servidor. Así la lección no se confunde con "sin internet no se puede pagar". Nada se pierde y nadie se asusta de más: la cajita lo dice (*"No se gastó ningún intento."*) y Pedrito también. La manera sin guardar se aprende **porque hace falta**, con una sola palabra a mano.

### 4.8 E8 — Faro lo ordena y cierre

Susurro (23:30, 33 %). El jugador escribe primero:
- *"Ya tengo cajita. Las palabras nacieron dentro y las estampé en una chapa de acero."*
- *"Mandé mis ahorros por la cadena, con la baja: había poca cola. Y saqué una prueba firmando en la cajita, sin volver a mirar la cola."*
- `acelero: 1`: *"La prueba se quedó atascada y la aceleré."* / `acelero: 0`: *"La prueba se quedó atascada. Esperé y entró."*
- *"Y esta noche la cajita no abría con el PIN, porque un servidor no contestaba. Ahora no guarda nada: le escribo las palabras cuando la uso."*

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
| E7, tras Rolando | Mira si abre tu cajita |
| E7, tras Pedrito | Usa la cajita sin guardar |
| E7, al abrir Naranjita | Decide qué haces con tu pago atascado |
| E8, tras el último pensamiento | (se oculta) |

### 4.10 Pistas fuera de los minijuegos

| Dónde | Acción | Pista |
|---|---|---|
| E1 | Actualizar | *"Toca el aviso de Apklisto y Actualizar."* |
| E1 | Buscar | *"Abre Balsa y busca hardware wallet."* |
| E2 | La web del programa | *"En Balsa, busca el programa que dice Pedrito. Mira la dirección entera."* |
| E2 | Conectar | *"En Naranjita, Ajustes, Hardware wallet, Añadir. En la cajita, Dejar."* |
| E3 | Copiar la dirección | *"En la tarjeta Cajita: Recibir y Copiar."* |
| E3 | Enviar | *"En Naranjita: Enviar, On-chain, y pega la dirección de la cajita."* |
| E3 | La cola | *"Toca Ver la cola antes de elegir."* |
| E3 | Comparar | *"En la cajita: Recibir. Compara lo que pegaste con la pantallita."* |
| E5 | Ver el pendiente | *"Abre la tarjeta Cajita, el pago pendiente, y toca Ver en La Cola."* |
| E7 | Abrir la cajita | *"Conecta el cable y pon el PIN de la cajita."* |
| E7 | Sin guardar | *"En la cajita: Ajustes, Sin guardar."* |
| E7 | Acelerar | *"En la tarjeta Cajita, el pago pendiente: Acelerar o Esperar."* |
| E7 | Borrar lo guardado | *"En la cajita: Ajustes, Borrar la cajita."* |

## 5. Minijuego 1: "La cajita"

**Qué enseña:** que una hardware wallet **crea sus propias palabras dentro**, delante de ti y **de nadie más**, y que **nunca las enseña al teléfono**; y que las palabras **se comprueban antes de seguir**. Es la primera mitad del minijuego del currículo: *"Firmar con una hardware wallet en el Simulador"*.

**Plano "teléfono + cajita":** el teléfono del jugador se encoge a un lado y **la cajita** (sección 8) ocupa el otro, como "Tu hoja" del capítulo 3. Pedrito habla en `aside`.

### 5.1 Pasos

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | Encender | La placa no lleva batería: se enciende al darle corriente. *"Pedrito: El cable, a tu teléfono."* El jugador arrastra el cable del banco al teléfono (o toca **Conectar el cable**). La pantallita: un destello naranja tenue y el menú **Crear una wallet nueva** · **Recuperar una wallet**. *"Pedrito: Nueva. Que nazca aquí."* (Con **Recuperar**: *"Pedrito: ¿Recuperar qué? Esta todavía no tiene nada. Nueva."*) | 0:22 |
| 2 | (El PIN) | Ya no va aquí: se pone al conectar con Naranjita (E2, paso 11), porque para ponerlo el teléfono tiene que preguntar al servidor. | — |
| 3 | Aviso | La pantallita: *"Vas a ver 12 palabras. Son tu wallet. Escríbelas lejos de cámaras y de gente."* · **Seguir**. *"Pedrito: Las ves aquí. No en el teléfono. Y el teléfono, boca abajo."* El teléfono del jugador se pone **boca abajo** (el motor lo atenúa). *"Pedrito: Y yo me doy la vuelta. Tus palabras no las ve nadie. Ni yo."* Pensamiento: *"Rolando, fuera. Pedrito, de espaldas. Solo yo."* | 0:26 |
| 4 | **Las palabras** | Una palabra por pantalla, con su número (*"3 de 12"*); botón derecho, siguiente. Las genera el motor (sección 8.3). No se escriben aquí: se estampan en el minijuego 2. Si el jugador intenta tocar el teléfono: pensamiento *"¿Una foto? No. Ni una foto ni una nota."* (`foto_tentado`) | 1:00 |
| 5 | Antes de estampar | *"Pedrito: Ahora no las apuntes en papel. Van directas a la chapa."* (Ver la sección 6: la comprobación se hace con la chapa ya estampada.) | 0:05 |
| — | → minijuego 2 | | |
| 6 | Comprobar | Tras la chapa: la cajita pide **tres posiciones al azar**; el jugador escribe las letras de la chapa en una rueda de letras (en un aparato real, con los botones; en el juego, tocando la pantallita). **Al llegar a la cuarta letra, la cajita completa la palabra** sola; para una palabra **de tres letras**, el jugador toca **Listo** (con tres letras no basta para completar: *act* puede ser *act* o *action*). *"Pedrito: ¿Ves? Con cuatro letras, la reconoce."* (lo dice de espaldas, sin mirar). Si no coincide: *"Esa no es la palabra 7. Mira la chapa."* | 1:00 |
| 7 | Lista | *"Wallet lista."* El menú: **Recibir** · **Conectar** · **Firmar** · **Ajustes**. | 0:11 |
| | | **Total** (sin la chapa) | **3:04** |

- **Versión mínima** (respaldo del motor): pasos 1, 4 y 7; la comprobación, de una sola palabra.
- **Pistas:** *"Mantén el botón derecho para encenderla."* · *"Crea una nueva: que las palabras nazcan aquí."* · *"Las palabras, en la pantallita. No en el teléfono."* · *"Escribe las cuatro primeras letras que tienes en la chapa."*

## 6. Minijuego 2: "La chapa"

**Qué enseña:** que el papel se moja, se quema y se pudre, y que **el metal aguanta**; que bastan **las cuatro primeras letras** de cada palabra (en la lista no hay dos palabras con esas cuatro letras iguales; las de tres letras, enteras); que van **en orden y numeradas**; que en metal **no se borra**, así que se mira antes de golpear; que **nadie más la ve mientras se hace**; y que la chapa **es** la wallet: quien la tenga, la tiene.

**Plano "escena":** fondo **IMG-003** (las manos del jugador con el punzón y el martillo sobre una chapa en blanco, en variante por género; sección 13). El motor dibuja encima **la chapa** con doce filas numeradas y, al lado, **la pantallita de la cajita** con la palabra que toca. **La chapa la sujeta un tornillo de banco.** Pedrito está **de espaldas** y habla en `aside` sin mirar.

### 6.1 Cómo se juega

1. *"Pedrito: El papel se moja, se quema y se lo comen las cucarachas. El acero, no."* · *"Pedrito: Y no hace falta la palabra entera. Con las cuatro primeras letras basta: en la lista no hay dos con esas cuatro letras iguales. Las de tres letras, enteras."* · *"Pedrito: La chapa está en el tornillo. Yo sigo de espaldas."*
2. La cajita enseña la palabra **1**. Debajo de la chapa, **la caja de punzones**: las letras de la A a la Z (en orden, sin la Ñ: la lista es inglesa). El jugador toca la letra; un golpe (sonido corto) la estampa en la fila 1. Cuatro golpes, y la cajita pasa a la palabra 2. Las palabras de **tres letras** van enteras (tres golpes).
3. **Una letra equivocada:** el motor **no deja golpear** la letra que no toca; el punzón tiembla y sale el pensamiento *"Quieto. Mira antes de golpear: en el acero no se borra."* (cuenta como fallo; `golpe_tentado`). Pedrito no lo ve: está de espaldas. Así la chapa siempre sale bien y nadie se queda con una chapa estropeada.
4. Si sale una palabra de tres letras, pensamiento: *"Esta tiene tres. Entera."* En la quinta, Pedrito, sin mirar: *"Pedrito: El número de cada fila va delante, ¿no? Sin orden, no sirve."*
5. Al terminar las doce: la chapa completa, en grande. *"Pedrito: Ahora, la prueba."* → vuelve a la cajita (minijuego 1, paso 6).
6. Después de la comprobación: *"Pedrito: Esta chapa es tu wallet. La cajita la puedes perder. Esto, no lo puede ver nadie."*

**Tiempo:** entrada 0:20 · doce palabras × 4 golpes (≈ 8 s por palabra, más la lectura) ≈ 2:30 · cierre 0:30 → **≈ 3:20**.

- **Versión mínima** (respaldo del motor): el jugador estampa las palabras 1 a 3; las demás se estampan con una animación rápida, sin texto de Pedrito (él no puede verlas).
- **Pistas:** *"Toca la primera letra de la palabra que enseña la cajita."* · *"Cuatro letras por palabra. Las de tres, enteras."*
- **Seguridad del motor:** la pantalla de la chapa y la de las palabras se protegen contra capturas (`FLAG_SECURE`), como en el capítulo 3; la chapa estampada **no se guarda como imagen** y no sale en "Mis notas" ni en ningún otro sitio después del minijuego.

> **Exactitud:** la lista BIP-39 en inglés está hecha para que **las cuatro primeras letras identifiquen cada palabra** sin dudas; algunas palabras tienen solo tres letras. Las placas de metal para semillas existen y muchas usan justo eso, cuatro letras por palabra. El acero inoxidable aguanta un incendio de casa mucho mejor que el aluminio, que se funde antes (comprobado en la revisión); el manual lo dice sin cifras. Estampar con punzones es un método real y barato.

## 7. Minijuego 3: "La firma"

**Qué enseña:** cómo se gasta desde una hardware wallet sin que la llave salga nunca: **el teléfono prepara el pago sin firmar**, se lo pasa a la cajita **por el cable**, **la cajita enseña en su pantallita a dónde va, cuánto y la comisión**, se firma **con el botón**, y la firma vuelve al teléfono **por el mismo cable**, que lo envía. Por el cable solo pasan el pago sin firmar y la firma; la llave, nunca. Y por qué eso protege: **el teléfono puede mentir; la pantallita, no**. Es la segunda mitad del minijuego del currículo.

**Plano "teléfono + cajita"**, como el minijuego 1. Al principio, **el teléfono de pruebas de Pedrito** (el del capítulo 7) ocupa el lugar del del jugador.

### 7.1 Pasos

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | **La trampa** | *"Pedrito: Antes, mira esto. En mi teléfono de pruebas sigue la copia de Mostrón de ayer. Y esta es mi cajita de pruebas."* · *"Pedrito: Te mando 500 a tu Naranjita. Mándame tu dirección por Susurro."* El jugador la copia él mismo (Naranjita › Recibir › On-chain › **Copiar**) y se la manda a Pedrito por Susurro; la dirección se queda a la vista en su chat. En el teléfono de pruebas, Pedrito la copia del chat, la pega y prepara el pago; **su** cajita de pruebas, conectada por su cable, lo recibe y enseña: *"Envías 500 sats a: bcrt1q…"* con una dirección **casi igual: los primeros grupos coinciden, los últimos no**. | 0:35 |
| 2 | ¿Firmas? | *"Pedrito: Tú decides. ¿Le doy?"* Opciones: **Firmar** → *"Pedrito: Mira el final. Compáralo con la que mandaste."* y se vuelve a elegir (`trampa_tentado`) · **Rechazar** ✔. Al rechazar, el motor pone las dos direcciones una encima de otra y resalta los grupos distintos (como "Comparar" del capítulo 7). | 0:20 |
| 3 | Por qué | *"Pedrito: La copia de ayer hace eso: cuando copias una dirección, la cambia por la suya."* · *"Pedrito: El teléfono te puede enseñar lo que quiera. La cajita te enseña lo que vas a firmar de verdad."* · *"Pedrito: Por eso se mira aquí. Siempre. Principio, medio y final. O entera."* | 0:15 |
| 4 | Preparar | Ahora, con el teléfono del jugador. El jugador copia él mismo su dirección: Naranjita › **Recibir** › **On-chain** › **Copiar** (la siguiente, sin usar). Después, tarjeta **Cajita** › **Enviar** → **Pegar** → **Importe: 1 000** → **Comisión** (la cola ya se llena, pero aquí no se mira): **Baja · 2 sat/vB · 280 · puede tardar horas** ✔ (*"Pedrito: Para probar, sin prisa."*; con Normal o Alta: *"Pedrito: ¿Prisa por mandarte a ti mismo?"* y se vuelve a elegir) → **Resumen** → botón **Firmar con la cajita**. | 0:50 |
| 5 | Por el cable | Naranjita: *"Mira tu hardware wallet."* (el cable ya está puesto). En la cajita: PIN de la cajita (seis toques); en Naranjita, *"Preguntando al servidor de la cajita…"* (≤ 1 s) → *"Pago nuevo para revisar."* | 0:18 |
| 6 | **Lo que enseña la cajita** | *"Envías 1 000 sats a: bcrt1q…"* (la dirección entera, en grupos) · *"Comisión: 280 sats"* · *"Vuelve a esta cajita: 5 720 sats"*. *"Pedrito: ¿Es tu dirección?"* El jugador compara el principio, un grupo del medio y el final con su Naranjita (Recibir) y toca **Coinciden**. *"Pedrito: Y eso de abajo es el cambio: lo que sobra vuelve a la cajita, a otra dirección suya."* | 0:30 |
| 7 | Firmar | Botón derecho: **Firmar**. La cajita: *"Firmado."* | 0:08 |
| 8 | De vuelta | Naranjita: *"Firma recibida."* → **Enviar**. *"Enviado · Pendiente."* | 0:10 |
| 9 | Fin | *"Pedrito: La llave no salió de la cajita. Salió una firma, y una firma solo sirve para ese pago."* | 0:05 |
| | | **Total** | **3:11** |

- **Versión mínima** (respaldo del motor): pasos 4 a 9, sin la trampa.
- **Pistas:** *"Compara la dirección con la que mandaste: principio, medio y final."* · *"En Naranjita: la tarjeta Cajita, Enviar."* · *"Mira la pantallita de la cajita y firma con el botón derecho."* · *"En Naranjita, Enviar."*
- **La trampa no hace perder nada:** es la cajita de pruebas de Pedrito, con su propia wallet, y el pago nunca se firma. Ni el teléfono de pruebas ni la cajita de pruebas ven la wallet del jugador.

> **Exactitud:** el pago sin firmar es una **PSBT** (BIP-174, *Partially Signed Bitcoin Transaction*); el manual la nombra una vez. Aquí va **por el cable USB**, como en las placas sin cámara (sección 8.0). Pasarla por QR, sin cables, es lo que se llama **air-gapped**: hace falta una cámara en el aparato, y esas placas cuestan más; las hardware wallets con cámara suelen usar QR animados (formato UR) cuando el pago no cabe en uno (comprobado en la revisión). Con cable, el teléfono y la cajita hablan directamente: la protección sigue siendo **mirar la pantallita antes de firmar**, pero se le abre una puerta más al aparato (manual). La cajita enseña las salidas y la comisión porque **firma justo eso**; el **cambio** vuelve a una dirección de la propia cajita, y una buena hardware wallet comprueba que de verdad es suya. El malware que **cambia direcciones en el portapapeles** existe y es común. Una hardware wallet no sabe a dónde *querías* mandar: por eso se compara su pantalla con la dirección que te dio quien cobra.

### 7.2 Minijuego 5: "Dos botones" (E7)

**Qué enseña:** que la cajita **se puede usar sin guardar nada**: se le escriben las palabras de la chapa, firma y al apagarse lo olvida; que no necesita PIN, ni servidor, ni internet; y cuál es su precio, **escribir con dos botones**. El teclado ayuda: **solo enciende las letras que pueden seguir** y, cuando quedan pocas palabras posibles, **las enseña en una lista** para elegir.

**Plano "teléfono + cajita"**, con **la chapa** al lado (la dibuja el motor con las 12 filas del minijuego 2, con `FLAG_SECURE`). Nadie habla: el jugador está solo en casa.

| # | Paso | Qué pasa | Tiempo |
|---|---|---|---|
| 1 | Sin guardar | En la cajita (cerrada): **Ajustes** › **Sin guardar** → *"Esta wallet se olvida al apagar."* → **Seguir** → *"Escribe tus 12 palabras."* | 0:17 |
| 2 | **La palabra 1** | *"Palabra 1 de 12"*. Debajo, una fila de letras: **botón izquierdo**, la siguiente letra; **botón derecho**, elegirla. Las letras que no pueden seguir salen apagadas y el cursor se las salta. Cuando quedan diez palabras posibles o menos, la cajita las enseña en una lista y el jugador elige la de su chapa con los mismos dos botones. Si elige otra: *"Esa no es la de la fila 1. Mira la chapa."* (no se avanza). | 0:30 |
| 3 | Las otras once | Pensamiento: *"Once más, igual. Despacio."* Las palabras 2 a 12 se escriben solas, rápido, en la pantallita (≈ 4 s, sin texto del motor encima). | 0:09 |
| 4 | Lista | La cajita: *"Wallet lista · sin guardar"*. Naranjita: *"Es tu Cajita."* (la misma llave pública que la tarjeta). Pensamiento: *"Doce así es un buen rato. Pero no le pido permiso a nadie."* | 0:11 |
| | | **Total** | **1:07** |

- **Versión mínima** (respaldo del motor): solo los pasos 1, 3 y 4.
- **Pistas:** *"En la cajita: Ajustes, Sin guardar."* · *"Botón izquierdo para moverte, derecho para elegir."* · *"Busca en la lista la palabra de la fila 1 de tu chapa."*
- **Seguridad del motor:** como en los minijuegos 1 y 2, `FLAG_SECURE` en la chapa y en el teclado; nada se guarda como imagen. Lo que se escribe en la cajita sin guardar **no se guarda en ningún sitio** del motor más allá de la semilla que ya tiene (sección 8.3).
- **Si las palabras no coinciden** (no puede pasar en el juego: la palabra 1 se frena y las demás las escribe el motor): en la vida real, otra palabra daría otra wallet, con otra llave pública, y la app no la reconocería. El manual lo dice.

> **Exactitud** (programa de Jade, comprobado en su código): con una wallet guardada y cerrada, el menú **Opciones** (en el juego, **Ajustes**) ofrece la manera sin guardar (*Temporary Signer*) **sin pedir el PIN** y sin servidor; las claves se calculan solo en la memoria y se olvidan al apagar. El teclado de palabras **solo activa las letras posibles** de la lista BIP-39 y, con diez candidatas o menos, las enseña en una lista. En una placa sin cámara, las palabras se escriben así; las que tienen cámara pueden leerlas de un QR. Escribir las 12 con dos botones lleva, según una estimación, **de 10 a 20 minutos** (`# REVISAR`: estimación sin confirmar; ni la historia ni el manual dan la cifra hasta comprobarla).

## 8. La cajita (motor)

### 8.0 La cajita en la vida real (comprobado el 10 de diciembre de 2026)

Esto es la base de la historia, del manual y de los límites. **En la historia no sale ningún nombre real**: ni de la placa, ni del programa, ni de las tiendas. Fuentes al final.

- **El programa.** **Blockstream Jade** es una hardware wallet cuyo programa es **libre** (licencia **MIT**, código en GitHub). Su repositorio trae una **guía "hazlo tú mismo"** (carpeta `diy/`) para instalarlo en placas ESP32 de uso general. La propia guía avisa: **no** instalar el programa casero en un Jade oficial ni el oficial en una placa casera.
- **Las placas que sirven** (según esa guía, con su precio aproximado):
  - **LilyGO T-Display** (ESP32): **unos 10 USD**, pantallita de 1,14", **dos botones** (los dos a la vez para elegir), sin batería (tiene conector), **sin carcasa** de serie y **sin cámara**. Se conecta por USB-C con los mismos identificadores USB que el Jade de tienda, así que las apps la reconocen. Es la de la portada del capítulo (`07-the-hook/IMG-002`). Otra guía de la comunidad da **8 a 11 USD**.
  - **LilyGO T-Display S3**: unos 15 USD, también sin cámara (las apps pueden no reconocerla por USB sin ajustes).
  - **Con cámara** (para firmar por QR): LilyGO **T-Display S3 Pro Camera**, unos 50 USD; LilyGO T-Camera Plus, 30 a 50 USD con soldadura; montajes con ESP32-CAM o ESP32-S3 con cámara aparte, de 10 a 25 USD con cables y algo de maña. M5Stack y Waveshare tienen otras, de 16 a 60 USD.
  - `# REVISAR`: el precio de hoy de cada placa en la tienda de LilyGO (la web no se pudo leer; las cifras son las de la guía de Jade) y si se consiguen en Cuba.
- **Cómo se instala.** Hace falta **un ordenador** y el cable USB: se compila el programa con las herramientas de Espressif (ESP-IDF) o con la imagen de Docker de Blockstream, o con **guiones de la comunidad** que lo hacen casi solos (por ejemplo, `epiccurious/jade-diy`, para Linux, macOS y ChromeOS). **No encontré un instalador web oficial** para las placas caseras (`# REVISAR`; si existe uno de la comunidad, instalar un archivo ya hecho por otro obliga a comprobar su sello, como en el capítulo 7). Compilarlo uno mismo desde el código oficial es, en sí, una forma de comprobarlo. El firmware oficial de los Jade de tienda es **reproducible** (cualquiera puede rehacerlo y comparar), pero eso es para los aparatos de Blockstream, no para las placas.
- **Lo que trae de serie la versión casera** (archivo de configuración de la T-Display): **Bluetooth encendido** y **modo de depuración**. La guía explica cómo **quitar el Bluetooth** (y toda radio), quitar la depuración y activar el **arranque seguro con cifrado de la memoria** (*secure boot*), que imita lo de un Jade de tienda pero **no tiene vuelta atrás** y obliga a guardar una llave propia para firmar las actualizaciones. El archivo de configuración de la T-Display trae `CONFIG_DEBUG_MODE=y`. **Pedrito compiló el programa sin Bluetooth y sin el modo de depuración** (lo dice en E2: *"el Bluetooth y el modo de pruebas"*) y **no activó el arranque seguro** (decidido el 10 de diciembre de 2026): es uno de los límites que se dicen en la historia (sección 4.2) y el manual explica cómo se activa y por qué no tiene vuelta atrás.
- **Las dos maneras del programa** (código de Jade, *commit* `661fa0f` del 7 de diciembre de 2026, y su ayuda oficial; base de E2, E7 y el minijuego 5):
  - **Con PIN (semilla guardada).** Jade **no lleva chip de seguridad**. Guarda la semilla **cifrada** con una llave que sale del PIN, de un secreto del aparato y de **un servidor remoto**, el *Blind Oracle* ("oráculo ciego"), que no ve ni el PIN ni la wallet (`main/process/pinclient.c`; servidor `j8d.io` y una dirección `.onion`). La placa no tiene internet: **la consulta la hace la app** del teléfono o del ordenador. **Si el servidor no contesta, no se abre**, y ese intento **no cuenta** como PIN fallido. **Tres PIN fallidos borran la semilla cifrada.** Poner el PIN la primera vez también pasa por el servidor (`# REVISAR` en `main/process/auth_user.c` antes de publicar el manual). El PIN por QR existe, pero necesita cámara. Se puede poner **un oráculo propio** (guion `set_jade_pinserver.py` y guía oficial), pero tiene que estar encendido y al alcance cada vez que se abre la cajita.
  - **Sin guardar (*Temporary Signer*).** Desde el menú **Opciones** (también con una wallet guardada y cerrada, `main/ui/dashboard.c`, menú de la cajita cerrada) se escriben las palabras; las claves se calculan **solo en la memoria** (`main/process/mnemonic.c`, `main/keychain.c`), **se salta el PIN** (`main/process/auth_user.c`), **no habla con el servidor** y todo se olvida al apagar. En la T-Display, sin cámara, las palabras se escriben con los dos botones, con un teclado que solo activa las letras posibles y propone las palabras candidatas (`main/ui/mnemonic.c`).
  - **Borrar lo guardado.** Con la cajita cerrada, **Opciones › Dispositivo › Restablecer** (*Factory Reset*) lo borra todo sin pedir el PIN, después de escribir un número al azar que enseña la pantalla, y reinicia la placa, así que también se olvida lo escrito sin guardar (`main/process/dashboard.c`). En el juego es un solo paso, **Ajustes › Borrar la cajita** (sección 12, lo que el juego simplificó).
  - `# REVISAR`: que Green (la app de Blockstream) funcione con la T-Display por USB-C con OTG en Android y que firme sin sincronizar; el juego no lo necesita, pero el manual lo menciona.
- **Límites honestos frente a una de tienda:** sin chip de seguridad y, si no se activa el arranque seguro, **quien la tenga en sus manos un rato puede cambiarle el programa** por uno que robe (el ataque de "la criada malvada"; sin guardar, el programa trucado se llevaría las palabras la próxima vez que se escriban) o **cambiarte la placa por otra igual**; hay ataques físicos publicados incluso contra el Jade de tienda (una guía de la comunidad enlaza uno, de la empresa Ledger). Por eso: **controlar quién la toca**, guardarla, y si se pierde, mover los sats con la chapa. A cambio, tiene una ventaja: **quien vende la placa no sabe que es para Bitcoin** (no hay lista de compradores de hardware wallets que robar).
- **Otros programas libres en placas baratas:** **SeedSigner** (en una Raspberry Pi Zero con cámara y pantalla; "menos de 50 USD" según su web; no guarda la semilla y firma por QR) y **Krux** (en placas Kendryte K210, no ESP32). En ESP32 hay otros proyectos pequeños (por ejemplo, el *Bowser* de LNbits, **archivado desde 2022**) que **no** conviene recomendar.
- **Precios de las de tienda** (webs oficiales, 10 de diciembre de 2026, en USD, sin envío): Blockstream Jade **Core 99** y **Plus 149** (con rebaja, 78 y 118); el Jade clásico, 67; Trezor **Safe 3, 39**, **Safe 5, 79**, **Safe 7, 179** (pueden ser precios de rebaja); Coldcard **Mk5, 219** (antes 269) y **Q, 319** (antes 369). `# REVISAR` qué tiendas envían a Cuba (lo normal es que no) y los precios antes de publicar el manual.
- **Qué es eso para un salario cubano:** con el salario del juego (7 074 CUP) y la tasa de cada mes (515, 590 o 730 CUP por dólar), el salario vale de **9,69 a 13,73 USD**. La placa de 10 USD cuesta **de 0,7 a 1 salario**; una de 40 USD, de 3 a 4 salarios; una de 150 USD, de 11 a 15; una de 320 USD, de 23 a 33 (sección 11.2).
- **Fuentes:** `github.com/Blockstream/Jade` (README, `diy/README.md`, `REPRODUCIBLE.md`, `CHANGELOG.md` con la versión 1.0.42 del 25 de noviembre de 2026, `configs/sdkconfig_display_ttgo_tdisplay.defaults`, `main/process/pinclient.c`, `main/process/auth_user.c`, `main/process/mnemonic.c`, `main/process/dashboard.c`, `main/keychain.c`, `main/ui/dashboard.c`, `main/ui/mnemonic.c`, *commit* `661fa0f`); `help.blockstream.com/blockstream-jade/add-more-security-functionality/use-cases-for-temporary-signer` y `…/set-up-a-personal-blind-oracle`; `blockstream.com/jade` (precios y preguntas sobre el oráculo y el chip de seguridad); `store.blockstream.com`; `trezor.io` (datos de producto de Safe 3, 5 y 7); `store.coinkite.com`; `github.com/epiccurious/jade-diy`; `seedsigner.com`; `github.com/selfcustody/krux`; `github.com/arcbtc/bowser-bitcoin-hardware-wallet` (archivado).

### 8.1 Cómo se ve

**Como en la portada del capítulo** (`07-the-hook/IMG-002`, ya aceptada): **una placa desnuda**, sin carcasa, hecha para inventos, que no lleva marca a la vista: la placa oscura con sus contactos dorados por los bordes, **pantallita a color** alargada (dibujada por el motor, fondo oscuro, letra clara; el único color de acento es el **naranja**, porque es Bitcoin), **dos botones** pequeños a los lados del **puerto USB-C** (izquierdo: atrás o rechazar; derecho: seguir o firmar) y **un cable** corto que va al teléfono. **Sin cámara.** La pieza del kit es IMG-004 (sección 13). El motor dibuja la pantalla dentro y el cable entre la placa y el teléfono.

### 8.2 Pantallas

1. **Encendido:** destello naranja tenue (con animaciones reducidas, sin destello).
2. **PIN** (solo con la manera con PIN): seis puntos, como el del teléfono (capítulo 7): se rellenan con toques, **sin cifras**. El motor no guarda ningún PIN; solo que la cajita lo tiene. Se pide al encenderla y antes de firmar. Tras el PIN, Naranjita enseña *"Preguntando al servidor de la cajita…"* (≤ 1 s) y, según la línea `cajita_server` (sección 15), la cajita se abre o dice *"No se pudo abrir. El servidor no contesta. No se gastó ningún intento."* Con `up`, un PIN mal puesto (no pasa en el juego: el PIN se rellena con toques) gastaría un intento de tres.
3. **Menú sin wallet:** **Crear una wallet nueva** · **Recuperar una wallet** · **Ajustes** (**Sin guardar**).
3b. **Cajita cerrada** (con wallet guardada, antes del PIN): la pantalla del PIN y **Ajustes** con **Sin guardar** y **Borrar la cajita**. Las dos funcionan sin PIN y sin servidor.
4. **Palabras:** una por pantalla, *"N de 12"*.
5. **Comprobar:** tres posiciones; rueda de letras; al llegar a la cuarta letra completa la palabra; para las de tres letras, botón **Listo**.
5b. **Teclado de dos botones** (minijuego 5): una fila de letras; botón izquierdo, la siguiente; botón derecho, elegir. Solo se encienden las letras que pueden seguir, y con diez palabras posibles o menos sale la lista. Es **el mismo teclado** que la rueda de comprobar; en el minijuego 1 se toca la pantallita (simplificado) y en el 5 se usan de verdad los dos botones.
6. **Menú con wallet:** **Recibir** (la dirección siguiente, en grupos, con el principio, un grupo del medio y el final destacados) · **Ajustes** (**Borrar la cajita**, en E7). Arriba, una marca pequeña dice cómo está: **con PIN** o **sin guardar** (dibujo del motor, sin texto: un candado o un reloj de arena). Conectar y firmar no son menús: los pide el teléfono por el cable y la cajita pregunta (*"¿Dejar que este teléfono mire tu wallet?"*, *"Pago nuevo para revisar."*).
7. **Revisar y firmar:** destino, importe, comisión y cambio (*"Vuelve a esta cajita: N sats"*); **Rechazar** / **Firmar**. Si sustituye a un pago pendiente (Acelerar): una línea más, *"Sustituye a un pago pendiente."*, y el cambio nuevo (en E7, 5 440).
8. **Firmado:** *"Firmado."* y vuelve al menú.
9. **Sin cable:** la pantallita apagada (la placa no tiene batería). Sin guardar, al quitar el cable se olvida todo.

### 8.3 La semilla de la cajita y la seguridad del motor

- **Otra semilla**, distinta de la de Naranjita: BIP-39, 12 palabras, lista inglesa, sin passphrase, generada **en el teléfono** con un generador aleatorio seguro, como la de Naranjita (esquema §2.5). Direcciones BIP-84 en regtest (`bcrt1q…`), cuenta `m/84'/1'/0'`.
- **Se guarda solo en el almacenamiento privado de la app**, excluida de la copia automática de Android, nunca en registros, como la de Naranjita (esquema, notas de seguridad del capítulo 3). Las pantallas de palabras y de la chapa, con `FLAG_SECURE`.
- **Naranjita no la conoce:** solo recibe la **llave pública extendida** (sección 9.4). El motor mantiene esa separación también por dentro, para que el código enseñe lo mismo que la historia (la firma la hace el módulo de la cajita).
- **Recuperar en la cajita** solo acepta semillas que generó el propio juego (como Naranjita: *"Esas palabras no son de esta wallet."*). En este capítulo no se usa.
- **Si se cierra la app** a mitad del minijuego 1, 2 o 5, se retoma al principio de ese minijuego **con la misma semilla** (y la chapa, en la palabra donde iba).
- **Las dos maneras, en el motor.** El motor guarda la semilla de la cajita **siempre** (la necesita para firmar en todos los capítulos); lo que cambia es **el estado de la cajita** que se enseña: `stored` (con PIN: abre con el PIN si `cajita_server: up`) o `temporal` (sin guardar: hay que pasar por el minijuego 5, o su versión mínima, antes de firmar o de enseñar Recibir). Tras **Borrar la cajita**, el estado es `empty` hasta que se escriben las palabras. Que el motor guarde la semilla por dentro no se dice en la historia; el manual lo cuenta en lo que el juego simplificó.

> **Exactitud:** una hardware wallet real guarda la semilla en su memoria (a veces en un chip seguro) y la protege con el PIN; algunas, como SeedSigner, **no guardan nada** y leen la semilla de un QR cada vez (comprobado en la revisión: SeedSigner no guarda la semilla, funciona por QR y deja crear la semilla con dados). La cajita del juego enseña los dos modelos: por la mañana guarda y pide PIN; desde la noche de E7, no guarda nada, como SeedSigner, pero leyendo las palabras con dos botones en vez de un QR. **El PIN para a un ladrón normal, no a quien tenga un laboratorio:** sobre todo en un aparato hecho a mano, sin chip seguro, alguien con medios podría sacar la semilla; por eso, si te la quitan, se mueven los sats con la chapa (lo dice Pedrito en E2). Las hardware wallets **hechas a mano con una placa ESP32** existen y están comprobadas en la sección 8.0 (placas, precios, cámara, oráculo y límites). **La confianza está también en el programa:** que sea libre y que su sello coincida con el que publica quien lo hizo (Pedrito lo dice en E2). Nada de esto sale en la historia con nombres: Pedrito no nombra marcas ni placas.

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

- **Ajustes › Hardware wallet › Añadir** → *"Conecta tu hardware wallet con el cable."* → la cajita pregunta y el jugador toca **Dejar** con el botón derecho → *"¿Cómo la llamas?"* (rellenado desde el guion, `hw.name`) → **Guardar**.
- **Inicio:** una tarjeta más bajo On-chain y Lightning: **Cajita · solo mirar**, con su saldo y *"N pagos pendientes"* si los hay.
- **Dentro de la tarjeta:** saldo, movimientos (cada uno en su bloque; los pagos que salen de la cajita y siguen pendientes, con **Acelerar**), **Recibir** (la siguiente dirección, con **Copiar** y la línea *"Compruébala también en la cajita."*) y **Enviar** (termina en **Firmar con la cajita**).
- **Lo que no hay:** ver las palabras de la cajita (Naranjita no las tiene), firmar sin la cajita.
- **El servidor de la cajita.** Cuando la cajita con PIN se abre, Naranjita hace la consulta y lo enseña en una línea del motor (*"Preguntando al servidor de la cajita…"*, ≤ 1 s). Si no contesta (`cajita_server: down`): *"El servidor de la cajita no contesta."* Naranjita no propone nada más: la salida la cuenta Pedrito.
- **Sin guardar.** Cuando la cajita se abre sin guardar, Naranjita compara su llave pública con la de la tarjeta: *"Es tu Cajita."* (Si no coincidiera, *"Esta no es tu Cajita. ¿Escribiste bien las palabras?"*; no pasa en este capítulo.)

> **Exactitud:** lo que la cajita pasa al conectar es la **llave pública extendida** de la cuenta (un *xpub*/*zpub* o, mejor, un *descriptor*; `# REVISAR` el formato que usa cada aparato real). Con ella se ven todas las direcciones y saldos de esa wallet, pero no se puede gastar. Por eso **es privada aunque no sea secreta**.

### 9.5 Ajustes de Naranjita 1.5

*"Versión 1.5 · …"* · **Canales** · **Hardware wallet** (la cajita, con **Quitar**: deja de mirarla; no borra nada en la cajita) · copia de seguridad (como en la 1.3) · **Acerca de**.

### 9.6 La Cola, el explorador (en el navegador)

**Recomendado:** una página del navegador del capítulo 7, **La Cola**, en `lacola.kvola` (sección 17.2, pregunta 7). La mempool, en la historia, es **la cola de los pagos**: en Cuba todo el mundo sabe lo que es una cola, y lo gracioso es que en esta **no se pregunta quién es el último**.

- **Qué tiene:** arriba, **la cola**: los pagos que esperan, como una pila de franjas, **ordenados por lo que ofrecen por cada trocito de espacio**, y la raya de **lo que cabe en el próximo bloque**; el texto del motor *"Para entrar en el próximo bloque: desde N sat/vB."* y *"Pagos esperando: muchos / pocos"* (sin cifras que parezcan exactas). Debajo, **los últimos bloques** (como "Ver el bloque" de Naranjita 1.1). Y, si se abre desde un pago, **Tu pago**: *"En la cola · ofrece 2 sat/vB · Delante tiene muchos que ofrecen más."* o *"En el bloque N · M confirmaciones"*. Los bloques que salen mientras tu pago espera se ven en la lista, **sin tu pago**.
- **Estados de la cola** (los pone el guion con la línea `mempool`, sección 15): `calm` (poca cola; basta 1) y `full` (llena; desde 4). La cola se llena al empezar E4 (sin aviso: el jugador no la mira) y vuelve a `calm` pasadas las once de la noche; entonces el pago de prueba, si no se aceleró, entra.
- **Diseño propio**, sencillo, **sin copiar el de ningún explorador real** (mempool.space es de código abierto con licencia AGPL; no se copia ni su código ni su aspecto).
- **Privacidad:** no sale en la historia más que en una línea del manual (abajo). Pedrito puede decirla en E3 si la persona lo quiere (pregunta 7).

### 9.7 Balsa: la búsqueda, las tiendas y la web del programa libre

Lo nuevo de Balsa en este capítulo, además de La Cola. Todo funciona sin conexión y solo abre las páginas que declara el guion (como en el capítulo 7).

- **La búsqueda** (nueva): la página de inicio de Balsa lleva un cuadro **Buscar**. El guion declara cada búsqueda con su texto (se **autocompleta** al tocar el cuadro, como los importes) y la página de resultados que abre. Una búsqueda que el guion no declara no existe: el cuadro solo ofrece las declaradas. Resultados: una lista de tarjetas con el nombre, la dirección `.kvola` y una línea.
- **Las tres tiendas** (E1): cada una, una página con **el aparato dibujado por el motor** (formas sencillas y genéricas: un rectángulo con pantallita, uno más grande con pantalla táctil, uno con tapa de metal; **ninguno recuerda a un aparato real**: ni rueda, ni teclado, ni formas de marca), el nombre, una línea de la tienda, el **precio en USD** y, debajo, la línea del motor *"≈ N CUP al cambio de hoy"*, con la tasa del mes (`salto`, sección 11.2), en gris y redondeada a la centena. Botón **Envío** → lista de países → **Cuba** → *"No enviamos a tu país."* (`# REVISAR`, sección 4.1). **Comprar** no hace nada más que eso.
- **La web del programa libre** (E2): `llavecita.kvola` (nombre por decidir, sección 17.4), con el componente **Sello del archivo** del capítulo 7, la lista **Placas que sirven** (tres tarjetas con dibujo del motor y precio aproximado) y el bloque **Lo que no hace**. Sin enlaces de descarga que hagan nada: es para leer y comparar.
- **Tono de las tiendas:** son tiendas normales, con aparatos buenos y caros. **Nadie se burla de ellas** y ningún texto dice que imiten a una marca real (como Happy Pay, `tone.md`). Lo que pesa es el salario.

## 10. Preguntas de Faro (comprobación dentro de la historia)

Decisiones en el chat (`choices`), sin nota, como en los capítulos 1 a 7. **Sin `questions.yaml`** (recomendado; pregunta 18). El juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026): estas preguntas son la comprobación del capítulo.

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E1 | *"¿Y qué vas a guardar ahí? ¿Y qué vas a dejar en el teléfono?"* | Lo que ahorro, en la cajita; lo del día, en el teléfono ✔ · Todo en la cajita, que es más segura · Todo en el teléfono, que es más cómodo | *"¿Y para el pan sacas de la fortaleza?"* · *"El teléfono se pierde, se rompe y te lo quitan. Ya te pasó."* |
| P2 | E5 | *"¿Y quién decide qué entra en el bloque?"* | Quien escribe el bloque, el minero: mete primero los pagos que más ofrecen por cada trocito de espacio ✔ · El que llegó primero a la cola · Los que mandan más sats | *"En esta cola no cuenta quién llegó antes. Esta tarde salieron tres bloques y tu pago seguía esperando."* · *"Rolando mandó más que tú, y espera igual."* |
| P3 | E8 | *"Si mañana se rompe la cajita, ¿qué pierdes?"* | Nada: con la chapa la uso en otra ✔ · Todo lo que tenía dentro · Lo que no tenía confirmado | *"Dentro ya no hay nada. Las palabras las tienes en acero."* |
| P4 | E8 | *"¿Y si alguien encuentra la chapa?"* | Se puede llevar todo: por eso va escondida y lejos de la cajita ✔ · Nada: sin el PIN de la cajita no puede · Nada: solo tiene cuatro letras de cada palabra | *"El PIN es de la cajita. Con las palabras, se hace otra."* · *"Con cuatro letras, la cajita las reconoció. Cualquier wallet también."* |
| P5 | E8 | *"¿Y para qué firmar en la cajita y no en el teléfono?"* | Porque la llave nunca sale de la cajita, y su pantalla me enseña a dónde va el pago de verdad ✔ · Porque es más rápido · Porque así no se paga comisión | *"Más rápido no es. Y comisión pagaste."* · *"Acuérdate de la trampa de Pedrito."* |

- **Respuesta correcta:** *"Eso."*, *"Exacto."*
- **El orden de las opciones** varía.

**Decisión D1** (la hace **Pedrito** en el taller, E2; no es de Faro; con el mismo formato de `choices`):

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| D1 | E2 | *"Pedrito: Entonces, ¿por qué te vas a fiar de una placa de diez dólares?"* | Por el programa: es libre, lo bajaste de su web de verdad y su sello coincide ✔ · Porque la armaste tú, Pedrito · Porque es tan barata que nadie la va a querer robar | *"Pedrito: No te fíes de mí. Fíate de lo que puedes comprobar."* · *"Pedrito: Al ladrón le da igual lo que costó la cajita. Le importa lo que guarda."* |

Con la buena: *"Pedrito: Eso. La caja es barata. Lo que vale es lo que lleva dentro, y eso lo puede revisar cualquiera."*

**Decisión D2** (la hace el jugador consigo mismo, E7, después de acelerar o esperar; formato de `choices`):

| # | Cuándo | Pregunta | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| D2 | E7 | Pensamiento: *"¿Y mañana? ¿La vuelvo a guardar con PIN?"* | Sin guardar nada: cada vez, con la chapa y los dos botones ✔ · Con PIN, que es más cómodo | Pensamiento: *"¿Y la próxima noche que no conteste el servidor? Y con algo guardado dentro, quien se la lleve tiene algo que intentar."* |

Con PIN **no es un error en general** (en otros sitios, con buena conexión, es lo normal; el manual lo dice). Aquí se vuelve a elegir porque el jugador acaba de ver de quién depende y porque el capítulo 9 necesita una sola cajita (sección 17.5, decisión 1).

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
- **Hardware wallets:** qué son; que firmen dentro y enseñen en su pantalla a dónde va el pago; **que las palabras nazcan delante de ti**; nunca una que llegue con palabras escritas, "ya configurada" o de segunda mano sin borrarla; compra solo a quien la hace o a quien él indica; comprueba su programa (el sello del capítulo 7) cuando se pueda. **Ejemplos reales, sin recomendar** (como en `content/canon/apps.yaml`, con el enlace a la web oficial; pregunta 9 y sección 17.4, decisión 4): **Blockstream Jade** (programa libre, licencia MIT), **SeedSigner** (Raspberry Pi Zero con cámara; no guarda la semilla; firma por QR) y **Krux** (placas K210). Datos comprobados en la sección 8.0; antes de publicar, `# REVISAR` otra vez precios y enlaces.
- **La autocustodia no es solo para quien tiene dinero** (lo nuevo de este capítulo): las de tienda cuestan, a diciembre de 2026, **de unos 40 a más de 300 USD** sin envío, de 3 meses a casi 3 años de un salario medio cubano, y muchas tiendas no envían a Cuba (`# REVISAR`). La guía "hazlo tú mismo" de Jade sirve para **placas de unos 10 USD** (LilyGO T-Display: pantallita, dos botones, USB-C, sin cámara) y de unos 15 a 60 USD con pantalla más grande o cámara. **Qué hace falta:** la placa, un cable USB y **un ordenador** para instalar el programa (se compila desde el código oficial o con un guion de la comunidad; no hay instalador web oficial, `# REVISAR`). Si alguien te da el archivo ya hecho, **compara su sello** con el que publica el proyecto, o no lo uses. Al instalarlo, **quítale el Bluetooth** (la guía explica cómo; viene encendido) y el modo de depuración. Con poco dinero, una wallet en el teléfono con buena copia sigue bastando.
- **Programa libre (open source):** el código está publicado y cualquiera puede leerlo, revisarlo, compilarlo y comparar. No es una garantía mágica: es lo que **permite** comprobar. Se saca **de la web o el repositorio oficial** (dirección entera, sacada de un sitio de confianza), nunca de quien te pasó el archivo.
- **Los límites, sin adornos:** una placa casera **no lleva chip de seguridad**. Para a un ladrón normal (con PIN, sin él no abre; sin guardar, no tiene nada dentro), pero quien la tenga en sus manos un rato, con aparatos y tiempo, puede **cambiarle el programa** por uno que robe (sin guardar, se llevaría las palabras la próxima vez que las escribas) o **cambiártela por otra igual**, sobre todo si no se activó el arranque seguro (que no tiene vuelta atrás y es para quien sabe lo que hace). Hay ataques físicos publicados incluso contra hardware wallets de tienda. Por eso: no la prestes, no la dejes por ahí, guárdala lejos de la chapa, y si la pierdes o te la quitan, **mueve los sats con la chapa a una wallet nueva**. Por cable, el teléfono habla directamente con la placa; con cámara y QR (*air-gapped*) no hay cable, pero esas placas cuestan más. Y una ventaja: **quien te vende la placa no sabe que es para Bitcoin**.
- **Las dos maneras de usar la cajita** (lo nuevo de la cuarta versión; datos de la sección 8.0). Una tabla corta, sin tecnicismos de más:
  - **Con PIN** (en Jade, la semilla guardada). Cómoda: la enciendes, pones el PIN y firmas. Pero la semilla se guarda cifrada con ayuda de **un servidor por internet** (el *Blind Oracle* de Blockstream, "oráculo ciego", que no ve ni tu PIN ni tu wallet), y **la app del teléfono tiene que preguntarle cada vez que la abres**. Si no hay datos o ese servidor no contesta, **no abre aunque el PIN esté bien**; ese intento no cuenta. **Tres PIN malos borran lo guardado.** Nada se pierde si tienes tu copia.
  - **Sin guardar** (en Jade, *Temporary Signer*). Le escribes las palabras cada vez, firma y al apagarla lo olvida. **No necesita PIN, ni servidor, ni internet**, y si te la quitan no hay nada dentro. El precio: escribir las 12 palabras con dos botones cada vez (el teclado ayuda, solo enciende las letras posibles y propone la palabra) y sacar la copia cada vez que vas a firmar, lejos de cámaras y de gente. Es la que usa Pedrito, y la que el juego recomienda **donde internet falla o se bloquea**.
  - **Lo común:** la copia es la wallet; sin chip de seguridad; programa compilado **sin modo de depuración y sin Bluetooth**; y, sin arranque seguro, quien tenga la placa podría ponerle un programa trucado.
  - **Opción avanzada, un oráculo propio:** el proyecto explica cómo montar tu propio servidor de PIN y apuntar la placa a él (guía oficial y guion `set_jade_pinserver.py`). Quita la dependencia de un servidor ajeno, pero ese servidor tiene que estar encendido y a tu alcance cada vez que abres la cajita. Solo para quien ya lleva un servidor.
  - **Las placas con cámara** pueden recibir las palabras por un QR (SeedQR) y abrir el PIN por QR, sin cable; la de 10 USD no.
  - **Fuentes:** el código de Jade (`github.com/Blockstream/Jade`) y su ayuda oficial: `help.blockstream.com/blockstream-jade/add-more-security-functionality/use-cases-for-temporary-signer` y `help.blockstream.com/blockstream-jade/add-more-security-functionality/set-up-a-personal-blind-oracle`. `# REVISAR` antes de publicar: el tiempo de escribir 12 palabras con dos botones (no se da cifra hasta medirlo), y si Green funciona con la T-Display por cable en Android.
- **La llave pública (solo mirar):** no deja gastar, pero enseña todo; no se comparte.
- **PSBT:** el nombre del "pago sin firmar" que va y viene por el cable (o por QR, en los aparatos con cámara). Una línea.
- **El malware que cambia direcciones:** al copiar y pegar, la dirección puede no ser la que copiaste. Compara siempre en la pantalla de la hardware wallet: entera o, al menos, principio, medio y final (los estafadores fabrican direcciones que empiezan y acaban igual).
- **Respaldos duros:** metal (acero mejor que aluminio), cuatro letras por palabra (las de tres letras, enteras), en orden y numeradas; comprobados; **lejos de la hardware wallet**; en sitio seco; **una chapa vale lo mismo que la wallet**. Más de una copia, en sitios distintos, con más dinero; cada copia es otra puerta (capítulo 3).
- **Repartos bien hechos** (lo prometido en el capítulo 3): **multifirma** (por ejemplo, dos de tres: tres llaves en tres sitios y bastan dos; como la caja de dos llaves de Tomás, pero para guardar) y **SLIP-39** (la semilla repartida en partes, y bastan algunas; no es compatible con las 12 palabras BIP-39 y solo la usan algunos aparatos). Nunca partir las 12 palabras a mano (capítulo 3).
- **La passphrase:** una palabra extra que no va en la chapa. Protege si encuentran la chapa, pero si la olvidas, pierdes todo. Solo para quien sabe lo que hace (capítulo 3, pregunta 9).
- **Si un día faltas** (lo prometido en el capítulo 3): una carta cerrada **sin las palabras**: que existe la wallet, de qué tipo es (12 palabras, BIP-39), dónde está la copia, a quién preguntar. La carta y la copia, en sitios distintos. Con más dinero, hay formas mejores (multifirma con alguien de confianza; `# REVISAR` si se nombran servicios).
- **Exploradores de bloques y privacidad:** mempool.space (se nombra) y otros; buscar tu dirección o tu pago en una web ajena le dice a esa web qué te interesa. Mejor tu propio nodo, o el de alguien de confianza (capítulo 2).
- **Mostro y la cadena:** Mostro solo funciona por Lightning; para guardar lo que compras, pásalo después a tu wallet on-chain o a tu hardware wallet.
- **Lo que el juego simplificó:** el nodo de Naranjita no cobra por el cambio; los pagos siempre ocupan 140 vB; los bloques llegan cuando lo dice la historia; la cola tiene dos estados; la cajita es una pantalla en el teléfono; el PIN se rellena con toques; la chapa no deja golpear una letra equivocada; se mandaron los ahorros antes de probar a sacar (con mucho dinero, se prueba antes con poco, como dice Pedrito); si el servidor de la cajita contesta o no lo decide la historia; borrar la cajita es un paso (en Jade, hay que escribir un número de confirmación); en "Dos botones" se escribe una palabra y las otras once se escriben solas (en la placa de verdad, las doce, a mano, y lleva un buen rato); el motor guarda la semilla de la cajita aunque la cajita "no guarde nada", para poder seguir la historia; la cajita se maneja tocando la pantalla y, en "Dos botones", un botón mueve y el otro elige (en la placa de verdad, los dos a la vez para elegir); Pedrito ya tenía el programa instalado (hace falta un ordenador); las tiendas y Llavecita son inventadas, y sus precios, redondeados.
- **Quién ve las palabras:** nadie. Ni quien te vende o te arma la hardware wallet, ni quien te ayuda: se dan la vuelta o salen, como Pedrito y Rolando.
- **Glosario** del capítulo: hardware wallet, mempool (la cola), `sat/vB`, comisión, Pendiente, confirmación, acelerar (RBF), firmar, solo mirar (llave pública), cambio, PSBT, respaldo en metal, multifirma, SLIP-39, passphrase, programa libre (open source), placa, con PIN, sin guardar.

## 13. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, **el protagonista nunca se dibuja**, **sin texto** (ni letreros, ni números, ni letras estampadas, ni marcas, ni pantallas con contenido), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. **Ninguna cara de frente.** **Los personajes que hablan contigo, solo manos y antebrazos por el borde**, con su seña. **Las manos del protagonista, en tres variantes** (`IMG-NNN-m/f/n`, esquema §8.0). Luz de lámparas crema pálida, nunca ámbar. Numeración propia del capítulo, desde IMG-001.

**La cajita tiene que ser la misma en todas:** la de la portada ya aceptada (`07-the-hook/IMG-002`): **una placa desnuda**, sin carcasa, oscura con contactos dorados por los bordes, pantallita alargada, dos botones pequeños y un puerto USB-C, **sin cámara** y sin marcas ni letras legibles. Se adjunta como referencia en todos los encargos donde salga (sección 17.4, decisión 1; la pregunta 21 queda resuelta: sin cámara).

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E2 · el taller por la mañana | Luz de día que entra de lado. El banco de trabajo de Pedrito, de madera gastada, visto desde donde está el jugador. En el centro, **dos placas iguales** como la de la portada (sección 8.1), con la pantallita apagada y **un cable USB corto** enrollado al lado; al lado, **una chapa de acero en blanco**, una cajita de **punzones de letras** y un **martillo** pequeño; al fondo del banco, un soldador y teléfonos abiertos. **Por el borde izquierdo**, los antebrazos de Pedrito: camisa de trabajo arremangada, un destornillador pequeño en la mano. **Por el borde derecho**, el antebrazo de Rolando con su **manga de cuadros** y su **taza de peltre** apoyada en el banco. Nadie más. **Detrás del banco, un trozo de pared encalada y gastada, con un clavo y un hueco libre** del tamaño de una hoja de cuaderno, a la altura de los ojos y sin nada colgado: ahí el motor pone una pieza del kit (sección 17.3). | Un brillo naranja muy tenue en las pantallitas |
| *(kit)* `calendario-pared` | E2 · sobre IMG-001 | Pieza suelta, con fondo transparente: **una hoja de calendario de pared, vieja**, de papel amarillento, con las esquinas gastadas, colgada de un clavo. Arriba, una franja **vacía** (ahí el motor escribe el mes). Debajo, una **cuadrícula de 7 columnas y 5 filas, vacía**: sin letras ni números. **Una sola casilla marcada, la primera de la tercera fila** (la semana empieza en domingo), con un **círculo de rotulador rojo oscuro** hecho deprisa y, pegada al círculo, **una pequeña marca de yema de dedo del mismo color**; sin gotas ni salpicaduras. Sin año, sin dibujos ni publicidad. Misma luz que IMG-001. | Ninguno |
| IMG-002 | E7 · la carta de Rolando | De noche, sin corriente, a la luz de la **lámpara recargable** (crema pálida). Una mesa: **el antebrazo de Rolando entra por el borde derecho** (manga de cuadros; no se ve nada más de él) y su mano escribe en una hoja con un bolígrafo; **la hoja sin letras legibles** (solo trazos). Su **taza de peltre** al lado y un sobre abierto. Sin cajita ni chapa a la vista. Sin cara. | Ninguno |
| IMG-003 | E2 · fondo del minijuego 2 "La chapa" (**tres variantes**: `-m`, `-f`, `-n`) | Primer plano en primera persona sobre el banco: **un tornillo de banco** sujeta **una chapa de acero en blanco** (sin ninguna letra ni número). **Las manos del jugador**: una sujeta **un punzón de letra** vertical sobre la chapa; la otra, **un martillo** levantado. **Nadie más en el cuadro** (ni manos ni antebrazos de otros: mientras se estampa, nadie mira). Las manos del jugador según la variante (como las del kit `hands-jugador-<m|f|n>-…`). Hueco libre en la chapa para que el motor dibuje las letras. | Ninguno |
| IMG-004 *(kit)* | Minijuegos 1 a 3 · lámina | Piezas sueltas sobre fondo liso: **la cajita** de frente (la placa de la portada, pantalla **en blanco**, dos botones, puerto USB-C), **la cajita de espaldas** (el reverso de la placa, sin cámara), **un cable USB-C corto** con su adaptador para el teléfono, **la chapa de acero en blanco** (rectangular, con dos agujeros para atornillar), **un punzón** y **un martillo**. Sin letras ni números ni marcas. Piezas `kit/cajita-frente`, `kit/cajita-espalda`, `kit/cable-usb`, `kit/chapa`, `kit/punzon`, `kit/martillo`. | Ninguno (la pantalla la pinta el motor) |
| IMG-005 | E8 · portada del capítulo 9, "El faro" | **Provisional** hasta aprobar la spec del capítulo 9 (`specs/09-the-lighthouse.md` propone dejarla tal cual, su pregunta 16). Amanecer sobre el barrio, visto desde una azotea: tejados, tanques de agua, antenas; muchas ventanas con un **brillo naranja** tenue (el barrio que se ha ido volviendo naranja). Al fondo, en la costa, **un faro**. Sin figuras. | Las ventanas y la luz del faro |

**Reutilizados (sin encargo):** `02-everyones-ledger/IMG-002` (el portal con la lámpara y los cuadernos, E6 y fondo del minijuego 4); el teléfono de pruebas de Pedrito (motor, capítulo 7); `sign-kiko`, `sign-rolando`, `sign-mayra`, `sign-yosvany`, `sign-mercy` (kit); las manos del jugador del kit, si el motor las pone junto a la cajita.

**Nadie ve las palabras:** ninguna imagen enseña a otra persona mirando la cajita encendida o la chapa estampada.

**No se encargan (lo hace el motor):** las pantallas de la cajita y de Naranjita 1.5, el cable entre la cajita y el teléfono (con la pieza `kit/cable-usb`), Balsa con la búsqueda, las tres tiendas y sus aparatos (dibujos sencillos del motor, sección 9.7), la web del programa libre con sus placas, La Cola, la chapa con sus letras, los papelitos y la página del minijuego 4, el PIN.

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
4. **Acciones nuevas (`await`):** `send_onchain: { to: cajita | naranjita, amount, source: lightning | onchain, fee: low | normal | high }` (el guion fija la comisión buena; las otras disparan los `thoughts`); `hw_cable` (enchufar el cable: arrastrarlo o tocar **Conectar el cable**; enciende la cajita); `hw_add` (Añadir hardware wallet por el cable y **Dejar** en la cajita); `hw_receive_check` (tocar **Coinciden**); `sign: { device: cajita }` (el pago va por el cable, PIN, revisar, firmar, la firma vuelve y Enviar); `accelerate: { fee }` (solo desde quien envía: la On-chain de Naranjita o la tarjeta de la cajita; lint: `fee` mayor que la del pendiente y con la regla de RBF) y la rama de esperar; `browser: lacola.kvola` (ya existe en el capítulo 7); `browser_search: <id>` (tocar **Buscar** con la búsqueda declarada) y `browser_bar: <url>` (ya existe).
5. **`naranjita.thoughts`** admite claves nuevas: `fee_too_high`, `wrong_source`… (textos de pantalla, como en la 1.2).
6. **Movimientos on-chain salientes** y el **cambio**: `block` confirma los pagos pendientes (entrantes y salientes) **que ofrecen al menos la raya de la cola** en ese momento (`calm`: 1 sat/vB; `full`: 4); los demás siguen Pendientes y La Cola enseña esos bloques sin ellos. Con `accelerate`, el pendiente viejo se sustituye. Lint: cada pago pendiente que el guion da por confirmado entra en un `block` con la cola a su favor.
7. **Minijuegos nuevos:** `type: hw_setup` ("La cajita": `create`, `words`, `verify: 3` con autocompletar a la cuarta letra y **Listo** para las de tres, `hints`); `type: plate` ("La chapa": `letters: 4`, `rows: 12`, `minimal_rows: 3`, `hints`); `type: sign` ("La firma": `trap: { from: Pedrito, amount: 500, differ: tail }` opcional, `amount`, `fee`, `hints`); `type: hw_temporal` ("Dos botones", sección 7.2: `by_hand: 1` palabras escritas a mano, las demás animadas; `minimal_by_hand: 0`; `hints`). Lint: `by_hand` entre 1 y 12; `type: auction` ya existe (§12.4, la imprenta) y **no** se reutiliza: `type: mempool` ("La subasta": `lines: 8`, `slips: [{ who, amount, lines, offer }]`, `goal`, `your_offer_options`, `bump_to`, `hints`). Lint: en `mempool`, `goal` es el máximo de la mochila y deja fuera a quien diga el guion (`left_out: Rolando`).
8. **El navegador:** página **La Cola** con bloques dinámicos del motor: `blocks: [{ mempool: true }, { recent_blocks: true }, { your_tx: true }]`. Hasta ahora las páginas eran estáticas (capítulo 7, punto 13 de su esquema); esto es lo primero dinámico.
8b. **Balsa, lo nuevo** (sección 9.7):
    - **Búsquedas:** `phone.web.searches: [{ id, query, results: [<url>] }]`. El cuadro de inicio solo ofrece las declaradas y las autocompleta. Lint: cada `results` apunta a páginas declaradas.
    - **Bloques de página nuevos:** `product: { name, tagline, price_usd, device: small | touch | metal, ships_to_cuba: false }` (el motor dibuja el aparato, añade *"≈ N CUP al cambio de hoy"* con la tasa del mes redondeada a la centena, y el botón **Envío** con su respuesta); `boards: [{ device: small | large | camera, label, price_usd }]` (las placas que sirven); `limits: <texto>` (el bloque **Lo que no hace**). El `seal` del capítulo 7 se reutiliza.
    - Lint: `price_usd` es un entero positivo; ninguna página de tienda lleva un nombre de la lista de marcas de `forbidden-terms.yaml` (`# REVISAR` añadir ahí las marcas de hardware wallets reales: Trezor, Ledger, Coldcard, BitBox, Jade, Keystone, Foundation, SeedSigner…, como aviso en manuales y error en guiones).
9. **Variables locales:** `alta_tentado`, `foto_tentado`, `golpe_tentado`, `trampa_tentado`, `d1_fallo`, `d2_fallo` (0/1) y **`acelero`** (0/1), que se hereda al capítulo 9 (`inherit: [salto, acelero]`, si el 9 la usa).
9b. **Las dos maneras de la cajita** (secciones 4.2, 4.7, 7.2 y 8.2):
    - **Línea `cajita_server: up | down`** (por defecto `up`): desde esa línea, abrir la cajita con PIN funciona o da *"No se pudo abrir. El servidor no contesta. No se gastó ningún intento."*, y Naranjita dice lo mismo. No cambia nada más: Susurro, TeVeoTodus, La Cola y los pagos siguen funcionando (el fallo es de ese servidor, no de internet). Lint: con `down`, ningún `sign` ni `hw_receive_check` de la cajita en estado `stored` hasta que vuelva `up` o el estado pase a `temporal`.
    - **Estado de la cajita `cajita_modo: stored | temporal | empty`**, que lleva el motor y se hereda como la semilla: `hw_pin` (poner el PIN al conectar, E2; consulta el servidor) lo deja en `stored`; `hw_temporal` lo pasa a `temporal` hasta desenchufar; `hw_wipe` (**Borrar la cajita**) lo deja en `empty` y quita el PIN puesto (`cajita_pin_set: false`). Al empezar un capítulo con `empty`, la cajita se usa sin guardar.
    - **Acciones nuevas (`await`):** `hw_pin` (PIN y repetirlo; línea de Naranjita), `hw_unlock` (PIN; el resultado depende de `cajita_server`), `hw_wipe` (Ajustes › Borrar la cajita y Borrar).
    - **Variable `cajita_modo`**, heredable: el capítulo 9 la necesita (`inherit: [salto, acelero, cajita_modo]`). Con D2 como está, siempre llega `empty`.
10. **La cajita se hereda** como Naranjita (§13): su semilla, su estado (`cajita_modo`; tras este capítulo, `empty`, sin PIN puesto), sus direcciones y su saldo; y la tarjeta de Naranjita. **El cable** es parte de la vista de la cajita (`device: cajita`, `link: cable`); no hay QR ni cámara en la cajita. Si la persona elige la cajita con cámara (sección 17.4, decisión 1, opción B), vuelve el flujo de QR de la segunda versión.
11. **Imágenes con variantes** (§8.0): IMG-003 como fondo de minijuego con `-m/-f/-n`.

12. **Piezas del kit sobre la viñeta** (`props`, esquema §8.6, ya documentado; pendiente en `lint-content` y en el motor): en `s2-taller` (o como se llame la escena de IMG-001 en E2), la hoja de calendario de la sección 17.3:
    ```yaml
    props:
      - kit: calendario-pared
        rect: [0.70, 0.08, 0.18, 0.22]   # Provisional: se mide cuando llegue IMG-001
        calendar: { month: Julio, first_column: 5, days: 31 }
    ```
    La semana empieza en **domingo** (decidido por la persona, 10 de diciembre de 2026). Julio empieza en jueves (`first_column: 5`), así que el 11 cae en la primera columna de la tercera fila, la casilla marcada de la pieza.

**Canon y documentos (pendiente de decisión):**
- `glossary.yaml`: **hardware wallet** (evitar *billetera fría*, *monedero de hardware*, *cold wallet*), **mempool** (se explica como "la cola de los pagos"), **sat/vB**, **acelerar** (RBF solo en el manual), **firmar**, **solo mirar**, **cambio** (lo que vuelve a tu wallet), **chapa** / **respaldo en metal**.
- `docs/curriculum.md` y `docs/game-design.md`: ya dicen "La subasta de la mempool" y "Firmar con una hardware wallet en el Simulador"; añadir que la hardware wallet del juego es **la cajita** y quitar las marcas de la fila 8 si la persona quiere que las marcas solo estén en los manuales.
- `docs/architecture.md` §5: nombra Jade y SeedSigner como modelos de flujo; puede quedarse (no es contenido del juego).
- `glossary.yaml`: **programa libre** (preferido en pantalla; *open source* se explica en el manual) y **placa**.
- `specs/09-the-lighthouse.md` §4 y su minijuego de Conectar: si se aprueba el cable (sección 17.4, decisión 1), **Conectar** pasa de QR a cable (*"Conecta tu hardware wallet con el cable."* → **Dejar** en la cajita).
- `specs/09-the-lighthouse.md`, **la cajita sin guardar** (sección 17.5, decisión 5): el capítulo 9 empieza con la cajita vacía (`cajita_modo: empty`). Cambian su E5 (para comprobar la dirección en la cajita hay que escribirle las palabras: versión mínima de "Dos botones"), su E6 (la cajita ya va vacía: no hace falta borrarla; la decisión *"¿y la cajita?"* y "La chapa entera" se replantean) y su E11 (recuperar = escribir las palabras sin guardar, y Conectar por cable). Sin cambios en esa spec hasta que la persona apruebe esta.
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

**La cajita barata y el programa libre**
- [ ] En E1, el jugador ve en Balsa tres hardware wallets de tienda con su precio en USD y su equivalente en CUP del mes, y piensa que no es para él; ningún nombre, forma ni texto recuerda a una marca real, y nadie se burla de las tiendas.
- [ ] Pedrito dice que la placa cuesta unos 10 dólares y que la fortaleza es el programa, que es libre; el jugador mira la web del programa con la dirección entera, el sello y lo que no protege.
- [ ] D1: la respuesta buena es el programa comprobable, no la confianza en Pedrito ni lo barato.
- [ ] Los límites se dicen sin adornos (sin chip de seguridad; quien la tenga en las manos con medios puede cambiarle el programa o sacar las palabras) y con qué hacer (no prestarla, guardarla, mover los sats con la chapa si se pierde).
- [ ] La cajita es la placa de la portada (sin carcasa, sin cámara, USB-C) y se conecta por cable; por el cable nunca pasan las palabras.
- [ ] Las cifras de precio cuadran en los tres meses (sección 11.2); el manual da los precios reales con fecha y fuente, con `# REVISAR` antes de publicar.

**Las dos maneras de la cajita**
- [ ] En E2, Pedrito cuenta las dos maneras en una frase cada una (con PIN, que pregunta a un servidor por internet; sin guardar, que hay que escribirle las palabras cada vez) y avisa de que tres PIN malos borran lo guardado.
- [ ] El PIN de la cajita se pone al conectarla con Naranjita, y Naranjita enseña que pregunta al servidor.
- [ ] En E7 la cajita no abre con el PIN bueno mientras el teléfono **sí** tiene datos (Rolando y Pedrito escriben); la pantallita dice que no se gastó ningún intento; nadie dice que se haya perdido nada.
- [ ] "Dos botones": una palabra a mano con el teclado que solo enciende letras posibles y propone la lista; las otras once, animadas; Naranjita reconoce que es la misma cajita.
- [ ] Acelerar, después de "Dos botones", firma sin PIN.
- [ ] D2 termina en "sin guardar" y la cajita se borra; queda dicho el precio (escribir las palabras cada vez, sacar la chapa) y el riesgo que queda (un programa trucado se llevaría las palabras).
- [ ] El manual explica las dos maneras, el oráculo propio como opción avanzada y las fuentes; ningún texto de la historia nombra Jade ni Blockstream.
- [ ] Las cuentas de la sección 11.1 no cambian.

**Contenido**
- [ ] Se explican la primera vez: hardware wallet, mempool (la cola), `sat/vB`, acelerar, solo mirar, cambio.
- [ ] Ninguna marca de hardware wallet ni de placa en la historia (tampoco en Balsa); las reales, en el manual solo si la persona lo autoriza (pregunta 9), sin recomendar y con `# REVISAR` donde falte confirmar.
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
- [ ] `cajita_server: down` solo afecta a abrir la cajita con PIN; el resto del teléfono funciona. El estado de la cajita (`cajita_modo`) se hereda.
- [ ] Las cuentas de la sección 11.1 cuadran en las dos ramas (Acelerar y Esperar).

## 17. Ganchos y decisiones

### 17.0 Ganchos para el capítulo 9

- La **cajita** y la **chapa** se heredan; el jugador sabe **enviar por la cadena, firmar y acelerar**: justo lo que pide el último reto (mover los fondos de una semilla comprometida a una wallet propia). El destino natural de ese reto es **la cajita** (`# REVISAR` con la spec del capítulo 9). **Nota (9 de diciembre de 2026):** el borrador del capítulo 9, "El faro", cambia ese reto: el jugador manda lo grande a la cajita antes de emigrar, la borra y la recupera con la chapa al llegar; el cebo sustituye a la semilla con premio (sección 16.2, pregunta 1, de esa spec).
- **La semilla que te dan nunca es tuya** (capítulo 7, estafa del cebo): Pedrito ya lo dijo aquí de las cajitas (*"si alguien te da una cajita con las palabras ya puestas, es suya"*).
- **Las 12 palabras del premio:** este capítulo no da ninguna (decisión 12 del capítulo 3: la mecánica se rediseña aparte).
- **Hoja de ruta de Naranjita:** 1.5 = enviar por la cadena y hardware wallet.
- **La cajita llega vacía al capítulo 9** (`cajita_modo: empty`): desde E7 no guarda nada y las palabras solo están en la chapa. Encaja con el viaje (una cajita vacía cruza cualquier puerta), pero obliga a rehacer partes de la spec 09 (sección 15, "Canon y documentos", y sección 17.5, decisión 5).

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
- **Comprobar la chapa:** autocompletar a la cuarta letra y **Listo** para las palabras de tres.
- **"Con esas cuatro letras iguales"** en lugar de "que empiecen igual".
- **Pedrito dice que el programa de la cajita es libre y que comprobó su sello** (E2). Los dados, a la pregunta 5.
- **Olvidado no es cancelado** (secciones 9.3 y 12).
- Menores: "cable de datos"; el PIN para a un ladrón normal, no a un laboratorio; "1 por línea" en los papelitos; P2 con "el minero" y "por cada trocito de espacio"; Acelerar con Alta se frena y la Baja no sale; la cajita enseña el cambio (5 440) al acelerar; "pasadas las once de la noche"; comparar principio, medio y final (o entera); el jugador copia sus direcciones él mismo; `sign-kiko` se queda; IMG-002 con el antebrazo de Rolando por el borde; el mínimo de comisión (0,1 sat/vB) no se cifra en el manual.
- **Línea de Pedrito** (E3): *"Con mucho, se prueba primero con poco. Hoy, con esto, vale."*
- **Mostrón por la cadena, fuera:** Mostro solo funciona por Lightning; quitado también del gancho de la spec 06.
- `# REVISAR` resueltos por la revisión: 141/110 vB, RBF completo por defecto en Bitcoin Core 28, olvido a las 336 horas, la costumbre de 6 confirmaciones, SLIP-39 incompatible con BIP-39, Mostro solo Lightning, acero mejor que aluminio, SeedSigner (no guarda la semilla, QR, dados), PSBT por QR animado UR. **Resuelto el 10 de diciembre de 2026, con fuentes (sección 8.0):** qué placas ESP32 sirven, cuáles llevan cámara, la protección de Jade (oráculo, sin chip de seguridad) y sus límites. **Resuelto el 10 de diciembre de 2026, en el código de Jade (sección 8.0):** la placa casera usa el mismo oráculo; sin respuesta del servidor no se abre (y no gasta intentos); tres PIN malos borran; sin guardar no usa ni PIN ni servidor. **Siguen abiertos:** el tiempo real de escribir 12 palabras con dos botones, si poner el PIN la primera vez también pasa por el servidor, Green con la T-Display por cable en Android, el precio de hoy de las placas, el envío a Cuba, el formato del QR de Conectar, la versión de Bitcoin Core que bajó el mínimo a 0,1 sat/vB, los ejemplos reales de *swaps* (Boltz, Lightning Loop) y la equivalencia en CUP de 7 000 sats.

### 17.2 Abiertas (para la persona; con la recomendación del revisor cuando la hay)

1. **Nombre de la versión: "1.5" o "4.0".** Las specs 01 y 02 decían "4.0" (y "3.0" para Lightning, que acabó siendo 1.3). Esta spec recomendaba "1.4"; desde el 10 de diciembre de 2026 la 1.4 es la de la dirección Lightning (capítulo 6, E6b; primero se pensó para el capítulo 7), así que la de este capítulo pasa a **1.5**. **Recomendación: 1.5**; actualizar la tabla de la spec 01, la decisión 7 de la spec 02 y `apps.yaml`.
2. **De dónde salen los sats para la cadena:** Enviar › On-chain "sale de Lightning" con un intercambio atómico con el nodo de Naranjita (el agua del cubo baja y vuelve el hueco). Alternativas: cerrar el canal o que alguien pague por la cadena. **Recomendación (y del revisor): el intercambio atómico.**
3. **Comisión del nodo por el intercambio: 0** en el juego, con `swap_note`, como la comisión de ruta de los capítulos 4 a 7. **Recomendación (y del revisor): 0, y el manual dice que en la vida real se cobra.**
4. **"La cajita"** como nombre en la historia y `jade` → `cajita` en el esquema. **Recomendación:** sí a las dos cosas (`jade` es una marca real).
5. **Crear la semilla de la cajita con dados**, como deja SeedSigner (une con los dados del capítulo 2 y enseña que el azar se puede comprobar). Costaría unas 50 tiradas, o una versión corta. **El revisor lo propone.** **Mi recomendación:** en el manual por ahora; si la persona lo quiere en la historia, como paso opcional del minijuego 1 con una versión corta.
6. **Comprobar el programa de la cajita con el sello, como paso jugable** (Pedrito enseña el sello y el jugador lo compara en el navegador). Ya está la línea de Pedrito en E2. **Recomendación:** dejar solo la línea y el manual hasta confirmar cómo se comprueba de verdad el programa de una cajita hecha a mano. **Al día (10 de diciembre de 2026):** con la escena nueva, el jugador ya **ve** la web del programa en Balsa, con la dirección entera y el sello, y Pedrito dice que lo comparó; compararlo otra vez sería repetir el minijuego del capítulo 7. **Recomendación:** dejarlo así.
7. **El explorador "La Cola"** (`lacola.kvola`) en el navegador del capítulo 7, con bloques dinámicos del motor. **Recomendación (y del revisor): sí.** La línea de privacidad de Pedrito, solo en el manual.
8. **Acelerar a elección** (Acelerar o Esperar, las dos valen). **Recomendación (y del revisor): sí.** Coste: dos saldos posibles de la cajita (5 440 o 5 720) para el capítulo 9.
9. **Marcas de hardware wallets en el manual** (Blockstream Jade, SeedSigner, Jade en placas ESP32): `tone.md` pide consultar toda marca que no sea una app. **Recomendación (y del revisor, que pide consultarlo):** sí, solo en el manual, sin recomendar, con la web oficial y sin precios. **Al día (10 de diciembre de 2026):** se suma la pregunta de los precios reales en el manual (sección 17.4, decisión 4).
10. **La trampa de la dirección cambiada** en "La firma". **Recomendación (y del revisor): dejarla.**
11. **Guardar antes de probar a sacar**, con la línea de Pedrito *"Con mucho, se prueba primero con poco. Hoy, con esto, vale."* (ya puesta). **Recomendación (y del revisor): sí.**
12. ~~**El título "Fuera del Simulador"** sale en la portada al final de este capítulo y nombra el Simulador dentro de la historia.~~ **Decidido por la persona (9 de diciembre de 2026): "El faro"** (`specs/09-the-lighthouse.md`).
13. **"La chapa": las 12 palabras a golpes** (≈ 48 toques) **o 3 y el resto animado.** **Recomendación:** las 12; la versión mínima, 3.
14. **Comprobar la chapa:** tres palabras en la cajita, o borrarla y recuperarla entera. **Recomendación:** tres palabras; el manual dice que con mucho dinero se prueba a recuperar entera.
15. **La carta de Rolando** (herencia) en la historia. **Recomendación:** sí, corta.
16. **Las cifras de comisión** (1/2/4 y 2/4/8 sat/vB, 140 vB): el día cuesta 420 o 700 sats sobre 9 778, entre un 4 % y un 7 %. **Recomendación:** mantenerlas.
17. **Guía local: Pedrito** otra vez, y Mayra en el portal. **Recomendación:** sí.
18. **`questions.yaml`: no**, como los capítulos 4 a 7. El juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026); las preguntas de la historia son la comprobación.
19. **Glosario** (sección 15). **Recomendación:** añadir los términos al aprobar la spec.
20. **Duración (≈ 33:15).** Desde el 10 de diciembre de 2026, con la escena de Balsa (≈ 29:15) y las dos maneras de la cajita (≈ 33:15). **Recomendación:** aceptarla. Si se quiere aligerar, por orden: la versión corta de "La chapa", sin la trampa de "La firma", sin la ronda 2 de "La subasta" y "Dos botones" sin la palabra a mano (sección 17.5, decisión 3).
21. ~~**La cámara de la cajita.**~~ **Superada (10 de diciembre de 2026):** la portada aceptada es una placa sin cámara, y la cajita pasa a conectarse por cable (sección 17.4, decisión 1).
22. **Una hardware wallet para 7 000 sats.** En la vida real nadie la compra para tan poco; en la historia es una parte grande de un salario (`# REVISAR` la equivalencia en CUP). **Recomendación:** aceptarlo, con la línea del manual *"la fortaleza se piensa cuando lo que guardas importa"*. **Al día (10 de diciembre de 2026):** con la placa de unos 10 USD (de 0,7 a 1 salario, sección 11.2) la escena tiene más sentido: la fortaleza cuesta lo que un cartón de huevos, no un año.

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

### 17.4 Decisiones nuevas: la cajita de 10 dólares (10 de diciembre de 2026)

Idea de la persona del 10 de diciembre de 2026: la cajita es una placa LilyGO con ESP32 de unos 10 USD con un programa libre de hardware wallet, y el jugador descubre en Balsa que las de tienda son carísimas antes de que Pedrito le enseñe las baratas. Lo comprobado está en la sección 8.0. Esto queda por decidir:

1. **Cable o cámara.** La placa de unos 10 USD (la de la portada) **no tiene cámara**, así que no puede leer QR: habla con el teléfono **por el cable USB**. Opciones: **A)** la placa de 10 USD, con cable (lo que escribe ahora esta spec: E2, minijuegos 1 y 3, E7 y sección 9.4); **B)** una placa con cámara (unos 50 USD la más sencilla; de 20 a 25 USD montando cámara y pantalla con cables) y el flujo por QR de la segunda versión; **C)** la placa de 10 USD por QR, que **no sería verdad** y no se propone. **Recomendación: A.** Es la idea de la persona, encaja con la portada aceptada y deja la cifra fuerte (10 USD). El *air-gapped* por QR pasa al manual. Coste: Pedrito ya no dice "sin cable de datos"; el capítulo 9 cambia su Conectar a cable (sección 15).
2. **Las tiendas de Balsa.** Propuesta: **Llavero Frío** (40 USD), **Bóveda Plus** (180) y **Titanio Max** (320), con dominios `.kvola` y aparatos dibujados por el motor que no recuerdan a ninguno real. Alternativa: parodias que se reconozcan (un nombre que suene a una marca concreta). **Recomendación: nombres inventados sin parecido**, como Happy Pay: las tiendas no son el enemigo (venden aparatos buenos), las parodias de marcas reales que no son apps hay que consultarlas una a una (`tone.md`) y no hace falta reconocerlas para que el precio duela. Si la persona prefiere parodias, se proponen aparte.
3. **"No enviamos a tu país."** Una línea en la ficha de cada tienda al elegir Cuba. Es muy reconocible, pero `# REVISAR`: no he podido comprobar la política de envío de cada fabricante. **Recomendación:** dejarla, y quitarla si la revisión no lo confirma para la mayoría.
4. **Precios reales en el manual.** La pregunta 9 decía *"sin precios"*. Ahora el precio es la lección (la autocustodia no es solo para quien tiene dinero). **Recomendación:** en el manual, **rangos con fecha y fuente** (*"a diciembre de 2026, de unos 40 a más de 300 USD; la placa, unos 10"*), sin una tabla de marca por marca, y volver a comprobarlos antes de publicar.
5. **El programa en Balsa: "Llavecita"** (`llavecita.kvola`), inventado, con sello, placas que sirven y **lo que no hace**. **Decidido por la persona (10 dic): Llavecita.** En el manual se dice que se inspira en proyectos reales como Jade (guía "hazlo tú mismo"), sin decir que es una copia.
6. **Hasta dónde llegan los límites en la historia.** Pedrito dice que no lleva chip de seguridad y que alguien con aparatos y tiempo podría ponerle un programa trucado o sacarle las palabras; que le quitó el Bluetooth y el modo de pruebas; y, en E7, que un programa trucado se llevaría las palabras la próxima vez que se escriban. El servidor del PIN sale en la historia como "un servidor", sin nombre (decisión 7). La palabra "oráculo" y el arranque seguro, solo en el manual.
7. ~~**El PIN que necesita internet.**~~ **Decidido por la persona (10 de diciembre de 2026):** la cajita enseña **las dos maneras**, con PIN (que depende del servidor) y sin guardar. Sustituye a la recomendación de simplificarlo. Cómo, en la sección 17.5.
8. ~~**Arranque seguro.**~~ **Decidido (10 de diciembre de 2026):** Pedrito no lo activó. En la historia sale como límite común (quien tenga la placa podría ponerle un programa trucado); el manual explica qué es y por qué no tiene vuelta atrás.
9. **D1, la decisión de Pedrito** (¿por qué fiarte de una placa de 10 dólares?). **Recomendación: sí.** Es la comprobación de los objetivos 7 y 11 y cuesta 8 s. Si la persona aplica la pregunta 23 (Faro casi no aparece), D1 ya es de Pedrito y no cambia.
10. **El cartón de huevos.** Pedrito compara la placa con un cartón de huevos (cuadra en los tres meses, sección 11.2). **Recomendación: sí**; es la imagen que se queda.
11. **La placa sin carcasa**, como en la portada. **Recomendación:** sin carcasa en todo el capítulo; si un día hace falta, Pedrito puede darle una funda en el capítulo 9.
12. **Duración.** La escena de Balsa y la web del programa suman ≈ 2:10; las dos maneras de la cajita, ≈ 4:00 más. Total ≈ 33:15 (pregunta 20). **Recomendación:** aceptarla (la duración es solo una referencia).

### 17.5 Decisiones nuevas: las dos maneras de la cajita (10 de diciembre de 2026)

**Decidido por la persona:** la cajita enseña el modo con PIN y el modo sin guardar. Datos comprobados en la sección 8.0. Esto queda por decidir, con una recomendación en cada una:

1. **D2, ¿cómo la dejas desde mañana?** **A)** Siempre sin guardar: la opción con PIN se frena con un pensamiento y se vuelve a elegir (lo que escribe ahora la spec). **B)** Las dos valen, con la variable `cajita_modo`, y el capítulo 9 se escribe para las dos. **Recomendación: A.** El jugador acaba de ver de quién depende el PIN, Pedrito usa la suya así y el capítulo 9 (el viaje) se escribe una sola vez. El manual deja claro que con PIN no es un error donde la conexión es buena.
2. **Borrar lo guardado en este capítulo** (E7, paso 8). **Recomendación: sí.** Sin borrar, la manera sin guardar no protege de nada si te quitan la cajita (lo guardado sigue dentro, cifrado). Coste: el borrado del capítulo 9 (su E6) ya no hace falta.
3. **"Dos botones" con una palabra a mano** (≈ 1:07) o solo animado (≈ 0:35, sin la palabra). **Recomendación: una palabra.** Es lo único que enseña de verdad el precio de esta manera. Con las doce a mano serían varios minutos y no se propone.
4. **Por qué no contesta el servidor.** Pedrito dice *"Puede estar caído, o que desde aquí no lo dejen pasar."* `# REVISAR`: no está comprobado que ese servidor esté bloqueado desde Cuba; la línea solo dice que puede pasar. **Recomendación:** dejarla así, sin afirmar que lo bloquean; y si la persona prefiere no tocar el bloqueo, *"Esta noche no contesta. Puede pasar cualquier día."*
5. **El capítulo 9 con la cajita vacía.** Sin guardar, la cajita del capítulo 9 nunca tiene nada dentro. Propuesta para su spec (no está cambiada): E5, para comprobar la dirección en la cajita, se le escriben las palabras con la versión mínima de "Dos botones" (o se compara solo con Naranjita, que ya mira la cajita); E6, *"¿y la cajita?"* se queda en *"ya va vacía"*, y "La chapa entera" sigue, porque la chapa es la única copia antes de viajar; E11, "Las palabras viajan" es escribirlas sin guardar y volver a Conectar por cable. **Recomendación:** rehacer esas tres escenas de la spec 09 después de aprobar esta, y que el capítulo 9 dure algo menos (se quita el borrado).
6. **Rolando.** Su cajita tampoco abre esa noche. **Recomendación:** no cerrar su historia aquí; en el capítulo 9 puede decir que Pedrito ya se la dejó como la suya (una línea).
7. **El PIN se pone al conectar, no al crear** (minijuego 1, paso 2), porque en el programa real el PIN se pone con la app y pasando por el servidor (`# REVISAR`, sección 8.0). **Recomendación: así.** No cambia la duración.

### Imágenes necesarias (resumen)

- **IMG-001** · E2 · el taller por la mañana: dos placas como la de la portada y un cable, chapa, punzones y martillo; antebrazos de Pedrito (izquierda) y de Rolando con su taza (derecha); detrás, un trozo de pared con un clavo y un hueco libre.
- **`kit/calendario-pared`** *(kit)* · E2 · una hoja de calendario de pared vieja y amarillenta, cuadrícula vacía de 7 × 5, la semana empieza en domingo; una casilla (la primera de la tercera fila) marcada con un círculo de rotulador rojo oscuro y una pequeña marca de yema de dedo del mismo color pegada al círculo; sin año; fondo transparente.
- **IMG-002** · E7 · la carta de Rolando: su antebrazo por el borde derecho, la mano escribiendo a la luz de la lámpara, hoja sin letras, taza de peltre.
- **IMG-003** · E2 · fondo de "La chapa" (`-m`, `-f`, `-n`): la chapa en blanco en un tornillo de banco y las manos del jugador con punzón y martillo; nadie más en el cuadro.
- **IMG-004** *(kit)* · lámina: cajita de frente y de espaldas (la placa de la portada, sin cámara), cable USB-C corto, chapa en blanco, punzón, martillo.
- **IMG-005** · E8 · portada del capítulo 9, "El faro" (provisional): amanecer sobre el barrio con ventanas naranjas y un faro al fondo.
