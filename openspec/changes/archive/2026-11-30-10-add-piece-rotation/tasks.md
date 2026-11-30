# Tasks

## 1. Lógica del giro

- [x] 1.1 En `scripts/logic/piece_catalog.gd`, construir en `_build()` la tabla de giros (90° en sentido horario) y añadir `rotated_id(id)` y `orientations(id)`, comentadas en español. Verificar con tests nuevos en `tests/test_piece_catalog.gd`: cada pieza tiene giro dentro del catálogo, con la misma familia, grupo y número de celdas; 4 giros vuelven al original; `rotated_id("t_down") == "t_left"`, `rotated_id("line4_v") == "line4_h"` y `rotated_id("square2") == "square2"`; `orientations` da 1 pieza para el punto, 2 para las líneas y 4 para la T
- [x] 1.2 En `scripts/logic/game_state.gd`, añadir `rotation_enabled`, `rotate_tray_piece(slot)` y `piece_fits(piece)`, y usar `piece_fits` en `check_game_over()`. Verificar con tests en `tests/test_game_state.gd`: girar cambia el id y emite `tray_changed` y `turn_finished` sin tocar la puntuación ni el tablero; en el modo clásico, en un hueco vacío o con la partida terminada no gira y devuelve false; con un tablero en el que la línea de 4 solo cabe en horizontal y en la bandeja solo `line4_v`, la partida sigue con giro y termina sin giro
- [x] 1.3 Guardar el modo en `to_dict()` / `from_dict()` como campo opcional `"rotation"`. Verificar con tests: guardar y cargar conserva el modo y las piezas giradas; un diccionario sin `"rotation"` carga en el modo clásico; `"rotation": "sí"` se rechaza sin cambiar nada

## 2. Bandeja

- [x] 2.1 En `scripts/ui/piece_view.gd`, añadir `draw_offset` para poder girar la pieza sobre su centro, sin cambiar cómo se ve con el offset a cero. Verificar con los tests de la bandeja y del juego que ya existen (deben seguir pasando)
- [x] 2.2 En `scripts/ui/tray_view.gd`, distinguir tap de arrastre con `TAP_MAX_DISTANCE`. En el modo con giro, un tap llama a `state.rotate_tray_piece` y anima el giro (`ROTATE_TIME = 0.12`). Atenuar con `state.piece_fits`. Verificar con tests en `tests/test_gameplay_ui.gd`, simulando toques: con giro, un tap gira la pieza del hueco y no coloca nada; un arrastre hasta el tablero coloca sin girar; en el modo clásico, un tap no cambia la pieza; con giro, una pieza que solo cabe girada no se ve atenuada
- [x] 2.3 Comprobar con F5 en el editor (con el modo con giro activado a mano en el código si el menú aún no está hecho): tocar una pieza la gira con una animación corta alrededor de su centro, tocar 4 veces la deja como estaba, y arrastrar sigue funcionando igual que antes
- [x] 2.4 En `scripts/ui/tray_view.gd`, no levantar la pieza al pulsar: levantarla cuando el dedo se aleje más de `TAP_MAX_DISTANCE`. Un tap no mueve la pieza en ningún modo. Ajustar los tests de `tests/test_gameplay_ui.gd` que dan por hecho que se levanta al pulsar (por ejemplo, `test_segundo_dedo_se_ignora`). Verificar con tests nuevos: tocar sin mover no levanta la pieza (`is_dragging()` falso y la pieza visible en su hueco) en los dos modos, y mover el dedo más de `TAP_MAX_DISTANCE` sí la levanta

## 3. Récord por modo y guardado

- [x] 3.1 En `scripts/save/save_service.gd`, añadir `best_rotation`, `rotation_enabled`, `best_for(rotation)` y `update_best(value, rotation)`, leídos como opcionales en `load_profile()` y escritos en `save_profile()`. Verificar con tests en `tests/test_save_service.gd`: un perfil antiguo `{"version":1,"best":959,...}` carga con 959 en el clásico, 0 con giro y el interruptor apagado; los dos récords y el interruptor sobreviven a guardar y cargar; un `"best_rotation"` negativo o un `"rotation_enabled"` que no sea booleano invalida el perfil (récords a 0 y solo Neón)
- [x] 3.2 En `scripts/ui/main.gd` y `scripts/ui/game_controller.gd`, quitar `best_score` de `Main`, pasar el modo a la partida y usar el récord del modo: al empezar sale del interruptor, al continuar sale de la partida guardada. Verificar con tests en `tests/test_persistence_flow.gd`: una partida con giro actualiza solo `best_rotation`; continuar una partida con giro con el interruptor apagado sigue en el modo con giro; el marcador y el fin de partida muestran el récord del modo

## 4. Menú

- [x] 4.1 En el editor, abrir `scenes/menu.tscn`. En el panel **Escena**, seleccionar `Center/Box`, pulsar **+** (Añadir nodo hijo), buscar **CheckButton** y añadirlo. Arrastrarlo en el árbol para que quede justo debajo de `PlayButton`. Renombrarlo `RotationSwitch` y, en el menú contextual, marcar **% Acceso como nombre único**. En el **Inspector**, poner Text = "Girar piezas", Size Flags > Horizontal = **Shrink Center** y Theme Overrides > Font Sizes > Font Size = 40. Guardar con Ctrl+S. Verificar con F5 que se ve el interruptor bajo "Jugar" y que el resto del menú no se descoloca
- [x] 4.2 En `scripts/ui/menu_controller.gd`, leer el estado del interruptor de `SaveService.rotation_enabled`; al cambiarlo, guardar el perfil y mostrar el récord del modo. Dar al interruptor los colores del estilo y mayúsculas en Píxel. Verificar con tests en `tests/test_main_menu.gd`: el interruptor arranca como en el perfil; cambiarlo actualiza el texto del récord y el perfil guardado; "Jugar" con el interruptor activado abre una partida con `rotation_enabled == true`
- [x] 4.3 Comprobar con F5: activar el interruptor, jugar, tocar piezas para girarlas, perder y ver el récord del modo con giro; volver al menú, apagar el interruptor y ver el récord del clásico; cerrar y reabrir el juego y ver que el interruptor sigue como estaba. Probar con los 5 estilos que el interruptor se lee bien

## 5. Cierre

- [x] 5.1 Actualizar `README.md` (modo con giro, tocar para girar y campos nuevos de `profile.json` y `current_game.json`). Ejecutar todos los tests headless y verificar que pasan:
  `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd`
- [x] 5.2 Exportar la APK de depuración, instalarla en el móvil y comprobar con el dedo que un toque corto gira y que un arrastre corto no gira por error. Si hace falta, ajustar `TAP_MAX_DISTANCE`

## Workflow follow-up

- Archivar este change cuando se haya probado en el móvil.
