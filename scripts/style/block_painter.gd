## Pintor compartido: sabe cómo dibujar fondo, tablero, celdas vacías y
## bloques en cada uno de los 5 estilos.
##
## Las vistas (tablero, piezas, efectos...) no saben qué estilo hay: le dicen
## "pinta un bloque de este color aquí" y este pintor elige la forma según
## style.painter. Cada estilo es una función aislada, así que retocarlo o
## sustituirlo (por ejemplo por texturas) no obliga a tocar las vistas.
##
## Todas las funciones son static: se llaman como BlockPainter.draw_block(...)
## sin crear ningún objeto. "canvas" es el nodo que dibuja (quien llama desde
## su _draw()); sus coordenadas son locales a ese nodo.
class_name BlockPainter
extends RefCounted

## Caja reutilizable para dibujar rectángulos redondeados (draw_style_box).
## Reutilizarla evita crear 64 objetos nuevos en cada repintado.
static var _box: StyleBoxFlat = StyleBoxFlat.new()

## Cuánto se acercan las celdas vacías al color del tablero (0 = nada, 1 =
## iguales) en los estilos de celdas lisas, para que no compitan con los bloques.
const EMPTY_CELL_BLEND: float = 0.3

## Halo de los bloques de Neón: número de anillos y hasta dónde llega el más
## exterior, como fracción del lado del bloque. Con más anillos el halo se
## difumina más suave; con más alcance brilla más pero ensucia las celdas
## vecinas (por encima de ~0,25 dejan de verse claramente vacías).
const NEON_GLOW_LAYERS: int = 5
const NEON_GLOW_SPREAD: float = 0.25
## Opacidad del anillo más cercano al bloque y del más lejano.
const NEON_GLOW_INNER_ALPHA: float = 0.45
const NEON_GLOW_OUTER_ALPHA: float = 0.04

## Fondo de Neón: altura del horizonte (fracción de la pantalla), número de
## líneas que salen del punto de fuga, cuánto crece la separación entre las
## líneas horizontales al acercarse y opacidad de la rejilla.
const NEON_HORIZON: float = 0.38
const NEON_GRID_RAYS: int = 13
const NEON_GRID_RATIO: float = 1.35
const NEON_GRID_ALPHA: float = 0.10
## Resplandores del fondo: capas de cada uno y opacidad total en el centro.
const NEON_GLOW_BG_LAYERS: int = 8
const NEON_GLOW_BG_ALPHA: float = 0.10


# --- Fondo --------------------------------------------------------------

## Pinta el fondo de pantalla: degradado vertical y una decoración sutil
## propia de cada estilo.
static func draw_background(canvas: CanvasItem, rect: Rect2, style: ArtStyle) -> void:
	# draw_polygon admite un color por vértice: Godot interpola entre ellos.
	var top := rect.position
	var bottom := rect.end
	canvas.draw_polygon(
		PackedVector2Array([top, Vector2(bottom.x, top.y), bottom, Vector2(top.x, bottom.y)]),
		PackedColorArray([style.bg_top, style.bg_top, style.bg_bottom, style.bg_bottom]))

	match style.painter:
		ArtStyle.Painter.NEON:
			_draw_neon_background(canvas, rect, style)
		ArtStyle.Painter.PASTEL:
			# Círculos suaves y casi transparentes.
			var soft := Color(1, 1, 1, 0.35)
			canvas.draw_circle(rect.position + rect.size * Vector2(0.15, 0.12), rect.size.x * 0.28, soft)
			canvas.draw_circle(rect.position + rect.size * Vector2(0.9, 0.55), rect.size.x * 0.35, soft)
			canvas.draw_circle(rect.position + rect.size * Vector2(0.2, 0.95), rect.size.x * 0.3, soft)
		ArtStyle.Painter.PIXEL:
			# Líneas de barrido, como una pantalla antigua.
			var scan := Color(0, 0, 0, 0.18)
			var y: float = rect.position.y
			while y < rect.end.y:
				canvas.draw_rect(Rect2(rect.position.x, y, rect.size.x, 3.0), scan)
				y += 8.0
		ArtStyle.Painter.WOOD:
			_draw_planks(canvas, rect, style)
		ArtStyle.Painter.JELLY:
			# Burbujas translúcidas.
			var bubble := Color(1, 1, 1, 0.3)
			canvas.draw_circle(rect.position + rect.size * Vector2(0.82, 0.1), rect.size.x * 0.16, bubble)
			canvas.draw_circle(rect.position + rect.size * Vector2(0.12, 0.45), rect.size.x * 0.11, bubble)
			canvas.draw_circle(rect.position + rect.size * Vector2(0.75, 0.8), rect.size.x * 0.2, bubble)
			canvas.draw_circle(rect.position + rect.size * Vector2(0.3, 0.97), rect.size.x * 0.08, bubble)


