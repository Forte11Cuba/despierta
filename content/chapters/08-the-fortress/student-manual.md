# Capítulo 8: Fortaleza

**Manual del alumno**

Lee esto después de jugar el capítulo 8. Aquí no hay historia. Hablamos del juego, del Simulador y de Bitcoin de verdad. Si das un taller, puedes leerlo en voz alta con el grupo.

## Qué aprendiste

1. No todo el dinero va en el mismo sitio. Las fichas son el bolsillo, Lightning es la cartera del día y una hardware wallet en la cadena es la fortaleza para lo que ahorras.
2. En la cadena la comisión no depende de cuánto mandas, sino del espacio que ocupa tu pago (`sat/vB`), y depende de la cola de ese momento.
3. Un pago en Pendiente no está pagado ni perdido. Si hay prisa, se puede acelerar pagando más comisión.
4. Una hardware wallet guarda tus claves lejos de internet, firma por dentro y enseña en su propia pantalla a dónde va el pago.
5. La autocustodia fuerte no es solo para quien tiene dinero. Existen programas libres que corren en placas baratas de unos 10 dólares, con límites que hay que conocer.
6. La copia en metal protege tus 12 palabras del agua y del fuego. En el juego estampaste las palabras enteras; en la vida real con BIP-39 bastan las cuatro primeras letras de cada palabra.
7. Una contraseña extra inventada por ti protege la chapa si alguien la encuentra. Sin ella, o con una letra cambiada, las 12 palabras abren otra wallet, vacía, sin avisar.
8. La hardware wallet es una caja. La wallet de verdad son tus palabras y tu contraseña extra.

## 1. Bolsillo, cartera y fortaleza

En el taller de Pedrito repartiste tus sats por uso. Es una regla sana para cualquiera que usa Bitcoin:

- **El bolsillo (fichas):** poco y por poco tiempo, para un apagón o un gasto rápido.
- **La cartera (Lightning en el teléfono):** lo del día a día. Cómodo y rápido, pero el teléfono se puede perder, romper o quedar en otras manos.
- **La fortaleza (la cadena, con una hardware wallet):** lo que ahorras. Cuesta más moverlo, pero está lejos de internet.

Con poco dinero, una wallet de autocustodia en el teléfono con una buena copia en papel basta. No hace falta correr a comprar ni armar nada. La fortaleza se piensa cuando lo que guardas ya te dolería perderlo.

## 2. Enviar por la cadena, la cola y las comisiones

Un pago on-chain (en la cadena) **no se puede deshacer**. Antes de enviarlo, comprueba siempre la dirección entera o, como mínimo, el principio, un trozo del medio y el final, y revisa el importe y la comisión en el resumen.

**La comisión se paga por espacio, no por importe.** Cada bloque tiene un tamaño fijo. Tu pago ocupa espacio en bytes virtuales (`vB`), y la comisión se mide en `sat/vB`. Esa comisión va **solo a los mineros de Bitcoin**, nunca a la app ni al fabricante del aparato. Mandar 7 000 sats o mandar un millón ocupa más o menos lo mismo. Por eso, con cantidades pequeñas, la comisión puede comerse una parte grande de lo que mandas. En el capítulo 8, mover 7 000 sats y probar con 1 000 costó 420 o 700 sats en total.

**La mempool es la cola de los pagos que esperan.** No existe una sola cola mundial. Cada nodo tiene la suya, aunque casi siempre se parecen mucho. Los mineros meten primero los pagos que pagan más por cada trocito de espacio. Cuando el premio del bloque sea casi nada (por los recortes cada cuatro años del capítulo 2), los mineros vivirán de estas comisiones.

- **Mira la cola justo antes de pagar.** La cola de esta mañana no sirve para esta tarde. Por la mañana con 1 `sat/vB` entrabas; por la tarde hacían falta 4.
- **Sin prisa, la baja. Con prisa, más.**
- **Hay una comisión mínima.** Por debajo de cierto valor muy bajo, los nodos ni siquiera reenvían el pago. Con cero, nadie te apunta. Esa cifra cambia con las versiones de los nodos, así que siempre mira lo que marca tu wallet.

