# Design

## Context

`game_state.gd` ya coloca piezas, elimina líneas y emite señales (`2-add-core-gameplay`). Falta calcular los puntos con las reglas de `specs/scoring/spec.md`.

## Goals / Non-Goals

**Goals:**
- Todas las reglas de puntuación en una clase pura y testeable.
- Las constantes (10 por celda, 500 de premio, 3 fallos) en un solo sitio para ajustarlas jugando.

**Non-Goals:**
- Textos flotantes de "+320" o "¡Combo!" (change `4-add-placement-feedback`).
- Guardar el récord en disco (change `6-add-persistence`).

## Decisions

### `score_model.gd` independiente
`scripts/logic/score_model.gd` (`RefCounted`) guarda `score`, `best`, `streak` y `misses` (colocaciones seguidas sin líneas). Tiene un único método de entrada:
`register_placement(cells_placed: int, cells_cleared: int, lines_cleared: int, board_empty: bool) -> int`, que devuelve los puntos ganados.
`game_state` lo llama tras eliminar líneas con los datos que ya conoce. El modelo de puntuación no sabe nada del tablero.

Alternativa: calcular dentro de `game_state`. Mezclaría dos responsabilidades y complicaría los tests de puntuación.

### Resultado de colocación como diccionario
`game_state.place_from_tray` construye internamente un `PlacementResult` (Dictionary con `cells_placed`, `rows`, `cols`, `cells_cleared`, `board_empty`, `points`, `streak`). Lo emite en una señal nueva `placed(result)`. El marcador ahora y los efectos del change siguiente lo usan sin recalcular nada.

### Señales nuevas
- `score_changed(score: int, best: int, streak: int)` para el marcador.
- `game_over` pasa a incluir `(score, best, is_new_best)`.

### Récord de sesión
`best` vive en `score_model` y se conserva al empezar una partida nueva, porque `new_game()` reinicia score, streak y misses pero no best. `6-add-persistence` lo cargará y guardará en disco.

## Risks / Trade-offs

- [Las puntuaciones crecen demasiado rápido con racha alta] → Multiplicador lineal (no exponencial) y constantes ajustables. Los tests usan las constantes por nombre, no números mágicos, salvo los escenarios del spec.
