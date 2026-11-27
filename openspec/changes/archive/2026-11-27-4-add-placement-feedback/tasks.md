# Tasks

## 1. Consultas de lógica

- [x] 1.1 Añadir `board_model.lines_completed_by(piece, origin)` sin modificar el tablero; verificar con tests que devuelve las filas y columnas correctas y que el tablero queda igual
- [x] 1.2 Extraer `target_cell(drag_position)` en `tray_view.gd` y usarlo al soltar; comprobar con F5 que colocar sigue funcionando igual que antes

## 2. Previsualización

- [x] 2.1 Añadir `set_preview` / `clear_preview` a `board_view.gd` y dibujar la sombra al 35 % durante el arrastre; comprobar con F5 que aparece solo en posiciones válidas y que al soltar la pieza cae justo ahí
- [x] 2.2 Resaltar las filas y columnas que se completarían; comprobar con F5 que aparece al acercar la pieza que completa una línea y desaparece al apartarla
- [x] 2.3 Atenuar en la bandeja las piezas que no caben; comprobar con F5 llenando el tablero hasta que el 3x3 no quepa

## 3. Animaciones

- [x] 3.1 Animar el retorno de la pieza a su hueco con un Tween; comprobar con F5 soltando fuera del tablero
- [x] 3.2 Crear `scenes/effects/cleared_cell.tscn` con encogido, desvanecido y partículas; comprobar con F5 que una fila eliminada se anima en 0,5 s o menos y que se puede arrastrar otra pieza mientras tanto
- [x] 3.3 Crear `scenes/effects/floating_text.tscn` y mostrar puntos, "¡Combo xN!" y "¡Tablero limpio!" según el resultado de `placed`; comprobar con F5 cada caso y que no aparece texto sin líneas

## 4. Verificación integrada

- [x] 4.1 Jugar una partida y revisar todos los escenarios del spec; ejecutar los tests headless y verificar que pasan

## Workflow follow-up

- Archivar este change antes de aplicar `5-add-art-styles`.
