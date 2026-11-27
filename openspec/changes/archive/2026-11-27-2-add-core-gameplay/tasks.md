# Tasks

## 1. Catálogo de piezas

- [x] 1.1 Crear `scripts/logic/piece_catalog.gd` con las 35 piezas (id, familia, celdas normalizadas) y comprobar con `tests/test_piece_catalog.gd` que hay 35 ids únicos, ninguna forma repetida y el número de celdas esperado por familia
- [x] 1.2 Añadir a los tests la comprobación de que todas las piezas tienen sus celdas conectadas y verificar que el ejecutor headless pasa

## 2. Modelo del tablero

- [x] 2.1 Crear `scripts/logic/board_model.gd` con tablero 8x8 vacío, `can_place` y `place`; verificar con `tests/test_board_model.gd` los casos de posición libre, celda ocupada y fuera del tablero
- [x] 2.2 Implementar la detección y eliminación simultánea de filas y columnas; verificar con tests una fila, fila+columna (15 celdas), dos filas (16 celdas), ninguna línea y que las celdas de otras filas no se mueven
- [x] 2.3 Implementar `fits_anywhere(pieza)` y `filled_count()`; verificar con tests un tablero lleno salvo una celda (solo cabe el punto) y un tablero vacío (cabe todo)

## 3. Generador de piezas

- [x] 3.1 Crear `scripts/logic/piece_generator.gd` con la fórmula de pesos de design.md y un `RandomNumberGenerator` inyectable; verificar con tests que una tanda tiene 3 piezas del catálogo
- [x] 3.2 Añadir tests estadísticos con semilla fija: tendencia de piezas pequeñas/grandes al llenar el tablero, equilibrio L4 frente a T y que el 3x3 aparece con 60 celdas ocupadas. Verificar que pasan

## 4. Estado de la partida

- [x] 4.1 Crear `scripts/logic/game_state.gd` con partida nueva, bandeja de 3 y `place_from_tray(slot, origin)`, que coloca, elimina líneas, repone la tanda al vaciarse y emite señales; verificar con `tests/test_game_state.gd`
- [x] 4.2 Implementar la detección del fin de partida tras cada colocación y tras reponer la bandeja; verificar con tests usando tableros preparados a mano (sin hueco, con hueco y tanda nueva que no cabe)

## 5. Vistas y arrastre

- [x] 5.1 Ampliar `board_view.gd` para dibujar las celdas ocupadas con el color de su familia y crear `piece_view.gd`; comprobar con F5 que una partida preparada a mano se dibuja bien
- [x] 5.2 Crear `tray_view.gd` con los tres huecos y las piezas a escala reducida; comprobar con F5 que aparecen 3 piezas bajo el tablero
- [x] 5.3 Implementar el arrastre (ampliar, desplazar por encima del dedo, ignorar otros dedos) y soltar con redondeo a la celda más cercana; comprobar con F5 que una pieza se coloca donde se suelta y vuelve a su hueco si el sitio no es válido
- [x] 5.4 Crear `game_controller.gd` para conectar las señales de `game_state` con las vistas; comprobar con F5 que al completar una fila y una columna desaparecen ambas y que al usar las 3 piezas llega una tanda nueva

## 6. Fin de partida

- [x] 6.1 Crear la pantalla de fin de partida (capa superpuesta con botón "Jugar otra vez") que bloquea el arrastre; comprobar con F5, llenando el tablero, que aparece cuando no cabe nada y que el botón empieza una partida nueva

## 7. Verificación integrada

- [x] 7.1 Jugar una partida completa con el ratón hasta perder y comprobar todos los escenarios de `specs/`; ejecutar los tests headless y verificar que todos pasan

## Workflow follow-up

- Archivar este change antes de aplicar `3-add-scoring`.
