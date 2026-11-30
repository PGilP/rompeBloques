## Estado completo de una partida: tablero, bandeja y si ha terminado.
##
## Es el único punto de entrada para jugar: las vistas nunca modifican el
## tablero directamente, sino que llaman a place_from_tray(). Cuando algo
## cambia, GameState emite una señal y quien esté conectado (las vistas) se
## entera y se actualiza.
##
## Una señal es un aviso: "ha pasado esto". Quien quiera enterarse se conecta
## con señal.connect(función) y esa función se ejecuta cada vez que se emite.
class_name GameState
extends RefCounted

## El tablero ha cambiado (pieza colocada, líneas eliminadas o partida nueva).
signal board_changed
## Se han eliminado filas y/o columnas. Se emite antes que board_changed.
signal lines_cleared(rows: Array[int], cols: Array[int])
## La bandeja ha cambiado (pieza usada o tanda nueva).
signal tray_changed
## Se ha colocado una pieza. "result" es un Dictionary con todo lo que ha
## pasado, para que nadie tenga que recalcularlo:
##   cells_placed, rows, cols, cells_cleared, board_empty, points, streak
##   cleared: lista de {"cell": Vector2i, "family": int} con las celdas
##            eliminadas y su color (el tablero ya está vacío ahí).
signal placed(result: Dictionary)
## Ha cambiado la puntuación, el récord o la racha.
signal score_changed(score: int, best: int, streak: int)
## Ninguna pieza de la bandeja cabe: la partida ha terminado.
signal game_over(score: int, best: int, is_new_best: bool)

## Se ha terminado de procesar una colocación: tablero, puntuación y bandeja ya
## están al día y la comprobación de fin de partida hecha. Es el momento seguro
## para guardar (la señal "placed" se emite antes de vaciar el hueco de la bandeja).
signal turn_finished

## Versión del formato de guardado. Si algún día cambia el formato, se sube y
## las partidas antiguas se descartan limpiamente en vez de fallar.
const SAVE_VERSION: int = 1

## Número de huecos de la bandeja.
const TRAY_SIZE: int = 3

var board: BoardModel = BoardModel.new()

## Puntos, racha y récord.
var score: ScoreModel = ScoreModel.new()

## Ids de las piezas de la bandeja; "" indica un hueco ya usado.
var tray: Array[String] = []

## true cuando la partida ha terminado.
var is_over: bool = false

## Modo de la partida: false es el clásico (las piezas no se giran) y true el
## modo con giro (tocar una pieza de la bandeja la gira). Se fija antes de
## new_game() y no cambia durante la partida; from_dict() lo restaura.
var rotation_enabled: bool = false

## Modo fantasía: si es true, new_game() crea la capa de fantasía (criaturas,
## hechizos y runas). Se fija antes de new_game() y no cambia en la partida.
var fantasy_enabled: bool = false

## Capa de fantasía de la partida, o null si la partida no es de fantasía.
var fantasy: FantasyState = null

## Semilla para el azar de la capa de fantasía. -1 = al azar (partida normal);
## los tests ponen un número para que todo sea repetible.
var fantasy_seed: int = -1

var generator: PieceGenerator


## Se le puede pasar un generador propio (los tests lo usan para controlar
## qué piezas salen). Si no, se crea uno aleatorio.
func _init(p_generator: PieceGenerator = null) -> void:
	generator = p_generator if p_generator != null else PieceGenerator.new()
	tray.resize(TRAY_SIZE)
	tray.fill("")


## Empieza una partida: tablero vacío y tanda nueva.
func new_game() -> void:
	board.clear()
	score.new_game()
	is_over = false
	# La capa de fantasía solo existe en las partidas de fantasía; en las demás
	# se queda en null y nada de lo nuevo interviene.
	if fantasy_enabled:
		fantasy = FantasyState.new(fantasy_seed)
		fantasy.reset()
	else:
		fantasy = null
	board_changed.emit()
	_emit_score()
	_refill_tray()


## Devuelve la pieza del hueco "slot" (0, 1 o 2), o null si está vacío.
func tray_piece(slot: int) -> PieceShape:
	if tray[slot].is_empty():
		return null
	return PieceCatalog.by_id(tray[slot])


