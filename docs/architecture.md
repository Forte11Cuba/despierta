# Arquitectura y decisiones técnicas: *Despierta*

> **Documento de trabajo y debate.** Recoge las opciones tecnológicas, de infraestructura y de simulación para el juego *Despierta* (ver [game-design.md](game-design.md) y [curriculum.md](curriculum.md)). La sección 0 resume lo ya decidido; el resto del documento conserva las alternativas que se evaluaron y por qué.

---

## 0. Decisiones tomadas (7 de diciembre de 2026)

1. **Frontend en Flutter, con el APK como formato principal.**
   - El APK se distribuye por Zapya, Telegram o USB y después funciona sin gastar datos.
   - En el APK, copiar y pegar, escanear QR (`mobile_scanner`) y abrir enlaces `lightning:` o `bitcoin:` funcionan de forma nativa. Los minijuegos se hacen con `CustomPainter` o con el motor Flame.
   - **La versión web en Flutter es secundaria**: para ordenadores o para quien tenga buena conexión. No se optimiza para Android de gama baja.
   - Motivos: el equipo ya trabaja con Flutter (LaChispa está hecha en Flutter), el cliente móvil de Mostro también es Flutter, y se desarrolla y prueba cómodamente en Linux (`flutter run -d linux`).
   - Tamaño medido (7 de diciembre de 2026, Flutter 3.47, app vacía, `--split-per-abi`): **14,8 MB en arm64** y **12,1 MB en 32 bits (armeabi-v7a)**. No hay un tope fijo (decidido el 9 de diciembre de 2026): el tamaño se vigila con `tools/check-apk-size` para que no crezca sin motivo. Los teléfonos baratos más antiguos pueden ser de 32 bits, así que se distribuyen los dos APK.
2. **Backend en Rust**, para el Director del juego y el Modo Simulador real. No se usa Rust compilado a WASM en el cliente por ahora.
3. **El juego funciona sin conexión.** La historia, los minijuegos y las apps simuladas se completan sin internet. Cuando hay conexión (datos o Wi-Fi de taller), se activa un **"Modo Simulador real"** opcional y con premio extra (por ejemplo, una insignia).
4. **Las apps son simuladas en el camino principal.** En línea se usan dos niveles:
   - **Nivel A (base):** las apps simuladas del juego se conectan al regtest real, de modo que las transacciones y los pagos ocurren de verdad.
   - **Nivel B (talleres y alumnos avanzados):** apps reales que funcionan en regtest: LNbits (web), LaChispa apuntando al LNbits del curso, wallets Cashu con la mint del curso y Mostro con un `mostrod` y un relay propios (por confirmar).
   - Las apps que no admiten regtest sin recompilar (BlueWallet, Blockstream App) no se usan en el curso.
5. **Infraestructura:**
   - **Un solo Simulador compartido** en un VPS de 4–8 GB (~€5–12 al mes), con cuentas por alumno. No se levanta un entorno por jugador.
   - **Para los talleres**, una Raspberry Pi o una laptop con el mismo `docker-compose` en una Wi-Fi local sin internet.
   - **Polar** se usa solo para desarrollar en local, no para alojar el servidor.
6. **La IA se usa en tiempo de diseño, no en tiempo de ejecución.** Los retos se verifican con código determinista, y los NPCs (Faro y las guías locales, Los Agentes, las contrapartes de Mostro) siguen diálogos con guion. El chat con IA en vivo queda como posible modo opcional en línea.
7. **Los guiones se escriben en YAML**, separados del código, en `content/` (ver la sección 7, punto 9).
8. **El APK se prueba en un Android real de 2–3 GB de RAM desde la primera pantalla.** Linux sirve para iterar, no para validar.

**Estado (11 de diciembre de 2026):** los capítulos 0 al 7 ya están programados y jugables sin conexión en Flutter (incluido **Mostrón**, con código propio imitando el diseño de Mostro con permiso de su equipo, sin código AGPL). El capítulo 8 ("Fortaleza") ya tiene spec aprobada y guion escrito y revisado (`content/chapters/08-the-fortress/script.yaml`), pendiente de programación; el capítulo 9 tiene su spec lista para aprobación; y el Modo Simulador real en Rust queda para una segunda fase.

---

## 1. Contexto y restricciones clave

Cualquier decisión técnica debe responder a la realidad del usuario objetivo en Cuba (y contextos similares):

