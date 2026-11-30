## Dibuja lo del modo fantasía: criaturas, piedra, hechizos y runas.
##
## Va aparte de BlockPainter para no mezclar: aquel pinta los bloques de las
## piezas y este, lo que se pone encima. Cada cosa se dibuja como un bloque
## del estilo (con el color neutro) y un SÍMBOLO encima hecho con líneas y
## polígonos sencillos, sin imágenes. Los trazos cambian según el estilo (ver
## _polyline, _ring y _dot): en Neón llevan halo, que es lo que los hace brillar.
##
## Todas las funciones son "static": se llaman sin crear un objeto, por
## ejemplo FantasyPainter.draw_creature(self, rect, creature, style), siempre
## desde dentro de _draw() de un nodo (Godot solo deja dibujar ahí).
class_name FantasyPainter
extends RefCounted

## Color de cada cosa en Neón (en otros estilos se adapta, ver _tint).
const COLORS: Dictionary = {
	"golem": Color("ffb347"),
	"slime": Color("39ff14"),
	"clock": Color("ff3b5c"),
	"chest": Color("ffd700"),
	"stone": Color("b0b6be"),
	"bomb": Color("ff5e5e"),
	"ray": Color("7df9ff"),
	"frost": Color("a0e9ff"),
	"purify": Color("fff6c8"),
	"gold": Color("ffd700"),
	"cross": Color("ff7bf5"),
	"fire": Color("ff7a00"),
	"time": Color("b388ff"),
}


# --- Lo que se usa desde fuera ------------------------------------------------

## Una criatura en su celda: {"type", "hits", "count", "mimic"} (ver FantasyState).
static func draw_creature(canvas: CanvasItem, rect: Rect2, creature: Dictionary, style: ArtStyle) -> void:
	BlockPainter.draw_family_block(canvas, rect, PieceCatalog.Family.NEUTRAL, style)
	var type: String = creature["type"]
	var color := _tint(type, style)
	match type:
		FantasyState.GOLEM:
			_glyph_golem(canvas, rect, color, style, creature["hits"] > 0)
		FantasyState.SLIME:
			_glyph_slime(canvas, rect, color, style)
		FantasyState.CLOCK:
			_glyph_clock(canvas, rect, color, style, creature["count"])
		FantasyState.CHEST:
			_glyph_chest(canvas, rect, color, style, creature["mimic"])


## Piedra: bloque gris con piedrecitas; agrietada si ya recibió un golpe.
static func draw_stone(canvas: CanvasItem, rect: Rect2, hits: int, style: ArtStyle) -> void:
	BlockPainter.draw_family_block(canvas, rect, PieceCatalog.Family.NEUTRAL, style)
	var color := _tint("stone", style)
	for p in [Vector2(0.3, 0.3), Vector2(0.65, 0.45), Vector2(0.4, 0.7)]:
		_dot(canvas, _at(rect, p), rect.size.x * 0.07, color, style)
	if hits > 0:
		_crack(canvas, rect, color, style)


## Un hechizo (en el hueco mágico o mientras se arrastra). "vertical" solo
## importa para el Rayo: dibuja su flecha en esa dirección.
static func draw_spell(canvas: CanvasItem, rect: Rect2, spell: String, vertical: bool, style: ArtStyle) -> void:
	BlockPainter.draw_family_block(canvas, rect, PieceCatalog.Family.NEUTRAL, style)
	var color := _tint(spell, style)
	match spell:
		FantasyState.BOMB:
			_glyph_bomb(canvas, rect, color, style)
		FantasyState.RAY:
			_glyph_ray(canvas, rect, color, style, vertical)
		FantasyState.FROST:
			_glyph_frost(canvas, rect, color, style)
		FantasyState.PURIFY:
			_glyph_purify(canvas, rect, color, style)


