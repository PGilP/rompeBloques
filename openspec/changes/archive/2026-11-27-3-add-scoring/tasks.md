# Tasks

## 1. Modelo de puntuación

- [x] 1.1 Crear `scripts/logic/score_model.gd` con puntos por celda y por líneas; verificar con `tests/test_score_model.gd` los escenarios de 83 y 301 puntos del spec
- [x] 1.2 Implementar la racha y los fallos; verificar con tests los escenarios de racha (642 puntos, dos fallos no la rompen, tres sí)
- [x] 1.3 Implementar el premio por tablero vacío, el récord y `new_game()`, que conserva el récord; verificar con tests

## 2. Integración en la partida

- [x] 2.1 Hacer que `game_state.gd` construya el resultado de colocación, llame a `score_model` y emita `placed` y `score_changed`; verificar con un test en `tests/test_game_state.gd` que una fila completada emite los puntos correctos
- [x] 2.2 Ampliar la señal `game_over` con puntuación, récord y si es nuevo récord; verificar con un test

## 3. Interfaz

- [x] 3.1 Crear el marcador en `HudArea` (puntuación, récord y racha "xN" cuando es 2 o más); comprobar con F5 que se actualiza al colocar y al completar líneas seguidas
- [x] 3.2 Mostrar en la pantalla de fin de partida la puntuación, el récord y "¡Nuevo récord!" cuando proceda; comprobar con F5 en dos partidas, una superando el récord y otra no

## Workflow follow-up

- Archivar este change antes de aplicar `4-add-placement-feedback`.
