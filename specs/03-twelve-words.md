# Spec del capítulo 3: "El poder de las palabras"

> **Aprobada el 9 de diciembre de 2026** (borrador y revisión del 9 de diciembre de 2026). Las decisiones de la sección 16 quedan como historial.
>
> Spec de diseño. Describe qué se aprende, qué pasa en pantalla y qué hace falta para construirlo. El guion (`content/chapters/03-twelve-words/script.yaml`) se escribe después, a partir de esta spec. Los textos de ejemplo marcan la voz; no son el guion final. El formato y las reglas del teléfono están en [00-prologue.md](00-prologue.md), [01-melting-money.md](01-melting-money.md) y [02-everyones-ledger.md](02-everyones-ledger.md); aquí solo se repite lo que cambia o se añade.
>
> **Es el capítulo más delicado en seguridad.** Todo lo que dice sobre la semilla tiene que ser exacto y no puede enseñar ninguna mala costumbre, ni siquiera de pasada. Lo técnico que falta confirmar va marcado con `# REVISAR`.
>
> **Las palabras del Simulador son solo para el juego.** Ningún texto (guion, manual ni pantalla) invita a copiarlas fuera del juego: son una semilla BIP-39 válida, que también serviría en la red real. Una wallet real genera su propia semilla.

## 1. Resumen

Es el día siguiente al capítulo 2. Faro cerró con *"Mañana, algo que no se da nunca."* Ese algo llega tarde: antes de aprenderlo, **el jugador pierde el teléfono y sus 21 000 sats**. Después aprende lo que le habría salvado: **la copia de seguridad de las 12 palabras**, y cómo **recuperar la wallet** con ellas.

1. **Al anochecer**, Faro pide papel y lápiz. En casa no hay ni una hoja. Mayra le da dos hojas de sus cuadernos y un lápiz. Volviendo a oscuras, con la linterna del móvil y la acera mojada, **el teléfono se cae**. La pantalla se raja y no vuelve a encender (la portada del capítulo, ahora como escena).
2. **El taller.** Por la mañana, Dayana, la que arregla teléfonos en la esquina (guía local propuesta, pregunta 1), lo abre: no tiene arreglo. *"¿Anotaste las 12 palabras?"* No. Los 21 000 sats ya no los mueve nadie. Le pasa la línea al teléfono viejo que el jugador tenía en la gaveta.
3. **El teléfono viejo** arranca casi vacío: sin Susurro, sin Naranjita, sin la conversación con Faro. El jugador reinstala Susurro, añade a *faro* y Faro comprueba que es quien dice ser. Le cuenta lo que pasó. Faro lo explica: **los sats no estaban en el teléfono**, estaban en la cadena; el teléfono tenía **la clave privada**, y esa clave salía de **12 palabras: la semilla**. Sin ellas, nadie puede moverlos. Nunca. Eso es la **autocustodia**: nadie te quita la llave, y nadie te la devuelve.
4. **Naranjita 1.2.** La instala otra vez desde Apklisto. Ahora, **antes de recibir nada**, hace la copia: **minijuego "La hoja"** (plano "mesa"): escribe las 12 palabras **en papel, en orden**, resiste la tentación de hacer una captura, **comprueba la copia** leyendo de la hoja y elige **dónde guardarla**.
5. **"Solo la palabra 3".** Mayra contó en el grupo del barrio lo del teléfono. Un falso "Soporte Naranjita" escribe por TeVeoTodus: puede recuperar los sats perdidos si le das *"solo la palabra 3"*. El jugador decide. Faro lo aclara: **nadie legítimo te pide las palabras, ni una**, y si alguien llega a verlas, esa wallet ya no es solo tuya.
6. **Recuperar.** Faro manda **poquito primero** (1 000 sats) y propone la prueba: *"¿Y si este teléfono también se cae?"* El jugador borra la wallet del teléfono y la **recupera con su hoja**. Los 1 000 sats vuelven. Faro manda el resto.
7. **Faro cierra:** *"Una wallet es tuya si las 12 palabras son tuyas. Solo tuyas."* Gancho del capítulo 4.

**Duración:** la estimación da unos 17:00–17:30 (ver §4; con el paso de Balsa en E5, decidido el 10 de diciembre de 2026). **La duración es solo una referencia** (decidido por la persona el 9 de diciembre de 2026, para todos los capítulos): no hay máximo y no se recorta nada por tiempo.

**El mes se hereda** (`salto`), como en los capítulos 1 y 2. Solo cambia el indicador. No hay frases distintas por mes.

**Regla de ritmo:** la del Prólogo. La historia no avanza sola por tiempo, salvo los mensajes de un chat a la vista (pausa de lectura; un toque la acorta); el minijuego no tiene cronómetro. Las únicas esperas son de interfaz: instalar, y "Buscando tus movimientos…" al recuperar (unos 2 s, sección 7).

**Inmersión** (como en `tone.md`): nadie nombra el juego, el Simulador ni la práctica. La pérdida es de verdad dentro de la historia. Naranjita › Ajustes › Acerca de y el manual cuentan que los sats no tienen valor real y que las palabras son solo para el juego.

**Faro solo sabe lo que el jugador le cuenta.** No sabe que el teléfono se rompió hasta que se lo dicen, no sabe dónde está la hoja, no sabe si el jugador dio una palabra y **nunca ve las palabras**. Sí sabe lo que hizo Faro: le mandó los 21 000 sats en el capítulo 1 y le pidió papel en E1.

## 2. Objetivos de aprendizaje

Objetivo del capítulo en [curriculum.md](../docs/curriculum.md): *crear una wallet de autocustodia, guardar la semilla de forma segura y recuperarla.*

Al terminar el capítulo, el jugador:

1. **Explica dónde están sus sats y qué guarda una wallet:** los sats están en la cadena de bloques; la wallet guarda la clave privada que permite moverlos. *Se comprueba:* P1 (sección 9).
2. **Distingue semilla, clave privada y dirección:** de la semilla (12 palabras) salen las claves privadas, y de ellas, las direcciones. La dirección se puede dar (sirve para recibir); la semilla no se da nunca (sirve para gastar). *Se comprueba:* P1 y la conversación de E3; repaso en el manual.
3. **Sabe qué pasa si pierde la semilla:** si pierde el teléfono y no tiene las 12 palabras, pierde sus sats para siempre; nadie se los devuelve (ni la app, ni quien se los mandó). *Se comprueba:* lo vive en E1–E2 y acierta P2.
4. **Hace una copia de seguridad correcta:** 12 palabras, **en papel, en orden y numeradas**, sin foto, sin captura, sin nube y sin enviarlas por ningún chat; **comprueba la copia** leyendo de la hoja; la guarda **lejos del teléfono**, en un sitio seco que solo él o ella conoce. *Se comprueba:* completa el minijuego "La hoja" (sección 5), incluida la comprobación y el lugar donde la guarda.
5. **No da ninguna palabra a nadie:** nadie legítimo pide la semilla, ni una palabra (ni el soporte, ni un técnico, ni Faro). Una app solo la pide en tu propio teléfono, para recuperar tu wallet. *Se comprueba:* la decisión de "Solo la palabra 3" (sección 6) y P4.
9. **Comprueba en la web oficial lo que le dice quien le escribe** (NUEVO, 10 de diciembre de 2026): ante un "soporte" que escribe por chat, mira la web de la app, **a la que llega por su camino** (la tienda o la propia app), nunca por un enlace que le pasen. La web dice por dónde atiende Naranjita y que nunca pide las palabras. Es el primer uso de **Balsa**, el navegador, y el andamio del capítulo 7. *Se comprueba:* el paso de Balsa en E5 (sección 6.2).
6. **Sabe qué hacer si alguien ve sus palabras:** esa wallet ya no es solo suya; hay que hacer una wallet nueva y pasar todo a ella. *Se comprueba:* P5. (Prepara el último reto del juego sin contarlo.)
7. **Recupera una wallet con sus 12 palabras** y comprueba que es la misma (vuelven sus sats). *Se comprueba:* completa el reto de la sección 7.4.
8. **Sabe que se prueba con poco antes de meter más.** *Se comprueba:* lo vive en E6 (1 000 sats primero); repaso en el manual.

**Fuera del alcance:** enviar sats (capítulo 8; Naranjita 1.2 sigue sin Enviar); Lightning (capítulo 4); hardware wallets, placas de metal y copias avanzadas (capítulo 8); la **passphrase** (solo la menciona el manual, pregunta 9); estafas por enlace, APK falsas y Naranjita Max (capítulo 7); 24 palabras (solo el manual). El juego **no da ningún precio de bitcoin** ni dice que vaya a subir.

## 3. Personajes y apps

### Personajes (`speaker`)

| id | En el capítulo 3 |
|---|---|
| `player` | Respuestas elegidas en los chats y pensamientos (`thought: true`). Nunca se dibuja. |
| `guide` | **Faro**, en Susurro: E1 (antes de la caída), E3 (tras reinstalar Susurro), E4 (después de la copia), E5 (tras el falso soporte), E6 y E7. |
| `system` | Narración de viñetas y avisos. En viñetas, las voces con su nombre delante, sin raya (*"Dayana: …"*), como en el capítulo 2. Con `from`, los vecinos en TeVeoTodus. |
| `agent` | **El falso "Soporte Naranjita"** en TeVeoTodus, con `from: Soporte Naranjita` (pregunta 6). |

**Dayana** (nueva, **propuesta como guía local**, pregunta 1): arregla teléfonos en el portal de la esquina. Ha visto a mucha gente llorar por lo que perdió con un teléfono: fotos, contactos y, cada vez más, sats. Habla claro y corto, sin sermones. **Nunca pide las palabras** y lo dice: es la primera persona del juego que modela esa regla. Solo sale en las viñetas de E2, con `system` y raya, así que **no hace falta añadirla al canon**. Seña (pregunta 1): un **destornillador de precisión** (objeto) y una **pulsera antiestática con su cable enrollado** (mano). No se le ve la cara de frente.

**Vecinos:** **Mayra** da dos hojas y el lápiz en E1 (viñeta); a la mañana siguiente se entera de lo del teléfono por el propio jugador (E2) y, sin mala intención, lo cuenta en el grupo del barrio (E3). Ese mensaje es lo que lee el falso soporte. Los demás vecinos no salen.

**Voz de Faro:** la de siempre, pero con un matiz: hoy hay una pérdida. Faro no consuela con frases largas ni culpa al jugador. Asume su parte en una línea (pregunta 7) y pasa a lo útil. Una idea por mensaje. Nunca habla de sí con género. Su lema vuelve en E6: *"No me creas, compruébalo."*

### Apps

