## StyleManager: el "director" de los estilos artísticos.
##
## Está registrado como autoload (Project > Project Settings > Globals >
## Autoload, o la sección [autoload] de project.godot). Un autoload es un
## script que Godot crea al arrancar y deja accesible desde cualquier escena
## por su nombre: basta escribir StyleManager.current en cualquier script.
##
## Guarda el estilo que se ve ahora, el elegido en el menú para empezar las
## partidas y cuáles están desbloqueados. Cuando algo cambia emite una señal
## y las vistas se repintan. Los desbloqueos y el estilo elegido los guarda
## SaveService (to_dict / from_dict los convierten en datos simples).
##
## No tiene class_name a propósito: el nombre global ya es "StyleManager"
## (el del autoload) y Godot no permite que una clase y un autoload se llamen igual.
extends Node

## El estilo visible ha cambiado (se repinta todo).
signal style_changed(style: ArtStyle)
## Un estilo se acaba de desbloquear por primera vez.
signal style_unlocked(style: ArtStyle)
## Han cambiado datos que forman parte del perfil guardado (un desbloqueo o el
## estilo elegido en el menú). SaveService lo escucha para escribir el perfil.
signal profile_changed

## Ids de los estilos en el orden en que se muestran en el selector.
const STYLE_IDS: Array[String] = ["neon", "pastel", "pixel", "wood", "jelly"]
## Estilo con el que empieza todo y único desbloqueado al principio.
const DEFAULT_ID: String = "neon"

## Estilo con el que se dibuja ahora mismo.
var current: ArtStyle
## Estilo elegido en el menú: con él empiezan las partidas nuevas.
var selected_start: ArtStyle

## Azar y desbloqueos. Es lógica pura (RefCounted), probada con tests.
var rotation: StyleRotation = StyleRotation.new()
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

## Todos los estilos cargados, por id.
var _styles: Dictionary = {}
## Tema con la letra de píxeles (se crea la primera vez que hace falta).
var _pixel_theme: Theme


func _init() -> void:
	# Los .tres de la carpeta styles/ se editan desde el Inspector.
	for id in STYLE_IDS:
		_styles[id] = load("res://styles/%s.tres" % id)
	rng.randomize()
	reset()


## Vuelve al estado inicial: solo Neón desbloqueado y seleccionado.
## Lo usan los tests para empezar siempre desde cero.
func reset() -> void:
	rotation = StyleRotation.new([DEFAULT_ID] as Array[String])
	selected_start = _styles[DEFAULT_ID]
	_set_current(selected_start)


## Devuelve el estilo con ese id (o null si no existe).
func get_style(id: String) -> ArtStyle:
	return _styles.get(id)


## Todos los estilos, en el orden del selector.
func all_styles() -> Array[ArtStyle]:
	var result: Array[ArtStyle] = []
	for id in STYLE_IDS:
		result.append(_styles[id])
	return result


func is_unlocked(id: String) -> bool:
	return rotation.is_unlocked(id)


## Elige en el menú el estilo con el que empezarán las partidas. Solo vale
## si está desbloqueado; devuelve si se ha podido. También se ve ya, para
## que el fondo del menú cambie al seleccionar.
func select_start(id: String) -> bool:
	if not _styles.has(id) or not is_unlocked(id):
		return false
	selected_start = _styles[id]
	_set_current(selected_start)
	profile_changed.emit()
	return true


## Pone como estilo visible el elegido en el menú. Se llama al empezar una
## partida y al volver al menú (la partida pudo cambiar el estilo).
func apply_selected() -> void:
	_set_current(selected_start)


## Se llama cuando una colocación deja el tablero vacío: cambia a otro estilo
## al azar (nunca el mismo), lo desbloquea y avisa si era nuevo.
## Es solo visual: no toca ninguna regla ni dato de la partida.
func advance_style() -> void:
	var next_id: String = rotation.pick_next(current.id, STYLE_IDS, rng)
	_set_current(_styles[next_id])
	if rotation.unlock(next_id):
		style_unlocked.emit(current)
		profile_changed.emit()


func _set_current(style: ArtStyle) -> void:
	current = style
	# La letra se cambia antes de avisar, para que al repintarse ya la usen.
	_apply_font()
	style_changed.emit(current)


func _ready() -> void:
	# En _init aún no hay árbol: la letra del estilo inicial se pone aquí.
	_apply_font()


## Letra con la que se dibuja el texto en el estilo actual: la de píxeles en
## Pixel art y la normal en los demás. La usan los scripts que dibujan texto a
## mano (draw_string); los Labels y botones la reciben solos del tema.
func current_font() -> Font:
	return font_for(current)


## Letra de un estilo cualquiera (para quien dibuja varios estilos a la vez).
func font_for(style: ArtStyle) -> Font:
	if style != null and style.painter == ArtStyle.Painter.PIXEL:
		return PixelFont.get_font()
	return ThemeDB.fallback_font


## Pone la letra del estilo actual en toda la interfaz. Un Theme en la ventana
## raíz lo heredan todos los Control (también los que se crean por código), así
## que basta con cambiarlo aquí. Sin tema (null) se usa la letra normal.
func _apply_font() -> void:
	if not is_inside_tree():
		return
	var root: Window = get_tree().root
	if current != null and current.painter == ArtStyle.Painter.PIXEL:
		if _pixel_theme == null:
			_pixel_theme = Theme.new()
			_pixel_theme.default_font = PixelFont.get_font()
		root.theme = _pixel_theme
	else:
		root.theme = null


# --- Guardado ---------------------------------------------------------------

## Estilos como datos simples: ids de los desbloqueados, del elegido en el menú
## y del que se ve ahora.
func to_dict() -> Dictionary:
	return {
		"unlocked": rotation.unlocked.duplicate(),
		"selected_start": selected_start.id,
		"current": current.id,
	}


## Restaura desde un diccionario. Valida antes de aplicar: si hay un estilo que
## no existe, el elegido no está desbloqueado o falta algo, devuelve false y no
## cambia nada. "current" es opcional (si falta se ve el elegido en el menú).
func from_dict(data: Dictionary) -> bool:
	var raw_unlocked: Variant = data.get("unlocked")
	if typeof(raw_unlocked) != TYPE_ARRAY or raw_unlocked.is_empty():
		return false
	var ids: Array[String] = []
	for raw in raw_unlocked:
		if typeof(raw) != TYPE_STRING or not _styles.has(raw):
			return false
		ids.append(raw)

	var start_id: Variant = data.get("selected_start")
	if typeof(start_id) != TYPE_STRING or not _styles.has(start_id) or not start_id in ids:
		return false
	var current_id: Variant = data.get("current", start_id)
	if typeof(current_id) != TYPE_STRING or not _styles.has(current_id):
		return false

	rotation = StyleRotation.new(ids)
	selected_start = _styles[start_id]
	_set_current(_styles[current_id])
	return true


## Pone como estilo visible el que tenga ese id (para reanudar una partida con
## el estilo que tenía). No cambia el estilo elegido en el menú.
func set_current_by_id(id: String) -> bool:
	if not _styles.has(id):
		return false
	_set_current(_styles[id])
	return true
