# Capítulo 2: El libro de todos

**Manual del alumno**

Lee esto después de jugar el capítulo 2. Aquí no hay historia. Hablamos del juego, del Simulador y de Bitcoin de verdad. Si das un taller, puedes leerlo en voz alta con el grupo.

## Qué aprendiste

1. Bitcoin es un libro de cuentas que llevan miles de personas a la vez. Nadie es dueño del libro.
2. Pagar lo mismo dos veces se llama doble gasto. Lo impide el bloque, porque vale lo que queda escrito en él.
3. Un minero compite por escribir el bloque siguiente. Su trabajo cuesta mucho, pero comprobarlo cuesta muy poco.
4. Un nodo comprueba cada bloque con las reglas y rechaza el que las rompe, lo haya minado quien lo haya minado.
5. El premio se parte a la mitad cada 210 000 bloques. Por eso nunca habrá más de 21 millones de bitcoin.
6. Cada bloque nuevo encima de tu pago lo hace más difícil de cambiar. Eso son las confirmaciones.

## 1. Un libro que llevan todos

En el portal de Rolando, cada vecino tenía un cuaderno igual. Quien pagaba lo decía en voz alta, y cada cual lo apuntaba en su copia, si a quien pagaba le alcanzaba. Nadie mandaba en el cuaderno de nadie.

Bitcoin funciona así. Es un **registro compartido**, un libro de cuentas con todos los pagos desde el primer día, del que muchos tienen una copia igual. Ese libro no lo guarda un banco. Lo guardan miles de computadoras en todo el mundo, cada una con su copia.

Compáralo con TuZona. Allí el libro lo lleva el banco, y solo el banco. Si el banco dice que tu saldo está congelado, está congelado. Si su sistema se cae, nadie puede pagar. En Bitcoin no hay un libro que mande. Hay muchas copias iguales, y cada una se comprueba por su cuenta.

**Por qué se llama cadena de bloques.** El libro de Bitcoin no se escribe línea a línea, sino por páginas. Cada página se llama **bloque**, y en cada bloque caben unos cuantos miles de pagos. Cada bloque guarda una **huella** (en inglés, *hash*) del anterior. Es el **sello** del juego. Esa huella es un código que se calcula a partir de todo lo que hay escrito en el bloque. Si cambias una sola letra, la huella cambia entera.

Así los bloques quedan atados uno detrás de otro, como los eslabones de una cadena. Por eso se llama **cadena de bloques** (en inglés, *blockchain*). Si alguien cambia un bloque viejo, su huella cambia y el bloque de encima ya no encaja. Ni el siguiente, ni el otro. Lo viste cuando Yosvany borró su pago de la página 4, y la 5 se marcó en rojo.

**El primer bloque.** El 3 de enero de 2009, Satoshi Nakamoto creó el primer bloque de Bitcoin, llamado **bloque génesis**. Nadie sabe quién es. Puede ser una persona o un grupo, y siempre firmó con ese nombre. El programa se publicó y la red echó a andar unos días después, el 9 de enero. En el bloque génesis, Satoshi dejó escrito el titular de un periódico británico de ese día, en inglés: *"The Times 03/Jan/2009 Chancellor on brink of second bailout for banks"*. Quiere decir que el ministro de Hacienda británico estaba a punto de rescatar a los bancos por segunda vez. Era plena crisis, y el titular quedó ahí para siempre.

## 2. El doble gasto

Yosvany tenía 50 puntos. Le dijo a Mercy "te paso 40" y a Rolando "te paso 40", a la vez. Eso es un **doble gasto**, pagar con el mismo dinero dos veces.

Con billetes no pasa. Si le das un billete a Mercy, ya no lo tienes para Rolando. Pero lo digital se copia. Por eso, antes de Bitcoin, el dinero digital siempre necesitaba a alguien en medio, un banco, que llevara la cuenta y dijera qué pago vale.

