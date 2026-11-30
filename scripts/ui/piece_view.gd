## Dibuja una pieza (en la bandeja o mientras se arrastra).
##
## Es un Node2D y no un Control porque no queremos que ningún contenedor lo
## coloque: lo movemos nosotros a mano (por ejemplo, siguiendo al dedo).
## Con draw_offset a cero (lo normal), su posición es la esquina superior
## izquierda de la pieza.
class_name PieceView
extends Node2D

## Pieza a dibujar. Al cambiarla se vuelve a pintar.
## (El bloque "set(value)" se ejecuta cada vez que se asigna la variable.)
var piece: PieceShape:
	set(value):
		piece = value
		queue_redraw()

## Lado de cada celda en píxeles, incluido el hueco de separación.
var cell_size: float = 40.0:
	set(value):
		cell_size = value
		queue_redraw()

## Desplazamiento con el que se dibujan las celdas respecto al origen del nodo.
## Un Node2D gira ("rotation") alrededor de su origen; si el origen es la
## esquina superior izquierda, la pieza giraría alrededor de esa esquina. Con
## draw_offset = -pixel_size() / 2 el origen queda en el centro de la pieza y
## gira sobre sí misma (lo usa la bandeja para animar el giro).
var draw_offset: Vector2 = Vector2.ZERO:
	set(value):
		draw_offset = value
		queue_redraw()


func _ready() -> void:
	# Si cambia el estilo, la pieza se vuelve a dibujar con él.
	StyleManager.style_changed.connect(queue_redraw.unbind(1))


## Tamaño total de la pieza en píxeles.
func pixel_size() -> Vector2:
	if piece == null:
		return Vector2.ZERO
	return Vector2(piece.size) * cell_size


func _draw() -> void:
	if piece == null:
		return
	# Misma separación entre celdas que en el tablero, para que encajen.
	var gap: float = cell_size * BoardView.GAP_RATIO
	for cell in piece.cells:
		var rect := Rect2(draw_offset + Vector2(cell) * cell_size + Vector2(gap, gap) / 2.0,
			Vector2(cell_size - gap, cell_size - gap))
		BlockPainter.draw_family_block(self, rect, piece.family, StyleManager.current)
