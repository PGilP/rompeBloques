# Proposal

## Why

Con `2-add-core-gameplay` ya se puede jugar, pero no hay objetivo: en modo infinito la puntuación es lo que da sentido a cada partida. Además, la racha y el premio por tablero vacío recompensan jugar con estrategia en lugar de solo sobrevivir.

## What Changes

- Puntos por cada celda colocada.
- Puntos por eliminar líneas, que crecen con el número de líneas eliminadas a la vez.
- Racha (combo): multiplica los puntos de líneas mientras se sigan eliminando líneas, y se pierde tras 3 colocaciones seguidas sin eliminar nada.
- Premio fijo por dejar el tablero vacío.
- Marcador con puntuación actual, récord y racha.
- Récord de la sesión y pantalla de fin de partida con puntuación final, récord y aviso de nuevo récord.

## Capabilities

### New Capabilities
- `scoring`: cálculo de puntos, racha, premio por tablero vacío, récord y cómo se muestran al jugador.

### Modified Capabilities

## Impact

- Nuevo `scripts/logic/score_model.gd` con sus tests.
- `game_state.gd` pasa a calcular la puntuación en cada colocación y a emitir nuevas señales.
- Nueva vista del marcador en `HudArea`. La pantalla de fin de partida muestra los puntos.
- El récord solo dura mientras la app está abierta hasta `6-add-persistence`.
- Requiere `2-add-core-gameplay` archivado.
