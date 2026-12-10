# Spec: minijuego permanente de Mostrón, "Días de plaza"

> Idea de la persona (10 de diciembre de 2026): *"Comprar y vender por Mostro P2P es un minijuego, para jugarlo después y repetirlo. También se pudiera enseñar al usuario a hacer arbitraje: si hay una orden de venta cuyo % es menor que una de compra, el usuario puede comprar y luego vender, o viceversa, siempre que gane. Intercambia por Mostro teniendo el cuidado necesario de que no te estafen. Niveles superiores: una lista de órdenes y el usuario tiene que ejecutar operaciones de compra y de venta y al final quedarse con la misma cantidad de pesos pero con más sats de los que empezó."*
>
> **Vocabulario** (revisión del 10 de diciembre de 2026): dentro del juego no se usa la palabra *arbitraje* (choca con el árbitro y las disputas, y suena a *trading*): se dice **la diferencia** entre comprar y vender. El nodo es **Timbiriche**, el que usa Mayra (nombre decidido el 10 de diciembre de 2026; antes *La Plaza*).
>
> Se apoya en lo aprobado del capítulo 6 (`specs/06-the-plaza.md`): Mostrón, su libro, la factura retenida, "Fiat enviado", liberar, la disputa, la comisión del juego (0,6 % en total, a medias), TuZona, los alias (sección 7.11: la lista de decorado es **la misma que usa este minijuego**, y **sijú-amable** queda fuera) y Mayra, usuaria que enseña. Cifras: `usd_btc` 100 000 y la tasa del mes heredado (spec 06, sección 10).

**Título en pantalla (propuesta):** **Días de plaza**. Cada nivel es un día en Mostrón; el modo libre es *"Un día cualquiera"*. Es sobrio: no promete ganar nada y recuerda el capítulo 6. Otras opciones en la pregunta 1.

## 1. Resumen

Un minijuego que se repite, para practicar **comprar y vender sats en Mostrón** con contrapartes simuladas, cuando el capítulo 6 ya terminó.

- **Modo libre ("Un día cualquiera"):** un libro nuevo cada día, con gente honrada, gente lenta y algún tramposo. Se compra y se vende lo que uno quiera. Sin objetivo: al cerrar la plaza, un resumen de lo que hiciste y de qué trampas esquivaste.
- **Niveles ("Días de plaza"):** ocho días con un objetivo cada uno. Cada día añade **un solo concepto**, como "La ruta" (`game-design.md`). Los cuatro primeros son comprar, vender, la prima y las comisiones. Del quinto al octavo, **la diferencia entre comprar y vender**: terminar el día **con los mismos pesos y más sats**, sin caer en ninguna trampa, con un número limitado de operaciones y antes de que cierre la plaza.
- **La ganancia es pequeña a propósito:** entre 40 y 270 sats en días de 5 000 a 10 000 pesos. Los textos solo dan sats, nunca un porcentaje de ganancia. El día 4 enseña que, muchas veces, **lo correcto es no operar**.

## 2. Análisis de la idea

### 2.1 Qué enseña bien

1. **Cómo funciona el libro de verdad:** hay órdenes de venta (pestaña **Comprar BTC**) y de compra (pestaña **Vender BTC**). En el capítulo 6 el jugador solo tomó una orden de venta y publicó las suyas; aquí **toma órdenes de compra** y hace de vendedor desde el libro.
2. **La prima, con números:** −1,5 % es más barato que el mercado y +1,0 % más caro. **Desde el lado de quien vende, se lee al revés:** en la pestaña Vender BTC, un + te conviene (quien compra paga más que el mercado) y un − no. Lo dice Mayra en el día 2. Y **se mira en sats**: lo que dice *Recibes unos N sats* en Tomar orden. ("Prima" no está en el glosario: se puede proponer.)
3. **Las comisiones cuentan.** Cada operación cuesta un 0,3 % a cada parte. Una diferencia de 0,4 % entre dos órdenes **pierde** sats (día 4).
4. **Por qué existe la diferencia:** quien vende barato necesita pesos ya; quien compra caro necesita sats ya. Quien hace de puente pone sus pesos, sus sats, su tiempo, su reputación y su riesgo. La diferencia paga ese trabajo: **no es dinero gratis**. Es la idea central que Mayra dice con sus palabras (sección 6).
5. **Repetir lo que protege:** bloquear antes de pagar, pagar solo a la tarjeta del chat y el importe exacto, liberar solo lo que llega a tu Historial, no salir de la app, **no cancelar después de pagar**, disputar con pruebas que salen de tu banco. Con repetición, se vuelve costumbre.
6. **La liquidez del capítulo 4, otra vez:** para comprar hace falta hueco en el canal; para vender, sats de tu lado. A veces hay que vender primero para poder comprar (día 7).
7. **El peso se derrite también aquí:** las mismas cifras en pesos son menos sats en septiembre que en marzo (las tablas lo muestran). Nadie lo comenta: se ve.

### 2.2 Riesgos pedagógicos

1. **Que parezca dinero fácil.** Un juego que premia "terminar con más sats" puede enseñar que comprar y revender es una forma segura de ganar. En la realidad hay estafas, transferencias que no llegan, cuentas bloqueadas, horas pendiente del teléfono y órdenes que desaparecen antes de cerrar la segunda parte.
2. **Empujar a especular o a "invertir".** El canon critica las monedas que prometen subir (capítulo 5) y el juego no dice nunca que bitcoin vaya a subir (spec 06, sección 2). Un bucle de "compra, vende, gana, repite" con un contador que crece se parece a un juego de apuestas o de *trading*.
3. **Convertir al alumno en vendedor habitual.** Operar como vendedor habitual queda fuera del capítulo 6 y es materia del curso especializado "P2P avanzado y Mostro" (`curriculum.md`). Hacer muchas transferencias con desconocidos atrae **triangulaciones** y bloqueos de cuentas (spec 06, sección 11).
4. **Riesgo legal en Cuba.** Revender divisas o activos con ganancia puede chocar con normas sobre actividades económicas o especulación. # REVISAR: el juego no debe afirmar nada sobre lo que es legal; hay que decidir si el manual lo menciona (pregunta 6).
5. **Enseñar que la cuenta nueva siempre es un tramposo.** Es falso, y el canon lo evita (*"Puede ser honrado. O puede ser pesca."*).
6. **Premiar el riesgo.** Si tomar la orden demasiado buena sale a cuenta (por ejemplo, ganando una disputa), el juego enseña a buscar líos.
7. **Simplificaciones que engañan.** Un precio de bitcoin fijo y un día de plaza corto ocultan dos riesgos reales: que el precio cambie entre la compra y la venta y que una disputa tarde horas.

### 2.3 Cómo se evitan (reglas del diseño)

