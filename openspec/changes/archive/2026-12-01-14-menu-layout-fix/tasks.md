# Tasks

Comando para ejecutar todos los tests headless (se usa en muchas tareas):
`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd`

## 1. Color de botón por estilo

- [x] 1.1 Añadir `@export var button_color: Color` a `scripts/style/art_style.gd`, en el grupo "Textos y efectos", con un comentario en español que explique por qué es distinto del acento. Darle valor en cada `styles/*.tres`: Neón `#FF3FB4`, Pixel art `#D9483B`, Madera `#D9A866`, y en Pastel y Gominolas el mismo que su `accent_color`. En el editor: abrir cada `.tres` desde el panel Sistema de archivos, desplegar "Textos y efectos" en el Inspector y elegir el color. Verificar con tests en `tests/test_style_manager.gd`: Neón, Pixel art y Madera tienen `button_color` distintos, y en los 5 estilos el contraste WCAG entre `button_color` y el texto del botón es ≥ 3
- [x] 1.2 Hacer que `StyledButton` (`scripts/ui/styled_button.gd`) use `button_color` en lugar de `accent_color`. Verificar con un test: un `StyledButton` con el estilo Neón tiene de fondo `button_color`, y al cambiar a Madera pasa al `button_color` de Madera

## 2. Botones secundarios

- [x] 2.1 Añadir a `StyledButton` `@export var secondary: bool = false`. Con `true`: fondo `button_color` con alfa 0,12 (0,22 en hover y 0,32 al pulsar), borde de 4 px en `button_color`, y texto e icono en `button_color`. Explicarlo en un comentario en español. Verificar con un test: un botón secundario tiene el fondo casi transparente, borde y `font_color` iguales a `button_color`, y sigue emitiendo `pressed`
- [x] 2.2 Marcar `secondary = true` en `ContinueButton` y `LegendButton` de `scenes/menu.tscn`. En el editor: abrir `menu.tscn`, seleccionar cada botón en el panel Escena y activar "Secondary" en el Inspector. Verificar con un test en `tests/test_main_menu.gd`: "Continuar" y "Leyenda" son secundarios y "Jugar" no

## 3. Que el menú quepa

- [x] 3.1 En `scenes/menu.tscn`:
  - separación de `Box` a 24 (Inspector → Theme Overrides → Constants → Separation);
  - "Continuar" y "Jugar" a 460×110 con letra de 52;
  - "Leyenda" a 300×72;
  - `StyleGrid` con 5 columnas y `h_separation` de 14.

  En `scripts/ui/style_swatch.gd`, muestras de 120×120 sin la franja del nombre (quitar `NAME_HEIGHT` y el `draw_string`). Verificar con un test en `tests/test_main_menu.gd`, con partida guardada y fantasía activada a 720×1280: cada hijo visible de `Box` queda dentro del rectángulo del `CenterContainer`, y las 5 muestras tienen la misma `position.y`
- [x] 3.2 Título del selector con el nombre del estilo seleccionado. En `menu_controller.gd`, poner el texto de `StyleCaption` como `format_text("Estilo inicial: %s" % selected_start.display_name)`: al abrir el menú, al elegir estilo y con `style_changed`. Quitar `follow_uppercase` en la escena. Verificar con un test: al abrir pone "Estilo inicial: Neón" y, tras desbloquear y elegir Madera, "Estilo inicial: Madera"

## 4. Comprobación final

- [x] 4.1 Capturas del menú a 405×720 (la ventana del PC, 9:16) en los 5 estilos, con partida guardada y fantasía activada. Verificar mirándolas:
  - el logo y las 5 muestras se ven enteros;
  - "Jugar" destaca sobre "Continuar" y "Leyenda";
  - el texto de todos los botones, también los secundarios, se lee bien.
- [x] 4.2 Comprobación manual con F5. Verificar:
  - el menú cabe entero;
  - elegir un estilo cambia el título;
  - el botón de pausa de la partida usa el nuevo color de botón y "Continuar" reanuda la partida.
