# Esquema de las preguntas (`questions.yaml`)

Las pruebas del juego (el diagnóstico inicial y la prueba final) viven en `content/chapters/<NN-nombre>/questions.yaml`. Un guion las abre con una escena `kind: quiz` (ver [script.md](script.md), §9).

```yaml
sets:
  - id: diagnostic                     # Lo que pone `quiz:` en el guion
    title: Diagnóstico del fallo
    subtitle: Tus respuestas no salen de este teléfono.
    start: Empezar                     # Botón para empezar
    later: Ahora no                    # Botón para dejarlo para luego
    done: Diagnóstico guardado.        # Pantalla final
    show_results: false                # No se muestra la nota ni las respuestas correctas
    questions:
      - id: q1
        chapter: 1                     # Capítulo que mide
        text: "Un enunciado corto, con una situación."
        options:                       # 3 o 4 respuestas + "No lo sé", en este orden
          - { id: a, text: "Una respuesta." }
          - { id: b, text: "La respuesta correcta.", correct: true }
          - { id: c, text: "Otra respuesta." }
          - { id: idk, text: "No lo sé", dont_know: true }
```

- Las preguntas salen una por pantalla, en el orden del archivo. Las opciones también salen en el orden del archivo (así la prueba inicial y la final son iguales).
- "No lo sé" se guarda aparte: no cuenta como fallo ni como acierto.
- Los textos pueden llevar bloque `m`/`f`/`n` como en los guiones.
- Las respuestas se guardan solo en el teléfono.

## Reglas para `lint-content`

**Errores:**
- Cada conjunto tiene `id`, `title`, `start`, `later`, `done` y `questions`; ids de conjunto y de pregunta únicos.
- Cada pregunta tiene `id`, `chapter`, `text` y `options`.
- Entre 4 y 5 opciones: de 3 a 4 respuestas más una de "No lo sé".
- Exactamente una opción con `correct: true` y exactamente una con `dont_know: true`, que es la última. Nunca las dos en la misma opción.
- Ids de opción únicos dentro de la pregunta.
- Textos con género con sus tres variantes; placeholders válidos.

**Avisos:**
- Todos los términos de `forbidden-terms.yaml` (como en los manuales).