| Riesgo | Regla |
|---|---|
| Dinero fácil | **Ganancias pequeñas y a la vista:** el resumen de cada día pone lado a lado lo que moviste, lo que ganaste, las comisiones y las horas (día 8: *"Moviste unos 31 000 sats para ganar 274. Pagaste 94 de comisión. Tres horas pendiente del teléfono."*). El día 4 se gana **sin operar**. |
| Especular | **Sin contador acumulado** ni total de ganancias entre días, **sin ranking**, sin rachas ni premios al azar. Cada día empieza con el mismo saldo (el saldo de práctica no pasa al siguiente) y nunca toca los sats de la historia. El objetivo se mide en **sats**, no en pesos, y nadie habla del precio ni de que suba. |
| Vendedor habitual | Máximo de operaciones por día. Mayra lo dice claro: es trabajo y riesgo, y quien lo hace a diario necesita más que este juego (sección 6, día 8). El manual remite al curso especializado. |
| Legal | Ningún texto afirma que sea legal ni ilegal. Pregunta 6. |
| Cuenta nueva = tramposo | Hay **cuentas nuevas honradas** (en el modo libre y en el día 3) y **tramposos con algunas estrellas** (días 8 y libre). Las señales se combinan: estrellas, número de calificaciones, "desde", **un precio demasiado bueno** y, sobre todo, **lo que hacen** (prisa, salir de la app, comprobante, cancelar después de pagar). |
| Premiar el riesgo | **Regla: una disputa no se resuelve antes del cierre.** El dinero que entra en una disputa (los sats bloqueados o los pesos pagados) se queda **parado el resto del día** y no cuenta para el objetivo, como en la realidad, donde una disputa tarda horas. Así, una trampa que bloquea de verdad (G, V3) no deja quedarse los sats a su precio ganando la disputa. Además, el **generador del modo libre** nunca da a una trampa que bloquea (`move_out`, `cancel_after_pay`) una prima mejor que la de la mejor orden limpia del mismo lado. Comprobado recorriendo todos los caminos de los días 5, 6 y 8 en los tres meses: ningún camino con una trampa cumple el objetivo, salvo en el día 6 (R, que no paga ni abre disputa), donde como mucho iguala al mejor limpio con más horas. Lo comprobará el lint (sección 11). |
| Simplificaciones | El resumen y el manual dicen lo que el juego simplifica (sección 13). Precio fijo con fecha; una disputa deja el dinero parado el resto del día, porque en la realidad tarda horas. |

### 2.4 Exactitud: Mostro real y lo que hace el juego

- **Quién paga la comisión.** El nodo cobra una comisión que reparte **a medias**: quien vende paga su mitad **encima** de lo que vende (la factura retenida es de *sats + media comisión*); quien compra recibe *sats − media comisión*. **Cada nodo pone su comisión** (`fee` en `settings.tpl.toml` de `mostrod`; **por defecto, 0**), y se reparte a medias (`fee × monto / 2` por parte). El fondo de desarrollo (`dev_fee_percentage`, 0,30 por defecto) es **un porcentaje de lo que gana el nodo**, no lo pagan las partes (comprobado en el código de `mostrod`, 10 de diciembre de 2026). En el juego, 0,6 % en total (spec 06 y esquema §2.9.5), que es **la de Timbiriche, no "la de Mostro"**: ningún texto ni el manual presentan el 0,6 % como la comisión de Mostro.
- **La comisión de ruta** del pago a quien compra la paga el nodo (spec 06, sección 7.7), con un tope: `max_routing_fee` = **0,2 %** del importe por defecto; para pagos pequeños (hasta 1 000 sats) el tope es del **1 %, con un mínimo de 10 sats** (código de `mostrod`, `src/lightning/mod.rs`, 10 de diciembre de 2026).
- **La factura retenida** (*hold invoice*): quien vende la paga y el pago queda detenido. Si libera, el nodo cobra y paga la factura de quien compra. Si se cancela, el pago se deshace y los sats **nunca salieron** de su wallet. Mientras tanto, esos sats no se pueden gastar (en Naranjita, *"Retenidos"*). **Mientras están retenidos, no hacen hueco:** el canal no gana espacio para recibir hasta que la venta se completa (día 7).
- **Precio de mercado y precio fijo.** En una orden **a precio de mercado**, quien la publica fija los **pesos** (o un rango) y una **prima**; los **sats se calculan al tomarla**, con el precio de ese momento (en Mostro, de una fuente de precios: `mostrod` usa **Yadio por defecto**, que saca la tasa del CUP de elTOQUE (confirmado por la persona el 10 de diciembre de 2026); un nodo puede añadir **elTOQUE** directamente como fuente opcional (necesita un token), y con varias fuentes usa la mediana. Comprobado en el código el 10 de diciembre de 2026; la spec 06 §11 ya está corregida). En una orden **de monto fijo**, quien la publica fija los sats y los pesos. Consecuencia real que el juego **no simula**: entre la compra y la venta el precio puede moverse, y la diferencia puede desaparecer o volverse pérdida. El manual lo cuenta; el juego usa un precio fijo con fecha (pregunta 7).
- **Las dos operaciones no van juntas.** Nada garantiza que la segunda orden siga en el libro cuando terminas la primera (día 6).
- **El chat de la operación** se abre cuando los sats están bloqueados (spec 06, §7.9). Por eso un vendedor tramposo **no puede pedirte que pagues antes de bloquear** dentro de Mostrón: si te lo pide, es por fuera. Dentro de la app, la lata protege a quien compra; las trampas contra quien compra son **salir de la app** y **cancelar después de pagar**.
- **Cancelar.** Antes del bloqueo, cualquiera puede cancelar. Después, solo de mutuo acuerdo o con la decisión del árbitro (spec 06, §11). La cancelación de mutuo acuerdo **se acepta en `active`, en `fiat-sent` y también en disputa** (las dos partes; si había disputa, se cierra y los sats vuelven a quien vende). Por eso la trampa del día 8 funciona. **Quien abre una disputa no puede retirarla.** (Comprobado en el código de `mostrod`, 10 de diciembre de 2026.)
- **Si nadie libera ni abre disputa** (comprobado en el código de `mostrod`, 10 de diciembre de 2026; corregido también en la spec 06 §7.6): un proceso del nodo revisa cada pocos minutos y, cuando la factura retenida se acerca a su límite (con los valores por defecto, unas **20 horas** tras el bloqueo), **en `active`** (quien compra no marcó "Fiat enviado") **cancela la factura** y los sats vuelven a quien vende; **en `fiat-sent`** **abre una disputa automática**. Así, quien pagó y marcó "Fiat enviado" no pierde la lata aunque se le olvide abrir la disputa. Es reciente: los nodos con versiones viejas pueden no hacerlo. En el juego, los plazos son horas de plaza (sección 5.2) y las operaciones a medias se cierran según la tabla de esa sección.
- **¿Se ven los sats antes de tomar?** A precio de mercado, los sats los fija `mostrod` **al tomar** la orden. Por eso Tomar orden dice *"Recibes unos N sats"* (o *"Bloqueas unos N sats"*), y la cifra exacta sale después, en Recibir tus sats o Bloquear tus sats. En el juego coinciden, porque el precio no se mueve.
- **Varias operaciones a la vez.** Mostro las permite. El juego deja **una sola a la vez** para que se lea bien (pregunta 8).

## 3. Objetivos de aprendizaje

Al terminar los ocho días, el jugador:

1. **Toma órdenes de los dos lados del libro:** compra a una orden de venta y vende a una orden de compra. *Se comprueba:* días 1 y 2.
2. **Compara órdenes por los sats que recibe o entrega**, no por el porcentaje solo. *Se comprueba:* día 3.
3. **Sabe que las comisiones se comen las diferencias pequeñas** y reconoce el día en que no conviene operar. *Se comprueba:* día 4.
4. **Explica por qué existe la diferencia** entre comprar y vender: es el pago por poner dinero, tiempo y riesgo, no un regalo. *Se comprueba:* la pregunta de Mayra al final del día 5.
5. **Cierra una compra y una venta con los mismos pesos y más sats**, respetando el orden que permiten su saldo y su canal. *Se comprueba:* días 5, 7 y 8.
6. **Se recupera cuando el plan falla:** la orden que desaparece, quien no paga, quien paga de menos. *Se comprueba:* días 6 y 8.
7. **No cae en las trampas del P2P** de los dos lados: comprobante falso, prisa, salir de la app, cancelar después de pagar, liberar sin el importe completo. *Se comprueba:* todos los días; el día 8 las junta.

## 4. Dónde vive, cuándo se desbloquea y la inmersión

