## Leyenda del modo fantasía: todas las casillas especiales (criaturas,
## mímico, piedra, hechizos y runas), cada una con su dibujo, su nombre y lo
## que hace. Se abre desde el menú principal y desde la pausa de las partidas
## de fantasía, y se cierra con el botón "Cerrar".
##
## Se crea por código (FantasyLegend.new()) y construye su contenido en
## _ready(). Usa los mismos textos que las tarjetas de la primera vez
## (FirstTimeLayer.CARDS), más los del mímico y la piedra, que no tienen
## tarjeta propia. Funciona con el juego en pausa (process_mode ALWAYS).
class_name FantasyLegend
extends Control

## Se ha cerrado la leyenda.
signal closed

## Textos de las casillas que no tienen tarjeta: id -> [nombre, frase].
const EXTRA: Dictionary = {
	"mimic": ["Mímico", "Parece un Cofre, pero tiene dientecillos: al abrirlo te quita una pieza de la bandeja."],
	"stone": ["Piedra", "La deja un Reloj al llegar a 0. Aguanta dos golpes."],
}

## Grupos de la leyenda, en orden: [título, ids].
const GROUPS: Array = [
	["Criaturas", ["golem", "slime", "clock", "chest", "mimic", "stone"]],
	["Hechizos", ["bomb", "ray", "frost", "purify"]],
	["Runas", ["gold", "cross", "fire", "time"]],
]

## Botón para cerrar (público para los tests).
var close_button: Button
## Filas creadas, por id (públicas para los tests).
var rows: Dictionary = {}


## Dibujo de una casilla especial en la leyenda.
class LegendIcon extends Control:
	var id: String = ""

	# Godot guarda lo dibujado: al cambiar de estilo hay que volver a pintar.
	func _ready() -> void:
		StyleManager.style_changed.connect(func(_style: ArtStyle) -> void: queue_redraw())

	func _draw() -> void:
		var style: ArtStyle = StyleManager.current
		var rect := Rect2(Vector2.ZERO, size)
		match id:
			"mimic":
				FantasyPainter.draw_creature(self, rect, {"type": FantasyState.CHEST, "hits": 0, "count": 0, "mimic": true}, style)
			"stone":
				FantasyPainter.draw_stone(self, rect, 0, style)
			_:
				if id in FantasyState.CREATURE_TYPES:
					FantasyPainter.draw_creature(self, rect, {"type": id, "hits": 0, "count": 5, "mimic": false}, style)
				elif id in FantasyState.SPELL_TYPES:
					FantasyPainter.draw_spell(self, rect, id, false, style)
				else:
					BlockPainter.draw_family_block(self, rect, PieceCatalog.Family.T, style)
					FantasyPainter.draw_rune(self, rect, id, style)


## Nombre y frase de una casilla especial.
static func entry(id: String) -> Array:
	return EXTRA[id] if EXTRA.has(id) else FirstTimeLayer.CARDS[id]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	add_child(margin)

	var panel := StyledPanel.new()
	margin.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)

	var title := _label(52, StyledLabel.Role.ACCENT)
	title.text = "Leyenda"
	title.follow_uppercase = true
	layout.add_child(title)

	# La lista no cabe entera en la pantalla: va dentro de un ScrollContainer,
	# que deja desplazarla con el dedo.
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 14)
	scroll.add_child(list)

	for group in GROUPS:
		var header := _label(38, StyledLabel.Role.HIGHLIGHT)
		header.text = group[0]
		header.follow_uppercase = true
		list.add_child(header)
		for id in group[1]:
			list.add_child(_row(id))

	close_button = StyledButton.new()
	close_button.text = "Cerrar"
	close_button.custom_minimum_size = Vector2(320, 100)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.add_theme_font_size_override("font_size", 44)
	close_button.pressed.connect(close)
	layout.add_child(close_button)


## Una fila: dibujo a la izquierda; nombre y frase a la derecha.
func _row(id: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	var icon := LegendIcon.new()
	icon.id = id
	icon.custom_minimum_size = Vector2(88, 88)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_label := _label(34, StyledLabel.Role.ACCENT)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.text = entry(id)[0]
	texts.add_child(name_label)
	var text_label := _label(26, StyledLabel.Role.TEXT)
	text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.text = entry(id)[1]
	texts.add_child(text_label)
	row.add_child(texts)
	rows[id] = row
	return row


func _label(font_size: int, role: StyledLabel.Role) -> StyledLabel:
	var label := StyledLabel.new()
	label.role = role
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	return label


## Muestra la leyenda.
func open() -> void:
	visible = true


## Oculta la leyenda y avisa.
func close() -> void:
	visible = false
	closed.emit()