En el portal, nadie apuntó los dos pagos, porque todos veían que a Yosvany no le alcanzaba. El problema era otro. Unos oyeron primero el de Mercy y otros el de Rolando, y los cuadernos dejaron de coincidir. Nadie hizo trampa al apuntar. Faltaba saber **cuál fue primero**, sin un jefe que lo decidiera.

**Cómo lo resuelve el bloque.** El pago que vale es el que queda escrito en el bloque. En el portal, Rolando ganó los dados y escribió el pago a Rolando. A partir de ahí, todos tacharon el otro.

En Bitcoin pasa lo mismo. Cuando alguien intenta un doble gasto, los dos pagos viajan por la red, y unos nodos ven primero uno y otros el otro. **El minero que gana el bloque elige cuál de los dos mete.** Normalmente, el que vio primero o el que le paga más comisión (la **comisión** es lo que paga quien envía para que su pago entre en un bloque; la verás en el capítulo 8). Los dos no pueden entrar. El segundo gastaría lo que ya se gastó, y ningún nodo aceptaría ese bloque.

Para ti, lo importante es que **mientras un pago está pendiente, todavía no está en ningún bloque.** Puede que no llegue nunca, porque otro pago con el mismo dinero entre antes. Por eso Mercy se quedó sin sus 40. Entregó el jabón antes de que el pago estuviera en una página.

## 3. Minar, el trabajo que cuesta

En el portal, para escribir la página había que sacar 3 o menos con dos dados. En Bitcoin no hay dados, pero la idea es la misma.

**Cómo se mina.** Un minero junta pagos pendientes en un bloque. Después calcula la huella de ese bloque. Para que el bloque valga, la huella tiene que salir por debajo de un número que fija la red, un objetivo muy difícil de alcanzar. Casi nunca sale. Entonces el minero cambia un número del bloque que está ahí para eso y calcula otra huella. Y otra. Y otra. Cada máquina de minar hace unos 200 billones de intentos por segundo, y toda la red junta, más de mil trillones (datos de 2025). Aun así tardan, entre todas, unos diez minutos en dar con una.

Es como tirar los dados. Es suerte, nadie sabe quién va a ganar, y cada intento cuesta. En Bitcoin, el coste es la electricidad que gastan las máquinas en tantos intentos. Esto se llama **prueba de trabajo**. El bloque ganador es la prueba de que alguien hizo todos esos intentos.

**Por qué se comprueba fácil.** Encontrar la huella buena cuesta una cantidad enorme de intentos. Comprobarla cuesta uno. Calculas la huella del bloque una vez y miras si está por debajo del objetivo. Es como en el portal. Tirar hasta sacar 3 lleva un rato, pero ver que alguien sacó 1 y 2 es un vistazo. Cualquier computadora normal lo comprueba en un momento.

**El premio.** Quien gana el bloque cobra un premio, que son bitcoin nuevos más las comisiones de los pagos que metió. Así salen al mundo todos los bitcoin que existen. Nadie los imprime. Salen solo del premio, y el premio tiene regla.

**La dificultad se ajusta.** Si entran más mineros, se hacen más intentos por segundo y los bloques saldrían más rápido. Por eso, **cada 2016 bloques** (unas dos semanas), cada nodo mira cuánto se tardó en esos bloques y ajusta el objetivo. Si salieron demasiado rápido, lo pone más difícil. Si salieron lentos, más fácil. Así se mantiene **un bloque cada diez minutos, más o menos**, unos 144 al día. Es el ejemplo de Faro, pedir 2 en vez de 3.

Una cuenta con dados. Sacar 3 o menos con dos dados sale, de media, una vez cada 12 tiradas (3 de las 36 combinaciones posibles). Sacar 2 sale una vez cada 36. Más difícil, más tiradas.

**¿Y minar en Cuba?** Hoy se mina con máquinas especiales, hechas solo para eso, que gastan mucha corriente. La mayor parte de la minería se hace fuera de Cuba, en lugares con electricidad barata y que no se va. Con una computadora o un teléfono no se gana nada, porque la competencia es enorme. Y con apagones, menos. Este manual no te recomienda minar.

## 4. Los nodos, quien comprueba

