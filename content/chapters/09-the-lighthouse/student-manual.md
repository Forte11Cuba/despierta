# Capítulo 9: Faro

**Manual del alumno**

Lee esto después de jugar el capítulo 9. Aquí no hay historia. Hablamos del juego, del Simulador y de Bitcoin de verdad. Si das un taller, puedes leerlo en voz alta con el grupo.

## Qué aprendiste

1. Bitcoin viaja contigo porque no está en un bolsillo, un banco ni un teléfono. Está en la cadena, y la llave son tus 12 palabras y tu contraseña extra.
2. Antes de un viaje o una mudanza, se ordena todo con tiempo. Lo que se derrite se cambia, lo que guarda otro se saca, lo grande va a la fortaleza y en el teléfono queda solo lo del día.
3. Una semilla que te dan nunca es tuya. Quien te la da también la tiene y puede llevarse lo que haya o lo que entre.
4. Antes de dejar tu copia o vaciar una hardware wallet, se comprueba entera, fila por fila, junto con la contraseña extra.
5. **No se recomienda memorizar 12 palabras al azar:** con el cansancio o los nervios se olvidan. Es más seguro viajar con una copia física discreta de las 12 palabras protegida por tu contraseña extra (que sí es una frase corta) y dejar la chapa y el papel de la contraseña de respaldo en dos casas de confianza distintas.
6. Una contraseña de señuelo abre una wallet pequeña con las mismas 12 palabras. Sirve solo si se la creen, y siempre con una regla por encima de todo: **la vida primero**.
7. Una hardware wallet vacía no guarda nada. Al llegar, recuperas tu wallet con tus 12 palabras y tu contraseña extra, y el teléfono vuelve a ver tu saldo con la llave pública.
8. Para dar el paso a Bitcoin de verdad, se empieza con poco, desde la web oficial, con palabras nuevas y nunca las del juego.

## 1. Por qué Bitcoin viaja contigo

Un billete se cuenta en una mesa. Una cuenta bancaria depende de un banco que decide si funciona o si te bloquea. Un teléfono se pierde, se rompe o te lo quitan. Tus sats en la cadena no están dentro del teléfono ni dentro de la cajita. Están apuntados en el libro de todos, y lo único que demuestra que son tuyos son tus palabras y tu contraseña extra.

Por eso Bitcoin ayuda frente a dos muros distintos:

- **Los bloqueos de fuera:** servicios que no dejan pasar a tu país (como el servidor de la cajita aquella noche del capítulo 8). La chapa, la copia en papel y el modo sin guardar funcionan en los dos lados.
- **Los controles de dentro:** límites de efectivo y monedas que fuera no valen nada. Lo que está en la cadena nadie te lo puede contar en una puerta.

Es lo único que no te pueden quitar.

## 2. Ordenar antes de un viaje o una mudanza

Antes de un cambio grande, ordena tus cosas con días de adelanto, nunca en la puerta del aeropuerto:

- **Pesos que se derriten:** cámbialos con tiempo. Fuera del país no sirven.
- **Fichas de una mint o saldos en plataformas:** sácalos a tu wallet. Una mint local o una plataforma de custodia no viajan contigo.
- **Lo grande, a la fortaleza:** pásalo a la cadena mirando la cola de ese momento. Los movimientos grandes y los intercambios desde Lightning necesitan tiempo, confirmaciones y conexión.
- **En el teléfono, solo lo del día:** poco saldo en Lightning y la cadena vacía o con lo mínimo.

**Sobre ampliar el canal o hacer hueco.** En Lightning, meter más sats tuyos en un canal (abrir otro o ampliarlo, lo que en inglés se llama *splicing*) sirve para **mandar más**, no para ahorrar, y pone más dinero en el teléfono. Lo que necesitas al llegar a otro país es **hueco para recibir**, y eso se gana al mandar lo grande a la cadena: el cubo se vacía y queda sitio para cobrar. Ten en cuenta que no todas las wallets lo hacen igual. Algunas, como **Phoenix**, cuando mandas a la cadena sacan el dinero reduciendo el canal (*splice-out*), así que no ganas hueco; la próxima vez que recibas, la wallet vuelve a ampliar el canal y te cobra por ello.