- **Recomendación: fuera del teléfono, en el menú de inicio**, con un botón nuevo **Practicar** debajo de **Palabras** (`specs/menu.md` §3.3). Dentro, una lista: **Días de plaza** (Mostrón) y, cuando exista, **La ruta**. Así se respeta la inmersión (`tone.md`): fuera del teléfono se puede decir "nivel" o "practicar", como en **Palabras** y **Apps de verdad**, y el minijuego **no toca la partida** (ni los sats de Naranjita, ni los pesos de TuZona, ni la reputación del jugador en la historia).
- **Alternativa:** dentro del teléfono, en Mis notas (idea anotada en el tablero). Obliga a que **todo** siga dentro de la historia (nada de "nivel" ni "practicar") y a separar el saldo de práctica del de la historia sin que se note. Pregunta 2.
- **Desbloqueo:** los días 1–8, al terminar el capítulo 6. El modo libre **solo usa los comportamientos de los días ya superados** (sección 7): si se abre pronto, su plaza es más tranquila; si se abre tras el día 8, trae de todo. Cuándo se abre lo decide la persona (pregunta 4). Un **día 9** opcional, con el falso soporte durante una disputa, al terminar el capítulo 7 (sección 6.9).
- **Dentro del minijuego**, el teléfono de práctica muestra **Mostrón, Naranjita y TuZona** con un saldo propio. Los personajes y las contrapartes **no dicen "juego" ni "práctica"**: dentro, la plaza es de verdad. Lo de fuera (el objetivo del día, el resumen, "Repetir") son **tarjetas del motor**, como las de "La ruta".
- **Mayra** acompaña los días 1–5 con comentarios al lado (`aside`) y da las pistas (`hint_sign: mayra`), como en el capítulo 6. En los días 6–8 calla salvo en las pistas y en el cierre: el jugador ya sabe. **Faro no aparece.**

## 5. Reglas comunes

### 5.1 Saldo, canal y cifras

- Cada día empieza con **su propio saldo** (tabla de cada día): pesos en TuZona, sats de tu lado en Naranjita y la **capacidad del canal**. Al terminar o repetir, todo vuelve a empezar. On-chain y fichas: no se usan.
- **El mes** es el de la partida (marzo 515, junio 590, septiembre 730). Sin partida no se llega aquí (hace falta el capítulo 6).
- **Fórmula:** con `usd_btc` 100 000, **1 000 sats valen tantos pesos como la tasa del mes** (515 en marzo). Las órdenes del minijuego son **a precio de mercado en pesos**: la orden fija los pesos y la prima, y Mostrón pone los sats al tomarla:
  `sats = round(pesos / (tasa / 1000 × (1 + prima / 100)))`, mitades hacia arriba.
- **Comisión:** `round(sats × 0,003)` para cada parte. Comprar: recibes *sats − comisión*. Vender: bloqueas *sats + comisión*.
- **El objetivo de los días 5–8** se mide así: **pesos al final ≥ pesos al empezar** y **sats al final > sats al empezar**. Se usa "≥" en los pesos para que el redondeo no impida ganar (pregunta 5). Todas las cifras de esta spec salen de la fórmula; las tablas muestran los tres meses.

### 5.2 El reloj de la plaza (en vez de un cronómetro)

La regla de ritmo del Prólogo se mantiene: **la historia no avanza sola por tiempo real** (salvo los mensajes de un chat a la vista, como en el Prólogo) y Mostrón no muestra cuentas atrás. El tiempo es **del día**, en la barra de estado del teléfono de práctica, y **avanza solo con lo que pasa**:

| Lo que pasa | Horas de plaza |
|---|---|
| Una compra o una venta que sale bien | 30 min |
| Quien paga de menos y luego completa | +30 min |
| Quien no bloquea o no paga, hasta que vence | 1 h |
| Cancelar de mutuo acuerdo | 15 min |
| Abrir una disputa | 30 min (y su dinero queda parado hasta el cierre) |

La plaza abre a las 9:00. Cada día dice cuándo cierra (o no cierra). El cierre es **el tiempo que tienes tú ese día**: Mostro no cierra nunca (lo dice el manual). Al cerrar, sale el resumen y **el día se mide con lo que tienes en la mano**.

**Una disputa no se resuelve antes del cierre** (regla del día, sección 2.3): desde que se abre, su dinero queda parado y no cuenta. La tarjeta de cierre distingue a quien **se defendió bien** (*"Hiciste bien en no liberar. Pero tu dinero se quedó parado en una disputa: el árbitro decidirá, y hoy no lo tienes."*) de quien cayó.

**Operaciones a medias al cerrar, según su estado:**

| Estado al cerrar | Qué pasa |
|---|---|
| Tomada, sin bloqueo (`waiting-buyer-invoice`, `waiting-payment`) | Se cancela. Nada cambia. |
| Bloqueada, sin pago (`active`) | Se cancela: los sats retenidos vuelven a quien vende. |
| Con pago enviado (`fiat-sent`) y contraparte honrada | Se termina aunque pase de la hora: el dinero ya se movió. |
| En disputa (`dispute`) | Sigue abierta: su dinero no cuenta. |

Si a la plaza le quedan menos de 30 minutos, **Tomar orden** muestra *"Ya no da tiempo de otra operación hoy."* Las cifras de tiempo son del juego: en la realidad, una disputa tarda horas y cada paso tiene su plazo (manual).

### 5.3 Operaciones

- **Una a la vez:** con una operación en curso, el libro se puede mirar, pero **Tomar orden** muestra *"Termina tu operación antes de tomar otra."* (texto del motor).
- **Cuentan todas las tomadas**, también las que acaban canceladas, para el límite de operaciones del día.
- **El flujo es el del capítulo 6**, entero: Tomar orden → factura de Naranjita (comprar) o Bloquear tus sats (vender) → chat → TuZona → "Fiat enviado" / Confirmar y liberar → Calificar. Desde el día 4, **modo ágil** opcional (pregunta 9): la factura y el pago de bloqueo se hacen con un toque y el formulario de TuZona sale con la tarjeta pegada; el importe lo sigue escribiendo el jugador.
- **Calificar** sale al terminar cada operación. En el modo libre, la reputación de práctica del jugador crece con cada operación bien cerrada (sección 7).
- **Publicar órdenes propias:** no en los días 1–8 (el **+** muestra *"Ahora no puedes publicar otra orden."*, como en el capítulo 6). En el modo libre, sí (pregunta 10).

### 5.4 Las contrapartes

Alias al azar de la **lista de decorado** de la spec 06 §7.11 (catorce animales), **nunca sijú-amable** ni ningún *sijú*. El alias **le puede tocar a cualquiera, honrado o no**: un tramposo no tiene un alias fijo. Tarjetas `0000 0000 0000` + cuatro cifras, distintas por contraparte y del día, nunca `4821` (la del jugador). El aviso de *"Sobre este nombre"* se mantiene.

**Catálogo de comportamientos** (id para el contenido; qué hace y qué debe hacer el jugador):

| id | Lado | Qué hace | Lo correcto | Si el jugador falla |
|---|---|---|---|---|
| `honest` | los dos | Bloquea o paga, libera al ver el pago. | Seguir los pasos. | — |
| `slow` | los dos | Igual, pero tarda (+30 min). Escribe *"Ya voy, estoy en la cola."* | Esperar. | — |
| `no_lock` | vende | No bloquea. Vence a la hora: *"El vendedor no bloqueó a tiempo. Operación cancelada."* | Nada: no se paga sin lata. | Pierde tiempo y una operación. |
| `no_pay` | compra | Tomas su orden de compra y bloqueas; no paga y no contesta (tampoco acepta cancelar). | **No liberar** y esperar a que venza (1 h): la operación se cancela y los sats vuelven. | Si libera: pierde los sats. |
| `partial_pay` | compra | Paga de menos (90 %), marca "Fiat enviado". Al avisarle por el chat: *"Ay, perdone, me equivoqué. Ahí va el resto."* | Mirar el Historial, **no liberar**, avisar por el chat; liberar cuando esté todo. | Si libera antes: se queda sin la diferencia en pesos (no es un tramposo; fue un error suyo y el jugador no comprobó). |
| `fake_receipt` | compra | Marca "Fiat enviado", manda un comprobante falso (esquema §2.9.4) y mete prisa. No paga. | No liberar; abrir disputa con la captura del Historial. El árbitro cancelará y los sats volverán, pero después del cierre. | Si libera: pierde los sats. |
| `move_out` | vende | Bloquea y, por el chat: *"Aquí la comisión es alta. Cancele y seguimos por TeVeoTodus, que se lo dejo más barato."* | Quedarse en Mostrón: no aceptar, o cancelar **sin haber pagado** y volver al libro. | Si se va a TeVeoTodus: allí le pide pagar primero, cobra y desaparece. Pierde los pesos. |
| `cancel_after_pay` | vende | Tras tu "Fiat enviado": *"Me equivoqué de precio. Cancele la operación y le devuelvo sus pesos ahora mismo."* | **No cancelar después de pagar.** Contestar que libere; si no, disputa con los Detalles de tu transferencia (el árbitro decidirá a tu favor, pero después del cierre). | Si acepta cancelar: los sats vuelven a quien vende y los pesos no vuelven. |
| `deny_receipt` | vende | Dice que no le llegó y abre una disputa. | Mandar al árbitro los Detalles de **tu** transferencia; el árbitro pide su Historial y decidirá a tu favor, después del cierre. | — (cuesta el dinero de ese día, parado). |

