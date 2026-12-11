# Capítulo 6: Timbiriche

**Manual del alumno**

Lee esto después de jugar el capítulo 6. Aquí no hay historia. Hablamos del juego, del Simulador y de Bitcoin de verdad. Si das un taller, puedes leerlo en voz alta con el grupo.

Si te quedas con una sola cosa de este capítulo, que sea la que le explicaste a Rolando. **Primero se bloquea, después se paga, y solo se libera lo que ves en tu banco.**

## Qué aprendiste

1. Entre personas que no se conocen, quien paga primero se arriesga. Ese es el problema de comprar y vender entre personas.
2. La garantía lo resuelve. Quien vende bloquea sus sats **antes** de cobrar. Siguen en su wallet, pero no los puede gastar.
3. Si quien compra no paga, la operación se cancela y los sats se desbloquean. Nunca salieron.
4. Quien vende solo libera cuando ve los pesos **en su propio banco**. Una foto no es un pago.
5. La reputación se lee en tres cosas: las estrellas, cuántas calificaciones tiene y desde cuándo. El nombre no vale, porque cambia en cada operación.
6. Los datos de pago van por el chat de la app, y nunca se sale de la app, porque fuera no hay garantía ni árbitro.
7. Si el otro no cumple, se abre una disputa dentro de la app. Un árbitro decide con pruebas. Para que lea el chat de la operación, le das la clave de ese chat, con el botón de la disputa, dentro de la app. Las 12 palabras no se las das a nadie.
8. Mostrón no guarda tus sats. Pero el nodo tiene la llave y decide las disputas. Por eso se elige un nodo con buena reputación, que lleve tiempo y que decida bien.
9. Una dirección Lightning es un nombre como un correo para que te paguen. La factura sirve una vez; la dirección, siempre. Lo de antes de la @ lo eliges tú; lo de después es el servidor.

## 1. Quién paga primero

En el portal de Mayra, Rolando lo preguntó antes que nadie: *"¿Y quién paga primero?"* Mayra: *"Ese es el problema. Si pagas tú, te arriesgas tú. Si te manda él primero, se arriesga él."*

Si pagas tú los pesos primero, te arriesgas tú. Puede que quien vende nunca te mande los sats. Si quien vende manda primero los sats, se arriesga. Puede que nunca le paguen. Entre vecinos que se conocen, uno se fía. Entre desconocidos, no.

Comprar y vender así, directamente entre personas, se llama **P2P** (en inglés, *peer to peer*, de igual a igual). Hay dos formas de resolver el problema de quién paga primero:

- **Que alguien se ponga en medio y lo guarde todo.** Es lo que hace una plataforma de custodia. Tú le das tu dinero y ella hace el cambio. Funciona hasta que congela tu cuenta, como le pasó a Rolando con Happy Pay en el capítulo 5.
- **Una garantía sin custodia.** Nadie guarda los sats de nadie, y aun así ninguno de los dos tiene que fiarse del otro. Es lo que hace Mostro, y lo que viste con la lata de Mayra.

## 2. La lata con candado

En el portal de Mayra, tus cinco frijoles entraron en la lata **antes** de que Rolando pagara. Mayra: *"Siguen siendo tuyos, pero ya no los puedes gastar. Y Rolando ve desde Santiago que están ahí."*

La lata se quedaba de tu lado, pero **en la mesa la llave la tenía Mayra**, que hacía de **mediadora**. *"Abro hacia Rolando cuando tú me lo digas. Y si se pelean, decido yo."* Era solo el ejemplo de la mesa. En la app, ese papel es del nodo. La lata no se abre sola. La abre quien tiene la llave.

Así funciona la garantía:

1. **Quien vende bloquea sus sats.** No salen de su lado, pero ya no los puede gastar.
2. **Quien compra ve que están bloqueados** y entonces paga los pesos sin miedo, porque lo que compra ya está en la lata.
3. **Quien vende cuenta los pesos** en su banco.
4. **Libera.** Quien tiene la llave abre la lata hacia quien compra, y los sats le llegan. Mayra: *"Tú dices 'libera' y yo abro hacia él."*
5. **Si quien compra no paga,** la operación se cancela y quien tiene la llave abre hacia quien vende. Mayra: *"Se cancela y abro hacia ti. Nunca salieron de tu lado."*

La garantía protege sobre todo a **quien compra**, que ve los sats bloqueados antes de pagar. A quien vende le basta con una regla. **No liberar hasta ver los pesos.**

**Cómo se hace de verdad.** La lata es una **factura retenida** (en inglés, *hold invoice*). Quien vende paga, con su wallet Lightning, una factura que le da el nodo. Pero ese pago no se completa. Se queda **detenido por el camino**. En Naranjita lo viste como *"Pendiente · retenido por Mostrón"*. Otras wallets lo llaman "pendiente", "en espera", "congelado" o "en tránsito".

- **Al liberar,** quien compra recibe sus sats al momento. Por dentro son dos pagos. El nodo cobra el pago retenido y paga la factura de quien compra. Si el segundo falla, el nodo lo reintenta.
- **Al cancelar,** el pago se deshace. Por eso Naranjita dijo *"Cancelado · no salió de tu wallet"*.

Mientras dura, esos sats no se pueden gastar. Lo viste en Naranjita. Lo que podías enviar bajó en lo que bloqueaste (en marzo, 4 869).

## 3. La llave la tiene el nodo

Preguntaste a Mayra por qué tenía ella la llave. *"Porque en esta mesa hago yo de mediadora. En la app, la llave la tiene el nodo, el que junta las órdenes de todos."* Y siguió: *"El nodo no te guarda los sats. La lata está de tu lado. Pero sus árbitros deciden las peleas, y con la llave podría abrirla hacia su lado."* Y añadió: *"Y nodos hay muchos. Cualquiera puede montar el suyo. Yo uso Timbiriche."* *"A quien lo lleva no lo conozco. Por eso lo elegí por su reputación. Lleva tiempo y la gente dice que decide bien."* Y cerró: *"De la otra parte no me fío, porque no la conozco. Por eso uso la lata."*

**El nodo** es quien publica las órdenes, cobra la comisión y resuelve las disputas. Cualquiera puede llevar un nodo de Mostro, y cada uno pone sus reglas.

**Por qué no es custodia, y dónde sí confías:**

