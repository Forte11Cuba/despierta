# Capítulo 4: Rayo

**Manual del alumno**

Lee esto después de jugar el capítulo 4. Aquí no hay historia. Hablamos del juego, del Simulador y de Bitcoin de verdad. Si das un taller, puedes leerlo en voz alta con el grupo.

## Qué aprendiste

1. La cadena no sirve para todo. Su comisión no depende de cuánto mandas, y hay que esperar al menos un bloque.
2. Lightning es una red de canales encima de la cadena. Los pagos llegan al momento y no van en ningún bloque.
3. Un canal se abre con una transacción en la cadena y se cierra con otra. Dentro, dos personas se pagan todas las veces que quieran.
4. Un canal es como un cubo que no crece. Lo lleno es lo que puedes mandar. Lo vacío, lo que puedes recibir.
5. Un pago puede pasar por varios canales. Quien está en medio no se puede quedar con él. Si no cabe entero por ningún camino, la wallet lo parte. Llegan todos los trozos o ninguno.
6. Para cobrar por Lightning se hace una factura. Sirve una sola vez y caduca.
7. En una wallet de custodia, otro te guarda los sats. En una de autocustodia, son tuyos.

## 1. Por qué no todo va por la cadena

En el taller de Tomás, Rolando pagó por la cadena con la comisión más baja, "para ahorrar". Su pago se quedó en Pendiente toda la mañana, y su turbina esperó.

**La comisión de la cadena no depende del importe.** Cada bloque tiene un espacio limitado. Los mineros meten primero los pagos que pagan más por cada trocito de espacio. Por eso la comisión se cuenta en **sats por byte virtual** (en las wallets verás `sat/vB`), que es cuánto pagas por cada unidad de espacio que ocupa tu pago en el bloque. Un pago de 500 sats y uno de 5 millones ocupan más o menos lo mismo, así que pagan una comisión parecida. Para un pago pequeño, esa comisión puede ser una parte grande de lo que mandas.

**Hay que esperar.** Un pago por la cadena no vale hasta que entra en un bloque, como viste en los capítulos 1 y 2. Eso son unos diez minutos de media, si pagaste una comisión normal. Si pagaste poco y hay muchos pagos esperando, pueden ser horas o días. A Rolando le entró a media tarde.

Las wallets te dejan elegir la comisión, como Naranjita al abrir el canal, entre baja, normal o alta. Lo barato sale caro cuando hay prisa. Hay formas de acelerar un pago que se quedó atascado. Las verás en el capítulo 8.

Para pagar un café, un rebobinado o una remesa, esperar un bloque y pagar esa comisión cada vez no tiene sentido. Para eso nació Lightning.

## 2. Lightning, una red de canales

**Lightning** es una red de pagos que funciona encima de Bitcoin. No es otra moneda. Lo que se mueve son sats, los mismos de la cadena. Lo que cambia es el camino.

La idea es que, en vez de apuntar cada pago en la cadena, dos personas bloquean unos sats en la cadena **una sola vez**. A partir de ahí, se pagan entre ellas todas las veces que quieran, **al momento**, y solo lo saben ellas dos. Cuando terminan, apuntan en la cadena cómo quedó el reparto. Eso es un **canal**.

Y como muchos tienen canales con muchos, un pago puede ir saltando de canal en canal hasta llegar a quien sea. Por eso Lightning es una red.

Lo que ganas:

- **Rapidez:** el pago llega en un segundo o dos.
- **Comisiones muy pequeñas:** muchas veces, uno o unos pocos sats.
- **Pagos pequeños:** tiene sentido pagar 500 sats, o menos.

A cambio, necesitas conexión, tu canal tiene un tamaño fijo y hay que entender un poco cómo funciona. De eso va este manual.

## 3. El canal, una caja fuerte y dos cubos

Tomás empezó con una **caja fuerte de dos cerraduras**, con una llave tuya y otra suya. Solo se abre con las dos. Es una buena imagen de un canal de verdad:

- **La caja** es una dirección de la cadena que necesita **dos firmas** para gastar, la tuya y la del otro. Se llama **multifirma 2 de 2**. Nadie puede sacar los sats sin la firma del otro.
- **Guardar el dinero en la caja** es abrir el canal. Eso sí va a la cadena, una vez.
- **La hoja firmada** es el reparto, cuánto es de cada uno. La primera se firma antes de cerrar la caja. Así nadie guarda su dinero sin poder recuperarlo. Cada pago cambia el reparto, y los dos firman una hoja nueva. Cada uno guarda su copia. En Lightning real, esa "hoja" es una transacción ya firmada que nadie publica mientras el canal sigue abierto.
- **Cerrar el canal** es abrir la caja y repartir según la última hoja.

