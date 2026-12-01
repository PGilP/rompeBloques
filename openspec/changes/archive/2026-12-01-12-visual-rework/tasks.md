 # Tasks

Comando para ejecutar todos los tests headless (se usa en muchas tareas):
`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd`

Tras añadir una clase nueva (`class_name`), importar antes de los tests:
`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import`

## 1. Iconos

- [x] 1.1 Crear `scripts/style/icon_painter.gd` (`IconPainter`, funciones estáticas, comentado en español) con `draw_icon(canvas, rect, id, style)` para `crown`, `pause`, `play`, `book`, `home` y `replay`, cada estilo a su manera. Si hacen falta ayudas de `FantasyPainter`, sacarlas a un sitio común sin copiarlas. Verificar con un test en `tests/test_style_manager.gd`: dibujar los 6 iconos en los 5 estilos sin errores; y con una captura de los 6 iconos en los 5 estilos que se reconocen y se leen
- [x] 1.2 Crear `scripts/ui/icon_view.gd` (`IconView`, Control) que dibuja un icono y se repinta al cambiar de estilo. Verificar con un test: al cambiar el estilo, el `IconView` se vuelve a dibujar
- [x] 1.3 Añadir a `StyledButton` la propiedad `icon_id`: con ella, el botón dibuja el icono a la izquierda del texto, del color del texto (o solo el icono si no hay texto). Verificar con un test: un botón con `icon_id` sigue emitiendo `pressed` y sin `icon_id` se ve igual que antes; y con una captura

## 2. Cabecera y puntuación

- [x] 2.1 En `scenes/game.tscn`, quitar `HudArea` y montar `TopBar` (corona + récord a la izquierda, botón de pausa con icono `pause` a la derecha) y `ScoreBox` (corona oculta + puntuación grande, racha debajo) justo encima de `BoardArea`. Adaptar `HudView` a la nueva estructura y `apply_safe_insets` para que la cabecera respete el notch. Verificar con tests en `tests/test_gameplay_ui.gd` y `tests/test_android_app.gd`: la cabecera está encima de la puntuación, la puntuación encima del tablero y el tablero encima de la bandeja, sin solaparse; la cabecera muestra solo el número del récord (sin "Récord"); con un inset arriba de 80 px, la pausa queda por debajo y se puede pulsar
- [x] 2.2 Animación de la puntuación en `HudView`: cuenta hasta el nuevo valor en 0,35 s con un salto proporcional a los puntos ganados; si llega otra puntuación mientras cuenta, sigue desde lo que se ve; si baja, se pone de golpe. Verificar con tests: tras sumar 50 puntos, a mitad de la animación el texto es un valor intermedio y al terminar es el final; el salto de +200 es mayor que el de +10; una partida nueva pone 0 al momento
- [x] 2.3 Corona al batir el récord: `HudView` recibe el récord al empezar (`best_at_start`) desde `GameController` (partida nueva y continuar). Si la puntuación lo supera y era mayor que 0, aparece la corona junto a la puntuación y la de la cabecera destella una vez. Al continuar una partida, si la puntuación ya iguala el récord guardado (y es mayor que 0), la corona sale desde el principio. Verificar con los escenarios de la spec `scoring` como tests: récord 1000 y puntuación 1050 muestra la corona; récord 0 no la muestra; partida nueva la oculta; continuar una partida que había batido el récord la muestra

## 3. Tablero y bandeja

- [x] 3.1 Reforzar el marco del tablero en `BlockPainter.draw_board` y hacer más discretas las celdas vacías en `draw_empty_cell` donde haga falta. Verificar con el test de pintores sin errores y con capturas de los 5 estilos: el tablero se separa del fondo y las celdas vacías no se confunden con bloques
- [x] 3.2 Quitar el panel de la bandeja (`TrayArea` como `Control` simple) y dibujar en `TrayView` una sombra suave bajo cada pieza. Verificar con los tests de la bandeja (arrastrar, soltar, atenuado, giro) sin cambios y con capturas en los 5 estilos
- [x] 3.3 Hueco mágico circular: tenue si está vacío y con un aura que late si guarda un hechizo. Verificar con tests: con hechizo, el aura está activa; sin hechizo, no; arrastrar y usar el hechizo sigue funcionando; y con una captura

## 4. Pausa y fin de partida

- [x] 4.1 Tarjeta de pausa: meter el contenido de `PauseLayer` en un `StyledPanel` con "Pausa", la puntuación actual y los botones con icono (Seguir `play`, Leyenda `book`, Salir al menú `home`), que aparece con fundido y zoom aunque el juego esté en pausa. Verificar con tests en `tests/test_main_menu.gd` y `tests/test_gameplay_ui.gd`: la tarjeta muestra la puntuación; Seguir, Leyenda y Salir funcionan como antes; la animación termina con el juego en pausa
- [x] 4.2 Tarjeta de fin de partida: título, puntuación que cuenta desde 0, fila corona + récord, "¡Nuevo récord!" con la corona cayendo con un destello, y botones Jugar otra vez (`replay`) y Menú (`home`), con fundido y zoom. Verificar con tests: los escenarios de "Puntuación en el fin de partida" y "Pantalla de fin de partida" (con y sin récord, jugar otra vez, piezas bloqueadas); y con una captura

## 5. Menú y comprobación final

- [x] 5.1 En `scenes/menu.tscn`, cambiar "Récord: N" por una fila con la corona y el número. Verificar con los tests del menú adaptados: la fila muestra solo el número y cambia al mover los interruptores
- [x] 5.2 Pasar todos los tests y revisar con capturas la partida (normal y de fantasía), la pausa y el fin de partida en los 5 estilos. Verificar: 0 fallos y todo se lee en todos los estilos
- [x] 5.3 Actualizar `README.md` si describe la pantalla de juego. Verificar leyendo el apartado
- [x] 5.4 Probar en el móvil una partida completa: cabecera bajo el notch, puntuación animada, corona al batir el récord, pausa y fin de partida. Verificar: el jugador lo confirma

## Workflow follow-up

- Archivar el change y sincronizar las specs.