Mercy no tiraba los dados. Solo comprobaba. Y cuando Yosvany se puso 50 de premio en vez de 25, nadie copió su página, aunque había ganado los dados.

En Bitcoin, quien comprueba se llama **nodo**, una computadora con el programa de Bitcoin (el más usado se llama Bitcoin Core) que guarda una copia del libro y comprueba cada bloque nuevo antes de aceptarlo. Comprueba, entre otras cosas:

- Que el trabajo está hecho, es decir, que la huella del bloque está por debajo del objetivo.
- Que el bloque encaja con el anterior, porque lleva su huella.
- Que cada pago gasta dinero que existe y que no se gastó antes.
- Que cada pago lleva la firma de quien es dueño de ese dinero (las firmas las verás en el capítulo 3).
- Que el minero no se pone más premio del que toca.
- Que el bloque no pasa del tamaño permitido.

Si algo falla, el nodo rechaza el bloque. No importa quién lo minó ni cuánta electricidad gastó. Un bloque que rompe las reglas no vale nada. Por eso un minero no puede subirse el premio. Lo perdería todo, como Yosvany: *"Tiraste para nada."*

**Un nodo no necesita minar.** La mayoría de los nodos no minan ni ganan nada. Los tienen personas, empresas y comunidades que quieren comprobar por su cuenta, sin creerle a nadie. Esa es la diferencia con un banco. Tu nodo no le pregunta a nadie si tu pago es bueno. Lo comprueba.

**Cuántos nodos hay.** Nadie lo sabe con exactitud, porque no hace falta pedir permiso para tener uno. La web **Bitnodes** cuenta los nodos a los que se puede conectar desde fuera. En 2025 eran entre 20 000 y 24 000. Consulta la cifra de hoy en bitnodes.io. Hay muchos más que no aceptan conexiones de fuera y no salen en esa cuenta. Por eso decimos "miles de nodos".

**¿Y la wallet de tu teléfono?** La mayoría de las wallets de teléfono no son un nodo. Le preguntan a un servidor de otra persona o empresa qué pagos hay. Funciona, pero te fías de ese servidor y le cuentas qué direcciones te interesan. Un nodo propio evita las dos cosas.

> **Para saber más sobre `assumevalid`.** Faro dice que cada nodo ha comprobado todo el libro desde 2009. Casi. Para ponerse al día más rápido, Bitcoin Core, tal como viene, no vuelve a comprobar las firmas de los bloques antiguos que vienen marcados en el programa como ya revisados por mucha gente. Esa opción se llama `assumevalid`. Todo lo demás sí lo comprueba: el trabajo, que nadie gasta lo que no tiene y que nadie cobra más premio. Quien quiera comprobar también esas firmas puede desactivarla.

## 5. 21 millones, y ni uno más

En el portal, el premio era 50 puntos por página y se partía a la mitad cada cuatro páginas. Los puntos se partían sin límite (12,5, 6,25…), y la barra se acercaba a 400 sin llegar nunca. En Bitcoin es igual, con otras cifras.

El premio por bloque empezó en **50 bitcoin**. Cada **210 000 bloques**, unos cuatro años, se parte a la mitad. A eso se le llama **halving** (en inglés, "partir a la mitad").

| Desde | Bloque | Premio por bloque |
|---|---|---|
| Enero de 2009 | 0 | 50 bitcoin |
| Noviembre de 2012 | 210 000 | 25 |
| Julio de 2016 | 420 000 | 12,5 |
| Mayo de 2020 | 630 000 | 6,25 |
| Abril de 2024 | 840 000 | 3,125 |
| Hacia 2028 | 1 050 000 | 1,5625 |

Si sumas todos los premios, la cuenta se acerca a 21 millones sin pasar nunca de ahí. Y cada nodo comprueba el premio de cada bloque. Para cambiar esa regla, no basta con que lo quiera un minero, ni una empresa, ni un gobierno.