**Pendiente no es pagado, ni perdido.** Cuando un pago entra en un bloque, tiene una confirmación. Para cantidades grandes se suelen esperar varias confirmaciones (la costumbre es 6). Si un pago ofrece muy poco y la cola no baja en días, los nodos acaban olvidándolo y tus sats siguen donde estaban. Pero **olvidado no es cancelado**. El pago firmado sigue siendo válido y alguien podría volver a mandarlo a la red más tarde. Si quieres anularlo de verdad, gasta esos mismos sats en otro pago hacia ti mismo con más comisión.

**Acelerar un pago atascado.** Hay dos formas conocidas:

- **RBF (reemplazar por comisión):** envías el mismo pago otra vez con una comisión más alta, firmado de nuevo. El viejo queda roto y no se cobra dos veces. Es lo que hiciste si aceleraste en el capítulo 8.
- **CPFP (el hijo paga por el padre):** quien recibe gasta ese pago pendiente en otro pago con una comisión alta, para que el minero meta los dos juntos.

No todas las wallets permiten acelerar. Conviene saberlo antes de mandar algo con prisa.

**Cambiar entre Lightning y la cadena.** En Naranjita usaste el botón **Cambiar** para pasar sats de tu canal de Lightning a tu saldo on-chain antes de mandarlos a tu cajita (y así además abriste hueco en tu cubo). En la vida real eso se llama **swap** o intercambio atómico con un nodo (en inglés, *reverse submarine swap*). Pagas una factura retenida por Lightning y el nodo solo la cobra cuando ya te envió los sats en la cadena. O salen los dos pagos, o ninguno. Estos servicios cobran su propia comisión además de la comisión de la cadena. En el juego no cobró nada para simplificar.

<!-- # REVISAR: confirmar ejemplos reales de servicios de intercambio atómico (Boltz, Lightning Loop) y si funcionan desde Cuba antes de citarlos aquí. -->

## 3. Qué es una hardware wallet y qué hace

La idea de una hardware wallet es muy sencilla: que tus 12 palabras nazcan dentro del aparato y **nunca toquen internet**. Así tus bitcoin están seguros. A eso se le llama **almacenamiento en frío**. El aparato es la llave, no la caja fuerte (tus bitcoin viven en la red, no dentro de la placa).

Trabaja siempre junto a una app en tu teléfono o computadora:

- **La app** muestra tu saldo, crea direcciones para recibir y prepara el pago.
- **La hardware wallet** verifica los datos en su propia pantalla y **firma** el pago por dentro.

Sirve para dos cosas muy concretas:

1. **Firma por dentro.** Tu teléfono prepara el pago sin firmar y se lo manda al aparato (en inglés ese paquete se llama **PSBT**, transacción parcialmente firmada). La hardware wallet firma dentro y devuelve solo la firma. Tu clave privada nunca toca el teléfono.
2. **Te enseña los datos reales en su propia pantalla, tanto al recibir como al enviar.** Existen programas maliciosos que cambian la dirección que copias en el teléfono por la de un estafador, como viste en la trampa de Pedrito. Tu teléfono te puede mostrar lo que quiera. La pantalla de la hardware wallet te muestra la dirección real al recibir (**verificar en el dispositivo**) y el destino, el importe y la comisión al enviar. Compruébala siempre: entera o principio, medio y final, porque los estafadores fabrican direcciones que empiezan y acaban igual.

**La llave pública (solo mirar).** Cuando añadiste la cajita a Naranjita, la placa le pasó su llave pública. Eso deja que tu teléfono vea el saldo y los movimientos, y que cree direcciones nuevas para recibir, pero **no deja gastar**. Por privacidad, conviene usar una dirección nueva cada vez que recibes (aunque una vieja siga funcionando). Aun así, la llave pública no se comparte con nadie, porque quien la tenga ve todo lo que guardas.

