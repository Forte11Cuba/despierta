# *Despierta*: aprender Bitcoin jugando

**Español** · [English](README.md)

El curso es un juego con historia que se juega desde el teléfono. Algo falla en el sistema: el cajero no tiene dinero, la app del banco está caída y tu salario se derrite cada mes. Poco a poco despiertas y descubres Bitcoin.

- **Funciona sin internet.** Se instala como app (APK) que se puede pasar por Zapya, Telegram o USB, y todo el curso se completa sin conexión.
- **Dinero de mentira, flujos de verdad.** Practicas con wallets, Lightning, Cashu y Mostro dentro del juego, con los mismos pasos que las apps reales. Con conexión o en un taller, puedes usar el Simulador (red regtest) y apps reales como LNbits, LaChispa o Mostro. Nadie arriesga dinero real.
- **Minijuegos y retos** de dificultad creciente, como encontrar rutas de pago en Lightning o resolver una disputa en un mercado P2P.
- **Hecho en Flutter** (APK y versión web). El backend en Rust, para el Modo Simulador real, llegará más adelante: hoy todo el juego funciona sin él.

## Documentos

- **Plan de estudio:** [docs/curriculum.md](docs/curriculum.md). Qué se aprende en cada capítulo.
- **Notas del juego:** [docs/game-design.md](docs/game-design.md). La historia, el estilo y las mecánicas.
- **Arquitectura y tecnología:** [docs/architecture.md](docs/architecture.md). Decisiones técnicas, infraestructura, costes y riesgos.

## Estructura del repositorio

| Carpeta | Contenido |
|---|---|
| `docs/` | Documentación del producto |
| `specs/` | Especificaciones de capítulos y funcionalidades |
| `content/` | Contenido del juego: guiones en YAML, preguntas y manuales. Las reglas de tono están en `content/canon/tone.md` y el formato de los guiones en `content/schema/script.md` |
| `app/` | El juego: app Flutter (Android, Linux y web) |
| `tools/` | Validadores y compiladores de contenido |

## Contribuir con contenido

Antes de proponer cambios en `content/` o en `app/lib/phone/ui_strings.dart`, pasa el validador y sus pruebas (necesita Python 3 y PyYAML):

```bash
pip install pyyaml
tools/lint-content
tools/tests/run
```

## Licencia

- **Código** (`app/`, `tools/`): [MIT](LICENSE).
- **Contenido** (`content/`, `docs/`, `specs/` e imágenes): [CC BY-SA 4.0](content/LICENSE). Puedes traducirlo y adaptarlo si citas la fuente y compartes con la misma licencia.
- El nombre y el logo de **Cuba Bitcoin** no están incluidos en estas licencias: una versión modificada no puede presentarse como la oficial.

## Comunidad

- **Web:** https://cubabitcoin.org
- **Telegram:** https://t.me/Cuba_Bitcoin

> Borrador. El temario se está preparando a partir de la 3ra edición (enero 2027).