## Fondo de Neón: dos resplandores de color y una rejilla "synthwave" en
## perspectiva que se aleja hacia un horizonte. Es estático (solo se pinta al
## cambiar de estilo) y tenue, para que el tablero destaque encima.
static func _draw_neon_background(canvas: CanvasItem, rect: Rect2, style: ArtStyle) -> void:
	# Resplandores: círculos concéntricos muy transparentes; al superponerse,
	# el centro brilla más y el borde se difumina.
	_soft_glow(canvas, rect.position + rect.size * Vector2(0.15, 0.12), rect.size.x * 0.55, style.button_color)
	_soft_glow(canvas, rect.position + rect.size * Vector2(0.9, 0.85), rect.size.x * 0.6, style.highlight_color)

	var line := style.highlight_color
	line.a = NEON_GRID_ALPHA
	var horizon_y: float = rect.position.y + rect.size.y * NEON_HORIZON
	var vanish := Vector2(rect.get_center().x, horizon_y)
	# Líneas que salen del punto de fuga y se abren hasta el borde de abajo
	# (más allá de los lados, para que lleguen a las esquinas).
	for i in NEON_GRID_RAYS:
		var t: float = float(i) / float(NEON_GRID_RAYS - 1)
		var bottom_x: float = lerpf(rect.position.x - rect.size.x, rect.end.x + rect.size.x, t)
		canvas.draw_line(vanish, Vector2(bottom_x, rect.end.y), line, 1.5)
	# Líneas horizontales cada vez más separadas al acercarse: es lo que da la
	# sensación de suelo que se aleja.
	var gap: float = 6.0
	var y: float = horizon_y + gap
	while y < rect.end.y:
		canvas.draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), line, 1.5)
		gap *= NEON_GRID_RATIO
		y += gap
	# El horizonte, algo más marcado.
	var horizon := style.highlight_color
	horizon.a = NEON_GRID_ALPHA * 2.5
	canvas.draw_line(Vector2(rect.position.x, horizon_y), Vector2(rect.end.x, horizon_y), horizon, 2.0)