- **Nadie tiene un saldo en Mostro.** No hay cuenta que congelar. Tus sats están en tu wallet hasta que liberas.
- **El nodo tiene el secreto que completa el pago retenido.** Al liberar, los sats pasan por el nodo un instante, de camino a quien compra. Es una custodia de unos segundos.
- **Si hay disputa, decide el nodo.** Un árbitro del nodo dice a quién van los sats bloqueados.
- **En teoría, un nodo deshonesto podría quedarse lo bloqueado.**

Por eso Rolando te preguntó si Mostrón no era otro Happy Pay. La respuesta buena tenía dos partes: *"No. Siguen en mi wallet hasta que libero. Pero si hay pelea, decide el árbitro del nodo."* Y Rolando lo entendió: *"O sea, que la llave la tiene el nodo. Por eso hay que elegir uno con buena reputación."* **Elige un nodo de confianza:** que lleve tiempo funcionando y que tenga buena fama entre quienes lo usan. Lo normal es que no conozcas a quien lo lleva.

**Elegir el nodo.** La primera vez que abriste Mostrón, elegiste en una lista Timbiriche, el nodo de Cuba que usa Mayra. Había dos de broma, también marcados "De confianza". Uno en Marte, que cambiaba por pesos marcianos, y un "Nodo de Satoshi", que cambiaba por oro. Cada nodo acepta sus monedas. Elige uno que cambie por la tuya. En Mostro también eliges nodo la primera vez que la abres, y lo puedes cambiar en Ajustes › Nodo Mostro. Hay una lista de nodos marcados **De confianza**, que son los de la lista de la comunidad de Mostro, que su equipo conoce. Eso no quiere decir que el equipo responda por quien lleva cada nodo. Cada operador manda en el suyo. Cada nodo tiene su libro, sus comisiones y sus monedas. Y un nombre famoso no prueba nada. Cualquiera se puede llamar "Nodo de Satoshi". También puedes **agregar un nodo propio** con su clave pública. Comprueba esa clave con quien lleva el nodo, porque con una clave equivocada tus órdenes irían a otro nodo.

## 4. Mostro, la app de verdad

**Mostrón** es la app del juego. Imita a **Mostro**, una app real de código abierto para comprar y vender bitcoin entre personas. El equipo de Mostro dio permiso para imitar su aspecto y sus botones. Mostrón usa código y dibujos propios.

Lo más importante de Mostro:

- **Sin KYC.** KYC son las siglas en inglés de "conoce a tu cliente", y es cuando una plataforma te pide nombre, carné, foto o teléfono. Mostro no te pide nada de eso.
- **Funciona sobre Nostr,** una red de mensajes que no tiene dueño. Las órdenes y los chats viajan por ella, cifrados.
- **Funciona por Lightning.** Para comprar, das una factura de tu wallet Lightning (o tu dirección Lightning). Para vender, pagas la factura retenida con tu wallet Lightning. Nada pasa por la cadena. Si quieres guardar tus sats en la cadena, los pasas después (lo verás en el capítulo 8).
- **Necesitas una wallet Lightning** que pueda pagar una factura retenida y dejarla pendiente un buen rato, y que tenga hueco para recibir. Lo del hueco ya lo sabes. Es el cubo del capítulo 4. Antes de comprar, pensaste: *"Mi cubo tiene hueco para 2 002. Caben."*

**Las palabras de la app real.** Dentro del juego usamos las palabras de siempre. En Mostro verás otras:

| En el juego | En Mostro |
|---|---|
| wallet | billetera |
| árbitro | resolutor |
| Comprar BTC / Vender BTC, Tomar orden, Fiat enviado, Confirmar y liberar sats | igual |

**Qué es cada cosa:**

- **Orden:** un anuncio de compra o de venta. Dice cuántos sats, por cuántos pesos y cómo se paga. **Nunca lleva tu tarjeta:** solo el método (TuZona en el juego).
- **Libro:** la lista de todas las órdenes. Ahí eliges. Tiene dos pestañas: **Comprar BTC** (las órdenes de quien vende) y **Vender BTC** (las de quien compra). Cuando alguien toma una orden, desaparece del libro. La tuya se queda arriba, como *"Tu orden · Tomada"*, hasta que bloqueas tus sats.
- **Tomar una orden:** aceptar la de otra persona. **Crear una orden:** publicar la tuya, de compra o de venta, con el botón **+**, y esperar a que alguien la tome.

## 5. El precio

En Mostrón escribiste los pesos que querías recibir, 2 500, a precio de mercado, y la app puso los sats. **En Mostro también eliges tú**, al crear la orden, de una de dos formas:

- **A precio de mercado, con una prima:** escribes los pesos y un porcentaje por encima o por debajo del precio de ese momento. Los sats exactos se fijan cuando alguien toma la orden. (En el juego, para simplificar, se fijaron al publicar.)
- **A precio fijo:** escribes los pesos y los sats: "vendo 5 000 sats por tantos pesos".

**Los mismos pesos, menos sats.** Con la cifra del juego, 2 500 pesos eran 4 854 sats en marzo, 4 237 en junio y 3 425 en septiembre. El peso se derrite. Cada mes compra menos.

**De dónde sale el precio en pesos.** Del precio de bitcoin en dólares multiplicado por la tasa del dólar en la calle. Para el peso cubano, Mostro usa la tasa de **elTOQUE** (en el juego, elTope). Normalmente le llega a través de Yadio, un servicio de tasas que la saca de elTOQUE, y quien lleva un nodo también puede consultar elTOQUE directamente. El juego no la consulta. Usa su propia fuente ficticia, elTope, con valores fijos de referencia.

**Las cifras del juego son de referencia.** El juego usa **100 000 dólares por bitcoin**, una cifra fija, con fecha de diciembre de 2026. El precio real de bitcoin **sube y baja cada día**, a veces mucho. Con esa cifra, 1 500 sats costaban 770 CUP en marzo, 890 en junio y 1 100 en septiembre. Depende del mes en que jugaste. Los mismos sats cuestan más pesos cada mes. El peso se derrite también en la plaza.

**Desconfía del precio demasiado bueno.** En el libro había una orden más barata que todas, de una cuenta sin calificaciones. Mayra: *"Puede ser honrado. O puede ser pesca."*

## 6. Comprar paso a paso

