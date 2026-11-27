# Proposal

## Why

Ahora mismo, al cerrar la app se pierden el récord, los estilos desbloqueados y la partida en curso. En el móvil eso pasa a menudo: llega una llamada, se cambia de app o el sistema la cierra. Sin guardado, ni el récord ni la colección de estilos tienen sentido.

## What Changes

- Guardar en el dispositivo el récord, los estilos desbloqueados y el estilo inicial seleccionado.
- Guardar automáticamente la partida en curso (tablero, bandeja, puntuación, racha y estilo actual) tras cada colocación y al pasar la app a segundo plano o cerrarla.
- Botón "Continuar" en el menú cuando hay una partida guardada. "Jugar" pasa a significar "nueva partida" y descarta la guardada.
- Borrar la partida guardada al terminar la partida.
- Tolerancia a archivos dañados: el juego arranca igualmente sin fallar.

## Capabilities

### New Capabilities
- `persistence`: qué datos sobreviven al cierre de la app, cuándo se guardan, cómo se reanuda una partida y qué pasa si los datos están dañados.

### Modified Capabilities

## Impact

- Nuevo autoload `SaveService` y dos archivos JSON en `user://`.
- `game_state`, `score_model` y `StyleManager` ganan métodos para convertirse a diccionario y restaurarse desde él.
- El menú muestra "Continuar" según haya o no partida guardada.
- Requiere `5-add-art-styles` archivado.