**Por qué no son 21 millones justos.** Bitcoin cuenta en sats, y no parte un sat. Cuando el premio, a fuerza de partirse, deja de ser un número entero de sats, se redondea hacia abajo. (En el portal no hacía falta, porque los puntos se partían sin límite.) Por eso el total queda un poquito por debajo, en **20 999 999,9769 bitcoin**.

**Cuántos hay ya.** Hacia marzo de 2026, más o menos en el bloque 940 000, se pasaron los **20 millones**. Ya existe más del 95 % de todos los bitcoin que habrá. Lo que falta sale cada vez más despacio. El último sat saldrá hacia el año **2140**. Después, los mineros solo cobrarán las comisiones.

**Compáralo con el peso.** En el capítulo 1, más pesos para las mismas cosas hacían subir los precios, y quien imprimía cobraba primero. En Bitcoin, cuántos habrá está escrito desde el principio y lo comprueba cada nodo. Eso no hace que su precio sea estable. Sube y baja, a veces mucho. Pero nadie puede crear más para pagar sus cuentas.

## 6. Las confirmaciones

En Naranjita 1.1 viste tu pago de 21 000 sats dentro de su bloque, con muchos bloques encima. Y llegó uno nuevo mientras mirabas.

Una **confirmación** es un bloque. Cuando tu pago entra en un bloque, tiene **1 confirmación**. Cada bloque que se pone encima suma una más. Si tu pago tiene 6 confirmaciones, está en un bloque que tiene otros 5 encima.

**Por qué esperar varias.** Para borrar o cambiar tu pago, alguien tendría que rehacer su bloque y todos los de encima, con su trabajo, y además adelantar a todos los mineros del mundo, que siguen añadiendo bloques. Con cada bloque encima, eso cuesta más. Además, a veces dos mineros ganan un bloque casi a la vez y, durante un rato, la red tiene dos versiones de la última página (lo ves en "Lo que el juego simplificó"). Un pago con una sola confirmación todavía puede quedarse en la versión que se descarta y volver a estar pendiente.

Una costumbre muy extendida:

- **Pendiente (0 confirmaciones):** todavía no está en ningún bloque. No entregues nada.
- **1 a 3 confirmaciones:** suficiente para cantidades pequeñas.
- **6 confirmaciones** (más o menos una hora): lo habitual para cantidades grandes.

No es una regla de Bitcoin, sino lo que suelen hacer las tiendas y las casas de cambio. Cuanto más vale lo que entregas, más bloques encima esperas.

**Un ejemplo cubano.** Vendes una moto por bitcoin. El comprador te enseña su teléfono: "Ya te lo mandé, mira". En tu wallet sale Pendiente. No le das la llave. Esperas a que tu wallet, no la suya, diga Confirmado, y si es mucho dinero, esperas unas cuantas confirmaciones más. Una captura de pantalla no es un pago.

## 7. La energía

Esto hay que decirlo con honestidad, sobre todo en un país con apagones. **Minar Bitcoin gasta mucha electricidad.** Según el CCAF, el Centro de Finanzas Alternativas de la Universidad de Cambridge, en 2025 la red gastaba unos 140 TWh al año, más o menos lo que gasta en un año un país como Argentina o Noruega. Consulta la cifra de hoy en ccaf.io.

**Por qué gasta.** No es un fallo ni un descuido, sino como funciona la prueba de trabajo. Cada intento de minar cuesta un poco de corriente, y hacen falta muchísimos intentos para ganar un bloque.

**Por qué ese gasto da seguridad.** Para cambiar un bloque viejo, un tramposo tendría que volver a hacer todo ese trabajo, y gastar toda esa electricidad, más rápido que el resto de los mineros juntos. No se puede fingir con un papel ni con una orden. Hace falta gastar algo real. Ese coste es lo que hace la trampa carísima. Y la regla del juego es la misma para todos. No hace falta fiarse de nadie, solo comprobar el trabajo.