**Es personal. Nunca usada ni en tiendas no oficiales.** Una hardware wallet no se comparte ni se compra de segunda mano, ni en revendedores o tiendas que no sean oficiales, porque no sabes si alguien la abrió o la trucó antes de llegar a ti. Solo hay dos caminos seguros. Comprarla directamente en la **web oficial del fabricante**, o **armarte la tuya propia** con el programa oficial y su sello comprobado.

**Las palabras nacen delante de ti.** Nunca uses una hardware wallet que llegue con palabras escritas en un papel ni "ya configurada". Nadie debe ver tus palabras mientras nacen, ni quien te la vendió ni quien te ayuda.

## 4. La autocustodia no es solo para quien tiene dinero

Las hardware wallets comerciales cuestan, a diciembre de 2026, entre unos 40 y más de 300 dólares sin envío, y muchas tiendas no envían a Cuba. Eso equivale a meses o años de salario.

<!-- # REVISAR: comprobar precios actuales de hardware wallets comerciales y políticas de envío a Cuba antes de publicar. -->

La alternativa existe gracias al **programa libre** (en inglés, *open source*). El código está publicado entero, cualquiera puede leerlo, revisarlo, compilarlo y comprobar que hace lo que dice. No es una garantía mágica, es lo que permite verificar. Hay proyectos libres que corren en **placas de unos 10 dólares** (pantallita, dos botones y cable USB, sin cámara) y en placas de 15 a 60 dólares con pantalla más grande o cámara para firmar por QR.

**Qué hace falta para armarla:** la placa, un cable USB y un ordenador para instalar el programa, compilado desde el código oficial o con un guion de la comunidad. No hay un instalador web oficial seguro para confiar a ciegas. Si alguien te pasa el archivo ya compilado, compara su sello entero con el que publica el proyecto en su web oficial (a la que llegas tú, nunca por un enlace que te pasen). Si lo compilas tú, compara antes el sello del código. Al instalarlo, desactiva el Bluetooth y el modo de depuración.

**Sus límites y tipos de seguridad, sin adornos:**

- **Tres enfoques distintos en las hardware wallets:** algunas traen un **chip de seguridad físico (Secure Element)** pensado para resistir ataques físicos con laboratorio; otras, como la cajita en modo con PIN, usan un **Secure Element virtual** apoyado en un servidor ciego del PIN (sin chip físico); y otras son **sin estado** (como la cajita sin guardar), porque no guardan las palabras dentro y al apagarse lo olvidan todo, así que no necesitan proteger ninguna semilla almacenada.
- Como una placa barata **no tiene chip de seguridad físico** (esos chips suelen ser cerrados y no se pueden fabricar ni revisar en casa), detiene a un ladrón común (con PIN no abre; sin guardar no tiene nada dentro), pero alguien con aparatos y tiempo que se lleve tu placa un rato podría **cambiarle el firmware** por uno trucado (si la usas sin guardar, se llevaría tus palabras la próxima vez que las escribas) o **cambiártela por otra igual**.
- Sacar unas palabras cifradas con PIN y Secure Element virtual no es sencillo porque la llave depende también del servidor, pero existen ataques físicos publicados incluso contra hardware wallets de tienda.
- Por eso no se presta, no se deja tirada y se guarda lejos de la chapa. Si la pierdes o te la quitan, usa tu chapa y tu contraseña extra en otra wallet y mueve tus sats cuanto antes.
- El cable conecta directamente la placa con teléfonos **Android** (USB-C/OTG) o con un ordenador (Windows, Mac o Linux). Los **iPhone (iOS)** no admiten hardware wallets por cable USB. Las placas con cámara firman por QR sin cable, pero cuestan más.
- Una ventaja práctica: quien te vende una placa genérica no sabe que es para Bitcoin.
- **Solo Bitcoin frente a multi-moneda.** Muchas tiendas comerciales venden modelos con soporte para miles de monedas digitales. Más monedas significa mucho más código dentro del aparato y más superficie para fallos. Para guardar bitcoin, un firmware solo Bitcoin es más sencillo de revisar y más prudente.

