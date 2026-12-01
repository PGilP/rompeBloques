## Un estilo artístico: todos los colores y el "tipo de pintor" que usa.
##
## Es un Resource: un objeto de datos que Godot puede guardar en un archivo
## (.tres) y que se edita desde el Inspector del editor sin tocar código.
## Hay un archivo por estilo en la carpeta styles/. Para retocar un color,
## abre el .tres, cambia el valor en el Inspector y guarda.
class_name ArtStyle
extends Resource

## Qué función de dibujo usa el estilo (ver BlockPainter).
enum Painter { NEON, PASTEL, PIXEL, WOOD, JELLY }

## Identificador interno, igual que el nombre del archivo (por ejemplo "neon").
@export var id: String = ""
## Nombre que ve el jugador.
@export var display_name: String = ""
@export var painter: Painter = Painter.NEON
## Si es true, los textos del estilo se muestran en mayúsculas (Pixel art).
@export var uppercase_text: bool = false

@export_group("Fondo y paneles")
## El fondo es un degradado vertical entre estos dos colores.
@export var bg_top: Color = Color.BLACK
@export var bg_bottom: Color = Color.BLACK
## Color de los paneles (marcador y bandeja) y de los botones.
@export var panel_color: Color = Color.BLACK

@export_group("Tablero")
@export var board_color: Color = Color.BLACK
@export var empty_cell_color: Color = Color.BLACK

@export_group("Textos y efectos")
@export var text_color: Color = Color.WHITE
## Color del récord y de "¡Tablero limpio!".
@export var accent_color: Color = Color.WHITE
## Color de la racha y del combo.
@export var highlight_color: Color = Color.WHITE
## Contorno de los textos flotantes (para que se lean sobre cualquier fondo).
@export var outline_color: Color = Color.BLACK
## Color de los botones (StyledButton). Va aparte del acento porque el acento
## también lo usan la corona, los marcos y los interruptores: así cada estilo
## puede tener botones que le pegan sin cambiar todo lo demás.
@export var button_color: Color = Color.WHITE

@export_group("Familias de piezas")
## 7 colores. El índice 0 es la familia 1 (punto), el 1 la línea, etc.,
## en el orden de PieceCatalog.Family.
@export var family_colors: PackedColorArray = PackedColorArray()

## Color de las celdas neutras del modo fantasía (criaturas, piedra y bloques
## purificados). Un gris que no se confunde con ninguna familia; cada estilo
## puede cambiarlo en su archivo .tres.
@export var neutral_color: Color = Color(0.56, 0.56, 0.6)


## Color de una familia (los valores de PieceCatalog.Family: de 1 a 7 las
## piezas, y NEUTRAL el color neutro del modo fantasía).
func family_color(family: int) -> Color:
	if family == PieceCatalog.Family.NEUTRAL:
		return neutral_color
	var index: int = family - 1
	if index < 0 or index >= family_colors.size():
		return Color.MAGENTA   # color de aviso: algo va mal con los datos
	return family_colors[index]


## Aplica las mayúsculas si el estilo las pide.
func format_text(message: String) -> String:
	return message.to_upper() if uppercase_text else message
