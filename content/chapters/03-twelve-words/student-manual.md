# Capítulo 3: El poder de las palabras

**Manual del alumno**

Lee esto después de jugar el capítulo 3. Aquí no hay historia. Hablamos del juego, del Simulador y de Bitcoin de verdad. Si das un taller, puedes leerlo en voz alta con el grupo.

Este es el capítulo más importante del curso en seguridad. Si te quedas con una sola cosa, que sea esta. **Tus 12 palabras son tu dinero. No se dan, no se fotografían y no se escriben en ningún sitio que no sea un papel tuyo y tu propia wallet.**

## Qué aprendiste

1. Tus sats no están en el teléfono, sino en la cadena de bloques. La wallet guarda la clave privada que permite moverlos.
2. Esa clave sale de 12 palabras, la semilla. De la semilla salen tus claves privadas, y de ellas, tus direcciones. La dirección se da; la semilla, nunca.
3. Si pierdes el teléfono y no tienes las 12 palabras, pierdes tus sats para siempre. Nadie te los devuelve.
4. La copia se hace en papel, en orden y numerada. Sin foto, sin captura, sin nube y sin chat. Se comprueba y se guarda lejos del teléfono.
5. Nadie que quiera ayudarte te pide las palabras. Ni una. Ni el soporte, ni un técnico, ni tu familia.
6. Si alguien dice ser el soporte de una app, lo compruebas en la web oficial. A esa web llegas tú, por tu camino, nunca por el enlace de quien te escribe.
7. Si alguien ve tus palabras, esa wallet ya no es solo tuya. Crea una semilla nueva y pasa todo enseguida.
8. Antes de guardar mucho en una wallet nueva, se prueba la copia recuperándola, con poco o con nada dentro.

## 1. Dónde están tus sats

En el juego, el teléfono se cayó en un charco y no volvió a encender. Con él se fueron los 21 000 sats de Faro. O eso parecía.

**Tus sats no estaban en el teléfono.** Están en la cadena de bloques, en el bloque donde entró el pago, como viste en el capítulo 2. Ese pago sigue ahí. Lo que se rompió con el teléfono es **la clave privada**, el dato secreto que permite moverlos. Sin ella, esos sats se quedan en la cadena para siempre, y nadie puede gastarlos. Ni tú, ni Faro, ni Naranjita.

**Qué es la clave privada.** Es un número enorme y secreto. Con él, tu wallet **firma** cada pago que envías. Es la prueba de que ese dinero es tuyo. Los nodos comprueban esa firma (lo viste en el capítulo 2: "que cada pago lleva la firma de quien es dueño de ese dinero"). Quien tiene la clave privada puede gastar. Quien no la tiene, no.

**De dónde sale.** Cuando creas una wallet, la app genera al azar **12 palabras**. Eso es la **semilla**. Las palabras las elige la wallet, nunca tú. Ni una frase que te guste, ni la letra de una canción, ni palabras "fáciles de recordar". Lo que inventa una persona, otra lo puede adivinar. De la semilla salen, siempre de la misma forma, todas tus claves privadas. Y de cada clave privada sale una dirección.

En las wallets reales verás también frase de recuperación, frase semilla, seed phrase o recovery phrase. Es lo mismo, y vale la misma regla. Ni una.

```
12 palabras (semilla)  →  claves privadas  →  direcciones
```

La cuenta solo va en ese sentido. Con la semilla se calculan las direcciones. Con una dirección no se puede calcular la clave ni la semilla.

- **La dirección se puede dar:** sirve para que te envíen.
- **La semilla no se da nunca:** sirve para gastar.

Por eso, con tus 12 palabras se recupera la wallet entera en otro teléfono, porque salen las mismas claves y las mismas direcciones, y la wallet busca en la cadena los pagos que llegaron a ellas.

> **Para saber más sobre BIP-39, BIP-32 y BIP-84.** Un **BIP** es una propuesta de mejora de Bitcoin (en inglés, *Bitcoin Improvement Proposal*), un documento público que explica cómo hacer algo para que distintas wallets lo hagan igual.
> - **BIP-39** dice cómo se convierten unos números al azar en palabras, y cómo se convierten esas palabras en una semilla. 12 palabras guardan **128 bits** de azar más **4 bits** de suma de control. Cada palabra guarda 11 bits (2048 = 2¹¹).
> - **BIP-32** dice cómo, de esa semilla, sale un árbol de claves, con una clave maestra y de ella, todas las demás. Por eso una semilla da tantas direcciones como quieras.
> - **BIP-84** dice qué rama de ese árbol se usa para las direcciones que empiezan por `bc1q`. Esa rama se escribe como una **ruta de derivación**. En la red real es `m/84'/0'/0'`. Naranjita usa la misma norma en su red de prueba, y su primera dirección sale de `m/84'/1'/0'/0/0` y empieza por `bcrt1`.