## 5. Dos maneras de usar la cajita

| | Con PIN | Sin guardar |
|---|---|---|
| **Qué guarda la placa** | Las palabras, cifradas con ayuda de un servidor por internet | Nada. Al apagarla lo olvida todo |
| **Comodidad** | Alta: enchufas, pones PIN y contraseña extra | Baja: escribes las 12 palabras y la contraseña extra cada vez |
| **¿Necesita internet al abrir?** | Sí, tu teléfono pregunta al servidor del PIN | No. Funciona sin servidor y sin internet |
| **Si te la roban** | Tres PIN malos borran lo guardado | No hay nada dentro |

**Con PIN.** El PIN se crea al conectar la placa por primera vez con la app del teléfono. No es una contraseña de internet ni se puede recuperar online. Si desenchufas la placa antes de crear el PIN o se reinicia, la wallet recién creada se pierde y hay que crear otra. Para abrirla, el teléfono pregunta a un servidor (un "oráculo ciego" que no ve ni tu PIN ni tus palabras). Si no hay datos o ese servidor no contesta, no abre aunque el PIN esté bien. Sin respuesta del servidor, la placa no cuenta ese intento. Si fallas el PIN tres veces, lo guardado se borra (el ajuste de la contraseña extra se mantiene), pero no pierdes nada: con la chapa y tu contraseña extra vuelves a recuperar tu wallet.

**Si el servidor no contesta.** Puede estar caído o bloqueado en tu red o en la suya. Una **VPN** saca tu conexión por otro país y a veces lo resuelve, pero tiene coste: es otra empresa que ve por dónde navegas, y no siempre funciona. Si usas una, bájala solo de su web o tienda oficial, comprueba su sello y desconfía de las gratis (suelen pagarlas tus datos). Nunca instales una que te pasen por Zapya. Algunos servidores tienen también dirección en la red Tor. Y siempre te queda la otra manera: usar la placa sin guardar.

<!-- # REVISAR: comprobar situación legal de las VPN en Cuba con fuente y fecha, y qué apps soportan Tor desde Cuba. -->

**Sin guardar.** Entras en **Opciones › Sin guardar**, escribes las 12 palabras y tu contraseña extra, firmas y, al desenchufarla, se olvida todo. Si antes la usaste con PIN, limpia lo guardado con **Opciones › Dispositivo › Restablecer** (te pide un número para confirmar) y **vuelve a activar la contraseña extra** en **Opciones › Contraseña extra › Siempre**, porque Restablecer la desactiva. Si no la activas, la placa no te la pedirá y abrirá otra wallet, vacía. El precio de usarla sin guardar es el tiempo de escribir las 12 palabras con dos botones y tener que sacar la chapa cada vez, lejos de gente y cámaras. Es la forma que usa Pedrito, porque donde internet falla o se bloquea te quita una dependencia.

**Opciones y detalles de la placa:**

- **Se reinicia sola.** Si pasa unos diez minutos sin tocarla enchufada, se reinicia. Con PIN te lo vuelve a pedir; sin guardar o recién creada sin PIN, lo olvida todo. Mientras estampas la chapa, toca un botón de vez en cuando o sube ese tiempo en los ajustes.
- **Los dos botones.** Uno sube, otro baja y los dos a la vez eligen o pasan de página. Mantener uno apretado corre más rápido. Muchas placas llevan además un botón pequeño de reinicio aparte: no lo toques mientras configuras la wallet antes de poner el PIN, o tendrás que empezar de nuevo.
- **¿Cuándo necesitas tus 12 palabras?** Si olvidas el PIN, si fallas el PIN tres veces, si pierdes, rompes o te roban la placa, si quieres cambiar a otro aparato, o si necesitas firmar sin internet para validar el PIN.
- **Servidor propio (avanzado).** Quien ya administra un servidor puede montar su propio servidor de PIN siguiendo la guía del proyecto, pero ese servidor debe estar encendido y accesible cada vez que abras la placa.
- **Placas con cámara.** Pueden leer las palabras por QR (SeedQR) y desbloquear sin cable. La placa de 10 dólares no tiene cámara.

