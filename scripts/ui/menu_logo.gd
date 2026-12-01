## Logo del menú: el nombre del juego escrito con una letra dentro de cada
## bloque, en dos filas ("ROMPE" y "BLOQUES").
##
## Los bloques se dibujan con BlockPainter, así que el logo cambia de aspecto
## con el estilo seleccionado (Neón, Pastel, Pixel, Madera o Gominolas). Es un
## Control normal: dentro de un VBoxContainer ocupa el sitio que pide con
## custom_minimum_size, igual que el Label al que sustituye.
##
## Cada letra tiene un desplazamiento vertical propio ("drop"). La animación
## de entrada del menú lo anima para que las letras caigan una tras otra.
class_name MenuLogo
extends Control

## Nombre del juego que representa el logo (lo comprueban los tests).
const text: String = "RompeBloques"
## Las dos filas que se dibujan.
const ROWS: Array[String] = ["ROMPE", "BLOQUES"]
## Número de letras (bloques) del logo: "ROMPE" + "BLOQUES". Es una constante
## para poder calcular con ella la duración de la entrada del menú.
const LETTERS: int = 12
## Lado máximo de un bloque, en píxeles.
const MAX_BLOCK: float = 80.0
## Separación entre bloques, como fracción del lado.
const GAP: float = 0.12

## Familia de cada letra (12 en total). Se reparten para que dos letras
## vecinas, en la misma fila o una encima de otra, nunca tengan el mismo color.
const FAMILIES: Array[int] = [
	1, 2, 3, 4, 5,          # R O M P E
	6, 7, 1, 2, 3, 4, 6,    # B L O Q U E S
]

## Desplazamiento vertical de cada letra en píxeles (negativo = más arriba).
## En reposo todos valen 0.
var drop: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	# El logo es solo decoración: los toques lo atraviesan.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	drop.resize(letter_count())
	drop.fill(0.0)
	# Alto y ancho mínimos para que quepan los 7 bloques de "BLOQUES" y dos filas.
	var longest: int = 0
	for row in ROWS:
		longest = maxi(longest, row.length())
	custom_minimum_size = Vector2(
		MAX_BLOCK * longest + MAX_BLOCK * GAP * (longest - 1),
		MAX_BLOCK * ROWS.size() + MAX_BLOCK * GAP * 2.0 * (ROWS.size() - 1))
	StyleManager.style_changed.connect(queue_redraw.unbind(1))
	resized.connect(queue_redraw)


## Número total de letras (bloques) del logo.
func letter_count() -> int:
	var count: int = 0
	for row in ROWS:
		count += row.length()
	return count


## Cambia el desplazamiento de una letra y repinta. Lo usa el Tween de la
## animación de entrada (tween_method llama a esta función en cada frame).
func set_drop(index: int, value: float) -> void:
	drop[index] = value
	queue_redraw()


## Lado de un bloque según el ancho disponible (como máximo MAX_BLOCK), para
## que "BLOQUES" quepa también en pantallas estrechas.
func block_size() -> float:
	var longest: int = 0
	for row in ROWS:
		longest = maxi(longest, row.length())
	var fit: float = size.x / (longest + GAP * (longest - 1))
	return minf(MAX_BLOCK, fit)


## Rectángulo de cada letra en reposo, fila por fila y centrado.
func letter_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	var side: float = block_size()
	var step: float = side * (1.0 + GAP)
	var total_h: float = side * ROWS.size() + side * GAP * 2.0 * (ROWS.size() - 1)
	var y: float = (size.y - total_h) / 2.0
	for row in ROWS:
		var row_w: float = side * row.length() + side * GAP * (row.length() - 1)
		var x: float = (size.x - row_w) / 2.0
		for i in row.length():
			rects.append(Rect2(Vector2(x + i * step, y), Vector2(side, side)))
		y += side * (1.0 + GAP * 2.0)
	return rects


func _draw() -> void:
	var style: ArtStyle = StyleManager.current
	var letters: String = "".join(ROWS)
	var rects := letter_rects()
	# La letra del estilo actual (la de píxeles en Pixel art).
	var font: Font = StyleManager.current_font()
	var pixel: bool = style.painter == ArtStyle.Painter.PIXEL
	var side: float = block_size()
	var font_size: int = int(side * 0.62)
	var outline_size: int = maxi(2, int(side * 0.08))
	# Orden de dibujo: primero la segunda fila y después la primera. Así, en la
	# entrada, las letras de "BLOQUES" pasan por DETRÁS de "ROMPE" al caer, en
	# vez de taparla. (En Godot, lo que se dibuja después queda encima.)
	var order: Array[int] = []
	var first_row: int = ROWS[0].length()
	for i in range(first_row, rects.size()):
		order.append(i)
	for i in first_row:
		order.append(i)
	for i in order:
		var rect: Rect2 = rects[i]
		rect.position.y += drop[i]
		var color: Color = style.family_color(FAMILIES[i])
		BlockPainter.draw_family_block(self, rect, FAMILIES[i], style)
		# La letra contrasta con lo que domina el bloque: oscura sobre los
		# bloques claros y blanca sobre los oscuros. El contorno es del tono
		# contrario para que se lea también sobre vetas, brillos o halos.
		var fill: Color = BlockPainter.block_fill_color(color, style)
		var light_text: bool = fill.get_luminance() < 0.55
		var letter_color: Color = Color.WHITE if light_text else Color("1a1a24")
		var outline: Color = Color(0, 0, 0, 0.55) if light_text else Color(1, 1, 1, 0.5)
		# draw_string coloca el texto por su línea base: se calcula para que la
		# letra quede centrada en vertical dentro del bloque.
		var ascent: float = font.get_ascent(font_size)
		var descent: float = font.get_descent(font_size)
		var baseline: float = rect.position.y + (rect.size.y + ascent - descent) / 2.0
		var pos := Vector2(rect.position.x, baseline)
		var letter: String = letters[i]
		if pixel:
			# La letra de píxeles no admite contorno: una sombra dura desplazada.
			var shadow := Vector2(outline_size, outline_size)
			draw_string(font, pos + shadow, letter, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x,
				font_size, outline)
		else:
			draw_string_outline(font, pos, letter, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x,
				font_size, outline_size, outline)
		draw_string(font, pos, letter, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x,
			font_size, letter_color)
