## Dibuja la cuadrícula de juego de 8x8.
##
## Es un nodo Control: un elemento de interfaz con posición y tamaño que los
## contenedores (VBoxContainer, AspectRatioContainer...) colocan automáticamente.
## En lugar de usar imágenes, dibujamos con código en _draw(). Así no hacen
## falta assets. Cada estilo artístico dibuja las celdas a su manera
## (ver BlockPainter).
class_name BoardView
extends Control

## Número de filas y columnas del tablero.
const GRID_SIZE: int = 8

## Separación entre celdas, en proporción al tamaño de una celda (0.08 = 8 %).
const GAP_RATIO: float = 0.08

## Opacidad de la sombra de previsualización.
const PREVIEW_ALPHA: float = 0.35
## Opacidad del velo (en el color de acento del estilo) sobre las filas y
## columnas que se completarían.
const HIGHLIGHT_ALPHA: float = 0.32

## Modelo del tablero que se dibuja. Lo asigna el controlador de la partida.
var board: BoardModel:
	set(value):
		board = value
		queue_redraw()

## Capa del modo fantasía (criaturas, piedra y runas), o null si la partida no
## es de fantasía. La asigna el controlador de la partida.
var fantasy: FantasyState:
	set(value):
		fantasy = value
		queue_redraw()

## Sombra de previsualización: celdas que ocuparía la pieza arrastrada,
## su familia de color y las filas/columnas que completaría.
var preview_cells: Array[Vector2i] = []
var preview_family: int = 0
var preview_rows: Array[int] = []
var preview_cols: Array[int] = []

## Zona a la que afectaría el hechizo que se arrastra (modo fantasía).
var spell_preview_cells: Array[Vector2i] = []

## Duración y amplitud (en fracción de celda) del temblor de una celda golpeada.
const SHAKE_TIME: float = 0.25
const SHAKE_AMOUNT: float = 0.08

## Celdas que están temblando (celda -> segundos que les quedan).
var _shaking: Dictionary = {}


## Hace temblar un momento una celda (un Golem o piedra que recibe un golpe).
func shake(cell: Vector2i) -> void:
	_shaking[cell] = SHAKE_TIME
	set_process(true)


## Indica si una celda está temblando ahora.
func is_shaking(cell: Vector2i) -> bool:
	return _shaking.has(cell)


func _process(delta: float) -> void:
	for cell in _shaking.keys():
		_shaking[cell] -= delta
		if _shaking[cell] <= 0.0:
			_shaking.erase(cell)
	if _shaking.is_empty():
		set_process(false)   # nada que animar: deja de llamar a _process
	queue_redraw()


## Rectángulo de una celda con el temblor aplicado (si está temblando).
func _drawn_rect(x: int, y: int) -> Rect2:
	var rect := cell_rect(x, y)
	var cell := Vector2i(x, y)
	if _shaking.has(cell):
		# Un vaivén a izquierda y derecha que se va apagando.
		var t: float = _shaking[cell] / SHAKE_TIME
		rect.position.x += sin(t * TAU * 3.0) * t * SHAKE_AMOUNT * cell_size()
	return rect


func _ready() -> void:
	# La señal "resized" se emite cada vez que el contenedor cambia nuestro
	# tamaño (por ejemplo al girar o redimensionar la ventana). Conectarla a
	# queue_redraw() hace que Godot vuelva a llamar a _draw() con el tamaño nuevo.
	resized.connect(queue_redraw)
	# Al cambiar el estilo (señal de StyleManager) se vuelve a pintar todo.
	StyleManager.style_changed.connect(queue_redraw.unbind(1))
	# _process solo hace falta mientras alguna celda tiembla (ver shake).
	set_process(false)


## Lado de una celda en píxeles, incluido su hueco de separación.
func cell_size() -> float:
	# El tablero es cuadrado, así que basta con el ancho.
	return size.x / GRID_SIZE


## Rectángulo (posición y tamaño) donde se dibuja la celda de la columna x y la fila y.
## La fila 0 es la de arriba y la columna 0 la de la izquierda.
func cell_rect(x: int, y: int) -> Rect2:
	var step: float = cell_size()
	var gap: float = step * GAP_RATIO
	# Dejamos medio hueco a cada lado para que todas las celdas queden centradas.
	return Rect2(
		Vector2(x * step + gap / 2.0, y * step + gap / 2.0),
		Vector2(step - gap, step - gap)
	)


