# Capítulo 5: El apagón

**Manual del alumno**

Lee esto después de jugar el capítulo 5. Aquí no hay historia. Hablamos del juego, del Simulador y de Bitcoin de verdad. Si das un taller, puedes leerlo en voz alta con el grupo.

Si te quedas con una sola cosa de este capítulo, que sea esta. **Si otro guarda tu dinero, no es tuyo del todo.** Vale para una plataforma de cambio y vale para las fichas. Por eso, en manos de otro, **poco y por poco tiempo.**

## Qué aprendiste

1. Lightning necesita conexión. En un apagón sin datos, no se paga ni se cobra por Lightning.
2. Una mint guarda los sats y a cambio da fichas (ecash). Las fichas se pasan de mano en mano, también sin internet.
3. Los sats de tus fichas los tiene la mint. Confías en ella. Si desaparece, tus fichas no valen nada.
4. Quien cobra fichas sin conexión no puede saber si ya se gastaron. Por eso, sin datos, se cobra poco y a gente de confianza.
5. Un vale de papel es al portador. Quien tiene el papel, o una foto de su QR, tiene las fichas. Se canjea en cuanto hay datos.
6. La mint firma las fichas a ciegas, como quien sella un sobre cerrado. Al cobrar, comprueba que el sello es suyo y mira su cuaderno de fichas cobradas. Cuando las cobra otra persona, no puede unir quién las cargó con quién las cobró. Pero sabe cuánto entra y cuánto sale.
7. Una plataforma de cambio que guarda tu dinero puede congelar los retiros. En la pantalla ves un saldo; el dinero lo tiene ella.
8. Cualquiera puede inventarse una moneda y decir que va a subir. Bitcoin no es eso. Si te prometen ganar, desconfía.

## 1. Sin datos, no hay Lightning

La primera noche del apagón, quisiste pagar el café de Mercy con Naranjita: *"Sin conexión."* A Mercy, LaChispa tampoco le abría.

Un pago por Lightning es una conversación entre teléfonos y nodos. Tu wallet busca una ruta, cada nodo del camino pasa el pago y quien cobra lo acepta. Todo eso necesita internet.

- **Para pagar,** siempre hace falta conexión.
- **Para cobrar** con una wallet de autocustodia, tu teléfono tiene que estar conectado en ese momento.
- **Con una wallet de custodia,** el servidor puede cobrar por ti aunque tu teléfono esté apagado. Pero para ver ese saldo o gastarlo, también necesitas datos.

La cadena tampoco ayuda. Mandar un pago a la red necesita conexión, y quien cobra no puede comprobarlo sin ella. Cuando se cae todo, la conexión es lo primero que falta. Para eso sirvieron las fichas.

## 2. La mint y las fichas

Faro lo explicó con un parque de diversiones: *"Das el dinero en la caseta y te dan fichas. Dentro, pagas con fichas, de mano en mano. Cuando te vas, devuelves las fichas y te dan el dinero."*

La caseta es la **mint**, un servidor que guarda sats y, a cambio, da **fichas** por el mismo valor. A esas fichas digitales también se les llama **ecash** (efectivo electrónico, en inglés). En la vida real, el sistema más usado para esto con Bitcoin se llama **Cashu**, un protocolo abierto, que cualquiera puede usar para montar una mint o hacer una wallet. Hay varias wallets de Cashu, como ElCaju. **Marañón**, la del juego, sigue los mismos pasos con nombre y diseño propios.

Lo que hiciste con Marañón tiene su nombre:

- **Cargar:** pagas una factura de Lightning a la mint y ella te da fichas por ese valor. Cargaste 2 500 sats pagando con Naranjita.
- **Pagar:** le pasas fichas a otra persona, como un texto o un QR. Ella las guarda en su wallet.
- **Canjear:** llevas a la mint las fichas que te dieron. La mint comprueba que no se gastaron antes y te da fichas nuevas, que solo conoce tu wallet. Desde ese momento, son tuyas y de nadie más.
- **Pasar a tu wallet:** le pides a la mint que pague una factura de Lightning con tus fichas. Las fichas desaparecen y los sats llegan a tu wallet. Lo hiciste con 500. Llegaron 498 a Naranjita.

En Marañón, como en muchas wallets de fichas, todo está en dos botones: **Recibir** (fichas, o cargar con Lightning) y **Enviar** (fichas, o pagar una factura por Lightning, que es como pasas tus fichas a tu wallet). En ElCaju es parecido.

<!-- # REVISAR: en ElCaju 0.3.0 (local), cargar se hace en Recibir › "Solicitar", que de momento solo crea una factura Lightning; comprobar el nombre en la versión publicada antes de citarlo. -->

**Por qué las fichas tienen esos valores.** Las fichas no son de cualquier cantidad. Valen 1, 2, 4, 8, 16, 32, 64… cada una el doble que la anterior. Yunior lo dijo: *"Con una de cada, sale cualquier número."* Pero no tienes una de cada. Tienes las que te tocaron. Al cargar 2 500, tu wallet pidió **2 048 + 256 + 128 + 64 + 4**, las menos fichas posibles, y la mint las firmó. Es lo que hace ElCaju. Con conexión, la mint te cambia las fichas grandes por pequeñas cuando hace falta. Sin conexión, no (sección 4).

## 3. La mint guarda tus sats

