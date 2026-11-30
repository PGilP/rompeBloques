## Elige al azar las piezas de cada tanda.
##
## No todas las piezas tienen la misma probabilidad: cuanto más lleno está el
## tablero, más probables son las piezas pequeñas y menos las grandes. Así el
## juego no es injusto, pero sigue siendo posible perder.
##
## Fórmula del peso de cada pieza (más peso = más probable):
##     peso = peso_del_grupo / orientaciones_del_grupo × factor(tamaño, llenado)
## donde llenado va de 0.0 (tablero vacío) a 1.0 (lleno).
## Dividir entre las orientaciones hace que, por ejemplo, la L de 4 celdas
## (8 orientaciones) no salga el doble que la T (4 orientaciones).
class_name PieceGenerator
extends RefCounted

# --- Constantes para ajustar la dificultad jugando ----------------------

## Peso base de cada grupo de piezas con el tablero vacío.
const GROUP_WEIGHTS: Dictionary = {
	"dot": 0.6,
	"line2": 1.0,
	"line3": 1.0,
	"corner3": 1.0,
	"line4": 1.0,
	"square2": 1.0,
	"l4": 1.0,
	"t": 1.0,
	"sz": 1.0,
	"line5": 1.0,
	"square3": 1.0,
	"rect6": 1.0,
	"l5": 1.0,
}

## Piezas con este número de celdas o menos son "pequeñas".
const SMALL_MAX_CELLS: int = 3
## Piezas con este número de celdas o más son "grandes".
const BIG_MIN_CELLS: int = 5
## Las pequeñas se multiplican por (1 + SMALL_BOOST × llenado).
const SMALL_BOOST: float = 2.0
## Las grandes se multiplican por (1 − BIG_DROP × llenado)...
const BIG_DROP: float = 1.2
## ...pero nunca por menos de esto, para que sigan siendo posibles.
const BIG_MIN_FACTOR: float = 0.15

## Piezas por tanda.
const BATCH_SIZE: int = 3

## Generador de números aleatorios. Los tests pasan uno con semilla fija para
## que los resultados se repitan siempre igual.
var rng: RandomNumberGenerator

## Número de orientaciones (piezas) de cada grupo, calculado del catálogo.
var _group_sizes: Dictionary = {}


func _init(p_rng: RandomNumberGenerator = null) -> void:
	if p_rng != null:
		rng = p_rng
	else:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	for piece in PieceCatalog.all():
		_group_sizes[piece.group] = _group_sizes.get(piece.group, 0) + 1


## Peso de una pieza con el tablero lleno en la proporción "fill" (0.0 a 1.0).
func weight_for(piece: PieceShape, fill: float) -> float:
	var weight: float = GROUP_WEIGHTS[piece.group] / _group_sizes[piece.group]
	var cells: int = piece.cell_count()
	if cells <= SMALL_MAX_CELLS:
		weight *= 1.0 + SMALL_BOOST * fill
	elif cells >= BIG_MIN_CELLS:
		weight *= maxf(BIG_MIN_FACTOR, 1.0 - BIG_DROP * fill)
	return weight


## Elige una pieza al azar según los pesos.
func next_piece(fill: float) -> PieceShape:
	var pieces := PieceCatalog.all()
	var weights := PackedFloat32Array()
	for piece in pieces:
		weights.append(weight_for(piece, fill))
	# rand_weighted devuelve un índice al azar, más probable cuanto más peso.
	return pieces[rng.rand_weighted(weights)]


## Devuelve los ids de una tanda nueva de piezas (se pueden repetir).
func next_batch(fill: float) -> Array[String]:
	var batch: Array[String] = []
	for i in BATCH_SIZE:
		batch.append(next_piece(fill).id)
	return batch
