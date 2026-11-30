## Puntuación de la partida: puntos, racha (combo) y récord.
##
## Lógica pura: no sabe nada del tablero ni de las piezas. GameState le
## cuenta qué ha pasado en cada colocación (cuántas celdas se han colocado,
## cuántas se han eliminado...) y este modelo calcula los puntos.
class_name ScoreModel
extends RefCounted

# --- Constantes para ajustar la puntuación jugando ----------------------

## Puntos por cada celda de la pieza colocada.
const POINTS_PER_PLACED_CELL: int = 1
## Puntos por cada celda eliminada (se multiplica por líneas y racha).
const POINTS_PER_CLEARED_CELL: int = 10
## Premio por dejar el tablero vacío (sin multiplicador).
const EMPTY_BOARD_BONUS: int = 500
## Colocaciones seguidas sin eliminar líneas que rompen la racha.
const MISSES_TO_BREAK_STREAK: int = 3
## Valor máximo aceptado al leer datos guardados (un tope de cordura).
const MAX_SAVED_VALUE: int = 1_000_000_000

## Puntuación de la partida actual.
var score: int = 0
## Puntuación más alta alcanzada (se conserva entre partidas).
var best: int = 0
## Racha actual: colocaciones con líneas sin 3 fallos seguidos entre medias.
var streak: int = 0
## Colocaciones seguidas sin eliminar líneas.
var misses: int = 0
## Récord que había al empezar la partida (para saber si se ha superado).
var best_at_start: int = 0


## Empieza una partida: puntuación y racha a 0. El récord se conserva.
func new_game() -> void:
	score = 0
	streak = 0
	misses = 0
	best_at_start = best


## Apunta una colocación y devuelve los puntos ganados.
##   cells_placed:  celdas de la pieza colocada.
##   cells_cleared: celdas eliminadas (una celda en un cruce cuenta una vez).
##   lines_cleared: filas + columnas eliminadas a la vez.
##   board_empty:   si el tablero ha quedado vacío tras eliminar líneas.
## Solo para el modo fantasía (los demás modos usan los valores por defecto):
##   line_multiplier: multiplica los puntos de líneas (runas de Oro).
##   extra_points:    puntos de criaturas, Cofres... sin ningún multiplicador.
##   is_spell:        la jugada es un hechizo; si no elimina líneas, no
##                    cuenta como fallo para la racha.
func register_placement(cells_placed: int, cells_cleared: int, lines_cleared: int, board_empty: bool,
		line_multiplier: int = 1, extra_points: int = 0, is_spell: bool = false) -> int:
	var points: int = cells_placed * POINTS_PER_PLACED_CELL + extra_points

	if lines_cleared > 0:
		# La racha sube antes de calcular: la primera línea multiplica por 1,
		# la segunda colocación seguida con líneas por 2, etc.
		streak += 1
		misses = 0
		points += POINTS_PER_CLEARED_CELL * cells_cleared * lines_cleared * streak * line_multiplier
		if board_empty:
			points += EMPTY_BOARD_BONUS
	elif not is_spell:
		misses += 1
		if misses >= MISSES_TO_BREAK_STREAK:
			streak = 0

	score += points
	best = maxi(best, score)
	return points


## Indica si la partida actual ha superado el récord que había al empezar.
func is_new_best() -> bool:
	return score > best_at_start


# --- Guardado ---------------------------------------------------------------
# El récord (best) NO se guarda aquí: pertenece al perfil del jugador y lo
# gestiona SaveService. Aquí solo va lo que cambia durante una partida.

## Convierte el valor leído de un JSON en un entero >= 0, o devuelve -1 si no
## vale. JSON no distingue entre enteros y decimales: al leerlo, un 5 llega como
## 5.0 (float), así que aceptamos decimales sin parte fraccionaria. El tope evita
## números absurdos (un archivo manipulado) que desbordarían al convertirlos.
static func parse_count(value: Variant) -> int:
	if typeof(value) == TYPE_INT:
		return value if value >= 0 and value <= MAX_SAVED_VALUE else -1
	if typeof(value) == TYPE_FLOAT:
		if value >= 0.0 and value <= float(MAX_SAVED_VALUE) and value == floorf(value):
			return int(value)
	return -1


## Datos de la partida en curso, listos para escribir como JSON.
func to_dict() -> Dictionary:
	return {
		"score": score,
		"streak": streak,
		"misses": misses,
		"best_at_start": best_at_start,
	}


## Restaura los datos de un diccionario. Primero comprueba TODO y solo si es
## válido lo aplica: si devuelve false, el modelo queda exactamente como estaba.
## "best_at_start" es opcional (si falta se usa el récord actual).
func from_dict(data: Dictionary) -> bool:
	var new_score: int = parse_count(data.get("score"))
	var new_streak: int = parse_count(data.get("streak"))
	var new_misses: int = parse_count(data.get("misses"))
	var new_best_at_start: int = best
	if data.has("best_at_start"):
		new_best_at_start = parse_count(data["best_at_start"])
	if new_score < 0 or new_streak < 0 or new_misses < 0 or new_best_at_start < 0:
		return false
	score = new_score
	streak = new_streak
	misses = new_misses
	best_at_start = new_best_at_start
	# El récord nunca puede ser menor que la puntuación de la partida.
	best = maxi(best, score)
	return true