## Una runa encima de un bloque normal (que ya está pintado debajo). Se dibuja
## más pequeña, en el centro, para que se vea el color del bloque alrededor.
static func draw_rune(canvas: CanvasItem, rect: Rect2, rune: String, style: ArtStyle) -> void:
	var inner := rect.grow(-rect.size.x * 0.2)
	var color := _tint(rune, style)
	# Un disco detrás para que la runa se lea sobre cualquier color: oscuro en
	# Neón y Píxel, y claro en Pastel, Gominolas y Madera (en Madera la runa es
	# un surco oscuro tallado y sobre un disco oscuro no se vería).
	var light_style: bool = style.painter in [ArtStyle.Painter.PASTEL, ArtStyle.Painter.JELLY, ArtStyle.Painter.WOOD]
	var backdrop := Color(1, 1, 1, 0.6) if light_style else Color(0, 0, 0, 0.45)
	_disc(canvas, inner.get_center(), inner.size.x * 0.5, backdrop, style)
	match rune:
		FantasyState.GOLD:
			_ring(canvas, inner.get_center(), inner.size.x * 0.34, color, style)
			_dot(canvas, inner.get_center(), inner.size.x * 0.12, color, style)
		FantasyState.CROSS:
			_line(canvas, _at(inner, Vector2(0.5, 0.15)), _at(inner, Vector2(0.5, 0.85)), color, style)
			_line(canvas, _at(inner, Vector2(0.15, 0.5)), _at(inner, Vector2(0.85, 0.5)), color, style)
		FantasyState.FIRE:
			_glyph_flame(canvas, inner, color, style)
		FantasyState.TIME:
			_glyph_hourglass(canvas, inner, color, style)


# --- Símbolos ---------------------------------------------------------------

static func _glyph_golem(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle, cracked: bool) -> void:
	# Cara de piedra: ceño, dos ojos y una boca recta.
	_line(canvas, _at(rect, Vector2(0.22, 0.3)), _at(rect, Vector2(0.78, 0.3)), color, style)
	_dot(canvas, _at(rect, Vector2(0.35, 0.45)), rect.size.x * 0.07, color, style)
	_dot(canvas, _at(rect, Vector2(0.65, 0.45)), rect.size.x * 0.07, color, style)
	_line(canvas, _at(rect, Vector2(0.32, 0.7)), _at(rect, Vector2(0.68, 0.7)), color, style)
	if cracked:
		_crack(canvas, rect, color, style)


static func _glyph_slime(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle) -> void:
	# Gota: un círculo abajo y un triángulo encima.
	var center := _at(rect, Vector2(0.5, 0.6))
	var radius: float = rect.size.x * 0.24
	var points := PackedVector2Array([_at(rect, Vector2(0.5, 0.15)), center + Vector2(radius * 0.92, -radius * 0.4),
		center + Vector2(-radius * 0.92, -radius * 0.4)])
	var fill := color
	fill.a *= 0.55
	canvas.draw_colored_polygon(points, fill)
	_disc(canvas, center, radius, fill, style)
	_ring(canvas, center, radius, color, style)


