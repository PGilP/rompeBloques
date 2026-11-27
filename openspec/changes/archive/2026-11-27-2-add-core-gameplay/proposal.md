# Proposal

## Why

Tras `1-bootstrap-godot-project` hay una cuadrícula vacía, pero no se puede jugar. Este change añade el bucle principal: recibir 3 piezas, arrastrarlas al tablero, eliminar filas y columnas completas y perder cuando no caben. Es la primera versión jugable de verdad.

## What Changes

- Catálogo de 35 piezas sin rotación: punto, líneas de 2 a 5, cuadrados 2x2 y 3x3, esquinas, L de 4 y 5 celdas, T y S/Z, cada orientación como pieza distinta.
- Tablero 8x8 con colocación válida o inválida y eliminación simultánea de filas y columnas completas.
- Generador aleatorio con pesos: cuanto más lleno está el tablero, más probables son las piezas pequeñas.
- Bandeja de 3 piezas con arrastrar y soltar; al usar las 3 llega una tanda nueva.
- Detección del fin de partida y pantalla para volver a jugar.
- Tests headless de toda la lógica.

## Capabilities

### New Capabilities
- `piece-catalog`: qué piezas existen, su forma y su color, sin rotación.
- `board`: reglas del tablero, es decir, cuándo se puede colocar una pieza y cómo se eliminan filas y columnas.
- `piece-generation`: cómo se eligen las piezas de cada tanda según lo lleno que está el tablero.
- `piece-tray`: la bandeja de 3 piezas y la interacción de arrastrar y soltar.
- `game-session`: inicio de partida, fin de partida y reinicio.

### Modified Capabilities

## Impact

- Nuevos scripts de lógica en `scripts/logic/` (catálogo, tablero, generador, estado de partida) y sus tests en `tests/`.
- Nuevas vistas en `scripts/ui/` y `scenes/` (pieza, bandeja, pantalla de fin de partida); `board_view.gd` pasa a dibujar celdas ocupadas.
- Requiere `1-bootstrap-godot-project` archivado.
