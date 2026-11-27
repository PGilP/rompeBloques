## Controlador del menú principal: nombre, récord, botón Jugar y selector
## del estilo con el que empiezan las partidas.
##
## Solo muestra y avisa: no sabe cómo se arranca una partida. Cuando se pulsa
## "Jugar" o "Continuar" emite una señal y quien lo instanció (main.gd) cambia
## de pantalla.
class_name MenuController
extends Control

## El jugador pulsó "Jugar".
signal play_pressed
## El jugador pulsó "Continuar" (solo existe si hay una partida guardada).
signal continue_pressed

@onready var best_label: Label = %BestLabel
@onready var continue_button: Button = %ContinueButton
@onready var play_button: Button = %PlayButton
@onready var style_grid: GridContainer = %StyleGrid

## Récord a mostrar. Lo fija main.gd antes de añadir la pantalla al árbol.
var best: int = 0
## Si hay partida guardada. También lo fija main.gd antes de añadir la pantalla.
var has_saved_game: bool = false

var _swatches: Array[StyleSwatch] = []


func _ready() -> void:
	# Al abrir el menú se ve el estilo seleccionado (la partida pudo haber
	# cambiado el estilo al vaciar el tablero).
	StyleManager.apply_selected()
	best_label.text = "Récord: %d" % best
	play_button.pressed.connect(play_pressed.emit)
	# El botón "Continuar" está oculto salvo que haya una partida guardada.
	# Un nodo oculto no ocupa sitio en el VBoxContainer, así que el resto del
	# menú no deja ningún hueco.
	continue_button.visible = has_saved_game
	continue_button.pressed.connect(continue_pressed.emit)

	# Una casilla por estilo, en el orden del catálogo.
	for style in StyleManager.all_styles():
		var swatch := StyleSwatch.new()
		swatch.style = style
		swatch.chosen.connect(_on_style_chosen)
		style_grid.add_child(swatch)
		_swatches.append(swatch)


## Casillas del selector (los tests las usan para tocarlas).
func swatches() -> Array[StyleSwatch]:
	return _swatches


## Se ha tocado una casilla. select_start rechaza los estilos bloqueados, así
## que tocar un candado no cambia nada.
func _on_style_chosen(style_id: String) -> void:
	if StyleManager.select_start(style_id):
		for swatch in _swatches:
			swatch.queue_redraw()


## Botón atrás de Android (o Esc en el PC): en el menú no hay nada que cerrar
## ni volver, así que devolvemos false = "no lo gestiono" y main.gd cierra la app.
func handle_back() -> bool:
	return false


## Aparta el contenido del notch y las esquinas redondeadas. El fondo
## (Background) no se toca: sigue ocupando toda la pantalla. insets =
## (izquierda, arriba, derecha, abajo) en px. Lo llama main.gd.
func apply_safe_insets(insets: Vector4) -> void:
	var center: Control = $Center
	# Los offsets mueven los bordes del CenterContainer hacia dentro; el
	# contenido se centra en lo que queda.
	center.offset_left = insets.x
	center.offset_top = insets.y
	center.offset_right = -insets.z
	center.offset_bottom = -insets.w
