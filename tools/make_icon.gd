## Genera los iconos de la app (carpeta icons/) dibujándolos por código.
##
## No usamos imágenes externas: este script pinta unos bloques con el aspecto
## del estilo Neón sobre una Image (un array de píxeles en memoria) y la guarda
## como PNG. Así el icono coincide con el juego y se puede regenerar cuando se
## quiera.
##
## Uso (desde la carpeta del proyecto, en PowerShell):
##     C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/make_icon.gd
##
## Extiende SceneTree (igual que los tests) porque así se ejecuta desde la
## terminal sin abrir el editor. Genera tres archivos:
##   - icons/icon_192.png        icono normal (fondo + bloques)
##   - icons/adaptive_fg_432.png icono adaptativo: capa de delante (solo bloques)
##   - icons/adaptive_bg_432.png icono adaptativo: capa de fondo
## Android recorta el icono adaptativo con la forma que elija el fabricante
## (círculo, cuadrado redondeado...). Por eso los bloques de la capa de delante
## se mantienen dentro del 66 % central ("zona segura" del icono): lo de fuera
## puede quedar cortado.
extends SceneTree

const OUT_DIR: String = "res://icons/"
const NEON_STYLE: String = "res://styles/neon.tres"

## Bloques del dibujo en una cuadrícula de 3x3: [columna, fila, familia de color].
## Forman una "L" con un bloque suelto, como una pieza a medio colocar.
const BLOCKS: Array = [
	[0, 0, 2], [0, 1, 2], [0, 2, 2], [1, 2, 3],
	[2, 2, 1], [2, 1, 6],
]


func _initialize() -> void:
	var style: ArtStyle = load(NEON_STYLE)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	# Icono normal: fondo con degradado + bloques ocupando ~70 % del lado.
	var icon := _gradient_image(192, style)
	_draw_blocks(icon, style, 0.70)
	_save(icon, "icon_192.png")

	# Icono adaptativo: capa de delante transparente con los bloques en el 60 % central.
	var fg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
	_draw_blocks(fg, style, 0.60)
	_save(fg, "adaptive_fg_432.png")

	# Icono adaptativo: capa de fondo.
	_save(_gradient_image(432, style), "adaptive_bg_432.png")
	quit(0)


func _save(image: Image, file_name: String) -> void:
	var error: int = image.save_png(OUT_DIR + file_name)
	print("%s -> %s" % [file_name, "OK" if error == OK else "ERROR %d" % error])


## Imagen cuadrada con el degradado de fondo del estilo (arriba a abajo).
func _gradient_image(size: int, style: ArtStyle) -> Image:
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		var color: Color = style.bg_top.lerp(style.bg_bottom, float(y) / float(size - 1))
		for x in size:
			image.set_pixel(x, y, color)
	return image


## Dibuja la figura de bloques centrada, ocupando "fraction" del lado de la imagen.
func _draw_blocks(image: Image, style: ArtStyle, fraction: float) -> void:
	var size: float = image.get_width()
	var total: float = size * fraction
	var cell: float = total / 3.0
	var origin: float = (size - total) / 2.0
	var gap: float = cell * 0.08
	for block in BLOCKS:
		var rect := Rect2(origin + block[0] * cell + gap, origin + block[1] * cell + gap,
				cell - gap * 2.0, cell - gap * 2.0)
		_draw_neon_block(image, rect, style.family_color(block[2]))


## Un bloque Neón: relleno oscuro, borde del color de la familia y un halo
## suave alrededor (como en BlockPainter, pero calculado píxel a píxel).
func _draw_neon_block(image: Image, rect: Rect2, color: Color) -> void:
	var radius: float = rect.size.x * 0.16
	var border: float = maxf(2.0, rect.size.x * 0.07)
	var halo: float = rect.size.x * 0.22
	var fill: Color = color.darkened(0.68)
	var area: Rect2i = Rect2i(rect.grow(halo + 1.0)).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	var center: Vector2 = rect.get_center()
	var half: Vector2 = rect.size / 2.0
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			# Distancia con signo al rectángulo redondeado: negativa dentro, positiva fuera.
			var p: Vector2 = (Vector2(x + 0.5, y + 0.5) - center).abs() - (half - Vector2(radius, radius))
			var dist: float = Vector2(maxf(p.x, 0.0), maxf(p.y, 0.0)).length() + minf(maxf(p.x, p.y), 0.0) - radius
			var pixel: Color
			if dist > halo:
				continue
			elif dist > 0.0:
				pixel = color
				pixel.a = 0.45 * pow(1.0 - dist / halo, 2.0)
			elif dist > -border:
				pixel = color
			else:
				pixel = fill.lerp(color, 0.25 * clampf(-dist / half.x, 0.0, 1.0))
			# Mezcla "por encima" del píxel nuevo sobre lo que ya había.
			image.set_pixel(x, y, _over(pixel, image.get_pixel(x, y)))


## Compone el color "top" sobre "bottom" (mezcla con transparencia).
func _over(top: Color, bottom: Color) -> Color:
	var alpha: float = top.a + bottom.a * (1.0 - top.a)
	if alpha <= 0.0:
		return Color(0, 0, 0, 0)
	var rgb: Color = (top * top.a + bottom * bottom.a * (1.0 - top.a)) / alpha
	rgb.a = alpha
	return rgb