## 2. Las 12 palabras

Las palabras no se las inventa cada wallet. Salen de una **lista fija de 2048 palabras en inglés**, la misma para casi todas las wallets. Por eso Naranjita te las dio en inglés. Existen listas en otros idiomas, también en español, pero muchas wallets no las aceptan. Lo más seguro es usar la inglesa.

Algunas cosas que conviene saber de esa lista:

- **Bastan las 4 primeras letras** para saber de qué palabra se trata. No hay dos palabras en la lista que empiecen igual en sus 4 primeras letras. Algunas palabras solo tienen 3 letras, como *add* o *zoo*. Esas van enteras.
- **Se evitaron las palabras muy parecidas,** como dos formas de la misma palabra, para que cueste menos confundirlas.
- Por eso, al recuperar, las wallets te sugieren la palabra cuando escribes las primeras letras, y solo aceptan palabras de la lista.

**El orden importa.** Las mismas 12 palabras en otro orden son otra semilla. La última palabra lleva dentro una **suma de control**, unos bits que se calculan a partir de todas las demás. Si cambias el orden o te equivocas de palabra, la suma casi siempre deja de cuadrar y la wallet te avisa de que la semilla no es válida.

**Casi siempre, no siempre.** Más o menos una vez de cada 16, una semilla con una palabra equivocada o con el orden cambiado **cuadra por casualidad**. Entonces, en una wallet real, no sale ningún error. La wallet abre **otra wallet, válida pero vacía**. Si recuperas y ves saldo cero donde esperabas tus sats, no te asustes todavía. Revisa cada palabra y su orden, una a una, mirando tu hoja.

(En el juego no pasa, porque Naranjita solo acepta la semilla que generó el propio juego. Si escribes otra, aunque sea válida, te dice "Esas palabras no son de esta wallet.")

**Algunas wallets usan 24 palabras.** Funcionan igual, con más palabras y más azar. Ni 12 ni 24 se pueden adivinar. Las reglas de la copia son las mismas.

**¿Cuántas semillas hay?** Con 128 bits de azar salen unos 340 sextillones de semillas distintas, un número de 39 cifras. Ni con todas las computadoras del mundo se puede encontrar la tuya probando. Lo que sí puede pasar es que alguien **vea** tus palabras. De eso va casi todo este manual.

## 3. Autocustodia y custodia

En el juego, cuando el teléfono se rompió, tus pesos seguían en TuZona. Tus sats, no.

**Con TuZona,** el banco guarda tu dinero y lleva tu cuenta. Si pierdes el teléfono, vas con tu carné y te devuelven el acceso. Es cómodo. Pero por la misma razón el banco te puede **congelar** la cuenta, ponerte límites o decir que hoy no se puede. El dinero lo tienes tú solo mientras el banco quiera.

**Con una wallet como Naranjita,** la clave privada la guardas tú. Eso se llama **autocustodia**. Nadie te puede congelar los sats ni impedirte enviarlos. Y, por lo mismo, nadie te los puede devolver si pierdes la clave. No hay carné, ni oficina, ni "olvidé mi contraseña".

| | Custodia (TuZona, o una wallet de custodia) | Autocustodia (Naranjita) |
|---|---|---|
| ¿Quién guarda la clave? | Una empresa o un banco | Tú |
| ¿Te pueden congelar el dinero? | Sí | No |
| ¿Si pierdes el teléfono? | Te devuelven el acceso | Recuperas con tus 12 palabras. Sin ellas, se pierde |
| ¿De quién te fías? | De quien te lo guarda | De ti y de tu copia |

También hay **wallets de custodia** de Bitcoin, apps en las que una empresa o un servidor guarda las claves por ti. Las verás en el capítulo 4, con LaChispa. Tienen su uso, sobre todo para cantidades pequeñas, pero el dinero no es del todo tuyo, porque depende de quien lo guarda.

En Bitcoin se dice mucho: *"Si no son tus claves, no son tus bitcoin."* Y la otra cara es que, si son tus claves, son tu responsabilidad.

## 4. Cómo hacer la copia

Con una wallet real, **haz la copia antes de recibir nada**. En el juego, el orden fue al revés a propósito, y ya viste lo que costó.

**Qué necesitas:** una hoja de papel, un lápiz o un bolígrafo de tinta permanente, y un rato a solas.

