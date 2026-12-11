# Plan de estudio de Bitcoin Fácil

> **Borrador.** El curso se está rediseñando como un **juego con historia**: *Despierta*. Este documento recoge el temario y lo que se aprende en cada capítulo. La historia, el estilo y las mecánicas están en [game-design.md](game-design.md). Pendiente de revisar por el equipo.

## Para quién es

Personas sin conocimientos previos de Bitcoin, en Cuba o en cualquier lugar con poca conectividad, apagones o bancos que no funcionan para ellas.

## Cómo funciona

- **Es un juego con historia.** El jugador "despierta" poco a poco del dinero que se derrite y va descubriendo Bitcoin. Elige su nombre y cómo quiere que el juego se refiera a él o a ella (*chico*, *chica* o *prefiero no decirlo*).
- **Se juega desde el teléfono**, con una app (APK) que se puede pasar por Zapya, Telegram o USB. También habrá una versión web. La historia ocurre dentro de un teléfono ficticio con interfaz realista, y las escenas del mundo real se cuentan con viñetas de cómic.
- **Funciona sin internet.** Todo el curso se puede completar sin conexión, también durante un apagón.
- **Hay 10 capítulos:** un prólogo, 8 capítulos y la graduación.
- **Se practica con apps de Bitcoin dentro del juego** que siguen los mismos pasos que las reales: wallet, hardware wallet, Cashu y Mostro.
- **Modo Simulador real, opcional.** Con conexión o en un taller presencial, esas apps se conectan a una red **regtest**, y también se puede practicar con apps reales como LNbits, LaChispa, Cashu y Mostro. Es Bitcoin de verdad con monedas que no valen nada: nadie arriesga dinero real.
- **No se usan sats reales.** Todo el curso, graduación incluida, ocurre en el Simulador.
- **Minijuegos y retos** en cada capítulo, con dificultad creciente.
- **Comprobación dentro de cada capítulo:** no hay prueba inicial ni final; lo aprendido se comprueba con las preguntas de la historia y los minijuegos.

## Capítulos

| # | Capítulo | Contenido | Minijuegos y retos |
|---|---|---|---|
| 0 | **Despierta** | Prólogo: algo falla en el sistema. El cajero no tiene dinero, la app TuZona está caída y el salario pierde valor mes a mes, con datos reales. Sin prueba inicial (quitada el 10 de diciembre de 2026) | Decidir si se sigue la luz naranja; si no, pasan tres meses y todo está más caro |
| 1 | **Lo que no alcanza** | Historia y funciones del dinero. Inflación del peso cubano. Por qué hace falta un dinero mejor | Trueque y "la imprenta" que dispara los precios. Recibir los primeros sats en el Simulador |
| 2 | **El libro de todos** | Cómo funciona Bitcoin: cadena de bloques, minería, nodos, límite de 21 millones, halving | "El libro de todos": un registro compartido y un intento de doble gasto. Minar con dados. Ver tu transacción en un bloque |
| 3 | **El poder de las palabras** | Clave privada, semilla y dirección. Autocustodia en el móvil. Nunca compartir la semilla. Comprobar en la web oficial, llegando por tu camino | Crear una semilla. Un personaje te pide "solo la palabra 3". Comprobar en la web de Naranjita lo que te dijo (primer uso del navegador Balsa). Recuperar la wallet tras "perder el móvil" |
| 4 | **Rayo** | Lightning: abrir un canal, liquidez para mandar y para recibir (cubos de agua), rutas, pagos divididos (MPP), facturas, recibir remesas. Custodia frente a autocustodia | Abrir un canal propio en Naranjita, una factura que no cabe y un pago que hace hueco. "La caja" (dos llaves), "Dos cubos" (canales) y "La ruta" con tubos: niveles 1, 2, "recibir" y "dividido" (MPP, sin comisiones de ruta). Más adelante: minijuego permanente con elegir ruta, comisiones, nodo caído y rebalanceo, y retos con LaChispa en el Modo Simulador real |
| 5 | **Apagón** | Cashu y ElCaju: mints, ecash, firmas ciegas, pagos sin conexión, vales de papel con QR. Riesgo de confiar en la mint. Exchanges de custodia, monedas estables y monedas inventadas que prometen subir (en el manual) | "El sobre" (firmas ciegas). Pagar y recibir sin conexión en Marañón. Canjear un vale. Giro: Rolando no puede sacar de Happy Pay |
| 6 | **Timbiriche** ⭐ | P2P sin KYC con **Mostrón** (el Mostro del juego): cómo comprar y vender, cómo funciona la garantía, reputación, disputas y clave del chat. **Dirección Lightning:** crear la tuya en Naranjita y recibir con ella (Tía Carmen repone). Tasa USD/CUP: en el juego, elTope con valores fijos; en la vida real, Mostro toma la tasa de Yadio (que la saca de elTOQUE) y elTOQUE también puede ir directo. El caso lnp2pbot | Comprar y vender en Mostrón contra contrapartes simuladas (y en Mostro real en los talleres). Jefe final: una disputa (compartir la clave del chat con el árbitro y aportar pruebas) |
| 7 | **Anzuelo** | Estafas, phishing, APKs falsas, privacidad y seguridad operativa. Leer una dirección Lightning antes de fiarse (lo de después de la @ es el servidor; el nombre lo elige cualquiera) | Los Agentes, estafadores, intentan engañarte por chat. Son personajes inventados: sin etiqueta en pantalla, con datos que no existen fuera del juego (números `00`, tarjetas `0000`, enlaces y direcciones en `.kvola`, una terminación inventada); el jugador los marca con un anzuelo y el manual los presenta. Comprobar si un APK es auténtico |
| 8 | **Fortaleza** | Transacciones on-chain, mempool, confirmaciones y comisiones. Hardware wallets: **la cajita**, una placa de unos 10 dólares con un programa libre, con PIN o sin guardar, y la contraseña extra. En el manual, proyectos libres reales para hacerla uno mismo y las de tienda. Respaldos en metal | "La cajita" (crear la wallet), "La chapa" (estampar las palabras), "La firma" (firmar en la cajita), "La subasta de la mempool" y "Dos botones" (la cajita sin guardar) |
| 9 | **Faro** (en rediseño, ver [spec 09](../specs/09-the-lighthouse.md)) | Graduación, sin prueba final (decisión de la persona, 10 de diciembre de 2026: la comprobación son las preguntas de Faro, o de quien guíe, dentro de cada capítulo). **Propuesta de la spec 09, sin aprobar:** antes de emigrar, ordenar lo que tienes con todo lo aprendido (los pesos, a sats; las fichas, a Lightning; lo grande, a la cajita; en el teléfono, lo del día); la estafa del cebo (una semilla que te dan nunca es tuya); comprobar la copia y aprenderse las palabras; la contraseña de señuelo y la vida primero; viajar con la cajita vacía y las palabras en la cabeza (la chapa se queda, escondida), pasar sin llamar la atención y recuperarla al llegar, de memoria, con la contraseña extra. Cómo dar el paso a una wallet de verdad | **Propuesta de la spec 09, sin aprobar:** "La maleta", "La chapa entera" (con "De memoria"), "Las palabras viajan" y una ronda del anzuelo (el cebo). Sustituiría a la versión anterior: juntar las 12 palabras, abrir la wallet del premio y moverlo a una wallet propia, porque esa semilla ya está comprometida |

