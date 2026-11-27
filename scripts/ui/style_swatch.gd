## Una casilla del selector de estilo del menú.
##
## Si el estilo está desbloqueado, muestra una muestra de su aspecto (fondo,
## tablero y unos bloques dibujados con su propio pintor) y su nombre. Si
## está bloqueado, muestra un candado y no revela nada de cómo es.
## Al tocarla emite "chosen" con el id del estilo; es el menú quien decide
## si la selección es válida.
class_name StyleSwatch
extends Control

## Se ha tocado esta casilla (aunque esté bloqueada).
signal chosen(style_id: String)

## Estilo que representa. Lo asigna el menú antes de añadirla al árbol.
var style: ArtStyle

## Alto reservado para el nombre, debajo de la muestra.
const NAME_HEIGHT: float = 44.0
## Duración de un latido del brillo de la casilla seleccionada, en segundos.
const GLOW_PERIOD: float = 1.0

## Tiempo que lleva latiendo el brillo (solo avanza en la casilla seleccionada).
var _glow_time: float = 0.0

## Control hijo donde se dibuja la muestra. Es un nodo aparte para poder
## recortar (clip_contents) las decoraciones del fondo y el halo del Neón sin
## que invadan la zona del nombre.
var _preview: Control


func _ready() -> void:
	custom_minimum_size = Vector2(190, 190)
	# STOP: esta casilla recibe los clics y no los deja pasar al fondo.
	mouse_filter = Control.MOUSE_FILTER_STOP

	_preview = Control.new()
	_preview.clip_contents = true
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE   # el clic lo recibe la casilla
	_preview.draw.connect(_draw_preview)
	add_child(_preview)
	resized.connect(_layout_preview)
	_layout_preview()

	# La casilla seleccionada y el aspecto cambian si cambia el estilo actual.
	StyleManager.style_changed.connect(refresh.unbind(1))
	refresh()


func is_locked() -> bool:
	return not StyleManager.is_unlocked(style.id)


func is_selected() -> bool:
	return StyleManager.selected_start == style


## Godot llama a _gui_input cuando un clic o toque cae sobre este Control.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		chosen.emit(style.id)
		accept_event()


## Repinta la casilla entera (nombre y muestra) y enciende o apaga el
## latido: solo la casilla seleccionada procesa frames (_process), así las
## demás no gastan nada.
func refresh() -> void:
	set_process(is_selected())
	queue_redraw()
	_preview.queue_redraw()


## true si el brillo de esta casilla está latiendo (los tests lo comprueban).
func glow_active() -> bool:
	return is_processing()


## Solo se ejecuta en la casilla seleccionada: avanza el latido y repinta.
func _process(delta: float) -> void:
	_glow_time += delta
	_preview.queue_redraw()


## Intensidad del brillo entre 0 y 1, que sube y baja con un seno.
func glow_level() -> float:
	return 0.5 + 0.5 * sin(TAU * _glow_time / GLOW_PERIOD)


func _layout_preview() -> void:
	_preview.position = Vector2.ZERO
	_preview.size = Vector2(size.x, maxf(size.y - NAME_HEIGHT, 0.0))


## Dibuja solo el nombre; la muestra la dibuja _draw_preview en el hijo.
func _draw() -> void:
	if style == null:
		return
	var title: String = style.display_name
	var title_color: Color = StyleManager.current.text_color
	if is_locked():
		title = "Bloqueado"
		title_color = Color(0.7, 0.7, 0.75)
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y - 12.0), title,
		HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, title_color)


## Se ejecuta cuando el hijo "_preview" se pinta (señal "draw").
func _draw_preview() -> void:
	if style == null:
		return
	var rect := Rect2(Vector2.ZERO, _preview.size)
	if is_locked():
		_draw_locked(rect)
	else:
		_draw_sample(rect)
	if is_selected():
		# Borde que late: su opacidad y su grosor suben y bajan con glow_level().
		var glow: float = glow_level()
		var border: Color = StyleManager.current.accent_color
		border.a = lerpf(0.55, 1.0, glow)
		var width: float = lerpf(5.0, 9.0, glow)
		_preview.draw_rect(rect.grow(-width / 2.0), border, false, width)


## Muestra del estilo: fondo, tablero pequeño y unos cuantos bloques.
func _draw_sample(rect: Rect2) -> void:
	BlockPainter.draw_background(_preview, rect, style)
	var side: float = minf(rect.size.x, rect.size.y) * 0.86
	var board := Rect2(rect.get_center() - Vector2(side, side) / 2.0, Vector2(side, side))
	BlockPainter.draw_board(_preview, board, style, 8.0)
	# Una cuadrícula de 3x3 celdas: algunas vacías y otras con bloques.
	var grid := board.grow(-board.size.x * 0.07)
	var cell: float = grid.size.x / 3.0
	var gap: float = cell * 0.08
	var layout: Array = [1, 2, 0, 0, 3, 4, 5, 0, 6]
	for i in 9:
		var cell_rect := Rect2(
			grid.position + Vector2((i % 3) * cell + gap / 2.0, (i / 3) * cell + gap / 2.0),
			Vector2(cell - gap, cell - gap))
		if layout[i] == 0:
			BlockPainter.draw_empty_cell(_preview, cell_rect, style)
		else:
			BlockPainter.draw_family_block(_preview, cell_rect, layout[i], style)


## Estilo bloqueado: fondo gris con un candado dibujado por código.
func _draw_locked(rect: Rect2) -> void:
	_preview.draw_rect(rect, Color(0.16, 0.16, 0.2))
	var c := rect.get_center()
	var s: float = rect.size.x * 0.3
	var gray := Color(0.6, 0.6, 0.66)
	# Arco del candado y cuerpo.
	_preview.draw_arc(c + Vector2(0, -s * 0.25), s * 0.38, PI, TAU, 24, gray, 9.0)
	_preview.draw_rect(Rect2(c + Vector2(-s * 0.55, -s * 0.2), Vector2(s * 1.1, s * 0.9)), gray)
	_preview.draw_circle(c + Vector2(0, s * 0.2), s * 0.12, Color(0.16, 0.16, 0.2))