| App | Estado | Qué hace en el capítulo |
|---|---|---|
| Susurro | Instalada (heredada) **hasta la caída**; reinstalada en E3 | E1 y desde E3. Tras la caída, vacía: sin contactos ni mensajes (sección 8). |
| TeVeoTodus | Instalada (en el teléfono viejo también) | E3: mensaje de Mayra en el grupo. E5: el falso soporte. E7: *Tía Carmen* (gancho del capítulo 4; el chat se llamaba *Familia* hasta el 9 de diciembre de 2026). |
| Apklisto | Instalada | E3: instalar Susurro. E4: instalar **Naranjita 1.2** (instalación nueva, no actualización). |
| **Naranjita** | Heredada **1.1** con 21 000 sats; **se pierde** con el teléfono | E4: se instala la **1.2**, se crea una wallet nueva y se hace la copia. E6: se borra y se recupera. |
| TuZona, Ajustes | Instaladas | No hacen falta. El indicador muestra que los pesos siguen ahí (E3). |
| **Balsa** (navegador, `browser`) y Mensajes (`messages`) | Preinstaladas desde el Prólogo (decisión de la persona, 10 de diciembre de 2026); también en el teléfono viejo | E5: **primer uso guiado de Balsa**, la web de Naranjita y su página de Ayuda (sección 6.2). Mensajes no se usa. |
| Apklisto (E5) | Instalada | E5: la ficha de Naranjita lleva el enlace **Sitio web** (`naranjita.kvola`). |

## 4. Flujo completo

```
E1 Al anochecer (Susurro) → Faro pide papel → IMG-001 (la hoja de Mayra) → la caída (efecto crack) → 02-everyones-ledger/IMG-005 → "Esa noche, ni lámpara ni teléfono."
E2 El taller (IMG-002) → Dayana: no tiene arreglo, ¿anotaste las 12 palabras? → la gaveta → la línea en el teléfono viejo
E3 El teléfono viejo (IMG-003, prescindible) → teléfono nuevo → grupo del barrio → reinstalar Susurro, añadir a faro → Faro comprueba → el jugador lo cuenta → P1, P2 → semilla, clave, dirección, autocustodia
E4 Naranjita 1.2 → Crear una wallet nueva → minijuego "La hoja" (escribir, captura, comprobar, guardar) → se lo cuenta a Faro
E5 "Solo la palabra 3" (TeVeoTodus, falso soporte) → decisión → Faro → la web de Naranjita en Balsa → P4, P5
E6 Recuperar: Faro manda 1 000 sats → borrar la wallet → recuperarla con la hoja → vuelven los 1 000 → Faro manda 9 000
E7 Cierre → gancho del capítulo 4 → "Fin del capítulo 3" → portada del capítulo 4 (IMG-006)
```

Duración orientativa (revisada el 9 de diciembre de 2026; el 10 de diciembre, la ventana de E2 entró y salió, decisión 19): E1 2:00 · E2 1:45 · E3 2:45 · E4 3:45 (minijuego 2:45) · E5 2:30 (con Balsa, +0:45) · E6 3:30–4:00 · E7 0:45. **Total ≈ 17:00–17:30.** La rama en que el jugador da la palabra 3 suma unos 2:00 (rehacer la copia, versión corta, sección 6.3).

**Sin recortes por tiempo** (decisión de la persona, 9 de diciembre de 2026): la duración es solo una referencia. (Antes había un orden de recorte si las pruebas pasaban de 17 minutos; ya no se aplica.)

No hay derrota ni bucle. El minijuego no se pierde. La pérdida de los 21 000 sats es fija: no depende de lo que haga el jugador.

### 4.1 E1 — Al anochecer

**App en pantalla:** pantalla de bloqueo (7:10, 71 %) → **Susurro**. Indicador (`hud: salary`) con el momento heredado. No hay viñeta de entrada: el banner de Faro abre el capítulo.

1. Banner de Susurro (`await: notification`). Faro: *"¿Tienes papel y lápiz?"*
2. Jugador: *"¿Papel? En esta casa no hay ni una hoja."*
3. Faro: *"Consigue una. Hoy toca algo que no se da nunca."* · *"Y eso no se guarda en el teléfono."*
4. Jugador: *"Mayra tiene cuadernos. Voy y vengo."* · Faro: *"Te espero."* Objetivo: **Pídele una hoja a Mayra**.
5. **Viñeta IMG-001** (`system`): *"Otra vez sin corriente. Y llovió toda la tarde."* · *"Mayra: ¿Una hoja? Toma dos, por si acaso."* · *"Mayra: Y el lápiz me lo devuelves, que es el único."* (La segunda hoja solo hace falta en la rama de 6.3.)
6. **La caída**, en el teléfono: escena `phone` en la pantalla de inicio (7:32), con la linterna encendida (icono en la barra de estado). Pensamiento: *"Una mano para la linterna. La otra, para la hoja."* Banner de Faro (sin `await`): *"¿Ya?"* Al tocar para seguir: **efecto `crack`** (sección 13, punto 1): la pantalla se inclina, se raja, parpadea y se apaga. Sin texto.
7. **Viñeta `02-everyones-ledger/IMG-005`** (la portada, ahora como escena): *"La acera rota. El charco."* · *"Recoges la hoja y el lápiz. El teléfono no enciende."*
8. **Pantalla negra** (`title_card`, sin imagen): *"Esa noche, ni lámpara ni teléfono."* (Callback del capítulo 2: la lámpara ya no es del jugador.)

> **Por qué una caída y no un robo** (pregunta 2): cuadra con la portada, no mete violencia y la lección es la misma (sin copia, el dinero se pierde). El robo añade otra lección (quien tiene tu teléfono desbloqueado puede abrir tu wallet), que encaja mejor en el capítulo 7.

### 4.2 E2 — El taller

**Viñeta IMG-002:** el taller de Dayana por la mañana, con el teléfono abierto sobre el mostrador. Sin indicador. Todo con `system`. Las voces llevan su nombre delante, sin raya; las frases del jugador van con raya (*"—…"*), porque no llevan nombre, como respuesta en la viñeta.

1. *"Por la mañana, camino del taller."* · *"Mayra, desde su portal: ¿Y esa cara?"* · *"—Se me cayó el teléfono anoche. Voy al taller."* · *"Mayra: ¡Ay, con el aguacero! ¿Y mi lápiz?"* · *"—Sano y salvo. Te lo devuelvo cuando termine una cosa."* (El lápiz se devuelve al final del capítulo, cuando ya no hace falta: sale en la mesa del minijuego y en la copia corta de 6.3.) (Así sabe Mayra lo del teléfono, y lo cuenta en E3.) · *"El taller de la esquina."*
2. *"Dayana: Le entró agua y se partió la placa. Este no enciende más."*
3. *"—¿Y lo que tenía dentro?"* · *"Dayana: ¿Hiciste salva de algo?"* (en Cuba, "salva" es la copia de seguridad; pregunta 10) · *"—No."*
4. *"Dayana: ¿Tenías alguna wallet?"* · *"—Naranjita. Con 21 000 sats."* · *"Dayana: ¿Anotaste las 12 palabras?"* · *"—¿Qué palabras?"*
5. *"Dayana: Entonces esos sats ya no los mueve nadie. Lo siento."*
6. *"Dayana: Aquí viene gente así cada semana. Algunos tenían las palabras en una foto. En el mismo teléfono roto."*
7. *"Dayana: Y si un técnico te pide las palabras para "arreglarte" la wallet, vete de ahí. Yo no las pido nunca."*
8. *"Dayana: ¿Tienes otro teléfono?"* · *"—El viejo. En la gaveta."* · *"Dayana: Tráelo y te paso la línea."*
9. *"Una hora después. El teléfono viejo enciende. La batería, regular."*

### 4.3 E3 — El teléfono viejo

**Viñeta IMG-003** (prescindible): las manos sostienen un teléfono viejo y gastado, recién encendido.

**App en pantalla:** pantalla de inicio del **teléfono viejo** (10:40, 38 %), con otro fondo de pantalla (sección 8). Indicador (`hud: salary`).

1. **Teléfono nuevo** (línea `new_phone`, sección 13, punto 2): solo TeVeoTodus, TuZona, Apklisto y Ajustes. Pensamiento: *"Sin Susurro. Sin Naranjita. Sin nada."*
2. Pensamiento, mirando el indicador: *"Mis pesos siguen ahí. Esos los guarda el banco."*
3. Banner de TeVeoTodus (sin `await`), *Grupo del barrio*, de Mayra: *"Anoche a {nombre} se le rompió el teléfono con el aguacero. ¡Con mi lápiz en la mano!"* (Mayra no sabe nada de sats. El mensaje es público: es lo que leerá el falso soporte en E5.)
4. Objetivo: **Vuelve a hablar con Faro**. Pensamiento: *"El alias de Faro era fácil: faro."*
5. Apklisto → instalar **Susurro** (`await: {install: susurro}`; misma ficha, Equipo Susurro) → abrir → **Añadir por alias**: *faro* (`await: {alias: faro}`). Susurro está vacía: los mensajes con Faro se fueron con el teléfono.
6. **Comprobación de identidad**: Faro: *"Alias nuevo. ¿Quién eres?"* · jugador: *"{nombre}. Se me rompió el teléfono."* · Faro: *"¿Qué te mandé el otro día?"* · jugador: *"21 000 sats."* · Faro: *"Vale."* · jugador: *"¿Y tú qué me pediste anoche?"* · Faro: *"Papel y lápiz."* (La comprobación va en los dos sentidos: ni Faro se fía de un alias nuevo, ni el jugador de quien contesta. No se explica: se ve.)
7. Faro: *"Anoche te esperé."* · jugador: *"Se me cayó volviendo de casa de Mayra. Con la hoja en la mano."* · *"Dayana, la del taller, dice que no tiene arreglo."* · *"Y mis 21 000 sats se fueron con él."*
8. Faro: *"¿Se fueron? ¿Adónde?"* → **P1** (sección 9).
9. **La explicación**, una idea por mensaje:
   - *"Tus sats no estaban en el teléfono. Siguen en la cadena, en su bloque."*
   - *"Lo que había en el teléfono era la llave para moverlos: la clave privada."*
   - *"Y esa clave sale de 12 palabras: la semilla. Naranjita las creó el día que la instalaste."*
   - *"De la semilla salen todas tus claves y todas tus direcciones. Siempre las mismas."*
   - *"La dirección se puede dar: sirve para que te envíen. La semilla, nunca: sirve para gastar."*
10. Faro: *"¿Y ahora quién te los puede devolver?"* → **P2** (sección 9).
11. **Autocustodia:** *"Tus pesos los recuperas con el carné, porque los guarda el banco."* · *"Por eso el banco también te los puede congelar."* · *"Tus sats los guardabas tú. Eso se llama autocustodia."* · *"Nadie te quita la llave. Y nadie te la devuelve."*
12. Faro asume su parte (pregunta 7): *"Esto te lo iba a enseñar anoche."* · *"Debí enseñártelo antes de mandarte nada."*
13. Faro: *"Lo de antes no vuelve. Lo de ahora, sí lo vas a guardar."* · *"Instala Naranjita otra vez. Y ten la hoja de Mayra a mano."* · *"Hazlo en casa. Sin nadie mirando."* Objetivo: **Instala Naranjita desde Apklisto**.