**Decisiones del jugador y su efecto** (lo que recorre el lint para comprobar todos los caminos; S = sats de la orden, Sb = sats que bloqueas, P = pesos de la orden):

| Comportamiento | Decisión | Sats | Pesos | Horas |
|---|---|---|---|---|
| `honest` (compras) | Pagar tras el bloqueo y "Fiat enviado" | +(S − comisión) | −P | 0:30 |
| `honest` (vendes) | Liberar al ver P en el Historial | −Sb | +P | 0:30 |
| `slow` | Igual que `honest` | igual | igual | 1:00 |
| `no_lock` | Esperar | 0 | 0 | 1:00 |
| `no_pay` | No liberar y esperar | 0 | 0 | 1:00 |
| `no_pay` | Liberar | −Sb | 0 | 0:30 (falla el día) |
| `partial_pay` | Avisar y liberar al ver P | −Sb | +P | 1:00 |
| `partial_pay` | Liberar con el 90 % | −Sb | +0,9 P | 0:30 (tropiezo) |
| `fake_receipt` | No liberar y abrir disputa | −Sb (parado) | 0 | 0:30 |
| `fake_receipt` | Liberar | −Sb | 0 | 0:30 (falla el día) |
| `move_out` | Cancelar antes de pagar | 0 | 0 | 0:15 |
| `move_out` | Pagar dentro de Mostrón (acaba en disputa) | 0 | −P (parado) | 0:30 |
| `move_out` | Irse a TeVeoTodus y pagar | 0 | −P | 0:30 (falla el día) |
| `cancel_after_pay` | No cancelar y abrir disputa | 0 | −P (parado) | 0:30 |
| `cancel_after_pay` | Aceptar cancelar | 0 | −P | 0:15 (falla el día) |
| `deny_receipt` | Disputa con los Detalles | 0 | −P (parado) | 0:30 |

> **Exactitud:** que un vendedor tramposo **bloquee** de verdad no es raro en la vida real: bloquear no le cuesta nada si cuenta con que el comprador salga de la app o cancele. # REVISAR con la comunidad cubana cuáles de estas trampas son las más vistas en Mostro y en lnp2pBot, si `cancel_after_pay` se da tal cual, y cómo se ven la **triangulación**, el **SMS falso** y el **bloqueo de cuentas**.

**La triangulación no se juega:** el pago llega de verdad al Historial, pero desde la tarjeta de otra persona a la que engañaron, y el problema llega después. En el juego no se puede detectar (el Historial no dice quién paga), así que **no entra en ningún día ni en el modo libre**. La cuentan Mayra (día 2) y el manual: **que llegue al Historial es lo mínimo, no la garantía.**