- **Conectividad:** datos móviles caros, conexiones lentas o inestables y apagones frecuentes.
- **Dispositivos:** teléfonos Android de gama baja/media (RAM y almacenamiento limitados).
- **Modo offline:** el juego debe poder jugarse **sin conexión a internet** (al menos la historia, los minijuegos y las prácticas esenciales).
- **Distribución:** idealmente accesible por web móvil (PWA) **y** distribuible como APK liviano sin internet (Zapya, Telegram, USB).
- **Seguridad y mantenimiento:** bajo costo operativo, sin sats reales, fácil de mantener por una comunidad con recursos limitados.

---

## 2. Frontend y motor gráfico

El juego combina dos necesidades distintas:
1. **~70 % interfaz de teléfono realista:** chat, *TuZona*, notas, formularios, teclado móvil, copiar/pegar facturas o semillas, escanear QR, abrir enlaces `lightning:` / `bitcoin:`.
2. **~30 % escenas visuales y minijuegos 2D:** cómic con *glitches*, billetes derritiéndose, *"La ruta"* (mapa interactivo de Lightning), *"Canales con frijoles"*, *"La subasta de la mempool"*.

### Opciones a evaluar

| Opción | Peso aprox. | UI móvil / texto | Minijuegos 2D | Offline (PWA / APK) | Pros y contras |
|---|---|---|---|---|---|
| **A. Híbrido Web (Svelte o Preact + PixiJS / Canvas / SVG)** | **~50–250 KB** (+ assets WebP) | Excelente (DOM nativo) | Muy buena (solo corre al entrar al minijuego) | PWA + APK liviano (Capacitor) | Máxima eficiencia en batería/RAM; un solo código para web y APK; fácil copiar/pegar y abrir deep links. |
| **B. Rust en Web (Leptos/Dioxus + Macroquad/Canvas en WASM)** | ~1–3 MB | Buena (DOM real) | Buena | PWA + APK (Tauri Mobile / Capacitor) | Comparte lenguaje con el backend; más complejo de depurar y más pesado que JS puro. |
| **C. Motor Rust puro (Bevy → WASM / Android)** | 5–15+ MB | Difícil (canvas) | Excelente | APK o Web pesado | Exceso de peso para web móvil; UI de teléfono, teclado y copy/paste son dolorosos en canvas; gasta más batería. |
| **D. Motor de juegos (Godot 4 → APK / Web)** | 20–35 MB | Media | Excelente | Muy bueno como APK; pesado en Web | Gran experiencia en minijuegos 2D si se distribuye solo como APK; flojo como web ligera y más incómodo para simular apps de teléfono. |
| **E. Flutter (Web + APK)** *(idea original)* | 3–6 MB (Web) / 15+ MB (APK) | Buena | Media | PWA pesado / APK bueno | Buena DX multiplataforma, pero Flutter Web (CanvasKit/WASM) es pesado en RAM y datos para Android modestos. |

### Resultado del debate
- **Se elige la opción E (Flutter), con el APK como formato principal.** El peso de Flutter solo es un problema en la versión web en teléfonos baratos, y la web queda como formato secundario. Ver la sección 0.
- Los minijuegos son 2D planos (grafos, cartas, efectos sencillos), así que bastan `CustomPainter` o Flame. Un motor como Godot o Bevy no se justifica.

---

## 3. Backend, lenguajes y rol de Rust e IA

### Dónde encaja mejor Rust
- **Backend del Simulador / Director del juego:** API ligera, verificación determinista de retos contra `regtest`, WebSockets. Consume muy poca RAM, lo que permite correrlo tanto en un VPS barato como en una laptop o Raspberry Pi en un taller presencial.
- **Lógica compartida en WASM (opcional, aplazada):** *con Flutter como frontend, esta lógica se escribe de momento en Dart. Si más adelante hiciera falta compartirla con el servidor, se puede integrar un núcleo en Rust mediante `flutter_rust_bridge`, como hace `mobilev2` de Mostro.* compilar a un WASM diminuto (~50–150 KB) la lógica crítica para que corra **100 % offline en el teléfono**:
  - Generación y validación BIP-39 (12 palabras) y derivación de direcciones `regtest`.
  - Motor de enrutamiento de Lightning para *"La ruta"* (canales, liquidez, MPP, comisiones, rebalanceo).
  - Simulador de mempool y tarifas.

### Rol de la IA vs. modo offline
Un LLM en la nube **no funciona offline** y tiene costo recurrente por usuario. Conviene separar:
- **IA en tiempo de diseño:** generar borradores de guiones, las 3 variantes de género, preguntas de evaluación, árboles de diálogo y PDFs.
- **Tiempo de ejecución offline (por defecto):**
  - Verificación de retos en **código determinista** (Rust), no con un agente LLM.
  - NPCs (*Faro*, las guías locales, *Los Agentes* estafadores, contrapartes P2P) mediante **árboles de diálogo guionizados** (0 costo, 0 latencia, 100 % offline y sin riesgo de alucinaciones técnicas).
