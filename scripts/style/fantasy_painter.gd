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
	# Un disco oscuro detrás para que la runa se lea sobre cualquier color.
	_disc(canvas, inner.get_center(), inner.size.x * 0.5, Color(0, 0, 0, 0.45))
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
	_disc(canvas, center, radius, fill)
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
	_disc(canvas, center, rect.size.x * 0.26, Color(color, color.a * 0.5))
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

## Color de cada cosa en el estilo. En Neón se usa tal cual; en los demás
## estilos, mientras no tengan dibujo propio, se mezcla con el color de texto
## del estilo para que no desentone.
static func _tint(key: String, style: ArtStyle) -> Color:
	var base: Color = COLORS.get(key, style.text_color)
	if style.painter == ArtStyle.Painter.NEON:
		return base
	return base.lerp(style.text_color, 0.35)


static func _line(canvas: CanvasItem, a: Vector2, b: Vector2, color: Color, style: ArtStyle) -> void:
	_polyline(canvas, PackedVector2Array([a, b]), color, style)


## Todos los trazos pasan por aquí: en Neón llevan un halo debajo (la misma
## línea más gruesa y transparente), que es lo que da el brillo.
static func _polyline(canvas: CanvasItem, points: PackedVector2Array, color: Color, style: ArtStyle) -> void:
	var span: float = points[0].distance_to(points[points.size() - 1])
	var width: float = clampf(span * 0.09, 2.0, 6.0)
	if style.painter == ArtStyle.Painter.NEON:
		canvas.draw_polyline(points, Color(color, color.a * 0.25), width * 2.6, true)
	canvas.draw_polyline(points, color, width, true)


static func _ring(canvas: CanvasItem, center: Vector2, radius: float, color: Color, style: ArtStyle) -> void:
	var width: float = clampf(radius * 0.18, 2.0, 5.0)
	if style.painter == ArtStyle.Painter.NEON:
		canvas.draw_arc(center, radius, 0.0, TAU, 32, Color(color, color.a * 0.25), width * 2.6, true)
	canvas.draw_arc(center, radius, 0.0, TAU, 32, color, width, true)


static func _outline(canvas: CanvasItem, box: Rect2, color: Color, style: ArtStyle) -> void:
	_polyline(canvas, PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end,
		Vector2(box.position.x, box.end.y), box.position]), color, style)


static func _dot(canvas: CanvasItem, center: Vector2, radius: float, color: Color, style: ArtStyle) -> void:
	if style.painter == ArtStyle.Painter.NEON:
		canvas.draw_circle(center, radius * 1.8, Color(color, color.a * 0.25))
	canvas.draw_circle(center, radius, color)


static func _disc(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	canvas.draw_circle(center, radius, color)


## Punto de un rectángulo dado en fracciones de su tamaño ((0,0) arriba a la
## izquierda, (1,1) abajo a la derecha). Así los símbolos escalan con la celda.
static func _at(rect: Rect2, fraction: Vector2) -> Vector2:
	return rect.position + rect.size * fraction
