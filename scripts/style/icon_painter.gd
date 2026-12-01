## Dibuja los iconos de la interfaz: corona (récord), pausa, seguir (play),
## leyenda (libro), casa (menú) y jugar otra vez (flecha circular).
##
## Como el resto del juego, sin imágenes: cada icono es una o varias FIGURAS
## rellenas (polígonos) más algún trazo. Cada estilo los remata a su manera
## (ver _shape): en Neón brillan, en Píxel se hacen de cuadraditos, en Madera
## van tallados y en Gominolas llevan un reflejo. Los trazos sueltos (la flecha
## circular) usan StrokePainter, igual que los dibujos de fantasía.
##
## Todas las funciones son "static" y se llaman desde dentro de _draw(), por
## ejemplo IconPainter.draw_icon(self, rect, "crown", style, color).
class_name IconPainter
extends RefCounted

## Ids de los iconos que se saben dibujar.
const ICONS: Array[String] = ["crown", "pause", "play", "book", "home", "replay"]

## En Píxel los iconos se dibujan en una rejilla de este número de cuadraditos
## de lado, como un sprite de consola antigua.
const PIXEL_GRID: int = 12


# --- Lo que se usa desde fuera ------------------------------------------------

## Color con el que se dibuja un icono si nadie dice otro: la corona va con el
## color de acento del estilo (dorado en Neón) y el resto con el de los textos.
static func default_color(id: String, style: ArtStyle) -> Color:
	return style.accent_color if id == "crown" else style.text_color


## Dibuja el icono "id" dentro de "rect" (se usa el cuadrado centrado).
static func draw_icon(canvas: CanvasItem, rect: Rect2, id: String, style: ArtStyle, color: Color) -> void:
	# Los iconos se diseñan en un cuadrado; si el hueco no lo es, se centra.
	var side: float = minf(rect.size.x, rect.size.y)
	var box := Rect2(rect.get_center() - Vector2(side, side) / 2.0, Vector2(side, side))
	match id:
		"crown":
			_crown(canvas, box, color, style)
		"pause":
			_shape(canvas, box, _rect_points(box, Vector2(0.24, 0.2), Vector2(0.42, 0.8)), color, style)
			_shape(canvas, box, _rect_points(box, Vector2(0.58, 0.2), Vector2(0.76, 0.8)), color, style)
		"play":
			_shape(canvas, box, _points(box, [Vector2(0.28, 0.16), Vector2(0.84, 0.5), Vector2(0.28, 0.84)]), color, style)
		"book":
			_book(canvas, box, color, style)
		"home":
			_home(canvas, box, color, style)
		"replay":
			_replay(canvas, box, color, style)


# --- Cada icono ---------------------------------------------------------------

## Corona de tres puntas con una bolita en cada punta y una banda abajo.
static func _crown(canvas: CanvasItem, box: Rect2, color: Color, style: ArtStyle) -> void:
	var body := _points(box, [Vector2(0.12, 0.8), Vector2(0.12, 0.32), Vector2(0.32, 0.54), Vector2(0.5, 0.2),
		Vector2(0.68, 0.54), Vector2(0.88, 0.32), Vector2(0.88, 0.8)])
	_shape(canvas, box, body, color, style)
	for tip in [Vector2(0.12, 0.26), Vector2(0.5, 0.14), Vector2(0.88, 0.26)]:
		StrokePainter.dot(canvas, StrokePainter.at(box, tip), box.size.x * 0.065, color, style)
	# La banda de abajo, un poco más oscura, para que se lea como corona.
	_shape(canvas, box, _rect_points(box, Vector2(0.12, 0.68), Vector2(0.88, 0.8)), color.darkened(0.25), style)


## Libro abierto: dos páginas inclinadas que se juntan en el lomo.
static func _book(canvas: CanvasItem, box: Rect2, color: Color, style: ArtStyle) -> void:
	# El hueco del lomo es de una celda de Píxel como mínimo, para que se vea.
	_shape(canvas, box, _points(box, [Vector2(0.08, 0.24), Vector2(0.44, 0.3), Vector2(0.44, 0.84),
		Vector2(0.08, 0.78)]), color, style)
	_shape(canvas, box, _points(box, [Vector2(0.56, 0.3), Vector2(0.92, 0.24), Vector2(0.92, 0.78),
		Vector2(0.56, 0.84)]), color, style)


## Casa: tejado en pico y cuerpo, con la puerta en un tono más oscuro.
static func _home(canvas: CanvasItem, box: Rect2, color: Color, style: ArtStyle) -> void:
	_shape(canvas, box, _points(box, [Vector2(0.1, 0.5), Vector2(0.5, 0.14), Vector2(0.9, 0.5),
		Vector2(0.78, 0.5), Vector2(0.78, 0.86), Vector2(0.22, 0.86), Vector2(0.22, 0.5)]), color, style)
	_shape(canvas, box, _rect_points(box, Vector2(0.42, 0.6), Vector2(0.58, 0.86)), color.darkened(0.45), style)