Esto hay que decirlo con toda la honestidad. **Mientras tienes fichas, los sats no son tuyos. Los tiene la mint.** Tus fichas son una promesa: "si me traes esto, te pago estos sats". Vale lo que vale esa promesa.

Es **custodia**, como LaChispa en el capítulo 4, y en algunas cosas más extrema:

- **No hay cuenta a tu nombre.** Las fichas no dicen de quién son. Si la mint cierra, no hay un saldo que reclamar ni un nombre en una lista.
- **Si la mint desaparece, las fichas no valen nada.** Faro: *"Si la caseta cierra, las fichas son plástico."* Puede cerrar porque quien la lleva se cansa, porque le roban, porque pierde el servidor o porque decide quedarse con los sats.
- **La mint puede negarse a canjear.** Las fichas no se pueden canjear en otro sitio.
- **No puedes comprobar del todo que la mint tiene todos los sats.** Una mint podría dar más fichas de las que puede pagar, y no se notaría hasta que muchos quisieran cobrar a la vez.
- **La mint también necesita conexión.** Los paneles de Pedrito mantenían su servidor encendido, pero sin datos en el barrio nadie podía llegar a él para cargar ni canjear.

**Conocer a quien lleva la mint ayuda, pero no quita el riesgo.** Pedrito es de la cuadra, y eso es mejor que una mint de alguien que nadie conoce. Pero Faro lo dijo: *"Que lo conozcas ayuda. Pero los sats los tiene él."* Antes de añadir una mint, hazte estas preguntas. ¿Quién la lleva? ¿Desde cuándo? ¿Qué pasaría si mañana no está?

**La regla de las fichas es poco y por poco tiempo.**

- En fichas, solo lo que vas a gastar pronto, lo de un día de apagón, como Yunior.
- En cuanto hay datos, lo demás **a tu wallet**, por Lightning o en la cadena, con tus 12 palabras.
- Tener fichas en **varias mints** reparte el riesgo, pero no lo quita. Las fichas de una mint solo se canjean en esa mint.

En el juego, la mint de Pedrito siguió funcionando todo el capítulo y nadie perdió fichas. En la vida real, no siempre es así.

## 4. Pagar sin conexión

La segunda noche pagaste el carbón de Yunior y el café de Mercy de teléfono a teléfono, sin datos. Se puede porque una ficha es, por dentro, un dato. Tu wallet se lo pasa a la otra con un QR (o con NFC, si las dos lo traen), y no hace falta preguntarle nada a nadie.

**El riesgo lo corre quien cobra.** Un dato se puede copiar. Quien te paga con fichas sin conexión podría haberle pasado las mismas fichas a otra persona antes. Es un **doble gasto**, como el de Yosvany en el capítulo 2. Aquí el único cuaderno que lo resuelve es el de la mint. **Vale la primera vez que esas fichas llegan a ella.** A quien llega segundo, la mint le dice que ya se gastaron. Y sin datos, nadie puede preguntarle.

Por eso Yunior dijo: *"Sin datos, normalmente cobro poquito. Y a gente que conozco."* Contigo hizo una excepción: te aceptó 2 048 sin poder comprobarlos, porque te conoce. Si cobras sin conexión:

- **Cobra poco.** Lo que no te importe perder si sale mal.
- **Cobra a gente que conoces,** a quien puedas reclamarle mañana.
- **Canjea en cuanto haya datos,** antes que nadie.

**Sin conexión, nadie parte fichas.** Para partir una ficha grande en pequeñas hace falta la mint. Sin datos, solo puedes pagar con las fichas que ya tienes. Por eso, para el carbón de 1 000, solo podías dar la de 2 048, y Yunior te dio el vuelto con un vale de papel y fichas sueltas que había cargado para eso. Para el café de 500, ya lo sabías, la de 512, y Mercy te devolvió 8 + 4. Si sabes que se viene un apagón, piensa con qué fichas vas a pagar. Con datos, la mint te las puede partir; sin datos, ya no.

**Qué fichas das.** Sin conexión, Marañón te sugería la ficha. En ElCaju, sin conexión, **eliges tú** las fichas que das, en una lista, y la wallet te enseña el total. Mira bien la cifra antes de enseñar el QR.

**Pasar una ficha sin canjearla.** Marañón te dejó pasar a Mercy la ficha que te dio Yunior sin canjearla. En ElCaju quedaría guardada hasta tener datos. Si Yunior ya la hubiera gastado, la perdería Mercy. Las fichas son al portador y pueden ir de mano en mano, pero cada mano que no las canjea suma un riesgo más.

<!-- Comprobado (revisión del 9 dic 2026): ElCaju sin conexión no sugiere fichas, se eligen a mano ("Envío offline"); lo recibido sin conexión queda pendiente hasta canjearlo. -->
<!-- # REVISAR con ElCaju: si permite preparar fichas sueltas antes, con datos. -->

> **Para saber más sobre la seguridad sin conexión.** Hay dos mejoras que traen algunas wallets de Cashu. No son para empezar. **La prueba de firma** (en Cashu, DLEQ) permite a quien cobra comprobar sin datos que esas fichas las firmó de verdad la mint, aunque no si ya se gastaron. **Las fichas bloqueadas a una clave** (en Cashu, P2PK) solo las puede cobrar quien tiene cierta clave privada. Si alguien te prepara fichas bloqueadas a tu clave, nadie más puede cobrarlas, ni siquiera quien te las dio. Pero hay que prepararlas con conexión, antes del pago. Quien las prepara puede añadir un plazo. Si no las cobras a tiempo, vuelven a él. Las dos juntas protegen más, porque sabes que las fichas son de la mint y que solo tú puedes cobrarlas.