Después, Tomás convirtió lo de la caja en agua, en dos cubos. **El tamaño del cubo es la capacidad del canal:** lo que se guardó en la caja. Un canal de 10 es un cubo de 10 litros; uno de 500, un tanque. En su banco había dos cubos iguales unidos por un tubo. Uno tuyo y uno suyo.

- **Abrir el canal** es llenar tu cubo. En Bitcoin, es una transacción en la cadena que bloquea tus sats en el canal. Paga su comisión y espera su bloque, como cualquier otra. Tú abriste un canal con 10 000 sats. De ellos, 200 fueron de comisión y el canal quedó en **9 800**.
- **Pagar dentro del canal** es pasar agua de un cubo al otro por el tubo. No se apunta en la cadena. Solo cambia el reparto.
- **El total no cambia.** Lo que hay en los dos cubos, sumado, es siempre lo mismo. A ese total se le llama **capacidad** del canal. La del tuyo es 9 800.
- **Cerrar el canal** es que cada uno se lleve su agua. Es otra transacción en la cadena, con su comisión y su bloque. Cada uno recibe en la cadena lo que tenía de su lado.

En la hoja de "La cadena" solo se escribieron dos líneas: "Abrir canal: 10" y "Cerrar canal: (tu nombre) 9 · Tomás 1". Los pagos de en medio no salieron ahí. Tomás lo resumió: *"Dos líneas en la cadena. Y en medio, todos los pagos que quieras."* Por eso hoy esperaste un bloque para abrir el canal. Pero solo una vez. Lo de tu tía y lo que venga después ya no espera.

**¿Y si el otro desaparece?** Tomás lo dijo: *"Tu copia ya lleva mi firma, y vale como mi llave. Con ella la abres tú, aunque tarda más."* Un canal se puede cerrar de dos formas. Lo normal es cerrarlo de acuerdo. Los dos firman el reparto final y sale en el siguiente bloque. Si el otro no responde, puedes cerrarlo tú solo. Ese cierre se llama **cierre forzoso**. También recuperas lo tuyo, pero tarda más y suele costar más comisión. Quien fuerza el cierre espera un tiempo antes de poder gastar sus sats, a menudo de un día a dos semanas. El otro recibe lo suyo sin esa espera. Nadie puede quedarse con lo que es tuyo, pero si cierras tú, te toca esperar.

> **Para saber más, por qué nadie hace trampa al cerrar.** Tomás dijo que quien intente abrir la caja con una hoja vieja lo pierde todo. Cada vez que el reparto cambia, los dos firman el nuevo y se dan una forma de castigar a quien intente cerrar con un reparto viejo. Si alguien cierra con un reparto antiguo que le conviene, el otro tiene un plazo para demostrarlo y quedarse con todo el canal. Por eso tu wallet (o un servicio que vigila por ti) tiene que conectarse de vez en cuando. Si tu teléfono pasa muchos días sin conexión, ese plazo puede correr sin que nadie mire. Conéctala cada pocos días; tu wallet te dice cuánto tiempo puede pasar sin conexión.

## 4. El cubo, lo que puedes mandar y lo que puedes recibir

Esto es lo más importante del capítulo, y lo que más confunde a quien empieza con Lightning.

Faro lo dijo así: *"Lo lleno es lo que puedes mandar. Lo vacío, lo que puedes recibir. Y el cubo no crece."*

En "La ruta", Tomás dibujó lo mismo visto desde arriba. Cada canal, un tubo entre dos casas, con las gotas dentro. **Tus gotas**, en tu punta, son lo que puedes mandar. **Las del otro**, en la suya, son lo que te puede mandar a ti, tu hueco. Al pagar, las gotas corren por el tubo, pero no salen de él. El total del canal no cambia.

- **Lo que puedes mandar** es lo que tienes de tu lado del canal. Se llama **liquidez de salida**.
- **Lo que puedes recibir** es lo que tiene el otro de su lado, el hueco de tu cubo. Se llama **liquidez de entrada**.

**Por qué no cabía lo de tu tía.** Abriste el canal con tus sats, así que todo estaba de tu lado, con 9 800 para mandar y 0 para recibir. El cubo, lleno. En el dibujo de Tomás, todas las gotas en tu punta del tubo y ninguna en la del nodo. La tía intentó mandarte 8 000 y no había hueco. No era culpa suya ni de Lightning. Es como funciona un canal que acabas de abrir con tu dinero.

