## Las reglas del tablero de 8x8: dónde cabe una pieza, colocarla y eliminar
## las filas y columnas completas.
##
## Lógica pura: no dibuja nada. BoardView (scripts/ui/board_view.gd) lee
## este modelo para pintarlo.
class_name BoardModel
extends RefCounted

## Número de filas y columnas.
const SIZE: int = 8

## Valor de una celda vacía. Una celda ocupada guarda la familia de color de
## la pieza que la ocupa (de 1 a 7, ver PieceCatalog.Family).
const EMPTY: int = 0

## Las 64 celdas en un array plano, fila a fila: la celda (x, y) está en el
## índice y * 8 + x. Un array plano es fácil de copiar, comparar y guardar.
var cells: Array[int] = []


func _init() -> void:
	clear()


## Vacía todo el tablero.
func clear() -> void:
	cells.resize(SIZE * SIZE)
	cells.fill(EMPTY)


## Indica si (x, y) está dentro del tablero.
func is_inside(x: int, y: int) -> bool:
	return x >= 0 and x < SIZE and y >= 0 and y < SIZE


func get_cell(x: int, y: int) -> int:
	return cells[y * SIZE + x]


func set_cell(x: int, y: int, value: int) -> void:
	cells[y * SIZE + x] = value


## Indica si la pieza cabe con su esquina superior izquierda en "origin":
## todas sus celdas deben caer dentro del tablero y sobre celdas vacías.
func can_place(piece: PieceShape, origin: Vector2i) -> bool:
	for cell in piece.cells:
		var target: Vector2i = origin + cell
		if not is_inside(target.x, target.y) or get_cell(target.x, target.y) != EMPTY:
			return false
	return true


## Coloca la pieza. Solo hay que llamarla si can_place() ha devuelto true.
## No elimina líneas: eso se hace después con find_full_lines() y clear_lines().
func place(piece: PieceShape, origin: Vector2i) -> void:
	for cell in piece.cells:
		var target: Vector2i = origin + cell
		set_cell(target.x, target.y, piece.family)


## Busca las filas y columnas que tienen sus 8 celdas ocupadas.
## Devuelve {"rows": [...], "cols": [...]} con sus números (de 0 a 7).
func find_full_lines() -> Dictionary:
	var rows: Array[int] = []
	var cols: Array[int] = []
	for i in SIZE:
		if _is_row_full(i):
			rows.append(i)
		if _is_col_full(i):
			cols.append(i)
	return {"rows": rows, "cols": cols}


## Qué filas y columnas quedarían completas si se colocara la pieza en
## "origin", sin modificar el tablero. Sirve para resaltarlas mientras el
## jugador arrastra. Solo hay que llamarla si can_place() ha devuelto true.
## Devuelve {"rows": [...], "cols": [...]}, igual que find_full_lines().
func lines_completed_by(piece: PieceShape, origin: Vector2i) -> Dictionary:
	# Se prueba sobre el tablero real y después se deja como estaba:
	# es más sencillo que repetir la lógica de find_full_lines().
	var saved: Array[int] = cells.duplicate()
	place(piece, origin)
	var lines := find_full_lines()
	cells = saved
	return lines


## Celdas que ocupan las filas y columnas indicadas (cada una una sola vez).
func cells_in_lines(rows: Array[int], cols: Array[int]) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in rows:
		for x in SIZE:
			result.append(Vector2i(x, y))
	for x in cols:
		for y in SIZE:
			if not y in rows:
				result.append(Vector2i(x, y))
	return result


## Vacía a la vez las filas y columnas indicadas. Devuelve cuántas celdas se
## han vaciado; una celda en el cruce de una fila y una columna cuenta una vez.
##
## Primero se apuntan todas las celdas y después se vacían. Si se vaciara la
## fila antes de mirar la columna, la columna ya no estaría completa.
func clear_lines(rows: Array[int], cols: Array[int]) -> int:
	# Usamos un Dictionary como "conjunto": cada índice se apunta una sola vez.
	var to_clear := {}
	for y in rows:
		for x in SIZE:
			to_clear[y * SIZE + x] = true
	for x in cols:
		for y in SIZE:
			to_clear[y * SIZE + x] = true
	for index in to_clear:
		cells[index] = EMPTY
	return to_clear.size()


## Indica si la pieza cabe en alguna posición del tablero.
func fits_anywhere(piece: PieceShape) -> bool:
	# Solo hace falta probar orígenes donde la pieza no se sale por la derecha
	# ni por abajo.
	for y in SIZE - piece.size.y + 1:
		for x in SIZE - piece.size.x + 1:
			if can_place(piece, Vector2i(x, y)):
				return true
	return false


## Número de celdas ocupadas.
func filled_count() -> int:
	return SIZE * SIZE - cells.count(EMPTY)


## Proporción de celdas ocupadas, de 0.0 (vacío) a 1.0 (lleno).
func fill_ratio() -> float:
	return float(filled_count()) / float(SIZE * SIZE)


func is_empty() -> bool:
	return filled_count() == 0


func _is_row_full(y: int) -> bool:
	for x in SIZE:
		if get_cell(x, y) == EMPTY:
			return false
	return true


func _is_col_full(x: int) -> bool:
	for y in SIZE:
		if get_cell(x, y) == EMPTY:
			return false
	return true