1. **Sin nadie mirando.** Ni personas, ni cámaras. Que nadie vea tu pantalla ni tu hoja.
2. **Cuando la wallet te muestre las palabras,** cópialas **en papel, en orden y numeradas**, del 1 al 12.
3. **Lápiz de grafito o tinta permanente.** Aguantan el tiempo y el agua mejor que un bolígrafo cualquiera, que se puede correr o borrar con los años.
4. **Letra clara, de imprenta.** Que la puedas leer tú dentro de cinco años, y alguien de confianza si un día hace falta. Fíjate en cada letra. Una letra cambiada es otra palabra, o ninguna.
5. **Escribe cada palabra entera.** Lo de las 4 primeras letras no es para copiar menos, sino por si un día una palabra se borra en parte. Con sus 4 primeras letras (o la palabra entera, si tiene 3) sabrás cuál era.
6. **Revisa la hoja** contra la pantalla, palabra por palabra, antes de cerrar.
7. **Sin borrones ni tachones.** Si te equivocas, empieza una hoja nueva y destruye la mala.

**Nunca, en ningún caso:**

- **Foto ni captura de pantalla.** Una foto acaba en la galería, en la nube, en una copia automática o en el chat equivocado. Y si pierdes el teléfono, la pierdes con él. Por eso las buenas wallets no dejan hacer capturas de esa pantalla.
- **Nube, correo, notas del teléfono ni documentos en la computadora.** Todo lo que se escribe en un aparato conectado puede acabar fuera de él.
- **Ningún chat.** Tampoco el chat contigo, ni un mensaje "guardado". Ni TeVeoTodus, ni Susurro, ni ninguno real.
- **Ni copiar y pegar, ni teclados que aprenden.** Lo que copias queda en el portapapeles, y otras apps lo pueden leer. Muchos teclados guardan lo que escribes, o lo mandan a la nube, para sugerirte palabras. Al recuperar, escribe las palabras a mano y, si puedes, con el teclado de la propia wallet.
- **Ninguna web ni app desconocida.** Las palabras solo se escriben en tu propia wallet, la que instalaste de la tienda o de la web oficial y comprobaste.
- **No las digas en voz alta.** Ni para dictarlas a alguien que te ayude a escribir.

## 5. Dónde guardarla, y dónde no

En el minijuego tenías tres sitios. Solo uno valía.

**Dónde no:**

- **En la funda del teléfono,** ni en la mochila o la cartera donde va el teléfono. Si los pierdes, o te los roban, pierdes las dos cosas a la vez, y quien los encuentre tiene las palabras.
- **En la jaba** o en cualquier cosa que sale contigo a la calle. Se moja, se pierde, se queda en una guagua.
- **A la vista.** Ni pegada en la nevera, ni en la gaveta del mueble donde todo el mundo busca un bolígrafo.

**Dónde sí:**

- **Lejos del teléfono,** en casa o en un sitio tuyo que no se mueve.
- **En un sitio seco.** En Cuba, la humedad y los ciclones cuentan. Una bolsa de nailon que cierre bien ayuda mucho.
- **Que solo tú sepas dónde.** No hace falta un sitio raro. Un libro viejo en un estante puede servir, como en el juego. (Qué dejar dicho por si un día faltas, en la sección 12.)

**¿Una segunda copia?** Con poco dinero, una buena copia en papel basta. Mientras el teléfono funcione, la wallet es otra copia. Si la hoja se destruyó (se mojó, se quemó), haces una nueva desde la wallet. Si se perdió y alguien pudo encontrarla, crea una wallet nueva y pasa el dinero (sección 8).

Con más dinero, una segunda copia en otro sitio te protege de un incendio, una inundación o un ciclón. Pero **cada copia es otra puerta**. Más copias, más sitios donde alguien las puede encontrar. Si la dejas en casa de otra persona, en un sobre cerrado:

- **Quien guarda el sobre podría abrirlo.** Elige a alguien a quien le confiarías el dinero mismo.
- **Firma sobre el cierre** y mira el sobre de vez en cuando. Si la firma está rota, la copia ya no es secreta (sección 8).
- **Si esa persona se muda o se va del país,** recoge el sobre antes.
- **Si puedes, no pongas las dos copias en el mismo barrio.** Un ciclón o una inundación se llevan las dos.

**No partas las palabras en trozos** "para que nadie las tenga enteras". Si pierdes un trozo, lo pierdes todo, y cada trozo que alguien ve le ahorra trabajo (sección 7).

Hay formas bien hechas de repartir una copia, y copias más duras, como las placas de metal, que aguantan el fuego y el agua. Las verás en el capítulo 8.

## 6. Comprueba la copia recuperando con poco

Una copia que no has comprobado no es una copia. En el juego la comprobaste dos veces. Primero, Naranjita te preguntó tres palabras; después, Faro te hizo borrar la wallet y recuperarla con la hoja.

**La comprobación de la app no basta.** Cada wallet lo hace a su manera. Unas te preguntan unas pocas palabras, otras todas y otras ninguna. Acertar tres palabras no prueba que las otras nueve estén bien escritas. Lo que prueba la copia de verdad es **recuperar la wallet con ella**.

