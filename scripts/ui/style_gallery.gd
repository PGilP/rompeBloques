## Muestrario de estilos (solo para desarrollo): pinta las 7 familias de
## piezas y una celda vacía en cada uno de los 5 estilos, una fila por estilo.
##
## Ábrelo con F6 (ejecutar escena actual) desde scenes/debug/style_gallery.tscn
## para comprobar de un vistazo que los estilos se distinguen entre sí y que
## las familias de cada estilo contrastan. Sirve también para retocar los
## colores de un .tres e iterar rápido.
class_name StyleGallery
extends VBoxContainer

## Margen exterior y separación entre filas, en píxeles.
const MARGIN: int = 24
const LABEL_HEIGHT: float = 36.0


## Una fila del muestrario: un Control propio para poder recortar
## (clip_contents) las decoraciones de fondo que se salen de su rectángulo.
class Row extends Control:
	var style: ArtStyle

	func _ready() -> void:
		clip_contents = true
		size_flags_vertical = Control.SIZE_EXPAND_FILL

	func _draw() -> void:
		var row := Rect2(Vector2.ZERO, size)
		var font: Font = ThemeDB.fallback_font

		# Fondo y base del tablero del estilo, ocupando toda la fila.
		BlockPainter.draw_background(self, row, style)
		var board := row.grow(-14.0)
		board.position.y += LABEL_HEIGHT * 0.5
		board.size.y -= LABEL_HEIGHT * 0.5
		BlockPainter.draw_board(self, board, style, 10.0)
		draw_string(font, Vector2(18, 28), style.display_name, HORIZONTAL_ALIGNMENT_LEFT,
			-1, 26, style.text_color)

		# 7 familias + una celda vacía, en una fila de 8 casillas.
		var area := board.grow(-12.0)
		area.position.y += LABEL_HEIGHT * 0.5
		area.size.y -= LABEL_HEIGHT * 0.5
		var cell: float = minf(area.size.x / 8.0, area.size.y)
		var gap: float = cell * 0.08
		var origin := area.position + Vector2((area.size.x - cell * 8.0) / 2.0, (area.size.y - cell) / 2.0)
		for k in 8:
			var rect := Rect2(origin + Vector2(k * cell + gap / 2.0, gap / 2.0), Vector2(cell - gap, cell - gap))
			if k == 0:
				BlockPainter.draw_empty_cell(self, rect, style)
			else:
				BlockPainter.draw_family_block(self, rect, k, style)


func _ready() -> void:
	add_theme_constant_override("separation", MARGIN)
	# Las filas se crean por código: una por estilo del catálogo.
	for style in StyleManager.all_styles():
		var row := Row.new()
		row.style = style
		add_child(row)