**Cómo se hace hueco.** Pagaste a Tomás 8 000 por tu canal. Esos 8 000 pasaron a la otra punta y dejaron 8 000 de hueco. Entonces la factura de tu tía sí cupo. Lo que mandas hace sitio para lo que te llega.

| Momento | Puedes mandar | Puedes recibir |
|---|---|---|
| Canal recién abierto | 9 800 | 0 |
| Después de pagar a Tomás | 1 800 | 8 000 |
| Después de recibir de tu tía | 9 800 | 0 |

**En la vida real, hay hueco de varias formas:**

- **Gastando por Lightning**, como hiciste tú. Cada pago que haces deja sitio para cobrar.
- **Con un canal que otro abre hacia ti.** Si alguien abre un canal contigo poniendo él los sats, el cubo empieza lleno de su lado, y tú puedes recibir desde el principio.
- Hay más formas, que verás más adelante.

**Quien sobre todo cobra necesita hueco.** Un taller como el de Tomás, una cafetería o quien recibe remesas cobra más de lo que paga. Su cubo se llena pronto. Si se llena del todo, deja de poder cobrar por ese canal. Por eso a quien vende le conviene tener canales con hueco, o pagar también por Lightning sus gastos (a sus proveedores, por ejemplo), para que el agua siga corriendo.

**Las wallets reales suelen avisarte antes.** En el juego, Naranjita te dejó crear una factura que no cabía, para que vieras qué pasa. Muchas wallets reales te dicen, al crear la factura, cuánto puedes recibir, o te avisan si no hay hueco. Mira ese número antes de pasarle una factura a alguien.

> **Para saber más. El cubo nunca se vacía ni se llena del todo.** En Lightning real, cada lado tiene que dejar en el canal una **reserva** que no puede mandar. Está en torno al 1 % de la capacidad, pero nunca por debajo de un mínimo de unos cientos de sats. Además, quien abre el canal deja apartada la comisión que costaría cerrarlo, y unos cientos de sats más para que el cierre se pueda acelerar si hace falta. En un canal grande eso es poco. En uno tan pequeño como el del juego (9 800), se comería más de una décima parte, y solo con los mínimos. Por eso muchos nodos no aceptan canales tan pequeños. Piden al menos 10 000 o 20 000 sats para abrir uno, y muchos, bastante más.

## 5. Rutas y comisiones

En "La ruta", el plano de Tomás, cada casa con canales era un **nodo**. En Lightning, un nodo es quien tiene canales. Si tiene varios, puede pasar pagos de otros, como Tomás. Le pagaste a Mayra sin tener canal con ella. Tu pago pasó por la casa de Tomás, que sí lo tenía. En cada canal pasaron 3 gotas. Tomás no le pasó tus mismas gotas. Le pagó a Mayra 3 de las suyas por su canal con ella, y cobró tus 3 por el canal que tiene contigo.

Así funciona la red. Tu wallet busca sola un camino de canales hasta quien cobra. Eso es una **ruta**. Para que el pago pase, **cada tramo tiene que tener bastante del lado que manda**. Si en un tramo no hay bastante, la wallet prueba otro camino. Si no encuentra ninguno, el pago falla y tus sats no se mueven. Eso le pasó a tu tía. *"Que no encontró camino."*

**Un pago que no cabe entero se parte.** En el último dibujo, tenías que pagarle 5 a Yosvany y no cabían por ningún camino. Por Tomás cabían 3, y por Mayra, 2. Mandaste 3 por un camino y 2 por el otro. Las primeras gotas esperaron apartadas, en medio de los tubos. En la realidad, esos sats siguen en el canal, apartados, y no son de nadie hasta que el pago llega o vuelve. Yosvany solo cobró cuando llegaron todas. Pasa cuando el pago es grande para los canales por los que va. Tu wallet lo parte en trozos y los manda por caminos distintos. Se llama **pago dividido** (en inglés, MPP). Lo hace sola. Tú solo ves "Pagado" o "No se pudo pagar". Y es todo o nada. Quien cobra no se queda con los trozos hasta que llegan todos; si falta alguno, tras un minuto o dos devuelve todos y tus sats no se mueven.

<!-- REVISAR: plazo del pago dividido, "un minuto o dos" (BOLT 4 pide al menos 60 s; LND espera unos 120 s). "Siguen en el canal, apartados": los sats en camino quedan reservados en cada canal (HTLC) hasta que el pago se completa o vuelve. "Con pagos grandes pasa a menudo": las wallets parten sobre todo los pagos que no caben enteros por un camino. -->