**Lo que se discute.** Hay quien piensa que es un gasto excesivo y que contamina, porque parte de esa electricidad sale de petróleo, gas o carbón. Hay quien responde que los mineros buscan la corriente más barata, que muchas veces es energía que sobra o que nadie más usa, como el gas que se quemaría de todas formas en un pozo o la de una presa lejos de las ciudades. Las dos cosas pasan. Este manual no te pide que elijas un bando, sino que sepas por qué gasta y qué se consigue a cambio.

**Y en Cuba.** Aquí casi nadie mina, y es lógico, porque la corriente no alcanza ni para las casas. Para usar Bitcoin no hace falta minar. Una wallet en el teléfono gasta lo mismo que cualquier otra app.

## 8. Un nodo en Cuba

¿Se puede tener un nodo en Cuba? Se puede, pero no es fácil. Esto es lo que hace falta.

**La descarga inicial.** Un nodo nuevo tiene que bajarse el libro entero, desde 2009, y comprobarlo bloque a bloque. Son unos 750 a 800 GB, y cada año crece. Con la conexión que hay en Cuba, eso son muchos días, mucho dinero en datos y muchas noches con la computadora encendida, si hay corriente.

**El nodo podado.** Bitcoin Core se puede configurar para que, después de comprobar los bloques viejos, los borre y se quede solo con los recientes. Así ocupa unos 12 a 15 GB de disco. Pero **tiene que descargar y comprobar el libro entero una vez**. La poda ahorra disco, no datos.

**La conexión que va y viene.** Si se corta la conexión o la corriente, el nodo sigue donde lo dejó cuando vuelve. No hay que empezar de cero. Pero un apagón en mitad de la escritura puede estropear los datos y obligarte a repetir parte del trabajo. Un UPS ayuda. Es una batería que mantiene la computadora encendida unos minutos cuando se va la corriente, para apagarla bien.

**Copiar los bloques de otro disco.** Si alguien ya tiene un nodo, puede pasarte sus bloques en un disco, como se pasa el paquete semanal, y te ahorras la descarga. Hay que hacerlo bien, para que tu nodo los vuelva a comprobar (mira el recuadro).

**Un nodo en un teléfono no es práctico.** Hace falta una computadora, aunque sea vieja, con un disco que aguante. Existen equipos pequeños preparados para eso, pero cuestan dinero y siguen necesitando la descarga inicial.

No te prometemos que sea fácil. Pero si en tu barrio o en tu grupo alguien tiene un nodo, todos pueden conectar sus wallets a él en vez de a un servidor desconocido. Eso sí, entonces te fías de esa persona, como antes te fiabas del servidor. Que sea alguien a quien conoces.

**Tu nodo se puede ver.** Si tu nodo acepta conexiones de fuera, su dirección IP aparece en listas públicas como la de Bitnodes. Piensa si quieres que se sepa que en esa conexión hay un nodo de Bitcoin. Bitcoin Core puede funcionar sin aceptar conexiones de fuera.

**Descarga Bitcoin Core solo de su web oficial** (bitcoincore.org) y, si sabes, comprueba su firma. Hay copias con programas maliciosos, como pasa con las wallets.

> **Para saber más sobre el nodo.**
> - **Copiar bloques sin fiarte de nadie.** Copia solo la carpeta `blocks` del otro nodo y arranca Bitcoin Core con `-reindex`, o carga esos archivos con `-loadblock`. Así tu nodo vuelve a comprobar cada bloque. **No copies la carpeta `chainstate`:** si la copias, tu nodo se fía de ella y no comprueba los bloques. Y el programa, siempre de bitcoincore.org, nunca del disco que te pasan.
> - **Lo que no hace un nodo podado.** No puede pasarles bloques viejos a otros nodos. Y si le conectas una wallet antigua, no puede buscar sus pagos viejos en bloques que ya borró. Para eso habría que volver a descargarlos.
> - **Gastar menos datos.** Con la opción `blocksonly`, el nodo solo descarga bloques y no recibe los pagos pendientes que circulan por la red. Gasta bastante menos datos al día, pero tu nodo no ve los pagos hasta que entran en un bloque.

## 9. Actualizar una app sin caer en una trampa

