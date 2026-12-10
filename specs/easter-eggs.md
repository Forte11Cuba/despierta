# Guiños (*easter eggs*)

> **Decidido por la persona el 10 de diciembre de 2026.** Escrito ya en los guiones de los capítulos 2, 5 y 6 y en las specs 07 y 09. El canon de citas está en `content/canon/quotes.yaml`; los objetos tocables (`hotspots`), en el esquema (§8.5).
>
> **Cambio del mismo día (decidido por la persona):** las frases salen como **guiños de verdad**, no directas. Un cuadrito o una placa pequeña en la escena que el jugador **puede** tocar si se fija; al tocarlo se abre la placa con la frase y la firma. La historia no lo anuncia ni lo espera. Fuera las líneas que anunciaban el cuadrito y la línea `quote`, que esperaba un toque (obsoleta).
>
> **Comillas:** en los textos del juego (pantalla, guiones, manuales y `quotes.yaml`) se usan comillas rectas, nunca angulares.

Reglas comunes:

- **Son pequeños y se pueden pasar por alto.** No explican nada en pantalla, no cambian la historia y no dan puntos. Ninguna línea los anuncia y la historia nunca espera a que se encuentren.
- **Las imágenes no llevan texto.** Si un guiño necesita letras (una frase, por ejemplo), las pone el motor.
- **Nada de nombres de personas reales en pantalla**, salvo la firma de una cita de Martí.
- **La explicación, si la hay, va en el manual del alumno**, con su historia real y sus fuentes, nunca dentro de la historia.

---

## 1. José Martí en el barrio

Casi cada barrio cubano tiene un busto de Martí, y sus frases están en paredes, cuadritos y murales de escuela. En *Despierta* también: un busto en el parquecito y cuatro frases en rincones del barrio, **pocas y bien elegidas**. Cada una va con la lección de su capítulo. Ninguna cita lleva humor cerca.

### 1.1 Las frases

Solo frases **de certeza alta**, comprobadas en la obra original (10 de diciembre de 2026). Ninguna frase apócrifa: fuera, por ejemplo, *"Los derechos se toman, no se piden…"* o *"Saber leer es saber andar…"*, que no tienen fuente original.

**Firma:** José Martí, "Título", año (con comillas rectas).

| Id | Frase (tal cual) | Firma | Fuente |
|---|---|---|---|
| `marti-moneda` | "Por el universo todo debiera ser una la moneda. Será una. Todo lo primitivo, como la diferencia de monedas, desaparecerá, cuando ya no haya pueblos primitivos. Se ha de poblar la tierra, para que impere, en el comercio como en la política, la paz igual y culta. Ha de procurarse la moneda uniforme." | José Martí, "La Conferencia Monetaria de las Repúblicas de América", 1891 | *La Revista Ilustrada*, Nueva York, mayo de 1891. *Obras Completas*, t. 6 |
| `marti-hacer` | "Hacer, es la mejor manera de decir." | José Martí, "Propósitos", 1881 | *Revista Venezolana*, Caracas, 1881. *Obras Completas*, t. 7 |
| `marti-conocer` | "Conocer es resolver." | José Martí, "Nuestra América", 1891 | *La Revista Ilustrada*, Nueva York, enero de 1891, y *El Partido Liberal*, México. *Obras Completas*, t. 6 |
| `marti-libertad` | "Libertad es el derecho que todo hombre tiene a ser honrado, y a pensar y a hablar sin hipocresía." | José Martí, "Tres héroes", 1889 | *La Edad de Oro*, Nueva York, 1889. *Obras Completas*, t. 18 |
| `marti-culto` | "Ser culto es el único modo de ser libre." | José Martí, "Maestros ambulantes", 1884 | *La América*, Nueva York, mayo de 1884. *Obras Completas*, t. 8 |

- Las frases se copian **letra por letra**, con su puntuación (la coma de *"Hacer, es…"* también).
- Son citas: **no llevan variantes de género** (el *"todo hombre"* se deja tal cual) y no pasan por el glosario.
- **Páginas:** solo se da el tomo, porque las páginas cambian según la edición.
- **Solo para el manual**, nunca en pantalla: "La moneda del comercio ha de ser aceptable a los países que comercian." y, sobre la plata, "Forzarla, es depreciarla.".

### 1.2 Dónde va cada una

**Un solo busto**, el del parquecito, con **una sola tarja**: la de la moneda. Las demás frases van en **cuadritos** en una pared. Ningún cuadrito necesita imagen de escena: el motor pinta la pieza del kit `cuadrito-pared` donde diga el guion y la hace tocable (§1.4).