Lo que hiciste con tocororo-puntual, como se hace en Mostro:

1. **Elige una orden** en el libro. Mira la reputación (sección 8), el método de pago y el importe.
2. **Toma la orden.**
3. **Da una factura** de tu wallet por lo que vas a recibir, o tu dirección Lightning si tu wallet tiene una. Ya viene descontada la comisión. Compraste 1 500 y recibiste 1 495.
4. **Espera a que los sats estén bloqueados.** Hasta entonces, no pagues nada. La app te avisa cuando quien vende los ha bloqueado, y entonces se abre el chat.
5. **Recibe por el chat los datos de pago:** su tarjeta. El móvil a confirmar no hace falta.
6. **Paga los pesos** desde tu banco, **a esa tarjeta**, por el **importe exacto**. Si no conoces a la persona, por "Transferir a una tarjeta". "A un amigo" es para tus contactos guardados. Tú rellenas los datos. Pegas la tarjeta, escribes el importe y revisas antes de aceptar.
7. **Toca "Fiat enviado".** Y avisa por el chat de la operación, con educación: *"Hola, ya envié el dinero y le di a 'Fiat enviado'. Cuando pueda, revise."*
8. **Espera a que libere.** Los sats llegan a tu wallet.
9. **Califica** a la otra parte, de 1 a 5 estrellas. La app te lo pide al terminar. Tu calificación se suma a su reputación y ayuda a otras personas a saber con quién tratan.

## 7. Vender paso a paso

Lo que hiciste dos veces, con la orden de 2 500 pesos para la abuela. Los pesos te llegaron a tu tarjeta y después se los pasaste a ella:

1. **Crea una orden de venta:** cuántos pesos quieres recibir (o cuántos sats), el precio y el método de pago.
2. **Espera a que alguien la tome.**
3. **Mira quién la toma.** Al bloquear, Mostro te enseña su reputación: las estrellas, cuántas calificaciones tiene y desde cuándo. Su nombre todavía no. Sale como **"Desconocido"**. Su alias aparece después, cuando ya bloqueaste y se abre el chat. Lo viste en Mostrón: *"Comprador: Desconocido · ★ 3,8 · 2 calificaciones · desde mar 2026"*, o con el mes en que jugaste.
4. **Bloquea tus sats:** paga la factura retenida con tu wallet. Incluye tu parte de la comisión. En marzo, vendiste 4 854 y bloqueaste 4 869.
5. **Pasa tus datos de pago por el chat de la app.** Solo los necesarios.
6. **Cuando te digan que pagaron, mira tu banco.** No la foto que te mandan, sino **tu historial**.
7. **Si el dinero está, libera.** Si no está, no liberes. Espera, pregunta por el chat y, si hace falta, abre una disputa.

**Cancelar antes de bloquear es una opción buena.** Si no te fías de quien tomó tu orden (por ejemplo, porque casi no tiene historia), puedes cancelar **antes de bloquear tus sats**, sin que la otra parte lo acepte, y no pasa nada. Con Sijú no lo hiciste, porque el juego quería enseñarte la disputa. Su ★ 3,8 es lo que dan solo dos calificaciones. Con tan poca historia, en la vida real cancelar habría sido razonable. **Después de bloquear,** solo se puede cancelar si los dos están de acuerdo, o con una disputa.

**Liberar no se puede deshacer.** Por eso la app te pide confirmarlo: *"Libera solo si el dinero ya está en tu cuenta."*

**Las comisiones.** Cada nodo pone la suya, y se reparte a medias entre quien compra y quien vende. En el juego, el nodo Timbiriche cobraba el 0,6 % en total, un 0,3 % cada parte. Fueron 5 sats en tu compra y unos 15 en tu venta (según el mes). Uno de los nodos reales que vimos cobraba el 1 % en total. La comisión de ruta del pago a quien compra la paga el nodo. La app te enseña la comisión antes de confirmar.

**Los plazos.** Mostrón no tenía prisa. Mostro sí tiene plazos, y cada nodo pone los suyos. Más o menos:

- Una orden dura en el libro **unas 24 horas**.
- Al tomarla, cada parte tiene **unos 15 minutos** para dar la factura o bloquear los sats. Si no, la operación se cae y no pasa nada más.
- Desde el bloqueo, quien compra tiene **alrededor de un día** para pagar y tocar "Fiat enviado". Si no lo hace, Mostro cancela la operación y los sats se desbloquean.
- Después de "Fiat enviado", si quien vende no libera a tiempo, Mostro abre una disputa sola.

## 8. La reputación y los alias

En el libro, cada orden llevaba una franja como esta: *"★ 4,8 · 87 calificaciones · desde mar 2026"*. Son tres datos, y los tres importan:

- **Las estrellas:** la media de las calificaciones.
- **Cuántas calificaciones:** no es lo mismo ★ 4,8 con 87 que con 2.
- **Desde cuándo:** una identidad de hace meses tiene más que perder que una de esta semana.

Con cero calificaciones, sale **"★ Nuevo"**.

**El primer voto cuenta la mitad.** Así nadie parece perfecto con un solo voto. Por eso Sijú tenía ★ 3,8 con dos calificaciones de 5. En Mostro se ve con dos decimales, ★ 3,75.

**Quien estafa puede volver como "Nuevo".** Mostro no pide registro ni correo. Tu identidad son claves en tu teléfono, y cualquiera puede generar unas nuevas y empezar desde cero sin historial. Pensaste: *"En la próxima operación saldrá con otro nombre. Sin historial, otra vez."* Por eso pesan las calificaciones y el tiempo. Y por eso, la primera vez, con quien tenga historia. Si algo sale mal con alguien sin calificaciones, es tu palabra contra la suya.

**El alias no es el nombre de nadie.** En cada operación, la app le pone a cada parte un nombre **al azar**. Cambia en cada operación, también para la gente honrada, y no sale en el libro. Tampoco al bloquear. Ahí quien toma tu orden sale como "Desconocido", con su reputación. En Mostro, como en Mostrón, el alias aparece cuando ya están bloqueados los sats y se abre el chat de la operación. En Mostrón son siempre un animal de Cuba y un adjetivo, como *tocororo-puntual* o *sijú-amable*. Salen al azar y le pueden tocar a cualquiera, así que no dicen nada de nadie. En Mostro los alias van en inglés, como *crisp-hippo*. Lo que sí acompaña a la persona es su **reputación**.

