## Todo lo que añade el modo fantasía a una partida: criaturas, piedra, runas,
## el hueco mágico y el avance de la rampa.
##
## Es una "capa" aparte del tablero: BoardModel sigue guardando solo el color
## de cada celda y no sabe nada de fantasía. Las celdas con criatura o piedra
## tienen en el tablero el color neutro (PieceCatalog.Family.NEUTRAL), así el
## tablero ya las trata como ocupadas, y aquí se guarda QUÉ hay en ellas.
## GameState solo crea esta capa si la partida es de fantasía, de modo que los
## demás modos no cambian.
##
## Es lógica pura (RefCounted): se prueba sin abrir escenas.
class_name FantasyState
extends RefCounted

# --- Tipos (son textos para que el guardado en JSON sea legible) -------------

const GOLEM: String = "golem"
const SLIME: String = "slime"
const CLOCK: String = "clock"
const CHEST: String = "chest"
const CREATURE_TYPES: Array[String] = [GOLEM, SLIME, CLOCK, CHEST]

const BOMB: String = "bomb"
const RAY: String = "ray"
const FROST: String = "frost"
const PURIFY: String = "purify"
const SPELL_TYPES: Array[String] = [BOMB, RAY, FROST, PURIFY]

const GOLD: String = "gold"
const CROSS: String = "cross"
const FIRE: String = "fire"
const TIME: String = "time"
const RUNE_TYPES: Array[String] = [GOLD, CROSS, FIRE, TIME]

# --- Estado ------------------------------------------------------------------

## Criaturas del tablero: celda (Vector2i) -> Dictionary con
##   "type": uno de CREATURE_TYPES
##   "hits": golpes recibidos (el Golem se agrieta con 1)
##   "count": cuenta atrás (solo el Reloj)
##   "mimic": true si el Cofre es un mímico
var creatures: Dictionary = {}

## Piedra del tablero: celda (Vector2i) -> golpes recibidos (0 o 1).
var stones: Dictionary = {}

## Runas del tablero: celda (Vector2i) -> tipo (uno de RUNE_TYPES).
var runes: Dictionary = {}

## Runa de cada hueco de la bandeja: {} si no tiene, o {"cell": Vector2i,
## "type": String}, con la celda relativa a la pieza.
var tray_runes: Array[Dictionary] = [{}, {}, {}]

## Hechizo del hueco mágico ("" si está vacío) y dirección del Rayo.
var spell: String = ""
var ray_vertical: bool = false

## Colocaciones hechas desde el inicio de la partida (piezas y hechizos).
var placements: int = 0

## Colocaciones que quedan de Escarcha (0 = sin Escarcha).
var frost_left: int = 0

## Colocaciones que faltan para la siguiente aparición de criaturas.
var turns_to_spawn: int = 0

## Criaturas seguidas que han aparecido sin ser Cofre (para garantizar uno).
var since_chest: int = 0

## Apariciones hechas desde el nivel 5 (una de cada 3 es doble).
var late_spawns: int = 0

## Colocaciones desde el último crecimiento del Limo.
var slime_timer: int = 0

## Azar propio de la capa. Con la misma semilla toma las mismas decisiones,
## así los tests son repetibles y una partida guardada sigue igual al cargarla.
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


## seed_value < 0 = semilla al azar (partida normal); >= 0 = semilla fija (tests).
func _init(seed_value: int = -1) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()


## Deja la capa como al empezar una partida: sin nada en el tablero ni en el
## hueco mágico. No toca la semilla.
func reset() -> void:
	creatures.clear()
	stones.clear()
	runes.clear()
	tray_runes.assign([{}, {}, {}])
	spell = ""
	ray_vertical = false
	placements = 0
	frost_left = 0
	turns_to_spawn = 0
	since_chest = 0
	late_spawns = 0
	slime_timer = 0


