# Proposal

## Why

Eliminar líneas es el momento más satisfactorio del juego, pero ahora solo se ve en la pantalla. En el móvil, una pequeña vibración al limpiar una fila o columna lo hace más tangible y es la respuesta que el jugador espera en este tipo de puzzles.

## What Changes

- El móvil emite una vibración corta cada vez que una colocación elimina al menos una fila o columna.
- Es una sola vibración por colocación, de la misma duración aunque se eliminen varias líneas a la vez.
- No vibra al colocar sin eliminar líneas, al soltar una pieza en una posición inválida ni en los menús.
- La vibración está siempre activa: no hay interruptor para desactivarla (si molesta, se añadirá en otro change).
- La exportación de Android declara el permiso de vibración, necesario para que el sistema la permita.
- En escritorio no ocurre nada; en la versión web vibra solo si el navegador lo admite.

## Capabilities

### New Capabilities

### Modified Capabilities
- `placement-feedback`: se añade la vibración al eliminar líneas, junto a la animación y los textos flotantes que ya responden a ese momento.

## Impact

- Nuevo script de presentación que vibra al recibir la eliminación de líneas de `GameState`, conectado desde `game_controller.gd`.
- `export_presets.cfg`: permiso de vibración en el preset de Android.
- Tests headless que comprueban cuándo se pide vibrar (sin vibrar de verdad).
- `README.md`: mención de la vibración y del permiso.
- Requiere `7-add-android-export` archivado.