## Flecha circular: casi una vuelta entera, con la punta al final.
static func _replay(canvas: CanvasItem, box: Rect2, color: Color, style: ArtStyle) -> void:
	var center := box.get_center()
	var radius: float = box.size.x * 0.3
	var arc := PackedVector2Array()
	var steps: int = 20
	# De -60 a 240 grados (en Godot el ángulo crece en el sentido del reloj).
	for i in steps + 1:
		var angle: float = deg_to_rad(-60.0 + 300.0 * i / steps)
		arc.append(center + Vector2.from_angle(angle) * radius)
	if style.painter == ArtStyle.Painter.PIXEL:
		_pixel_arc(canvas, box, center, radius, color)
	else:
		StrokePainter.polyline(canvas, arc, color, style)
	# Punta de flecha al principio del arco, apuntando hacia donde "gira".
	var start: Vector2 = arc[0]
	var dir: Vector2 = (arc[0] - arc[1]).normalized()
	var side := Vector2(-dir.y, dir.x)
	# En Píxel la punta tiene que cubrir varias celdas de la rejilla para verse.
	var size: float = box.size.x * (0.26 if style.painter == ArtStyle.Painter.PIXEL else 0.17)
	_shape(canvas, box, PackedVector2Array([start + dir * size, start + side * size * 0.8,
		start - side * size * 0.8]), color, style)


# --- Figuras según el estilo --------------------------------------------------

## Rellena una figura y la remata según el estilo:
##   Neón:      relleno tenue con un borde brillante (con halo).
##   Pastel:    relleno liso, sin borde.
##   Píxel:     hecha de cuadraditos de una rejilla de PIXEL_GRID x PIXEL_GRID.
##   Madera:    relleno con un surco tallado alrededor.
##   Gominolas: relleno con un reflejo blanco arriba.
static func _shape(canvas: CanvasItem, box: Rect2, points: PackedVector2Array, color: Color, style: ArtStyle) -> void:
	match style.painter:
		ArtStyle.Painter.NEON:
			canvas.draw_colored_polygon(points, Color(color, color.a * 0.35))
			StrokePainter.polyline(canvas, _closed(points), color, style)
		ArtStyle.Painter.PIXEL:
			_pixel_fill(canvas, box, points, color)
		ArtStyle.Painter.WOOD:
			canvas.draw_colored_polygon(points, color)
			StrokePainter.polyline(canvas, _closed(points), color, style)
		ArtStyle.Painter.JELLY:
			canvas.draw_colored_polygon(points, color)
			var top: Rect2 = _bounds(points)
			var shine := Rect2(top.position + top.size * Vector2(0.15, 0.08), top.size * Vector2(0.35, 0.12))
			if Geometry2D.is_point_in_polygon(shine.get_center(), points):
				canvas.draw_rect(shine, Color(1, 1, 1, 0.45))
		_:
			canvas.draw_colored_polygon(points, color)


## Relleno de Píxel: se pinta cada cuadradito de la rejilla cuyo centro cae
## dentro de la figura.
static func _pixel_fill(canvas: CanvasItem, box: Rect2, points: PackedVector2Array, color: Color) -> void:
	var px: float = box.size.x / PIXEL_GRID
	for gy in PIXEL_GRID:
		for gx in PIXEL_GRID:
			var cell := Rect2(box.position + Vector2(gx, gy) * px, Vector2(px, px))
			if Geometry2D.is_point_in_polygon(cell.get_center(), points):
				canvas.draw_rect(cell, color)


## Arco de Píxel: las celdas de la rejilla por las que pasa el arco, sin huecos
## (se recorre en pasos de media celda).
static func _pixel_arc(canvas: CanvasItem, box: Rect2, center: Vector2, radius: float, color: Color) -> void:
	var px: float = box.size.x / PIXEL_GRID
	var filled: Dictionary = {}
	var steps: int = int(deg_to_rad(300.0) * radius / (px * 0.5))
	for i in steps + 1:
		var angle: float = deg_to_rad(-60.0 + 300.0 * i / steps)
		var p: Vector2 = center + Vector2.from_angle(angle) * radius - box.position
		var cell := Vector2i(floori(p.x / px), floori(p.y / px))
		if not filled.has(cell):
			filled[cell] = true
			canvas.draw_rect(Rect2(box.position + Vector2(cell) * px, Vector2(px, px)), color)


# --- Ayudas -------------------------------------------------------------------

## Puntos de un polígono dados en fracciones del cuadrado del icono.
static func _points(box: Rect2, fractions: Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for f in fractions:
		result.append(StrokePainter.at(box, f))
	return result


## Rectángulo (como polígono) entre dos esquinas dadas en fracciones.
static func _rect_points(box: Rect2, from: Vector2, to: Vector2) -> PackedVector2Array:
	return _points(box, [from, Vector2(to.x, from.y), to, Vector2(from.x, to.y)])


## Los mismos puntos con el primero repetido al final, para cerrar el borde.
static func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var result := points.duplicate()
	result.append(points[0])
	return result


## Caja que envuelve unos puntos.
static func _bounds(points: PackedVector2Array) -> Rect2:
	var box := Rect2(points[0], Vector2.ZERO)
	for p in points:
		box = box.expand(p)
	return box
