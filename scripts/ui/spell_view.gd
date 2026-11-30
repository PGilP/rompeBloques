## Dibuja un hechizo del modo fantasía: en el hueco mágico de la bandeja o
## mientras se arrastra hacia el tablero.
##
## Es como PieceView (un Node2D que movemos a mano), pero de una sola celda y
## pintado con FantasyPainter. Tiene la misma interfaz que PieceView para lo
## que usa la bandeja (cell_size, draw_offset y pixel_size), así la bandeja
## puede tratar igual una pieza y un hechizo al arrastrar y al devolverlos.
class_name SpellView
extends Node2D

## Hechizo a dibujar (uno de FantasyState.SPELL_TYPES), o "" para nada.
var spell: String = "":
	set(value):
		spell = value
		queue_redraw()

## Dirección del Rayo (solo cambia su flecha).
var vertical: bool = false:
	set(value):
		vertical = value
		queue_redraw()

## Lado de la celda en píxeles, incluido el hueco de separación.
var cell_size: float = 40.0:
	set(value):
		cell_size = value
		queue_redraw()

## Desplazamiento del dibujo respecto al origen del nodo (ver PieceView).
var draw_offset: Vector2 = Vector2.ZERO:
	set(value):
		draw_offset = value
		queue_redraw()


func _ready() -> void:
	StyleManager.style_changed.connect(queue_redraw.unbind(1))


## Tamaño total en píxeles: una celda.
func pixel_size() -> Vector2:
	return Vector2(cell_size, cell_size)


func _draw() -> void:
	if spell.is_empty():
		return
	var gap: float = cell_size * BoardView.GAP_RATIO
	var rect := Rect2(draw_offset + Vector2(gap, gap) / 2.0, Vector2(cell_size - gap, cell_size - gap))
	FantasyPainter.draw_spell(self, rect, spell, vertical, StyleManager.current)