## Pone una criatura en una celda. En el tablero la celda pasa a tener el
## color neutro: así BoardModel la trata como ocupada (no se puede colocar
## encima y cuenta para completar su fila y su columna) sin saber de fantasía.
func add_creature(board: BoardModel, cell: Vector2i, type: String, count: int = 0, mimic: bool = false) -> void:
	board.set_cell(cell.x, cell.y, PieceCatalog.Family.NEUTRAL)
	creatures[cell] = {"type": type, "hits": 0, "count": count, "mimic": mimic}


## Pone piedra en una celda (también con el color neutro en el tablero).
func add_stone(board: BoardModel, cell: Vector2i) -> void:
	board.set_cell(cell.x, cell.y, PieceCatalog.Family.NEUTRAL)
	stones[cell] = 0


## Indica si la celda tiene una criatura.
func has_creature(cell: Vector2i) -> bool:
	return creatures.has(cell)


## Tipo de la criatura de la celda, o "" si no hay.
func creature_type(cell: Vector2i) -> String:
	return creatures[cell]["type"] if creatures.has(cell) else ""


## Elige un número al azar entre 0 y count - 1 con el azar de la capa.
func pick_index(count: int) -> int:
	return rng.randi_range(0, count - 1)


## Devuelve true con probabilidad 1 entre "one_in", con el azar de la capa.
func chance(one_in: int) -> bool:
	return rng.randi_range(1, one_in) == 1


# --- Guardado ----------------------------------------------------------------

## Convierte la capa en datos simples (números, textos y listas) que se pueden
## escribir como JSON. Las celdas van como "x" e "y" porque JSON no sabe
## guardar un Vector2i. La semilla y el estado del azar van como texto: son
## enteros de 64 bits y JSON los guardaría como decimales, perdiendo precisión.
func to_dict() -> Dictionary:
	var creature_list: Array = []
	for cell in creatures:
		var c: Dictionary = creatures[cell]
		creature_list.append({"x": cell.x, "y": cell.y, "type": c["type"], "hits": c["hits"],
			"count": c["count"], "mimic": c["mimic"]})
	var stone_list: Array = []
	for cell in stones:
		stone_list.append({"x": cell.x, "y": cell.y, "hits": stones[cell]})
	var rune_list: Array = []
	for cell in runes:
		rune_list.append({"x": cell.x, "y": cell.y, "type": runes[cell]})
	var tray_list: Array = []
	for slot_rune in tray_runes:
		if slot_rune.is_empty():
			tray_list.append({})
		else:
			tray_list.append({"x": slot_rune["cell"].x, "y": slot_rune["cell"].y, "type": slot_rune["type"]})
	return {
		"creatures": creature_list,
		"stones": stone_list,
		"runes": rune_list,
		"tray_runes": tray_list,
		"spell": spell,
		"ray_vertical": ray_vertical,
		"placements": placements,
		"frost_left": frost_left,
		"turns_to_spawn": turns_to_spawn,
		"since_chest": since_chest,
		"late_spawns": late_spawns,
		"slime_timer": slime_timer,
		"seed": str(rng.seed),
		"rng_state": str(rng.state),
	}