⭐ Capítulo prioritario.

## Qué aprenderás en cada capítulo

0. Reconocer cómo pierde valor tu dinero y por qué depender de un solo banco o una sola app es un riesgo.
1. Explicar para qué sirve el dinero y qué es la inflación, y recibir tus primeros sats.
2. Explicar qué es la cadena de bloques, qué hacen los mineros y por qué solo habrá 21 millones de bitcoin.
3. Crear una wallet de autocustodia, guardar la semilla de forma segura y recuperarla. Comprobar lo que te dicen en la web oficial de una app, llegando a ella por tu camino (la tienda, la propia app o una dirección que guardaste tú), nunca por un enlace que te pasen.
4. Pagar y recibir por Lightning, y entender por qué un pago encuentra o no encuentra ruta.
5. Pagar sin internet con Cashu, y saber qué riesgos tiene dejarle tu dinero a otro: una mint o una plataforma de cambio.
6. Comprar y vender bitcoin entre personas con Mostro, sin KYC, y saber qué hacer si hay una disputa.
7. Detectar estafas comunes y proteger tu privacidad.
8. Enviar una transacción on-chain, elegir la comisión mirando la cola y acelerar un pago atascado; usar una hardware wallet (también una hecha a mano, con PIN o sin guardar), guardar la semilla en metal y protegerla con una contraseña extra.
9. Mover fondos de una semilla comprometida y prepararte para usar Bitcoin de verdad. **Propuesta de la spec 09, sin aprobar:** llevarte tu dinero contigo sin pedir permiso, con todo lo aprendido y con las palabras en la cabeza; saber que una semilla que te dan nunca es tuya; saber usar una contraseña de señuelo, con la vida primero, y prepararte para usar Bitcoin de verdad.

## Cursos especializados

Se basan en los mismos materiales y son para quienes ya terminaron Bitcoin Fácil.

1. **Bitcoin para negocios:** BTCPay, TPoS, tarjetas NFC, cómo aparecer en BTC Map y contabilidad básica en sats.
2. **P2P avanzado y Mostro:** operar como vendedor, resolver disputas con Bosstro y montar un mercado propio con Mostromancer.
3. **Constructores:** cómo contribuir a herramientas abiertas (LaChispa, ElCaju, Mostro), partiendo del curso "C++ desde cero". Hay que revisar este punto, porque Mostro está escrito en Rust.

## Materiales por capítulo (por hacer)

Cada capítulo tendrá:

- Guion: escenas de cómic, pantallas del teléfono y diálogos en tres variantes de género
- Minijuegos y retos en el Simulador
- Manual del alumno en PDF, para leer sin internet
- Guía para el instructor, para los talleres presenciales
- Preguntas de evaluación

## Pendiente de definir

- **Duración:** cuántos días o semanas lleva el juego y si los capítulos se desbloquean por tiempo o por progreso.
- **Modalidad:** si el juego se juega solo o también hay talleres presenciales y grupos por Telegram.
- **Requisito para graduarse:** completar los capítulos. Ya no hay prueba final (decisión de la persona, 10 de diciembre de 2026): lo aprendido se comprueba con las preguntas de Faro, o de quien guíe, dentro de cada capítulo.
- **Apps reales para el Modo Simulador real:** qué apps pueden conectarse a regtest. LaChispa, ElCaju, Mostro móvil y Kmbalache están por comprobar. No es necesario para el curso sin conexión.
