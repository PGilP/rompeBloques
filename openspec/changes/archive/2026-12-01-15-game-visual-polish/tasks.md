# Tasks

Comando para ejecutar todos los tests headless (se usa en muchas tareas):
`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd`

Tras añadir una clase nueva (`class_name`), importar antes de los tests:
`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import`

## 1. Bandeja más grande

- [x] 1.1 En `scripts/ui/tray_view.gd`, `TRAY_SCALE` de 0,5 a 0,65, con el comentario actualizado. En `scenes/game.tscn`, altura mínima de `TrayArea` de 260 a 320 (en el editor: seleccionar `TrayArea` en el panel Escena → Inspector → Layout → Custom Minimum Size → y). Verificar con tests en `tests/test_gameplay_ui.gd`: un 2×2 en la bandeja tiene celdas entre el 60 % y el 70 % de las del tablero, y una línea de 5 en una partida de fantasía queda dentro de su `slot_rect`. Además, el test de app-shell de que las zonas caben en 9:16 sigue pasando

## 2. Neón

- [x] 2.1 En `scripts/style/block_painter.gd`, `_draw_neon` con 5 anillos de halo que se separan hasta el 22 % del lado, con alfa de 0,30 a 0,03 en caída cuadrática. Usar las constantes `NEON_GLOW_LAYERS` y `NEON_GLOW_SPREAD`, comentadas en español. Verificar con el test `test_pintores_dibujan_sin_errores` y con una captura de la partida en Neón con el tablero medio lleno: los bloques brillan y las celdas vacías vecinas se siguen viendo vacías
- [x] 2.2 En `draw_background`, rama de Neón: horizonte al 38 % de la altura, unas 13 líneas desde el punto de fuga, líneas horizontales con separación creciente (razón 1,35), todo en `highlight_color` con alfa 0,10, y dos resplandores difuminados de 8 capas (`button_color` arriba a la izquierda, `highlight_color` abajo a la derecha, alfa máximo 0,10). Verificar con el test de pintores y con capturas del menú y de la partida en Neón: se ven la perspectiva y los resplandores, y el tablero destaca

## 3. Letra pixel en Pixel art

- [x] 3.1 Crear `scripts/style/pixel_font.gd` (`PixelFont`, estático, comentado en español) con:
  - la tabla `GLYPHS` de 5×7 (A–Z, 0–9, Á É Í Ó Ú Ü Ñ, `¡ ! ¿ ? : . , - + × % ' ( ) /` y el espacio; las minúsculas usan el dibujo de su mayúscula);
  - un atlas de 8 texels por píxel;
  - una `FontFile` con `fixed_size = 72`, `FIXED_SIZE_SCALE_ENABLED` y respaldo `ThemeDB.fallback_font`;
  - `get_font()` con caché.

  Importar y verificar con un test en `tests/test_style_manager.gd`: `get_font().has_char()` es cierto para cada carácter pedido, y `get_string_size("AB", …, 72).x` es el doble que para `"A"`
- [x] 3.2 Poner y quitar la letra al cambiar de estilo. En `StyleManager._set_current`, si el pintor es `PIXEL`, poner en `get_tree().root.theme` un `Theme` con `default_font = PixelFont.get_font()`; si no, `null`. Añadir `current_font()`. Verificar con un test: tras `set_current_by_id("pixel")`, un `Label` nuevo devuelve la letra pixel en `get_theme_font("font")`, y tras volver a `"neon"` ya no
- [x] 3.3 Usar `StyleManager.current_font()` en `menu_logo.gd`, `fantasy_painter.gd` (número del reloj) y `style_gallery.gd`, en lugar de `ThemeDB.fallback_font`. En Pixel art, cambiar los contornos por una sombra dura de 4 px: en `FloatingText` (`font_shadow_color` y su desplazamiento) y en el logo (`draw_string` desplazado). Verificar con el test de dibujos de fantasía sin errores, con un test de que un `FloatingText` en Pixel art tiene sombra y no contorno, y con una captura del logo en Pixel art
- [x] 3.4 Textos largos: activar `autowrap_mode` (palabra) en `StyleCaption` de `scenes/menu.tscn` (Inspector → Label → Autowrap Mode → Word). Ampliar `test_el_menu_cabe_en_9_16_con_todo_visible` para que se repita con Pixel art y con "Minimalista pastel" como estilo elegido. Verificar: el comando de tests headless termina sin fallos

## 4. Comprobación final

- [x] 4.1 Capturas a 405×720 del menú y de la partida (tablero medio lleno, modo fantasía) en los 5 estilos. Verificar mirándolas:
  - la bandeja se ve más grande y nada se corta;
  - Neón brilla y su fondo tiene perspectiva;
  - en Pixel art todo el texto es de píxeles y se lee;
  - los otros estilos no han cambiado salvo por la bandeja.
- [x] 4.2 Comprobación manual con F5. Verificar:
  - arrastrar piezas desde la bandeja más grande funciona igual que antes;
  - al vaciar el tablero y pasar a Pixel art, los textos cambian a la letra de píxeles;
  - al pasar a otro estilo, vuelven a la letra normal.