## Crea una capa a partir de datos guardados. Devuelve null si algo no es
## válido (y entonces no se aplica nada). Comprueba tipos, rangos y que no
## haya dos cosas en la misma celda; GameState comprueba el resto (que esas
## celdas estén ocupadas en el tablero y que las runas de la bandeja caigan
## dentro de su pieza).
static func from_dict(data: Variant) -> FantasyState:
	if typeof(data) != TYPE_DICTIONARY:
		return null
	var result := FantasyState.new(0)
	var used: Dictionary = {}   # celdas con criatura o piedra (no pueden repetirse)

	var raw_creatures: Variant = data.get("creatures")
	if typeof(raw_creatures) != TYPE_ARRAY:
		return null
	for raw in raw_creatures:
		var cell: Variant = _parse_cell(raw)
		if cell == null or used.has(cell) or typeof(raw.get("type")) != TYPE_STRING \
				or not raw["type"] in CREATURE_TYPES or typeof(raw.get("mimic")) != TYPE_BOOL:
			return null
		var hits: int = ScoreModel.parse_count(raw.get("hits"))
		var count: int = ScoreModel.parse_count(raw.get("count"))
		if hits < 0 or hits > 1 or count < 0:
			return null
		used[cell] = true
		result.creatures[cell] = {"type": raw["type"], "hits": hits, "count": count, "mimic": raw["mimic"]}

	var raw_stones: Variant = data.get("stones")
	if typeof(raw_stones) != TYPE_ARRAY:
		return null
	for raw in raw_stones:
		var cell: Variant = _parse_cell(raw)
		var hits: int = ScoreModel.parse_count(raw.get("hits")) if cell != null else -1
		if cell == null or used.has(cell) or hits < 0 or hits > 1:
			return null
		used[cell] = true
		result.stones[cell] = hits

	var raw_runes: Variant = data.get("runes")
	if typeof(raw_runes) != TYPE_ARRAY:
		return null
	for raw in raw_runes:
		var cell: Variant = _parse_cell(raw)
		if cell == null or result.runes.has(cell) or typeof(raw.get("type")) != TYPE_STRING \
				or not raw["type"] in RUNE_TYPES:
			return null
		result.runes[cell] = raw["type"]

	var raw_tray: Variant = data.get("tray_runes")
	if typeof(raw_tray) != TYPE_ARRAY or raw_tray.size() != GameState.TRAY_SIZE:
		return null
	for i in GameState.TRAY_SIZE:
		var raw: Variant = raw_tray[i]
		if typeof(raw) != TYPE_DICTIONARY:
			return null
		if raw.is_empty():
			result.tray_runes[i] = {}
			continue
		var cell: Variant = _parse_cell(raw)
		if cell == null or typeof(raw.get("type")) != TYPE_STRING or not raw["type"] in RUNE_TYPES:
			return null
		result.tray_runes[i] = {"cell": cell, "type": raw["type"]}

	var raw_spell: Variant = data.get("spell")
	if typeof(raw_spell) != TYPE_STRING or (raw_spell != "" and not raw_spell in SPELL_TYPES):
		return null
	if typeof(data.get("ray_vertical")) != TYPE_BOOL:
		return null
	result.spell = raw_spell
	result.ray_vertical = data["ray_vertical"]

	for key in ["placements", "frost_left", "turns_to_spawn", "since_chest", "late_spawns", "slime_timer"]:
		var value: int = ScoreModel.parse_count(data.get(key))
		if value < 0:
			return null
		result.set(key, value)

	for key in ["seed", "rng_state"]:
		var raw: Variant = data.get(key)
		if typeof(raw) != TYPE_STRING or not raw.is_valid_int():
			return null
	result.rng.seed = data["seed"].to_int()
	result.rng.state = data["rng_state"].to_int()
	return result


## Lee una celda {"x": .., "y": ..} dentro del tablero, o null si no es válida.
static func _parse_cell(raw: Variant) -> Variant:
	if typeof(raw) != TYPE_DICTIONARY:
		return null
	var x: int = ScoreModel.parse_count(raw.get("x"))
	var y: int = ScoreModel.parse_count(raw.get("y"))
	if x < 0 or y < 0 or x >= BoardModel.SIZE or y >= BoardModel.SIZE:
		return null
	return Vector2i(x, y)


# --- Resolución de una jugada ------------------------------------------------
# Una jugada puede eliminar celdas por varias vías (líneas completas, hechizos
# y runas). Todas pasan por una COLA: se sacan celdas de una en una y cada
# celda se procesa como mucho una vez por jugada, así que una cadena de runas
# siempre termina y una criatura nunca recibe dos golpes en la misma jugada.
#
# Mientras se resuelve, se anota una lista de "pasos" en el orden en que
# ocurren, para que las vistas lo animen paso a paso. La lógica no espera a las
# animaciones: cuando las vistas reciben los pasos, el estado ya está al día.

## Golpes que aguantan el Golem y la piedra.
const GOLEM_HITS: int = 2
const STONE_HITS: int = 2

