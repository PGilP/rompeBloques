## Catálogo con las 35 piezas del juego.
##
## Las piezas no se rotan: cada orientación es una pieza distinta. Por eso se
## escriben todas a mano, dibujadas con texto: "#" es una celda ocupada y "."
## un hueco. Así se ven de un vistazo y es fácil retocarlas.
##
## Uso desde otros scripts (todo es "static": no hace falta crear un objeto):
##     PieceCatalog.all()             -> las 35 piezas
##     PieceCatalog.by_id("t_up")     -> una pieza concreta
class_name PieceCatalog
extends RefCounted

## Familias de color. Empiezan en 1 porque en el tablero el 0 significa "vacía".
enum Family { DOT = 1, LINE, SQUARE, CORNER, L, T, SZ }

## Número de familias de color.
const FAMILY_COUNT: int = 7

## Definición de las piezas: [id, familia, grupo, dibujo].
const SHAPES: Array = [
	# Punto (1)
	["dot", Family.DOT, "dot", ["#"]],

	# Líneas de 2 a 5, en horizontal y vertical (8)
	["line2_h", Family.LINE, "line2", ["##"]],
	["line2_v", Family.LINE, "line2", ["#", "#"]],
	["line3_h", Family.LINE, "line3", ["###"]],
	["line3_v", Family.LINE, "line3", ["#", "#", "#"]],
	["line4_h", Family.LINE, "line4", ["####"]],
	["line4_v", Family.LINE, "line4", ["#", "#", "#", "#"]],
	["line5_h", Family.LINE, "line5", ["#####"]],
	["line5_v", Family.LINE, "line5", ["#", "#", "#", "#", "#"]],

	# Cuadrados (2)
	["square2", Family.SQUARE, "square2", ["##", "##"]],
	["square3", Family.SQUARE, "square3", ["###", "###", "###"]],

	# Esquina pequeña de 3 celdas (4)
	["corner3_a", Family.CORNER, "corner3", ["##", "#."]],
	["corner3_b", Family.CORNER, "corner3", ["##", ".#"]],
	["corner3_c", Family.CORNER, "corner3", ["#.", "##"]],
	["corner3_d", Family.CORNER, "corner3", [".#", "##"]],

	# L grande de 5 celdas en 3x3 (4)
	["l5_a", Family.L, "l5", ["###", "#..", "#.."]],
	["l5_b", Family.L, "l5", ["###", "..#", "..#"]],
	["l5_c", Family.L, "l5", ["#..", "#..", "###"]],
	["l5_d", Family.L, "l5", ["..#", "..#", "###"]],

	# L de 4 celdas y su versión reflejada (8)
	["l4_a", Family.L, "l4", ["#.", "#.", "##"]],
	["l4_b", Family.L, "l4", ["###", "#.."]],
	["l4_c", Family.L, "l4", ["##", ".#", ".#"]],
	["l4_d", Family.L, "l4", ["..#", "###"]],
	["l4_e", Family.L, "l4", [".#", ".#", "##"]],
	["l4_f", Family.L, "l4", ["#..", "###"]],
	["l4_g", Family.L, "l4", ["##", "#.", "#."]],
	["l4_h", Family.L, "l4", ["###", "..#"]],

	# T (4)
	["t_down", Family.T, "t", ["###", ".#."]],
	["t_up", Family.T, "t", [".#.", "###"]],
	["t_right", Family.T, "t", ["#.", "##", "#."]],
	["t_left", Family.T, "t", [".#", "##", ".#"]],

	# S y Z (4)
	["s_h", Family.SZ, "sz", [".##", "##."]],
	["s_v", Family.SZ, "sz", ["#.", "##", ".#"]],
	["z_h", Family.SZ, "sz", ["##.", ".##"]],
	["z_v", Family.SZ, "sz", [".#", "##", "#."]],
]

# "static var": una sola copia compartida por todo el juego. Las piezas se
# construyen la primera vez que alguien las pide y se reutilizan después.
static var _pieces: Array[PieceShape] = []
static var _by_id: Dictionary = {}


## Devuelve las 35 piezas. No hay que modificar el array devuelto.
static func all() -> Array[PieceShape]:
	if _pieces.is_empty():
		_build()
	return _pieces


## Devuelve la pieza con ese id, o null si no existe.
static func by_id(id: String) -> PieceShape:
	if _pieces.is_empty():
		_build()
	return _by_id.get(id)


## Indica si existe una pieza con ese id.
static func has_piece(id: String) -> bool:
	return by_id(id) != null


## Convierte un dibujo de texto en la lista de celdas ocupadas.
## Por ejemplo ["##", "#."] -> [(0,0), (1,0), (0,1)].
static func parse_rows(rows: Array) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] == "#":
				cells.append(Vector2i(x, y))
	return cells


static func _build() -> void:
	for entry in SHAPES:
		var piece := PieceShape.new(entry[0], entry[1], entry[2], parse_rows(entry[3]))
		_pieces.append(piece)
		_by_id[piece.id] = piece