<!-- # REVISAR: confirmar qué wallets reales soportan splicing y cómo explica Phoenix actualmente el splice-out y sus comisiones. -->

## 3. Cómo viajan las palabras y por qué la cajita va vacía

**Viajar con la hardware wallet vacía** no es solo por la aduana. En un viaje te pueden robar la maleta, se te puede perder el bolso o alguien te puede obligar a abrir el aparato. Vacía, nada de eso te cuesta sats:

- Si la usabas **con PIN**, la dejas limpia con **Restablecer** (y recuerda que Restablecer desactiva la contraseña extra, así que al llegar tienes que volver a activarla en **Opciones › Contraseña extra › Siempre** antes de recuperar).
- Si la usabas **sin guardar**, al desenchufarla ya va vacía.
- Si alguien te pregunta qué es, es lo que es: una placa electrónica para cacharrear (en esas placas también se ponen juegos).

**Copia discreta en papel contigo + contraseña extra aparte (y respaldo en casa).** Memorizar 12 palabras aleatorias **no es recomendable**: con el cansancio, el miedo o el paso del tiempo la memoria falla y puedes perder tus fondos. Un método mucho más seguro y realista:

- Llevas las **12 palabras en un papel discreto** (nunca juntas con la contraseña extra ni etiquetadas como "Bitcoin"). Si alguien las encuentra, **sin tu contraseña extra** solo abren una cuenta vacía o la cuenta señuelo (*Pequeña*).
- Lo que sí puedes llevar en la cabeza —porque es una frase corta y personal— es tu **contraseña extra** (y aun así dejas su copia en papel en otra casa de confianza).
- **Nunca viajes sin respaldo en casa.** La chapa de acero y el papel de la contraseña extra de verdad se quedan escondidos en **dos casas de confianza**, lejos uno del otro. Quien guarda la chapa no tiene la contraseña, y quien guarda el papel no tiene las palabras. La hoja de tu wallet del teléfono (donde solo va lo del día) también se queda guardada en casa.
- Si un día pierdes el papel del viaje, alguien de confianza te lleva la copia en persona. **Nunca** te la manda en una foto ni por un chat.
- **Nunca** lleves las palabras en el teléfono, en la nube ni facturadas en la maleta.

**Comprobar la copia entera antes de vaciarla.** Entrar en modo sin guardar con tu chapa y tu contraseña extra y comprobar que la app reconoce tu wallet (la misma llave pública o la misma huella) es una forma real de verificar que no hay ninguna letra mal. Con mucho dinero, la prueba más fuerte es borrar y recuperar con poco primero.

<!-- # REVISAR: confirmar en la documentación oficial de Jade si entrar sin guardar (Temporary Signer) figura explícitamente como método recomendado para verificar la copia. -->

**La hardware wallet no sabe su saldo.** Como no tiene internet, al recuperarla al llegar no enseña cuánto tienes. Cuando vuelves a conectarla al teléfono con su llave pública (solo mirar), la app busca tus movimientos en la cadena y te muestra tu saldo. Con la misma copia y contraseña extra, también podrías recuperarla en otra hardware wallet compatible con BIP-39.

**Lo que no se ve y lo que sí.** Quitar la tarjeta de la hardware wallet de tu teléfono esconde su saldo en la pantalla, pero no borra tu historia. El historial de tu wallet sigue mostrando que mandaste sats a la cadena, y **la cadena es pública**. Quien mire una dirección o un pago tuyo puede seguirlo. Por eso en el teléfono solo se lleva lo del día y nunca se publican capturas de tus pagos.

## 4. La contraseña de señuelo y la vida primero

Las mismas 12 palabras abren **una wallet distinta con cada contraseña extra**:

- Con la **contraseña de verdad**, abres tus ahorros. Va en tu cabeza y su papel se queda escondido lejos de la chapa.
- Con **otra contraseña (la de señuelo)**, abres una wallet pequeña con unos sats dentro. Se puede apuntar, pero bien guardada, nunca en la cartera ni a la vista.
- **Sin ninguna contraseña**, las 12 solas abren una tercera wallet, vacía si no la llenaste tú.