<!-- # REVISAR con ElCaju: si comprueba DLEQ (NUT-12) sin conexión, si usa P2PK (NUT-11) y cómo, y si pasa fichas por NFC. -->

## 5. Los vales de papel

Yunior pagó su café con un papelito con un QR. Ese QR es un **vale**, fichas impresas. No hace falta un teléfono para recibirlo, pero sí para canjearlo.

**Un vale es al portador.** Quien tiene el papel tiene las fichas. Y no solo el papel. **Quien tiene una foto del QR, también.** El QR es el dinero, no el papel. Por eso a Mercy no le valió el vale que publicó en el grupo con una foto: alguien leyó el QR y lo canjeó primero. Yunior lo dijo: *"El papel no es el dinero. El QR sí. Quien lo lleve primero a la mint, cobra."*

**Quien hizo el vale puede cobrarlo hasta que lo canjees.** Para imprimir un vale, alguien tuvo esas fichas en su wallet. Si se guardó una copia, puede cobrarlo antes que tú. Aceptar un vale es fiarte de quien lo hizo, hasta que pase por la mint.

**Cómo se trata un vale:**

- **Como dinero en efectivo.** Doblado, guardado, que no se vea el QR.
- **Nunca le hagas foto ni lo publiques.** Ni para preguntar cómo se canjea.
- **Canjéalo en cuanto tengas datos.** Al canjearlo, la mint te da fichas nuevas que solo conoce tu wallet, y el papel y cualquier foto suya dejan de valer.
- **Acéptalo de quien conoces,** y por poco.

Y una cosa que muchos olvidan. **Guardar un vale es guardar fichas.** Los sats siguen en la mint.

## 6. Lo que sabe la mint

Cuando a Mercy no le valió el vale, le preguntaste a Faro cómo lo supo la mint. Te lo contó con un sobre, y al final: *"Eso es la firma a ciegas. Cuando Yunior cobra tus fichas, la ficha no le dice al banquero que eran tuyas."*

### Cómo firma sin mirar: el sobre con papel carbón

Es lo que te imaginaste con Faro. Vuelve a la caseta del parque. Dentro está **el banquero de la caseta**, con **un cuaderno** y **un sello para cada valor**: el de 1, el de 2, el de 4, el de 8… Así se hace una ficha:

1. **Escribes un secreto** en un papelito. Solo tú lo sabes. (De verdad lo hace tu wallet, sola, al azar, y no dice nada de ti.)
2. **Lo metes en un sobre forrado de papel carbón** y lo cierras.
3. **Llevas el sobre a la caseta y le pagas al banquero** el valor de la ficha. Por ejemplo, 512 sats.
4. **El banquero sella el sobre por fuera, sin abrirlo,** con su sello de 512. El papel carbón pasa el sello al papelito de dentro.
5. **Abres el sobre y lo tiras.** Te queda el papelito, tu secreto con el sello del banquero. **Eso es una ficha.** El sello dice cuánto vale.

Para pagar, das el papelito. Pero **tú sigues sabiendo el secreto**. Hasta que quien lo recibe lo cobra, podrías cobrarlo tú antes. Por eso, sin conexión, quien cobra se fía de quien paga (sección 4).

Quien lo cobra lo lleva a la caseta. El banquero lee el secreto y hace dos comprobaciones:

1. **¿El sello es suyo?** Comprueba que lo puso él, y por cuánto. El de 512 solo vale 512. Un sello falso, o de otra caseta, no cobra. Solo él puede comprobarlo, porque solo él tiene su sello.
2. **¿Está ya en el cuaderno?** Si esa ficha **no está apuntada**, la apunta y paga. Si **ya está**, no paga, porque alguien la cobró antes. Así nadie gasta dos veces la misma ficha. Es el cuaderno del que hablamos en la sección 4, y por eso a Mercy no le valió su vale.

**Lo importante es que el banquero nunca vio el secreto al sellar.** Selló un sobre cerrado, como muchos otros con el mismo sello de 512. Cuando Yunior le trae tu papelito, ve el secreto por primera vez y no tiene cómo saber a quién se lo selló. Por eso la mint no puede unir quién cargó con quién cobró. No sabe que tú le compraste carbón a Yunior. Eso sí, sabe cuántos de 512 selló, y cuándo. Y si cargas y cobras tú, te ve las dos veces. La firma a ciegas protege cuando quien cobra es otra persona.

**Pero el sobre no cambia lo de siempre:** los sats los guarda el banquero. Si la caseta cierra o él se va, los papelitos no valen nada.

**Por qué canjear deja sin valor la foto de un vale.** Al canjear, llevas el papelito viejo y, a la vez, **sobres nuevos y cerrados**, con secretos nuevos. El banquero apunta el viejo en su cuaderno y sella los nuevos. Desde ese momento, el papelito viejo y cualquier foto suya ya no cobran. Los nuevos solo los conoces tú.

