## Muestrario de estilos (solo para desarrollo): pinta las 7 familias de
## piezas y una celda vacía en cada uno de los 5 estilos, una fila por estilo.
##
## Ábrelo con F6 (ejecutar escena actual) desde scenes/debug/style_gallery.tscn
## para comprobar de un vistazo que los estilos se distinguen entre sí y que
## las familias de cada estilo contrastan. Sirve también para retocar los
## colores de un .tres e iterar rápido.
class_name StyleGallery
extends VBoxContainer

## Separación entre filas, en píxeles.
const MARGIN: int = 8
const LABEL_HEIGHT: float = 36.0
## Alto mínimo de la fila de piezas de cada estilo (la de fantasía se queda
## con el resto), para que los bloques no se vean diminutos.
const ROW_HEIGHT: float = 140.0


## Una fila del muestrario: un Control propio para poder recortar
## (clip_contents) las decoraciones de fondo que se salen de su rectángulo.
class Row extends Control:
	var style: ArtStyle

	func _ready() -> void:
		clip_contents = true
		size_flags_vertical = Control.SIZE_EXPAND_FILL
		custom_minimum_size.y = ROW_HEIGHT

	func _draw() -> void:
		var row := Rect2(Vector2.ZERO, size)
		var font: Font = StyleManager.font_for(style)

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


## Fila del modo fantasía: bloque neutro, criaturas (con sus estados), piedra,
## hechizos y runas, para ver de un vistazo que todo se distingue en el estilo.
class FantasyRow extends Control:
	var style: ArtStyle

	func _ready() -> void:
		clip_contents = true
		size_flags_vertical = Control.SIZE_EXPAND_FILL

	func _draw() -> void:
		BlockPainter.draw_background(self, Rect2(Vector2.ZERO, size), style)
		var things: Array = [
			["neutral"],
			["creature", {"type": FantasyState.GOLEM, "hits": 0, "count": 0, "mimic": false}],
			["creature", {"type": FantasyState.GOLEM, "hits": 1, "count": 0, "mimic": false}],
			["creature", {"type": FantasyState.SLIME, "hits": 0, "count": 0, "mimic": false}],
			["creature", {"type": FantasyState.CLOCK, "hits": 0, "count": 3, "mimic": false}],
			["creature", {"type": FantasyState.CHEST, "hits": 0, "count": 0, "mimic": false}],
			["creature", {"type": FantasyState.CHEST, "hits": 0, "count": 0, "mimic": true}],
			["stone", 0], ["stone", 1],
			["spell", FantasyState.BOMB, false], ["spell", FantasyState.RAY, false],
			["spell", FantasyState.RAY, true], ["spell", FantasyState.FROST, false],
			["spell", FantasyState.PURIFY, false],
			["rune", FantasyState.GOLD], ["rune", FantasyState.CROSS],
			["rune", FantasyState.FIRE], ["rune", FantasyState.TIME],
		]
		# Dos filas de 9 casillas.
		var cell: float = minf((size.x - 16.0) / 9.0, (size.y - 8.0) / 2.0)
		for i in things.size():
			var rect := Rect2(Vector2(8.0 + (i % 9) * cell, 4.0 + (i / 9) * cell), Vector2(cell, cell)).grow(-cell * 0.06)
			var thing: Array = things[i]
			match thing[0]:
				"neutral":
					BlockPainter.draw_family_block(self, rect, PieceCatalog.Family.NEUTRAL, style)
				"creature":
					FantasyPainter.draw_creature(self, rect, thing[1], style)
				"stone":
					FantasyPainter.draw_stone(self, rect, thing[1], style)
				"spell":
					FantasyPainter.draw_spell(self, rect, thing[1], thing[2], style)
				"rune":
					BlockPainter.draw_family_block(self, rect, PieceCatalog.Family.T, style)
					FantasyPainter.draw_rune(self, rect, thing[1], style)


func _ready() -> void:
	add_theme_constant_override("separation", MARGIN)
	# Las filas se crean por código: dos por estilo del catálogo (piezas y fantasía).
	for style in StyleManager.all_styles():
		var row := Row.new()
		row.style = style
		add_child(row)
		var fantasy_row := FantasyRow.new()
		fantasy_row.style = style
		add_child(fantasy_row)