En el juego, Apklisto te avisó de **Naranjita 1.1**. Antes de tocar Actualizar, miraste que la publicaba el mismo desarrollador de siempre, Equipo Naranjita. Y al abrirla, tu saldo y tus movimientos seguían ahí. Actualizar no borra nada.

En la vida real, haz lo mismo:

- Actualiza desde la misma tienda donde instalaste la app, o desde la web oficial de quien la hace.
- Mira que el desarrollador sea el mismo.
- **Desconfía de los avisos de "actualiza tu wallet" que llegan por un enlace,** un chat o un correo. Es una estafa muy común. Lo verás en el capítulo 7.

## 10. Los bloques del Simulador y los exploradores reales

Los números de bloque que ves en Naranjita **no son los de la red real de Bitcoin.** Tu pago de 21 000 sats ocurrió en el **Simulador**. En esta versión del juego, Naranjita no se conecta a ninguna red. Su cadena, su número de bloque, sus confirmaciones y su **id de transacción** (el código largo que identifica cada pago) los crea el juego dentro de tu teléfono. No los vas a encontrar en ninguna web de Bitcoin. Lo recuerda Naranjita en **Ajustes › Acerca de**, donde dice que sus sats son del Simulador y no tienen valor real.

En la red real, cualquiera puede mirar los bloques con un **explorador de bloques**, una web que enseña la cadena: los bloques, los pagos de cada uno y cuántas confirmaciones tienen. Uno muy usado es **mempool.space**.

**Cuidado con la privacidad.** Si buscas tu dirección o tu pago en un explorador ajeno, esa web sabe que esa dirección te interesa. Y puede ver desde qué conexión la buscas. Mirar bloques en general no dice nada de ti. Buscar tus propios pagos, sí. Lo más privado es consultarlo en tu propio nodo.

## Lo que el juego simplificó

- **Los dados.** En Bitcoin no se tiran dados. Se calculan huellas hasta que una sale por debajo del objetivo. Y no todos tienen la misma suerte. Quien tiene más máquinas hace más intentos y gana más a menudo. En el portal, todos tenían dos dados.
- **Un ganador cada vez.** En el portal nunca ganaron dos a la vez. En Bitcoin a veces pasa. Dos mineros encuentran un bloque casi al mismo tiempo, y durante un rato la red tiene dos versiones de la última página. Eso se llama **bifurcación temporal**. Cada minero sigue trabajando sobre la que vio primero. Cuando sale el bloque siguiente, una de las dos ramas queda más larga, y todos se quedan con ella. Los pagos del bloque descartado vuelven a estar pendientes, y casi siempre entran en un bloque poco después.
- **La cadena que vale.** Los nodos no se quedan con cualquier cadena. Se quedan con la que tiene **más trabajo acumulado**, la que costó más intentos hacer, siempre que todos sus bloques cumplan las reglas.
- **"Más rápido que todos juntos".** Mayra dijo que, para colarte, tendrías que rehacer la página y todas las de encima más rápido que todos. Es una versión sencilla del **ataque del 51 %**. Quien tenga más de la mitad de toda la potencia de minado podría rehacer los últimos bloques, deshacer un pago suyo y gastar ese dinero en otro sitio, o no dejar entrar ciertos pagos. Lo que **no** podría hacer es gastar el dinero de otros sin su firma, ni ponerse más premio. Los nodos rechazarían esos bloques igual. Además, ese ataque costaría una fortuna en máquinas y electricidad, y no se ha visto nunca en Bitcoin.
- **Lo que se comprueba de verdad.** En el portal se comprobaban tres cosas: los dados, que a cada uno le alcanzaba y el premio. Un nodo comprueba muchas más: las firmas, el formato de cada pago, el tamaño del bloque, la hora, la huella del anterior y muchas reglas más.
- **"Cada nodo ha comprobado todo el libro".** Casi. Hay una excepción con las firmas de los bloques antiguos. La cuenta el recuadro "Para saber más" de la sección 4.
- **La dificultad.** Faro dice que si entran más mineros la regla se pone más difícil. Es así, pero no al momento. Se ajusta cada 2016 bloques. Y también se pone más fácil si los mineros se van.
- **El premio de Yosvany.** Yosvany se puso 50 cuando tocaban 25. En Bitcoin el premio es el de la regla más las comisiones de los pagos del bloque. Un minero puede cobrar menos de lo que le toca, pero nunca más.
- **Los cuadernos llevan cuentas con nombres.** El libro de Bitcoin no tiene nombres ni saldos por persona. Apunta pagos entre direcciones, y tu wallet suma lo que es tuyo. Lo verás más adelante.
- **Los pagos en voz alta.** En el portal, quien pagaba lo decía para todos. En Bitcoin, el pago se manda a un nodo, que lo pasa a otros, y así hasta que lo conocen casi todos. Mientras espera a entrar en un bloque, está en lo que se llama la **mempool**. Lo verás en el capítulo 8.
- **197 confirmaciones.** Naranjita te dice que tu pago tiene unas 197 confirmaciones porque pasaron unas 32 horas desde el capítulo 1, a unos seis bloques por hora. El número lo calcula el juego. Y el bloque nuevo llega cuando tocas, no cada diez minutos.
- **Naranjita no se conecta a ninguna red.** Los bloques que ves los dibuja el juego en tu teléfono. Está previsto un Modo Simulador real que los sacará de una red de prueba de verdad.
- **400 puntos.** El portal usa cifras pequeñas para que se vea la idea. Cada vez la mitad, el total se acerca a un tope y no lo pasa. Las cifras reales son las de la sección 5.