static func _glyph_clock(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle, count: int) -> void:
	# Esfera y, en el centro, el número de turnos que le quedan (bien grande).
	var center := rect.get_center()
	_ring(canvas, center, rect.size.x * 0.36, color, style)
	var font: Font = ThemeDB.fallback_font
	var font_size: int = int(rect.size.y * 0.42)
	var text := str(count)
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	canvas.draw_string(font, center + Vector2(-width / 2.0, font_size * 0.35), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


static func _glyph_chest(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle, mimic: bool) -> void:
	# Cofre: caja, tapa y cerradura.
	var box := Rect2(_at(rect, Vector2(0.18, 0.3)), rect.size * Vector2(0.64, 0.48))
	_outline(canvas, box, color, style)
	_line(canvas, _at(rect, Vector2(0.18, 0.48)), _at(rect, Vector2(0.82, 0.48)), color, style)
	_dot(canvas, _at(rect, Vector2(0.5, 0.58)), rect.size.x * 0.05, color, style)
	if mimic:
		# El detalle del mímico: dos dientecillos asomando bajo la tapa.
		for x in [0.34, 0.62]:
			var tooth := PackedVector2Array([_at(rect, Vector2(x, 0.49)), _at(rect, Vector2(x + 0.06, 0.49)),
				_at(rect, Vector2(x + 0.03, 0.56))])
			canvas.draw_colored_polygon(tooth, Color.WHITE)


static func _glyph_bomb(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle) -> void:
	var center := _at(rect, Vector2(0.46, 0.58))
	_disc(canvas, center, rect.size.x * 0.26, Color(color, color.a * 0.5), style)
	_ring(canvas, center, rect.size.x * 0.26, color, style)
	_line(canvas, _at(rect, Vector2(0.62, 0.36)), _at(rect, Vector2(0.76, 0.2)), color, style)
	_dot(canvas, _at(rect, Vector2(0.78, 0.18)), rect.size.x * 0.05, Color("fff27a"), style)


static func _glyph_ray(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle, vertical: bool) -> void:
	# Relámpago en el centro y flechas en los extremos según la dirección.
	var bolt := PackedVector2Array([_at(rect, Vector2(0.56, 0.18)), _at(rect, Vector2(0.38, 0.52)),
		_at(rect, Vector2(0.54, 0.52)), _at(rect, Vector2(0.42, 0.84))])
	_polyline(canvas, bolt, color, style)
	var a := Vector2(0.5, 0.06) if vertical else Vector2(0.06, 0.5)
	var b := Vector2(0.5, 0.94) if vertical else Vector2(0.94, 0.5)
	_arrow_head(canvas, rect, a, b, color, style)
	_arrow_head(canvas, rect, b, a, color, style)


static func _glyph_frost(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle) -> void:
	# Copo: tres líneas que se cruzan en el centro.
	var center := rect.get_center()
	var r: float = rect.size.x * 0.32
	for i in 3:
		var angle: float = PI / 2.0 + i * PI / 3.0
		var offset := Vector2(cos(angle), sin(angle)) * r
		_line(canvas, center - offset, center + offset, color, style)


static func _glyph_purify(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle) -> void:
	# Destello de 4 puntas.
	var c := rect.get_center()
	var r: float = rect.size.x * 0.34
	var s: float = r * 0.28
	var star := PackedVector2Array([c + Vector2(0, -r), c + Vector2(s, -s), c + Vector2(r, 0), c + Vector2(s, s),
		c + Vector2(0, r), c + Vector2(-s, s), c + Vector2(-r, 0), c + Vector2(-s, -s)])
	canvas.draw_colored_polygon(star, Color(color, color.a * 0.6))
	star.append(star[0])
	_polyline(canvas, star, color, style)


static func _glyph_flame(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle) -> void:
	var flame := PackedVector2Array([_at(rect, Vector2(0.5, 0.12)), _at(rect, Vector2(0.78, 0.6)),
		_at(rect, Vector2(0.62, 0.86)), _at(rect, Vector2(0.38, 0.86)), _at(rect, Vector2(0.22, 0.6))])
	canvas.draw_colored_polygon(flame, Color(color, color.a * 0.6))
	flame.append(flame[0])
	_polyline(canvas, flame, color, style)


static func _glyph_hourglass(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle) -> void:
	var glass := PackedVector2Array([_at(rect, Vector2(0.25, 0.15)), _at(rect, Vector2(0.75, 0.15)),
		_at(rect, Vector2(0.25, 0.85)), _at(rect, Vector2(0.75, 0.85)), _at(rect, Vector2(0.25, 0.15))])
	_polyline(canvas, glass, color, style)


static func _crack(canvas: CanvasItem, rect: Rect2, color: Color, style: ArtStyle) -> void:
	var crack := PackedVector2Array([_at(rect, Vector2(0.62, 0.08)), _at(rect, Vector2(0.48, 0.32)),
		_at(rect, Vector2(0.6, 0.5)), _at(rect, Vector2(0.44, 0.74)), _at(rect, Vector2(0.52, 0.92))])
	_polyline(canvas, crack, color.darkened(0.2), style)


static func _arrow_head(canvas: CanvasItem, rect: Rect2, tip: Vector2, from: Vector2, color: Color, style: ArtStyle) -> void:
	var dir := (tip - from).normalized()
	var side := Vector2(-dir.y, dir.x)
	var p := _at(rect, tip)
	var size: float = rect.size.x * 0.12
	var back := p - dir * size
	canvas.draw_colored_polygon(PackedVector2Array([p, back + side * size * 0.7, back - side * size * 0.7]), color)


# --- Trazos según el estilo ---------------------------------------------------

## Cada estilo traza los símbolos a su manera. Todo dibujo de un símbolo pasa
## por _polyline, _ring, _dot y _disc, así que basta con que estas cuatro
## funciones sepan pintar en cada estilo:
##   Neón:      línea brillante con un halo transparente debajo.
##   Pastel:    trazo suave y redondeado, sin halo, colores apagados.
##   Píxel:     todo hecho con cuadraditos alineados a una rejilla.
##   Madera:    tallado: un surco oscuro con un filo de luz debajo.
##   Gominolas: trazo grueso de caramelo con un reflejo blanco encima.

## Color de cada cosa según el estilo: la misma "idea" de color (el limo
## verde, el fuego naranja...) adaptada a la paleta de cada estilo.
static func _tint(key: String, style: ArtStyle) -> Color:
	var base: Color = COLORS.get(key, style.text_color)
	# En los estilos de bloque neutro claro (Pastel, Madera y Gominolas), los
	# colores muy claros (la Escarcha, Purificar...) se oscurecen para que
	# contrasten. En Neón y Píxel el bloque es oscuro o medio y no hace falta.
	var light_block: bool = style.painter in [ArtStyle.Painter.PASTEL, ArtStyle.Painter.WOOD, ArtStyle.Painter.JELLY]
	if light_block and base.get_luminance() > 0.55:
		base = base.darkened(0.4)
	match style.painter:
		ArtStyle.Painter.PASTEL:
			# Algo más apagado y oscuro, como el resto del estilo.
			return Color.from_hsv(base.h, base.s * 0.75, minf(base.v, 0.6))
		ArtStyle.Painter.PIXEL:
			return base   # colores vivos de consola antigua
		ArtStyle.Painter.WOOD:
			# Tonos tierra: se mezclan con un marrón oscuro.
			return base.lerp(Color("4a2c14"), 0.3)
		ArtStyle.Painter.JELLY:
			return Color.from_hsv(base.h, minf(base.s * 1.1, 1.0), minf(base.v * 1.05, 1.0))
	return base


static func _line(canvas: CanvasItem, a: Vector2, b: Vector2, color: Color, style: ArtStyle) -> void:
	_polyline(canvas, PackedVector2Array([a, b]), color, style)


## Grosor del trazo para un conjunto de puntos: proporcional al tamaño de la
## figura (su caja), con un mínimo y un máximo.
static func _stroke_width(points: PackedVector2Array) -> float:
	var box := Rect2(points[0], Vector2.ZERO)
	for p in points:
		box = box.expand(p)
	return clampf(maxf(box.size.x, box.size.y) * 0.09, 2.0, 6.0)


static func _polyline(canvas: CanvasItem, points: PackedVector2Array, color: Color, style: ArtStyle) -> void:
	var width: float = _stroke_width(points)
	match style.painter:
		ArtStyle.Painter.NEON:
			canvas.draw_polyline(points, Color(color, color.a * 0.25), width * 2.6, true)
			canvas.draw_polyline(points, color, width, true)
		ArtStyle.Painter.PASTEL:
			canvas.draw_polyline(points, color, width * 1.2, true)
			# Puntas redondeadas: un círculo en cada vértice.
			for p in points:
				canvas.draw_circle(p, width * 0.6, color)
		ArtStyle.Painter.PIXEL:
			var px: float = maxf(2.0, roundf(width))
			for i in points.size() - 1:
				_pixel_segment(canvas, points[i], points[i + 1], px, color)
		ArtStyle.Painter.WOOD:
			# Filo de luz un píxel por debajo y el surco oscuro encima.
			canvas.draw_polyline(_shifted(points, Vector2(1, 1)), Color(1, 0.95, 0.85, 0.45), width, true)
			canvas.draw_polyline(points, color.darkened(0.3), width, true)
		ArtStyle.Painter.JELLY:
			canvas.draw_polyline(points, color, width * 1.5, true)
			canvas.draw_polyline(_shifted(points, Vector2(-width * 0.3, -width * 0.3)), Color(1, 1, 1, 0.45),
				width * 0.45, true)


static func _ring(canvas: CanvasItem, center: Vector2, radius: float, color: Color, style: ArtStyle) -> void:
	var width: float = clampf(radius * 0.18, 2.0, 5.0)
	match style.painter:
		ArtStyle.Painter.NEON:
			canvas.draw_arc(center, radius, 0.0, TAU, 32, Color(color, color.a * 0.25), width * 2.6, true)
			canvas.draw_arc(center, radius, 0.0, TAU, 32, color, width, true)
		ArtStyle.Painter.PIXEL:
			# Aro de cuadraditos: puntos del círculo ajustados a la rejilla.
			var px: float = maxf(2.0, roundf(width))
			var steps: int = maxi(12, int(TAU * radius / px))
			for i in steps:
				var p: Vector2 = center + Vector2.from_angle(TAU * i / steps) * radius
				canvas.draw_rect(Rect2(_snap(p - Vector2(px, px) / 2.0, px), Vector2(px, px)), color)
		ArtStyle.Painter.WOOD:
			canvas.draw_arc(center + Vector2(1, 1), radius, 0.0, TAU, 32, Color(1, 0.95, 0.85, 0.45), width, true)
			canvas.draw_arc(center, radius, 0.0, TAU, 32, color.darkened(0.3), width, true)
		ArtStyle.Painter.JELLY:
			canvas.draw_arc(center, radius, 0.0, TAU, 32, color, width * 1.5, true)
			canvas.draw_arc(center, radius - width * 0.3, PI * 1.1, PI * 1.6, 8, Color(1, 1, 1, 0.5), width * 0.5, true)
		_:
			canvas.draw_arc(center, radius, 0.0, TAU, 32, color, width * 1.2, true)


static func _outline(canvas: CanvasItem, box: Rect2, color: Color, style: ArtStyle) -> void:
	_polyline(canvas, PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end,
		Vector2(box.position.x, box.end.y), box.position]), color, style)


