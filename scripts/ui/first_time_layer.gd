## Tarjetas de la primera vez del modo fantasía: cuando aparece por primera
## vez una criatura, un hechizo o una runa, se muestra una tarjeta con su
## dibujo, su nombre y una frase que explica qué hace. Se cierra con un toque.
##
## Va en una capa encima de la partida (en game.tscn). Todo su contenido se
## construye por código en _ready(), así la escena solo necesita el nodo con
## este script. Si salen varias cosas nuevas a la vez, sus tarjetas se ponen
## en cola y se ven una detrás de otra.
class_name FirstTimeLayer
extends Control

## Se han cerrado todas las tarjetas pendientes: la partida puede seguir.
signal all_closed

## Texto de cada tarjeta: id -> [nombre, frase].
const CARDS: Dictionary = {
	"golem": ["Golem de piedra", "Aguanta dos golpes: completa su línea dos veces para romperlo."],
	"slime": ["Limo", "Cada 3 jugadas se extiende a una casilla vecina. Elimínalo pronto."],
	"clock": ["Reloj maldito", "Elimínalo antes de que su cuenta llegue a 0 o petrificará su fila."],
	"chest": ["Cofre", "Completa su línea para abrirlo y ganar un hechizo. ¡Cuidado con los mímicos!"],
	"bomb": ["Bomba", "Arrástrala al tablero: destruye el cuadrado de 3x3 de alrededor."],
	"ray": ["Rayo", "Elimina una fila o una columna entera. Tócalo para cambiar la dirección."],
	"frost": ["Escarcha", "Congela a las criaturas durante 3 jugadas."],
	"purify": ["Purificar", "Suéltalo sobre una criatura para convertirla en un bloque normal."],
	"gold": ["Runa de Oro", "Dobla los puntos de líneas de la jugada en la que se elimina."],
	"cross": ["Runa Cruz", "Al eliminarse, elimina también la línea perpendicular."],
	"fire": ["Runa de Fuego", "Al eliminarse, quema las 4 casillas de alrededor."],
	"time": ["Runa de Tiempo", "Al eliminarse, da 2 turnos más a todos los Relojes."],
}

## Tarjetas que esperan su turno (ids de CARDS).
var _queue: Array[String] = []
## Tarjeta que se ve ahora ("" si ninguna).
var current: String = ""

var _title: Label
var _text: Label
var _icon: CardIcon


## Dibujo de la tarjeta: la criatura, el hechizo o la runa en grande.
class CardIcon extends Control:
	var id: String = ""

	func _draw() -> void:
		if id.is_empty():
			return
		var style: ArtStyle = StyleManager.current
		var rect := Rect2(Vector2.ZERO, size)
		if id in FantasyState.CREATURE_TYPES:
			FantasyPainter.draw_creature(self, rect, {"type": id, "hits": 0, "count": 5, "mimic": false}, style)
		elif id in FantasyState.SPELL_TYPES:
			FantasyPainter.draw_spell(self, rect, id, false, style)
		else:
			BlockPainter.draw_family_block(self, rect, PieceCatalog.Family.T, style)
			FantasyPainter.draw_rune(self, rect, id, style)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# STOP: los toques en la capa no pasan a lo que hay debajo.
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := StyledPanel.new()
	panel.custom_minimum_size = Vector2(560, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	_icon = CardIcon.new()
	_icon.custom_minimum_size = Vector2(140, 140)
	_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_icon)

	_title = _label(48, StyledLabel.Role.ACCENT)
	box.add_child(_title)
	_text = _label(32, StyledLabel.Role.TEXT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(500, 0)
	box.add_child(_text)
	var hint := _label(26, StyledLabel.Role.HIGHLIGHT)
	hint.text = "Toca para seguir"
	box.add_child(hint)


## Etiqueta centrada que toma su color del estilo.
func _label(font_size: int, role: StyledLabel.Role) -> Label:
	var label := StyledLabel.new()
	label.role = role
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## Pone en cola la tarjeta de "id" y, si no hay ninguna abierta, la muestra.
func show_card(id: String) -> void:
	if not CARDS.has(id) or id == current or id in _queue:
		return
	_queue.append(id)
	if current.is_empty():
		_next()


## Indica si hay una tarjeta en pantalla.
func is_showing() -> bool:
	return not current.is_empty()


## Muestra la siguiente tarjeta de la cola, o se oculta si no quedan.
func _next() -> void:
	if _queue.is_empty():
		current = ""
		visible = false
		all_closed.emit()
		return
	current = _queue.pop_front()
	_title.text = StyleManager.current.format_text(CARDS[current][0])
	_text.text = CARDS[current][1]
	_icon.id = current
	_icon.queue_redraw()
	visible = true


## Un toque en cualquier sitio cierra la tarjeta. Se escucha en _input (antes
## que la bandeja) y solo los toques: en el PC el ratón ya llega convertido en
## toque, y atender también al ratón cerraría dos tarjetas de un solo clic.
func _input(event: InputEvent) -> void:
	if not is_showing():
		return
	if event is InputEventScreenTouch and event.pressed:
		get_viewport().set_input_as_handled()
		_next()
