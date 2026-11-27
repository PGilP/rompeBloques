## Estado de la "lluvia" de bloques del fondo del menú, sin dibujar nada.
##
## Guarda dónde está cada bloque que cae, su tamaño, velocidad, familia de
## color y giro. step() los mueve; el que sale por abajo vuelve a entrar por
## arriba. Es un RefCounted (no un nodo) para poder probarlo en los tests sin
## abrir escenas; BlockRain es quien lo dibuja.
class_name RainField
extends RefCounted

## Número de bloques que caen a la vez. Pocos, para que sea un fondo tranquilo.
const COUNT: int = 12
const MIN_SIZE: float = 40.0
const MAX_SIZE: float = 90.0
## Velocidad de caída en píxeles por segundo.
const MIN_SPEED: float = 30.0
const MAX_SPEED: float = 80.0
## Giro máximo en radianes por segundo (en un sentido u otro).
const MAX_SPIN: float = 0.35

## Un bloque que cae.
class Drop:
	var position: Vector2   # centro del bloque
	var size: float
	var speed: float
	var family: int         # 1..7, como PieceCatalog.Family
	var angle: float
	var spin: float

## Bloques que caen ahora mismo.
var drops: Array[Drop] = []

## Generador de números aleatorios propio: con la misma semilla, la lluvia es
## siempre la misma (los tests lo aprovechan).
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


## seed_value < 0 elige una semilla al azar.
func _init(seed_value: int = -1) -> void:
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value


## Crea los bloques repartidos por toda la altura de "area" (ancho y alto del
## fondo), para que la pantalla no empiece vacía.
func setup(area: Vector2) -> void:
	drops.clear()
	for i in COUNT:
		var drop := Drop.new()
		_randomize(drop, area)
		drop.position.y = rng.randf_range(-MAX_SIZE, area.y)
		drops.append(drop)


## Avanza "delta" segundos. El bloque que sale del todo por abajo reaparece
## por encima del borde superior con posición, tamaño y color nuevos.
func step(delta: float, area: Vector2) -> void:
	for drop in drops:
		drop.position.y += drop.speed * delta
		drop.angle += drop.spin * delta
		if drop.position.y - drop.size > area.y:
			_randomize(drop, area)
			drop.position.y = -drop.size


## Da valores al azar a un bloque (menos la altura, que decide quien llama).
func _randomize(drop: Drop, area: Vector2) -> void:
	drop.size = rng.randf_range(MIN_SIZE, MAX_SIZE)
	drop.position.x = rng.randf_range(0.0, area.x)
	drop.speed = rng.randf_range(MIN_SPEED, MAX_SPEED)
	drop.family = rng.randi_range(1, 7)
	drop.angle = rng.randf_range(-0.4, 0.4)
	drop.spin = rng.randf_range(-MAX_SPIN, MAX_SPIN)