- **IA en tiempo de ejecución online (opcional):** modo extra cuando haya conexión (ej. chat libre con *Los Agentes* estafadores o tutoría abierta con *Faro*).

---

## 4. Infraestructura: ¿Nube, Servidor Local o 100 % Offline?

| Modelo | Cómo funciona | Ventajas | Riesgos / Limitaciones |
|---|---|---|---|
| **1. Docker en la nube (VPS)** | Un servidor compartido con `bitcoind` (regtest), LN, LNbits, Cashu mint, `mostrod` y relay Nostr. | Accesible desde cualquier lugar con internet; experiencia real de red. | Requiere internet y datos; costo y mantenimiento 24/7; gestionar TLS/WSS para apps móviles; aislar cuentas en un entorno compartido (1 Docker por usuario no escala). |
| **2. Servidor local en talleres (LAN sin internet)** | El instructor lleva una laptop o Raspberry Pi con Docker y crea una red Wi-Fi local (sin salida a internet). | **Cero gasto de datos**; apps reales funcionando en `regtest` real; ideal para talleres de Cuba Bitcoin. | Solo sirve en presencial o grupos locales; requiere configurar DNS/certificados locales o HTTP permitido en las apps. |
| **3. 100 % Offline en el teléfono** | Todo corre en el dispositivo del jugador (historia, minijuegos y simuladores de apps integrados). | Funciona en cualquier lugar, incluso durante un apagón; cero servidores que mantener; escala a miles de alumnos gratis. | No usa la red `regtest` real ni las APKs externas en ese momento. |
| **4. Híbrido (Offline-First + Simulador opcional)** | El juego completo es jugable **100 % offline** con simuladores integrados, y ofrece un **"Modo Simulador Real"** para cuando haya internet o Wi-Fi de taller. | Combina alcance masivo offline con práctica real en talleres o con datos; nadie queda bloqueado por falta de conexión. | Implica diseñar tanto la versión simulada offline como la integración con el Simulador real (más trabajo inicial). |

### Resultado del debate
- **Se elige el modelo 4 (híbrido).** No se exige conexión para avanzar de capítulo.
- En la nube habrá **un único Simulador compartido** con cuentas aisladas por alumno.

### Coste estimado del Simulador

Consumo aproximado de RAM con un único entorno compartido:

| Componente | RAM aproximada |
|---|---|
| bitcoind (regtest) | 150–300 MB |
| electrs o Esplora (wallets y explorador) | 200–500 MB |
| 2–3 nodos LN (LND o CLN) | 300–900 MB |
| LNbits | 200 MB |
| Mint Cashu (Nutshell o CDK) | 100 MB |
| mostrod | 50 MB |
| Relay Nostr (strfry) | 50 MB |
| Backend Rust y Caddy (TLS) | 50 MB |
| **Total** | **~1,5–2,5 GB** |

En regtest la carga es mínima porque los bloques se minan a demanda. Un solo entorno aguanta de decenas a cientos de alumnos a la vez.

| Opción | Coste aproximado |
|---|---|
| VPS de 4 GB (Hetzner u otro similar) | ~€5–6 al mes |
| VPS de 8 GB (con margen) | ~€9–12 al mes |
| VPS que se paga en bitcoin (BitLaunch, LunaNode, 1984) | ~$10–25 al mes |
| Dominio | ~$10–15 al año |
| Raspberry Pi 5 de 8 GB con SSD, para talleres | ~$150–200, pago único (o una laptop vieja) |

- Los precios son de diciembre de 2026 y hay que confirmarlos: Hetzner subió precios dos veces en 2026 y algunos planes antiguos ya no se venden.
- **El coste real es el mantenimiento:** disponibilidad continua, actualizaciones, certificados, vigilancia de abusos y reinicios periódicos del regtest.
- **Sanciones:** la cuenta del VPS debe pagarla alguien de fuera de Cuba, y hay que comprobar que el servidor es accesible desde IPs cubanas.
- **Alternativa descartada:** signet o mutinynet ahorran alojar bitcoind, pero no permiten minar a demanda ni preparar escenarios. Para el juego, regtest es mejor.

---

## 5. El dilema central: ¿Apps reales o apps simuladas dentro del juego?