Hay dos formas de hacerlo con una wallet real. Las dos se hacen **antes de guardar mucho dinero**.

**La más estricta, con la wallet vacía.**

1. Crea la wallet y haz tu copia en papel.
2. Antes de recibir nada, abre Recibir y apunta en un papel aparte el principio y el final de la **primera dirección**. Por ejemplo, los 6 caracteres que van después de `bc1q` (ese principio es igual en muchas direcciones) y los 6 últimos. Una dirección no es secreta.
3. Borra la wallet del teléfono. Con la wallet vacía, no arriesgas nada.
4. Recupérala escribiendo las palabras **desde tu hoja**, no de memoria.
5. Abre Recibir. La primera dirección tiene que ser **exactamente la misma**. Si es otra, no recibas nada. Revisa la hoja palabra por palabra y vuelve a recuperar. La wallet de antes ya no existe en el teléfono. Si no encuentras el error, crea una wallet nueva, haz una copia nueva y repite la prueba. Como está vacía, no pierdes nada.

**La del juego, con poco dinero.** Recibe una cantidad pequeña, la que no te importe perder, y espera a que esté confirmada. Borra la wallet y recupérala con tu hoja. Espera a que la wallet termine de buscar tus movimientos. Con mala conexión puede tardar. Si vuelve el saldo, la copia funciona y ya puedes recibir más. Si la recuperación falla, pierdes poco. Es lo que hizo Faro con los 1 000 sats: *"Lo nuevo siempre se prueba con poco."*

**Si al recuperar sale saldo cero o una dirección distinta,** primero espera a que la wallet termine de buscar. Si sigue igual, no recibas más ni borres nada. Revisa cada palabra y su orden mirando tu hoja. Recuerda que, en una wallet real, una semilla válida pero distinta abre otra wallet vacía **sin dar ningún error** (sección 2).

**Antes de borrar una wallet con dinero dentro,** asegúrate de tener la hoja en la mano y de haberla comprobado. Borrar sin copia es perder.

## 7. Nadie te pide las palabras

En el juego, un "Soporte Naranjita" te escribió por TeVeoTodus. Había leído en el grupo del barrio que perdiste el teléfono, y te ofrecía recuperar tus sats a cambio de *"solo la palabra 3"*. Ese soporte es un personaje del juego, un estafador, como los que verás en el capítulo 7. En la vida real hay muchos así.

**La regla es que nadie que quiera ayudarte te pide la semilla. Ni una palabra.**

- Ni el soporte de una wallet. Las apps no tienen tus palabras y no las necesitan para nada.
- Ni un técnico que te arregla el teléfono. Dayana lo dijo: *"Yo no las pido nunca."*
- Ni un banco, ni una casa de cambio, ni una tienda.
- Ni tu familia, ni tus amigos, ni quien te enseña Bitcoin. Faro tampoco: *"Ni a mí me las enseñes."*

**La diferencia con lo que hace una app.** Naranjita también te pidió palabras, para comprobar la copia y para recuperar. Pero lo hizo **en tu propio teléfono**, dentro de la wallet que tú instalaste, y las palabras no salieron de ahí. Una persona no tiene por qué verlas nunca.

**Cómo trabajan estas estafas.** Leen los grupos públicos y van a por quien acaba de perder algo: un teléfono, una wallet, dinero en otra estafa. Prometen **recuperar sats perdidos**, que es imposible. Meten prisa ("si no, se pierden para siempre"). Piden poco al principio, "solo una", para que parezca inofensivo. Y si les das una, vuelven por las demás.

**Compruébalo en la web oficial, por tu camino.** Faro te mandó a mirar la web de Naranjita, y llegaste tú, desde la tienda. Su página de ayuda decía que nunca te escribe primero y que nunca pide las palabras. La web oficial se busca por tu camino: la tienda, la app que ya tienes o una dirección que tú guardaste. Nunca por el enlace de quien te escribe, porque ese enlace lo eligió él. Y aunque una app tuviera chat de soporte, las palabras no se dan.

**Una palabra sola no basta, pero cada palabra ahorra trabajo.** Con una sola palabra no pueden entrar en tu wallet, porque les faltan las otras once, y probarlas todas es imposible. Pero cada palabra que saben quita una parte grande del trabajo. Con 8 o más, adivinar el resto ya es cuestión de tiempo y de computadoras. Por eso la regla no es "no des muchas". Es **ni una**.