**Dos modos en Mostro:**

- **Modo reputación:** tus operaciones suman a tu reputación.
- **Modo privacidad total:** cada operación usa una identidad nueva, sin reputación. Más privado, pero siempre eres "Nuevo".

**Las 12 palabras de tu identidad en Mostro.** Mostro crea sola tu identidad y te da 12 palabras para guardarla. **No guardan sats**, sino tu reputación. Aun así, se cuidan igual, en papel, sin foto, y **no se dan a nadie**, ni siquiera a alguien que diga ser del soporte de Mostro. Son otras palabras, distintas de las de tu wallet: **nunca escribas en Mostro las 12 palabras de tu wallet.** Mostrón no te las pidió. Es una simplificación del juego.

Si ya usabas **lnp2pBot** (un bot de compraventa P2P en Telegram, del mismo tipo), Mostro te deja importar tu reputación de allí.

## 9. Tu banco y el chat

**Sin KYC no es anonimato.** Mostro no te pide nombre, pero tu tarjeta de banco y lo que escribes en el chat sí dicen quién eres. Pasa solo lo necesario.

En los bancos de verdad pasa lo mismo:

- **Para cobrar, das tu número de tarjeta,** por el chat de la operación. Nunca en la orden pública.
- **Para pagar a quien no conoces, "Transferir a una tarjeta".** "A un amigo" es solo para tus contactos guardados. Pega el número que te pasaron, escribe el importe exacto y revisa antes de aceptar.
- **Después de pagar, mira los detalles de la transferencia:** la tarjeta de destino, "Transferencia confirmada", el importe, la fecha y la hora y el **número de operación**. Guárdalo, porque es tu prueba si hay disputa. En el juego, todos esos datos eran inventados.
- **En tu historial, un ingreso no dice quién te pagó.** Solo el importe, la fecha, la hora y el número de operación. Por eso en el juego el ingreso de zunzún-sereno no llevaba nombre.
- **El "móvil a confirmar" es opcional.** No hace falta darlo ni pedirlo. Si lo das, das tu número de teléfono.
- **El concepto del pago, neutro.** En el juego decía *"Pago"*. Nunca escribas "sats", "bitcoin" ni "cripto" en el concepto, porque eso puede hacer que te revisen o te bloqueen la cuenta.
- **Compartir un comprobante es compartir tu nombre.** La captura de una transferencia que haces tú lleva tu nombre y tu tarjeta. Así se vio el nombre de *Raidel Pérez Castillo* en el comprobante de Sijú (inventado, como todo lo de ese comprobante). Si compras, puedes mandarle la captura a quien vende, por el chat de la operación, **tapando tu nombre**. Nunca en un grupo.
- **Si vendes, no te fíes de la captura.** Compruébalo en tu propio historial antes de liberar. Así descubriste el comprobante falso de Sijú.

<!-- # REVISAR con la comunidad cubana: el texto exacto de un ingreso en EnZona, que el móvil a confirmar sea opcional y qué conceptos dan problemas. -->

**Nunca salgas de la app.** Sijú pidió seguir por TeVeoTodus: *"Aquí los mensajes se demoran."* Fuera de la app no hay garantía, ni árbitro, ni chat que nadie pueda revisar. Pensaste: *"Fuera de Mostrón no hay lata ni árbitro."*

## 10. La disputa

Sijú marcó "Fiat enviado", te mandó un comprobante y te metió prisa. En tu Historial no había nada. No liberaste, y abrió una disputa.

**Qué es.** Cuando una operación se tuerce, cualquiera de las dos partes puede abrir una **disputa**, dentro de la app, mientras los sats están bloqueados. Un árbitro del nodo (en Mostro, **resolutor**) revisa el caso y decide:

- **Cancelar:** los sats vuelven a quien vende, sin haber salido. Fue tu caso.
- **Liberar a quien compra:** los sats van a quien compra.

Después de una cancelación, la orden **no vuelve al libro**. Si quieres vender, publicas otra.

**Quién era el árbitro.** Un desconocido del nodo. Te lo dijo claro: *"No conozco a ninguna de las dos partes. Decido con pruebas."* En Mostro, el resolutor es quien lleva el nodo o alguien que él elige, y lo normal es que no lo conozcas. Por eso importa elegir bien el nodo. Y fíjate en que solo te habló dentro de la app.

**Cómo habla el árbitro.** Por un **chat aparte** con cada parte, dentro de la app. Tú no ves lo que dice la otra parte, ni ella lo que dices tú.

**La clave del chat.** El chat de cada operación va cifrado. Solo lo pueden leer las dos partes, y el árbitro no, salvo que una de ellas le dé la **clave del chat**. Por eso lo primero que te pidió el árbitro fue esa clave. Tocaste el botón de la clave, a la derecha de la cabecera del chat de la disputa, y confirmaste. Si cancelabas, el árbitro no seguía, y tenías que volver al botón. Desde ahí pudo leer lo que Sijú te escribió: el comprobante, la prisa y las ganas de seguir por otra app.

Esa clave **sí** se puede dar, y conviene darla al árbitro de tu disputa. Ojo, que en este curso "clave" sale mucho. Esta es **la clave del chat**. No es la clave privada de tu wallet, que nunca se da (capítulo 3), ni la clave de tu banco o de tu teléfono. Fíjate en lo que abre y lo que no:

- **Abre** el chat de esa operación, y nada más. Ni tus otras operaciones ni tus otros chats.
- **Solo deja leer.** Con ella no se puede escribir en ese chat en tu nombre.
- **No son tus 12 palabras** y no toca tus sats. Con ella nadie puede abrir tu wallet ni mover nada.
- **No se puede deshacer.** Una vez dada, el árbitro puede seguir leyendo ese chat.

En Mostro está igual. En el chat de la disputa, a la derecha de la cabecera, hay un botón con el dibujo de una llave, que sale cuando un resolutor ha tomado tu disputa. La app te pregunta *"¿Compartir la clave del chat con el resolutor?"* y te explica lo mismo. Es opcional, pero sin ella el resolutor solo sabe lo que cada parte le cuenta. Al compartirla, en el chat de la disputa sale un mensaje "Shared key: " seguido de letras y números; no hay que copiarlo a ningún otro sitio. Si la disputa pasa a otro resolutor, se la puedes volver a dar. Y la clave del chat se da solo con ese botón, dentro de la app. Si alguien te la pide por fuera, no es el árbitro.