**Quien está en medio no se puede quedar tu pago.** Tomás lo dijo: *"O llega el pago, o vuelven a ti."* El pago va con un candado. Solo se suelta, tramo a tramo, cuando llega a quien cobra. Si algo falla por el camino, vuelve todo a quien pagó.

**Las comisiones de enrutamiento.** En el dibujo de Tomás, nadie cobraba por pasar las gotas. En la red real, quien pasa un pago por sus canales **suele cobrar una comisión pequeña**, casi siempre un sat fijo, o ninguno, más una parte muy pequeña de lo que pasa. Cada nodo pone la suya, y la paga **quien envía**. Antes de pagar, tu wallet te enseña cuánto calcula que costará, o lo máximo que está dispuesta a pagar.

<!-- Comisiones de enrutamiento habituales: base 0–1 sat y una parte proporcional de decenas a cientos de partes por millón. Sin cifras en el texto. -->

En el juego, al pagar a Tomás, Naranjita te mostró *"Comisión: 0"* y una nota que dice que hoy el nodo de Naranjita no cobra por pasar tus pagos. Es una decisión del juego. En la vida real, lo normal es pagar algo, aunque sea muy poco. Por eso hay que mirar siempre la comisión en el resumen antes de tocar Pagar.

> **Para saber más sobre el candado.** Quien cobra crea un secreto y pone en la factura una huella de ese secreto (la huella del capítulo 2). Cada tramo de la ruta solo cobra si enseña el secreto, y el secreto solo lo conoce quien cobra. Cuando quien cobra lo revela para cobrar, cada nodo de en medio puede cobrar al anterior. Si el secreto no aparece a tiempo, cada tramo vuelve a su dueño. En inglés se llama HTLC. A veces un pago se queda "en curso" un rato (raras veces, horas o incluso días) mientras se resuelve. No pagues otra vez, espera a que tu wallet diga si se pagó o si falló.

## 6. Las facturas

Para cobrar por Lightning, quien cobra hace una **factura**. Tú hiciste una para tu tía, de 8 000 sats y con la nota *"De tu tía"*. Tomás te enseñó la suya en un QR.

**Qué lleva una factura:**

- **El importe** (aunque hay facturas sin importe, en las que lo pone quien paga).
- **Una nota**, para saber de qué es.
- **A quién se paga:** el nodo que cobra.
- **Cuándo caduca.** Muchas wallets dan una hora; otras, más.
- **La huella del secreto** del candado (sección 5).

**Una factura se paga una vez.** Si se cobra, ya no vale más. Si no se cobra, sigue valiendo hasta que caduca. Por eso tu tía pudo reintentar la misma factura cuando hubo hueco. Si caduca, se hace otra.

**Cómo es.** Una factura es un texto largo que, en la red real, empieza por `lnbc` (`ln` de Lightning y `bc` de Bitcoin), seguido del importe. Por ejemplo, las de 8 000 sats suelen empezar por `lnbc80u1p`. En el juego empiezan por `lnbcrt`, porque son del Simulador. Se comparte copiándola o con un QR.

**Comprueba el final.** El principio es igual en todas las facturas del mismo importe. Lo que cambia es el resto. Por eso, al pegar una factura en un chat, se mira **el final**, como hiciste con la de tu tía. Hay programas maliciosos que cambian lo que copias por una factura suya.

**Antes de pagar, mira el resumen.** Comprueba el importe, la nota y la comisión. Si algo no cuadra, no pagues. Las facturas falsas son una estafa conocida. Las verás en el capítulo 7.

**La dirección Lightning.** Algunas wallets te dan una dirección parecida a un correo, como `nombre@dominio`. Quien te paga la escribe, y un servidor crea la factura por ti en ese momento. Es cómodo para cobrar muchas veces sin hacer facturas. Pero detrás hay un servidor que tiene que estar funcionando, y a menudo es de custodia (sección 8). La usarás en el capítulo 6.

## 7. Un pago por Lightning no está en ningún bloque

Faro te pidió buscar el pago a Tomás en Naranjita. *"En ninguno."* La apertura del canal, en cambio, sí estaba en un bloque.

Lo de dentro del canal no se apunta en la cadena. La cadena solo ve dos cosas: que se abrió un canal y, un día, que se cerró, con el reparto final. Todos los pagos de en medio no salen en ningún explorador de bloques.

**Eso da algo de privacidad, no toda.** Lightning deja menos rastro que la cadena, porque tus pagos no quedan a la vista de todos para siempre. Pero no es anónimo:

