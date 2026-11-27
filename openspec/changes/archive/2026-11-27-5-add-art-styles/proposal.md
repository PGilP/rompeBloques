# Proposal

## Why

Vaciar el tablero es la jugada más difícil, y ahora solo da 500 puntos. Si además cambia el estilo artístico a uno al azar y lo desbloquea para siempre, tiene una recompensa visual y una colección que completar. Esa es la seña de identidad del juego. Para poder elegir con qué estilo desbloqueado empezar hace falta un menú principal.

## What Changes

- 5 estilos artísticos dibujados por código: Neón, Minimalista pastel, Pixel art retro, Madera y Gominolas. Cada uno cambia el fondo, el tablero, los bloques, los textos y los efectos.
- Al vaciar el tablero, el estilo cambia a otro al azar con una transición, y ese estilo queda desbloqueado.
- Aviso de "nuevo estilo desbloqueado" la primera vez que aparece uno.
- Menú principal con botón Jugar, récord y selector del estilo inicial entre los desbloqueados (los bloqueados se ven con candado).
- Botón de pausa en la partida para volver al menú, y botón "Menú" en el fin de partida.
- **BREAKING**: la aplicación pasa a abrir el menú principal en lugar de la pantalla de juego.

## Capabilities

### New Capabilities
- `art-styles`: catálogo de estilos visuales, cambio aleatorio al vaciar el tablero, desbloqueo y estilo con el que empieza la partida.
- `main-menu`: menú principal, selector de estilo y navegación entre menú y partida.

### Modified Capabilities
- `app-shell`: la pantalla inicial pasa a ser el menú principal.

## Impact

- Nuevo autoload `StyleManager`, recursos de estilo en `styles/` y un pintor de bloques compartido por todas las vistas.
- `board_view`, `piece_view`, `tray_view`, el marcador y los efectos dejan de usar colores fijos.
- `main.tscn` pasa a alternar entre `menu.tscn` y `game.tscn` (la pantalla de juego actual se mueve a `game.tscn`).
- Los desbloqueos solo duran mientras la app está abierta hasta `6-add-persistence`.
- Requiere `4-add-placement-feedback` archivado.
