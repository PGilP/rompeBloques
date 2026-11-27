## Tests de las reglas del tablero (spec board).
extends "res://tests/base_test_case.gd"


# --- Tablero inicial y colocación ---------------------------------------

func test_tablero_inicial_vacio() -> void:
	var board := BoardModel.new()
	assert_eq(board.cells.size(), 64)
	assert_true(board.is_empty())


func test_posicion_libre() -> void:
	var board := BoardModel.new()
	var piece := PieceCatalog.by_id("t_down")
	assert_true(board.can_place(piece, Vector2i(2, 3)))
	board.place(piece, Vector2i(2, 3))
	# t_down es "###" / ".#." -> (2,3) (3,3) (4,3) y (3,4).
	for cell in [Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(3, 4)]:
		assert_eq(board.get_cell(cell.x, cell.y), PieceCatalog.Family.T, "celda %s" % cell)
	assert_eq(board.filled_count(), 4)


func test_celda_ocupada() -> void:
	var board := BoardModel.new()
	board.set_cell(3, 4, PieceCatalog.Family.DOT)
	var before := board.cells.duplicate()
	assert_false(board.can_place(PieceCatalog.by_id("t_down"), Vector2i(2, 3)))
	assert_eq(board.cells, before, "el tablero no cambia al comprobar")


func test_fuera_del_tablero() -> void:
	var board := BoardModel.new()
	var line := PieceCatalog.by_id("line3_h")
	assert_false(board.can_place(line, Vector2i(6, 0)), "se sale por la derecha")
	assert_false(board.can_place(line, Vector2i(-1, 0)), "se sale por la izquierda")
	assert_false(board.can_place(PieceCatalog.by_id("line3_v"), Vector2i(0, 6)), "se sale por abajo")
	assert_false(board.can_place(line, Vector2i(0, -1)), "se sale por arriba")
	assert_true(board.can_place(line, Vector2i(5, 7)), "justo en la esquina")


# --- Eliminación de líneas ----------------------------------------------

func test_una_fila_completa() -> void:
	var board := BoardModel.new()
	_fill_row(board, 3)
	board.set_cell(0, 4, PieceCatalog.Family.DOT)   # celda en otra fila
	var lines := board.find_full_lines()
	assert_eq(lines["rows"], [3] as Array[int])
	assert_eq(lines["cols"], [] as Array[int])
	assert_eq(board.clear_lines(lines["rows"], lines["cols"]), 8)
	for x in 8:
		assert_eq(board.get_cell(x, 3), BoardModel.EMPTY)
	assert_eq(board.get_cell(0, 4), PieceCatalog.Family.DOT, "las demás celdas no cambian")


func test_fila_y_columna_a_la_vez() -> void:
	var board := BoardModel.new()
	_fill_row(board, 2)
	_fill_col(board, 5)
	var lines := board.find_full_lines()
	assert_eq(lines["rows"], [2] as Array[int])
	assert_eq(lines["cols"], [5] as Array[int])
	assert_eq(board.clear_lines(lines["rows"], lines["cols"]), 15, "el cruce cuenta una vez")
	assert_true(board.is_empty())


func test_varias_filas_a_la_vez() -> void:
	var board := BoardModel.new()
	_fill_row(board, 6)
	_fill_row(board, 7)
	var lines := board.find_full_lines()
	assert_eq(lines["rows"], [6, 7] as Array[int])
	assert_eq(board.clear_lines(lines["rows"], lines["cols"]), 16)


func test_sin_lineas_completas() -> void:
	var board := BoardModel.new()
	_fill_row(board, 1)
	board.set_cell(4, 1, BoardModel.EMPTY)
	var lines := board.find_full_lines()
	assert_true(lines["rows"].is_empty() and lines["cols"].is_empty())
	assert_eq(board.clear_lines(lines["rows"], lines["cols"]), 0)
	assert_eq(board.filled_count(), 7)


func test_sin_gravedad() -> void:
	var board := BoardModel.new()
	_fill_row(board, 5)
	board.set_cell(2, 4, PieceCatalog.Family.T)
	board.set_cell(6, 4, PieceCatalog.Family.SZ)
	var lines := board.find_full_lines()
	board.clear_lines(lines["rows"], lines["cols"])
	assert_eq(board.get_cell(2, 4), PieceCatalog.Family.T, "sigue en la fila 4")
	assert_eq(board.get_cell(6, 4), PieceCatalog.Family.SZ, "sigue en la fila 4")
	assert_eq(board.get_cell(2, 5), BoardModel.EMPTY, "no ha caído")


# --- ¿Cabe en algún sitio? ----------------------------------------------

func test_tablero_lleno_salvo_una_celda() -> void:
	var board := BoardModel.new()
	board.cells.fill(PieceCatalog.Family.SQUARE)
	board.set_cell(4, 4, BoardModel.EMPTY)
	assert_eq(board.filled_count(), 63)
	for piece in PieceCatalog.all():
		assert_eq(board.fits_anywhere(piece), piece.id == "dot", "¿cabe %s?" % piece.id)


func test_tablero_vacio_cabe_todo() -> void:
	var board := BoardModel.new()
	for piece in PieceCatalog.all():
		assert_true(board.fits_anywhere(piece), "cabe " + piece.id)
	assert_almost_eq(board.fill_ratio(), 0.0, 0.0001)


# --- Consultas sin efectos ----------------------------------------------

func test_lineas_que_completaria_sin_modificar() -> void:
	var board := BoardModel.new()
	for i in 8:
		if i != 5:
			board.set_cell(i, 2, PieceCatalog.Family.LINE)   # fila 2 sin (5,2)
		if i != 2:
			board.set_cell(5, i, PieceCatalog.Family.LINE)   # columna 5 sin (5,2)
	var before := board.cells.duplicate()
	var lines := board.lines_completed_by(PieceCatalog.by_id("dot"), Vector2i(5, 2))
	assert_eq(lines["rows"], [2] as Array[int])
	assert_eq(lines["cols"], [5] as Array[int])
	assert_eq(board.cells, before, "el tablero no cambia")


func test_lineas_que_completaria_ninguna() -> void:
	var board := BoardModel.new()
	var lines := board.lines_completed_by(PieceCatalog.by_id("square3"), Vector2i(0, 0))
	assert_true(lines["rows"].is_empty() and lines["cols"].is_empty())
	assert_true(board.is_empty(), "el tablero sigue vacío")


func test_celdas_de_lineas_sin_repetir_el_cruce() -> void:
	var board := BoardModel.new()
	var cells := board.cells_in_lines([2] as Array[int], [5] as Array[int])
	assert_eq(cells.size(), 15)
	assert_eq(cells.count(Vector2i(5, 2)), 1, "el cruce aparece una vez")


func _fill_row(board: BoardModel, y: int) -> void:
	for x in 8:
		board.set_cell(x, y, PieceCatalog.Family.LINE)


func _fill_col(board: BoardModel, x: int) -> void:
	for y in 8:
		board.set_cell(x, y, PieceCatalog.Family.LINE)