**Cómo es de verdad.** No hay sobres ni papel carbón, es matemática. El "sobre" es un número al azar que tu wallet mezcla con el secreto para taparlo, y "abrir el sobre" es quitarlo después. A esto se le llama **firma a ciegas** (en los textos técnicos, *firma ciega*). La inventó David Chaum a principios de los años 80, y él mismo la explicó con un sobre forrado de papel carbón, para una votación secreta. Quien vota mete su papeleta en el sobre y quien comprueba firma por fuera sin ver el voto. Cashu usa otra versión, el intercambio de claves a ciegas de David Wagner (1996), tal como lo describió Ruben Somsen. Hay cuatro diferencias con el sobre:

- **El cuaderno:** el banquero busca en su cuaderno por **una huella del secreto**, y así cualquiera puede preguntar si una ficha ya se cobró sin enseñar el secreto.
- **"Paga"** no es dinero en la mano. La mint te da fichas nuevas (canjear) o paga una factura de Lightning (pasar a tu wallet).
- **El sello no lo puede comprobar cualquiera.** Como el banquero, solo la mint, con su clave. Comprueba que la firma es suya y de ese valor, y si no, no paga. Algunas wallets traen una prueba para comprobarlo sin ella (la DLEQ de la sección 4), pero ni así se sabe si la ficha ya se cobró.
- **El sello marcado.** Una mint tramposa podría usar contigo un sello que no usa con nadie más y reconocer después tus fichas. Las wallets lo evitan usando solo los sellos que la mint publica para todos.

<!-- Fuente comprobada (10 dic 2026): Chaum, Blind Signatures for Untraceable Payments, Crypto 82, Plenum, 1983, págs. 199-203. La analogía de los sobres forrados de papel carbón está en el artículo y la aplica primero a una votación secreta ("an election by secret ballot"); certeza alta. Empieza en la pág. 199 (certeza media sobre el corte con la 200). Wagner (1996) y Somsen (BDHKE), como los cita Cashu en NUT-00. Spec 05 §17.3. -->

**Lo que sí ve la mint:**

- **El valor de cada ficha que firma,** porque usa un sello distinto (una clave) para cada valor.
- **Cuánto entra y cuánto sale,** y cuándo.
- **Las facturas que paga y las que cobra,** cuando cargas o pasas a tu wallet.
- **Tu conexión,** si no la proteges: desde qué dirección de internet le hablas.
- Y, lo más importante, **tiene los sats.**

**En una mint pequeña, la privacidad es menor.** Si en la mint de la cuadra solo hay diez personas, y una carga 2 500 a las siete y otra canjea 1 000 a las ocho, es fácil adivinar quién le pagó a quién. Cuanta más gente usa una mint, más difícil es.

## 7. Pasar tus fichas a tu wallet

Cuando volvieron los datos, pasaste 500 en fichas a Naranjita y llegaron 498. Los 2 que faltan fueron la comisión del pago por Lightning, que salió de tus fichas.

**Cómo se hace en una wallet real,** paso a paso:

1. En tu wallet Lightning, crea una factura por lo que quieres recibir.
2. Cópiala y pégala en tu wallet de fichas, en **Enviar › Lightning** (así se llama en Marañón y en ElCaju). Sirve para pagar cualquier factura, no solo la de tu wallet.
3. La wallet de fichas le pregunta a la mint cuánto costará y te enseña el importe, la comisión y las fichas que salen.
4. La mint suele **apartar algo más** de comisión por si la ruta sale cara, y **te devuelve en fichas lo que sobra**.
5. Si todo cuadra, confirmas. Comprueba que el pago llegó a tu wallet.

En el juego, Marañón te dijo antes cuánto pedir (498) y después creaste la factura. Es una ayuda del juego. En muchas wallets reales, primero va la factura.

**Las comisiones de las fichas.** Al cargar, pagas la factura de la mint con tu wallet Lightning, y pagas la comisión de ruta, si la hay. En el juego fue 0, porque el nodo de Naranjita no cobra hoy por pasar pagos, como en el capítulo 4. Al pasar a tu wallet, pagas la ruta de ese pago. Además, algunas mints cobran una comisión pequeña por cada ficha que les entregas, al canjear o al pasar a tu wallet. La wallet te la enseña antes.

<!-- Comprobado: reserva de comisión y devolución (NUT-05, NUT-08) y comisión por ficha entregada (NUT-02). -->
<!-- # REVISAR (a comprobar por la persona): qué comisión muestra ElCaju al cargar y al pasar a Lightning. -->

## 8. La copia de las fichas

Marañón, en el juego, no te dio 12 palabras. Si pierdes el teléfono, pierdes las fichas, como si pierdes la cartera con el efectivo dentro.

En la vida real depende de la wallet. **Algunas wallets de fichas te dan 12 palabras** para recuperar tus fichas si pierdes el teléfono. Pero:

- **Solo funcionan si la mint sigue en pie.** Recuperar es pedirle a la mint que vuelva a reconocer tus fichas. Si la mint cerró, las 12 palabras no te devuelven nada.
- **Apunta tus mints.** Para recuperar, tienes que volver a añadir las mismas mints en la wallet nueva. Las palabras no las recuerdan. Apunta sus direcciones junto a la copia.
- **No son autocustodia.** Te protegen si pierdes el teléfono, no de la mint. Los sats los sigue teniendo ella.
- **Se cuidan igual:** en papel, en orden, sin foto ni nube, y nadie te las pide. Todas las reglas del capítulo 3.
- **Cada wallet, su copia.** Las palabras de tu wallet de fichas no son las de tu wallet Lightning. Una copia para cada una.

