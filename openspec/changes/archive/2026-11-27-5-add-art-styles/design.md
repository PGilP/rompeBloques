# Design

## Context

Las vistas (`board_view`, `piece_view`, `tray_view`, el marcador y los efectos de `4-add-placement-feedback`) dibujan con colores fijos. `main.tscn` es directamente la pantalla de juego. `game_state` emite `placed(result)` con `board_empty`. El proyecto no usa assets externos, así que los 5 estilos se dibujan por código.

## Goals / Non-Goals

**Goals:**
- Que añadir o retocar un estilo sea editar un recurso y, como mucho, una función de dibujo.
- Que las vistas no sepan qué estilo hay: preguntan "cómo pinto este bloque".

**Non-Goals:**
- Guardar desbloqueos y estilo seleccionado en disco (`6-add-persistence`).
- Música o sonidos por estilo.

## Decisions

### Recurso `ArtStyle` + pintor por tipo
`scripts/style/art_style.gd` (`class_name ArtStyle extends Resource`) guarda `id`, `display_name`, colores de fondo (degradado de 2 colores), tablero, celda vacía, texto, 7 colores de familia y `painter: int` (enum NEON, PASTEL, PIXEL, WOOD, JELLY). Cada estilo es un archivo `styles/<id>.tres` editable desde el Inspector del editor.

`scripts/style/block_painter.gd` tiene `draw_block(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle)` y `draw_empty_cell(...)`, que eligen la forma de dibujar según `painter`:
- **Neón**: fondo casi negro. Bloque oscuro con borde del color de la familia y halo (2 o 3 rectángulos con alfa decreciente).
- **Pastel**: rectángulo redondeado plano, sin sombras, colores desaturados y claros.
- **Pixel**: bloque con borde de "píxeles" de 2 tonos (claro arriba e izquierda, oscuro abajo y derecha) y esquinas recortadas. Textos en mayúsculas.
- **Madera**: color base cálido con vetas (líneas onduladas con `sin`) y borde oscuro biselado. Fondo con tablones.
- **Gominolas**: rectángulo muy redondeado, ligeramente translúcido, con un brillo elíptico blanco arriba y sombra suave.

Alternativa: texturas (PNG) por estilo. El resultado sería más vistoso, pero exige crear 5 juegos de imágenes. Con el pintor se puede cambiar a texturas más adelante sin tocar las vistas.

### `StyleManager` como autoload
Un autoload es un script que Godot crea al arrancar y que es accesible desde cualquier escena por su nombre. `StyleManager` guarda `current`, `selected_start`, `unlocked: Array[String]` y emite `style_changed(style)` y `style_unlocked(style)`. Las vistas se conectan a `style_changed` y llaman a `queue_redraw()`.

### Elección aleatoria en lógica pura
`scripts/logic/style_rotation.gd` (`RefCounted`): `pick_next(current_id, all_ids, rng) -> String` elige al azar entre los demás. `unlock(id) -> bool` devuelve si el desbloqueo es nuevo. Testeable con semilla. `StyleManager` lo usa cuando `game_state` emite `placed` con `board_empty`.

### Transición
Al cambiar de estilo, se hace una captura de la pantalla actual (`get_viewport().get_texture().get_image()`), se pone encima como `TextureRect` y se desvanece en 0,6 s con un `Tween` mientras debajo ya se dibuja el estilo nuevo. No bloquea la entrada (`mouse_filter = IGNORE`).

### Navegación entre pantallas
`main.tscn` pasa a ser un contenedor que instancia `scenes/menu.tscn` o `scenes/game.tscn` (lo que hoy es `main.tscn`) y libera la anterior. La pausa es una capa dentro de `game.tscn` que pone `get_tree().paused = true`; la capa de pausa usa `process_mode = ALWAYS`.

## Risks / Trade-offs

- [Los estilos dibujados por código pueden quedar pobres] → Cada pintor es una función aislada, fácil de iterar o sustituir por texturas después.
- [Captura de pantalla lenta en móviles antiguos] → Si se nota, sustituirla por un fundido del fondo a un color sólido.
- [Contraste insuficiente entre familias en Pastel] → Revisión manual con la tarea de muestrario y ajuste en el `.tres`.