## Resplandor redondo difuminado: círculos de radio decreciente, cada uno con
## un poco de opacidad, que se acumulan hacia el centro.
static func _soft_glow(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	var c := color
	c.a = NEON_GLOW_BG_ALPHA / NEON_GLOW_BG_LAYERS
	for i in NEON_GLOW_BG_LAYERS:
		var r: float = radius * (1.0 - float(i) / float(NEON_GLOW_BG_LAYERS))
		canvas.draw_circle(center, r, c)


## Tablones horizontales con vetas, para el fondo de Madera.
static func _draw_planks(canvas: CanvasItem, rect: Rect2, style: ArtStyle) -> void:
	var plank_h: float = 110.0
	var seam := style.bg_bottom.darkened(0.6)
	seam.a = 0.6
	var grain := style.bg_top.darkened(0.35)
	grain.a = 0.35
	var index: int = 0
	var y: float = rect.position.y
	while y < rect.end.y:
		# Cada tablón tiene un tono ligeramente distinto.
		var tint := Color(0, 0, 0, 0.04 * float(index % 3))
		canvas.draw_rect(Rect2(rect.position.x, y, rect.size.x, plank_h), tint)
		canvas.draw_rect(Rect2(rect.position.x, y, rect.size.x, 3.0), seam)
		for g in 3:
			var points := PackedVector2Array()
			var base_y: float = y + plank_h * (0.25 + 0.25 * g)
			var x: float = rect.position.x
			while x <= rect.end.x + 20.0:
				points.append(Vector2(x, base_y + sin(x * 0.02 + index * 1.7 + g) * 4.0))
				x += 20.0
			canvas.draw_polyline(points, grain, 2.0)
		y += plank_h
		index += 1


# --- Tablero y celdas vacías ---------------------------------------------

## Pinta la base del tablero (detrás de las 64 celdas). "corner" es el radio
## de las esquinas en píxeles (los estilos que no son redondeados lo ignoran).
## Como el tablero ya no va dentro de un panel, cada estilo le pone un marco
## propio que lo separa del fondo.
static func draw_board(canvas: CanvasItem, rect: Rect2, style: ArtStyle, corner: float) -> void:
	match style.painter:
		ArtStyle.Painter.NEON:
			# Halo ancho y tenue, y encima un filo brillante, como un tubo de neón.
			var glow := style.accent_color
			glow.a = 0.1
			_round_rect(canvas, rect.grow(10.0), glow, corner + 10.0)
			glow.a = 0.3
			_round_rect(canvas, rect.grow(4.0), glow, corner + 4.0)
			_round_rect(canvas, rect, style.board_color, corner)
			var edge := style.accent_color
			edge.a = 0.7
			canvas.draw_rect(rect.grow(2.0), edge, false, 2.0)
		ArtStyle.Painter.PASTEL:
			# Una placa clara con sombra suave debajo, como una tarjeta de papel.
			var radius: float = corner * 1.6
			_round_rect(canvas, Rect2(rect.position + Vector2(0, 8), rect.size).grow(8.0), Color(0, 0, 0, 0.06), radius + 8.0)
			_round_rect(canvas, rect.grow(8.0), style.board_color.lightened(0.6), radius + 8.0)
			_round_rect(canvas, rect, style.board_color, radius)
		ArtStyle.Painter.PIXEL:
			# Borde cuadrado de tres tonos (contorno oscuro, luz y sombra) y sin
			# esquinas redondeadas.
			canvas.draw_rect(rect.grow(9.0), style.board_color.darkened(0.6))
			canvas.draw_rect(rect.grow(6.0), style.board_color.lightened(0.35))
			canvas.draw_rect(rect.grow(3.0), style.board_color.darkened(0.4))
			canvas.draw_rect(rect, style.board_color)
		ArtStyle.Painter.WOOD:
			# Marco de madera gruesa con bisel: sombra, marco y un filo de luz.
			var frame := style.board_color.lightened(0.15)
			_round_rect(canvas, Rect2(rect.position + Vector2(0, 5), rect.size).grow(12.0), Color(0, 0, 0, 0.25), corner + 4.0)
			_round_rect(canvas, rect.grow(12.0), frame.darkened(0.45), corner + 4.0)
			_round_rect(canvas, rect.grow(9.0), frame, corner + 2.0)
			_round_rect(canvas, rect.grow(3.0), frame.lightened(0.25), corner)
			_round_rect(canvas, rect, style.board_color, corner * 0.6)
		ArtStyle.Painter.JELLY:
			# Borde blanco brillante, como el de un táper de gominolas, y sombra.
			var radius: float = corner * 2.5
			_round_rect(canvas, Rect2(rect.position + Vector2(0, 8), rect.size).grow(6.0), Color(0, 0, 0, 0.12), radius + 6.0)
			_round_rect(canvas, rect.grow(6.0), Color(1, 1, 1, 0.85), radius + 6.0)
			_round_rect(canvas, rect, style.board_color, radius)


## Pinta una celda vacía.
static func draw_empty_cell(canvas: CanvasItem, rect: Rect2, style: ArtStyle) -> void:
	var color := style.empty_cell_color
	# Las celdas vacías tienen que ser más discretas que los bloques: en los
	# estilos de celdas lisas se acercan un poco al color del tablero.
	if style.painter in [ArtStyle.Painter.NEON, ArtStyle.Painter.PASTEL, ArtStyle.Painter.JELLY]:
		color = color.lerp(style.board_color, EMPTY_CELL_BLEND)
	match style.painter:
		ArtStyle.Painter.NEON:
			_round_rect(canvas, rect, color, rect.size.x * 0.1)
			var edge := style.accent_color
			edge.a = 0.12
			canvas.draw_rect(rect, edge, false, 1.0)
		ArtStyle.Painter.PASTEL:
			_round_rect(canvas, rect, color, rect.size.x * 0.22)
		ArtStyle.Painter.PIXEL:
			canvas.draw_rect(rect, color)
			var px: float = maxf(2.0, roundf(rect.size.x * 0.06))
			canvas.draw_rect(Rect2(rect.position, Vector2(rect.size.x, px)), color.darkened(0.25))
			canvas.draw_rect(Rect2(rect.position, Vector2(px, rect.size.y)), color.darkened(0.25))
		ArtStyle.Painter.WOOD:
			# Un hueco hundido: sombra arriba e izquierda, luz abajo.
			canvas.draw_rect(rect, color)
			var inset: float = maxf(2.0, rect.size.x * 0.07)
			canvas.draw_rect(Rect2(rect.position, Vector2(rect.size.x, inset)), color.darkened(0.4))
			canvas.draw_rect(Rect2(rect.position, Vector2(inset, rect.size.y)), color.darkened(0.4))
			canvas.draw_rect(Rect2(rect.position + Vector2(0, rect.size.y - inset), Vector2(rect.size.x, inset)), color.lightened(0.15))
		ArtStyle.Painter.JELLY:
			_round_rect(canvas, rect, color, rect.size.x * 0.36)


# --- Bloques ------------------------------------------------------------

## Pinta un bloque de una familia (atajo de draw_block que busca el color
## de la familia en el estilo).
static func draw_family_block(canvas: CanvasItem, rect: Rect2, family: int, style: ArtStyle, alpha: float = 1.0) -> void:
	draw_block(canvas, rect, style.family_color(family), style, alpha)


## Pinta un bloque de "color" en "rect". "alpha" lo hace semitransparente
## (por ejemplo, la sombra de previsualización).
static func draw_block(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle, alpha: float = 1.0) -> void:
	color.a *= alpha
	match style.painter:
		ArtStyle.Painter.NEON:
			_draw_neon(canvas, rect, color, alpha)
		ArtStyle.Painter.PASTEL:
			_round_rect(canvas, rect, color, rect.size.x * 0.22)
		ArtStyle.Painter.PIXEL:
			_draw_pixel(canvas, rect, color)
		ArtStyle.Painter.WOOD:
			_draw_wood(canvas, rect, color)
		ArtStyle.Painter.JELLY:
			_draw_jelly(canvas, rect, color, alpha)


## Color que domina el interior de un bloque de "color" en este estilo. Sirve
## para elegir un texto que contraste encima del bloque (el logo del menú). En
## casi todos los estilos es el propio color; en Neón el interior es oscuro y
## el color de la familia solo está en el borde y el halo.
static func block_fill_color(color: Color, style: ArtStyle) -> Color:
	if style.painter == ArtStyle.Painter.NEON:
		return color.darkened(0.68)
	return color


## Neón: bloque oscuro con borde del color de la familia y un halo de luz.
## El halo son anillos redondeados cada vez más grandes y más transparentes,
## pintados de fuera hacia dentro: al superponerse, el brillo es más fuerte
## pegado al bloque y se difumina hacia fuera, como un tubo de neón.
static func _draw_neon(canvas: CanvasItem, rect: Rect2, color: Color, alpha: float) -> void:
	var radius: float = rect.size.x * 0.12
	var reach: float = rect.size.x * NEON_GLOW_SPREAD
	var halo := color
	for i in range(NEON_GLOW_LAYERS - 1, -1, -1):
		# t va de 0 (anillo pegado al bloque) a 1 (el más exterior). La
		# opacidad baja en línea recta; como los anillos se superponen, la luz
		# acumulada ya cae más rápido cerca del bloque y se difumina al alejarse.
		var t: float = float(i) / float(NEON_GLOW_LAYERS - 1)
		var fade: float = 1.0 - t
		halo.a = color.a * lerpf(NEON_GLOW_OUTER_ALPHA, NEON_GLOW_INNER_ALPHA, fade)
		var grow: float = lerpf(2.0, reach, t)
		_round_rect(canvas, rect.grow(grow), halo, radius + grow)
	var fill := color.darkened(0.68)
	fill.a = alpha
	_round_rect(canvas, rect, fill, radius)
	canvas.draw_rect(rect.grow(-2.0), color, false, 3.0)
	# Un reflejo interior le da cuerpo.
	var inner := color
	inner.a = color.a * 0.35
	_round_rect(canvas, rect.grow(-rect.size.x * 0.26), inner, radius)


## Pixel art: bordes de 2 tonos y esquinas recortadas.
static func _draw_pixel(canvas: CanvasItem, rect: Rect2, color: Color) -> void:
	var px: float = maxf(2.0, roundf(rect.size.x * 0.09))
	var light := color.lightened(0.4)
	var dark := color.darkened(0.45)
	var p := rect.position
	var w := rect.size.x
	var h := rect.size.y
	# Cuerpo: dos franjas cruzadas para dejar las esquinas sin pintar.
	canvas.draw_rect(Rect2(p.x + px, p.y, w - 2.0 * px, h), color)
	canvas.draw_rect(Rect2(p.x, p.y + px, w, h - 2.0 * px), color)
	# Luz arriba e izquierda, sombra abajo y derecha.
	canvas.draw_rect(Rect2(p.x + px, p.y, w - 2.0 * px, px), light)
	canvas.draw_rect(Rect2(p.x, p.y + px, px, h - 2.0 * px), light)
	canvas.draw_rect(Rect2(p.x + px, p.y + h - px, w - 2.0 * px, px), dark)
	canvas.draw_rect(Rect2(p.x + w - px, p.y + px, px, h - 2.0 * px), dark)
	# Píxel de brillo.
	canvas.draw_rect(Rect2(p.x + 2.0 * px, p.y + 2.0 * px, px, px), light)


## Madera: color cálido con vetas onduladas y borde oscuro biselado.
static func _draw_wood(canvas: CanvasItem, rect: Rect2, color: Color) -> void:
	var p := rect.position
	var w := rect.size.x
	var h := rect.size.y
	canvas.draw_rect(rect, color)
	# Vetas: líneas onduladas con sin().
	var grain := color.darkened(0.25)
	grain.a = color.a * 0.7
	for g in 4:
		var points := PackedVector2Array()
		var base_y: float = p.y + h * (0.2 + 0.2 * g)
		for i in 9:
			var x: float = p.x + w * (i / 8.0)
			points.append(Vector2(x, base_y + sin(i * 0.9 + g * 1.3) * h * 0.035))
		canvas.draw_polyline(points, grain, 1.5)
	# Bisel: luz arriba/izquierda, sombra abajo/derecha.
	var bevel: float = maxf(2.0, w * 0.08)
	var light := color.lightened(0.3)
	var dark := color.darkened(0.45)
	canvas.draw_rect(Rect2(p, Vector2(w, bevel)), light)
	canvas.draw_rect(Rect2(p, Vector2(bevel, h)), light)
	canvas.draw_rect(Rect2(p + Vector2(0, h - bevel), Vector2(w, bevel)), dark)
	canvas.draw_rect(Rect2(p + Vector2(w - bevel, 0), Vector2(bevel, h)), dark)
	var outline := color.darkened(0.65)
	outline.a = color.a
	canvas.draw_rect(rect, outline, false, 2.0)


## Gominolas: rectángulo muy redondeado, algo translúcido, con brillo
## elíptico blanco arriba y sombra suave.
static func _draw_jelly(canvas: CanvasItem, rect: Rect2, color: Color, alpha: float) -> void:
	var radius: float = rect.size.x * 0.36
	_round_rect(canvas, Rect2(rect.position + Vector2(0, rect.size.y * 0.06), rect.size),
		Color(0, 0, 0, 0.18 * alpha), radius)
	var body := color
	body.a = color.a * 0.88
	_round_rect(canvas, rect, body, radius)
	# Brillo: una elipse dibujada con un polígono de 20 puntos.
	var center := rect.position + Vector2(rect.size.x * 0.5, rect.size.y * 0.27)
	var radii := Vector2(rect.size.x * 0.3, rect.size.y * 0.12)
	var points := PackedVector2Array()
	for i in 20:
		var angle: float = TAU * i / 20.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	canvas.draw_colored_polygon(points, Color(1, 1, 1, 0.6 * alpha))


# --- Ayudas -------------------------------------------------------------

## Rectángulo redondeado relleno de un color.
static func _round_rect(canvas: CanvasItem, rect: Rect2, color: Color, radius: float) -> void:
	_box.bg_color = color
	_box.set_corner_radius_all(int(radius))
	canvas.draw_style_box(_box, rect)