<!-- # REVISAR (a comprobar por la persona): cómo recupera ElCaju por semilla (NUT-13) y si pide volver a añadir las mints. -->

## 9. Rolando y Happy Pay

Rolando no quiso fichas de un vecino. Los 100 dólares que le mandó su hijo los puso en **Happy Pay**, una plataforma de cambio por internet que le recomendó un primo: *"Ahí no se derriten, y encima te duplican lo que metas, todos los meses."* Un día, la app le dijo: *"Cuenta en revisión. Retiros suspendidos."* Nadie dijo por qué ni hasta cuándo.

Happy Pay es **inventada**. Pero lo que le pasó a Rolando pasa de verdad.

**Qué es una plataforma de cambio de custodia.** Es una empresa que guarda tu dinero en sus cuentas y te deja comprar, vender o cambiar desde su app. En inglés se le llama *exchange*. Cuando tienes dinero ahí, **en la pantalla ves un saldo, pero el dinero lo tiene ella.** Lo pensaste tú: *"Ahí están, en su pantalla. Y no son suyos."*

**Qué puede hacer una plataforma así**, por sus propias razones, buenas o malas:

- **Congelar tu cuenta** o ponerla "en revisión".
- **Suspender los retiros** para todos.
- **Cerrar o quebrar.** Si quiebra, quienes tenían saldo se ponen a la cola, y muchas veces no recuperan nada, o recuperan una parte años después.

Le ha pasado a plataformas grandes y conocidas, con millones de usuarios. No hace falta que sea una estafa. Basta con que quien guarda tu dinero tenga un problema.

**El error de Rolando** no fue querer algo que no se derrita. Fue meter su dinero en algo que no entendía, porque se lo recomendó alguien. Faro: *"Nadie le explicó qué estaba usando."* Antes de dejarle tu dinero a cualquier plataforma, hazte estas preguntas. ¿Quién lo tiene? ¿Puedo sacarlo cuando quiera? ¿Qué pasa si mañana cierra?

En Bitcoin se dice mucho: *"Si no son tus claves, no son tus bitcoin."* El lema de Happy Pay decía lo contrario: *"No autocustodies, es muy complicado."* Autocustodiar cuesta un poco al principio. Ya lo haces con tus 12 palabras. Y eso no te lo congela nadie.

## 10. Monedas estables y "dólares en fichas"

En Happy Pay, los dólares de Rolando no eran dólares, sino **HappyT**, el "dólar" de la plataforma. *"Un HappyT, un dólar"*, hasta que dejó de serlo: *"1 HappyT = 0,40 USD"*.

**Una moneda estable** es una moneda digital que una empresa promete cambiar siempre por lo mismo, casi siempre por un dólar. Por eso también se les llama "dólares digitales". Pero:

- **No es un dólar en tu mano.** Vale lo que valga la promesa de quien la emite y lo que tenga guardado para cumplirla.
- **Quien la emite puede congelarla** o dejar de cambiarla.
- **Si además la guarda una plataforma de custodia,** se suman dos riesgos: el de quien emite la moneda y el de quien te la guarda.

**Los "dólares en fichas".** Algunas mints de Cashu dan también fichas en dólares. La mint guarda sats y promete pagarte, cuando las canjees, los sats que valgan en ese momento esos dólares. Es cómodo cuando el precio del bitcoin sube y baja. Pero tiene dos riesgos: que la mint desaparezca, como con cualquier ficha, y que no pueda cumplir si el precio del bitcoin cae mucho, porque tendría que pagar más sats de los que guardó. Cómo se cubre la mint para cumplir su promesa, tú no lo puedes comprobar. Tampoco es un dólar en tu mano. En el juego, la mint de Pedrito solo da fichas en sats.

<!-- # REVISAR (a comprobar por la persona): cómo usa ElCaju las fichas en dólares (unidad "usd"). -->

## 11. Monedas inventadas y promesas de ganar

Happy Pay le ofreció a Rolando **su propia moneda**, la HappyCoin, *"que sube mucho"*. Cambió la mitad. Cuando congelaron los retiros, valía la mitad.

**Cualquiera puede inventarse una moneda.** Hoy, crear una moneda digital lleva un rato y cuesta muy poco. Una plataforma, un grupo o una sola persona lo hacen, le ponen un nombre, dicen que va a subir y la venden. Esas monedas valen lo que alguien quiera pagar por ellas. Si quien las creó deja de empujarlas, o las vende todas de golpe, se hunden. En inglés se les llama, con una palabra malsonante, *shitcoins* ("monedas basura").

**Bitcoin no es eso.** Faro: *"No es de ninguna empresa, y nadie puede cambiar sus reglas por su cuenta."* Lo viste en el capítulo 2. Nadie puede crear más de lo que marcan sus reglas, y miles de nodos las comprueban. Eso no quiere decir que su precio no baje. Sube y baja, a veces mucho. Pero nadie lo emite a su antojo, ni lo congela, ni cambia sus reglas por su cuenta.

**Las señales de alarma:**

