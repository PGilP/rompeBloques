# Design

## Context

El estado de la partida está en `game_state` (tablero como `Array[int]`, bandeja como ids de pieza) y `score_model`. Los estilos están en el autoload `StyleManager`. Todo son datos simples, como se decidió en `2-add-core-gameplay`.

## Goals / Non-Goals

**Goals:**
- Guardar y restaurar sin perder nada observable.
- Que un archivo dañado nunca impida arrancar.

**Non-Goals:**
- Guardado en la nube o entre dispositivos.
- Migraciones complejas: solo se deja preparado un campo de versión.

## Decisions

### Dos archivos JSON en `user://`
- `user://profile.json`: `{version, best, unlocked, selected_start}`.
- `user://current_game.json`: `{version, board, tray, score, streak, misses, style}`.

Separarlos aísla los fallos (spec "Datos dañados") y permite borrar la partida sin tocar el perfil. `user://` es la carpeta de datos privada de la app. En Windows está en `%APPDATA%\Godot\app_userdata\RompeBloques\`, útil para inspeccionar o corromper archivos a mano al probar.

Alternativa: `ConfigFile` o recursos `.tres`. JSON es legible, se edita con cualquier editor y no ejecuta código al cargarse (un `.tres` sí podría).

### Escritura segura
Escribir en `<archivo>.tmp` y renombrarlo después con `DirAccess.rename`. Si el sistema mata la app a mitad de escritura, queda el archivo anterior intacto.

### Serialización en cada modelo
`game_state.to_dict()` / `from_dict(d) -> bool`, igual en `score_model` y `StyleManager`. `from_dict` valida antes de aplicar nada: 64 celdas con valores 0..7, 3 huecos con ids existentes en el catálogo o vacíos, números no negativos y estilos existentes. Si algo falla devuelve `false` y el estado no cambia. Esta validación se cubre con tests headless sin tocar disco.

### `SaveService` como autoload
Centraliza rutas, lectura y escritura. Guarda la partida al recibir `placed`, al salir al menú y en `_notification`:
- `NOTIFICATION_APPLICATION_PAUSED`: Android manda la app a segundo plano.
- `NOTIFICATION_WM_CLOSE_REQUEST`: cierre de la ventana en escritorio.

Borra `current_game.json` al recibir `game_over` y al pulsar "Jugar". Guarda el perfil cuando cambian el récord, los desbloqueos o la selección.

### Validación en el arranque
Al iniciar, `SaveService` carga ambos archivos. Si `profile.json` es inválido se usan los valores por defecto. Si `current_game.json` es inválido se borra, para no ofrecer "Continuar" sobre algo que fallará.

## Risks / Trade-offs

- [Guardar en cada colocación desgasta o ralentiza] → Son unos 2 KB por guardado. Despreciable.
- [Cambios futuros del formato rompen partidas guardadas] → El campo `version` permite detectar formatos antiguos y descartarlos limpiamente.