<!-- # REVISAR: medir el tiempo real de escribir 12 palabras con dos botones en una placa antes de dar una cifra exacta. -->

## 6. La chapa de acero y la contraseña extra

**Respaldos en metal.** El papel se moja, se quema y se lo comen los bichos. Una chapa de acero aguanta mucho más (el acero aguanta mejor el fuego que el aluminio). En el juego estampaste tus 12 palabras enteras, **en orden y numeradas**. En la vida real, en la lista estándar de 2 048 palabras (BIP-39) no hay dos palabras que empiecen por las mismas cuatro letras, así que muchas chapas comerciales ahorran espacio estampando solo las cuatro primeras letras de cada palabra (las de tres letras, enteras). Guárdala en sitio seco, lejos de la hardware wallet. Sin contraseña extra, una chapa vale lo mismo que la wallet entera.

**La contraseña extra (passphrase).** Es una contraseña que inventas tú y que se suma a tus 12 palabras. No va en la chapa; se apunta en un papel aparte y se guarda lejos de la chapa.

- **Las 12 con tu contraseña abren tu wallet.** Las 12 solas, o con una sola letra cambiada, abren otra wallet distinta, vacía, y la placa no te avisa.
- **Que sea larga y al azar.** Mejor varias palabras sin relación contigo: ni tu nombre, ni tu fecha, ni una frase famosa. Quien encuentre la chapa puede probar contraseñas fáciles.
- **Mayúsculas, espacios y acentos cuentan.** En la vida real, "Casa", "casa" y "casá" abren tres wallets distintas. Escríbela siempre igual y apúntala tal cual. Si algún día la vas a recuperar en otro aparato, es más seguro usar solo letras sin acentos ni ñ.

- **Apunta la huella de la wallet.** Cuando abres tu wallet, la hardware wallet muestra un código corto de ocho caracteres (la huella). No abre nada y puedes apuntarlo en el papel. Si un día escribes la contraseña y ves otra huella, te equivocaste en una letra.
- **Actívala siempre.** En una hardware wallet real se activa en las opciones antes de crear o abrir la wallet. Recuerda que **Restablecer** la desactiva.
- **Segundo uso (el señuelo).** Con otra contraseña extra distinta, las mismas 12 palabras abren una wallet pequeña aparte. Lo verás en el capítulo 9, siempre con la regla de la vida primero.
- **En el juego**, la contraseña extra solo admite minúsculas de 8 a 16 letras. Inventa una solo para el juego y nunca uses la de una wallet real.

**Repartos bien hechos.** En el capítulo 3 viste que nunca se parten las 12 palabras a mano en dos papeles. Con cantidades grandes existen soluciones pensadas para eso: **multifirma** (por ejemplo, dos de tres llaves en tres sitios distintos, como la caja de Tomás) y **SLIP-39** (la semilla repartida en partes donde bastan algunas, aunque no es compatible con las 12 palabras BIP-39 y solo la soportan ciertos aparatos).

**Si un día faltas.** Como hizo Rolando para su hijo, deja una carta cerrada **sin las palabras ni la contraseña extra**. Pon solo que existe una wallet, de qué tipo es (12 palabras BIP-39 con contraseña extra), dónde buscar la chapa y dónde el papel, y a quién de confianza preguntar cómo usarla. La carta, la chapa y el papel van en sitios distintos.

## 7. Exploradores de bloques y Mostro

- **Exploradores de bloques.** En internet puedes ver la cola y los bloques en webs como mempool.space. Ten en cuenta que buscar tu dirección o tu pago en una web ajena le dice a esa web qué movimientos te interesan. Para más privacidad, se usa un nodo propio o el de alguien de confianza.
- **Mostro y la cadena.** Mostro funciona sobre Lightning. Si compras sats en Mostro para ahorrar, pásalos después a tu wallet on-chain o a tu hardware wallet cuando juntes una cantidad razonable para que la comisión no se coma el envío.