## Compruébalo tú

1. **Los dados del portal.** Mejor en grupo, como en el portal, cada uno con sus dos dados, a ver quién saca 3 o menos primero. También puedes jugar solo. Tira hasta sacar 3 o menos. Apunta cuántas tiradas te hicieron falta. Repítelo unas cuantas veces. De media, salen unas 12. Ahora prueba con "2 o menos". Salen unas 36. Eso es subir la dificultad.
2. **El bloque de hoy.** Si tienes conexión, abre mempool.space y mira el último bloque: su número, cuántos pagos lleva y quién lo minó. Mira cuánto falta para el próximo halving. No busques tu propia dirección.
3. **Los nodos.** Abre bitnodes.io y mira cuántos nodos cuenta hoy y en qué países. ¿Hay alguno en Cuba?
4. **La cuenta de los 21 millones.** Con una calculadora, 210 000 × 50 = 10 500 000. Suma la mitad cada vez: 210 000 × 25, 210 000 × 12,5… ¿A cuánto se acerca la suma?
5. **El bloque génesis.** En un explorador de bloques, busca el bloque 0. Mira su fecha, el 3 de enero de 2009.

## Seguridad

- **No entregues nada hasta que el pago esté confirmado.** Pendiente todavía puede no llegar. Para cantidades grandes, espera varias confirmaciones.
- Mira el pago en tu wallet, no en el teléfono de quien te paga. Una captura de pantalla no es un pago.
- **Desconfía de "minar en la nube".** Casi todo lo que se ofrece así, con ganancias diarias aseguradas, es una estafa. Nadie puede asegurarte lo que vas a ganar minando.
- Actualiza tus apps solo desde la tienda o desde la web oficial, y mira que el desarrollador sea el mismo. Las actualizaciones que llegan por un enlace son una trampa.
- Si buscas tu dirección en un explorador ajeno, esa web sabe que te interesa.
- Descarga Bitcoin Core solo de bitcoincore.org.
- Los sats del juego no tienen valor. Nunca pongas en el juego datos de una wallet real.

## Glosario del capítulo 2