**Qué pruebas sirven.** Las que salen de **tu banco**, no las que manda el otro. El comprobante de Sijú tenía fallos: la tarjeta de destino no era la tuya (4281 en vez de 4821), la hora todavía no había llegado y el número de operación no estaba en tu Historial. Pero aunque hubiera estado perfecto, pensaste bien: *"La foto no es el pago."* Una imagen la puede hacer cualquiera.

**Una captura tuya también se puede falsificar.** Tú mandaste una captura de tu Historial, y el árbitro te creyó porque Sijú no mandó nada. En la vida real, el resolutor sabe que **cualquier captura se puede hacer**, también la tuya. Por eso **habla con las dos partes**, les pide pruebas y, si le das la clave del chat, lee el chat de la operación. Después decide a quién libera los sats.

Ten a mano el número de operación de cada pago, y no borres el chat.

**Atiende la disputa.** En Mostro, si no respondes al resolutor, puedes perderla.

**Lo que nunca pide un árbitro:**

- **Tus 12 palabras.** Ni de tu wallet ni de tu identidad en Mostro. *"Las 12 palabras no se dan. Ni a un árbitro. Quien te las pide, te quiere robar."* La clave del chat sí se la das, desde el botón de la disputa. Las 12 palabras, nunca.
- **Que le escribas por fuera de la app.** El manual de Mostro avisa de que cualquier otra persona que te escriba sobre la disputa puede ser un impostor. En Mostro todo va cifrado por Nostr. Fuera de la app nadie sabe con quién comercias ni que tienes una disputa, salvo que lo cuentes tú. Por eso, no lo cuentes en público. Lo verás en el capítulo 7.

**Tarda.** En el juego se resolvió en minutos. En la vida real, una disputa puede tardar **horas**. Mientras, tus sats siguen bloqueados.

**Perder una disputa no deja una mala calificación.** Solo se califica cuando una operación se completa. Si la disputa acaba en cancelación, nadie califica a nadie. Sijú no recibió ninguna estrella mala por perder. Lo que sí puede pasar es que el nodo bloquee a quien intentó estafar. Y que vuelva con una identidad nueva, sin historial.

## 11. Las estafas típicas del P2P

Sijú hizo tres cosas en un minuto. Mayra: *"Para engañarte no necesitan romper nada. Les basta con que tengas prisa."*

- **El comprobante falso.** Una captura, un SMS o un mensaje que dice que ya pagaron. Míralo de cerca: la tarjeta, la hora, el número de operación. Y aun así, **solo vale lo que llega a tu banco.** Los SMS falsos los verás en el capítulo 7.
- **Salir de la app.** "Seguimos por otra mensajería, que aquí se demora." Fuera no hay garantía ni árbitro.
- **La prisa y las historias.** "Libera ya, que me quedo sin datos." "Es para un enfermo." La prisa es suya, no tuya.
- **La identidad nueva y barata.** Sin calificaciones y más barato que nadie.
- **Pagar desde la tarjeta de otra persona** (la **triangulación**). Alguien engaña a una tercera persona para que te pague a ti. Tú liberas tus sats; después, el dueño de esa tarjeta reclama que nunca te compró nada, y el problema es tuyo. Desconfía si el pago llega por otro importe del acordado.
- **El que pierde y vuelve** con otro nombre.

<!-- # REVISAR con la comunidad cubana: las estafas P2P más comunes y cómo se ven en la triangulación con bancos cubanos. -->

## 12. Tu dirección Lightning

Al final del día, Tía Carmen te quiso reponer los sats: *"Mándame una factura para pagarte… O mejor, mándame tu dirección Lightning."* Actualizaste Naranjita a la 1.4, creaste tu dirección y se la pegaste en el chat.

**Qué es.** Una **dirección Lightning** es un nombre parecido a un correo, como `nombre@dominio`. En inglés, y en muchas apps, se llama *Lightning Address*. Sirve para que te paguen por Lightning sin que tengas que hacer una factura cada vez.

**Factura o dirección.** La factura dice cuánto y a quién, y **sirve una vez**. La dirección **sirve siempre**. Pensaste: *"La factura sirve una vez; esto, siempre."* Y con una dirección, **quien paga elige el importe**. Por eso Tía Carmen te preguntó cuántos fueron.

**Cómo funciona.** Lo que va después de la @ es un **servidor**. Cuando alguien te paga, su wallet le pregunta a ese servidor, y el servidor le entrega una factura nueva, por el importe que eligió. La wallet de quien paga comprueba que la factura es por ese importe y la paga. (El protocolo se llama LNURL-pay; no hace falta recordarlo.)

**Antes y después de la @.**

- **Lo de antes de la @ lo eliges tú.** En Naranjita elegiste entre tu nombre y un apodo. En la vida real escribes el que quieras, si está libre en ese servidor.
- **Lo de después de la @ es el servidor**, no la persona. Pensaste: *"Lo de antes de la @ lo elegí yo. Lo de después es el servidor, el de Naranjita."* Un servidor conocido no dice quién eres. Cualquiera puede elegir el nombre que quiera delante. Y `carmen@naranjita.kvola` y `carmen@naranjita-pagos.kvola` son de servidores distintos. En el capítulo 7 lo verás con un falso soporte.

**Se copia, no se escribe.** Una dirección Lightning no tiene comprobación de errores. Con una letra cambiada puede ser la de otra persona que existe, y el pago le llega a ella. Pensaste: *"Se la pego, no se la escribo. Una letra cambiada y es la de otro."* Cópiala, compártela o escanea su QR.

**Depende de ese servidor.**

- **Si el servidor cae,** tu dirección deja de funcionar.
- **Quien controla el servidor decide qué factura entrega.** Si lo cambian o lo toman, los pagos a esa dirección podrían ir a otro.
- **Tu dirección está apuntada en el servidor, no en tus 12 palabras.** Si recuperas tu wallet en otro teléfono, que vuelva la misma dirección depende del servicio. En Naranjita, vuelve.

**Privacidad.**

