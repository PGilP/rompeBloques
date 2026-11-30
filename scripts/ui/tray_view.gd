## La bandeja: muestra las 3 piezas de la tanda y gestiona el arrastre.
##
## Al tocar un hueco con pieza no pasa nada visible todavía. Si el dedo se
## mueve más de TAP_MAX_DISTANCE, la pieza se "levanta": aparece una copia a
## tamaño de tablero por encima del dedo que lo sigue. Mientras se arrastra,
## el tablero muestra la sombra de dónde caería. Al soltar, la bandeja pide
## colocarla; si no se puede, la pieza vuelve volando a su hueco.
##
## Si el dedo se levanta sin haberse movido tanto (un "tap"), la pieza no
## llega a salir de su hueco: en el modo con giro se gira 90° con una
## animación corta, y en el modo clásico no pasa nada.
class_name TrayView
extends Control

## Tamaño de las piezas en la bandeja respecto a las del tablero.
const TRAY_SCALE: float = 0.5

## Distancia, en celdas, entre el dedo y el borde inferior de la pieza
## arrastrada. Así el dedo no tapa la pieza.
const DRAG_LIFT_CELLS: float = 1.5

## Opacidad de las piezas que no caben en ningún sitio.
const DIMMED_ALPHA: float = 0.4

## Duración, en segundos, de la vuelta de una pieza a su hueco.
const RETURN_TIME: float = 0.15

## Distancia máxima, en celdas del tablero, que puede moverse el dedo entre
## pulsar y soltar para que cuente como tap (y no como arrastre). Se mide en
## celdas y no en píxeles para que se sienta igual en cualquier pantalla.
const TAP_MAX_DISTANCE: float = 0.3

## Duración, en segundos, de la animación de giro de una pieza.
const ROTATE_TIME: float = 0.12

## Estado de la partida (para saber qué piezas hay). Lo asigna el controlador.
var state: GameState

## Tablero (tamaño de celda, dónde cae la pieza y sombra de previsualización).
var board_view: BoardView

## Función que intenta colocar una pieza: recibe (hueco, celda) y devuelve
## true si se ha colocado. La asigna el controlador.
## Un Callable es una función guardada en una variable para llamarla después.
var place_piece: Callable

## Si es false, no se puede arrastrar (por ejemplo, tras el fin de partida).
var enabled: bool = true

## Una PieceView por hueco.
var _slot_views: Array[PieceView] = []

## Hueco de la pieza que se arrastra (-1 si no se arrastra nada).
var _drag_slot: int = -1

## Índice del dedo que arrastra. Con varios dedos en la pantalla, cada uno
## tiene un índice; solo hacemos caso al que empezó el arrastre.
var _drag_finger: int = -1

## Pieza pulsada que todavía no se ha levantado: su hueco y el dedo que la
## toca (-1 si no hay ninguna). Si el dedo se mueve lo bastante, pasa a
## arrastrarse; si se suelta antes, es un tap.
var _touch_slot: int = -1
var _touch_finger: int = -1

## Última posición del dedo que arrastra.
var _drag_finger_position: Vector2

## Posición donde el dedo tocó la pieza (para saber cuánto se ha movido).
var _drag_start_position: Vector2

## Copia de la pieza que sigue al dedo.
var _drag_view: PieceView

## Celda destino de la sombra mostrada ahora (para no recalcularla si no cambia).
var _preview_origin: Variant = null

## Hueco cuya pieza está volviendo animada (-1 si ninguna) y su vista.
var _returning_slot: int = -1
var _returning_view: PieceView
var _return_tween: Tween

## Animación de giro de cada hueco (null si ese hueco no está girando).
var _rotate_tweens: Array[Tween] = []


func _ready() -> void:
	for i in GameState.TRAY_SIZE:
		var view := PieceView.new()
		add_child(view)
		_slot_views.append(view)
		_rotate_tweens.append(null)
	resized.connect(_layout)


## Vuelve a leer la bandeja del estado, recoloca las piezas y atenúa las que
## no caben en ningún sitio del tablero (en el modo con giro, en ninguna de
## sus orientaciones: GameState.piece_fits decide, igual que el fin de partida).
func refresh() -> void:
	for i in _slot_views.size():
		var piece := state.tray_piece(i) if state != null else null
		var view := _slot_views[i]
		view.piece = piece
		# La pieza que se arrastra o que está volviendo no se ve en su hueco.
		view.visible = piece != null and i != _drag_slot and i != _returning_slot
		var fits: bool = piece != null and state.piece_fits(piece)
		view.modulate.a = 1.0 if fits else DIMMED_ALPHA
	_layout()


