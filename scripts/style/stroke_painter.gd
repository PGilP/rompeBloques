## Trazos sencillos (líneas, aros, puntos y discos) dibujados a la manera de
## cada estilo. Los usan FantasyPainter (criaturas, hechizos y runas) e
## IconPainter (iconos de la interfaz), para que todos los símbolos del juego
## se tracen igual en cada estilo.
##
## Todas las funciones son "static" y se llaman desde dentro de _draw().
class_name StrokePainter
extends RefCounted

## Cada estilo traza los símbolos a su manera. Todo dibujo de un símbolo pasa
## por polyline, ring, dot y disc, así que basta con que estas cuatro
## funciones sepan pintar en cada estilo:
##   Neón:      línea brillante con un halo transparente debajo.
##   Pastel:    trazo suave y redondeado, sin halo, colores apagados.
##   Píxel:     todo hecho con cuadraditos alineados a una rejilla.
##   Madera:    tallado: un surco oscuro con un filo de luz debajo.
##   Gominolas: trazo grueso de caramelo con un reflejo blanco encima.


static func line(canvas: CanvasItem, a: Vector2, b: Vector2, color: Color, style: ArtStyle) -> void:
	polyline(canvas, PackedVector2Array([a, b]), color, style)


## Grosor del trazo para un conjunto de puntos: proporcional al tamaño de la
## figura (su caja), con un mínimo y un máximo.
static func stroke_width(points: PackedVector2Array) -> float:
	var box := Rect2(points[0], Vector2.ZERO)
	for p in points:
		box = box.expand(p)
	return clampf(maxf(box.size.x, box.size.y) * 0.09, 2.0, 6.0)


static func polyline(canvas: CanvasItem, points: PackedVector2Array, color: Color, style: ArtStyle) -> void:
	var width: float = stroke_width(points)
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
				pixel_segment(canvas, points[i], points[i + 1], px, color)
		ArtStyle.Painter.WOOD:
			# Filo de luz un píxel por debajo y el surco oscuro encima.
			canvas.draw_polyline(shifted(points, Vector2(1, 1)), Color(1, 0.95, 0.85, 0.45), width, true)
			canvas.draw_polyline(points, color.darkened(0.3), width, true)
		ArtStyle.Painter.JELLY:
			canvas.draw_polyline(points, color, width * 1.5, true)
			canvas.draw_polyline(shifted(points, Vector2(-width * 0.3, -width * 0.3)), Color(1, 1, 1, 0.45),
				width * 0.45, true)


static func ring(canvas: CanvasItem, center: Vector2, radius: float, color: Color, style: ArtStyle) -> void:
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
				canvas.draw_rect(Rect2(snap(p - Vector2(px, px) / 2.0, px), Vector2(px, px)), color)
		ArtStyle.Painter.WOOD:
			canvas.draw_arc(center + Vector2(1, 1), radius, 0.0, TAU, 32, Color(1, 0.95, 0.85, 0.45), width, true)
			canvas.draw_arc(center, radius, 0.0, TAU, 32, color.darkened(0.3), width, true)
		ArtStyle.Painter.JELLY:
			canvas.draw_arc(center, radius, 0.0, TAU, 32, color, width * 1.5, true)
			canvas.draw_arc(center, radius - width * 0.3, PI * 1.1, PI * 1.6, 8, Color(1, 1, 1, 0.5), width * 0.5, true)
		_:
			canvas.draw_arc(center, radius, 0.0, TAU, 32, color, width * 1.2, true)


static func outline(canvas: CanvasItem, box: Rect2, color: Color, style: ArtStyle) -> void:
	polyline(canvas, PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end,
		Vector2(box.position.x, box.end.y), box.position]), color, style)


static func dot(canvas: CanvasItem, center: Vector2, radius: float, color: Color, style: ArtStyle) -> void:
	match style.painter:
		ArtStyle.Painter.NEON:
			canvas.draw_circle(center, radius * 1.8, Color(color, color.a * 0.25))
			canvas.draw_circle(center, radius, color)
		ArtStyle.Painter.PIXEL:
			var side: float = maxf(2.0, roundf(radius * 2.0))
			canvas.draw_rect(Rect2(snap(center - Vector2(side, side) / 2.0, 2.0), Vector2(side, side)), color)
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
static func disc(canvas: CanvasItem, center: Vector2, radius: float, color: Color, style: ArtStyle = null) -> void:
	if style != null and style.painter == ArtStyle.Painter.PIXEL:
		var r: float = roundf(radius)
		var cut: float = roundf(radius * 0.4)
		canvas.draw_rect(Rect2(center + Vector2(-r + cut, -r), Vector2(2.0 * (r - cut), 2.0 * r)), color)
		canvas.draw_rect(Rect2(center + Vector2(-r, -r + cut), Vector2(2.0 * r, 2.0 * (r - cut))), color)
		return
	canvas.draw_circle(center, radius, color)


## Segmento de Píxel: cuadraditos de lado "px" a lo largo de la línea,
## alineados a una rejilla de "px" para que se vea como un dibujo de píxeles.
static func pixel_segment(canvas: CanvasItem, a: Vector2, b: Vector2, px: float, color: Color) -> void:
	var steps: int = maxi(1, int(a.distance_to(b) / px))
	for i in steps + 1:
		var p: Vector2 = a.lerp(b, float(i) / steps)
		canvas.draw_rect(Rect2(snap(p - Vector2(px, px) / 2.0, px), Vector2(px, px)), color)


## Ajusta un punto a una rejilla de lado "step".
static func snap(p: Vector2, step: float) -> Vector2:
	return (p / step).floor() * step


## Copia de unos puntos desplazados.
static func shifted(points: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	var result := PackedVector2Array()
	for p in points:
		result.append(p + offset)
	return result


## Punto de un rectángulo dado en fracciones de su tamaño ((0,0) arriba a la
## izquierda, (1,1) abajo a la derecha). Así los símbolos escalan con la celda.
static func at(rect: Rect2, fraction: Vector2) -> Vector2:
	return rect.position + rect.size * fraction