> **Para saber más, la cuenta.** Cada palabra son 11 bits. Una palabra conocida deja unos 117 bits por adivinar (los 4 de la suma de control no cuentan como azar), y eso es imposible. Con 8 palabras conocidas, faltan 4, unos 1,1 billones de combinaciones que cuadran con la suma de control. Es mucho, pero con tiempo y computadoras se prueban. Con 9, faltan 3, unos 537 millones, que una computadora prueba en poco tiempo. Con 10, faltan 2, unas 262 000, que se prueban en un momento.

**Si ya diste alguna palabra,** aunque sea una, haz lo de la sección siguiente.

## 8. Si alguien vio tus palabras

Si alguien vio tu hoja, tu pantalla o una parte de tus palabras, o si alguna vez estuvieron en una foto, un chat o la nube, **esa wallet ya no es solo tuya**. Quien tenga las palabras puede abrirla en su teléfono, desde cualquier sitio, sin el tuyo. Cambiar el PIN del teléfono no sirve de nada.

Qué hacer, en este orden:

1. **Crea una semilla nueva** en un **dispositivo limpio**, no en el teléfono que pudo estar comprometido. Si las palabras se escaparon por un programa malicioso o por una foto en ese teléfono, la nueva también correría peligro allí. Si no tienes otro teléfono y sospechas del tuyo (una foto en él, apps raras), déjalo de fábrica antes. Ten tu hoja vieja a mano. Después recuperas en él también la wallet vieja para enviar desde ella a la nueva. Si las palabras solo las vio una persona, en tu hoja o en tu pantalla, el teléfono no es el problema. No pierdas tiempo y crea la semilla nueva en él.
2. **Haz la copia de la semilla nueva** en papel y pruébala con la prueba estricta de la sección 6, con la wallet nueva vacía y comparando la dirección. Es rápido y no arriesgas nada.
3. **Mueve todos los fondos enseguida** de la wallet vieja a una dirección de la nueva. No esperes. Quien tiene tus palabras puede hacerlo antes que tú. En tu wallet vieja, toca Enviar, pega la dirección de la nueva y envía todo. La comisión la verás en el capítulo 8.
4. **No vuelvas a usar la semilla vieja ni sus direcciones.** No des esas direcciones para que te paguen. Lo que llegue a ellas lo puede gastar quien vio las palabras.
5. **Destruye la copia vieja:** rómpela en pedacitos o quémala. Tachar no basta.

En el juego, si diste la palabra 3, todavía no tenías sats. Te salió gratis empezar de cero. Con dinero dentro, la carrera la gana quien envía primero.

## 9. Qué wallets aceptan tus palabras

Si mañana cambias de app, ¿te sirven las mismas 12 palabras? Depende.

**Wallets on-chain con BIP-39.** Tus palabras deberían funcionar en otra wallet de ese tipo, porque reciben y envían en la cadena de Bitcoin y usan la misma lista y la misma norma. Pero **algunas usan otras rutas de derivación** (sección 1), que sacan las direcciones de otra rama del árbol. Entonces, al recuperar, la wallet no muestra tus fondos a la primera, aunque las palabras estén bien. Tus sats no se perdieron. Hay que decirle a la wallet qué tipo de direcciones buscar (por ejemplo, las que empiezan por `bc1q`, por `bc1p`, por `3` o por `1`). Antes de cambiar de wallet, mira en su ayuda qué rutas usa.

**No todas las wallets usan BIP-39.** Electrum, por ejemplo, crea por defecto semillas con su propio formato. Usa la misma lista de palabras en inglés, pero las convierte en claves de otra manera. Por eso sus palabras no funcionan en una wallet BIP-39, aunque parezcan iguales. Al revés, Electrum sí puede recuperar una semilla BIP-39, si se lo pides en sus opciones.

**Wallets de Lightning.** Tienen otras reglas, y las verás en el capítulo 4. Algunas también te dan 12 palabras, pero casi siempre solo sirven para recuperar en esa misma app. Escritas en una wallet on-chain, no te devuelven lo que tenías en Lightning.

**Wallets de custodia.** No tienes semilla. Las claves las guarda la empresa. Si pierdes el acceso, dependes de ella.

**Cada wallet, su copia.** Si usas varias wallets, cada una tiene su semilla y necesita su propia copia.

### La passphrase

Algunas wallets permiten añadir a las 12 palabras una **passphrase**, una contraseña extra que tú eliges. Las mismas 12 palabras con otra passphrase dan **otra wallet** distinta.

- Si olvidas la passphrase, **pierdes el acceso aunque tengas las palabras**.
- Si escribes una passphrase equivocada, la wallet **no da error**. Abre otra wallet, válida y vacía. Como con una semilla equivocada que cuadra.

Sirve para cosas avanzadas. **No es para empezar.** Naranjita no la usa.

## 10. El teléfono de tu wallet