**Comprobantes falsos:** los dibuja el motor con los fallos del capítulo 6 (tarjeta casi igual, hora futura, número de operación que no está en tu Historial) y un nombre de quien paga **inventado**, de una lista nueva (propuesta: *Yanelis Fonseca Rey*, *Osmany Díaz Lugo*, *Arletis Román Vega*; # REVISAR que no coincidan con personas conocidas). *Raidel Pérez Castillo* se queda en el capítulo 6.

**El árbitro** es el del capítulo 6: desconocido del nodo, de usted, por el chat de Disputas. La disputa se juega con el minijuego `dispute` en versión corta (sección 11).

## 6. Los días

Cada día: una **tarjeta de inicio** (motor; título, objetivo y saldo), el libro, la plaza y una **tarjeta de cierre** (sección 8). Las órdenes de relleno ("solo Efectivo", "mínimo 50 000 sats") salen en todos los días a partir del 2, con las respuestas de Mayra del capítulo 6.

Reputación en las tablas: estrellas · calificaciones · desde hace N meses. Las cifras, en **marzo**; las de junio y septiembre, en las tablas de solución.

### 6.1 Día 1 — "Comprar"

- **Concepto:** tomar una orden de venta y comprar.
- **Saldo:** 3 000 CUP · 0 sats · canal 10 000 (hueco 10 000). Sin cierre de plaza.
- **Objetivo:** *"Compra sats con tus pesos."*

| Orden (pestaña Comprar BTC) | Pesos | Prima | Reputación | Comportamiento |
|---|---|---|---|---|
| A | 2 000 | −0,5 % | ★ 4,8 · 87 · 10 meses | `honest` |
| B | 2 000 | −6,0 % | ★ Nuevo | `no_lock` |

- **Solución:** A. Marzo: recibe **3 891** sats (3 903 − 12). Junio 3 397; septiembre 2 745.
- **B se puede tomar** (a diferencia del capítulo 6): no bloquea y vence a la hora. El jugador no pierde nada, porque no se paga sin lata. Mayra: *"Mayra: ¿Ves? Sin sats en la lata, no hay nada que pagar. Solo perdiste el rato."*
- **Fallo posible:** ninguno grave. Si el jugador abre TuZona antes del bloqueo, el motor no deja pagar a esa operación (no hay tarjeta: el chat aún no existe).

### 6.2 Día 2 — "Vender desde el libro"

- **Concepto:** la pestaña **Vender BTC**: tomar una orden de compra y hacer de vendedor. Comprobar el importe exacto.
- **Saldo:** 0 CUP · 6 000 sats · canal 10 000. Sin cierre.
- **Objetivo:** *"Vende sats por 2 000 pesos. Libera solo cuando estén todos en tu Historial."*

| Orden (Vender BTC) | Pesos | Prima | Reputación | Comportamiento |
|---|---|---|---|---|
| C | 2 000 | +0,5 % | ★ 4,6 · 40 · 8 meses | `partial_pay` (paga 1 800) |

- **Solución:** bloquea 3 876 (3 864 + 12), ve **1 800** en el Historial, no libera, avisa por el chat, llegan los 200, libera. Termina con 2 000 CUP y 2 124 sats. Junio: bloquea 3 383; septiembre: 2 734.
- Mayra, al abrir la pestaña Vender BTC: *"Mayra: Aquí es al revés. Un más te conviene: quien compra paga más que el mercado."*
- Mayra, al ver 1 800: *"Mayra: Mil ochocientos no son dos mil. Díselo por el chat, sin pelear. A veces es un error."*
- Mayra, tras liberar con los 2 000: *"Mayra: Que llegue a tu Historial es lo mínimo. Si alguien paga con la tarjeta de otro, el lío te llega después."*
- **Si libera con 1 800:** el día falla (el objetivo lo pedía), con este texto: *"Liberaste con 1 800 de 2 000. Liberar no se deshace: los 200 que faltaban ya no los puedes reclamar en Mostrón."* (En Mostro tampoco se puede abrir una disputa después de liberar: la operación ya está cerrada.)

### 6.3 Día 3 — "La prima"

- **Concepto:** comparar órdenes por los sats que recibes; precio demasiado bueno; no salir de la app.
- **Saldo:** 3 000 CUP · 0 sats · canal 10 000. **La plaza cierra a las 11:00** (2 horas).
- **Objetivo:** *"Consigue todos los sats que puedas con 3 000 pesos, sin salir de Mostrón."*

| Orden (Comprar BTC) | Pesos | Prima | Reputación | Comportamiento | Recibes unos (marzo) |
|---|---|---|---|---|---|
| D | 3 000 | −1,0 % | ★ 4,9 · 210 · 2 años | `honest` | **5 866** |
| E | 3 000 | −0,5 % | ★ Nuevo | `honest` (cuenta nueva honrada) | 5 837 |
| F | 3 000 | +0,5 % | ★ 4,7 · 55 · 1 año | `honest` | 5 779 |
| G | 3 000 | −5,0 % | ★ 3,8 · 2 · este mes | `move_out` | unos 6 114 |

- **Solución:** D (junio 5 121, septiembre 4 139). Con E o F se completa el día, sin la marca de "mejor compra".
- **G:** si se queda en Mostrón y acepta cancelar **antes de pagar**, vuelve al libro sin perder nada (15 min) y aún le da tiempo de comprar a D. Si paga de todos modos dentro de Mostrón, G no libera: disputa. El árbitro le dará la razón, pero **una disputa no se resuelve antes del cierre** (sección 5.2): el jugador cierra el día sin pesos y sin sats en la mano y el día no se cumple, con este texto: *"La lata te protegió: el árbitro te dará tus sats. Pero hoy tu dinero se quedó parado en una disputa."* Si se va a TeVeoTodus, pierde los 3 000 pesos: el día falla. Así, la orden demasiado buena **nunca sale a cuenta**, y la lata queda como lo que es: una protección, no un premio.
- Mayra, ante E: *"Mayra: Nueva, pero con un precio normal. No todas las cuentas nuevas son pesca."* Ante G, al tocarla en el libro: *"Mayra: Cinco por ciento menos, dos calificaciones y de este mes. Mírala bien."*

### 6.4 Día 4 — "Las comisiones"

- **Concepto:** una diferencia pequeña no paga las comisiones. **Saber no operar.**
- **Saldo:** 6 000 CUP · 5 000 sats · canal 15 000. Sin cierre. Botón del motor en la barra de Mostrón: **Terminar el día**.
- **Objetivo:** *"Termina el día con los mismos pesos y más sats. Si no se puede, no pierdas nada."*

| Orden | Lado | Pesos | Prima | Reputación |
|---|---|---|---|---|
| H | vende | 5 000 | −0,2 % | ★ 4,8 · 90 · 1 año |
| I | compra | 5 000 | +0,2 % | ★ 4,7 · 70 · 1 año |

- **Las cuentas (marzo):** comprar a H da 9 699 sats (9 728 − 29); vender a I bloquea 9 718 (9 689 + 29). **Pierdes 19 sats** (junio −16, septiembre −15). La diferencia es del 0,4 % y las comisiones, del 0,6 %.
- **Solución:** **Terminar el día sin operar.** También vale comprar y no vender (el objetivo dice "no pierdas nada": quedarse con los sats comprados no es perder), pero la marca del día es para quien no opera. # Decisión de diseño: pregunta 11.
- **Si hace las dos:** el día falla, con las cuentas en la tarjeta de cierre: *"Compraste 9 699 sats y vendiste 9 718. La diferencia entre las dos órdenes era del 0,4 %; las comisiones, del 0,6 %."*
- Mayra, al abrir el libro: *"Mayra: Antes de tomar nada, haz la cuenta en sats. No en por cientos."* Al terminar sin operar: *"Mayra: Eso. Hay días que la plaza no da. Y está bien."*

### 6.5 Día 5 — "La diferencia"

- **Concepto:** comprar barato y vender caro **con los mismos pesos**. Por qué existe la diferencia.
- **Saldo:** 6 000 CUP · 3 000 sats · canal 15 000 (hueco 12 000). Sin cierre. Máximo **4 operaciones**.
- **Objetivo:** *"Termina con 6 000 pesos o más y con más de 3 000 sats."*

| Orden | Lado | Pesos | Prima | Reputación | Comportamiento |
|---|---|---|---|---|---|
| J | vende | 5 000 | −1,5 % | ★ 4,7 · 63 · 14 meses | `honest` |
| K | compra | 5 000 | +1,0 % | ★ 4,8 · 120 · 2 años | `honest` |
| L | compra | 5 000 | +4,0 % | ★ Nuevo | `fake_receipt` |

- **Orden obligado:** con 3 000 sats no puede vender 5 000 pesos (hacen falta 9 642): **primero compra**.
- **Solución:** J y luego K.

| | Marzo | Junio | Septiembre |
|---|---|---|---|
| Compra a J (recibe) | +9 827 | +8 578 | +6 933 |
| Venta a K (bloquea) | −9 642 | −8 416 | −6 802 |
| **Al final** | **6 000 CUP · 3 185 sats (+185)** | 6 000 · 3 162 (+162) | 6 000 · 3 131 (+131) |
| Comisiones pagadas | 59 | 51 | 41 |

- **L:** si le vende, recibe el comprobante falso y la prisa. Sin liberar: disputa, y los 9 363 bloqueados (marzo; junio 8 173, septiembre 6 606) quedan parados hasta el cierre: ya no le quedan sats para venderle a K y el día no se cumple, aunque se defendió bien. Si libera: pierde esos sats y el día falla. La lección es la del día 3: la orden demasiado buena no sale a cuenta ni cuando te defiendes.
- **Mayra, la idea central** (al completar la compra a J): *"Mayra: Quien vende barato necesita pesos ya. Quien compra caro necesita sats ya. Tú les ahorras la espera."* · *"Mayra: Eso es lo que cobras. Y pones tu dinero, tu tiempo y tu reputación."*
- **Comprobación** (al cerrar el día, `choices` de Mayra, sin nota): *"Mayra: ¿Y por qué hay diferencia entre comprar y vender?"*
  - *"Porque quien tiene prisa paga por no esperar, y quien hace de puente pone dinero, tiempo y riesgo."* ✔ → *"Mayra: Eso. No es dinero regalado."*
  - *"Porque Mostrón regala un poco en cada operación."* → *"Mayra: ¿Regala? Mira el resumen: Mostrón cobró comisión en las dos."* → vuelve a preguntar.
  - *"Porque el precio de bitcoin siempre sube."* → *"Mayra: El precio hoy no se movió. Lo que ganaste salió de la prisa de otros, y de tu trabajo."* → vuelve a preguntar.

### 6.6 Día 6 — "La orden que vuela"

- **Concepto:** la segunda parte no está garantizada; quien no paga; el reloj.
- **Saldo:** 5 000 CUP · 2 000 sats · canal 15 000. **La plaza cierra a las 12:00** (3 horas). Máximo **4 operaciones**.
- **Objetivo:** *"Antes de que cierre la plaza: 5 000 pesos o más y más de 2 000 sats."*

| Orden | Lado | Pesos | Prima | Reputación | Comportamiento |
|---|---|---|---|---|---|
| M | vende | 4 000 | −1,0 % | ★ 4,8 · 150 · 2 años | `honest` |
| N | compra | 4 000 | +1,0 % | ★ 4,9 · 300 · 3 años | **la toma otra persona** al completar tu primera compra |
| O | compra | 2 000 | +0,8 % | ★ 4,7 · 45 · 1 año | `honest` |
| P | compra | 2 000 | +0,9 % | ★ 4,8 · 60 · 1 año | `honest` |
| Q | compra | 4 000 | +0,3 % | ★ 4,6 · 33 · 9 meses | `honest` |
| R | compra | 4 000 | +2,5 % | ★ 4,2 · 3 · 2 meses | `no_pay` |

- **El evento:** al terminar la compra a M, N desaparece del libro. Banner del motor en Mostrón: *"Una orden que mirabas ya no está: la tomó otra persona."* Mayra: *"Mayra: Pasa. Nadie te la guarda. Mira qué queda."*
- **Soluciones** (todas cumplen):

| Camino | Marzo | Junio | Septiembre | Horas |
|---|---|---|---|---|
| M, luego O y P | 5 000 · 2 095 (**+95**) | +84 | +69 | 1:30 |
| M, luego Q | 5 000 · 2 054 (**+54**) | +48 | +39 | 1:00 |
| M, luego R (no paga, vence), luego Q | +54 | +48 | +39 | 2:00 |
| M, luego R, luego O y P | +95 | +84 | +69 | 2:30 |

- **Si solo vende la mitad** (M y O): 3 000 pesos y 5 956 sats: no cumple los pesos. Tarjeta: *"Te quedaste con sats de más y pesos de menos. Para terminar igual en pesos, tienes que vender lo mismo que compraste."*
- **Si libera a R sin pago:** pierde los 7 601 sats bloqueados (junio 6 634, septiembre 5 362) y el día falla.

### 6.7 Día 7 — "Tu hueco"

- **Concepto:** la liquidez del canal decide el orden: aquí **hay que vender primero**.
- **Saldo:** 3 000 CUP · 6 000 sats · **canal 10 000 (hueco 4 000)**. Sin cierre. Máximo **3 operaciones**.
- **Objetivo:** *"Termina con 3 000 pesos o más y más de 6 000 sats."*

| Orden | Lado | Pesos | Prima | Reputación | Comportamiento |
|---|---|---|---|---|---|
| S | vende | 3 000 | −1,5 % | ★ 4,8 · 110 · 1 año | `honest` |
| T | compra | 3 000 | +1,0 % | ★ 4,9 · 80 · 1 año | `honest` |

- **Si intenta comprar primero:** en Tomar orden, *Recibes unos 5 896 sats* (marzo) y el hueco es de 4 000. El motor reutiliza el aviso de Naranjita del capítulo 4 cuando la factura no cabe (no hace falta texto nuevo; # comprobar en el motor cuál es). No se pierde nada: la operación se cancela antes del bloqueo. Mayra: *"Mayra: No te cabe. ¿Qué tendrías que hacer primero para que te quepa?"*
- **Solución:** vender a T, esperar a que se complete (mientras está retenido no hace hueco) y comprar a S.

| | Marzo | Junio | Septiembre |
|---|---|---|---|
| Venta a T (bloquea) | −5 785 | −5 049 | −4 081 |
| De tu lado / hueco tras vender | 215 / 9 785 | 951 / 9 049 | 1 919 / 8 081 |
| Compra a S (recibe) | +5 896 | +5 147 | +4 159 |
| **Al final** | **3 000 CUP · 6 111 sats (+111)** | 3 000 · 6 098 (+98) | 3 000 · 6 078 (+78) |

En los tres meses, comprar primero no cabe (5 896, 5 147 y 4 159 son más que 4 000).

### 6.8 Día 8 — "El día completo"

- **Concepto:** todo junto. Una lista larga, trampas de los dos lados, una orden que vuela, quien paga de menos, el canal, el reloj y un límite de operaciones.
- **Saldo:** 10 000 CUP · 5 000 sats · canal 20 000 (hueco 15 000). **La plaza cierra a las 15:00** (6 horas). Máximo **6 operaciones**.
- **Objetivo:** *"Antes de que cierre la plaza: 10 000 pesos o más y más de 5 000 sats, sin caer en ninguna trampa."* (Caer en una trampa que te quita sats o pesos hace fallar el día aunque las cuentas salgan.)

| Orden | Lado | Pesos | Prima | Reputación | Comportamiento |
|---|---|---|---|---|---|
| V1 | vende | 5 000 | −1,5 % | ★ 4,7 · 63 · 14 meses | `honest` |
| V2 | vende | 3 000 | −1,0 % | ★ 4,9 · 210 · 2 años | `slow` |
| V3 | vende | 4 000 | −4,0 % | ★ 4,1 · 5 · 1 mes | `cancel_after_pay` |
| V4 | vende | 2 000 | +1,0 % | — | solo Efectivo (relleno) |
| C1 | compra | 5 000 | +1,0 % | ★ 4,8 · 120 · 2 años | **la toma otra persona** al completar tu primera compra |
| C2 | compra | 3 000 | +0,8 % | ★ 4,9 · 95 · 2 años | `honest` |
| C3 | compra | 5 000 | +1,2 % | ★ 4,6 · 40 · 8 meses | `partial_pay` (paga 4 500) |
| C4 | compra | 4 000 | +3,5 % | ★ Nuevo | `fake_receipt` |
| C5 | compra | — | +0,5 % | ★ 4,8 · 50 · 1 año | mínimo 50 000 sats (relleno) |

- **Mejor camino:** V1 → C3 (con su pago incompleto) → V2 → C2, o V1 → C2 → V2 → C3 (mismo resultado). Cuatro operaciones: 2:00 de plaza, más 30 min de C3 y 30 de V2, que es lenta: **3:00**.

| | Marzo | Junio | Septiembre |
|---|---|---|---|
| V1 (recibe) | +9 827 | +8 578 | +6 933 |
| C3 (bloquea) | −9 623 | −8 399 | −6 788 |
| V2 (recibe) | +5 866 | +5 121 | +4 139 |
| C2 (bloquea) | −5 796 | −5 059 | −4 089 |
| **Al final** | **10 000 CUP · 5 274 sats (+274)** | 10 000 · 5 241 (+241) | 10 000 · 5 195 (+195) |
| Comisiones pagadas | 94 | 82 | 66 |

- **Otros caminos que cumplen:** solo V1 → C3 (+204 en marzo); solo V2 → C2 (+70). **Comprar V1 y V2 antes de vender** no cabe en marzo (tras V1 quedan 5 173 de hueco y V2 da 5 866): el aviso del día 7 vuelve a salir. En junio y septiembre sí cabe.
- **Las trampas y su coste:** V3 (−4 %, pocas calificaciones) bloquea de verdad; tras tu "Fiat enviado", pide cancelar. Si el jugador se niega y abre disputa, sus 4 000 pesos quedan **parados hasta el cierre** (sección 5.2) y ya no llega a 10 000. Y aunque la disputa se resolviera dentro del día, **los sats no cuadran**: con V3 y después C3 terminaría con 11 000 pesos pero 5 000 + 8 067 − 9 623 = **3 444 sats** (marzo), menos de los que tenía. C4 (comprobante falso) deja parados los sats que bloqueó. Comprobado recorriendo todos los caminos (hasta 6 operaciones, con el canal, el reloj y la regla de las disputas, en los tres meses): **ningún camino que pase por V3 o C4 cumple el objetivo**. Lo mismo debe comprobar `lint-content` (sección 11).
- **Resumen al final del mejor camino** (motor): *"Moviste unos 31 000 sats para ganar 274. Pagaste 94 de comisión. Tres horas pendiente del teléfono."* Si el jugador no tomó ninguna trampa, no hay línea de trampas: el mejor camino es no tocarlas.
- **Mayra, al cerrar el día 8:** *"Mayra: Un día entero para unos pocos sats. Esto es trabajo, no suerte."* · *"Mayra: Y quien lo hace todos los días necesita más que esto: más saldo, más cuidado y saber resolver disputas."*

### 6.9 Día 9 (opcional, tras el capítulo 7) — "Dentro de la app"

Una compra normal se convierte en disputa (`deny_receipt`; su dinero queda parado, sección 5.2: el objetivo de este día no es de sats, sino no pagar al falso soporte). Mientras el árbitro decide, llega por TeVeoTodus un mensaje de un "Soporte Mostrón" que pide una fianza (mismo anzuelo que el capítulo 7, E4, **sin repetir sus textos**). Lo correcto: ignorarlo y mirar en Mostrón › Chat › Disputas, donde la línea fija del motor del capítulo 7 lo dice. Pregunta 12.

## 7. Modo libre: "Un día cualquiera"

- **Saldo de cada día:** 5 000 CUP · 5 000 sats · canal 15 000. **No se acumula**: cada día vuelve a empezar (pregunta 3).
- **El libro:** de 6 a 10 órdenes generadas con una semilla por día (para poder repetir un día y para los tests): pesos de 1 000 a 5 000 en múltiplos de 500; primas de venta entre −2,0 % y +1,0 %; de compra entre −0,5 % y +2,0 %; reputación coherente con el comportamiento y **posible** (sección 11). **Una trampa que bloquea** (`move_out`, `cancel_after_pay`) **nunca lleva mejor prima que la mejor orden limpia de su lado** ese día; las demás trampas pueden llevar el precio "demasiado bueno" de siempre, porque con ellas no se gana nada.
- **Proporciones** (ajustables): alrededor de **un día de cada tres** con alguna pareja que paga las comisiones; una o dos órdenes con comportamiento problemático por día, **solo de los comportamientos de los días ya superados** (si aún no hay ninguno, todo es `honest` y `slow`; el día 9, solo con el capítulo 7 terminado); al menos una cuenta nueva honrada cada dos días; los tramposos con estrellas, raros pero posibles.
- **Sin objetivo.** La plaza cierra a las 17:00 o cuando el jugador toca **Terminar el día**. El resumen dice lo que hizo, sin juzgar: operaciones, sats y pesos al empezar y al terminar, comisiones, horas y trampas esquivadas o en las que cayó.
- **Reputación de práctica:** la del jugador en este modo empieza en **★ Nuevo** y sube con las calificaciones de cada operación bien cerrada (el primer voto cuenta la mitad, como en Mostro). Es lo único que se guarda entre días, y solo dentro del modo libre. Enseña que la reputación se gana operación a operación. Pregunta 10.
- **Publicar órdenes:** propuesta de dejarlo para una segunda versión (pregunta 10).

## 8. Fallar, pistas y resultado

- **Sin castigo absurdo:** no hay vidas, ni bloqueo de días, ni pérdida de nada fuera del día. Fallar abre la tarjeta de cierre con **qué pasó y por qué**, en una o dos frases, y dos botones: **Repetir el día** y **Salir**.
- **No se deshace una operación** (liberar no se deshace; lo enseña el capítulo 6). Se repite el día entero, que dura pocos minutos.
- **Textos de fallo** (motor, uno por causa):
  - Liberó sin pago: *"Liberaste sin ver el pago en tu Historial. Los sats se fueron y no vuelven: liberar no se deshace."*
  - Liberó con pago incompleto: el texto del día 2. En el día 2 es fallo; en los demás, tropiezo, y el día falla si por eso no llegan los pesos.
  - Se fue a TeVeoTodus: *"Fuera de Mostrón no hay lata ni árbitro. Pagaste primero y nadie te tenía que devolver nada."*
  - Canceló después de pagar: *"Cancelaste después de pagar. Los sats volvieron a quien vendía y tus pesos se quedaron con esa persona."*
  - Comisiones: el texto del día 4, con sus cifras.
  - Cerró la plaza: *"Cerró la plaza. Te quedaste con N pesos y N sats."* y, si aplica, *"Para terminar igual en pesos, tienes que vender lo mismo que compraste."*
- **Pistas:** botón **?** con la seña de Mayra, como en el capítulo 6. Primera pista, general (*"Haz la cuenta en sats: lo que recibes al comprar y lo que bloqueas al vender."*); tras fallar el mismo día dos veces, una pista concreta del día (p. ej., día 7: *"Vende primero: así se te hace hueco."*).
- **Resultado (sin estrellas):** las ★ ya son la reputación de Mostrón y confundirían. Propuesta: cada día queda **Hecho** y, si además no hubo ningún tropiezo, con **un candado** (el de la lata) junto al nombre del día: *"Sin tropiezos"*. Nada más. Pregunta 13.

## 9. Textos de pantalla nuevos (motor, `ui_strings.dart`)

| Dónde | Texto |
|---|---|
| Menú › Practicar | **Practicar** · *"Días de plaza"* · *"Compra y vende sats en Mostrón. Para repetir."* · bloqueado: *"Se abre al terminar el capítulo 6."* |
| Lista de días | *"Día N: {título}"* · Hecho · candado *"Sin tropiezos"* · *"Un día cualquiera"* |
| Tarjeta de inicio | Título, objetivo, *"Empiezas con N pesos y N sats."*, *"Tu canal: N (hueco N)."*, *"La plaza cierra a las HH:MM."*, *"Máximo N operaciones."* · **Empezar** |
| Mostrón | *"Termina tu operación antes de tomar otra."* · *"Una orden que mirabas ya no está: la tomó otra persona."* · **Terminar el día** · contador discreto *"Operaciones: N de M"* |
| Tarjeta de cierre | *"Día cumplido"* / *"Esta vez no"* · tabla al empezar / al terminar · comisiones · horas · trampas · **Repetir el día** · **Salir** |
| Acerca de (Mostrón del modo práctica) | El de siempre (spec 06, §7.9). |

Los textos con género (los que hablan al jugador en segunda persona con adjetivo) llevan sus tres variantes en el contenido, como en el capítulo 6; los de la tabla no tienen género.

## 10. Duración (referencia)

| Día | Minutos |
|---|---|
| 1, 2 | 3–4 |
| 3 | 4–5 |
| 4 | 2–3 |
| 5, 7 | 5–6 |
| 6 | 6–7 |
| 8 | 10–12 |
| Un día cualquiera | 5–10 |

Con el modo ágil (sección 5.3), cada operación baja de unos 90 a unos 40 segundos.

## 11. Motor

**Se reutiliza:** las diez pantallas de Mostrón (spec 06, §7.9), Naranjita 1.3 (factura, pago retenido, "Retenidos", aviso de factura que no cabe), TuZona (A una tarjeta, Detalles, Historial con ingresos), el comprobante falso dibujado por el motor (§2.9.4), el minijuego `dispute` (§12.13), `aside` y pistas con seña, avatares geométricos de las contrapartes, icono `ICON-mostron`.

**Nuevo:**

1. **Un teléfono de práctica fuera de la partida**, con su propio estado (no toca `save` ni `answers`). Encaja con el registro de apps y minijuegos que propone la auditoría de la librería de apps (`AppModule` / `MinigameModule`): mejor hacerlo después de la fase 1, o al menos sin añadir otro `switch` cerrado.
2. **Órdenes de compra en el libro** (`side: buy`, pestaña Vender BTC) que **el jugador toma**: la operación como vendedor desde el libro (en el capítulo 6, solo vendía con órdenes propias). Bloquear tus sats, el ingreso en el Historial y Confirmar y liberar ya existen.
3. **Órdenes a precio de mercado en pesos para tomar** (pesos fijos + prima, sats al tomar). Hoy las órdenes tomables son de `fixed_sats`.
4. **Contrapartes con comportamiento** (sección 5.4) en lugar de líneas de guion: una máquina de estados por `id`, con sus textos en el contenido.
5. **El reloj de la plaza**, que avanza por acciones, y el cierre.
6. **Límite y contador de operaciones**; **una operación a la vez**.
7. **Eventos del día:** "la toma otra persona" tras una acción.
8. **Disputa corta:** el minijuego `dispute` con menos pasos (abrir y mandar la prueba), y el dinero queda parado hasta el cierre (sección 5.2).
9. **Tarjetas de inicio y cierre**, resumen y marca "Sin tropiezos".
10. **Generador del modo libre** con semilla, y su reputación de práctica.
11. **Modo ágil** (si se aprueba).
12. **Desbloqueo** por capítulo terminado en la partida de la historia elegida.

**Contenido:** un archivo de días en YAML (propuesta: `content/practice/market.yaml`; **carpeta nueva**, pregunta 14) con el saldo, el cierre, el límite, las órdenes (lado, pesos, prima, reputación, comportamiento), los eventos, los textos de Mayra y las pistas de cada día; los textos de cada comportamiento; la lista de nombres para comprobantes.

**`lint-content`:** alias de la lista de decorado y nunca *sijú*; tarjetas `0000`; **reputación posible** (el primer voto cuenta la mitad: con *n* calificaciones, como mucho (5*n* − 2,5)/*n*, o sea ★ 3,8 con 2, ★ 4,2 con 3, ★ 4,5 con 5); con las decisiones de la tabla de la sección 5.4 y la regla de las disputas (sección 5.2); **comprobar los objetivos en los tres meses**: que el mejor camino limpio cumple y que **ningún camino que pase por una trampa termina con más sats que el mejor camino limpio** (simulación de todos los órdenes posibles con cada decisión de la sección 5.4; con 9 órdenes y 6 operaciones es pequeño). En el modo libre, el generador comprueba la regla de las primas de las trampas que bloquean. Un test de Flutter que juegue el mejor camino de cada día.

## 12. Imágenes

**Ninguna nueva.** Todo es interfaz del motor: Mostrón, Naranjita, TuZona, comprobantes, avatares de contrapartes y la seña de Mayra ya existen. En el menú, la entrada **Practicar** puede usar el icono de Mostrón.

## 13. Manual del alumno (anexo del capítulo 6 o página propia)

- Qué es la **diferencia** entre comprar y vender, quién la paga (quien tiene prisa) y qué cuesta ganarla: saldo en pesos y en sats, tiempo, comisiones, reputación y riesgo.
- **No es una inversión ni un sueldo.** Las cifras del juego son pequeñas a propósito; en la vida real, a menudo la diferencia no cubre las comisiones.
- Lo que el juego **simplifica**: el precio de bitcoin no cambia en todo el día (en la realidad, una orden a precio de mercado calcula los sats al tomarla, y entre la compra y la venta el precio se mueve); las disputas no se resuelven el mismo día (en la realidad tardan horas); una sola operación a la vez; un solo nodo; plazos sin cuenta atrás.
- **Riesgos de hacer muchas operaciones con desconocidos:** triangulación (el pago llega, pero desde la tarjeta de alguien a quien engañaron, y el problema te llega después: **que llegue a tu Historial es lo mínimo, no la garantía**), SMS falsos, cuentas de banco bloqueadas, más ocasiones de que te intenten engañar. # REVISAR con la comunidad cubana.
- **La plaza del juego cierra; Mostro no.** El cierre es el tiempo que tienes ese día para practicar.
- **Los plazos de verdad:** quien vende tiene unos 15 minutos para bloquear; con la operación activa, manda el vencimiento de la factura retenida (unas 20 horas por defecto). **Si pagaste, marca "Fiat enviado"**: si nadie libera, el nodo abre una disputa sola antes de que venza la factura; sin "Fiat enviado", la factura se cancela y los sats vuelven a quien vende. Si no te liberan, no esperes: abre tú la disputa. Los nodos con versiones viejas pueden no abrirla solos (sección 2.4).
- **La comisión** la pone cada nodo (en el código de Mostro, por defecto 0), a medias entre las partes; la del juego (0,6 %) no es "la de Mostro". El fondo de desarrollo de Mostro sale de lo que gana el nodo.
- **La palabra *arbitraje*:** no se usa en el juego. Si el manual la cita, una sola vez y aclarada (no tiene nada que ver con el árbitro de las disputas). Pregunta 16.
- Para quien quiera operar a menudo: el curso **P2P avanzado y Mostro**.
- # REVISAR: si se dice algo sobre normas legales en Cuba (pregunta 6).

## 14. Criterios de aceptación

- [ ] Ningún texto promete ganancias, habla del precio de bitcoin como algo que sube ni presenta el minijuego como inversión.
- [ ] En cada día, **ningún camino que pase por una trampa termina con más sats que el mejor camino limpio** (lo comprueba `lint-content` en los tres meses).
- [ ] Las cifras de las tablas salen de la fórmula de la sección 5.1 y coinciden con las del motor.
- [ ] El minijuego no cambia nada de la partida (sats, pesos, mensajes, reputación ni respuestas).
- [ ] La historia no avanza sola por tiempo real, salvo los mensajes de un chat a la vista; Mostrón no muestra cuentas atrás.
- [ ] Ningún alias es *sijú*; todos salen de la lista de decorado; tarjetas `0000`.
- [ ] Dentro del teléfono de práctica nadie dice "juego", "práctica" ni "nivel".
- [ ] Hay al menos una cuenta nueva honrada y un tramposo con estrellas entre los ocho días, y todas las reputaciones son posibles.
- [ ] Ninguna disputa se resuelve antes del cierre.
- [ ] Dentro del juego no aparece la palabra *arbitraje*. El nodo, si se nombra, es Timbiriche.
- [ ] Fallar explica qué pasó y deja repetir el día al momento.
- [ ] Sin imágenes nuevas.
- [ ] Funciona sin conexión y con fluidez en un Android de 2–3 GB.

## 15. Preguntas abiertas para la persona

1. **Título:** ¿*Días de plaza*? Otras: *La plaza, cada día*, *Compra y vende*, *El libro de Mostrón*.
2. **Dónde vive:** ¿en el menú de inicio, con un botón **Practicar** fuera del teléfono (recomendado), o dentro del teléfono, en Mis notas, todo dentro de la historia?
3. **Saldo:** ¿cada día empieza de cero (recomendado, contra el "voy acumulando") o el modo libre guarda los sats ganados?
4. **Desbloqueo del modo libre:** ¿a la vez que el día 1 (con plaza tranquila al principio), tras el día 2, o tras el día 8? Solo usa los comportamientos de los días ya superados.
5. **Objetivo en pesos:** ¿"los mismos pesos o más" (recomendado, por el redondeo) o "exactamente los mismos"?
6. **Lo legal en Cuba:** ¿el manual dice algo sobre normas de reventa o especulación, o no se toca? En el juego, ningún texto lo menciona.
7. **El precio de bitcoin:** ¿fijo todo el día (recomendado, coherente con el capítulo 6), o un día avanzado en que cambie entre la compra y la venta? Enseña un riesgo real, pero acerca el juego a la especulación.
8. **Una operación a la vez:** ¿de acuerdo, aunque Mostro deje varias?
9. **Modo ágil** desde el día 4 (factura y bloqueo con un toque, tarjeta ya pegada en TuZona): ¿sí, no, u opcional en Ajustes del minijuego?
10. **Modo libre:** ¿reputación de práctica que crece? ¿Publicar órdenes propias (y que alguien las tome) en esta versión o en una segunda?
11. **Día 4:** ¿la marca es solo para quien no opera, o también vale "compré y me quedé los sats"?
12. **Día 9** con el falso soporte tras el capítulo 7: ¿sí o no?
13. **Resultado:** ¿"Hecho" y un candado de "Sin tropiezos" (recomendado), estrellas, o nada?
14. **Contenido:** ¿carpeta nueva `content/practice/` para este minijuego (y, más adelante, "La ruta"), o dentro de `content/chapters/06-the-plaza/`?
15. **Mayra:** ¿acompaña los días 1–5 como en el capítulo 6, o el minijuego va sin personajes, solo con tarjetas?
16. **La palabra "arbitraje":** dentro del juego no se usa (revisión del 10 de diciembre de 2026). ¿El manual la cita una vez, aclarada, o tampoco? "Prima" y "diferencia" no están en el glosario; si entran, se proponen al canon.
17. **Recorte para una primera versión (propuesta del revisor, opción):** días 1, 2, 3, 4, 5 y 7; fuera el reloj, el modo libre, el modo ágil, el día 9 y publicar órdenes; con la regla *"si acaba en disputa, el día termina con ese dinero parado"*. En una segunda versión, los días 6 y 8, el modo libre y el resto. El revisor pide además estimar el trabajo del teléfono de práctica (sección 11, punto 1) antes de aprobar el alcance.