## Intenta colocar la pieza del hueco "slot" con su esquina superior
## izquierda en la celda "origin". Devuelve true si se ha colocado.
##
## Si se coloca: elimina las líneas completas, vacía el hueco, repone la
## bandeja si se han usado las 3 piezas y comprueba si la partida ha terminado.
func place_from_tray(slot: int, origin: Vector2i) -> bool:
	if is_over or slot < 0 or slot >= TRAY_SIZE:
		return false
	var piece := tray_piece(slot)
	if piece == null or not board.can_place(piece, origin):
		return false
	if fantasy != null:
		_place_fantasy(slot, piece, origin)
		return true

	board.place(piece, origin)
	var lines := board.find_full_lines()
	var rows: Array[int] = lines["rows"]
	var cols: Array[int] = lines["cols"]
	var cells_cleared: int = 0
	# Antes de vaciar, apuntamos qué celdas se van a eliminar y de qué color
	# eran, para que las animaciones puedan dibujarlas desapareciendo.
	var cleared: Array[Dictionary] = []
	for cell in board.cells_in_lines(rows, cols):
		cleared.append({"cell": cell, "family": board.get_cell(cell.x, cell.y)})
	if not rows.is_empty() or not cols.is_empty():
		cells_cleared = board.clear_lines(rows, cols)
		lines_cleared.emit(rows, cols)
	board_changed.emit()

	var line_count: int = rows.size() + cols.size()
	var points: int = score.register_placement(piece.cell_count(), cells_cleared, line_count, board.is_empty())
	placed.emit({
		"cells_placed": piece.cell_count(),
		"rows": rows,
		"cols": cols,
		"cells_cleared": cells_cleared,
		"cleared": cleared,
		"board_empty": line_count > 0 and board.is_empty(),
		"points": points,
		"streak": score.streak,
	})
	_emit_score()

	tray[slot] = ""
	if tray.all(func(id: String) -> bool: return id.is_empty()):
		_refill_tray()
	else:
		tray_changed.emit()
		check_game_over()
	turn_finished.emit()
	return true


## Gira 90° en sentido horario la pieza del hueco "slot". Solo funciona en el
## modo con giro, con la partida en marcha y si el hueco tiene pieza; si no,
## devuelve false y no cambia nada.
##
## Girar no es una jugada: no toca el tablero ni la puntuación. Se emite
## turn_finished para que la partida se guarde con la pieza ya girada.
func rotate_tray_piece(slot: int) -> bool:
	if not rotation_enabled or is_over or slot < 0 or slot >= TRAY_SIZE:
		return false
	if tray[slot].is_empty():
		return false
	# Si la pieza lleva runa, la runa gira con ella: a su celda se le aplica el
	# mismo giro que a las celdas de la pieza.
	if fantasy != null and not fantasy.tray_runes[slot].is_empty():
		var height: int = PieceCatalog.by_id(tray[slot]).size.y
		var rune_cell: Array[Vector2i] = [fantasy.tray_runes[slot]["cell"]]
		fantasy.tray_runes[slot]["cell"] = PieceCatalog.rotate_cells(rune_cell, height)[0]
	tray[slot] = PieceCatalog.rotated_id(tray[slot])
	tray_changed.emit()
	turn_finished.emit()
	return true


## Indica si la pieza cabe en algún sitio del tablero. En el modo con giro
## basta con que quepa alguna de sus orientaciones. La usan el fin de partida
## y el atenuado de la bandeja, para que las dos reglas coincidan siempre.
func piece_fits(piece: PieceShape) -> bool:
	if not rotation_enabled:
		return board.fits_anywhere(piece)
	for orientation in PieceCatalog.orientations(piece.id):
		if board.fits_anywhere(orientation):
			return true
	return false


## Comprueba si alguna pieza de la bandeja cabe. Si ninguna cabe, termina la
## partida y emite game_over. Devuelve true si la partida ha terminado.
func check_game_over() -> bool:
	if is_over:
		return true
	for slot in TRAY_SIZE:
		var piece := tray_piece(slot)
		if piece != null and piece_fits(piece):
			return false
	# En fantasía, un hechizo usable en el hueco mágico es un salvavidas.
	if spell_usable():
		return false
	is_over = true
	game_over.emit(score.score, score.best, score.is_new_best())
	return true


