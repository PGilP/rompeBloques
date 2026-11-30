## Catálogo con las 37 piezas del juego.
##
## Cada orientación es una pieza distinta. Por eso se escriben todas a mano,
## dibujadas con texto: "#" es una celda ocupada y "." un hueco. Así se ven de
## un vistazo y es fácil retocarlas.
##
## En el modo con giro, girar una pieza es cambiarla por otra del catálogo: la
## que tiene la forma girada 90°. Esa tabla de giros se calcula sola a partir
## de las formas, así que no hay que escribirla a mano.
##
## Uso desde otros scripts (todo es "static": no hace falta crear un objeto):
##     PieceCatalog.all()                  -> las 37 piezas
##     PieceCatalog.by_id("t_up")          -> una pieza concreta
##     PieceCatalog.rotated_id("t_down")   -> "t_left" (girada 90° a la derecha)
##     PieceCatalog.orientations("t_up")   -> las 4 T
class_name PieceCatalog
extends RefCounted

## Familias de color. Empiezan en 1 porque en el tablero el 0 significa "vacía".
## NEUTRAL no es la familia de ninguna pieza: es el color de las celdas del
## modo fantasía que no vienen de una pieza (criaturas, piedra y los bloques
## que deja Purificar).
enum Family { DOT = 1, LINE, SQUARE, CORNER, L, T, SZ, NEUTRAL }

## Número de familias de color de las piezas (sin contar NEUTRAL).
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

	# Rectángulos de 6 celdas, 3x2 y 2x3 (2)
	["rect6_h", Family.SQUARE, "rect6", ["###", "###"]],
	["rect6_v", Family.SQUARE, "rect6", ["##", "##", "##"]],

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
## Tabla de giros: id -> id de la pieza girada 90° en sentido horario.
static var _rotated: Dictionary = {}


## Devuelve las 37 piezas. No hay que modificar el array devuelto.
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


## Devuelve el id de la pieza que resulta de girar la pieza "id" 90° en
## sentido horario. Si el id no existe, devuelve "".
static func rotated_id(id: String) -> String:
	if _pieces.is_empty():
		_build()
	return _rotated.get(id, "")


## Devuelve la pieza y todos sus giros, sin repetir: 1 pieza para las que se
## ven igual al girarlas (punto, cuadrados), 2 para las líneas, los
## rectángulos y la S/Z, y 4 para el resto. La primera es la propia pieza.
static func orientations(id: String) -> Array[PieceShape]:
	var result: Array[PieceShape] = []
	var piece := by_id(id)
	# Se va girando hasta volver a la pieza de partida (como mucho 4 pasos).
	while piece != null and not result.has(piece):
		result.append(piece)
		piece = by_id(_rotated.get(piece.id, ""))
	return result


## Gira unas celdas 90° en sentido horario dentro de una caja de "height"
## filas: (x, y) -> (height - 1 - y, x). Como las celdas empiezan en (0, 0),
## las giradas también, sin tener que moverlas.
static func rotate_cells(cells: Array[Vector2i], height: int) -> Array[Vector2i]:
	var rotated: Array[Vector2i] = []
	for cell in cells:
		rotated.append(Vector2i(height - 1 - cell.y, cell.x))
	return rotated


## Clave de texto que identifica una forma: sus celdas ordenadas. Dos piezas
## con la misma forma dan la misma clave aunque sus celdas vengan en otro orden.
static func shape_key(cells: Array[Vector2i]) -> String:
	var sorted := cells.duplicate()
	sorted.sort()
	return str(sorted)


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

	# Tabla de giros: para cada pieza se gira su forma y se busca qué pieza
	# del catálogo tiene esa forma. Si alguna no la encontrara, sería un error
	# del catálogo (lo comprueban los tests).
	var by_shape: Dictionary = {}
	for piece in _pieces:
		by_shape[shape_key(piece.cells)] = piece.id
	for piece in _pieces:
		var key := shape_key(rotate_cells(piece.cells, piece.size.y))
		if by_shape.has(key):
			_rotated[piece.id] = by_shape[key]
