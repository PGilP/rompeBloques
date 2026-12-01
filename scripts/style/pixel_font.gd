## Letra de píxeles del estilo Pixel art, creada por código (sin ficheros de
## fuente: el proyecto no usa recursos externos).
##
## Cada letra se describe como una cuadrícula de 5 columnas por 7 filas ('#' =
## píxel encendido). Con esas cuadrículas se pinta una imagen (el "atlas") y se
## construye una FontFile de mapa de bits: Godot la usa como cualquier otra
## letra en Labels, botones y draw_string.
##
## Medidas, en "píxeles de letra" (cada uno es un cuadrado de UNIT texels):
## - 2 filas arriba para tildes y la virgulilla de la Ñ, y 7 para la letra.
## - 2 filas más por debajo de la línea base como interlineado.
## - Cada letra avanza 6 columnas (5 de dibujo y 1 de separación).
class_name PixelFont
extends RefCounted

## Texels por píxel de letra. Se dibuja grande y Godot la reduce al tamaño
## pedido: al reducir, los bordes siguen nítidos (al ampliar se emborronarían).
const UNIT: int = 8
## Filas de la letra, filas de acentos encima y filas de interlineado debajo.
const ROWS: int = 7
const ACCENT_ROWS: int = 2
const DESCENT_ROWS: int = 2
## Columnas de dibujo y avance (dibujo + separación) de cada letra.
const COLS: int = 5
const ADVANCE_COLS: int = 6
## Tamaño (alto de línea) para el que está hecha la fuente: Godot escala a
## partir de él. 11 filas × 8 texels = 88.
const FIXED_SIZE: int = (ACCENT_ROWS + ROWS + DESCENT_ROWS) * UNIT
## Letras por fila del atlas y hueco entre ellas (evita que se toquen al
## filtrar la textura).
const ATLAS_COLUMNS: int = 12
const ATLAS_PADDING: int = 4

## Las letras sin acento: 7 filas de 5 columnas.
const GLYPHS: Dictionary = {
	"A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
	"C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
	"D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
	"E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
	"F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
	"G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".####"],
	"H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"I": [".###.", "..#..", "..#..", "..#..", "..#..", "..#..", ".###."],
	"J": ["..###", "...#.", "...#.", "...#.", "#..#.", "#..#.", ".##.."],
	"K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
	"L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
	"M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
	"N": ["#...#", "#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#"],
	"O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
	"Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
	"R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
	"S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
	"T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
	"U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"V": ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
	"W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "#.#.#", ".#.#."],
	"X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
	"Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
	"Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
	"0": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
	"2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
	"3": ["####.", "....#", "....#", ".###.", "....#", "....#", "####."],
	"4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
	"5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
	"6": [".###.", "#....", "#....", "####.", "#...#", "#...#", ".###."],
	"7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
	"8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
	"9": [".###.", "#...#", "#...#", ".####", "....#", "....#", ".###."],
	"!": ["..#..", "..#..", "..#..", "..#..", "..#..", ".....", "..#.."],
	"¡": ["..#..", ".....", "..#..", "..#..", "..#..", "..#..", "..#.."],
	"?": [".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.."],
	"¿": ["..#..", ".....", "..#..", ".#...", "#....", "#...#", ".###."],
	":": [".....", "..#..", "..#..", ".....", "..#..", "..#..", "....."],
	".": [".....", ".....", ".....", ".....", ".....", ".##..", ".##.."],
	",": [".....", ".....", ".....", ".....", ".##..", "..#..", ".#..."],
	"-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
	"+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
	"×": [".....", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "....."],
	"%": ["##..#", "##..#", "...#.", "..#..", ".#...", "#..##", "#..##"],
	"'": ["..#..", "..#..", ".#...", ".....", ".....", ".....", "....."],
	"(": ["...#.", "..#..", ".#...", ".#...", ".#...", "..#..", "...#."],
	")": [".#...", "..#..", "...#.", "...#.", "...#.", "..#..", ".#..."],
	"/": ["....#", "....#", "...#.", "..#..", ".#...", "#....", "#...."],
}

## Signos que van encima de la letra (las 2 filas de acentos).
const ACUTE: Array[String] = ["...#.", "..#.."]
const DIAERESIS: Array[String] = [".....", ".#.#."]
const TILDE: Array[String] = [".##.#", "#..#."]
## Letras con signo encima: letra base y signo.
const ACCENTED: Dictionary = {
	"Á": ["A", "acute"], "É": ["E", "acute"], "Í": ["I", "acute"],
	"Ó": ["O", "acute"], "Ú": ["U", "acute"], "Ü": ["U", "diaeresis"],
	"Ñ": ["N", "tilde"],
}

