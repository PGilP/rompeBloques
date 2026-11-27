# Tasks

## 1. Lógica de estilos

- [x] 1.1 Crear `scripts/logic/style_rotation.gd` con `pick_next` y `unlock`; verificar con `tests/test_style_rotation.gd` que nunca repite el actual, que con semilla fija salen los 4 restantes y que `unlock` devuelve true solo la primera vez
- [x] 1.2 Crear `ArtStyle` y los 5 recursos `styles/*.tres` con sus colores; comprobar en el Inspector del editor que se abren y editan

## 2. Dibujo por estilo

- [x] 2.1 Crear `block_painter.gd` con los 5 pintores y una escena de muestrario `scenes/debug/style_gallery.tscn` que pinte las 7 familias en los 5 estilos; comprobar con F6 (ejecutar escena actual) que los estilos se distinguen y las familias contrastan
- [x] 2.2 Crear el autoload `StyleManager` (Project > Project Settings > Globals > Autoload) y hacer que `board_view`, `piece_view`, `tray_view`, el marcador y los efectos dibujen con el estilo actual; comprobar con F5 cambiando el estilo por código que todo se repinta

## 3. Cambio y desbloqueo en partida

- [x] 3.1 Conectar `placed` con `board_empty` a `StyleManager` para cambiar al azar y desbloquear; comprobar con un tablero preparado que vaciarlo cambia el estilo sin alterar la puntuación ni la bandeja
- [x] 3.2 Añadir la transición por captura y desvanecido y el aviso "¡Nuevo estilo: X!"; comprobar con F5 que la transición dura menos de 1 s, que se puede seguir arrastrando y que el aviso no se repite con estilos ya desbloqueados

## 4. Menú y navegación

- [x] 4.1 Mover la pantalla de juego a `scenes/game.tscn` y convertir `main.tscn` en un contenedor que muestra `scenes/menu.tscn` al arrancar; comprobar con F5 que se abre el menú
- [x] 4.2 Crear el menú con nombre, récord, "Jugar" y el selector de estilos (candado en los bloqueados); comprobar con F5 que solo se pueden seleccionar los desbloqueados y que el fondo cambia al seleccionar
- [x] 4.3 Añadir la pausa ("Seguir jugando" y "Salir al menú") y el botón "Menú" en el fin de partida; comprobar con F5 cada botón y que "Jugar otra vez" usa el estilo seleccionado en el menú

## 5. Verificación integrada

- [x] 5.1 Jugar desde el menú hasta vaciar el tablero al menos una vez, volver al menú, elegir el estilo desbloqueado y empezar con él; ejecutar los tests headless y verificar que pasan

## Workflow follow-up

- Archivar este change antes de aplicar `6-add-persistence`.