**Cómo se prepara una wallet señuelo.** Inventa la de señuelo tan larga y al azar como la de verdad, distinta, y que no sea ninguna de las 12 palabras. Abre la wallet con ella y mándale unos sats sin prisa, con comisión baja. En una wallet real hay un botón para mandar todo el saldo ("Todo" o "Máximo") que resta la comisión solo; en el juego Pedrito te dictó 720 para que vieras la cuenta (720 + 280 = 1 000). Que tenga algún movimiento la hace más creíble.

<!-- # REVISAR: confirmar en el programa real que con "Contraseña extra: Siempre" se puede escribir una distinta en cada apertura sin tocar ajustes, y cómo explicar de forma sencilla que conviene no enlazar en la cadena la wallet señuelo con la principal cuando hay más dinero. -->

**Sus límites, sin adornos:**

- El señuelo funciona **si se lo creen**. Quien sabe cómo funcionan las contraseñas extra puede no creerse la pequeña y seguir presionando. No existe forma de demostrar que no hay otra wallet.
- Si pones demasiado poco, se nota; si pones mucho, es dinero que arriesgas.
- Si confundes cuál es cuál, puedes creer que perdiste tus sats. Apunta la huella de cada una.
- Tu teléfono y la cadena también hablan: el historial puede mostrar salidas grandes hacia otro sitio.

**La vida primero.** El señuelo es para un robo o una presión que se puede capear. **Ante un peligro físico real, se da todo.** Tu vida y tu libertad valen más que tus sats. Por eso conviene además llevar poco encima: el aparato vacío y el teléfono con lo del día. Y recuerda: si olvidas la contraseña de verdad y pierdes su papel, lo pierdes todo aunque tengas la chapa.

## 5. La estafa del cebo

Nadie vende ni regala una wallet con sats dentro junto con sus 12 palabras. Quien te entrega esas palabras también las tiene. Esta estafa real suele ocurrir de dos formas:

1. **Pagas por la wallet** (como intentó el Agente por 9 000 CUP) y el estafador la vacía cuando quiere, porque tiene las mismas palabras.
2. **El programa barredor:** te enseñan unas palabras con dinero dentro que "no puedes sacar" sin mandar antes sats para pagar la comisión. En cuanto mandas sats a esa wallet, un programa automático que la vigila las 24 horas se los lleva en segundos.

Una semilla que te dan nunca es tuya. Tus palabras siempre nacen delante de ti.

## 6. La aduana y la ley

En la historia no se dan cifras de la aduana porque las normas cambian. Antes de viajar, comprueba siempre la normativa vigente en fuentes oficiales: cuál es el límite de efectivo en pesos y divisas, qué exige declaración y qué ocurre si no se declara.

<!-- # REVISAR antes de publicar, con fuente oficial y fecha: (1) límite de efectivo al salir de Cuba en CUP y divisas, reglas de declaración y sanciones/decomiso; (2) normativa del Banco Central de Cuba sobre activos virtuales; (3) si el peso cubano es canjeable fuera y si las apps bancarias cubanas funcionan desde el extranjero. -->

## 7. Faro y Satoshi

En el capítulo 9 Faro se despide sin decir quién es y su chat queda en silencio. Es un eco de **Satoshi Nakamoto**, quien creó Bitcoin y nunca reveló su identidad. Su último mensaje público en el foro fue el 12 de diciembre de 2010, y su último correo conocido, el 23 de abril de 2011, decía a otro desarrollador que se había pasado a otras cosas ("I've moved on to other things") y que el proyecto quedaba en buenas manos. Bitcoin siguió funcionando sin él porque no necesita a nadie al mando.

## 8. Dar el paso a Bitcoin de verdad

Los sats de *Despierta* no valen nada. Lo que aprendiste, sí. Cuando decidas usar Bitcoin de verdad:

1. **Empieza con poco**, dinero que puedas permitirte equivocarte mientras practicas.
2. **Baja cada app solo de su web oficial** (escribiendo tú la dirección) o de **Zapstore**, y comprueba su sello cuando puedas.
3. **Crea palabras nuevas** delante de ti. **Nunca** uses las palabras del juego ni escribas las de una wallet real dentro del juego ni en ninguna web.
4. **Guarda tu copia en papel o en metal**, lejos del teléfono, y compruébala antes de meter ahorros.
5. Si alguna vez sospechas que otra persona vio tu semilla, crea una wallet nueva y mueve tus sats allí cuanto antes.

## Lo que el juego simplificó

- Una visa en tres días y la cola de la cadena llena justo el último día.
- En "La chapa entera" y al llegar escribiste las 12 palabras tocando la pantalla. En una placa con dos botones lleva bastante más tiempo.
- El paso de comprobación rápida y el recordatorio al llegar son ayudas del juego para practicar sin perder ritmo. En la vida real, **no confíes tus ahorros a memorizar 12 palabras**: usa siempre copia física separada de la contraseña extra.
- El motor recuerda tu semilla de la cajita aunque la restablezcas, para que puedas recuperarla al llegar.
- En la aduana solo te preguntaron por el efectivo y nadie miró la cajita ni pidió el teléfono. En la vida real cualquier aparato electrónico puede llamar la atención y pedir explicación.
- La wallet señuelo recibió sats directamente desde tu teléfono, así que en la cadena quedan relacionadas. Con cantidades grandes conviene evitar ese enlace directo.
- El saldo de TuZona y las comisiones son simplificaciones del Simulador.

## Compruébalo tú

1. **Comprueba por qué la memoria falla.** Elige 12 palabras de prueba (sin dinero real) y trata de recordarlas al día siguiente y a la semana siguiente. Verás por qué no se recomienda depender de memorizar las 12 palabras y por qué la copia física + contraseña extra aparte es mucho más segura.
2. **Revisa tu propia lista.** Si mañana tuvieras que cambiar de teléfono o viajar, ¿qué apps tienen tu dinero en custodia, qué tienes en autocustodia y dónde están tus copias?
3. **Despierta a alguien.** Explícale a un familiar o amigo, con sus palabras y sin tecnicismos, por qué el dinero se derrite y por qué nadie puede imprimir más de 21 millones de bitcoin.

## Seguridad

- **La vida primero.** Ante un peligro físico real, entrega todo. Tu vida vale más que tus sats.
- **Una semilla que te dan nunca es tuya.** Desconfía de cualquiera que venda o regale una wallet con saldo.
- **Comprueba siempre tu copia entera** antes de vaciar o cambiar un aparato.
- **Nunca lleves tus palabras en el teléfono, en fotos ni en chats.**
- **Mantén separadas la chapa y la contraseña extra**, en dos sitios de confianza distintos.
- **No mezcles el juego con dinero real.** Nunca escribas palabras reales aquí ni uses las del juego en una wallet real.

## Glosario del capítulo 9

- **Estafa del cebo:** engaño en el que alguien ofrece una wallet con saldo y sus 12 palabras para quedarse con tu pago o barrer lo que envíes.
- **Comprobar la copia:** verificar antes de confiar o borrar que tus palabras y contraseña extra abren exactamente la misma wallet.
- **Contraseña de señuelo:** segunda contraseña extra que, con las mismas 12 palabras, abre una wallet pequeña con unos sats por si alguien te obliga.
- **Wallet señuelo:** la wallet pequeña que abre la contraseña de señuelo.
- **Restablecer:** borrar todo lo guardado en una hardware wallet y dejarla como nueva (desactiva la contraseña extra).
- **Recuperar:** volver a cargar tu wallet en un aparato o app con tus 12 palabras y tu contraseña extra.
- **Splicing:** en Lightning, ampliar o reducir un canal existente con una transacción en la cadena sin cerrarlo.

## Preguntas para repasar