## Godot llama a esta función cuando hay que pintar el nodo.
## Todas las coordenadas son relativas a la esquina superior izquierda del nodo.
func _draw() -> void:
	# El estilo actual decide cómo se dibuja todo: esta vista no sabe cuál es.
	var style: ArtStyle = StyleManager.current

	# Base del tablero (marco, esquinas...) según el estilo.
	BlockPainter.draw_board(self, Rect2(Vector2.ZERO, size), style, cell_size() * 0.15)

	# Las 64 celdas, en dos pasadas: primero las vacías y después los bloques.
	# Así el halo de un bloque (el brillo del Neón) queda por encima de las
	# celdas vacías de al lado, en vez de quedar tapado por las que se pintan
	# después que él.
	for y in GRID_SIZE:
		for x in GRID_SIZE:
			if board == null or board.get_cell(x, y) == BoardModel.EMPTY:
				BlockPainter.draw_empty_cell(self, cell_rect(x, y), style)
	for y in GRID_SIZE:
		for x in GRID_SIZE:
			var family: int = board.get_cell(x, y) if board != null else BoardModel.EMPTY
			var cell := Vector2i(x, y)
			if family == BoardModel.EMPTY:
				continue
			elif fantasy != null and fantasy.has_creature(cell):
				FantasyPainter.draw_creature(self, _drawn_rect(x, y), fantasy.creatures[cell], style)
			elif fantasy != null and fantasy.stones.has(cell):
				FantasyPainter.draw_stone(self, _drawn_rect(x, y), fantasy.stones[cell], style)
			else:
				BlockPainter.draw_family_block(self, cell_rect(x, y), family, style)
			# Las runas van encima del bloque (normal o de piedra).
			if fantasy != null and fantasy.runes.has(cell) and family != BoardModel.EMPTY:
				FantasyPainter.draw_rune(self, cell_rect(x, y), fantasy.runes[cell], style)

	# Sombra de la pieza que se está arrastrando.
	for cell in preview_cells:
		BlockPainter.draw_family_block(self, cell_rect(cell.x, cell.y), preview_family, style, PREVIEW_ALPHA)

	# Velo sobre las filas y columnas que se completarían al soltar.
	var veil: Color = style.accent_color
	veil.a = HIGHLIGHT_ALPHA
	for y in preview_rows:
		for x in GRID_SIZE:
			draw_rect(cell_rect(x, y), veil)
	for x in preview_cols:
		for y in GRID_SIZE:
			if not y in preview_rows:   # el cruce no se pinta dos veces
				draw_rect(cell_rect(x, y), veil)
	# El mismo velo sobre la zona del hechizo que se arrastra.
	for cell in spell_preview_cells:
		draw_rect(cell_rect(cell.x, cell.y), veil)


## Muestra la sombra de "piece" con su esquina en "origin" y resalta las
## filas y columnas indicadas.
func set_preview(piece: PieceShape, origin: Vector2i, rows: Array[int], cols: Array[int]) -> void:
	preview_cells.clear()
	for cell in piece.cells:
		preview_cells.append(origin + cell)
	preview_family = piece.family
	preview_rows = rows
	preview_cols = cols
	queue_redraw()


## Resalta las celdas a las que afectaría el hechizo que se arrastra.
func set_spell_preview(cells: Array[Vector2i]) -> void:
	spell_preview_cells = cells
	queue_redraw()


## Quita la sombra y el resaltado (también el de los hechizos).
func clear_preview() -> void:
	preview_cells.clear()
	preview_rows = []
	preview_cols = []
	spell_preview_cells = []
	queue_redraw()


## Celda del tablero más cercana a un punto de la pantalla.
##
## Recibe la posición (en coordenadas globales) de la esquina superior
## izquierda de una pieza y devuelve en qué celda caería esa esquina.
## Redondea en lugar de truncar: si la pieza está medio desplazada, va a la
## celda más cercana. Puede devolver celdas fuera del tablero (negativas o
## mayores que 7); la lógica ya rechaza esas posiciones.
func cell_origin_for(global_top_left: Vector2) -> Vector2i:
	var local: Vector2 = global_top_left - global_position
	return Vector2i((local / cell_size()).round())