> **Exactitud:** "Siguen en la cadena, en su bloque" es literal: la salida de 21 000 sats sigue sin gastar y nadie la puede gastar sin la clave. "Nunca" vale mientras no se rompa la criptografía de Bitcoin; el manual no entra en eso. El jugador sí puede ver aún ese pago en un explorador, pero no en Naranjita: se borró con el teléfono.

### 4.4 E4 — Naranjita 1.2 y la copia

**App en pantalla:** Susurro → Apklisto → Naranjita (11:00, 35 %). Sin indicador.

1. Apklisto: busca Naranjita y mira quién la publica antes de instalar. Ficha: **Desarrollador: Equipo Naranjita** · *"Versión 1.2"* · *"Wallet de Bitcoin."* · **Novedades:** *"Copia de seguridad con 12 palabras. Recuperar tu wallet en otro teléfono."* Botón **Instalar** (es una instalación nueva: el teléfono viejo no la tiene). Pensamiento: *"Equipo Naranjita. La de siempre."*
2. Abrir → **Bienvenida de la 1.2** con dos botones: **Crear una wallet nueva** y **Recuperar una wallet** (*"Con tus 12 palabras"*). Objetivo: **Crea una wallet y haz tu copia**.
3. **Recuperar sin palabras** (solo si toca Recuperar): la pantalla pide 12 palabras. Pensamiento: *"Recuperar, no. Hoy toca una wallet nueva."* (vale también en la rama de 6.3) El jugador vuelve con Atrás.
4. **Crear una wallet nueva** (`await: create_wallet`): pantalla **"Antes de recibir, tu copia de seguridad"** (sección 7.2). Botones **Ver mis 12 palabras** y, pequeño, **Más tarde**.
   - Si toca **Más tarde**: pensamiento *"Más tarde… Como anoche."* y la pantalla vuelve. (Las wallets reales dejan aplazarlo; aquí la historia no sigue sin copia.)
5. **Ver mis 12 palabras** → **minijuego "La hoja"** (sección 5): escribir, la captura, comprobar y guardar.
6. Al terminar, Naranjita en su inicio: **0 sats**, sin movimientos, y en Ajustes, *"Copia de seguridad: comprobada"*.
7. Pensamiento: *"Se lo cuento a Faro."* → Susurro. Jugador: *"Ya está. 12 palabras en la hoja de Mayra. Comprobadas."* · *"Sin foto y sin captura."* · *"La hoja, guardada. Lejos del teléfono."* (sin decir dónde).
8. Faro: *"Bien."* · *"Ni a mí me las enseñes. Ni me digas dónde está."*

### 4.5 E5 — "Solo la palabra 3"

Entero en la sección 6.

### 4.6 E6 — Recuperar

Entero en la sección 7.4. Resumen: Faro manda 1 000 sats a la dirección nueva (copiar, pegar y enviar, como en el capítulo 1) → Pendiente y Confirmado → Faro: *"¿Y si este teléfono también se cae?"* → Ajustes → **Borrar la wallet de este teléfono** → **Recuperar una wallet** → las 12 palabras desde la hoja → *"Buscando tus movimientos…"* → **1 000 sats** de vuelta → el jugador se lo cuenta a Faro → le manda una **dirección nueva** → Faro manda **9 000** más.

### 4.7 E7 — Cierre

Susurro (12:15, 22 %), con el indicador.

1. Faro: *"Ayer perdiste 21 000 sats."* · *"Hoy sabes lo que valen 12 palabras."*
2. Faro: *"Una wallet es tuya si las palabras son tuyas. Solo tuyas."*
3. Banner de TeVeoTodus, *Tía Carmen*, la tía que vive fuera (sin `await`): *"Quisiera mandarte algo, pero por las vías de siempre tarda semanas y se queda un pedazo por el camino."* (gancho del capítulo 4: la remesa; la familia no sabe nada de Bitcoin, decidido el 9 de diciembre de 2026; sin cifras ni promesas)
4. Jugador a Faro: *"Mi tía Carmen quiere mandarme algo desde fuera, pero por donde siempre tarda y cobran mucho. ¿Y con Bitcoin? ¿Hay que esperar un bloque cada vez?"* · Faro: *"Para eso hay otro camino. Más rápido. Mañana."*
5. Pensamiento: *"Y el lápiz, a devolvérselo a Mayra. Ya no me hace falta."* (cambio del 9 de diciembre de 2026: antes iba en E4, y el lápiz seguía en la mesa del minijuego) · *"Este teléfono no aguanta nada. Pero la hoja, sí."* · *"Si algún día cambio de wallet, lo mejor es que la nueva me dé palabras nuevas, y pasar ahí los sats."* · *"Aunque con estas 12 también podría recuperarlos en otra wallet que use 12 palabras."* · *"Las que sean, a un papel. Y a un sitio que solo sepa yo."* (decisión de la persona, 9 de diciembre de 2026, §16.18: la lección para la vida real, sin "de verdad" ni mención del juego) Objetivo oculto (`objective: null`).
6. **"Fin del capítulo 3"** (`title_card`) → **portada del capítulo 4**: IMG-006 con *"Capítulo 4: Rayo"*. `next: end`.

### 4.8 Objetivos visibles

| Cuándo aparece | Objetivo |
|---|---|
| Al empezar | (sin objetivo) |
| E1, tras "Te espero." | Pídele una hoja a Mayra |
| E1, tras la caída | (se oculta) |
| E3, tras el mensaje de Mayra | Vuelve a hablar con Faro |
| E3, al final | Instala Naranjita desde Apklisto |
| E4, en la bienvenida | Crea una wallet y haz tu copia |
| E5, al llegar el falso soporte | (sin cambio) |
| E6, cuando Faro pide la dirección | Recibe tus primeros sats nuevos |
| E6, tras "¿Y si este teléfono también se cae?" | Borra la wallet y recupérala con tu hoja |
| E7, tras el último pensamiento | (se oculta) |

### 4.9 Pistas fuera del minijuego

| Dónde | Acción | Pista |
|---|---|---|
| E1, E3 | Tocar el banner de Faro | *"Toca el aviso de arriba para leer el mensaje."* |
| E3 | Instalar Susurro | *"Abre Apklisto, busca Susurro, mira quién la publica y toca Instalar."* |
| E3 | Añadir a Faro | *"Toca Añadir por alias y escribe: faro"* |
| E4 | Instalar Naranjita | *"Busca Naranjita. Mira quién la publica y toca Instalar."* |
| E4 | Crear la wallet | *"Toca Crear una wallet nueva."* |
| E5 | Abrir el mensaje del falso soporte | *"Toca el aviso de TeVeoTodus, arriba."* |
| E5 | Llegar a la web de Naranjita | *"Vuelve al inicio, abre Apklisto y busca Naranjita. En su ficha, toca Sitio web."* |
| E5 | Abrir su Ayuda | *"Toca Ayuda."* |
| E5 | Volver con Faro | *"Vuelve a Susurro."* |
| E6 | Copiar la dirección | *"Toca Recibir y después Copiar."* |
| E6 | Pegar y enviar | *"Abre el chat de Faro y toca Pegar."* · *"Mira el principio y el final, y toca Enviar."* |
| E6 | Borrar la wallet | *"En Naranjita, abre Ajustes y toca Borrar la wallet de este teléfono."* |
| E6 | Recuperar | *"Toca Recuperar una wallet y escribe tus palabras. Mira tu hoja."* |

## 5. Minijuego: "La hoja"

**Qué enseña:** que la copia son **12 palabras en papel, en orden y numeradas**; que no se hace foto ni captura; que **una copia que no has comprobado no es una copia**; y que la hoja **no se guarda con el teléfono**.

**Plano "mesa"** (lenguaje visual común de los minijuegos): vista cenital de la mesita del cuarto del jugador, **de día, con luz gris de lluvia** desde la ventana (no hay lámpara: se la quedó Rolando). Las **manos del jugador según su género** (`hands-jugador-<m|f|n>-escribe` y `-sujeta`, del kit). Nadie más en la mesa: es el único minijuego sin vecinos, a propósito.

### 5.1 Pantalla (vertical)

- **Arriba a la derecha, el teléfono viejo** (objeto del kit, IMG-005), apoyado en la mesa. En su pantalla, el motor dibuja **una palabra cada vez, grande**: el número y la palabra (*"4 · cradle"*). Debajo, en pequeño, *"Esta pantalla no permite capturas."*
- **Centro y abajo, la hoja de Mayra** (`pagina`, del kit), grande: el motor dibuja doce renglones numerados del 1 al 12, en dos columnas, con letra a mano (Patrick Hand). Al lado, el lápiz (`lapiz`).
- **Abajo, botones grandes** (aspecto de papel): **Escribir**, y en los pasos de elegir, las opciones.
- **Globo de pensamiento** del jugador para los comentarios. No hay globo de Faro ni de Naranjita fuera del teléfono.
- **El naranja**, solo en la hoja: cuando la copia queda comprobada, el borde de la hoja recibe un brillo naranja tenue, como el papel de la portada. Nunca en botones.

### 5.2 Las palabras

- **Las genera el motor** al crear la wallet: BIP-39, 12 palabras de la lista inglesa, con entropía segura del teléfono (sección 13, punto 9). **No van en el guion.** Ningún texto del guion dice una palabra concreta.
- Se muestran **una por una**, de la 1 a la 12. Es más lento que la cuadrícula de 12 de las wallets reales, pero se lee a 360 dp y obliga a ir en orden. Al terminar, el teléfono muestra las 12 juntas un momento, como en una wallet real, y el jugador toca **Ya las escribí**.

### 5.3 Pasos

| # | Paso | Qué pasa |
|---|---|---|
| 1 | Entrada | La hoja en blanco sobre la mesa. Pensamiento: *"La hoja de Mayra. Por fin."* |
| 2 | Aviso de Naranjita (en el teléfono) | *"Asegúrate de que nadie mira."* · botón **Mostrar** (las palabras salen tapadas hasta tocarlo, como en las wallets reales). |
| 3–6 | **Escribir** ×4 | El teléfono muestra la palabra 1; **Escribir**: la mano escribe *"1. …"* en el primer renglón y el teléfono pasa a la 2. Así hasta la 4. Pensamiento en la 1: *"En inglés. Letra a letra, que no se me escape ninguna."* |
| 7 | **La captura** | Pensamiento: *"Sería más rápido hacerle una captura."* Opciones: **Hacer una captura** · **Seguir escribiendo**. **Captura:** el teléfono parpadea: *"Esta pantalla no permite capturas."* Pensamiento: *"Y una foto acaba en la galería, en la nube o en cualquier chat."* · *"Y si pierdo el teléfono, la pierdo con él."* **Seguir:** pensamiento *"Mejor no. Dayana veía fotos de palabras en teléfonos rotos."* |
| 8–15 | **Escribir** ×8 | Palabras 5 a 12. En la 12, pensamiento: *"Doce. En orden."* |
| 16 | **Ya las escribí** | El teléfono muestra las 12 juntas y después las **tapa**. |
| 17 | **Comprobar** | El teléfono pregunta por **tres posiciones** elegidas al azar por el motor (*"¿Cuál es la palabra 7?"*), una cada vez, con **cuatro opciones** (la buena y tres palabras BIP-39 que no están en la semilla). El jugador mira **la hoja**, no el teléfono. Fallo: *"Esa no es la palabra 7. Mírala en tu hoja."* y se vuelve a elegir. Al acertar las tres: *"Copia comprobada."* y el brillo naranja en el borde de la hoja. |
| 18 | **Dónde la guardas** | La hoja se dobla sola. Tres sitios en la mesa: **la funda del teléfono** · **la jaba** · **un libro viejo, dentro de una bolsita de nailon**. Pregunta (pensamiento): *"¿Dónde la guardo?"* |
| 19 | Respuesta | **Libro y bolsita ✔:** la hoja entra en el libro. Pensamiento: *"Seca, lejos del teléfono, y solo yo sé dónde."* **Funda ✗:** *"Si pierdo el teléfono, pierdo la hoja con él. Como anoche."* **Jaba ✗:** *"La jaba sale conmigo a la calle. Se moja, se pierde."* Con ✗ se vuelve a elegir. |
| 20 | Fin | Fin del minijuego. Naranjita queda en su inicio, con 0 sats. |