## La fuente ya creada (se crea una sola vez, la primera vez que se pide).
static var _font: FontFile


## Devuelve la letra de píxeles, creándola la primera vez.
static func get_font() -> FontFile:
	if _font == null:
		_font = _build()
	return _font


## Todos los caracteres con dibujo propio (sin contar las minúsculas, que
## usan el de su mayúscula). Lo usan los tests.
static func characters() -> Array[String]:
	var list: Array[String] = []
	for key in GLYPHS:
		list.append(key)
	for key in ACCENTED:
		list.append(key)
	return list


## Las 9 filas (acentos + letra) de un carácter con dibujo propio.
static func _rows_for(character: String) -> Array[String]:
	var rows: Array[String] = [".....", "....."]
	var base: String = character
	if ACCENTED.has(character):
		base = ACCENTED[character][0]
		match ACCENTED[character][1]:
			"acute":
				rows.assign(ACUTE)
			"diaeresis":
				rows.assign(DIAERESIS)
			"tilde":
				rows.assign(TILDE)
	for row in GLYPHS[base]:
		rows.append(row)
	return rows


static func _build() -> FontFile:
	var chars := characters()
	var cell := Vector2i(COLS * UNIT + ATLAS_PADDING, (ACCENT_ROWS + ROWS) * UNIT + ATLAS_PADDING)
	var atlas_rows: int = ceili(float(chars.size()) / ATLAS_COLUMNS)
	var image := Image.create_empty(cell.x * ATLAS_COLUMNS, cell.y * atlas_rows, false, Image.FORMAT_RGBA8)
	image.fill(Color(1, 1, 1, 0))

	var font := FontFile.new()
	font.fixed_size = FIXED_SIZE
	# Con ENABLED, Godot escala la letra a cualquier tamaño a partir de FIXED_SIZE.
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	# Un carácter sin dibujo (por ejemplo, uno raro) sale con la letra normal.
	font.fallbacks = [ThemeDB.fallback_font]
	var size_key := Vector2i(FIXED_SIZE, 0)
	font.set_cache_ascent(0, FIXED_SIZE, (ACCENT_ROWS + ROWS) * UNIT)
	font.set_cache_descent(0, FIXED_SIZE, DESCENT_ROWS * UNIT)

	# Pinta cada letra en su casilla del atlas y apunta dónde está.
	var uv_rects: Dictionary = {}
	for i in chars.size():
		var origin := Vector2i((i % ATLAS_COLUMNS) * cell.x, (i / ATLAS_COLUMNS) * cell.y)
		var rows := _rows_for(chars[i])
		for y in rows.size():
			for x in COLS:
				if rows[y][x] == "#":
					image.fill_rect(Rect2i(origin + Vector2i(x, y) * UNIT, Vector2i(UNIT, UNIT)), Color.WHITE)
		uv_rects[chars[i]] = Rect2(origin, Vector2(COLS * UNIT, (ACCENT_ROWS + ROWS) * UNIT))
	font.set_texture_image(0, size_key, 0, image)

	# Registra cada letra, y su minúscula con el mismo dibujo. En una fuente
	# de mapa de bits sin datos de letra, el número de glifo es el propio
	# código del carácter.
	for character in chars:
		var codes: Array[int] = [character.unicode_at(0)]
		var lower: String = character.to_lower()
		if lower != character:
			codes.append(lower.unicode_at(0))
		for code in codes:
			_add_glyph(font, size_key, code, uv_rects[character])
	# El espacio: solo avanza, no dibuja nada.
	var space: int = " ".unicode_at(0)
	font.set_glyph_advance(0, FIXED_SIZE, space, Vector2(ADVANCE_COLS * UNIT, 0))
	font.set_glyph_size(0, size_key, space, Vector2.ZERO)
	font.set_glyph_texture_idx(0, size_key, space, -1)
	return font


static func _add_glyph(font: FontFile, size_key: Vector2i, code: int, uv: Rect2) -> void:
	font.set_glyph_advance(0, FIXED_SIZE, code, Vector2(ADVANCE_COLS * UNIT, 0))
	# El desplazamiento lleva la esquina de arriba del dibujo (con las filas
	# de acentos) a su sitio respecto a la línea base: hacia arriba es negativo.
	font.set_glyph_offset(0, size_key, code, Vector2(0, -(ACCENT_ROWS + ROWS) * UNIT))
	font.set_glyph_size(0, size_key, code, uv.size)
	font.set_glyph_uv_rect(0, size_key, code, uv)
	font.set_glyph_texture_idx(0, size_key, code, 0)