- Quien cobra sabe que le pagaste.
- Los nodos de la ruta ven pasar un pago de cierto importe, aunque normalmente no saben de quién ni para quién.
- El nodo con el que tienes tu canal ve mucho de lo que haces.
- La apertura y el cierre de tu canal sí están en la cadena, a la vista.

**Un pago por Lightning no tiene vuelta atrás.** No hay banco al que reclamar. Si pagas por adelantado, que sea a quien conoces. Tomás cobra antes porque *"ya me dejaron colgado una vez"*. Tú, al revés, no pagues antes a un desconocido.

## 8. Custodia y autocustodia en Lightning

En el taller viste tres formas de pagar:

| | Rolando | Mercy | Tú |
|---|---|---|---|
| Por dónde | La cadena (on-chain) | Lightning, con LaChispa | Lightning, con Naranjita |
| Cuánto tardó | Hasta media tarde | Al momento | Al momento |
| ¿Quién guarda los sats? | Él | Quien le da el servicio | Tú |

**Custodia.** En una wallet de custodia, quien da el servicio guarda los sats y lleva los canales. Tú ves un saldo en la app. Es lo más fácil. No hay canales ni cubos de los que preocuparse, y muchas te dejan cobrar aunque tu teléfono esté apagado. Pero dependes de quien te los guarda. Si cierra, si le roban o si te bloquea la cuenta, tus sats se quedan dentro. Es lo que dijo Faro: *"Cada quien elige. Pero que sepa lo que elige."* Con una wallet de custodia, guarda solo lo del día a día, como hace Mercy con LaChispa.

**Autocustodia.** Con Naranjita, el canal es tuyo y sus claves salen de tus 12 palabras. Nadie se puede quedar con lo tuyo. Si el otro no colabora, cierras el canal y lo recuperas en la cadena (sección 3). A cambio, te toca entender lo del cubo y cuidar tu copia.

**Las 12 palabras y los canales.** Esto es importante, y no todas las wallets lo hacen igual:

- **Lo que tienes en la cadena** siempre se recupera con tus 12 palabras.
- **Lo que tienes en un canal** depende de la wallet. Las 12 palabras solas no guardan cómo está repartido cada canal en cada momento. Algunas wallets guardan una copia cifrada de ese estado en un servidor. Así, con tus 12 palabras, lo recuperas todo. Es lo que hace Naranjita en el juego (lo dice en Ajustes: *"Tus 12 palabras recuperan también tu saldo de Lightning"*). Otras te piden además que guardes un archivo de copia de los canales, y lo vuelvas a guardar cada vez que abres uno. Ojo, ese archivo no recupera el canal. Sirve para pedirle al otro que lo cierre, y lo tuyo vuelve a la cadena después de la espera (sección 3).

Antes de meter dinero en una wallet Lightning de autocustodia, lee en su ayuda **qué hace falta para recuperarla**. Y prueba la copia con poco, como en el capítulo 3.

<!-- # REVISAR (a comprobar por la persona): cómo recupera Zeus con el nodo dentro del teléfono; se cree que con semilla aezeed de 24 palabras más el archivo de copia de canales (SCB). Si es así, citarlo en "Las apps de verdad". -->

## 9. Remesas por Lightning

Tu tía Carmen vive fuera de Cuba y no sabía nada de Bitcoin. En el juego, se bajó una wallet, compró unos sats y pagó tu factura. Te llegó en un segundo, sin que nadie se quedara un pedazo por el camino, salvo una comisión pequeña. En la vida real, también cobra algo la casa donde tu tía compra los sats.

**Si alguien de fuera quiere mandarte algo por Lightning:**

1. **Que se instale una wallet con Lightning** desde la tienda oficial de su teléfono o desde la web oficial de quien la hace, y que mire quién la publica.
2. **Que compre sats donde vive**, en un sitio con buena reputación en su país, con los cuidados de siempre, que son empezar con poco y no dejarlos guardados allí más de lo necesario. Este manual no recomienda ninguna casa de cambio.
3. **Si su wallet le da unas palabras, en papel.** Nadie se las pide. Tampoco tú.
4. **Antes de que te pague, mira tu hueco.** Si tu canal está lleno de tu lado, no te cabe. Haz hueco o usa una wallet que pueda recibir esa cantidad.
5. **Hazle la factura**, pásasela y que compruebe el importe antes de pagar.

**Cuidado con quien promete.** Tu tía preguntó: *"¿Eso no es lo de las estafas?"* Las estafas te prometen ganar. Mandar sats no promete nada. Es mandar. Si alguien le ofrece a tu familia "invertir en bitcoin" para que gane, que desconfíe.