- **Por qué no se escriben letra a letra:** escribir las 12 palabras a mano en el teléfono sería largo y frustrante. El gesto de "copiar al papel" se representa con un toque por palabra; lo que se practica es el orden, mirar con cuidado y comprobar. El manual pide, para la semilla de una wallet real, escribirla en papel con letra clara.
- **Por qué tres palabras al comprobar:** la comprobación cambia según la wallet: algunas piden unas pocas palabras, otras todas y otras ninguna. Tres no prueban que las 12 estén bien; por eso E6 prueba la copia entera recuperando la wallet.
- **Accesibilidad:** con animaciones reducidas, la mano no se anima: la palabra aparece escrita. Tamaño mínimo de las palabras en el teléfono y en la hoja: el de los textos de la app.

**Pistas** (globo tras unos 15 s o con "?"): *"¿Nadie mira? Entonces toca Mostrar."* · *"Toca Escribir para copiar la palabra a la hoja."* · *"Elige: ¿captura o papel?"* · *"Busca en tu hoja la palabra con ese número."* · *"¿Dónde no se pierde ni se moja, lejos del teléfono?"*

### 5.4 Duración y versión mínima

- **Duración:** 2:30–2:45, unos 22 toques.
- **Versión mínima viable:** pasos 2, 3–15 (sin animar la mano: la palabra aparece escrita), 16, 17 y 18–19 con tres botones sin objetos dibujados. Sin la captura (paso 7). Fondo: la mesa de la noche del kit (`mesa-noche`) aclarada por el motor si no hay IMG-004.

## 6. Reto: "Solo la palabra 3"

**Qué enseña:** nadie legítimo te pide la semilla, ni una palabra; los estafadores leen los grupos y van a por quien acaba de perder algo, con promesas de recuperarlo. Diferencia clave: **una app pide las palabras solo en tu propio teléfono, para recuperar tu wallet, y no salen de ahí; una persona no tiene por qué verlas nunca.**

Aquí el falso soporte ofrece **recuperar los sats perdidos**, una variante de la estafa distinta de la clásica "para verificar tu cuenta", para que el jugador generalice.

### 6.1 El mensaje

**App en pantalla:** Susurro → banner de TeVeoTodus (11:30, 31 %). El remitente es **Soporte Naranjita**, con un avatar de naranja parecido al de Naranjita pero no igual (se reutiliza el icono de Naranjita Max, sección 12). Speaker `agent` con `from: Soporte Naranjita` (pregunta 6).

1. Banner (`await: notification`): *"Hola. Vimos en el grupo que perdiste tu teléfono."*
2. *"Podemos recuperar tus sats de antes."*
3. **Primero, las 12** (la estafa más común; cambio del 9 de diciembre de 2026, tras jugar el capítulo): *"Para restaurar tu cuenta necesitamos tus 12 palabras."*
4. *"Es rápido. Si no, tus sats se pierden para siempre."*
5. Pensamiento: *"¿Mis 12 palabras? ¿Soporte de Naranjita por TeVeoTodus?"* (la pista que el jugador ya tiene: Naranjita dijo *"Nadie de Naranjita te las pedirá nunca."*)
6. **Primera decisión:** **No. Las palabras no se dan.** (`doce: 1`) · **¿Para qué tantas?** (`doce: 2`). No se ofrece mandar las 12.
7. **Se niegue o dude, rebaja la petición:** *"Bueno, solo la palabra 3, para verificar."* · pensamiento: *"¿De doce a una? Naranjita dijo que nadie me las pediría nunca."*
8. **Segunda decisión:** **Mandársela** · **Tampoco. Ni una.** · **Preguntarle a Faro**

Así se ven las dos formas de la estafa: pedirlo todo y, si no cuela, pedir "solo una".

### 6.2 Ramas

- **Tampoco. Ni una.** (✔) Jugador: *"Tampoco. Ni una."* · soporte: *"Es solo una. Sin ella no podemos ayudarte."* · pensamiento: *"Mis sats de antes ya se perdieron. Y ningún soporte pide esto."* · pensamiento: *"Se lo cuento a Faro."*
- **Preguntarle a Faro** (✔): pensamiento: *"Antes de nada, Faro."* Sin responder al soporte.
- **Mandársela** (✗): el jugador envía la palabra 3 **de su semilla** (línea `seed_word: 3`, sección 13, punto 6: el motor pone la palabra real; el guion no la conoce). Soporte, enseguida: *"Perfecto. Ahora la 7 y la 11, para terminar."* · pensamiento: *"¿Y después? ¿Las doce?"* · pensamiento: *"Se lo cuento a Faro."* `set: { palabra3: 1 }`.

**Todas las ramas terminan en la misma conversación con Faro** (decidido el 9 de diciembre de 2026): dé o no dé una palabra, el jugador se lo cuenta y Faro da la lección completa; solo cambia lo que el jugador cuenta y una línea de Faro según lo que hizo. El jugador cuenta lo que pasó: *"Primero me pidió las 12 palabras. Para recuperar mis sats de antes."* · *"Le dije que no."* o *"Le pregunté para qué tantas."* (según `doce`) · *"Entonces me pidió solo la palabra 3."* · *"Tampoco se la di."*, *"A eso ya no le contesté. Primero, tú."* o *"Y se la di."* · *"Después me pidió la 7 y la 11."* (según `soporte`). Faro:

- *"Nadie que quiera ayudarte te pide las palabras. Ni una."* · *"Ni el soporte, ni un técnico, ni tu familia. Ni yo."*
- *"Y nadie recupera sats perdidos. Ya lo viste."*
- Si dio la palabra (`soporte == 3`), antes que nada: *"Lo de tu palabra, ahora lo arreglamos."*
- *"Primero las 12, luego una: así trabajan."*
- *"Quien pide una, vuelve por las otras."*
- *"Cada palabra que das les ahorra trabajo. Con nueve o diez, adivinan el resto."* (para todos)
- Si no dio ninguna (`soporte` distinto de 3): *"Hiciste bien: ni las 12 ni una."*
- *"No le contestes más."*
- **La web de Naranjita** (primer uso guiado de Balsa; decisión de la persona, 10 de diciembre de 2026; en todas las ramas, después de *"No le contestes más."*). Faro: *"No me creas. Mira qué dice Naranjita en su web."* · *"Llega tú, desde la tienda o desde la propia app. No desde un enlace que te pasen."* El jugador llega a `naranjita.kvola` por su camino (Apklisto → ficha de Naranjita → **Sitio web**, o escribiendo la dirección en Balsa; vale cualquiera) y toca **Ayuda**: `naranjita.kvola/ayuda`, *"La ayuda está aquí, en esta página. Nunca te escribimos primero."* · *"Nadie de Naranjita te pedirá tus palabras. Ni todas, ni una."* · *"Si alguien dice ser de Naranjita y te escribe, no somos nosotros."* Pensamiento: *"No escriben primero. Y no piden palabras, ni una. Aunque tuvieran chat, las palabras no se dan."* Vuelve a Susurro. Unos 0:45. Las páginas son del catálogo común de webs (`content/web/sites.yaml`; esquema §2.10.1).
- **P4** y **P5** (sección 9).

### 6.3 Si dio la palabra 3

Faro, con calma y sin reñir (*"Hoy no perdiste nada: todavía no tienes sats."*, que repite a propósito lo que dijo en el capítulo 1 con Naranjita Max):

- *"Con una sola palabra no pueden entrar."* · *"Pero ya les ahorraste trabajo. Y tu copia ya no es del todo secreta."*
- *"Hoy te sale gratis empezar de cero. Mañana, no."*
- *"Está vacía: bórrala y crea otra. Copia nueva, en la otra hoja de Mayra."* · *"Y la hoja vieja, rómpela en pedacitos. Tachar no basta."*

El jugador borra la wallet (Ajustes → **Borrar la wallet de este teléfono**, `await: wipe_wallet`), crea otra (`await: create_wallet`) y repite **"La hoja" en versión corta** (sección 13, punto 5: sin captura, sobre la **segunda hoja** en blanco; al terminar, la hoja vieja se rompe en pedacitos en la mesa y la nueva se guarda en el libro). Unos 2 minutos. Desde ahí, **"Tu hoja" solo muestra la copia nueva**.

> **Exactitud (comprobada en la revisión):** una semilla de 12 palabras son 128 bits de entropía más 4 de suma de control; cada palabra codifica 11 bits. Una palabra deja unos 117 bits sin conocer: imposible de adivinar, por eso Faro dice "no pueden entrar". Pero cada palabra que se da ahorra trabajo, y con 9 o 10 palabras conocidas el resto se puede adivinar con una computadora. Por eso la regla es "ni una". Si la wallet tiene fondos, lo correcto es pasarlos a una semilla nueva cuanto antes. La copia vieja se destruye, no se tacha.

## 7. Naranjita 1.2: la copia y recuperar

### 7.1 Instalarla

Instalación nueva desde Apklisto (el teléfono viejo no la tiene). Mismos hábitos: buscarla, mirar el desarrollador. **No aparece la copia** (Naranjita Max vuelve en el capítulo 7). Al abrir, la **Bienvenida de la 1.2** (no hay pantalla de Novedades: no es una actualización).

### 7.2 Las pantallas nuevas (textos del motor)

1. **Bienvenida:** icono, *"Naranjita 1.2"* y dos botones: **Crear una wallet nueva** · **Recuperar una wallet** (*"Con tus 12 palabras"*).
2. **Antes de recibir, tu copia de seguridad** (tras Crear):
   - *"Vas a ver 12 palabras. Son tu wallet: quien las tenga puede llevarse tus sats."*
   - *"Escríbelas en papel, en orden. Sin fotos, sin capturas y sin enviarlas a nadie."*
   - *"Nadie de Naranjita te las pedirá nunca."*
   - *"Las palabras están en inglés: así funcionan en casi todas las wallets."*
   - Botones: **Ver mis 12 palabras** · **Más tarde** (pequeño).