## Puntos de fantasía (se suman sin multiplicador de racha ni de Oro).
const POINTS_GOLEM_CRACK: int = 50
const POINTS_GOLEM_BREAK: int = 150
const POINTS_SLIME: int = 20
const POINTS_CLOCK: int = 100
const POINTS_CLOCK_TURN: int = 20
const POINTS_CHEST: int = 50
const POINTS_STONE_HIT: int = 10
const POINTS_SPARE_SPELL: int = 100

## De dónde viene la eliminación de una celda. Para la runa Cruz importa: si
## su celda cayó por una fila, elimina la columna, y al revés.
const BY_ROW: String = "row"
const BY_COL: String = "col"
const BY_BOTH: String = "both"     # en el cruce de una fila y una columna completas
const BY_EFFECT: String = "effect" # por un hechizo o por otra runa

## Datos de la jugada en curso (ver begin_turn).
var _turn: Dictionary = {}

## Oleada de la celda que se está resolviendo (ver resolve).
var _wave: int = 0


## Empieza a resolver una jugada nueva. Devuelve el diccionario donde se van
## apuntando los resultados:
##   steps:     lista de pasos en orden, para las animaciones
##   cleared:   celdas vaciadas, [{"cell", "family"}], para la animación de siempre
##   points:    puntos de fantasía ganados
##   multiplier: multiplicador de los puntos de líneas (runas de Oro)
##   spells:    hechizos ganados al abrir Cofres
##   bites:     mordiscos de mímicos a la bandeja
func begin_turn() -> Dictionary:
	_turn = {
		"processed": {},
		"steps": [],
		"cleared": [],
		"points": 0,
		"multiplier": 1,
		"spells": [],
		"bites": 0,
		"waves": 0,   # oleadas de eliminación que ha habido (ver resolve)
	}
	_wave = 0
	return _turn


## Elimina (o golpea) las celdas indicadas y todo lo que provoquen sus runas.
## entries: lista de {"cell": Vector2i, "by": BY_ROW / BY_COL / BY_BOTH / BY_EFFECT}.
##
## Cada paso apuntado lleva su "oleada" ("wave"): 0 para las celdas de
## partida, y lo que provoca una runa va en la oleada siguiente a la suya.
## Así las vistas animan la cadena en orden aunque la cola mezcle celdas.
func resolve(board: BoardModel, entries: Array) -> void:
	var queue: Array = entries.duplicate()
	while not queue.is_empty():
		var entry: Dictionary = queue.pop_front()
		var cell: Vector2i = entry["cell"]
		if _turn["processed"].has(cell) or board.get_cell(cell.x, cell.y) == BoardModel.EMPTY:
			continue
		_turn["processed"][cell] = true
		_wave = entry.get("wave", 0)
		_turn["waves"] = maxi(_turn["waves"], _wave + 1)
		if not _hit(board, cell):
			continue   # la celda aguanta el golpe y sigue ocupada
		var family: int = board.get_cell(cell.x, cell.y)
		_turn["cleared"].append({"cell": cell, "family": family})
		_step({"type": "clear", "cell": cell, "family": family})
		board.set_cell(cell.x, cell.y, BoardModel.EMPTY)
		if runes.has(cell):
			for more in _activate_rune(board, cell, entry["by"]):
				more["wave"] = _wave + 1
				queue.append(more)