- **Registro compartido:** un libro de cuentas del que muchas personas tienen una copia igual, y que cada una comprueba.
- **Cadena de bloques:** el libro de cuentas de Bitcoin. Los bloques van atados uno detrás de otro porque cada uno guarda la huella del anterior. En inglés, *blockchain*.
- **Bloque:** cada página del libro. Lleva un grupo de pagos y sale uno cada diez minutos, más o menos.
- **Bloque génesis:** el primer bloque de Bitcoin, del 3 de enero de 2009.
- **Huella** (en inglés, *hash*): un código que se calcula a partir de todo lo que hay escrito en un bloque. Si cambia una letra, cambia la huella. En el juego, el sello.
- **Doble gasto:** intentar pagar dos veces con el mismo dinero.
- **Minar:** competir por escribir el bloque siguiente haciendo muchísimos intentos hasta dar con una huella válida.
- **Minero:** quien mina. Si gana, cobra el premio y las comisiones del bloque.
- **Prueba de trabajo:** la prueba de que se hicieron todos esos intentos. Cuesta mucho conseguirla y muy poco comprobarla.
- **Dificultad:** lo difícil que es encontrar una huella válida. Se ajusta cada 2016 bloques para que salga un bloque cada diez minutos.
- **Premio:** los bitcoin nuevos que cobra quien gana un bloque.
- **Halving:** cuando el premio se parte a la mitad, cada 210 000 bloques.
- **Comisión:** lo que paga quien envía para que su pago entre en un bloque. Se la queda el minero.
- **Nodo:** una computadora que guarda una copia del libro y comprueba cada bloque con las reglas.
- **Nodo podado:** un nodo que comprueba todo el libro pero solo guarda los bloques recientes.
- **Confirmación:** cada bloque que cuenta para tu pago, es decir, el suyo y cada uno de los de encima.
- **Bifurcación temporal:** cuando, durante un rato, hay dos versiones de los últimos bloques.
- **Ataque del 51 %:** lo que podría intentar quien tuviera más de la mitad de la potencia de minado, que es rehacer los últimos bloques.
- **Explorador de bloques:** una web que enseña los bloques y los pagos de la cadena.

## Preguntas para repasar

1. Tu tía dice: "Eso de Bitcoin lo controlan los mineros, que son los que tienen las máquinas". ¿Qué le contestas? ¿Qué puede hacer un minero y qué no?
2. ¿Por qué cuesta tanto ganar un bloque y tan poco comprobar que alguien lo ganó? Explícalo con los dados o con un ejemplo tuyo.
3. Con un premio de 3,125 bitcoin por bloque y unos 144 bloques al día, ¿cuántos bitcoin nuevos salen al día? ¿Y después del halving de 2028?
4. Alguien quiere cambiar un pago que entró en un bloque hace una semana. ¿Qué tendría que hacer? ¿Por qué es casi imposible?
5. Un conocido te ofrece "minar en la nube". Le pagas 100 dólares y te da 5 dólares al día en bitcoin. ¿Qué haces?

### Respuestas orientativas

1. Los mineros escriben los bloques y eligen qué pagos meten, pero no deciden las reglas. Cada nodo comprueba cada bloque. Si un minero se pone más premio o mete un pago sin firma, su bloque no vale. Un minero no puede crear bitcoin a su antojo ni gastar el dinero de otros.
2. Ganar exige muchísimos intentos, uno tras otro, y cada intento gasta electricidad (o tiradas, en el portal). Comprobar es un solo cálculo. Miras la huella una vez y ya. Es como ver los dados de quien sacó 1 y 2. No hace falta tirar.
3. 3,125 × 144 = 450 bitcoin al día. Después del halving de 2028, la mitad, unos 225.
4. Tendría que rehacer ese bloque y todos los de encima, unos mil, con su trabajo, y adelantar a todos los mineros del mundo, que siguen añadiendo bloques. Costaría una fortuna en máquinas y electricidad.
5. No le das nada. Nadie puede prometer ganancias fijas minando, y un 5 % al día es imposible. Casi seguro es una estafa, y lo que envías no vuelve.

## Un guiño en el barrio

Si te fijaste en la pared del portal de Rolando, viste un cuadrito. Si lo tocaste, leíste una frase de José Martí:

> "Hacer, es la mejor manera de decir."

Es de "Propósitos", un texto de la *Revista Venezolana*, la revista que Martí fundó en Caracas en 1881. Está en sus *Obras Completas*, tomo 7.