## Indica si se está arrastrando una pieza.
func is_dragging() -> bool:
	return _drag_slot != -1


## Indica si la pieza de un hueco se ve atenuada.
func is_dimmed(slot: int) -> bool:
	return _slot_views[slot].modulate.a < 1.0


## Rectángulo de un hueco, en coordenadas locales de la bandeja.
func slot_rect(slot: int) -> Rect2:
	var width: float = size.x / GameState.TRAY_SIZE
	return Rect2(Vector2(width * slot, 0), Vector2(width, size.y))


## Dónde debe estar la esquina superior izquierda de la pieza arrastrada
## para un dedo en "finger": centrada en horizontal y por encima del dedo.
func piece_position_for_finger(finger: Vector2, piece_pixel_size: Vector2) -> Vector2:
	var lift: float = DRAG_LIFT_CELLS * board_view.cell_size()
	return finger - Vector2(piece_pixel_size.x / 2.0, piece_pixel_size.y + lift)


## Celda del tablero donde caería la pieza arrastrada con el dedo en
## "finger". La usan tanto la sombra como el soltar, para que lo que se ve
## y lo que pasa coincidan siempre.
func target_cell(finger: Vector2) -> Vector2i:
	return board_view.cell_origin_for(piece_position_for_finger(finger, _drag_view.pixel_size()))


## Tamaño de celda de las piezas en la bandeja.
func tray_cell_size() -> float:
	if board_view == null:
		return 0.0
	return board_view.cell_size() * TRAY_SCALE


## Centra cada pieza en su hueco, reducida.
##
## Las vistas de los huecos tienen el origen en el centro de la pieza (con
## draw_offset), para que al animar el giro la pieza gire sobre sí misma.
func _layout() -> void:
	for i in _slot_views.size():
		var view := _slot_views[i]
		if view.piece == null:
			continue
		var rect := slot_rect(i)
		# Si una pieza grande no cupiera en el hueco, se reduce un poco más.
		var cell: float = minf(tray_cell_size(),
			minf(rect.size.x * 0.9 / view.piece.size.x, rect.size.y * 0.9 / view.piece.size.y))
		view.cell_size = cell
		view.draw_offset = -view.pixel_size() / 2.0
		view.position = rect.get_center()


## _input recibe todos los eventos de entrada (toques, arrastres...) antes
## que la interfaz. Lo usamos porque el arrastre empieza en la bandeja pero
## continúa por encima del tablero, fuera de nuestro rectángulo.
##
## Solo escuchamos eventos táctiles. En el PC, el ratón se convierte en
## toques gracias a "Emulate Touch From Mouse" (ver project.godot).
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_try_touch(event.index, event.position)
		elif event.index == _drag_finger:
			_end_drag()
		elif event.index == _touch_finger:
			_end_tap()
	elif event is InputEventScreenDrag:
		if event.index == _drag_finger:
			_move_drag(event.position)
		elif event.index == _touch_finger and \
				event.position.distance_to(_drag_start_position) > _tap_max_pixels():
			# El dedo se ha movido lo bastante: ya no es un tap, es un arrastre.
			_lift(event.position)


## Un dedo pulsa la pantalla: si es sobre una pieza, se apunta el toque. La
## pieza aún no se mueve; eso lo decide lo que haga el dedo después.
func _try_touch(finger: int, position_on_screen: Vector2) -> void:
	# Una pieza a la vez: si ya hay un dedo tocando o arrastrando, los demás
	# se ignoran.
	if not enabled or is_dragging() or _touch_finger != -1 or state == null:
		return
	for i in _slot_views.size():
		var slot_on_screen := Rect2(global_position + slot_rect(i).position, slot_rect(i).size)
		if state.tray_piece(i) != null and slot_on_screen.has_point(position_on_screen):
			# Si esta pieza aún estaba volviendo a su hueco, se corta la vuelta.
			if i == _returning_slot:
				_finish_return()
			# Y si estaba girando, el giro se termina al momento.
			_finish_rotation(i)
			_touch_slot = i
			_touch_finger = finger
			_drag_start_position = position_on_screen
			# Marca el evento como usado para que nadie más lo procese.
			get_viewport().set_input_as_handled()
			return


