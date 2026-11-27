## Una pieza del juego: su forma y a qué familia pertenece.
##
## Es lógica pura (RefCounted, no un nodo): no se dibuja ni está en ninguna
## escena. Las vistas (scripts/ui/) leen estos datos para pintarla.
class_name PieceShape
extends RefCounted

## Identificador único, por ejemplo "t_up" o "line3_h".
var id: String

## Familia de color (valores de PieceCatalog.Family, de 1 a 7). Las celdas
## colocadas en el tablero guardan este número para saber de qué color son.
var family: int

## Grupo para el generador de piezas: todas las orientaciones de una misma
## forma comparten grupo (por ejemplo, las 4 T son del grupo "t").
var group: String

## Celdas que ocupa la pieza, relativas a su esquina superior izquierda.
## Vector2i(x, y): x es la columna y y la fila (y crece hacia abajo).
var cells: Array[Vector2i] = []

## Ancho y alto de la pieza en celdas.
var size: Vector2i


func _init(p_id: String, p_family: int, p_group: String, p_cells: Array[Vector2i]) -> void:
	id = p_id
	family = p_family
	group = p_group
	cells = p_cells
	for cell in cells:
		size.x = maxi(size.x, cell.x + 1)
		size.y = maxi(size.y, cell.y + 1)


## Número de celdas de la pieza.
func cell_count() -> int:
	return cells.size()
