## Cálculo de la zona segura de la pantalla (sin nodos, se prueba con tests).
##
## Zona segura = la parte de la pantalla que no tapan el notch (la muesca o
## el agujero de la cámara frontal), las esquinas redondeadas ni las barras del
## sistema. Android la da en píxeles REALES de la pantalla (por ejemplo 1080x2400),
## pero nuestro juego se dibuja en una resolución de diseño (720x1280 escalada),
## así que hay que convertirla a coordenadas del viewport antes de usarla.
class_name SafeArea
extends RefCounted

## Margen superior mínimo (en px del viewport). Respaldo por si algún fabricante
## devuelve una zona segura incorrecta (por ejemplo, sin la muesca).
const MIN_TOP: float = 16.0


## Devuelve los márgenes (izquierda, arriba, derecha, abajo) en coordenadas del
## viewport.
##   safe:          zona segura en píxeles de pantalla (DisplayServer.get_display_safe_area()).
##   screen_size:   tamaño de la pantalla en píxeles (DisplayServer.window_get_size()).
##   viewport_size: tamaño visible del viewport en px de diseño (get_visible_rect().size).
## Si los datos no son válidos (zona vacía, p. ej. en PC o web), solo se aplica
## el mínimo de arriba.
static func compute_margins(safe: Rect2i, screen_size: Vector2i, viewport_size: Vector2) -> Vector4:
	if screen_size.x <= 0 or screen_size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return Vector4(0.0, MIN_TOP, 0.0, 0.0)
	# Cuántos px de diseño equivale cada píxel real de la pantalla.
	var kx: float = viewport_size.x / float(screen_size.x)
	var ky: float = viewport_size.y / float(screen_size.y)
	var left: float = maxf(0.0, safe.position.x * kx)
	var top: float = maxf(MIN_TOP, safe.position.y * ky)
	var right: float = maxf(0.0, (screen_size.x - safe.end.x) * kx)
	var bottom: float = maxf(0.0, (screen_size.y - safe.end.y) * ky)
	return Vector4(left, top, right, bottom)