- **Pon bloqueo de pantalla** (PIN, patrón o huella). Muchas wallets reales permiten ver las palabras otra vez desde sus ajustes, y quien tenga tu teléfono desbloqueado podría verlas. Si tu wallet permite ponerle un PIN propio, ponlo.
- **Si el teléfono es de uso,** déjalo de fábrica antes de instalar una wallet. No sabes qué le instaló el dueño anterior.
- **Instala la wallet solo desde la tienda o desde la web oficial** de quien la hace, y mira el desarrollador. Lo viste en los capítulos 1 y 2.
- **Si llevas el teléfono a arreglar,** muchas veces te piden el PIN de desbloqueo. Con el PIN, quien lo tenga puede abrir tu wallet y, en muchas, ver tus palabras. Si tu copia está comprobada, borra la wallet antes de dejarlo y recupérala al recogerlo. Si vuelve con apps que no instalaste, déjalo de fábrica antes de recuperar.

## 11. Una dirección nueva para cada cobro

En el juego, Faro te pidió una dirección nueva para los 9 000 sats, y Naranjita ya te mostraba otra. Venían de la misma semilla, de la misma hoja.

Tu semilla da tantas direcciones como quieras. Las wallets te muestran una nueva cada vez que usas la anterior. **Usa una dirección distinta para cada cobro.**

**Por qué.** La cadena es pública. Si alguien sabe que una dirección es tuya (porque te pagó a ella), puede mirar en un explorador todo lo que entró y salió por esa dirección. Si la usas para todo, cualquiera que te haya pagado una vez ve el resto. Con una dirección para cada cobro, cada pago cuenta menos de ti.

Una dirección vieja sigue siendo tuya. Si alguien te paga a ella, el dinero llega. Pero es mejor no reutilizarla. La privacidad en Bitcoin da para mucho más; la verás en el capítulo 7.

## 12. Si un día faltas

Si te pasa algo y nadie sabe que tenías una wallet, tus sats se quedan en la cadena para siempre. Como los 21 000 del juego.

No hace falta que nadie sepa tus palabras. Pero conviene que **una persona de mucha confianza sepa que existe una wallet y que hay una copia**, o que dejes una nota cerrada que diga dónde buscarla, para abrir solo si faltas. Nunca las palabras.

Hay formas más completas de dejarlo preparado. Lo verás en el capítulo 8.

## 13. Las palabras del juego

Todo lo que pasó con sats en este capítulo ocurrió en el **Simulador**. Los 21 000 sats que se perdieron y los 10 000 que llegaron después no tienen valor real. Lo recuerda Naranjita en **Ajustes › Acerca de**.

Pero las palabras que te dio Naranjita son distintas a los sats. **Son una semilla BIP-39 válida**, generada con el mismo cuidado que una de verdad. Funcionarían también en la red real. Por eso:

- **Las palabras de Naranjita son solo para el juego.** No las copies a un papel de verdad, ni a otra app, ni las uses para guardar dinero real. No deben confundirse nunca con las de una wallet tuya de verdad.
- **Nunca escribas en el juego las palabras de una wallet real.** Ni para probar. El juego es una app más, y tus palabras solo se escriben en tu propia wallet. (Por eso, además, Naranjita solo acepta al recuperar las semillas que generó el propio juego.)
- **Una wallet real genera su propia semilla.** Esa es la única que anotas en tu hoja de verdad, con las reglas de este manual.

En el juego, la hoja de Mayra la dibuja el juego y vive dentro del juego. Tu hoja de verdad llegará el día que crees una wallet de verdad.

## Lo que el juego simplificó

- **Escribir con un toque.** En el minijuego, cada palabra se copiaba a la hoja con un toque. En la vida real se escribe a mano, letra a letra, con cuidado. Tarda más, y es lo que importa.
- **Una palabra cada vez.** Naranjita te mostró las palabras una a una. Muchas wallets reales las muestran las 12 juntas.
- **Comprobar tres palabras.** Naranjita preguntó tres posiciones al azar. Otras wallets preguntan más, todas o ninguna. Por eso el juego te hizo recuperar después, que es la prueba de verdad.
- **"Más tarde" no te dejaba seguir.** En el juego, la historia no avanzaba sin copia. Las wallets reales sí dejan aplazarla, y mucha gente lo deja para nunca. No lo hagas.
- **Sin "Ver mis 12 palabras".** Naranjita 1.2 no te deja volver a ver las palabras en sus ajustes. Muchas wallets reales sí, protegidas con un PIN (sección 10).
- **Recuperar es instantáneo.** "Buscando tus movimientos…" tardó un par de segundos. Una wallet real tiene que preguntarle a la red por cada dirección, y puede tardar más, sobre todo con mala conexión.
- **Una semilla que cuadra por casualidad.** En una wallet real abriría otra wallet vacía, sin error. Naranjita te dice "Esas palabras no son de esta wallet", porque solo acepta las semillas que generó el juego. Es una protección del juego, no lo que hace una wallet real.
- **El teléfono roto y la línea.** En el juego, la técnica pasó la línea al teléfono viejo en una hora, y el teléfono viejo arrancó sin ninguna app. En la vida real depende del teléfono, de la línea y de las copias que tuvieras.
- **El falso soporte.** En el juego escribió solo, por un chat, sin enlaces. En la vida real también llegan por correo, por llamadas, por webs que imitan a la de la wallet y por anuncios. Lo verás en el capítulo 7.
- **Balsa, el navegador del juego.** Solo abre unas pocas páginas, sin salir a internet, y nunca carga una web real. Un navegador de verdad abre cualquier cosa, también las webs falsas. Cómo se distinguen lo verás en el capítulo 7.
- **Faro te manda sats otra vez.** Nadie te devuelve sats perdidos en la vida real. Faro te mandó otros nuevos para practicar.
- **Naranjita no se conecta a ninguna red.** Como en los capítulos anteriores, todo pasa dentro de tu teléfono. Un Modo Simulador real, todavía en preparación, conectaría Naranjita a una red de prueba de verdad.