## Lo que el juego simplificó

- El nodo de Naranjita no cobró comisión por el cambio de Lightning a la cadena. En la vida real esos servicios cobran una comisión aparte.
- Todos los pagos on-chain del juego ocupan 140 vB y la cola solo tiene dos estados (tranquila y llena).
- La cajita es una pantalla dentro del teléfono y casi todo se maneja tocando, salvo en "Dos botones". En la placa real todo se hace con los dos botones.
- En "Dos botones" escribes la primera palabra y el resto pasa con "Cinco minutos después." En la placa real hay que escribir las doce a mano.
- El juego guarda tu semilla y tu contraseña extra de la cajita aunque la dejes sin guardar, para poder continuar la historia y enseñarte el papel si la olvidas.
- La cajita del juego no se reinicia a los diez minutos, y su contraseña extra solo admite minúsculas de 8 a 16 letras (en la vida real admite mayúsculas, espacios y símbolos, y no exige mínimo).
- La chapa del juego no te deja golpear una letra equivocada. En el acero real un golpe mal dado no se borra.
- En la historia mandaste 7 000 sats antes de probar a sacar. Con mucho dinero de verdad, siempre se prueba primero con poco, como avisó Pedrito.
- Pedrito ya tenía el programa compilado en las placas. En la vida real hace falta un ordenador para instalarlo.
- Las tiendas (Llavero Frío, Bóveda Plus, Titanio Max) y Llavecita son inventadas, y sus precios están redondeados.

## Compruébalo tú

1. **La cola hoy.** Si tienes conexión, abre mempool.space y mira qué comisión pide entrar en el próximo bloque hoy. Multiplícala por 140 vB. ¿Cuántos sats cuesta un pago sencillo ahora mismo?
2. **Cuatro letras.** Abre la lista oficial de palabras BIP-39 en español o inglés y elige diez palabras al azar. Comprueba que con las cuatro primeras letras no se confunde ninguna con otra.
3. **Tu plan de respaldo.** Sin escribir ninguna palabra real, piensa en tres lugares distintos y seguros donde guardarías una chapa, un papel de contraseña extra y una carta para tu familia.

## Seguridad

- **Nadie ve tus palabras**, ni quien arma o vende el aparato ni quien te ayuda.
- **Comprueba siempre la dirección en la pantalla de la hardware wallet**, tanto al recibir como al enviar o firmar.
- **Tu hardware wallet es personal.** Nunca compres una de segunda mano ni en tiendas no oficiales. Cómprala solo en la web oficial del fabricante o ármate la tuya con el programa oficial comprobado.
- **Nunca uses una hardware wallet ya configurada** ni con palabras escritas.
- **Guarda la chapa y el papel de la contraseña extra separados** y lejos de la hardware wallet.
- **No compartas tu llave pública** ni publiques capturas de tus saldos o pagos.
- **Si pierdes o te roban una placa barata**, recupera con tu copia en otra wallet y mueve los sats cuanto antes.
- **Las palabras y la contraseña extra del juego son solo para el juego.** Nunca escribas aquí los secretos de una wallet real.

## Glosario del capítulo 8