- **Te prometen ganar.** "Te duplicamos lo que metas cada mes." "Esta moneda sube mucho." Nadie puede prometerte eso. Lo dijiste tú a tu tía en el capítulo 4: *"Las estafas te prometen ganar."* Y Naranjita Max, en el capítulo 1, prometía duplicar tus sats.
- **Te meten prisa.** "Entra ahora, antes de que suba."
- **Te lo recomienda alguien que gana si entras.** O alguien de confianza que tampoco lo entiende.
- **No puedes sacar tu dinero cuando quieres,** o te ponen condiciones para sacarlo.

Si ves una de estas señales, no metas nada.

## 12. Las fichas del Simulador

Todo lo de este capítulo ocurrió en el **Simulador**. Marañón, la mint La Esquina, las fichas y los vales son del juego. Los sats no tienen valor real. Lo recuerdan **Marañón › Ajustes › Acerca de** y **Naranjita › Ajustes › Acerca de**.

- **Los QR de los vales del juego no son fichas de verdad.** Tienen la forma de un vale de Cashu, pero no se pueden canjear en ninguna mint. No intentes escanearlos con una wallet real.
- **La mint La Esquina no existe.** Las webs del juego terminan en `.kvola` (de *¿qué bolá?*), y fuera del juego no existen. Fíjate siempre en lo que va justo antes de la terminación, porque eso dice de quién es la web. A veces la terminación tiene dos partes, como `.com.cu`. Lo que manda es lo que va justo antes de ella.
- **Happy Pay, el HappyT y la HappyCoin son inventados.** No son ninguna empresa ni moneda real.

## Lo que el juego simplificó

- **Las fichas de la carga son las que daría una wallet real; el resto, elegido para la lección.** Al cargar 2 500 te llegaron las fichas que daría ElCaju. Lo que sí fija el juego es el orden de la cuadra y los vueltos, para que tuvieras que pagar de más dos veces.
- **El vuelto.** Yunior te dio el vuelto en un vale y fichas sueltas, y Mercy, en fichas. En la vida real, sin conexión, a veces no hay vuelto posible y alguien pierde la diferencia, o la apunta para otro día.
- **Marañón te sugería la ficha.** En ElCaju, sin conexión, eliges tú las fichas que das (sección 4).
- **La ficha de Yunior, sin canjear.** Marañón te dejó pasar a Mercy la ficha que te dio Yunior sin canjearla. En ElCaju quedaría guardada hasta tener datos. Si Yunior ya la hubiera gastado, la perdería Mercy.
- **Una mint de una sola persona.** La Esquina la lleva Pedrito con sus paneles. Hay mints así, pequeñas, y también más grandes. Pero en un apagón de todo el país, casi ninguna sería accesible.
- **Todo el barrio en la misma mint.** Así todos podían pagarse. En la realidad, quien tiene fichas de una mint solo puede pagar a quien acepte esa mint.
- **Pasar a tu wallet.** Marañón te dijo antes cuánto pedir. En una wallet real, primero creas la factura y la wallet calcula la comisión sobre ella, apartando algo de más y devolviendo lo que sobra (sección 7). La comisión de 2 sats es una cifra del juego.
- **Cargar sin comisión.** Como en el capítulo 4, el nodo de Naranjita no cobra hoy por pasar pagos. En la realidad, lo normal es pagar algo, aunque sea poco.
- **Marañón no tiene semilla.** Algunas wallets de fichas reales sí la tienen (sección 8).
- **"Comprobando con La Esquina…"** tardó un segundo. Con mala conexión, puede tardar más o fallar. Si falla, vuelve a intentarlo antes de dar el vale por perdido.
- **El canal de Naranjita.** Cargar fichas y pasarlas a Naranjita movió el cubo del capítulo 4 por dentro, aunque el capítulo no lo cuenta. Los 2 500 que pagaste a la mint dejaron hueco para recibir después los 498.
- **Naranjita y Marañón no se conectan a ninguna red.** Está previsto un Modo Simulador real, todavía en preparación, con una mint de prueba de verdad.

## Compruébalo tú

1. **Las fichas del parque.** En grupo, una persona hace de mint y reparte papelitos numerados con valores de 1, 2, 4, 8, 16, 32 y 64 a cambio de piedritas o frijoles. Los demás se pagan con papelitos. Después, que alguien intente pagar con un papelito "copiado". ¿Quién lo descubre, y cuándo?
2. **El vuelto sin mint.** Tienes fichas de 64, 16, 8 y 4. Tienes que pagar 50. ¿Puedes pagar justo? ¿Qué es lo mínimo que puedes dar? ¿Y si tuvieras también una de 32?
3. **Pregunta por la mint.** Si alguien de tu barrio o de tu grupo usa una wallet de fichas real, pregúntale qué mint usa, quién la lleva y desde cuándo. No le pidas que te enseñe ningún vale ni ningún QR.
4. **Las señales de alarma.** Busca en tu grupo de compraventa o en tus chats un anuncio que prometa ganar dinero cada día o cada mes. ¿Cuántas señales de la sección 11 tiene? No le escribas.
5. **Tus mínimos.** Piensa cuánto gastas en un día de apagón, como el pan, el carbón o el café. Esa es la cantidad que tendría sentido llevar en fichas. Ni más.
6. **El sobre con papel carbón.** Hace falta, para cada persona, un sobre (o una hoja doblada), un trozo de papel carbón y un papelito. Una persona hace de mint, con un cuaderno y un bolígrafo, y antes firma una vez en una hoja aparte, a la vista de todos. Cada persona escribe en su papelito **un número inventado**, en letra de imprenta (nunca un PIN, un teléfono ni ningún número de verdad), lo mete en el sobre con el papel carbón y lo cierra. La mint firma cada sobre por fuera con el bolígrafo, apretando fuerte, sin abrirlo. Abran los sobres. La firma pasó al papelito. Mezclen los papelitos y llévenlos a cobrar. Antes de pagar, la mint compara la firma con la suya y, si es buena, apunta el número en su cuaderno. ¿Sabe de quién es cada papelito? ¿Y si reconoce tu letra? ¿Qué pasa si alguien trae una copia de uno ya cobrado? ¿Y si alguien intenta imitar la firma de la mint en su papelito? (En Cashu, la firma no se puede imitar, porque hace falta la clave de la mint.)