En el curso queremos que el alumno practique flujos concretos de herramientas reales:
1. **Wallet on-chain / autocustodia** (estilo *BlueWallet* o *Blockstream App*): crear semilla de 12 palabras, recibir, enviar, elegir comisión, recuperar wallet tras perder el móvil.
2. **Wallet Lightning** (estilo *LaChispa* / custodial vs. autocustodia): pagar y crear facturas, entender canales y liquidez.
3. **Hardware wallet** (estilo *Blockstream Jade* o *SeedSigner*): flujo *air-gapped* con códigos QR (crear PSBT en el móvil → escanear en la Jade → firmar → devolver QR firmado → transmitir).
4. **Cashu / Ecash** (estilo *ElCaju*): recibir/pagar tokens offline por QR o texto, ver el riesgo de confiar en una *mint* (la custodia).
5. **P2P sin KYC con Mostro** (*Mostro APK*): publicar/tomar orden de compra/venta, entender *hold invoices* / garantía, chat con contraparte, calificar reputación y resolver una disputa.

### Estrategia 1: Usar las apps reales conectadas a `regtest`
- **Cómo:** el alumno instala las APKs reales (BlueWallet, Blockstream, LaChispa, ElCaju, Mostro) y las apunta al Simulador `regtest`.
- **Pros:** memoria muscular 100 % real; cero código que escribir para replicar interfaces de terceros.
- **Contras críticos (a verificar):**
  - El alumno tendría que descargar e instalar **4 o 5 APKs** distintas (consumo de datos y espacio en teléfonos modestos).
  - Muchas apps de producción **no soportan `regtest` ni direcciones `bcrt1`** sin compilar builds especiales o usar `signet`/`mutinynet`.
  - Configurar relays Nostr custom, `mostrod` custom o mints locales suele requerir HTTPS/WSS válidos y pasos técnicos que frustran a un principiante.
  - **No funciona offline** (salvo Cashu parcialmente), y **no funciona con Jade física** si el alumno está solo en casa sin el hardware.

### Estrategia 2: Simular las apps dentro del "teléfono ficticio" de *Despierta*
- **Cómo:** dentro del propio juego (que ya es un teléfono ficticio), el jugador abre apps simuladas con flujos fieles a las reales:
  - **Wallet móvil simulada** (inspirada en BlueWallet / Blockstream App): genera semillas BIP-39 reales, direcciones `bcrt1`, construye y valida transacciones y PSBT localmente.
  - **Simulador de Hardware Wallet (tipo Jade / SeedSigner):** modo pantalla dividida o "segundo dispositivo" en pantalla para practicar el flujo exacto de PSBT por QR paso a paso (sin necesitar comprar una Jade).
  - **Simulador de Cashu:** mint local en el teléfono que puede dejar de responder de forma controlada (el capítulo 5 no lo usa: su giro es Happy Pay, una plataforma de custodia inventada que congela los retiros).
  - **Simulador de Mostro P2P:** replica el flujo exacto de Mostro (libro de órdenes, tomar orden, pagar garantía, esperar confirmación fiat de una contraparte simulada, abrir disputa y recibir fallo del árbitro), **100 % offline**.
- **Pros:**
  - **100 % offline** desde el día 1.
  - **Cero fricción:** el alumno instala/abre una sola cosa y aprende los flujos exactos sin pelearse con configuraciones de red, puertos o bugs de apps externas.
  - **Control pedagógico total:** el juego sabe exactamente en qué botón falló el alumno, puede inyectar escenarios controlados (una mint que cae, una contraparte de Mostro que intenta estafar, un nodo caído) y la Jade/SeedSigner se vuelve accesible para todos.
- **Contras:**
  - Hay que diseñar y mantener las pantallas simuladas dentro del juego.
  - Si una app real (ej. Mostro) cambia mucho su interfaz, el simulador puede quedar algo desactualizado (aunque los *conceptos y el flujo* siguen siendo válidos).

### Estrategia 3: Enfoque progresivo / híbrido (posible punto medio) — **elegida**

> Se elige esta estrategia. En línea, la base es el **nivel A**: las apps simuladas del juego conectadas al regtest real. Las apps reales (**nivel B**) quedan para los talleres y para los alumnos avanzados. Ver la sección 0.

- **Camino principal (100 % offline):** todos los capítulos se pueden completar usando las **apps simuladas fieles** integradas en el teléfono de *Despierta*. Así el curso funciona en cualquier teléfono, sin internet y sin hardware físico.
- **Práctica real opcional / Talleres presenciales:** en capítulos clave (especialmente **Cap. 4 Lightning**, **Cap. 5 Cashu** y **Cap. 6 Mostro**), ofrecer un botón **"Probar con app real (Simulador)"** para quienes tengan conexión o estén en un taller presencial con servidor local —y ahí usar las APKs reales conectadas a `regtest` (o `signet`/taller) y una Jade física si el instructor lleva una.