## Levanta la pieza tocada: aparece la copia a tamaño de tablero sobre el dedo
## y el toque pasa a ser un arrastre.
func _lift(position_on_screen: Vector2) -> void:
	var slot := _touch_slot
	_drag_slot = slot
	_drag_finger = _touch_finger
	_touch_slot = -1
	_touch_finger = -1
	_drag_view = PieceView.new()
	_drag_view.piece = state.tray_piece(slot)
	_drag_view.cell_size = board_view.cell_size()
	# top_level: su posición es global, no relativa a la bandeja.
	_drag_view.top_level = true
	# z_index alto: se dibuja por encima de todo lo demás.
	_drag_view.z_index = 100
	add_child(_drag_view)
	_slot_views[slot].visible = false
	_move_drag(position_on_screen)


## El dedo se ha levantado sin llegar a mover la pieza: es un tap. En el modo
## con giro la pieza gira en su hueco (rotate_tray_piece emite tray_changed y
## la bandeja se repinta); en el modo clásico no pasa nada.
func _end_tap() -> void:
	var slot := _touch_slot
	_touch_slot = -1
	_touch_finger = -1
	if state.rotation_enabled and state.rotate_tray_piece(slot):
		_animate_rotation(slot)


func _move_drag(finger_position: Vector2) -> void:
	_drag_finger_position = finger_position
	_drag_view.global_position = piece_position_for_finger(finger_position, _drag_view.pixel_size())
	_update_preview(target_cell(finger_position))


## Muestra u oculta la sombra según si la pieza cabe en la celda destino.
func _update_preview(origin: Vector2i) -> void:
	if _preview_origin == origin:
		return   # misma celda que antes: no hace falta recalcular
	_preview_origin = origin
	var piece := _drag_view.piece
	if state.board.can_place(piece, origin):
		var lines := state.board.lines_completed_by(piece, origin)
		board_view.set_preview(piece, origin, lines["rows"], lines["cols"])
	else:
		board_view.clear_preview()


func _end_drag() -> void:
	var slot := _drag_slot
	var origin := target_cell(_drag_finger_position)
	var view := _drag_view
	_drag_view = null
	_drag_slot = -1
	_drag_finger = -1
	_preview_origin = null
	board_view.clear_preview()

	var placed: bool = place_piece.is_valid() and place_piece.call(slot, origin)
	if placed:
		view.queue_free()
		refresh()
	else:
		_animate_return(slot, view)


## La pieza soltada en un sitio inválido vuelve volando a su hueco: se mueve
## y encoge a la vez hasta coincidir con la pieza de la bandeja.
func _animate_return(slot: int, view: PieceView) -> void:
	_returning_slot = slot
	_returning_view = view
	refresh()   # mantiene oculta la pieza del hueco mientras vuelve
	var target := _slot_views[slot]
	# La vista del hueco tiene el origen en el centro de la pieza; la copia
	# arrastrada, en la esquina. Se apunta a la esquina de la del hueco.
	var target_corner: Vector2 = target.global_position + target.draw_offset
	# Un Tween anima propiedades a lo largo del tiempo. "set_parallel" hace
	# que las dos animaciones (posición y tamaño) ocurran a la vez.
	_return_tween = create_tween().set_parallel()
	_return_tween.tween_property(view, "global_position", target_corner, RETURN_TIME)
	_return_tween.tween_property(view, "cell_size", target.cell_size, RETURN_TIME)
	_return_tween.chain().tween_callback(_finish_return)


## Termina la vuelta: borra la copia y vuelve a mostrar la pieza en su hueco.
func _finish_return() -> void:
	if _return_tween != null:
		_return_tween.kill()
		_return_tween = null
	if _returning_view != null:
		_returning_view.queue_free()
		_returning_view = null
	_returning_slot = -1
	refresh()


## Distancia máxima en píxeles que puede moverse el dedo para que el toque
## siga contando como tap (TAP_MAX_DISTANCE está en celdas del tablero).
func _tap_max_pixels() -> float:
	return TAP_MAX_DISTANCE * board_view.cell_size()


## Anima el giro de la pieza de un hueco. La vista ya muestra la pieza girada:
## se empieza con ella girada -90° (así se ve como la orientación anterior) y
## se lleva a 0°, de modo que parece que gira 90° en sentido horario.
func _animate_rotation(slot: int) -> void:
	_finish_rotation(slot)
	var view := _slot_views[slot]
	view.rotation = -PI / 2.0
	var tween := create_tween()
	tween.tween_property(view, "rotation", 0.0, ROTATE_TIME)
	tween.tween_callback(_finish_rotation.bind(slot))
	_rotate_tweens[slot] = tween


## Corta la animación de giro de un hueco (si la hay) y deja la pieza recta.
func _finish_rotation(slot: int) -> void:
	if _rotate_tweens[slot] != null:
		_rotate_tweens[slot].kill()
		_rotate_tweens[slot] = null
	_slot_views[slot].rotation = 0.0