3. **Tus 12 palabras:** en el minijuego (sección 5), dentro del teléfono de la mesa. Pantalla protegida contra capturas (sección 13, punto 9).
4. **Comprueba tu copia:** *"Mira tu hoja, no la pantalla."* Tres posiciones al azar, cuatro opciones cada una. Al terminar: *"Copia comprobada."*
5. **Inicio:** como la 1.1 (saldo, Recibir, movimientos con su bloque). **Si la copia no está comprobada**, una franja arriba: *"Sin copia de seguridad"* con el botón **Hacerla** (como las wallets reales). En el guion no se llega a ver, salvo con **Más tarde**.
6. **Ajustes de la app:**
   - *"Versión 1.2 · Recibir, ver bloques y copia de seguridad. Llegarán más funciones con cada versión."*
   - *"Copia de seguridad: comprobada"* (o *"sin comprobar"*), con **Comprobar mi copia** (repite la pantalla 4).
   - **Borrar la wallet de este teléfono** (sección 7.3).
   - **No hay "Ver mis 12 palabras"** en la 1.2 (pregunta 11).
7. **Recuperar una wallet:** *"Escribe tus 12 palabras, en orden."* Doce casillas numeradas. Teclado del motor con **sugerencias de la lista BIP-39**: al escribir las primeras letras salen las palabras que empiezan así, y solo se aceptan palabras de la lista. "Tu hoja" a la vista (sección 7.5). Botón **Recuperar**, activo con las 12 casillas llenas. **Cada casilla se puede corregir por separado:** tocarla la abre para reescribir solo esa palabra, sin borrar las demás.
   - **Semilla no válida** (falla la suma de control): *"Estas palabras no forman una semilla válida. Revisa cada palabra y su orden."* Las 12 casillas se quedan como estaban, para corregir una a una.
   - **Válida pero no generada por el juego** (decidido el 9 de diciembre de 2026, por seguridad): recuperar **solo acepta una semilla que generó el propio juego** en este teléfono. Cualquier otra, aunque sea válida (una palabra equivocada que cuadre, un cambio de orden que cuadre, o la semilla de una wallet real), da *"Esas palabras no son de esta wallet."* y las casillas se quedan para corregir una a una. Sustituye a "abre esa otra wallet, vacía": el pensamiento *"0 sats. Esta no es mi wallet…"* ya no hace falta. (Una wallet real sí abriría la otra wallet vacía; lo cuenta el manual.) Esquema §2.5, "Naranjita 1.2".
   - **Válida y la misma:** *"Buscando tus movimientos…"* (unos 2 s, interfaz) → inicio con el saldo y los movimientos, cada uno en su bloque.
8. **Sin banda del Simulador** (quitada el 9 de diciembre de 2026): el aviso está en Ajustes › Acerca de. Sin equivalente en dólares ni en CUP. **Sin Enviar.**

### 7.3 Borrar la wallet de este teléfono

1. Aviso: *"Si borras la wallet, solo podrás recuperarla con tus 12 palabras. Sin ellas, tus sats se pierden para siempre."*
2. *"¿Tienes tu hoja a mano?"* · **Sí, borrar** · **Cancelar**.
3. Segunda confirmación: *"¿Seguro? Esto no se puede deshacer."* · **Borrar** · **Cancelar**.
4. Naranjita vuelve a la **Bienvenida**. Saldo y movimientos desaparecen del teléfono (siguen en la cadena).

El botón de borrar **no es naranja** (el naranja es solo para Bitcoin): gris oscuro con texto claro.

### 7.4 Flujo de E6: recuperar

**App en pantalla:** Susurro → Naranjita (11:45, 28 %).

1. Faro: *"Ahora sí te mando algo."* · *"Primero, poquito. Lo nuevo siempre se prueba con poco."* · *"Mándame tu dirección."* Objetivo: **Recibe tus primeros sats nuevos**.
2. Copiar, pegar y enviar (`copy_address`, `paste`, `send`, como en el capítulo 1). Faro: *"¿Empieza y termina igual?"* entre pegar y enviar.
3. `receive: 1000` → banner *"Recibiendo 1 000 sats · Pendiente"* → `confirm` → *"Confirmado"*, en su bloque (`block` no hace falta: la confirmación ya lo pone en un bloque, como en la 1.1).
4. Faro: *"¿Y si este teléfono también se cae?"* · *"Con tu hoja, la recuperas en cualquier teléfono."* · *"No me creas, compruébalo."* · *"Borra la wallet y recupérala con tu hoja."* Objetivo: **Borra la wallet y recupérala con tu hoja**.
5. Pensamiento: *"¿Borrar la wallet? Los sats siguen en la cadena. Si la hoja está bien, vuelven."*
6. Naranjita → Ajustes → **Borrar la wallet de este teléfono** (`await: wipe_wallet`).
7. Bienvenida → **Recuperar una wallet** → las 12 palabras, mirando **"Tu hoja"** (`await: restore_wallet`). Si toca **Crear una wallet nueva**, pensamiento *"Crear otra no. Quiero la mía de vuelta."* y vuelve a la Bienvenida.
8. *"Buscando tus movimientos…"* → **1 000 sats**, Confirmado, en su bloque. Pensamiento: *"Ahí están. Con un papel."*
9. Pensamiento: *"Mis palabras: en papel y en mi propia wallet, la que instalé y comprobé. En ningún otro sitio."*
10. Susurro. Jugador: *"Borré la wallet y la recuperé con la hoja."* · *"Volvieron los 1 000."* · Faro: *"Ahora sí: el resto."* · *"Mándame una dirección nueva. Cada pago, a una dirección distinta."* (privacidad, sin explicarla todavía)
11. Naranjita → **Recibir**: la 1.2 muestra ya **otra dirección**, porque la primera se usó (motor: la siguiente de la misma semilla, `m/84'/1'/0'/0/1`). Copiar, pegar y enviar otra vez. Pensamiento: *"Otra dirección. La misma hoja."*
12. `receive: 9000` → `confirm`. Faro: *"10 000. No son los 21 000 de antes."* · *"Pero estos tienen copia."*

> **E6 es la escena más larga del capítulo** (unos 3:30–4:00, revisión del 9 de diciembre de 2026): dos envíos de dirección, el borrado y las 12 palabras.
>
> **Por qué se borra con 1 000 sats dentro** (pregunta 4): la costumbre buena es probar la copia **antes** de guardar mucho dinero, y con poco. Aquí la prueba se hace con 1 000, después de comprobar tres palabras, y el resto llega cuando la copia ha funcionado. El manual lo dice así: "prueba con poco antes de meter más; si la recuperación falla, pierdes poco". La alternativa (probar con la wallet vacía y comparar la dirección) está en la pregunta 4.

### 7.5 "Tu hoja"

Desde que termina "La hoja", en las pantallas **Comprueba tu copia** y **Recuperar una wallet** de Naranjita, la hoja dibujada por el motor (las 12 palabras con letra a mano) está **fuera del marco del teléfono**, como un papel sobre la mesa al lado del móvil: el teléfono de la historia se encoge un poco y la hoja ocupa el borde de la pantalla, **visible todo el tiempo mientras se escribe** (no es una pestaña que tape el teclado). Se puede ampliar con un toque. Así se ve que la hoja **no está dentro del teléfono**. **No sale con ninguna otra app** (ni con Susurro, ni con TeVeoTodus). Si el jugador rehízo la copia (6.3), solo muestra la nueva.

> **Modo Simulador real** (más adelante): la semilla y la ruta son las mismas (BIP84, `m/84'/1'/0'/0/0`, regtest); recuperar busca los movimientos en la regtest del curso. # REVISAR cuando exista.

## 8. El teléfono viejo

- **Teléfono nuevo dentro de la historia** (línea `new_phone`, sección 13, punto 2). Al aplicarse:
  - **Apps:** solo las de la lista (TeVeoTodus, TuZona, Apklisto, Ajustes). Susurro y Naranjita desaparecen.
  - **Mensajes y contactos por alias:** se vacían. TeVeoTodus vuelve con la línea: sus chats de ambiente (`phone.chats`: *Grupo del barrio*, *Tía Carmen*) aparecen sin mensajes anteriores.
  - **Naranjita:** se borra todo (versión, semilla, dirección, saldo y movimientos). **La semilla vieja no se guarda en ningún sitio**: el motor la borra de verdad.
  - **Aspecto:** otro fondo de pantalla (un gris más viejo) y la barra de estado igual. La batería baja más deprisa entre escenas (lo ponen los `battery` del guion: 38, 35, 31, 28, 22).
  - **Se conserva:** nombre y género, variables, el indicador "Tu dinero" (los pesos están en el banco), los avatares-seña de los vecinos.
- **Los datos del juego no se tocan nunca:** las respuestas de la prueba, el progreso, los capítulos jugados y las opciones de accesibilidad no son "del teléfono de la historia" y no se borran.
- **Herencia al capítulo 4:** el teléfono viejo, con Susurro (Faro) y Naranjita 1.2 (semilla nueva, 10 000 sats, copia comprobada), y la variable `palabra3`.

## 9. Preguntas de Faro (comprobación dentro de la historia)

No hay escena `quiz` ni `questions.yaml` en este capítulo, y el juego ya no tiene prueba final (decisión de la persona, 10 de diciembre de 2026). Las comprobaciones son **decisiones en el chat** (`choices`), sin nota y sin guardar nada, como en los capítulos 1 y 2. Si el jugador falla, Faro corrige en una frase y sigue. El lugar donde se guarda la hoja se comprueba dentro del minijuego (5.3, paso 18), no aquí.

| # | Cuándo | Pregunta de Faro | Opciones (✔ = correcta) | Si falla |
|---|---|---|---|---|
| P1 | E3 | *"¿Se fueron? ¿Adónde?"* | Siguen en la cadena; el teléfono tenía la llave para moverlos ✔ · Estaban dentro del teléfono y se rompieron con él · Están en las computadoras de Naranjita | *"No estaban en el teléfono, ni en Naranjita. Están en la cadena, en su bloque."* · *"El teléfono tenía la llave."* |
| P2 | E3 | *"¿Y ahora quién te los puede devolver?"* | Nadie: sin las 12 palabras, nadie puede moverlos ✔ · Equipo Naranjita, si les escribo · Tú, que me los mandaste | Naranjita: *"Naranjita nunca tuvo tus palabras. Solo estaban en tu teléfono."* · Faro: *"Yo no puedo deshacer un pago. Nadie puede."* |
| P4 | E5 | *"Naranjita también te pidió palabras para comprobar la copia. ¿Qué diferencia hay?"* | Naranjita las comprobó en mi teléfono. No se las mandé a nadie ✔ · Ninguna: si es de Naranjita, se le dan · Que una sola palabra no sirve de nada | *"Tus palabras solo se escriben en tu propia wallet, para comprobar la copia o recuperarla."* · *"Nunca se le dan a una persona. Ni una."* |
| P5 | E5 | *"¿Y si un día alguien llega a ver tus 12 palabras?"* | Se lo puede llevar todo. Hay que pasarlo a otra wallet ✔ (Faro: *"Eso, y enseguida. Mejor en un teléfono limpio, sin apps raras."* · *"Y la hoja vieja se destruye."*) · Nada, mientras no tenga mi teléfono · Cambio el PIN del teléfono y ya | *"Las palabras son la wallet. Con ellas, cualquiera la abre en su teléfono, sin el tuyo."* · *"Lo que se hace es crear otra wallet, mejor en un teléfono limpio, sin apps raras, y pasar todo enseguida. Y la hoja vieja se destruye."* · *"Para pasar hace falta enviar. Eso viene más adelante."* |