**¿Y de sats a pesos?** Dónde y cómo se cambian sats por pesos en Cuba, entre personas, lo verás en el capítulo 6.

## 10. Los canales del Simulador

Todo lo de este capítulo ocurrió en el **Simulador**: tu canal, el pago a Tomás y la remesa de tu tía. Naranjita no se conecta a ninguna red. El nodo de Naranjita, el canal y las facturas los crea el juego dentro de tu teléfono. Por eso sus facturas empiezan por `lnbcrt` y no por `lnbc`, y no se pueden pagar desde ninguna wallet real. Lo recuerda Naranjita en **Ajustes › Acerca de**, donde dice que sus sats son del Simulador y no tienen valor real.

Y como en el capítulo 3, las 12 palabras de Naranjita son solo para el juego. Ahora también "recuperan tu saldo de Lightning", pero solo dentro del juego. Nunca las copies a un papel de verdad, y nunca escribas en el juego las palabras de una wallet real.

## Lo que el juego simplificó

- **La caja fuerte, los cubos y las gotas.** Son imágenes. Un canal real no tiene caja, agua ni tubo. Es un acuerdo firmado entre dos, con los sats bloqueados en la cadena en una dirección de dos firmas. Tomás dijo que cerrar tú solo "tarda más", pero no cuánto. A menudo, de un día a dos semanas. Tampoco dijo que el castigo por usar una hoja vieja solo funciona si alguien vigila (sección 3).
- **Un canal sin reserva ni costes.** El canal del juego se llena y se vacía del todo, y la factura de tu tía cupo justo. En la realidad, la reserva y lo que se aparta para el cierre se comerían más de una décima parte de un canal tan pequeño, y muchos nodos no lo aceptarían (sección 4).
- **El nodo de Naranjita, la única puerta.** Tu tía te pagó "por el nodo de Naranjita", y Tomás tenía canal con él. En la red real, un pago suele pasar por varios nodos que no conoces.
- **Sin comisiones de enrutamiento.** En "La ruta" nadie cobra, y hoy el nodo de Naranjita no cobra por pasar tus pagos. En la realidad, lo normal es pagar una comisión pequeña.
- **Una confirmación para usar el canal.** Tu canal se pudo usar con un solo bloque. Cuántos bloques hay que esperar depende de la wallet y del nodo. A veces uno, a veces varios. Algunas wallets te dejan usarlo antes, si te fías de quien está al otro lado.
- **Sin aviso al crear la factura.** Naranjita te dejó crear una factura que no cabía. Las wallets reales suelen avisar antes.
- **Abrir con todo.** Pusiste en el canal todo lo que tenías en la cadena. Algunas wallets reales te piden dejar unos sats fuera, en la cadena, por si hay que acelerar un cierre. Algunas apartan unos 10 000 sats por canal.
- **Tu tía, en un rato.** En el juego, tu tía instaló una wallet y compró sats en una mañana, con ayuda. En la vida real, la primera vez lleva más tiempo, y conviene hacerlo con calma.
- **"La ruta" tiene solo cuatro niveles.** Elegir la ruta más barata, comisiones de ruta o un nodo que se cae quedan para más adelante.
- **Las gotas de los demás, a la vista.** En el dibujo de Tomás ves cuántas gotas tiene cada uno en cada canal, y eliges tú por dónde va cada trozo del pago. Tu wallet no lo ve. Sabe cuánto hay en cada canal, pero no de qué lado. Prueba un camino; si falla, aprende y prueba otro. Y decide sola en cuántos trozos parte el pago.
- **Naranjita no se conecta a ninguna red.** Está previsto un Modo Simulador real, todavía en preparación, que la conectaría a una red de prueba de verdad.

## Compruébalo tú

1. **Los dos cubos.** Toma dos vasos iguales y una jarra. Echa agua en un vaso. Ese es tu canal recién abierto. Pasa agua de uno a otro varias veces. ¿Cambia el total? ¿Cuánta agua puede recibir el vaso lleno? Mejor en grupo, cada uno con su vaso, pasando agua de mano en mano, como en "La ruta".
2. **La comisión de la cadena.** Si tienes conexión, abre mempool.space y mira las comisiones de hoy en `sat/vB`: baja, media y alta. Multiplica la media por 140 (más o menos lo que ocupa un pago sencillo). ¿Cuántos sats saldría pagar un café por la cadena?
3. **La red Lightning.** En mempool.space, busca la sección Lightning. Mira cuántos nodos y cuántos canales hay hoy, y cuánta capacidad suman.
4. **El principio de una factura.** Si alguien de confianza usa una wallet Lightning real, pídele que cree una factura y te enseñe el texto. Fíjate en cómo empieza: `lnbc`, el importe y `1p`. Compáralo con otra factura del mismo importe. El principio es igual y el final, distinto. No la pagues.
5. **Tu hueco.** Piensa en alguien que cobra mucho y paga poco, como una cafetería, un mensajero o un taller. Si cobrara por Lightning, ¿qué le pasaría a su cubo al final del día?

