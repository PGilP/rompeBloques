# Design

## Context

`tray_view.gd` gestiona el arrastre y calcula la celda de origen redondeando. `board_view.gd` dibuja con `_draw()`. `game_state` emite `placed(result)` con filas, columnas, puntos y racha (`3-add-scoring`). Este change solo añade presentación.

## Goals / Non-Goals

**Goals:**
- La sombra usa exactamente el mismo cálculo de celda que el soltar, para que nunca haya diferencias entre lo que se ve y lo que pasa.
- Efectos que no bloqueen la partida.

**Non-Goals:**
- Sonido y vibración (fuera de alcance del proyecto por ahora).
- Aspecto final de los efectos según el estilo (lo adapta `5-add-art-styles`).

## Decisions

### Un único cálculo de celda destino
Extraer el redondeo actual de `tray_view.gd` a una función `target_cell(drag_position) -> Vector2i` que usan tanto la sombra (en cada movimiento) como el soltar.

### Consulta sin efectos en el modelo
`board_model.lines_completed_by(piece, origin) -> {rows, cols}` simula la colocación sobre una copia del array y no modifica el tablero. La sombra solo se recalcula cuando cambia la celda destino, no en cada píxel.

### Sombra y resaltado en `board_view`
`board_view` recibe `set_preview(cells, rows, cols)` y `clear_preview()` y los dibuja en `_draw()`: sombra con el color de la pieza al 35 % de opacidad y líneas resaltadas con un velo claro. Así todo el dibujo del tablero queda en un único sitio.

### Animaciones con Tween y escenas de efecto
- La lógica ya ha vaciado las celdas antes de que empiece la animación. Por eso las celdas animadas son nodos aparte (`scenes/effects/cleared_cell.tscn`) que se crean en la posición de cada celda eliminada, se encogen y se desvanecen con un `Tween` y se borran solas (`queue_free`). Esto garantiza que la animación no bloquea el juego.
- Partículas con `CPUParticles2D` (compatible con el renderizador Compatibility en todos los móviles), una ráfaga corta por línea.
- Texto flotante: `scenes/effects/floating_text.tscn` (`Label`) que sube y se desvanece con un `Tween` en unos 0,8 s.
- Retorno a la bandeja: `Tween` de la posición de la pieza arrastrada hasta su hueco (0,15 s).

Alternativa: `AnimationPlayer`. Es más visual en el editor, pero para animaciones creadas por código en tiempo de ejecución `Tween` es más simple de leer.

### Atenuado de piezas
Tras cada `tray_changed` o `board_changed`, `tray_view` consulta `board_model.fits_anywhere` para cada pieza y aplica `modulate.a = 0.4` a las que no caben.

## Risks / Trade-offs

- [Demasiados nodos de efecto en móviles lentos] → Como máximo 64 celdas animadas a la vez, de vida corta y liberadas al terminar.
- [Recalcular la sombra en cada movimiento] → Solo se recalcula al cambiar la celda destino.