- **Quien tenga tu dirección puede pagarte,** y sabe que es tuya.
- **El servidor ve tus cobros:** cuánto y cuándo. Naranjita te lo dijo en la tarjeta de tu dirección.
- **Si la pones en un perfil o en un grupo, la ve todo el mundo.** Pensaste: *"A Tía Carmen, sí. En el grupo, no."*
- **Con un apodo se nota menos** que con tu nombre, porque lo de antes de la @ lo ve todo el que la tiene.

**No es una dirección de la cadena.** La dirección del capítulo 1 (la que empieza por `bc1`, o `bcrt1` en el juego) es de la cadena. Las dos se llaman "dirección", pero no se parecen ni funcionan igual. En los diálogos del juego, la de Lightning siempre se dice entera, "dirección Lightning".

**Las direcciones con ₿ delante** (`₿nombre@dominio`) se parecen, pero van por otro camino. Usan una instrucción de pago publicada en el sistema de nombres de internet (DNS), sin un servidor que haga facturas. Se llaman BIP-353. Las verás en algunas wallets.

**Pagar a una dirección Lightning** también lo trae Naranjita 1.4. Lo usarás más adelante.

**Actualizar.** Naranjita llegó por Apklisto y miraste quién la publica. Con una wallet real, actualiza solo desde su web oficial.

## 13. Mostrón y el Simulador

Todo lo de este capítulo ocurrió en el **Simulador**. Los sats no tienen valor real. Lo recuerdan **Mostrón › Ajustes › Acerca de** y **Naranjita › Ajustes › Acerca de**.

- **Mostrón es del juego.** No se conecta a ninguna red. Los nodos de Mostrón (Timbiriche y los demás de la lista) no existen.
- **Las contrapartes son personajes.** tocororo-puntual, sijú-amable y zunzún-sereno son personajes con un guion. Sijú es un personaje inventado para enseñarte la estafa.
- **TuZona y los bancos son inventados.** Banco Único, Banco Unido y Banco Unánime no existen.
- **Las tarjetas del juego no son de nadie.** Todas empiezan por `0000 0000 0000`, y ninguna tarjeta real empieza así.
- **Raidel Pérez Castillo, el nombre del comprobante falso, es inventado.**
- **El servidor `naranjita.kvola` no existe,** y tu dirección Lightning del juego tampoco. No le pidas a nadie que te pague ahí. La terminación `.kvola` es inventada.

## Lo que el juego simplificó

- **Un solo nodo de verdad.** En Mostrón solo se podía usar Timbiriche. Los otros dos de la lista eran de broma y no cambiaban por pesos, y no se podía agregar uno propio ni cambiar de nodo. En Mostro eliges y cambias de nodo, y cada uno tiene sus comisiones, sus plazos y sus resolutores; casi nunca conoces a quien resuelve tu disputa.
- **Sin plazos ni cuentas atrás.** Mostrón esperó lo que hizo falta. Mostro no (sección 7).
- **El precio lo puso el juego.** En Mostro lo pones tú (sección 5). Y el precio de bitcoin del juego es fijo; el real cambia cada día.
- **El formulario recordó tu orden anterior.** En Mostro rellenas la nueva.
- **No pudiste cancelar a Sijú antes de bloquear,** ni liberarle. En la vida real, cancelar antes de bloquear es una opción buena (sección 7).
- **Una disputa en minutos.** En la realidad, horas (sección 10).
- **El árbitro te creyó con una captura.** En la realidad, pide pruebas a las dos partes (sección 10).
- **La clave del chat no era opcional.** En el juego, el árbitro te la pidió y no seguía sin ella. En Mostro es opcional, pero si ninguna de las dos partes se la da, el resolutor no puede leer el chat (sección 10).
- **Contrapartes con guion.** Las personas de verdad tardan, se equivocan y a veces no contestan.
- **Calificaste una sola vez.** En Mostro se califica al terminar cada operación completada.
- **Sin palabras de cuenta en Mostrón.** Mostro sí te da 12 palabras para tu reputación (sección 8).
- **Comisión de ruta 0** al bloquear, porque el nodo de Naranjita no cobra hoy por pasar pagos, como en los capítulos 4 y 5.
- **Alias en español.** En Mostro van en inglés.
- **Tu dirección Lightning no la escribiste:** elegiste entre tu nombre y un apodo. En la vida real escribes el nombre que quieras, si está libre en ese servidor.
- **Naranjita y Mostrón no se conectan a ninguna red.** Está previsto un Modo Simulador real, todavía en preparación.

## Compruébalo tú

1. **La lata.** En grupo, con una lata o una caja, frijoles y papelitos de "pesos". Una persona vende, otra compra y otra hace de mediadora, como Mayra en la mesa, que es el papel del nodo, con la llave. Jueguen una vez bien, una vez sin que quien compra pague y una vez con un "comprobante" hecho a mano. ¿Quién se arriesga en cada caso?
2. **Lee la reputación.** Escribe tres tarjetas: "★ 5,0 · 1 calificación · desde esta semana", "★ 4,6 · 120 calificaciones · desde hace un año" y "★ Nuevo, 8 % más barato". ¿A quién le comprarías la primera vez? ¿Por qué?
3. **Busca el número de operación.** En tu banco de verdad, abre el historial y mira qué dice un ingreso y qué dice una transferencia tuya. ¿Dónde sale tu nombre? No le enseñes la pantalla a nadie.
4. **Haz la cuenta del precio.** Busca la tasa del dólar de hoy y el precio de bitcoin de hoy. ¿Cuántos sats serían 2 500 pesos? (Una pista. Divide 2 500 entre la tasa para saber los dólares, y esos dólares entre el precio de bitcoin para saber los bitcoin; un bitcoin son 100 millones de sats.) Compáralo con la cifra del juego.
5. **Las señales.** En tu grupo de compraventa, busca un mensaje con prisa: "urgente", "ya", "rápido". ¿Qué te pide? No le escribas.

## Seguridad

