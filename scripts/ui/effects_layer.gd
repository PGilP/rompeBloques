## Capa de efectos: lanza las animaciones de cada colocación (celdas que
## desaparecen y textos flotantes). Está por encima del tablero en game.tscn.
##
## Escucha la señal "placed" de GameState, que trae todo lo que ha pasado
## (celdas eliminadas, puntos, racha...). No cambia nada de la partida.
class_name EffectsLayer
extends Node2D

# preload carga la escena una sola vez al arrancar; instantiate() crea copias.
const ClearedCellScene: PackedScene = preload("res://scenes/effects/cleared_cell.tscn")
const FloatingTextScene: PackedScene = preload("res://scenes/effects/floating_text.tscn")

## Separación vertical entre textos que salen a la vez.
const TEXT_SPACING: float = 75.0
## Racha a partir de la cual se muestra "¡Combo xN!".
const MIN_COMBO_TEXT: int = 2

## Tablero, para saber dónde está cada celda. Lo asigna el controlador.
var board_view: BoardView


## Tiempo entre una "oleada" de efectos del modo fantasía y la siguiente (por
## ejemplo, entre la fila completada y lo que elimina la runa que había en ella).
const STEP_DELAY: float = 0.15


## Reacciona a una colocación. Si no se han eliminado líneas, no hace nada.
## En el modo fantasía la colocación trae una lista de pasos y se anima en
## orden (ver _play_steps).
func play_placement(result: Dictionary) -> void:
	if result.has("steps"):
		_play_steps(result)
		return
	var style: ArtStyle = StyleManager.current
	var cleared: Array = result["cleared"]
	if cleared.is_empty():
		return

	# Una animación por celda eliminada, y de paso calculamos el centro
	# de la zona eliminada para poner allí los textos.
	var center_sum := Vector2.ZERO
	for item in cleared:
		var cell: Vector2i = item["cell"]
		var rect := board_view.cell_rect(cell.x, cell.y)
		var center := _to_local_space(board_view.global_position + rect.get_center())
		var effect: ClearedCell = ClearedCellScene.instantiate()
		effect.family = item["family"]
		effect.block_size = rect.size
		effect.position = center
		add_child(effect)
		center_sum += center

	# En horizontal, los textos van centrados en el tablero para que no se
	# salgan por los lados; en vertical, a la altura de lo eliminado.
	var board_center := _to_local_space(board_view.global_position + board_view.size / 2.0)
	var text_center := Vector2(board_center.x, center_sum.y / cleared.size())

	_pop_text("+%d" % result["points"], style.text_color, text_center)
	if result["streak"] >= MIN_COMBO_TEXT:
		_pop_text("¡Combo x%d!" % result["streak"], style.highlight_color, text_center - Vector2(0, TEXT_SPACING))
	if result["board_empty"]:
		_pop_text("¡Tablero limpio!", style.accent_color, text_center + Vector2(0, TEXT_SPACING))