## Golpea una celda ocupada. Devuelve true si se vacía y false si aguanta.
func _hit(board: BoardModel, cell: Vector2i) -> bool:
	if stones.has(cell):
		stones[cell] += 1
		_turn["points"] += POINTS_STONE_HIT
		if stones[cell] < STONE_HITS:
			_step({"type": "hit", "cell": cell, "what": "stone", "points": POINTS_STONE_HIT})
			return false
		stones.erase(cell)
		_step({"type": "defeat", "cell": cell, "what": "stone", "points": POINTS_STONE_HIT})
		return true
	if not creatures.has(cell):
		return true   # bloque normal: se vacía sin más
	var creature: Dictionary = creatures[cell]
	var type: String = creature["type"]
	var points: int = 0
	match type:
		GOLEM:
			creature["hits"] += 1
			if creature["hits"] < GOLEM_HITS:
				_turn["points"] += POINTS_GOLEM_CRACK
				_step({"type": "hit", "cell": cell, "what": GOLEM, "points": POINTS_GOLEM_CRACK})
				return false
			points = POINTS_GOLEM_BREAK
		SLIME:
			points = POINTS_SLIME
		CLOCK:
			points = POINTS_CLOCK + POINTS_CLOCK_TURN * creature["count"]
		CHEST:
			if creature["mimic"]:
				_turn["bites"] += 1
			else:
				points = POINTS_CHEST
				_turn["spells"].append(SPELL_TYPES[pick_index(SPELL_TYPES.size())])
	creatures.erase(cell)
	_turn["points"] += points
	_step({"type": "defeat", "cell": cell, "what": type, "points": points,
		"mimic": type == CHEST and creature["mimic"]})
	return true


## Activa la runa de una celda que se acaba de vaciar y devuelve las celdas
## que elimina a su vez (para añadirlas a la cola).
func _activate_rune(board: BoardModel, cell: Vector2i, by: String) -> Array:
	var type: String = runes[cell]
	runes.erase(cell)
	_step({"type": "rune", "cell": cell, "rune": type})
	var more: Array = []
	match type:
		GOLD:
			_turn["multiplier"] *= 2
		CROSS:
			# La línea perpendicular a la que la eliminó; si vino de un hechizo
			# o de otra runa, su fila y su columna. En un cruce de fila y
			# columna completas no queda ninguna línea más que eliminar.
			if by == BY_ROW or by == BY_EFFECT:
				for y in BoardModel.SIZE:
					more.append({"cell": Vector2i(cell.x, y), "by": BY_EFFECT})
			if by == BY_COL or by == BY_EFFECT:
				for x in BoardModel.SIZE:
					more.append({"cell": Vector2i(x, cell.y), "by": BY_EFFECT})
		FIRE:
			for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next: Vector2i = cell + step
				if board.is_inside(next.x, next.y):
					more.append({"cell": next, "by": BY_EFFECT})
		TIME:
			for other in creatures:
				if creatures[other]["type"] == CLOCK:
					creatures[other]["count"] += 2
	return more


## Probabilidad (1 entre N) de que una pieza nueva lleve una runa.
const RUNE_ONE_IN: int = 6


## Decide si una pieza nueva de la bandeja lleva runa. Devuelve {} si no, o
## {"cell": celda de la pieza, "type": tipo}. Los tipos son igual de
## probables, salvo Tiempo, que solo sale si hay algún Reloj en el tablero.
func roll_rune(piece: PieceShape) -> Dictionary:
	if not chance(RUNE_ONE_IN):
		return {}
	var types: Array[String] = [GOLD, CROSS, FIRE]
	for cell in creatures:
		if creatures[cell]["type"] == CLOCK:
			types.append(TIME)
			break
	return {"cell": piece.cells[pick_index(piece.cells.size())], "type": types[pick_index(types.size())]}


## Apunta un paso para las animaciones.
func _step(step: Dictionary) -> void:
	if _turn.is_empty():
		return   # fuera de una jugada (por ejemplo, en un test) no hay pasos que apuntar
	if not step.has("wave"):
		step["wave"] = _wave
	_turn["steps"].append(step)


## Aparición: elige una celda vacía al azar y pone en ella una criatura. No hace
## nada si no queda ninguna celda vacía. Devuelve la celda, o null.
func spawn_creature(board: BoardModel, type: String, count: int = 0, mimic: bool = false) -> Variant:
	var empty: Array[Vector2i] = []
	for y in BoardModel.SIZE:
		for x in BoardModel.SIZE:
			if board.get_cell(x, y) == BoardModel.EMPTY:
				empty.append(Vector2i(x, y))
	if empty.is_empty():
		return null
	var cell: Vector2i = empty[pick_index(empty.size())]
	add_creature(board, cell, type, count, mimic)
	_step({"type": "spawn", "cell": cell, "what": type, "mimic": mimic})
	return cell