## Seguridad

- **Si otro guarda tu dinero, no es tuyo del todo.** Vale para una mint, una wallet de custodia y una plataforma de cambio.
- **En fichas, poco y por poco tiempo.** Lo que no vas a gastar pronto, a tu wallet en cuanto haya datos.
- **Antes de añadir una mint, mira quién la lleva.** Pide su dirección a alguien de confianza que la use, y compárala con la que vas a añadir. Las mints falsas las verás en el capítulo 7.
- **Sin conexión, cobra poco y a quien conoces.** Hasta que pasan por la mint, no sabes si las fichas ya se gastaron.
- **Un vale es al portador.** Nunca le hagas foto ni publiques su QR. Canjéalo en cuanto tengas datos.
- **Desconfía de quien te promete ganar:** el doble cada mes, una moneda que sube mucho. Nadie puede prometer eso.
- **Antes de dejarle dinero a una plataforma, pregúntate si puedes sacarlo cuando quieras** y qué pasa si mañana cierra.
- **Si tu wallet de fichas te da 12 palabras, cuídalas como las demás:** en papel y sin enseñárselas a nadie. Y recuerda que no te protegen si la mint cierra.
- Los vales y las fichas del juego no valen nada. Nunca escribas en el juego las palabras de una wallet real.

## Glosario del capítulo 5

- **Mint:** quien guarda los sats y a cambio da fichas. Es como la caseta de un parque de diversiones. Si la caseta cierra, las fichas son plástico.
- **Fichas** (también **ecash**): vales digitales que da una mint a cambio de sats. Son una promesa de que te los devolverá. Pasan de un teléfono a otro sin internet.
- **Cashu:** el protocolo abierto de fichas para Bitcoin. Hay muchas mints y varias wallets que lo usan.
- **Cargar:** pagar una factura de Lightning a una mint para que te dé fichas.
- **Canjear:** llevar a la mint las fichas que te dieron para que compruebe que no se gastaron y te dé otras que solo conoce tu wallet.
- **Pasar a tu wallet:** pedirle a la mint que pague una factura de Lightning con tus fichas, para tener los sats en tu wallet.
- **Vale:** fichas impresas en un papel con un QR. Es al portador.
- **Al portador:** que es de quien lo tiene. Con un vale, quien tiene el papel o una foto del QR.
- **Firma a ciegas:** la forma en que la mint firma tus fichas sin verlas, como quien sella por fuera un sobre cerrado forrado de papel carbón. Por eso, cuando otro las cobra, no sabe que eran tuyas.
- **Plataforma de cambio de custodia** (en inglés, *exchange*): una empresa que guarda tu dinero y te deja comprar, vender o cambiar desde su app. El dinero lo tiene ella.
- **Moneda estable:** una moneda que una empresa promete cambiar siempre por lo mismo, casi siempre por un dólar. Vale lo que valga esa promesa.
- **Shitcoin:** en inglés, de forma malsonante, una moneda inventada que alguien crea y promociona diciendo que va a subir.

## Preguntas para repasar

1. Tu amiga dice: "Tengo 50 000 sats en fichas, que es más privado y funciona sin internet". ¿Qué le preguntas? ¿Qué le aconsejas?
2. Una noche sin datos, un desconocido te quiere pagar 5 000 sats en fichas por un saco de arroz. ¿Qué riesgo corres? ¿Qué haces?
3. Encuentras en la calle un vale de papel con un QR y "1 000" escrito a mano. ¿Es tuyo el dinero? ¿Por qué puede que ya no valga?
4. Un compañero de trabajo te enseña una app donde "los dólares crecen un 20 % al mes", y te dice que ya ha ganado mucho. ¿Qué señales de alarma ves?
5. ¿En qué se parecen las fichas de una mint y el saldo de Rolando en Happy Pay? ¿En qué se diferencian?
6. La mint firmó tu ficha dentro de un sobre cerrado. Cuando Yunior se la lleva para cobrarla, ¿puede saber que era tuya? ¿Qué hace si alguien le lleva después una copia de esa misma ficha?

### Respuestas orientativas