## Anima una jugada del modo fantasía siguiendo su lista de pasos. Cada paso
## trae su "oleada" (ver FantasyState.resolve): las celdas de las líneas son
## la 0, lo que elimina una runa va en la siguiente a la suya, y lo que hacen
## las criaturas al final del turno, en la última. Cada oleada sale STEP_DELAY
## después de la anterior, así se ve la cadena en orden. La partida ya está al
## día: esto solo dibuja encima y no impide seguir jugando mientras dura.
func _play_steps(result: Dictionary) -> void:
	var style: ArtStyle = StyleManager.current
	var line_centers: Array[Vector2] = []
	for step in result["steps"]:
		var type: String = step["type"]
		var wave: int = step.get("wave", 0)
		var delay: float = wave * STEP_DELAY
		var cell: Vector2i = step.get("cell", Vector2i.ZERO)
		match type:
			"clear":
				_after(delay, _spawn_cleared.bind(cell, step["family"]))
				if wave == 0:
					line_centers.append(_cell_center(cell))
			"rune":
				_after(delay, _spawn_pulse.bind(cell, FantasyPainter.COLORS[step["rune"]]))
			"spell":
				_after(delay, _spawn_pulse.bind(cell, FantasyPainter.COLORS[step["spell"]]))
			"hit":
				_after(delay, board_view.shake.bind(cell))
				_after(delay, _cell_text.bind(cell, step["points"], style))
			"defeat":
				_after(delay, _cell_text.bind(cell, step["points"], style))
			"spawn", "grow":
				_after(delay, _spawn_pulse.bind(cell, style.accent_color))
			"petrify":
				for stone_cell in step["cells"]:
					_after(delay, _spawn_pulse.bind(stone_cell, FantasyPainter.COLORS["stone"]))
			"bite":
				_after(delay, _pop_text.bind("¡Mordisco!", style.highlight_color, _board_point(0.5, 0.9)))

	# Los textos de siempre (puntos de la jugada, combo y tablero limpio), a
	# la altura de las líneas eliminadas.
	if line_centers.is_empty():
		return
	var sum := Vector2.ZERO
	for center in line_centers:
		sum += center
	var text_center := Vector2(_board_point(0.5, 0.5).x, sum.y / line_centers.size())
	_pop_text("+%d" % result["points"], style.text_color, text_center)
	if result["streak"] >= MIN_COMBO_TEXT:
		_pop_text("¡Combo x%d!" % result["streak"], style.highlight_color, text_center - Vector2(0, TEXT_SPACING))
	if result["board_empty"]:
		_pop_text("¡Tablero limpio!", style.accent_color, text_center + Vector2(0, TEXT_SPACING))


## Llama a "callable" pasados "delay" segundos (o ya, si es 0).
func _after(delay: float, callable: Callable) -> void:
	if delay <= 0.0:
		callable.call()
	else:
		get_tree().create_timer(delay).timeout.connect(callable)


## Animación de una celda que se vacía (la misma que en los demás modos).
func _spawn_cleared(cell: Vector2i, family: int) -> void:
	var rect := board_view.cell_rect(cell.x, cell.y)
	var effect: ClearedCell = ClearedCellScene.instantiate()
	effect.family = family
	effect.block_size = rect.size
	effect.position = _cell_center(cell)
	add_child(effect)


## Anillo que crece sobre una celda.
func _spawn_pulse(cell: Vector2i, color: Color) -> void:
	var ring := PulseRing.new()
	ring.color = color
	ring.radius = board_view.cell_size() * 0.45
	ring.position = _cell_center(cell)
	add_child(ring)


## Texto pequeño de puntos junto a una celda (puntos de fantasía).
func _cell_text(cell: Vector2i, points: int, style: ArtStyle) -> void:
	if points > 0:
		_pop_text("+%d" % points, style.highlight_color, _cell_center(cell) - Vector2(0, board_view.cell_size() * 0.6))


## Centro de una celda en coordenadas de esta capa.
func _cell_center(cell: Vector2i) -> Vector2:
	return _to_local_space(board_view.global_position + board_view.cell_rect(cell.x, cell.y).get_center())


## Punto del tablero dado en fracciones de su tamaño, en coordenadas de la capa.
func _board_point(fx: float, fy: float) -> Vector2:
	return _to_local_space(board_view.global_position + board_view.size * Vector2(fx, fy))


func _pop_text(message: String, color: Color, center: Vector2, max_width: float = 0.0) -> void:
	var label: FloatingText = FloatingTextScene.instantiate()
	add_child(label)
	label.pop(message, color, center, max_width)


## Convierte una posición global a coordenadas de esta capa.
func _to_local_space(global_point: Vector2) -> Vector2:
	return global_point - global_position


## Aviso de estilo desbloqueado: "¡Nuevo estilo: X!" sobre el tablero.
## Lo lanza el controlador al recibir style_unlocked de StyleManager (que
## solo se emite la primera vez que sale cada estilo).
func show_new_style(style: ArtStyle) -> void:
	var center := _to_local_space(board_view.global_position + board_view.size * Vector2(0.5, 0.3))
	_pop_text("¡Nuevo estilo: %s!" % style.display_name, style.accent_color, center, board_view.size.x - 40.0)