## Compruébalo tú

1. **La lista de palabras.** Si tienes conexión, busca "BIP-39 english wordlist" en el repositorio oficial de las propuestas de Bitcoin (github.com/bitcoin/bips, carpeta `bip-0039`). Mira la primera palabra y la última. Busca dos palabras que empiecen por las mismas 3 letras y comprueba que la cuarta ya es distinta. Mira solo la lista. **No uses webs que generan semillas.**
2. **La hoja de práctica.** Toma una hoja y escribe los números del 1 al 12, en dos columnas, con buena letra. Así será tu hoja el día que crees una wallet de verdad. No escribas palabras en ella.
3. **El sitio.** Piensa en tu casa. ¿Qué sitio está lejos del teléfono, seco, y no lo toca nadie más? ¿Qué pasaría con ese sitio en un ciclón?
4. **La cuenta.** 2048 × 2048 son las combinaciones de 2 palabras. ¿Cuántas son? ¿Y de 3? Compáralo con las de 12, que son un número de 40 cifras. Solo 1 de cada 16 de esas combinaciones cuadra con la suma de control; por eso las semillas válidas son "solo" un número de 39 cifras (sección 2).
5. **Tu familia.** Pregunta en casa: si alguien te pide "un código" o "una palabra" por un chat, ¿qué haría cada uno? Cuéntales la regla. Ni una.

## Seguridad

- **Tus 12 palabras son tu dinero.** Quien las tenga puede llevárselo todo, desde cualquier sitio.
- **Haz la copia antes de recibir:** en papel, en orden, numerada, con letra clara y con lápiz de grafito o tinta permanente.
- **Nunca** foto, captura, nube, correo, notas del teléfono, chat (tampoco contigo), web ni app desconocida. No las digas en voz alta.
- **Guárdala lejos del teléfono,** en un sitio seco que solo tú conozcas. Ni en la funda ni en la jaba.
- **Comprueba la copia recuperando la wallet,** con la wallet vacía o con poco, antes de guardar más.
- **Nadie que quiera ayudarte te pide las palabras. Ni una.** Ni el soporte, ni un técnico, ni un banco, ni tu familia, ni quien te enseña.
- **Nadie recupera sats perdidos.** Quien te lo ofrece, te quiere robar.
- **Si alguien vio tus palabras:** semilla nueva en un dispositivo limpio, mover todo enseguida, no reutilizar las direcciones viejas y destruir la copia vieja.
- **No uses nunca una semilla que te dé otra persona** o que encuentres escrita en un papel, una web o un vídeo. Una semilla que otro conoce no es tuya. Lo que pongas en ella se lo puede llevar quien te la dio. Es una estafa conocida. Te enseñan una wallet "con dinero" y te piden que mandes unos sats para la comisión, o que la uses como tuya. Esos sats no vuelven.
- **Una dirección nueva para cada cobro.**
- Ni copiar y pegar las palabras, ni escribirlas con un teclado que aprende.
- Pon bloqueo de pantalla y, si el teléfono es de uso, déjalo de fábrica antes de instalar una wallet.
- Las palabras de Naranjita son solo para el juego. Nunca escribas en el juego las palabras de una wallet real.

## Glosario del capítulo 3