## Convierte la partida en un diccionario de datos simples (números y textos)
## que se puede escribir como JSON. No incluye el estilo (no es del juego, lo
## añade SaveService) ni el récord (es del perfil).
func to_dict() -> Dictionary:
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"board": board.cells.duplicate(),
		"tray": tray.duplicate(),
		"rotation": rotation_enabled,
	}
	# Solo las partidas de fantasía llevan "fantasy": que esté o no es lo que
	# dice al cargar si la partida es de fantasía.
	if fantasy != null:
		data["fantasy"] = fantasy.to_dict()
	data.merge(score.to_dict())
	return data


## Restaura la partida desde un diccionario (normalmente leído de un JSON).
## Valida todo ANTES de tocar nada: si algo no cuadra devuelve false y la
## partida queda exactamente como estaba. Una partida restaurada nunca está
## terminada (las terminadas no se guardan).
func from_dict(data: Dictionary) -> bool:
	if ScoreModel.parse_count(data.get("version")) != SAVE_VERSION:
		return false

	# Tablero: 64 celdas con valores de 0 (vacía) a 8 (familias de color 1-7 y
	# el color neutro del modo fantasía).
	var raw_cells: Variant = data.get("board")
	if typeof(raw_cells) != TYPE_ARRAY or raw_cells.size() != BoardModel.SIZE * BoardModel.SIZE:
		return false
	var new_cells: Array[int] = []
	for raw in raw_cells:
		var value: int = ScoreModel.parse_count(raw)
		if value < 0 or value > PieceCatalog.Family.NEUTRAL:
			return false
		new_cells.append(value)

	# Bandeja: 3 huecos, cada uno vacío ("") o con el id de una pieza real.
	# Con los 3 vacíos la partida quedaría bloqueada (se repone al usar la
	# última pieza), así que tampoco se acepta.
	var raw_tray: Variant = data.get("tray")
	if typeof(raw_tray) != TYPE_ARRAY or raw_tray.size() != TRAY_SIZE:
		return false
	var new_tray: Array[String] = []
	for raw in raw_tray:
		if typeof(raw) != TYPE_STRING:
			return false
		if not raw.is_empty() and not PieceCatalog.has_piece(raw):
			return false
		new_tray.append(raw)
	if new_tray.all(func(id: String) -> bool: return id.is_empty()):
		return false

	# Modo: es opcional porque las partidas guardadas antes de existir el modo
	# con giro no lo tienen; esas se continúan en el modo clásico. Si está,
	# tiene que ser true o false. (Por eso SAVE_VERSION sigue en 1: subirla
	# descartaría las partidas antiguas.)
	var raw_rotation: Variant = data.get("rotation", false)
	if typeof(raw_rotation) != TYPE_BOOL:
		return false

	# Capa de fantasía: opcional (las partidas sin fantasía, y todas las
	# guardadas antes de existir el modo, no la tienen).
	var new_fantasy: FantasyState = null
	if data.has("fantasy"):
		new_fantasy = FantasyState.from_dict(data["fantasy"])
		if new_fantasy == null or not _fantasy_fits(new_fantasy, new_cells, new_tray):
			return false

	# La puntuación es lo último que se valida porque, si es válida, se aplica
	# en el acto; así no queda nada a medias.
	if not score.from_dict(data):
		return false

	board.cells = new_cells
	tray.assign(new_tray)
	rotation_enabled = raw_rotation
	fantasy = new_fantasy
	fantasy_enabled = new_fantasy != null
	is_over = false
	board_changed.emit()
	tray_changed.emit()
	_emit_score()
	return true


## Comprueba que una capa de fantasía cuadra con el tablero y la bandeja que se
## van a cargar: las criaturas y la piedra están en celdas neutras, las runas
## en celdas ocupadas, y cada runa de la bandeja cae en una celda de su pieza.
func _fantasy_fits(layer: FantasyState, cells: Array[int], new_tray: Array[String]) -> bool:
	for cell in layer.creatures.keys() + layer.stones.keys():
		if cells[cell.y * BoardModel.SIZE + cell.x] != PieceCatalog.Family.NEUTRAL:
			return false
	for cell in layer.runes:
		if cells[cell.y * BoardModel.SIZE + cell.x] == BoardModel.EMPTY:
			return false
	for i in TRAY_SIZE:
		var slot_rune: Dictionary = layer.tray_runes[i]
		if slot_rune.is_empty():
			continue
		if new_tray[i].is_empty() or not slot_rune["cell"] in PieceCatalog.by_id(new_tray[i]).cells:
			return false
	return true


