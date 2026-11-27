## Transición al cambiar de estilo: captura de pantalla y desvanecido.
##
## Antes del cambio se llama a capture(): guarda una foto de lo que se ve. Tras
## el cambio, play() pone esa foto encima y la desvanece en DURATION segundos,
## mientras debajo ya se ve el estilo nuevo. No bloquea la entrada
## (mouse_filter = IGNORE), así se puede seguir arrastrando piezas.
class_name StyleTransition
extends Control

## Duración del desvanecido en segundos (la spec exige 1 s como máximo).
const DURATION: float = 0.6

## Foto tomada por capture(); null si no se pudo (por ejemplo, sin pantalla).
var _snapshot: ImageTexture
## Overlay que se está desvaneciendo ahora mismo.
var _overlay: TextureRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Hace una foto de la ventana tal y como se ve ahora.
func capture() -> void:
	_snapshot = null
	# En modo headless (tests) no hay imagen que capturar.
	if DisplayServer.get_name() == "headless":
		return
	var image: Image = get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		return
	_snapshot = ImageTexture.create_from_image(image)


## Pone la foto encima y la desvanece. Si no hay foto, no hace nada.
func play() -> void:
	if _snapshot == null:
		return
	if _overlay != null:
		_overlay.queue_free()
	_overlay = TextureRect.new()
	_overlay.texture = _snapshot
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	# IGNORE_SIZE + SCALE: la foto se estira al tamaño de la pantalla.
	_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay)
	_snapshot = null

	# Un Tween anima una propiedad a lo largo del tiempo.
	var overlay: TextureRect = _overlay
	var tween := create_tween()
	tween.tween_property(overlay, "modulate:a", 0.0, DURATION)
	tween.tween_callback(overlay.queue_free)


## Indica si hay un desvanecido en marcha.
func is_playing() -> bool:
	return _overlay != null and is_instance_valid(_overlay) and not _overlay.is_queued_for_deletion()