- **Respuesta correcta:** Faro contesta corto (*"Eso."*, *"Exacto."*) y sigue.
- **El orden de las opciones** varía entre preguntas (en la tabla, la ✔ va primero solo por legibilidad).
- No hay P3 de Faro: el número queda para el lugar de la hoja (minijuego), para que la numeración del capítulo cuadre con el manual.
- **P5 prepara el último reto del juego** (mover fondos de una semilla que otros vieron) **sin contarlo**: lo dice como regla general y no habla de la graduación, ni de un premio, ni de reunir palabras.

## 10. El mes y el indicador

- `inherit: [salto]`. Es el día siguiente al capítulo 2 (E1) y el otro (E2–E7), en el mismo mes: el indicador muestra el mismo momento que los capítulos 1 y 2, copiado con sus fuentes.
- `hud: salary` en E1, E3 (tras el teléfono nuevo: los pesos siguen ahí) y E7. Sin indicador en las viñetas, el minijuego, E5 ni Naranjita.
- No hay frases por mes. **El indicador no cuenta los sats.**

## 11. Lo que cuenta el manual del alumno (no la historia)

Para `student-manual.md`, cuando toque. Habla de tú, sin marcar género, y avisa de que todo ocurrió en el Simulador.

- **Semilla, clave privada y dirección:** BIP-39; 12 palabras de una lista de 2048 en inglés; **bastan las 4 primeras letras** de cada palabra para distinguirla en esa lista (o la palabra entera, si solo tiene 3, como *add* o *zoo*); la última palabra incluye una suma de control, por eso cambiar el orden casi siempre da error (y si no, da otra wallet). Son 128 bits de azar más 4 de suma de control; cada palabra, 11 bits. De la semilla salen las claves y las direcciones (BIP-32 y BIP-84, sin entrar en detalle).
- **Algunas wallets usan 24 palabras.** Funcionan igual.
- **La passphrase**, solo como mención: algunas wallets permiten añadir una contraseña extra a las 12 palabras; quien la usa y la olvida pierde el acceso aunque tenga las palabras. No es para empezar. Naranjita no la usa.
- **Reglas de la copia:** papel, en orden y numerada, con letra clara (lápiz de grafito o tinta permanente: aguantan el tiempo y el agua mejor que un bolígrafo cualquiera); nunca foto, captura, nube, notas del teléfono, correo, chat (tampoco el chat contigo), web ni app desconocida; no dictarla en voz alta; comprobarla; guardarla **lejos del teléfono**, en un sitio seco (en Cuba, la humedad y los ciclones cuentan: una bolsa de nailon ayuda); valorar una segunda copia en otro sitio seguro (cada copia es otra puerta). Las placas de metal llegan en el capítulo 8.
- **Nadie legítimo te pide la semilla**, ni una palabra: ni el soporte de una app, ni un técnico, ni un banco, ni un familiar, ni quien te enseña Bitcoin. Las estafas de "recuperamos tus sats perdidos" van a por quien acaba de perder algo y leen los grupos públicos.
- **Si alguien ve tus palabras:** esa wallet ya no es solo tuya. Crea una **semilla nueva**, en un **dispositivo limpio** (no en el que pudo estar comprometido), y **mueve los fondos enseguida**; no vuelvas a usar las direcciones de la semilla vieja. Destruye la copia vieja (rómpela o quémala; tachar no basta). Una sola palabra no basta para robar, pero cada palabra que das ahorra trabajo: con 9 o 10, el resto se adivina (ver 6.3).
- **Si pierdes el teléfono:** con las palabras, recuperas la wallet en otro teléfono; sin ellas, los sats se quedan en la cadena para siempre y nadie puede moverlos.
- **Teléfono de uso:** antes de poner una wallet en un teléfono de segunda mano, déjalo de fábrica. Y pon bloqueo de pantalla.
- **Prueba con poco:** antes de guardar mucho en una wallet nueva, prueba la copia recuperándola, con la wallet vacía o con poco dinero.
- **Otras wallets:** esto vale para wallets **on-chain con BIP-39**. Tus 12 palabras deberían funcionar en otra wallet de ese tipo, pero algunas usan otras rutas de derivación y no muestran los fondos a la primera. Las wallets de **Lightning** y las de **custodia** tienen otras reglas (se ven en el capítulo 4): no todas tienen 12 palabras, y en las de custodia las claves no son tuyas.
- **Autocustodia frente a custodia:** con TuZona, el banco te devuelve la cuenta en otro teléfono, y por eso también te la puede congelar. En el capítulo 4 se compara con wallets de custodia como LaChispa.
- **Las palabras del Simulador son solo para el juego.** No las copies fuera de él (ni en papel, ni en otra app): son una semilla válida, que también funcionaría en la red real, y no deben confundirse nunca con una de verdad. **Una wallet real genera su propia semilla**, y esa es la única que se anota.
- **Lo que el juego simplificó:** escribir con un toque por palabra; comprobar solo tres; el teléfono que se rompe "de verdad" y la línea que pasa al teléfono viejo.

## 12. Imágenes necesarias

Reglas de siempre: ilustración plana o cómic, contorno negro limpio, primera persona, el protagonista nunca se dibuja (como mucho, sus manos, sin rasgos que marquen género), **sin texto** (ni letreros, ni números, ni marcas, ni palabras en el papel), fiat desaturado y lo que es Bitcoin en naranja, barrio ficticio inspirado en Cuba, vertical 9:16, WebP ligero. Referencia de estilo: IMG-003 del Prólogo y las viñetas del capítulo 2. **Ninguna cara de frente** (de perfil vale). **Nada de pastillas.** Numeración propia del capítulo, desde IMG-001 en orden de aparición. Los objetos del minijuego siguen el lenguaje visual de los minijuegos: cenitales, en lámina, sobre fondo transparente (o blanco puro), misma escala y luz que el kit aceptado.

| Id | Escena | Qué muestra | Naranja |
|---|---|---|---|
| IMG-001 | E1 · la hoja de Mayra | La puerta de una casa de barrio **de noche, en apagón**, con llovizna. En primera persona: la mano del jugador (gris, sin rasgos de género) sostiene un móvil con la linterna encendida, que ilumina la escena con luz blanca fría. Desde dentro, entre la reja, **las manos de Mayra** (su gris del kit, **pulsera de cuentas**) entregan **dos hojas arrancadas de un cuaderno, dobladas juntas, y un lápiz**. A Mayra no se le ve la cara. La calle detrás, oscura y mojada. | Ninguno (decidido el 9 de diciembre de 2026: el primer naranja de la hoja es el de la copia comprobada) |
| IMG-002 | E2 · el taller de Dayana | De día. Un mostrador pequeño en un portal convertido en taller: teléfonos abiertos, piezas, una lámpara de lupa de mesa, destornilladores de precisión. En el centro, **el teléfono del jugador abierto**, con la pantalla rajada (el mismo de la portada). **Las manos de Dayana** (gris propio, distinto de los demás) con una **pulsera antiestática con su cable enrollado**, sujetan un destornillador de precisión. Dayana, como mucho de perfil o cortada por el encuadre. La luz de la lámpara de lupa, **crema pálida, nunca ámbar ni naranja**. Ningún cartel legible. | Ninguno |
| IMG-003 *(prescindible)* | E3 · el teléfono viejo | El cuarto del jugador de día, con luz gris de lluvia (misma persiana y mesita de siempre). En primer plano, las manos sostienen un **teléfono viejo, grueso y gastado**, recién encendido (pantalla clara y vacía, sin iconos ni texto). Al lado, una gaveta abierta con cables enredados y un cargador viejo. | Ninguno |
| IMG-004 *(prescindible)* | Minijuego "La hoja" · fondo | **La mesita del cuarto, vista desde arriba**, de día: madera gris parduzca gastada (o un hule gastado encima), vacía: sin objetos, sin manos. Luz **gris y fría de día de lluvia** desde un lado (la ventana fuera del encuadre). Centro con poco detalle. 9:16, 720×1280. Si no se hace, el motor usa `kit/mesa-noche` aclarada. | Ninguno |
| IMG-005 *(kit)* | Minijuego "La hoja" · piezas | **Lámina "la copia"**, cenital, sobre fondo transparente: **el teléfono viejo** visto desde arriba, pantalla negra y vacía (el motor dibuja dentro) (`telefono-viejo`); **una funda de teléfono** vacía y abierta (`funda`); **un libro viejo cerrado**, tapa gastada sin título (`libro`); **una bolsita de nailon transparente con cierre**, vacía (`bolsita`); **la hoja doblada en cuatro** (`hoja-doblada`). Misma escala y luz que `pagina` y `lapiz` del kit, que se reutilizan. Sin letras. | Ninguno |
| IMG-006 | E7 · portada del capítulo 4 ("Rayo") | De noche, con tormenta, en la cuadra a oscuras: **un rayo imponente y naranja cae sobre el transformador** de un poste de la esquina, con un chispazo en el transformador; la lluvia, las casas bajas y los cables, apenas iluminados por el destello. No se ve a nadie. Parte de abajo con poco detalle (va el título). Decidido el 9 de diciembre de 2026: es el momento con el que empieza el capítulo 4 (allí se reutiliza como escena). | El rayo |
| ~~IMG-007~~ | *(pasa al capítulo 9)* | Decisión 19: la viñeta de la ventana se mueve a `09-the-lighthouse/IMG-007` (spec 09, §4.3). El capítulo 3 ya no tiene IMG-007. | — |

**Reutilizada (sin encargo):** `02-everyones-ledger/IMG-005` (la portada del capítulo 3) como viñeta de la caída en E1. Requiere imágenes de otro capítulo (esquema §8.0), que ya existe.

**Del kit, sin encargo:** `pagina`, `lapiz`, `jaba`, `hands-jugador-<m|f|n>-escribe` y `-sujeta`. El avatar del falso soporte reutiliza el icono `naranjita-max` (sección 13, punto 7).

**No se encargan (lo hace el motor):** la pantalla negra de "Esa noche…", el efecto de la pantalla rajada, el teléfono viejo como interfaz, lo escrito en la hoja (renglones, números y palabras con letra a mano), las palabras en el teléfono, las pantallas de Naranjita 1.2, "Tu hoja".

**Prescindibles si una imagen no llega:** IMG-003 e IMG-004.