# --- Final de la jugada: criaturas y rampa -----------------------------------
# Todos los números de la rampa son constantes con nombre para poder
# ajustarlos al probar en el móvil sin tocar nada más.

## Colocaciones que dura cada nivel de amenaza.
const PLACEMENTS_PER_LEVEL: int = 15
## Cada cuántas colocaciones aparece una criatura en los niveles 1, 2, 3 y 4+.
const SPAWN_EVERY: Array[int] = [6, 5, 4, 3]
## Desde este nivel, una de cada DOUBLE_SPAWN_EVERY apariciones trae 2 criaturas.
const DOUBLE_SPAWN_LEVEL: int = 5
const DOUBLE_SPAWN_EVERY: int = 3
## Nivel desde el que puede salir el Limo, y desde el que puede salir el Reloj.
const SLIME_LEVEL: int = 2
const CLOCK_LEVEL: int = 3
## Como mucho, MAX_WITHOUT_CHEST criaturas seguidas sin un Cofre.
const MAX_WITHOUT_CHEST: int = 3
## Uno de cada MIMIC_ONE_IN Cofres es un mímico (de media).
const MIMIC_ONE_IN: int = 5
## Colocaciones que dura la Escarcha después de la jugada en que se usa.
const FROST_TURNS: int = 3
## Cuenta atrás con la que aparece un Reloj (y desde el nivel DOUBLE_SPAWN_LEVEL).
const CLOCK_START: int = 5
const CLOCK_START_LATE: int = 4


## Nivel de amenaza actual: empieza en 1 y sube cada PLACEMENTS_PER_LEVEL.
func level() -> int:
	return 1 + placements / PLACEMENTS_PER_LEVEL


## Cada cuántas colocaciones aparece una criatura en el nivel actual.
func spawn_every() -> int:
	return SPAWN_EVERY[mini(level(), SPAWN_EVERY.size()) - 1]


## Tipos de criatura que pueden aparecer en el nivel actual.
func allowed_creatures() -> Array[String]:
	var allowed: Array[String] = [GOLEM, CHEST]
	if level() >= SLIME_LEVEL:
		allowed.append(SLIME)
	if level() >= CLOCK_LEVEL:
		allowed.append(CLOCK)
	return allowed


## Cuenta la colocación y hace el turno de las criaturas y la aparición de
## criaturas nuevas, en ese orden. Se llama después de resolver las
## eliminaciones y de puntuar. Girar una pieza no es una colocación y no llega
## aquí, así que no hace avanzar la rampa.
func end_turn(board: BoardModel) -> void:
	placements += 1
	# Con Escarcha, las criaturas no hacen nada y no aparecen nuevas.
	if frost_left > 0:
		frost_left -= 1
		_step({"type": "frozen", "left": frost_left})
		return
	_creatures_turn(board)
	_spawn_turn(board)


## Aparición: cuenta las colocaciones y, cuando toca, saca una criatura (o dos)
## en celdas vacías al azar.
func _spawn_turn(board: BoardModel) -> void:
	if turns_to_spawn <= 0:
		turns_to_spawn = spawn_every()
	turns_to_spawn -= 1
	if turns_to_spawn > 0:
		return
	var count: int = 1
	if level() >= DOUBLE_SPAWN_LEVEL:
		late_spawns += 1
		if late_spawns % DOUBLE_SPAWN_EVERY == 0:
			count = 2
	for i in count:
		_spawn_one(board)
	turns_to_spawn = spawn_every()