- **Clave privada:** un número secreto con el que tu wallet firma tus pagos. Quien la tiene puede gastar tus sats.
- **Firma:** la prueba, dentro de cada pago, de que quien envía tiene la clave privada de ese dinero.
- **Semilla:** las 12 (o 24) palabras de las que salen todas tus claves privadas y tus direcciones. También se dice "las 12 palabras".
- **Copia de seguridad:** la semilla escrita en papel, guardada y comprobada. En Cuba también se dice "salva".
- **Recuperar:** volver a abrir tu wallet, en el mismo teléfono o en otro, escribiendo tu semilla.
- **Suma de control:** unos bits que se calculan con las demás palabras y van dentro de la última. Sirven para detectar casi todos los errores al escribir la semilla.
- **BIP-39:** la norma que convierte números al azar en palabras de una lista de 2048, y las palabras en una semilla.
- **Ruta de derivación:** el camino, dentro del árbol de claves de una semilla, del que salen las direcciones. Dos wallets con rutas distintas muestran direcciones distintas con las mismas palabras.
- **Autocustodia:** guardar tú la clave de tu dinero, sin un banco ni una empresa en medio.
- **Custodia:** que otro (un banco, una empresa) guarde la clave o el dinero por ti.
- **Passphrase:** una contraseña extra que algunas wallets añaden a las palabras. Con otra passphrase, otra wallet.
- **Dispositivo limpio:** un teléfono o una computadora que no ha podido ver tus palabras viejas ni tiene programas sospechosos.

## Preguntas para repasar

1. Un amigo dice: "Si se me rompe el teléfono, voy a la oficina de la wallet y me devuelven mis sats". ¿Qué le contestas? ¿Dónde están sus sats y qué perdería?
2. Tu prima hizo la copia de su semilla con una foto, "porque el papel se pierde". ¿Qué riesgos tiene? ¿Qué le recomiendas?
3. Ves un vídeo en el que "regalan sats" a quien entre en una web y escriba sus 12 palabras "para recibir el premio". ¿Qué haces? ¿Qué pasaría si las escribieras?
4. Recuperas tu wallet con tu hoja y sale con saldo cero. No da ningún error. ¿Qué puede estar pasando? ¿Qué haces?
5. Tu vecino te cuenta que el técnico que le arregló el teléfono le pidió las palabras y él se las dio. Ya tiene el teléfono de vuelta y su saldo está bien. ¿Qué le dices que haga?

### Respuestas orientativas

1. Con una wallet de autocustodia no hay oficina que pueda devolverle nada. Sus sats están en la cadena, y solo se mueven con la clave privada, que sale de sus 12 palabras. Si pierde el teléfono y no tiene las palabras, los sats se quedan ahí para siempre. Que haga la copia en papel hoy mismo.
2. La foto puede acabar en la nube, en una copia automática o en un chat, y cualquiera que la vea puede llevarse su dinero. Y si pierde el teléfono, pierde la foto con él. Como sus palabras ya estuvieron en una foto, esa semilla ya no es segura. Tiene que crear una semilla nueva, hacer la copia en papel y comprobarla, pasar los fondos enseguida y borrar la foto de todas partes (galería, nube y chats). La copia nueva, en papel y lejos del teléfono.
3. No entras ni escribes nada. Las palabras solo se escriben en tu propia wallet, nunca en una web. Quien hizo esa web las recibiría y podría llevarse todo lo que tengas en esa wallet, desde cualquier sitio. Nadie regala sats. Es una estafa. Si ya las escribiste, haz lo de la sección 8, enseguida.
4. Puede que una palabra esté mal escrita o en otro orden y que, por casualidad, la semilla cuadre. Entonces se abre otra wallet, vacía. También puede que esta wallet use otra ruta de derivación. No recibas nada ahí. Revisa cada palabra y su orden mirando la hoja, y mira qué tipo de direcciones busca la wallet.
5. Que esa wallet ya no es solo suya, aunque hoy el saldo esté bien. Que cree una semilla nueva en un dispositivo limpio, haga su copia, mueva todo enseguida, no vuelva a usar las direcciones viejas y destruya la hoja vieja. Y que no vuelva a ese técnico.

## Plantilla para tu copia

**Esta hoja es para la wallet de verdad que crees algún día. Las palabras del juego no se copian aquí.**

Imprímela o cópiala a mano en una hoja en blanco. Rellénala solo cuando la wallet te muestre sus palabras, sin nadie mirando.

```
Fecha: ____ / ____ / ________        Copia ____ de ____

 1. ______________________________

 2. ______________________________

 3. ______________________________

 4. ______________________________

 5. ______________________________

 6. ______________________________

 7. ______________________________

 8. ______________________________

 9. ______________________________

10. ______________________________

11. ______________________________

12. ______________________________
```

- Letra clara, de imprenta. Cada palabra entera.
- En orden, la 1 en el 1, la 2 en el 2…
- Sin foto, sin captura y sin nube.
- Guárdala donde solo tú sabes, lejos del teléfono y en un sitio seco.
- Compruébala recuperando con la wallet vacía antes de recibir.