- **Almacenamiento en frío:** guardar tus claves (tus 12 palabras) en un aparato que nunca toca internet, para proteger tus ahorros.
- **Hardware wallet:** aparato dedicado que guarda tus claves sin conexión, firma pagos por dentro y muestra en su pantalla a dónde va el pago.
- **Mempool:** la cola de pagos on-chain esperando entrar en un bloque. Cada nodo tiene la suya.
- **`sat/vB`:** sats por byte virtual. Unidad con la que se mide la comisión en la cadena según el espacio que ocupa el pago.
- **Comisión:** lo que paga quien envía para que un minero incluya su pago en un bloque.
- **Pendiente:** pago ya enviado que todavía no ha entrado en ningún bloque.
- **Confirmación:** cada bloque que incluye y cubre tu pago. Más confirmaciones hacen más difícil cambiarlo.
- **Acelerar (RBF):** reenviar un pago pendiente con una comisión más alta para que entre antes.
- **Firmar:** aprobar un pago con la clave privada dentro de la hardware wallet sin sacar la clave fuera.
- **Solo mirar (llave pública):** modo de la app que permite ver el saldo y recibir sin poder gastar.
- **Cambio:** los sats que sobran de un pago on-chain y vuelven a otra dirección tuya.
- **PSBT:** formato de pago sin firmar que viaja entre el teléfono y la hardware wallet.
- **Respaldo en metal:** copia de las palabras estampada en acero para resistir agua y fuego.
- **Multifirma:** wallet que necesita varias llaves distintas para gastar (por ejemplo, dos de tres).
- **SLIP-39:** método para repartir una semilla en varias partes, distinto de BIP-39.
- **Contraseña extra (passphrase):** contraseña inventada por ti que se suma a las 12 palabras para abrir tu wallet.
- **Huella:** código corto que identifica tu wallet (y el sello de un archivo o código).
- **Firmware:** el programa que corre dentro de un aparato, como una hardware wallet.
- **Programa libre (open source):** programa cuyo código es público y cualquiera puede revisar y compilar.
- **Placa:** circuito electrónico genérico de bajo coste en el que se puede instalar un programa libre de hardware wallet.
- **Con PIN:** modo que guarda la semilla cifrada en la placa con ayuda de un servidor por internet.
- **Sin guardar:** modo en el que escribes las palabras cada vez y la placa las olvida al apagarse.
- **Restablecer:** borrar todo lo guardado en la hardware wallet (PIN, wallet y ajuste de contraseña extra).
- **VPN:** servicio que saca tu conexión a internet por otro país; puede ayudar si un servidor está bloqueado, pero ve tu tráfico.

## Preguntas para repasar

1. Mandas 2 000 sats y tu vecino manda 2 millones de sats por la cadena, los dos con el mismo tamaño de pago. ¿Quién tiene que pagar más comisión para entrar en el próximo bloque?
2. Tu pago lleva horas en Pendiente porque pusiste la comisión baja. ¿Perdiste los sats? ¿Qué opciones tienes?
3. Si alguien te regala una hardware wallet "ya lista para usar, con las 12 palabras apuntadas en la caja", ¿la usas? ¿Por qué?
4. Un ladrón te roba la chapa de acero, pero no tiene tu papel de la contraseña extra. ¿Puede ver tus sats? ¿Qué deberías hacer igual?
5. Hiciste Restablecer en tu cajita para usarla sin guardar. ¿Qué ajuste tienes que volver a activar antes de escribir tus palabras?

### Respuestas orientativas

1. Ninguno paga más por el importe. La comisión depende del espacio que ocupa el pago (`sat/vB`) y de la cola de ese momento, no de cuántos sats mandas.
2. No los perdiste. Siguen en la cola esperando. Puedes esperar a que baje la cola o acelerar el pago con más comisión (RBF) si tu wallet lo permite.
3. No. Quien apuntó las palabras las tiene y, además, el aparato pasó por sus manos y podría estar trucado. Una hardware wallet es personal. Se compra directa al fabricante oficial o se arma con el programa oficial comprobado, y sus palabras nacen siempre delante de ti.
4. Sin tu contraseña extra, las 12 palabras abren otra wallet vacía. Aun así, si alguien tiene tu chapa puede intentar adivinar la contraseña, así que lo prudente es mover los sats a una semilla nueva.
5. **Opciones › Contraseña extra › Siempre.** Restablecer la desactiva, y sin activarla la cajita no te la pediría y abriría otra wallet vacía.

## Proyectos reales de hardware wallet hazlo tú mismo