func _emit_score() -> void:
	score_changed.emit(score.score, score.best, score.streak)


## Llena los 3 huecos con una tanda nueva y comprueba si alguna cabe.
func _refill_tray() -> void:
	var batch := generator.next_batch(board.fill_ratio())
	for slot in TRAY_SIZE:
		tray[slot] = batch[slot]
		if fantasy != null:
			fantasy.tray_runes[slot] = fantasy.roll_rune(PieceCatalog.by_id(tray[slot]))
	# Hechizo al azar: a veces una tanda nueva trae uno al hueco mágico vacío.
	if fantasy != null and fantasy.spell.is_empty() and fantasy.chance(SPELL_RANDOM_ONE_IN):
		fantasy.spell = FantasyState.SPELL_TYPES[fantasy.pick_index(FantasyState.SPELL_TYPES.size())]
	tray_changed.emit()
	check_game_over()


# --- Jugadas del modo fantasía -----------------------------------------------

## Probabilidad (1 entre N) de que una tanda nueva traiga un hechizo al azar.
const SPELL_RANDOM_ONE_IN: int = 10


## Indica si el hueco mágico tiene un hechizo que se pueda usar ahora mismo.
## Purificar solo sirve si hay alguna criatura en el tablero.
func spell_usable() -> bool:
	if fantasy == null or fantasy.spell.is_empty():
		return false
	return fantasy.spell != FantasyState.PURIFY or not fantasy.creatures.is_empty()


## Indica si el hechizo del hueco mágico se puede soltar en esa celda.
func can_use_spell(cell: Vector2i) -> bool:
	if is_over or fantasy == null or fantasy.spell.is_empty() or not board.is_inside(cell.x, cell.y):
		return false
	if fantasy.spell == FantasyState.PURIFY:
		return fantasy.has_creature(cell)
	return true


## Cambia la dirección del Rayo del hueco mágico (horizontal <-> vertical).
## No es una colocación, pero se guarda la partida (turn_finished).
func toggle_ray() -> bool:
	if is_over or fantasy == null or fantasy.spell != FantasyState.RAY:
		return false
	fantasy.ray_vertical = not fantasy.ray_vertical
	tray_changed.emit()
	turn_finished.emit()
	return true


## Usa el hechizo del hueco mágico en una celda. Cuenta como una colocación:
## tras su efecto se eliminan las líneas que hubiera completas y siguen el
## turno de las criaturas y la aparición, como en cualquier jugada. Devuelve
## false (sin cambiar nada) si no se puede usar ahí.
func use_spell(cell: Vector2i) -> bool:
	if not can_use_spell(cell):
		return false
	var spell_type: String = fantasy.spell
	fantasy.spell = ""
	fantasy.begin_turn()
	fantasy._step({"type": "spell", "spell": spell_type, "cell": cell,
		"vertical": fantasy.ray_vertical})
	var entries: Array = []
	match spell_type:
		FantasyState.BOMB:
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var target := cell + Vector2i(dx, dy)
					if board.is_inside(target.x, target.y):
						entries.append({"cell": target, "by": FantasyState.BY_EFFECT})
		FantasyState.RAY:
			for i in BoardModel.SIZE:
				var target := Vector2i(cell.x, i) if fantasy.ray_vertical else Vector2i(i, cell.y)
				entries.append({"cell": target, "by": FantasyState.BY_EFFECT})
		FantasyState.FROST:
			# Congela ya en esta jugada y en las FROST_TURNS siguientes. Usarla con
			# otra Escarcha activa vuelve a empezar la cuenta (no se suman).
			fantasy.frost_left = FantasyState.FROST_TURNS + 1
		FantasyState.PURIFY:
			# La criatura desaparece y su celda queda como un bloque neutro normal.
			fantasy.creatures.erase(cell)
	fantasy.resolve(board, entries)
	_finish_fantasy_turn(0, true)
	return true