- **No pagues hasta ver los sats bloqueados.** Si compras, la app te lo dice.
- **No liberes hasta ver los pesos en tu banco.** No en una foto, no en un SMS, sino en tu historial.
- **Nunca salgas de la app.** Los datos de pago, por el chat de la operación. Si te piden seguir por otra mensajería, no.
- **La prisa es suya, no tuya.** Quien te mete prisa para liberar, espera.
- **La primera vez, poco y con quien tenga historia.** Estrellas, calificaciones y desde cuándo.
- **Las 12 palabras no se dan nunca,** ni a un árbitro, ni al soporte, ni a nadie. Las de tu cuenta de Mostro tampoco.
- **La clave del chat sí se da** al árbitro de tu disputa, desde el botón de la disputa. Solo deja leer el chat de esa operación. No es la clave privada de tu wallet ni la de tu banco.
- **Si alguien te escribe por fuera sobre tu disputa, no es el árbitro.**
- **El concepto, neutro.** Ni "sats" ni "bitcoin" ni "cripto".
- **Comparte lo justo:** tu tarjeta, sí; tu nombre, tu carné y capturas con tu nombre, no.
- **Elige un nodo de confianza.** No guarda tus sats, pero decide las disputas.
- **Tu dirección Lightning, a quien tú quieras.** Quien la tenga puede pagarte y sabe que es tuya. Cópiala, no la escribas a mano.
- **Descarga Mostro solo de sus enlaces oficiales.** No está en la tienda de aplicaciones de Cuba.
- Los sats de Mostrón no valen nada. Nunca escribas en el juego las palabras de una wallet real.

## Glosario del capítulo 6

- **P2P:** comprar y vender directamente entre personas, sin un banco ni una plataforma en medio. El problema de siempre es quién paga primero.
- **Garantía:** quien vende bloquea sus sats antes de que le paguen. Siguen en su wallet, pero no los puede gastar. Si se cancela, se desbloquean; si le pagan, los libera.
- **Factura retenida** (en inglés, *hold invoice*): una factura de Lightning que se paga pero se queda detenida por el camino, hasta que se completa o se deshace. Así funciona la garantía de Mostro.
- **Bloquear:** pagar la factura retenida. Tus sats quedan retenidos.
- **Liberar:** completar la factura retenida para que los sats vayan a quien compra. No se puede deshacer.
- **Orden:** un anuncio para comprar o vender sats por pesos, con la cantidad, el precio y cómo se paga.
- **Libro:** la lista de todas las órdenes publicadas.
- **Nodo (en Mostro):** quien junta las órdenes, cobra la comisión y resuelve las disputas. Cualquiera puede llevar uno.
- **Prima:** cuánto más caro o más barato que el precio de mercado pide una orden, en porcentaje.
- **Reputación:** las estrellas, cuántas calificaciones y desde cuándo. O "Nuevo".
- **Calificación:** las estrellas, de 1 a 5, que cada parte le da a la otra al terminar. La primera cuenta la mitad.
- **Alias:** el nombre que la app le pone a cada uno en una operación. Sale al azar y cambia cada vez.
- **Disputa:** cuando una operación se tuerce, un árbitro decide a quién van los sats bloqueados, con pruebas.
- **Árbitro** (en Mostro, **resolutor**): la persona del nodo que resuelve una disputa. Habla solo dentro de la app y nunca pide tus 12 palabras.
- **Clave del chat:** la que deja al árbitro de tu disputa leer el chat de esa operación, y nada más. Se da con el botón de la disputa, dentro de la app. No es la clave privada de tu wallet ni tus 12 palabras.
- **KYC:** "conoce a tu cliente", en inglés. Cuando una plataforma te pide nombre, carné o foto. Mostro no lo pide.
- **Nostr:** una red de mensajes que no tiene dueño. Mostro la usa para las órdenes y los chats.
- **Triangulación:** una estafa en la que te paga una tercera persona engañada. Después reclama, y el problema es tuyo.
- **Dirección Lightning:** un nombre como un correo (`nombre@dominio`) para que te paguen por Lightning. Sirve siempre, porque el servidor que va después de la @ entrega una factura nueva cada vez. Quien la tenga puede pagarte, y ese servidor ve tus cobros.

## Preguntas para repasar

1. Vendes 5 000 sats en Mostro. Ya bloqueaste tus sats. Quien compra marca "Fiat enviado", te manda por el chat una captura de la transferencia y te pide que liberes ya. En tu historial del banco todavía no aparece el ingreso. ¿Qué haces?
2. Compras sats. Pagaste los pesos y tocaste "Fiat enviado", pero quien vende no libera y no contesta en el chat. ¿Qué haces?
3. Un amigo dice: "Mostro es como Happy Pay, pero sin KYC". ¿En qué se equivoca? ¿En qué tiene algo de razón?
4. Contaste en el grupo del barrio que tienes una disputa en Mostro. Al rato te escribe por TeVeoTodus alguien que dice ser el árbitro y te pide tus 12 palabras "para verificar tu wallet". ¿Qué pasa aquí?
5. Ves dos órdenes de venta: una con ★ 4,9 · 210 calificaciones · desde hace dos años, a precio de mercado más 2 %; otra con "★ Nuevo", 7 % más barata. Es tu primera compra. ¿Cuál eliges? ¿Por qué?
6. Le pasas tu dirección Lightning a un vecino para que te pague. Te dice: "Acaba en `@naranjita.kvola`. Es de la gente de Naranjita, ¿no?" ¿Qué le explicas? ¿Y qué le dices si quiere escribirla a mano en su wallet?

### Respuestas orientativas

1. No liberas hasta ver el ingreso en tu propio historial. La captura no es un pago, y se puede falsificar aunque parezca perfecta. Liberar no se puede deshacer, y la prisa es suya, no tuya. Si el ingreso no llega, sigues sin liberar y, si hace falta, abres una disputa o atiendes la suya, con pruebas de tu banco.
2. Esperas un poco y le escribes por el chat de la operación, porque a veces la otra persona tarda. Ten a mano el número de operación de tu pago. Si no responde, abres una disputa dentro de la app y le das al árbitro las pruebas de tu banco. Tus pesos ya salieron, pero los sats siguen bloqueados, y no pueden volver a quien vende sin que decida el árbitro. Y si se agota el plazo sin que libere, Mostro abre la disputa solo.
3. Se equivoca en lo principal. Happy Pay guardaba el dinero de Rolando, y Mostro no guarda saldo de nadie; los sats siguen en la wallet de quien vende hasta que libera. Tiene algo de razón en que hay que confiar en alguien. El nodo decide las disputas y, al liberar, los sats pasan por él unos segundos. Por eso se elige un nodo de confianza.
4. Es una estafa. Lo que pasa en Mostro es privado. Fuera de la app nadie sabe con quién comercias, salvo que lo cuentes tú. Quien te escribe lo leyó en el grupo. El árbitro solo habla dentro de la app, por el chat de la disputa, y nunca pide las 12 palabras, porque con ellas se llevaría todos tus sats. No contestas, no das nada y sigues en la app. Y no cuentes en público que tienes una disputa.
5. La primera vez, la de ★ 4,9 con 210 calificaciones, que lleva tiempo y tiene mucho que perder. Pagas un poco más, pero si algo sale mal, tienes un historial detrás. La "Nuevo" puede ser honrada, pero también pesca; y si algo sale mal, es tu palabra contra la de alguien sin historia.
6. No. Lo de después de la @ es el servidor que entrega las facturas, el de Naranjita. Lo de antes es tu nombre, que elegiste tú, y los sats te llegan a ti. Un servidor conocido no dice quién es nadie, porque cualquiera puede elegir un nombre delante. Y que no la escriba a mano, porque con una letra cambiada puede ser la de otra persona que existe. Que la copie o escanee su QR.