## Seguridad

- **Un pago por Lightning no tiene vuelta atrás.** Paga por adelantado solo a quien conoces.
- **Antes de pagar, mira el importe, la nota y la comisión** en el resumen. Si algo no cuadra, no pagues.
- **Al pegar una factura o una dirección, comprueba el final.** Hay programas que cambian lo que copias.
- **Si un pago se queda "en curso", no pagues otra vez.** Espera a que la wallet diga si se pagó o si falló.
- **En una wallet de custodia, guarda solo lo del día a día.** Los sats los tiene otro.
- **Antes de meter dinero en una wallet Lightning de autocustodia, averigua cómo se recupera.** Prueba la copia con poco.
- **Instala las wallets solo desde la tienda oficial o desde la web oficial** de quien la hace, y mira quién la publica.
- **Desconfía de quien te promete ganar** con bitcoin, sea a ti o a tu familia de fuera.
- Las 12 palabras de Naranjita son solo para el juego. Nunca escribas en el juego las palabras de una wallet real.

## Glosario del capítulo 4

- **Lightning:** una red de canales encima de la cadena de Bitcoin. Los pagos llegan al momento, suelen costar muy poco y no van en ningún bloque.
- **Canal:** sats que se bloquean una vez en la cadena para que dos se paguen muchas veces, al momento. Abrir y cerrar se apuntan en un bloque; los pagos de dentro, no.
- **Capacidad:** el total de un canal, lo de un lado más lo del otro. No cambia mientras el canal está abierto.
- **Liquidez de salida:** lo que tienes de tu lado del canal, es decir, lo que puedes mandar. Lo lleno del cubo.
- **Liquidez de entrada:** lo que tiene el otro de su lado, es decir, lo que puedes recibir. Lo vacío del cubo.
- **Cierre forzoso:** cerrar un canal sin el acuerdo del otro. Recuperas lo tuyo, pero tarda más.
- **Nodo (en Lightning):** quien tiene canales y pasa pagos.
- **Ruta:** el camino de canales por el que pasa un pago. En cada tramo tiene que haber bastante del lado que manda.
- **Pago dividido (MPP):** un pago que la wallet parte en trozos y manda por caminos distintos, porque entero no cabe por ninguno. Llegan todos los trozos o ninguno.
- **Comisión de enrutamiento:** lo que cobra un nodo por pasar un pago por sus canales. Suele ser muy pequeña y la paga quien envía.
- **Factura:** lo que haces para cobrar por Lightning. Dice cuánto y a quién, sirve una sola vez y caduca.
- **Dirección Lightning:** una dirección parecida a un correo (`nombre@dominio`) para cobrar sin hacer una factura cada vez. Detrás hay un servidor.
- **On-chain:** en la cadena. Así llama Naranjita a tu saldo de la cadena y a recibir con tu dirección.
- **`sat/vB`:** sats por byte virtual. Así se mide la comisión de la cadena, por el espacio que ocupa el pago, no por el importe.
- **Custodia:** cuando otro guarda tus sats por ti. Es más fácil, pero si quien los guarda cierra o te bloquea, tus sats se quedan dentro.

## Preguntas para repasar

1. Tu primo quiere pagarte 300 sats por la cadena "porque así es más seguro". ¿Qué le explicas de la comisión? ¿Qué le propones?
2. Acabas de abrir un canal de 50 000 sats con tus sats. Un cliente quiere pagarte 5 000 por Lightning y no le llega. ¿Por qué? ¿Qué puedes hacer?
3. Un amigo dice: "En Lightning, los nodos por los que pasa mi pago se pueden quedar con mis sats". ¿Tiene razón?
4. Te mandan una factura por un chat y, al pegarla en tu wallet, el importe es el doble de lo acordado. ¿Qué haces?
5. Tu vecina guarda todo su dinero en una wallet de custodia "porque es más fácil". ¿Qué ventaja tiene? ¿Qué riesgo? ¿Qué le aconsejas?

### Respuestas orientativas