---

## 6. Pruebas técnicas (PoC) pendientes

Con las decisiones de la sección 0 tomadas, estas son las pruebas que quedan:

1. **Reutilizar el cliente de Mostro (resuelto el 9 de diciembre de 2026):** descartado reutilizar código AGPL; con permiso del equipo de Mostro se imita el diseño y las etiquetas cortas con código propio en **Mostrón** (capítulo 6, ya programado).
2. **Peso y fluidez del APK en un Android modesto:** probar un prototipo mínimo (pantalla de chat y un nivel de *"La ruta"* con `CustomPainter` o Flame) en un teléfono barato con 2–3 GB de RAM. Medir el tamaño del APK y la memoria usada.
3. **Apps reales en regtest (solo para el nivel B, no bloquea el MVP):** probar LaChispa con el LNbits del curso, *ElCaju* o una wallet Cashu con la mint del curso, y *Mostro móvil* con un `mostrod` y un relay propios, incluido el pago de la garantía (hold invoice) desde una wallet regtest.
4. **Flujos simulados de Mostro y Jade:** la orden con disputa y clave del chat de Mostrón ya está programada (capítulo 6); queda implementar el flujo de firma PSBT de la cajita (capítulo 8, spec en `specs/08-the-fortress.md`).
5. **Distribución real en Cuba:** confirmar con la comunidad cómo prefieren recibir el APK (Telegram, Zapya, Zapstore) y comprobar que el hosting elegido es accesible desde Cuba.
6. **Corte vertical (MVP):** superado; los capítulos 0 al 7 ya están programados y jugables en Flutter. Quedan las pruebas de rendimiento y legibilidad en un Android real de 2–3 GB de RAM.

---

## 7. Riesgos y cuidados detectados

1. **APK falsas.** El capítulo 7 advierte contra las APK falsas, y el juego se distribuye como APK por Telegram o Zapya. Hay que firmar siempre con la misma clave, publicar la huella del certificado en cubabitcoin.org y en Nostr, y enseñar a comprobarla (puede ser un reto del juego). Zapstore puede ser otro canal.
2. **Escribir la semilla.** Escribir 12 palabras en una app es justo lo que piden las estafas. La semilla solo se escribe dentro de una app claramente ficticia del teléfono, y el juego debe repetir que en la vida real nunca se hace en una web ni en una app desconocida.
3. **Semillas del juego.** Las semillas generadas por el juego solo derivan direcciones regtest y el juego avisa de que no sirven para fondos reales. El giro final de la semilla comprometida refuerza esta idea.
4. **Pérdida de la partida.** Hay que ofrecer un código o archivo de exportación de la partida, útil también para quien cambia de teléfono.
5. **Pruebas anónimas sin conexión.** Decidido (7 de diciembre de 2026): las respuestas de cualquier prueba **nunca salen del teléfono**. Hoy el juego no tiene prueba final (decisión de la persona, 10 de diciembre de 2026): la comprobación son las preguntas de Faro, o de quien guíe, dentro de cada capítulo, y no se guardan. Coste: Cuba Bitcoin no puede medir lo aprendido en conjunto. Si algún día se quiere medir, la vía compatible es que el jugador comparta su resultado por su cuenta, sin datos que lo identifiquen.
6. **Certificado.** Si los retos se verifican en el teléfono, alguien puede saltárselos. Como el premio es simbólico no es grave, pero el certificado "oficial" podría emitirse solo en un taller. (La prueba final se quitó: decisión de la persona, 10 de diciembre de 2026.)
7. **Sanciones.** Nada de servicios de terceros en tiempo de ejecución (fuentes, CDNs, analítica): todo va dentro del APK. Comprobar desde Cuba que el servidor es accesible.
8. **Actualizaciones.** Cada versión del APK se descarga entera. Conviene agrupar las actualizaciones o permitir descargar el contenido nuevo (guiones e imágenes) por separado.
9. **Formato de los guiones: decidido, YAML.** Se genera fácilmente con IA, se revisa en Git y se valida con `tools/lint-content` (que también comprueba `app/lib/phone/ui_strings.dart`, con batería de pruebas en `tools/tests/run`). Se descarta Ink porque no hay garantía de un motor usable en Dart. Hay que diseñar un esquema pequeño para las ramas de diálogo, que en YAML se alargan rápido.