| Cap. | Escena | Rincón | Frase | Por qué con esta lección |
|---|---|---|---|---|
| 2 | E3, `s3-dados`, toda la escena | Un cuadrito en la pared del portal de Rolando, entre la persiana y la columna | `marti-hacer` | "Minar con dados": la página la escribe quien hace el trabajo, no quien dice que lo hizo |
| 5 | E4, minijuego "El sobre", en cualquier paso | Un cuadrito detrás del banquero de la caseta, como en cualquier ventanilla | `marti-conocer` | La mint no se fía de nadie: mira su cuaderno y su sello, y resuelve. Y el jugador ya sabe cómo funciona |
| 6 | E2, el portal de Mayra (IMG-001), toda la escena | Un cuadrito en la pared del portal de Mayra, entre la reja y la columna | `marti-libertad` | En Mostrón no hay nadie en medio: lo que acompaña a cada persona es su reputación, ser honrado |
| 7 | E5, el taller de Pedrito (IMG-001), toda la escena | Un cuadrito junto a las baterías | `marti-culto` | "El sello": lo que te pasan de mano en mano lo compruebas tú. Saber comprobar te protege |
| 9 | Último paseo, escena nueva entre E6 y E7, a la caída de la tarde | **El busto, a la caída de la tarde.** El busto y su tarja, tocables | `marti-moneda` | El último día. La frase no se comenta, salvo un pensamiento si la lee (§1.3) |

El Prólogo y los capítulos 1, 3, 4 y 8 quedan sin cita. **Sin busto de noche en el capítulo 5.**

### 1.3 Cómo se muestra

**En pantalla, y nada más:**

1. El objeto, en la escena: un cuadrito pequeño en una pared (o el busto, en el capítulo 9). Quieto, sin brillo y sin pista.
2. **Si el jugador lo toca**, la placa con **la frase** y **la firma**.
3. Como mucho, **un pensamiento corto** del jugador al cerrarla, solo si la leyó (capítulo 9).

Si no lo toca, no pasa nada. **Ninguna línea anuncia el cuadrito** y la historia no espera. Ningún personaje dice que Martí hablara de Bitcoin. La lección ya la puso el capítulo: la frase solo está ahí, en la pared, como en cualquier barrio.

**En cada capítulo** (`rect` en fracciones de la imagen; el motor lo ajusta):

- **Cap. 2** (`s3-dados`, IMG-003): `hotspots` con `marti-hacer`, `kit: cuadrito-pared`, `rect: [0.19, 0.10, 0.08, 0.07]` (en la pared, entre la persiana y la columna).
- **Cap. 5** (minijuego "El sobre"): `hotspots` del minijuego con `marti-conocer`, `kit: cuadrito-pared`, `rect: [0.80, 0.01, 0.09, 0.05]` en el lienzo de la mesa (la pared de la caseta, detrás del banquero). Se puede tocar en cualquier paso.
- **Cap. 6** (`s2-portal`, IMG-001): `hotspots` con `marti-libertad`, `kit: cuadrito-pared`, `rect: [0.655, 0.08, 0.07, 0.07]` (en la pared, entre la reja y la columna).
- **Cap. 7** (E5, IMG-001): `hotspots` con `marti-culto`, `kit: cuadrito-pared`, junto a las baterías; `rect` con la imagen final.
- **Cap. 9** (E6b, IMG-006): `hotspots` con `marti-moneda`, **sin `kit`** (el busto ya está en la imagen), un `rect` que cubre el busto y el pedestal con la tarja, `label: El busto y su tarja` y `thought: Tantos años pasando por delante. Hoy la leí entera.`. La línea de la escena no nombra el busto (propuesta: *"De camino al portal, el parquecito, con la última luz."*).

### 1.4 Qué necesita el motor (decidido)