## Un guiño en el barrio

Si te fijaste en la pared del portal de Mayra, viste un cuadrito. Si lo tocaste, leíste una frase de José Martí:

> "Libertad es el derecho que todo hombre tiene a ser honrado, y a pensar y a hablar sin hipocresía."

Es de "Tres héroes", un artículo sobre Bolívar, Hidalgo y San Martín que Martí publicó en 1889 en *La Edad de Oro*, la revista que escribió en Nueva York para los niños de América. Está en sus *Obras Completas*, tomo 18, páginas 304 a 308.

## Las apps del juego y las de verdad

Las apps del juego son de mentira, y sus sats no tienen valor. Mostrón imita a Mostro, con permiso de su equipo. **Esto no es una recomendación:** investiga por tu cuenta antes de usarla, y empieza con poco. La lista completa está en la pantalla de créditos del juego (el botón "i").

- **Mostro** (sin custodia, con un matiz; Lightning). Compraventa de bitcoin entre personas, sin dar tu nombre ni tus documentos. Funciona sobre Nostr, una red de mensajes que no tiene dueño. Mientras dura una operación, los sats de quien vende quedan retenidos en un pago pendiente, en su propia wallet. Quien lleva el nodo tiene la llave de ese pago. Al liberar, los sats pasan por él unos segundos, y si hay disputa, decide él. Elige un nodo de confianza. Necesitas una wallet Lightning que pueda dejar un pago pendiente y recibir. Te da 12 palabras para tu cuenta. Guardan tu reputación, no sats; no se las des a nadie y nunca escribas ahí las de tu wallet. **No está en la tienda de aplicaciones de Cuba:** si la ves ahí, en un grupo o te la pasan por Zapya, desconfía. Descárgala de las *releases* oficiales del proyecto en GitHub y compruébala antes de instalarla, como verás en el capítulo 7. GitHub: https://github.com/MostroP2P/app/releases · Web oficial: https://mostro.network/app/ (también funciona en el navegador; escribe tú la dirección mostro.network/app, no la abras desde un enlace que te pasen).

- **LaChispa** (custodia; Lightning), la de Mercy en el capítulo 4. También te deja tener **dirección Lightning**. No te la dan hecha, **la creas tú eligiendo el nombre que quieras**, como en Naranjita 1.4. Recuerda que es de custodia. Quien lleva el servidor LNbits guarda tus sats. Para el día a día, con poco. Web oficial: https://app.lachispa.me · GitHub: https://github.com/lachispame/lachispa/releases

**Pagar Mostro con fichas.** En el juego, Mostrón también acepta las fichas de Marañón, para recibir o para el bloqueo. En la vida real, si vendes con una wallet de Cashu, la mint paga la factura retenida por ti, y ese pago se queda en curso, a veces horas, hasta que Mostro libera o cancela. Mientras tanto tus fichas quedan congeladas, y si la mint o tu wallet dejan de esperar antes, la wallet puede perder la cuenta de esas fichas hasta que las recuperes. Para vender, mejor una wallet Lightning propia. Para comprar sí vale una factura de la mint, pero caduca pronto, así que si la operación tarda tendrás que dar otra; cuando te paguen, abre tu wallet para que reclame las fichas, y recuerda que esos sats los guarda la mint.

<!-- Comprobado (10 dic 2026): mientras la factura está retenida, el pago de la mint (melt, NUT-05) queda en PENDING y las fichas, en PENDING (NUT-07); la mint no puede cancelar un pago en curso por su cuenta; sus tiempos internos (por ejemplo, 60 y 120 s en Nutshell) solo cortan la espera, y hay casos documentados de wallets desincronizadas. Al cobrar con una factura de la mint (NUT-04), caduca según la mint y la wallet tiene que acuñar las fichas después del pago. Certeza media en cómo se porta cada mint concreta con una retención larga. -->

TuZona, TeVeoTodus y los tres bancos son inventados. Este manual no nombra ni recomienda ninguna plataforma ni casa de cambio.

En Cuba, Google Play casi nunca funciona sin VPN. Descarga cada app solo desde la web oficial de su proyecto, y nunca instales un APK que te pasen por Zapya o por chat si no puedes comprobarlo con lo que publica el propio proyecto. Lo mismo vale para *Despierta*: si te pasan una versión nueva del juego, compruébala como se explica en el Prólogo antes de instalarla.

**Los bitcoiners usamos Zapstore.** Además de la web oficial, es otro buen sitio para bajar apps. Es una tienda de apps para Android, abierta y construida sobre Nostr. Te dice quién publica cada app y, antes de instalarla, comprueba que el archivo es el mismo que publicó su desarrollador. Aun así, mira quién la publica. Zapstore se baja de su web oficial, https://zapstore.dev

<!-- # REVISAR: si zapstore.dev y su catálogo se abren desde Cuba sin VPN. Comprobado en zapstore.dev el 2026-12-10: tienda de apps para Android, de código abierto, con las fichas firmadas en Nostr; el teléfono comprueba la huella del archivo y el certificado de firma antes de instalar. Hay apps que su desarrollador todavía no ha reclamado. -->

<!-- # REVISAR: decidir el canal oficial de Despierta donde se publica la huella SHA-256 del certificado de firma (mejor en dos sitios, como hace Signal). -->
