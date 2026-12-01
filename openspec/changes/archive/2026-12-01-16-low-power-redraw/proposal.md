# Proposal

## Why

Godot redibuja la pantalla entera en cada fotograma, al ritmo de la pantalla del móvil (60 Hz o más), aunque no cambie nada. En un puzle la pantalla está quieta casi todo el tiempo, mientras el jugador piensa la jugada, y aun así la CPU y la GPU trabajan sin parar y gastan batería.

## What Changes

- Se activa el modo de bajo consumo del procesador de Godot (`application/run/low_processor_mode`). Con él, la pantalla solo se redibuja cuando algo cambia: un toque, una animación o un repintado pedido por el código. El resto del tiempo el juego espera sin dibujar.
- No cambia nada de lo que se ve. Las animaciones (colocar, borrar líneas, la puntuación contando, el arrastre) siguen igual de fluidas porque mientras duran sí se redibuja.
- Fuera de alcance, para un cambio posterior:
  - las animaciones que no paran nunca: la lluvia y la respiración de "Jugar" en el menú, el latido de la muestra seleccionada y el aura del hueco mágico cuando guarda un hechizo. Mientras se ven, siguen obligando a redibujar sin parar, así que el ahorro de este cambio se nota en la partida sin hechizo guardado y no en el menú;
  - limitar los fps a 60.

## Capabilities

### New Capabilities

(ninguna)

### Modified Capabilities

- `app-shell`: nuevo requisito para que la pantalla no se redibuje cuando no cambia nada.

## Impact

- `project.godot`: una opción nueva en `[application]`.
- `README.md`: una nota sobre el consumo y sobre qué animaciones siguen redibujando.
- Tests en `tests/test_app_shell.gd`.
- Sin cambios en el código del juego, el guardado ni el aspecto.