1. **Objetos tocables** (esquema §8.5, `hotspots`): en escenas `comic` y en la vista `envelope` de "El sobre" (esquema §12.11.1). Cada objeto con `quote` y `rect`, y opcionales `kit`, `label` y `thought`. Sin resaltar. Al tocarlo, una placa sobria (piedra clara o bronce apagado, **nunca naranja**), con la frase en letra de imprenta y la firma debajo, a la derecha. Se cierra al tocar y la escena sigue en la misma línea. Sustituye a la línea y al paso `quote` (obsoletos).
2. **`content/canon/quotes.yaml`** (creado): `id`, `text` literal, `author`, `work`, `year`, `source` y `certainty: alta`. `lint-content`: error si el `quote` no existe o no es de certeza alta; sin reglas de género ni de glosario para las citas (reglas en el esquema, "Cuadritos tocables").
3. **Pieza del kit `cuadrito-pared`** (encargo de imagen pendiente): un marco pequeño y viejo, de madera oscura o metal gastado, colgado de frente, con el interior claro y **sin letras**. Se ve pequeño en la viñeta, pero tiene que leerse como un cuadrito a 40 px. Fondo transparente. Sin naranja.

### 1.5 Imagen

**Capítulo 9, IMG-006** (o el siguiente id libre): viñeta vertical a la caída de la tarde, luz cálida pero desaturada, en primera persona.

- El parquecito del barrio: bancos de hormigón, un árbol y la acera.
- A un tercio del encuadre, **un busto genérico de José Martí** en su pedestal, de yeso blanco o bronce apagado, de tres cuartos: frente amplia, pelo hacia atrás, bigote poblado, traje oscuro con lazo al cuello.
- **Pedestal de barrio bien cuidado:** cemento pintado de blanco, limpio, **tarja lisa sin letras** y una jardinerita con plantas.
- Sin copiar ninguna escultura concreta. Sin banderas, emblemas ni letreros. El busto no es naranja.
- Hueco arriba para la tarjeta. Nadie, o un vecino lejano de espaldas.

### 1.6 El manual del alumno

Cada manual con una cita lleva al final una sección corta, **"Un guiño en el barrio"**, con la frase, la fuente y su contexto. Empieza con un **"si te fijaste"**, porque el jugador puede no haber tocado el cuadrito, y da la frase entera igualmente. En el capítulo 9 es obligatoria. Borrador:

> Si te fijaste, en el parquecito del barrio hay un busto de José Martí. Su tarja dice: "Por el universo todo debiera ser una la moneda. […] Ha de procurarse la moneda uniforme."
>
> Es del artículo "La Conferencia Monetaria de las Repúblicas de América" (*La Revista Ilustrada*, Nueva York, mayo de 1891; *Obras Completas*, tomo 6, página 161).
>
> El contexto: entre 1889 y 1890, en una conferencia de los países de América en Washington, convocada por Estados Unidos, se recomendó crear una moneda común de plata para el continente. La idea favorecía a los países que producían plata, como Estados Unidos. En 1891 se reunió en Washington una comisión para decidirlo. Martí fue delegado de Uruguay y **estuvo en contra**. Redactó y leyó el informe del 30 de marzo de 1891, que la declaró inoportuna y pedía antes un acuerdo de todo el mundo. Una moneda impuesta por el país más fuerte ataba a los demás. La comisión se cerró sin crear esa moneda. (Comprobado el 10 de diciembre de 2026 con varias fuentes; certeza alta en los hechos generales.)
>
> Para Martí, una sola moneda para todo el mundo era un ideal lejano, que nadie podía imponer. Unas líneas más abajo escribe: "La moneda del comercio ha de ser aceptable a los países que comercian." Y de la plata dice: "Forzarla, es depreciarla."
>
> Martí murió en 1895 y no conoció Bitcoin. Lee el texto entero y saca tus conclusiones.

En los otros capítulos, dos o tres líneas: la obra, el año, dónde se publicó y una frase de contexto. Por ejemplo, para "Tres héroes": un artículo de *La Edad de Oro*, la revista que Martí escribió para los niños de América en 1889.

---

## 2. Guiños en espera

Ideas sin sitio decidido. Cada una, con su historia real en el manual. Los logros podrían vivir en Mis notas.

- **El bloque génesis** y su titular de periódico. El titular lo pone el motor, y el manual lo explica y lo traduce.
- **"Corriendo Bitcoin"**: el estado de Faro, guiño al tuit de Hal Finney (spec 09, pregunta 6).
- **El día de la pizza** (22 de mayo).
- **Números 21 escondidos** (ya hay uno: los 21 000 sats del capítulo 1).
- **"Ahguantar"** (guiño a HODL).
- **Reseñas de Naranjita Max** en Apklisto.
- **Notas viejas en Mis notas.**
- **El Morro siete veces.**
- **El ventilador del cuarto del jugador.**
- **Un final secreto del Prólogo.**
- **"Nadie te engañó. Todavía."**
- **Logros.**