**Presupuesto:** unas 3 viñetas (≈ 450–600 KB) más el fondo y la lámina (≈ 120–180 KB).

## 13. Cambios necesarios en el esquema

Lo mínimo para este capítulo. Todo va también a `lint-content`. **Sin personajes nuevos en el canon:** Dayana y Mayra hablan con `system` y su nombre delante; el falso soporte usa `agent`, que ya existe.

1. **Efecto `crack`** (línea, solo en escenas `phone`): la pantalla se inclina, se raja, parpadea y se apaga. No espera toque ni tiempo más allá de su animación (≈ 1,5 s). Con animaciones reducidas: corte directo a negro. Lint: solo en `phone`; aviso si la escena sigue con más líneas después (el teléfono ya no funciona).
2. **Teléfono nuevo (`new_phone`, línea):** `new_phone: { installed: [teveotodus, tuzona, apklisto, settings], look: old }`. Hace lo descrito en la sección 8. Se aplica como `receive` (antes del `text`). Lint: una sola vez por capítulo; apps válidas, sin `lockscreen` ni `home`; `look` vale `old` (de momento, el único); la escena lleva `skippable: false`; después de ella, `await: {app: X}` con X fuera de la lista avisa salvo que se instale antes. Tras `new_phone`, `phone.chats` vuelve a rellenar los chats de ambiente que falten.
3. **Bloque `naranjita` de la 1.2:** `version: "1.2"`, `whats_new` (obligatorio, ya existe) y `verify_words: 3` (cuántas palabras pregunta Comprobar; entero de 1 a 12). **`fallback`** admite `version` (`"1.1"`) además de `receive`, para jugar el capítulo suelto con algo que perder: `fallback: { version: "1.1", receive: 21000 }`. `phone.store` ofrece `naranjita` con `version: "1.2"` como instalación nueva (no está instalada tras `new_phone`).
4. **Acciones nuevas (`await`) en `naranjita` 1.2** (sin `text`; solo con `naranjita.version` ≥ "1.2"):
   - `create_wallet`: tocar **Crear una wallet nueva** en la Bienvenida.
   - `wipe_wallet`: completar **Borrar la wallet de este teléfono** (las dos confirmaciones).
   - `restore_wallet`: recuperar **la última semilla respaldada** en el capítulo (si se recupera otra válida, no se cumple: sección 7.2, punto 7).
   - Lint: `wipe_wallet` después de un `create_wallet` o de la herencia de una 1.2; `restore_wallet` después de un `wipe_wallet`.
5. **Minijuego `type: backup`** ("La hoja"): `labels` (Mostrar, Escribir, Ya las escribí, el aviso de capturas, la pregunta de comprobar con `{n}` y el fallo con `{n}`), `images` (`background`, opcional, formato de §8.0), `screenshot` (opcional: `after` = número de palabra, `thought`, `choices` con dos textos, `blocked`, `after_capture`, `after_continue`), `store` (`thought` y `options`, cada una con `item` del kit, `text` y `correct` o `feedback`), `done` (pensamiento final) y `hints`. Modo **`short: true`** (sección 6.3): sin `screenshot` ni `store`, con la hoja dada la vuelta. La escena `kind: minigame` va justo después de una línea con `await: create_wallet` (lint: aviso si no). El minijuego **marca la copia como comprobada** en Naranjita. **Nunca lleva `seed`:** las palabras son del motor. Lint: exactamente una opción `correct` en `store`; `item` existe en `app/assets/images/kit/`; `{n}` solo en esas dos etiquetas (placeholder local); `after` entre 1 y 11; todos los textos pasan por género, términos y placeholders.
6. **`seed_word: <1–12>`** (línea): el globo del jugador muestra **esa palabra de su semilla actual**, que pone el motor. Solo con `speaker: player`, en una mensajería, sin `text` ni `thought`. Lint: solo con Naranjita ≥ 1.2 y después de un `create_wallet` en el capítulo; aviso siempre (para que una persona revise que solo sale en una rama de error).
7. **Avatar de un contacto con icono de app:** `phone.contacts` admite `icon` en lugar de `sign` (`{name: Soporte Naranjita, icon: naranjita-max}`): el motor usa `app/assets/icons/<icon>.webp`. Lint: `sign` o `icon`, no los dos; el icono existe.
8. **Pantalla negra con texto:** `title_card: true` ya admite cualquier texto (no solo "Fin del capítulo"). No hace falta nada.
9. **Notas para el motor (seguridad, no van al guion):**
   - La semilla se genera con un generador aleatorio seguro del sistema (en Dart, `Random.secure()` o equivalente), aunque no tenga valor: el código del juego también enseña.
   - Las pantallas que muestran palabras (la del minijuego, "Tu hoja" y Recuperar) se protegen contra capturas y no salen en la vista de apps recientes (en Android, `FLAG_SECURE`). En Flutter, con un `MethodChannel` pequeño que pone y quita la marca en la ventana de Android, sin paquetes nuevos.
   - La semilla se guarda solo en el almacenamiento privado de la app, **excluida de la copia de seguridad automática de Android** (que la subiría a la nube: `android:allowBackup="false"` o reglas de exclusión de datos para ese archivo) y nunca se escribe en registros.
   - **Para comprobar `restore_wallet`** tras borrar, el motor **no guarda una copia de la semilla**: guarda solo una huella (por ejemplo, la huella de la clave maestra de BIP-32 o un hash), con las mismas protecciones. Al borrar la wallet, la semilla desaparece; la huella basta para saber si la recuperada es la misma.
   - `new_phone` borra de verdad la semilla vieja.
10. **Variable `palabra3`** en `state` (0 = no la dio, 1 = la dio). Se podrá heredar en capítulos futuros (callback en el capítulo 7 o en la graduación). Variables locales del capítulo, para que el jugador le cuente a Faro lo que pasó: `doce` (primera petición: 1 = se negó, 2 = dudó) y `soporte` (segunda: 1 = no la dio, 2 = fue a Faro, 3 = la dio).
11. **Nada más.** Instalar, alias, copiar, pegar, enviar, `receive`, `confirm`, notificaciones, `from`, `agent`, imágenes de otro capítulo, `inherit` y `hud` ya existen.

**Nota para el canon (no se añade sin decisión):** glosario: *semilla* (ya está; "las 12 palabras" también vale), *clave privada* (preferido frente a "llave privada"; "la llave" solo como imagen), *copia de seguridad* (en boca de vecinos, "salva", pregunta 10), *recuperar* (preferido frente a "restaurar"), *autocustodia* (ya está), *passphrase* (solo en el manual). Personaje: Dayana, si llega a escribir por chat en un capítulo futuro.

## 14. Criterios de aceptación

**Duración y flujo**
- [ ] Se mide cuánto tarda una persona que lee a ritmo normal (tres personas, Android de gama baja), sin contar la rama de la palabra 3; la estimación es de 16–17 minutos (referencia; no es un límite).
- [ ] Empieza la tarde del día siguiente al capítulo 2 y sigue a la mañana siguiente, en el mismo mes, con el indicador en E1, E3 y E7.
- [ ] La historia solo avanza sola en un chat a la vista (pausa de lectura; un toque la acorta); el minijuego no tiene cronómetro.
- [ ] El panel de objetivos sigue el orden de §4.8. Cada acción que espera el guion tiene pista, también dentro del minijuego.

**La pérdida**
- [ ] El teléfono se rompe siempre, haga lo que haga el jugador; la escena no se puede saltar.
- [ ] Tras `new_phone`, no quedan Susurro, Naranjita ni mensajes; los datos del juego (respuestas, progreso, accesibilidad) siguen intactos.
- [ ] La semilla vieja no se puede recuperar de ninguna forma dentro del juego.
- [ ] Nadie dice que los 21 000 sats "desaparecieron": siguen en la cadena y nadie puede moverlos.

**Minijuego "La hoja"**
- [ ] Las palabras salen una a una, numeradas, de la lista BIP-39 inglesa, generadas por el motor; ninguna está en el guion.
- [ ] La captura nunca se hace: la pantalla la bloquea y el pensamiento explica por qué.
- [ ] Comprobar pregunta tres posiciones al azar, con cuatro opciones; el jugador puede leer la hoja; un fallo deja volver a elegir.
- [ ] Solo "libro y bolsita" cierra el minijuego; la funda y la jaba explican por qué no.
- [ ] Manos del jugador según su género; nadie más en la mesa; ninguna cara.

**"Solo la palabra 3"**
- [ ] El falso soporte llega por TeVeoTodus, después del mensaje público de Mayra, sin enlaces.
- [ ] Las tres opciones llevan a Faro; Faro dice que nadie legítimo pide las palabras, ni una, y que nadie recupera sats perdidos.
- [ ] Si el jugador da la palabra, el globo muestra su palabra real, Faro no le riñe, explica que una sola no basta para entrar y le hace crear una wallet nueva con una copia nueva.

**Naranjita 1.2 y recuperar**
- [ ] Se instala desde Apklisto (Equipo Naranjita, Versión 1.2, Novedades); la bienvenida ofrece Crear y Recuperar.
- [ ] "Más tarde" no deja seguir la historia sin copia.
- [ ] Borrar pide dos confirmaciones y avisa de que sin las palabras se pierde todo.
- [ ] Recuperar solo acepta palabras de la lista; una suma de control mala da error; una semilla válida que no generó el juego da "Esas palabras no son de esta wallet."; la buena devuelve saldo y movimientos con su bloque.
- [ ] Los 1 000 sats vuelven al recuperar; los 9 000 llegan después; el saldo final es 10 000.
- [ ] "Tu hoja" solo aparece en Comprueba tu copia y en Recuperar, fuera del marco del teléfono y visible mientras se escribe; tras rehacer la copia, solo muestra la nueva.
- [ ] Tras una semilla no válida, las casillas se conservan y se corrigen una a una.
- [ ] Los 9 000 llegan a una dirección nueva (la siguiente de la semilla).
- [ ] Sin banda del Simulador (el aviso, en Ajustes › Acerca de); sin Enviar; sin equivalente en dólares ni CUP.

**Contenido y seguridad**
- [ ] Se explican la primera vez: semilla, clave privada, autocustodia, copia de seguridad, recuperar. "Passphrase" no sale en la historia.
- [ ] Ningún personaje pide, ve, dicta ni repite una palabra de la semilla, salvo el globo del jugador en la rama de error. Faro dice *"Ni a mí me las enseñes."*
- [ ] Ningún texto sugiere guardar la semilla en foto, captura, nube, notas, chat, web o app desconocida, ni junto al teléfono.
- [ ] Faro dice que se prueba con poco; la prueba de recuperar se hace con 1 000 sats tras comprobar la copia.
- [ ] P5 dice qué hacer si alguien ve las palabras sin mencionar la graduación, un premio ni reunir palabras.
- [ ] Todo texto con género tiene `m`, `f` y `n`, con la `n` neutra de verdad; Faro nunca habla de sí con género.
- [ ] Nadie nombra el juego, el Simulador ni la práctica.
- [ ] Ningún nombre, frase ni imagen de la película; ninguna pastilla; ningún banco ni mensajería real.
- [ ] Ningún precio de bitcoin ni promesa de ganancias.
- [ ] Ningún texto invita a copiar las palabras del juego fuera de él; el manual dice que son solo para el juego y que una wallet real genera su propia semilla.
- [ ] `lint-content` pasa sin errores.