La cajita del juego y Llavecita son inventadas. **Esto no es una recomendación:** investiga por tu cuenta, descarga siempre desde el enlace oficial y comprueba el sello del código o del archivo antes de instalar. Los precios son aproximados, sin envío, y cambian.

<!-- # REVISAR antes de publicar: verificar todos los enlaces oficiales, precios aproximados, compatibilidad de Green con LilyGO T-Display por cable en Android y estado de mantenimiento de Specter DIY. -->

| Proyecto | Enlace oficial | Placa | Cómo habla con el teléfono | Qué necesita |
|---|---|---|---|---|
| **Jade, versión hazlo tú mismo** (Blockstream, licencia MIT) | https://blockstream.com/jade · Código y guía: https://github.com/Blockstream/Jade | ESP32 de uso general, por ejemplo LilyGO T-Display (unos 10 USD, pantallita y dos botones, sin cámara) o T-Display S3 (unos 15 USD) | Por cable USB con Android u ordenador (iOS no admite USB; las placas con cámara también pueden por QR) | La placa, cable USB y un ordenador para compilarlo (o guion de la comunidad). Con PIN usa el servidor *Blind Oracle* de Blockstream (se puede montar uno propio); sin guardar se llama *Temporary Signer*; la contraseña extra es *BIP39 Passphrase* (Options › BIP39 Passphrase: *Disabled*, *Next Login Only* o *Always Ask*); restablecer es *factory reset*. Al conectar por primera vez con Green, la comprobación de fábrica (*Genuine Check*) falla porque es una placa casera: es normal, elige *Continue as DIY* (solo si instalaste o comprobaste tú el programa). Ayuda oficial: https://help.blockstream.com/blockstream-jade/add-more-security-functionality/use-cases-for-temporary-signer y https://help.blockstream.com/blockstream-jade/add-more-security-functionality/set-up-a-personal-blind-oracle · Apps compatibles: Green (Android y ordenador), Sparrow Wallet y Electrum (ordenador) |
| **SeedSigner** | https://seedsigner.com · Código: https://github.com/SeedSigner/seedsigner | Raspberry Pi Zero (v1.3, sin wifi), pantallita de 1,3" con botones y cámara pequeña (menos de 50 USD según su web) | Por QR con la cámara, sin cable de datos | Las piezas, una tarjeta microSD y un ordenador para grabar la imagen. No guarda nada: lee la semilla de un QR (SeedQR) o se escribe cada vez |
| **Krux** | https://selfcustody.github.io/krux · Código: https://github.com/selfcustody/krux | Placas Kendryte K210 con cámara y pantalla (M5StickV, Maix Amigo o Yahboom, unos 30 a 70 USD) | Por QR con la cámara | La placa y un ordenador para instalarlo (tiene instalador propio). Puede no guardar nada o guardar la semilla cifrada |
| **Specter DIY** | Código y guía: https://github.com/cryptoadvance/specter-diy | Placa STM32F469 Discovery con pantalla táctil (unos 60 a 90 USD) y lector de QR aparte si se quiere | Por QR (con lector), cable USB o tarjeta SD | La placa, un ordenador para grabar el programa y, para QR, el lector |

## Las apps del juego y las de verdad

Las apps del juego son de mentira y sus sats no tienen valor. En Cuba, Google Play casi nunca funciona sin VPN, y muchas wallets de Bitcoin no están en la tienda de aplicaciones de Cuba. Descarga cada app solo desde la web oficial de su proyecto, y nunca instales un APK que te pasen por Zapya o por chat si no puedes comprobar su sello con lo que publica el propio proyecto.

**Los bitcoiners usamos Zapstore.** Además de la web oficial, es otro buen sitio para bajar apps en Android. Es abierta, funciona sobre Nostr, te muestra quién publica cada app y comprueba que el archivo coincide con el firmado por su desarrollador. Se baja desde su web oficial: https://zapstore.dev

<!-- # REVISAR: si zapstore.dev y su catálogo abren desde Cuba sin VPN, y definir el canal oficial de Despierta para publicar la huella SHA-256 del APK. -->
