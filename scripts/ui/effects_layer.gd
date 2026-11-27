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


## Reacciona a una colocación. Si no se han eliminado líneas, no hace nada.
func play_placement(result: Dictionary) -> void:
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