1. La comisión de la cadena no depende del importe, sino del espacio que ocupa el pago. Para 300 sats, la comisión puede ser una parte grande del pago, o más que el pago si hay muchos esperando. Y además hay que esperar un bloque. Por Lightning llega al momento y la comisión suele ser de uno o pocos sats.
2. Porque el canal está lleno de tu lado. Puedes mandar 50 000 y recibir 0. No hay hueco. Puedes pagar algo por Lightning para hacer hueco, o conseguir un canal que alguien abra hacia ti.
3. No. Un pago va con un candado. O llega entero a quien cobra, o vuelve a quien pagó. Los nodos de en medio pueden cobrar una comisión pequeña, que tu wallet te enseña antes, pero no quedarse con el pago.
4. No pagas. Avisas a quien te la mandó, por otro camino si puedes, y le pides una factura nueva. Puede ser un error, o que alguien cambió la factura por el camino. Un pago por Lightning no tiene vuelta atrás.
5. La ventaja es que es fácil, no hay canales de los que preocuparse y puede cobrar con el teléfono apagado. El riesgo es que los sats los tiene otro, y si cierra, le roban o le bloquea la cuenta, se quedan dentro. Que guarde ahí solo lo del día a día, y lo demás en una wallet de autocustodia con su copia en papel.

## Las apps del juego y las de verdad

Las apps del juego son de mentira, y sus sats no tienen valor. Naranjita se inspiró en parte en wallets Lightning reales. Aquí tienes algunas. **Esto no es una recomendación:** investiga por tu cuenta antes de usar cualquiera, y empieza con poco. La lista completa está en la pantalla de créditos del juego (el botón "i").

- **Phoenix** (autocustodia; Lightning y cadena). Wallet Lightning de la empresa ACINQ. Usa un solo canal con ACINQ, que abre y amplía sola cuando hace falta, así que usas Lightning sin pensar en canales. Copia con 12 palabras. Lo primero que recibes paga la apertura de tu canal. No empieces con una cantidad tan pequeña que se la coma la comisión. ACINQ cobra también su propia comisión al enviar y al ampliar el canal. Mírala antes de confirmar. Para cobrar, ten la app abierta y con datos. Tu canal es siempre con ACINQ. Web oficial: https://phoenix.acinq.co · GitHub: https://github.com/ACINQ/phoenix/releases
- **Zeus** (autocustodia; Lightning y cadena). Para quien quiere aprender más. Puede llevar un nodo dentro del teléfono o manejar tu propio nodo a distancia. Con el nodo dentro del teléfono gasta bastantes datos y batería. Si la conectas a una cuenta de un servidor ajeno, esa parte es custodia. Web oficial: https://zeusln.com · GitHub: https://github.com/ZeusLN/zeus/releases
- **LaChispa** (custodia; Lightning). La que usa Mercy en la historia. Wallet Lightning sencilla que se conecta a un servidor LNbits. Tu saldo vive en ese servidor, y quien lo lleva guarda tus sats. Para el día a día, con poco. Solo es tuya del todo si el LNbits va sobre tu propio nodo. Web oficial: https://app.lachispa.me · GitHub: https://github.com/lachispame/lachispa/releases

<!-- # REVISAR: disponibilidad de Phoenix en Cuba; que app.lachispa.me sea la web oficial de LaChispa; que cada web oficial enlace el GitHub citado (canon/apps.yaml, comprobado el 2026-12-08). -->

En Cuba, Google Play casi nunca funciona sin VPN. Descarga cada app solo desde la web oficial de su proyecto, y nunca instales un APK que te pasen por Zapya o por chat si no puedes comprobarlo con lo que publica el propio proyecto. Lo mismo vale para *Despierta*: si te pasan una versión nueva del juego, compruébala como se explica en el Prólogo antes de instalarla.

**Los bitcoiners usamos Zapstore.** Además de la web oficial, es otro buen sitio para bajar apps. Es una tienda de apps para Android, abierta y construida sobre Nostr, una red de mensajes que no tiene dueño. Te dice quién publica cada app y, antes de instalarla, comprueba que el archivo es el mismo que publicó su desarrollador. Aun así, mira quién la publica. Zapstore se baja de su web oficial, https://zapstore.dev

<!-- # REVISAR: si zapstore.dev y su catálogo se abren desde Cuba sin VPN. Comprobado en zapstore.dev el 2026-12-10: tienda de apps para Android, de código abierto, con las fichas firmadas en Nostr; el teléfono comprueba la huella del archivo y el certificado de firma antes de instalar. Hay apps que su desarrollador todavía no ha reclamado. -->

<!-- # REVISAR: decidir el canal oficial de Despierta donde se publica la huella SHA-256 del certificado de firma (mejor en dos sitios, como hace Signal). -->