## Elige el tipo de la siguiente criatura (con el Cofre garantizado) y la saca.
func _spawn_one(board: BoardModel) -> void:
	var type: String
	if since_chest >= MAX_WITHOUT_CHEST:
		type = CHEST
	else:
		var allowed := allowed_creatures()
		type = allowed[pick_index(allowed.size())]
	var count: int = 0
	if type == CLOCK:
		count = CLOCK_START_LATE if level() >= DOUBLE_SPAWN_LEVEL else CLOCK_START
	var mimic: bool = type == CHEST and chance(MIMIC_ONE_IN)
	if spawn_creature(board, type, count, mimic) == null:
		return   # tablero lleno: no aparece y no cuenta para el Cofre garantizado
	since_chest = 0 if type == CHEST else since_chest + 1


# --- Turno de las criaturas ---------------------------------------------------

## Cada cuántas colocaciones crece cada mancha de Limo.
const SLIME_GROW_EVERY: int = 3


## Lo que hacen las criaturas tras cada colocación: el Limo crece y los
## Relojes bajan su cuenta (y petrifican su fila si llegan a 0).
func _creatures_turn(board: BoardModel) -> void:
	slime_timer += 1
	if slime_timer >= SLIME_GROW_EVERY:
		slime_timer = 0
		_grow_slime(board)
	_tick_clocks(board)


## Manchas de Limo: grupos de celdas de limo pegadas por un lado. Devuelve una
## lista de manchas, cada una una lista de celdas.
func slime_patches() -> Array:
	var patches: Array = []
	var seen: Dictionary = {}
	for start in creatures:
		if creatures[start]["type"] != SLIME or seen.has(start):
			continue
		# Recorrido en anchura desde esta celda por las celdas de limo vecinas.
		var patch: Array[Vector2i] = []
		var pending: Array[Vector2i] = [start]
		seen[start] = true
		while not pending.is_empty():
			var cell: Vector2i = pending.pop_back()
			patch.append(cell)
			for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next: Vector2i = cell + step
				if not seen.has(next) and creature_type(next) == SLIME:
					seen[next] = true
					pending.append(next)
		patches.append(patch)
	return patches


## Cada mancha gana una celda vacía vecina, elegida al azar. Una mancha sin
## huecos alrededor no crece. Las manchas se calculan antes de crecer, así
## que cada una crece una sola celda aunque al crecer se junte con otra.
func _grow_slime(board: BoardModel) -> void:
	for patch in slime_patches():
		var options: Array[Vector2i] = []
		for cell in patch:
			for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next: Vector2i = cell + step
				if board.is_inside(next.x, next.y) and board.get_cell(next.x, next.y) == BoardModel.EMPTY \
						and not next in options:
					options.append(next)
		if options.is_empty():
			continue
		var grown: Vector2i = options[pick_index(options.size())]
		add_creature(board, grown, SLIME)
		_step({"type": "grow", "cell": grown})


## Los Relojes bajan 1 su cuenta. Los que llegan a 0 petrifican su fila.
func _tick_clocks(board: BoardModel) -> void:
	for cell in creatures.keys():
		if not creatures.has(cell) or creatures[cell]["type"] != CLOCK:
			continue   # (un Reloj anterior pudo petrificar esta celda)
		creatures[cell]["count"] -= 1
		_step({"type": "tick", "cell": cell, "count": creatures[cell]["count"]})
		if creatures[cell]["count"] <= 0:
			_petrify_row(board, cell.y)


## Todas las celdas ocupadas de la fila "y" se vuelven piedra (las criaturas
## que hubiera, incluido el Reloj, desaparecen). Las vacías siguen vacías. La
## piedra que ya hubiera se queda como está (aunque esté agrietada). Si una
## celda tenía runa, la runa se queda: se activará al romper la piedra.
func _petrify_row(board: BoardModel, y: int) -> void:
	var petrified: Array[Vector2i] = []
	for x in BoardModel.SIZE:
		var cell := Vector2i(x, y)
		if board.get_cell(x, y) == BoardModel.EMPTY or stones.has(cell):
			continue
		creatures.erase(cell)
		add_stone(board, cell)
		petrified.append(cell)
	_step({"type": "petrify", "row": y, "cells": petrified})