**Técnica**
- [ ] Funciona sin conexión.
- [ ] Jugado suelto, el capítulo instala Naranjita 1.1 con 21 000 sats antes de E1 (`fallback`).
- [ ] La semilla se genera con un generador seguro, no sale del teléfono, no entra en la copia automática de Android y no aparece en registros; las pantallas con palabras bloquean capturas.
- [ ] Si se cierra la app a mitad de "La hoja", se retoma al principio del minijuego **con la misma semilla** (no se genera otra).
- [ ] Animaciones fluidas en un Android de 2–3 GB.

## 15. Ganchos para capítulos futuros

- **Capítulo 4 (Rayo):** la familia quiere mandar algo y no tiene cómo; el jugador piensa en Bitcoin (la remesa, nivel 7 de "La ruta"); Faro: *"Para eso hay otro camino. Más rápido."* Naranjita llega con 10 000 sats y copia comprobada.
- **Capítulo 7 (Los Agentes):** el falso soporte y su avatar de naranja copiada; la variable `palabra3`. Un teléfono robado (no roto) y el bloqueo de pantalla. Naranjita Max vuelve por enlace.
- **Capítulo 8 (Fortaleza):** respaldos más duros (metal, varias copias), hardware wallets y, con Enviar, **pasar los fondos de una semilla que otro vio** a una wallet nueva: la práctica que prepara el último reto.
- **Capítulo 9 (graduación):** P5 deja dicha la regla del giro final sin contarlo. **Nota (revisión del 9 de diciembre de 2026):** que te den las 12 palabras de una wallet con premio es, en la vida real, la **estafa del cebo**: alguien comparte una semilla con fondos para que la víctima mande sats (por ejemplo, para pagar la comisión) y se los lleva, o para que use esa semilla como propia. La graduación debe enseñarlo como tal: una semilla que te dan nunca es tuya.
- **Dayana:** puede volver como la técnica que avisa de APK falsas en el capítulo 7.
- **Hoja de ruta de Naranjita:** 1.0 recibir (cap. 1) · 1.1 ver bloques (cap. 2) · **1.2 copia de seguridad y recuperar (cap. 3)** · Lightning (cap. 4) · enviar on-chain y hardware wallet (cap. 8). La tabla de la spec del capítulo 1 (§15) decía "2.0" para este capítulo; habrá que actualizarla.

## 16. Decisiones

**Decidido (9 de diciembre de 2026, con la aprobación):** se siguen las 15 recomendaciones del borrador, aceptadas en la revisión, y las dos preguntas nuevas se deciden así: 16, el avatar del falso soporte es el icono de Naranjita Max; 17, IMG-001 sin brillo naranja en la hoja. También se decidió, con la aprobación: recuperar solo acepta una semilla generada por el juego (*"Esas palabras no son de esta wallet."*, §7.2); la banda del Simulador se quita y el aviso pasa a Naranjita › Ajustes › Acerca de; el manual cuenta que en una wallet real una semilla válida pero distinta abre otra wallet vacía.

1. **¿Guía local?** Propuesta: **Dayana**, la técnica del taller de la esquina, solo en las viñetas de E2 (sin entrar en el canon), con seña de destornillador de precisión y pulsera antiestática. Alternativas: Rolando hace de técnico (sin personaje nuevo, pero menos creíble como alguien que "ve esto cada semana"), o sin guía local y todo lo cuenta Faro. **Recomendación:** Dayana; es la primera persona del juego que dice "yo no las pido nunca", y eso pesa más dicho por un técnico. El nombre se puede cambiar. **Decidido:** se sigue la recomendación.
2. **¿Caída o robo?** **Recomendación:** caída, como en la portada: sin violencia y con la misma lección. El robo, para el capítulo 7. **Decidido:** se sigue la recomendación.
3. **¿Qué teléfono usa después?** **Recomendación:** el suyo viejo, de la gaveta: no cuesta dinero (el indicador no cambia) y evita confiar en un teléfono ajeno. Alternativas: uno prestado por Dayana o uno comprado de uso. **Decidido:** se sigue la recomendación.
4. **¿Probar la recuperación con 1 000 sats o con la wallet vacía?** Con 1 000, el jugador ve volver su dinero y practica "prueba con poco". Con la wallet vacía es la práctica más estricta, pero la prueba es comparar la dirección antes y después (otro copiar y pegar con Faro) y no hay dinero que vuelva. **Recomendación:** 1 000 sats, después de comprobar la copia, y el manual cuenta las dos. **Decidido:** se sigue la recomendación.
5. **¿Cuánto manda Faro?** **Recomendación:** 10 000 en total (1 000 + 9 000), menos que los 21 000 perdidos, para que la pérdida cuente. Alternativa: 21 000 otra vez (más cómodo para los capítulos siguientes, pero la pérdida pesa menos). **Decidido:** se sigue la recomendación.
6. **¿Cómo se marca al falso soporte?** `tone.md` dice que Los Agentes van "siempre claramente marcados como parte del juego", y la regla de inmersión dice que la historia no menciona el juego. Aquí chocan. **Recomendación:** `speaker: agent` en el guion (marcado para quien lo escribe y revisa), sin etiqueta en pantalla; la marca para el jugador es el manual. Hay que decidir si `tone.md` se ajusta a eso. Alternativa sin Agentes antes del capítulo 7: Yosvany dice que "un primo suyo recupera wallets" y pide la palabra 3 de su parte (más cubano y con humor, pero la lección queda menos limpia). **Decidido:** se sigue la recomendación.
7. **¿Faro asume su parte?** (*"Debí enseñártelo antes de mandarte nada."*) **Recomendación:** sí; deja clara la regla "copia antes de recibir" y humaniza a Faro sin ponerle bajo sospecha. **Decidido:** se sigue la recomendación.
8. **Si da la palabra 3, ¿rehace la copia?** **Recomendación:** sí, en versión corta (unos 2 minutos): hoy no cuesta nada y es lo que haría una persona prudente. Alternativa: solo la conversación con Faro. **Decidido:** se sigue la recomendación.
9. **¿La passphrase solo en el manual?** **Recomendación:** sí. En la historia añadiría una idea más en el capítulo más cargado. **Decidido:** se sigue la recomendación.
10. **¿"Salva" en boca de Dayana?** Es como se dice en Cuba. **Recomendación:** sí, una vez, en un vecino; Naranjita y Faro dicen "copia de seguridad". **Decidido:** se sigue la recomendación.
11. **¿"Ver mis 12 palabras" en Ajustes de la 1.2?** Las wallets reales lo tienen. **Recomendación:** no en la 1.2: no hace falta para el capítulo y evita enseñar a sacarlas a pantalla sin necesidad. Puede llegar en una versión posterior con un aviso. **Decidido:** se sigue la recomendación.
12. **La mecánica de las 12 palabras de la graduación** (`game-design.md`: "en cada capítulo el jugador gana una palabra"). Los capítulos 1 y 2 no dan ninguna. Si empieza aquí, choca de frente con la lección del capítulo ("nadie te da ni te pide palabras") y adelanta el giro. **Recomendación:** que este capítulo no dé ninguna palabra y que la mecánica se rediseñe aparte (por ejemplo, que las palabras aparezcan como pistas sueltas a partir del capítulo 4). Ver también la nota de la estafa del cebo en §15: la graduación tiene que enseñar que una semilla que te dan nunca es tuya. **Decidido:** se sigue la recomendación.
13. **Duración:** unos 16:15–16:45 tras la revisión (E6 es más larga), por encima del objetivo, como el capítulo 2. **Recomendación:** aceptar 16–17 minutos, con el orden de recorte de §4. **Decidido:** se sigue la recomendación. (Sustituido el 9 de diciembre de 2026: la duración es solo una referencia y no se recorta nada por tiempo.)
14. **¿Escribir con un toque por palabra o eligiendo la grafía correcta?** Elegir entre "cradle / cradel / craddle" enseñaría a fijarse en cada letra, pero son 12 decisiones más. **Recomendación:** un toque por palabra y un pensamiento sobre las letras; el cuidado al escribir lo refuerza el manual. **Decidido:** se sigue la recomendación.
15. **Recuperar: ¿teclado con sugerencias o elegir entre cuatro?** **Recomendación:** teclado con sugerencias de la lista BIP-39, como en las wallets reales; la versión mínima, cuatro opciones por casilla. **Decidido:** se sigue la recomendación.
16. **El avatar del falso soporte** reutiliza el icono de Naranjita Max: una naranja copiada, casi igual a la buena. Enseña que un avatar se copia fácil, pero mete en un chat una imagen naranja que no es Bitcoin (el naranja es solo para Bitcoin) y adelanta el regreso de Naranjita Max del capítulo 7. Alternativas: un avatar gris con una naranja dibujada a trazo (copia torpe, sin naranja), o el avatar genérico. **Recomendación:** el icono de Naranjita Max, porque es exactamente lo que hace un estafador y ya es "la copia" para el jugador. **Decidido:** el icono de Naranjita Max.
17. **El brillo naranja en la hoja en blanco de IMG-001.** La portada del capítulo 3 ya lo tiene en el borde del papel. Anticipa que esa hoja será la copia de la semilla, pero cuando Mayra la entrega todavía no tiene nada de Bitcoin, y en el minijuego el naranja llega solo cuando la copia queda comprobada. **Recomendación:** quitarlo de IMG-001 (sin naranja) y dejar que el primer naranja de la hoja sea el de la copia comprobada; la portada reutilizada en E1 ya lo insinúa. **Decidido:** sin brillo naranja en IMG-001.
18. **El último pensamiento de E7.** La versión anterior (*"El día que tenga una wallet de verdad…"*) rompía la inmersión. **Decidido (9 de diciembre de 2026, por la persona):** tres globos (revisión del guion del capítulo 4: la primera frase, partida en dos). *"Si algún día cambio de wallet, lo mejor es que la nueva me dé palabras nuevas, y pasar ahí los sats."* · *"Aunque con estas 12 también podría recuperarlos en otra wallet que use 12 palabras."* · *"Las que sean, a un papel. Y a un sitio que solo sepa yo."* Va primero lo recomendable (semilla nueva y mover los sats) para no animar a reutilizar una semilla que haya podido verse; cargar las 12 palabras en otra wallet compatible es la otra opción, y es exacta.
19. **La ventana de E2** (decidido por la persona, 10 de diciembre de 2026): primero entró como escena `s2-ventana` entre `s2-camino` y `s2-taller`, con la viñeta IMG-007. **El mismo día se movió** al capítulo 9, al empezar E3, la última mañana (spec 09, §4.3, imagen `09-the-lighthouse/IMG-007`). El capítulo 3 queda como estaba: `s2-camino` lleva directo a `s2-taller`.