1. Le preguntas qué mint usa, quién la lleva y qué pasaría si mañana cierra. Las fichas son privadas frente a la mint, y sirven sin internet, pero los sats los tiene la mint. Si desaparece, pierde los 50 000. Que deje en fichas solo lo de un día o dos, y pase lo demás a una wallet de autocustodia.
2. Sin datos, no puedes saber si esas fichas ya se gastaron en otro sitio. Si las gastó antes, la mint no te las pagará, y no conoces a quien reclamar. No le cobras así, o le cobras una parte muy pequeña. Mejor en efectivo, o esperar a que haya datos.
3. Un vale es al portador. Quien lo tiene, lo puede canjear. Pero puede que ya no valga. Quien lo hizo, o alguien que le hizo una foto, pudo canjearlo antes. Solo lo sabes al llevarlo a la mint. Y lo justo sería intentar devolvérselo a quien lo perdió.
4. Una promesa de ganar fija y altísima, y nadie puede asegurar un 20 % al mes. Alguien que te anima a entrar. Y probablemente una plataforma que guarda tu dinero. Lo de "ya ha ganado mucho" es un número en una pantalla. Lo que cuenta es si puede sacarlo. No metes nada.
5. Se parecen en lo importante. En los dos casos, otro guarda el dinero, y ese otro decide si puedes sacarlo. Se diferencian en que las fichas se pasan sin internet y la mint no sabe quién paga a quién, y en que no prometen ganar nada. La regla para las dos es poco, y por poco tiempo.
6. No. La mint firmó un sobre cerrado, sin ver el secreto de dentro, y lo ve por primera vez cuando Yunior lo cobra. Sabe que es una ficha suya de ese valor, pero no a quién se la firmó. Si después le llevan una copia, mira su cuaderno. Ese secreto ya está apuntado, así que no paga. Al primero que llega le vale; al segundo, no.

## Un guiño en el barrio

Si te fijaste, detrás del banquero de la caseta hay un cuadrito, como en cualquier ventanilla. Si lo tocaste, leíste una frase de José Martí:

> "Conocer es resolver."

Es de "Nuestra América", un ensayo que Martí publicó en enero de 1891 en *La Revista Ilustrada* de Nueva York y en *El Partido Liberal* de México. Habla de los pueblos de América y de la necesidad de conocer bien el propio país para gobernarlo. Está en sus *Obras Completas*, tomo 6, página 18.

## Las apps del juego y las de verdad

Las apps del juego son de mentira, y sus sats no tienen valor. Marañón se inspiró en parte en wallets de Cashu reales. Aquí tienes algunas. **Esto no es una recomendación:** investiga por tu cuenta antes de usar cualquiera, y empieza con poco. La lista completa está en la pantalla de créditos del juego (el botón "i").

Todas son **de custodia**. Los sats de tus fichas los guarda la mint que elijas. En ellas, guarda solo lo del día a día.

- **ElCaju** (custodia; fichas). Wallet de Cashu para Android. Varias mints, fichas en sats o en dólares, y pasar fichas entre teléfonos por NFC. Copia con 12 palabras, que recuperan tus fichas solo si la mint sigue en pie. Las fichas en dólares valen lo que diga el cambio de la mint. Web oficial: https://elcaju.me · GitHub: https://github.com/Forte11Cuba/elcaju/releases
- **cashu.me** (custodia; fichas). Wallet de Cashu que funciona en el navegador. Se puede añadir a la pantalla de inicio como si fuera una app. Es la única excepción a "las palabras nunca en una web". Aquí la web es la wallet. Escribe tú la dirección cashu.me en el navegador; no abras la wallet desde un enlace que te pasen. Te da sus propias 12 palabras. Son solo suyas, y nunca escribas ahí las de otra wallet. Los datos del navegador se borran fácil, y con ellos tus fichas. Guarda sus palabras en papel y usa poco. Web oficial: https://cashu.me · GitHub: https://github.com/cashubtc/cashu.me
- **Minibits** (custodia; fichas). Wallet de Cashu para Android. Varias mints, NFC y contactos para mandar fichas. Paga y cobra por Lightning a través de la mint. Todavía está en pruebas. Web oficial: https://www.minibits.cash · GitHub: https://github.com/minibits-cash/minibits_wallet/releases

<!-- # REVISAR: elcaju.me no respondió al comprobarla (canon/apps.yaml); que cada web oficial enlace el GitHub citado (comprobado el 2026-12-08). -->

Happy Pay no tiene equivalente real en esta lista, porque es una plataforma inventada. Este manual no nombra ni recomienda ninguna plataforma de cambio.

En Cuba, Google Play casi nunca funciona sin VPN. Descarga cada app solo desde la web oficial de su proyecto, y nunca instales un APK que te pasen por Zapya o por chat si no puedes comprobarlo con lo que publica el propio proyecto. Lo mismo vale para *Despierta*: si te pasan una versión nueva del juego, compruébala como se explica en el Prólogo antes de instalarla.

**Los bitcoiners usamos Zapstore.** Además de la web oficial, es otro buen sitio para bajar apps. Es una tienda de apps para Android, abierta y construida sobre Nostr, una red de mensajes que no tiene dueño. Te dice quién publica cada app y, antes de instalarla, comprueba que el archivo es el mismo que publicó su desarrollador. Aun así, mira quién la publica. Zapstore se baja de su web oficial, https://zapstore.dev

<!-- # REVISAR: si zapstore.dev y su catálogo se abren desde Cuba sin VPN. Comprobado en zapstore.dev el 2026-12-10: tienda de apps para Android, de código abierto, con las fichas firmadas en Nostr; el teléfono comprueba la huella del archivo y el certificado de firma antes de instalar. Hay apps que su desarrollador todavía no ha reclamado. -->

<!-- # REVISAR: decidir el canal oficial de Despierta donde se publica la huella SHA-256 del certificado de firma (mejor en dos sitios, como hace Signal). -->