1. Alguien te ofrece las 12 palabras de una wallet con 50 000 sats a mitad de precio "porque se va del país y no sabe sacarlos". ¿Aceptas? ¿Por qué?
2. ¿Por qué conviene viajar con la hardware wallet vacía aunque nadie te revise en la aduana?
3. Llegas a tu destino, recuperas tus 12 palabras en la hardware wallet vacía, pero al conectarla al teléfono ves 720 sats en vez de tus ahorros grandes. ¿Qué pasó?
4. ¿Cuándo sirve una wallet señuelo y cuál es su límite principal?
5. Si dejas la chapa en casa de alguien de confianza y viajas con una copia discreta de las 12 palabras, ¿por qué el papel de la contraseña extra se guarda en otra casa distinta y nunca junto a las palabras?

### Respuestas orientativas

1. No. Es la estafa del cebo. Quien te da las palabras también las tiene y puede vaciar la wallet en cualquier momento, o tener un programa vigilándola para robar lo que mandes.
2. Porque en un viaje te pueden robar la maleta, se te puede perder o alguien te puede obligar a abrirla. Vacía, la caja no guarda nada.
3. Escribiste la contraseña de señuelo en vez de la contraseña extra de verdad. Las mismas 12 palabras abren wallets distintas según la contraseña.
4. Sirve si alguien te obliga y se cree que esa pequeña es todo lo que tienes. Su límite es que quien sabe de contraseñas extra puede no creérsela, y ante un peligro físico real siempre va la vida primero.
5. Para que ninguna persona tenga a la vez las palabras y la contraseña extra. Quien guarda la chapa sin la contraseña no puede abrir tus ahorros, y quien guarda el papel sin la chapa tampoco.

## Un guiño en el barrio

Si te fijaste en el parquecito de camino al portal, y tocaste el busto con su tarja, leíste una frase de José Martí:

> "Por el universo todo debiera ser una la moneda. Será una. Todo lo primitivo, como la diferencia de monedas, desaparecerá, cuando ya no haya pueblos primitivos. Se ha de poblar la tierra, para que impere, en el comercio como en la política, la paz igual y culta. Ha de procurarse la moneda uniforme."

Es de "La Conferencia Monetaria de las Repúblicas de América", publicada en *La Revista Ilustrada*, en Nueva York, en mayo de 1891 (*Obras Completas*, tomo 6).

Conviene conocer el contexto completo de aquel texto. Entre 1889 y 1890, una conferencia de países americanos convocada por Estados Unidos en Washington recomendó crear una moneda común de plata para el continente, una idea que favorecía a los países productores de plata como Estados Unidos. En 1891 se reunió en Washington una comisión para decidirlo. Martí asistió como delegado de Uruguay, estuvo en contra y redactó y leyó el informe del 30 de marzo de 1891 que la declaró inoportuna, porque una moneda impuesta por el país más fuerte ataba a los demás. La comisión cerró sin crearla. Para Martí, una moneda única para todo el mundo era un ideal lejano que nadie podía imponer por la fuerza. Unas líneas más abajo escribe "La moneda del comercio ha de ser aceptable a los países que comercian." y, sobre la plata, "Forzarla, es depreciarla." Martí murió en 1895 y no conoció Bitcoin. Lee el texto entero y saca tus propias conclusiones.

## Las apps del juego y las de verdad

Al terminar *Despierta*, tienes en el menú la sección **Apps de verdad** con todas las herramientas reales desbloqueadas. **Esto no es una recomendación:** investiga por tu cuenta y empieza siempre con poco.

En Cuba, Google Play casi nunca funciona sin VPN y muchas apps de Bitcoin no están en la tienda de aplicaciones de Cuba. Descarga siempre desde la web oficial de cada proyecto o desde **Zapstore** (https://zapstore.dev), una tienda abierta para Android sobre Nostr que comprueba que el archivo coincide con el firmado por su desarrollador. Nunca instales un APK que te pasen por Zapya o por chat sin comprobar su sello contra la web oficial del proyecto.

<!-- # REVISAR: si zapstore.dev y su catálogo abren desde Cuba sin VPN, y definir el canal oficial de Despierta para publicar la huella SHA-256 del APK. -->