static func _dot(canvas: CanvasItem, center: Vector2, radius: float, color: Color, style: ArtStyle) -> void:
	match style.painter:
		ArtStyle.Painter.NEON:
			canvas.draw_circle(center, radius * 1.8, Color(color, color.a * 0.25))
			canvas.draw_circle(center, radius, color)
		ArtStyle.Painter.PIXEL:
			var side: float = maxf(2.0, roundf(radius * 2.0))
			canvas.draw_rect(Rect2(_snap(center - Vector2(side, side) / 2.0, 2.0), Vector2(side, side)), color)
		ArtStyle.Painter.WOOD:
			canvas.draw_circle(center + Vector2(1, 1), radius, Color(1, 0.95, 0.85, 0.45))
			canvas.draw_circle(center, radius, color.darkened(0.3))
		ArtStyle.Painter.JELLY:
			canvas.draw_circle(center, radius * 1.2, color)
			canvas.draw_circle(center - Vector2(radius, radius) * 0.4, radius * 0.4, Color(1, 1, 1, 0.6))
		_:
			canvas.draw_circle(center, radius, color)


## Disco relleno (el cuerpo de la gota de limo o de la bomba, el fondo de las
## runas). En Píxel es un cuadrado con las esquinas recortadas.
static func _disc(canvas: CanvasItem, center: Vector2, radius: float, color: Color, style: ArtStyle = null) -> void:
	if style != null and style.painter == ArtStyle.Painter.PIXEL:
		var r: float = roundf(radius)
		var cut: float = roundf(radius * 0.4)
		canvas.draw_rect(Rect2(center + Vector2(-r + cut, -r), Vector2(2.0 * (r - cut), 2.0 * r)), color)
		canvas.draw_rect(Rect2(center + Vector2(-r, -r + cut), Vector2(2.0 * r, 2.0 * (r - cut))), color)
		return
	canvas.draw_circle(center, radius, color)


## Segmento de Píxel: cuadraditos de lado "px" a lo largo de la línea,
## alineados a una rejilla de "px" para que se vea como un dibujo de píxeles.
static func _pixel_segment(canvas: CanvasItem, a: Vector2, b: Vector2, px: float, color: Color) -> void:
	var steps: int = maxi(1, int(a.distance_to(b) / px))
	for i in steps + 1:
		var p: Vector2 = a.lerp(b, float(i) / steps)
		canvas.draw_rect(Rect2(_snap(p - Vector2(px, px) / 2.0, px), Vector2(px, px)), color)


## Ajusta un punto a una rejilla de lado "step".
static func _snap(p: Vector2, step: float) -> Vector2:
	return (p / step).floor() * step


## Copia de unos puntos desplazados.
static func _shifted(points: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	var result := PackedVector2Array()
	for p in points:
		result.append(p + offset)
	return result


## Punto de un rectángulo dado en fracciones de su tamaño ((0,0) arriba a la
## izquierda, (1,1) abajo a la derecha). Así los símbolos escalan con la celda.
static func _at(rect: Rect2, fraction: Vector2) -> Vector2:
	return rect.position + rect.size * fraction