## Coloca una pieza en una partida de fantasía. Ya se ha comprobado que cabe.
## La runa de la pieza (si lleva) se queda en su celda del tablero.
func _place_fantasy(slot: int, piece: PieceShape, origin: Vector2i) -> void:
	board.place(piece, origin)
	var slot_rune: Dictionary = fantasy.tray_runes[slot]
	if not slot_rune.is_empty():
		fantasy.runes[origin + slot_rune["cell"]] = slot_rune["type"]
		fantasy.tray_runes[slot] = {}
	tray[slot] = ""
	fantasy.begin_turn()
	_finish_fantasy_turn(piece.cell_count(), false)


## Resuelve el resto de una jugada de fantasía, en el orden del diseño:
## eliminar líneas (con golpes, runas y cadenas), puntuar, recompensas,
## turno de las criaturas y aparición, reponer la bandeja y fin de partida.
## Las líneas que ya estaban completas antes (por ejemplo, por el Limo) se
## eliminan también aquí, porque solo las jugadas del jugador eliminan líneas.
func _finish_fantasy_turn(cells_placed: int, is_spell: bool) -> void:
	var lines := board.find_full_lines()
	var rows: Array[int] = lines["rows"]
	var cols: Array[int] = lines["cols"]
	var line_cells := board.cells_in_lines(rows, cols)
	var entries: Array = []
	for cell in line_cells:
		var by: String = FantasyState.BY_BOTH if cell.y in rows and cell.x in cols \
			else (FantasyState.BY_ROW if cell.y in rows else FantasyState.BY_COL)
		entries.append({"cell": cell, "by": by})
	if not entries.is_empty():
		fantasy._step({"type": "lines", "rows": rows, "cols": cols})
	fantasy.resolve(board, entries)
	var turn: Dictionary = fantasy._turn
	# Lo que viene ahora (mordiscos, criaturas, apariciones) se anima después
	# de todas las oleadas de eliminación.
	fantasy._wave = turn["waves"]
	if not rows.is_empty() or not cols.is_empty():
		lines_cleared.emit(rows, cols)
	board_changed.emit()

	# Recompensas: hechizos de los Cofres (o puntos si el hueco está ocupado)
	# y mordiscos de los mímicos a la bandeja.
	for spell_type in turn["spells"]:
		if fantasy.spell.is_empty():
			fantasy.spell = spell_type
		else:
			turn["points"] += FantasyState.POINTS_SPARE_SPELL
	for i in turn["bites"]:
		_bite_tray()

	var line_count: int = rows.size() + cols.size()
	var board_empty: bool = line_count > 0 and board.is_empty()
	var points: int = score.register_placement(cells_placed, line_cells.size(), line_count, board_empty,
		turn["multiplier"], turn["points"], is_spell)

	# Turno de las criaturas y aparición (después de los golpes: una criatura
	# recién aparecida no recibe golpes de esta jugada).
	fantasy.end_turn(board)
	board_changed.emit()

	placed.emit({
		"cells_placed": cells_placed,
		"rows": rows,
		"cols": cols,
		"cells_cleared": line_cells.size(),
		"cleared": turn["cleared"],
		"board_empty": board_empty,
		"points": points,
		"streak": score.streak,
		"steps": turn["steps"],
		"fantasy_points": turn["points"],
	})
	_emit_score()
	if tray.all(func(id: String) -> bool: return id.is_empty()):
		_refill_tray()
	else:
		tray_changed.emit()
		check_game_over()
	turn_finished.emit()


## Mordisco de un mímico: vacía al azar uno de los huecos de la bandeja que
## tengan pieza. Si no queda ninguno con pieza, no hace nada.
func _bite_tray() -> void:
	var filled: Array[int] = []
	for slot in TRAY_SIZE:
		if not tray[slot].is_empty():
			filled.append(slot)
	if filled.is_empty():
		return
	var slot: int = filled[fantasy.pick_index(filled.size())]
	tray[slot] = ""
	fantasy.tray_runes[slot] = {}
	fantasy._step({"type": "bite", "slot": slot})
