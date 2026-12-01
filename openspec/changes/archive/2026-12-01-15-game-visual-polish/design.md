# Design

## Context

- **Bandeja:** `TrayView` dibuja las piezas a `board_view.cell_size() * TRAY_SCALE`, con `TRAY_SCALE = 0.5`, y las reduce más si no caben en su hueco (`_layout`). Su zona (`TrayArea` en `game.tscn`) tiene una altura mínima fija de 260. En 9:16 sobran unos 100 px por debajo.
- **Neón:** `BlockPainter._draw_neon` pinta 3 anillos de halo con alfa 0,22 / 0,15 / 0,08 que solo se separan 2–8 px del bloque, y apenas se ven. `draw_background` pinta para Neón una rejilla plana con `accent_color` a alfa 0,06. El fondo lo dibuja `StyleBackground` y se repinta solo al cambiar de estilo, en el menú y en la partida.
- **Letra:** el proyecto no define ninguna letra. Todos los `Label` y `Button` usan la de Godot por defecto, y tres sitios dibujan texto a mano con `ThemeDB.fallback_font`: `menu_logo.gd`, `fantasy_painter.gd` (el número del reloj) y `style_gallery.gd`. Pixel art solo pasa los textos a mayúsculas (`ArtStyle.format_text`). Los textos flotantes (`FloatingText`) y el logo usan contorno.

## Goals / Non-Goals

**Goals:**
- Piezas de la bandeja a 0,65 del tablero, sin perder el encaje en 9:16.
- Neón con halo visible y fondo con profundidad, sin animar el fondo.
- Una letra de píxeles hecha por código que se pone sola al entrar en Pixel art y se quita al salir.

**Non-Goals:**
- Lluvia de bloques en la partida (descartada al proponer el cambio).
- Letras propias para los otros 4 estilos.
- Minúsculas de píxeles propias: en Pixel art casi todo va en mayúsculas, así que las minúsculas usan el mismo dibujo que las mayúsculas.

## Decisions

### 1. Bandeja: escala 0,65 y zona de 320
`TRAY_SCALE` pasa de 0,5 a 0,65 y la altura mínima de `TrayArea` de 260 a 320. El recorte que ya existe en `_layout`, que reduce la pieza si no cabe en su hueco, cubre las piezas largas, por ejemplo la línea de 5 con el hueco mágico. Las sombras (`SHADOW_*`) y la vuelta animada al hueco usan `cell_size`, así que se adaptan solas. El test de app-shell que comprueba que las zonas caben en 9:16 tiene que seguir pasando. Si no pasara, se baja a 300 antes de tocar la escala.

### 2. Halo de Neón: más capas y más alcance, con mezcla normal
`_draw_neon` pasa de 3 a 5 anillos. Cada anillo se separa del bloque hasta un 22 % del lado y su alfa baja de forma cuadrática, de 0,30 a 0,03, para que se difumine. El borde y el interior no cambian. El 22 % deja ver como vacías las celdas vecinas, que tienen un hueco entre medias. Las constantes `NEON_GLOW_LAYERS` y `NEON_GLOW_SPREAD` permiten ajustarlo a ojo.

Resultado tras probarlo con capturas: con caída cuadrática y un alcance del 22 % el halo casi no se veía. Los valores finales son alcance del 25 %, alfa de 0,45 a 0,04 y caída lineal. Además, `BoardView._draw` pinta ahora en dos pasadas, primero las celdas vacías y luego los bloques. Antes, las celdas vacías que iban después de un bloque tapaban su halo por la derecha y por abajo.

Alternativa descartada: un `CanvasItemMaterial` con mezcla aditiva. Afectaría a todo lo que dibuja ese nodo (celdas vacías, previsualización) y no funcionaría igual en el resto de sitios que usan `draw_block`.

### 3. Fondo de Neón: rejilla en perspectiva y dos resplandores
En `draw_background`, la rama de Neón:
- **Horizonte:** está al 38 % de la altura.
- **Rejilla:** unas 13 líneas que salen del punto de fuga (el centro del horizonte) hacia el borde de abajo, y líneas horizontales debajo del horizonte con separación creciente (progresión geométrica, razón 1,35). Todo en `highlight_color` (cian) con alfa 0,10 y una línea de horizonte algo más marcada.
- **Resplandores:** dos círculos concéntricos difuminados de 8 capas cada uno, uno en `button_color` (magenta) arriba a la izquierda y otro en `highlight_color` abajo a la derecha, con alfa máximo de 0,10.

Es estático, así que no cuesta nada más allá del repintado al cambiar de estilo.

### 4. `PixelFont`: una `FontFile` de mapa de bits creada por código
Nuevo `scripts/style/pixel_font.gd` (`class_name PixelFont`, estático):
- **Glifos:** `GLYPHS` es un diccionario carácter → 7 filas de 5 caracteres (`#` encendido, `.` apagado). Incluye A–Z, 0–9, Á É Í Ó Ú Ü Ñ y `¡ ! ¿ ? : . , - + × % ' ( ) /` y el espacio. Las minúsculas apuntan al mismo dibujo que su mayúscula.
- **Atlas:** se dibuja en una `Image` con cada píxel de la letra como un cuadrado de 8×8 texels. Se genera a tamaño grande para que, al reducirlo con el filtro lineal por defecto, los bordes sigan nítidos.
- **Fuente:** `FontFile` con `fixed_size = 72` (9 filas de 8 texels: 7 de letra y 2 de interlínea) y `fixed_size_scale_mode = FIXED_SIZE_SCALE_ENABLED`. Cada glifo se registra con `set_glyph_advance` (6 columnas), `set_glyph_offset`, `set_glyph_size`, `set_glyph_uv_rect` y `set_glyph_texture_idx`, y se fijan `set_cache_ascent` y `set_cache_descent`.
- **Respaldo:** `fallbacks = [ThemeDB.fallback_font]`, así que un carácter que falte sale con la letra normal en vez de un hueco.
- **Caché:** `PixelFont.get_font()` crea la fuente una sola vez y la guarda.

Alternativa descartada: un `.ttf` de píxeles. El proyecto no usa recursos externos.

Cambios al implementarla:
- **Medidas:** cada glifo tiene 2 filas encima para tildes y la virgulilla de la Ñ, y la línea mide 11 filas (2 + 7 + 2 de interlineado). Por eso `fixed_size = 88` en vez de 72, y el avance es 6/11 del tamaño en vez de 6/9.
- **El 0:** se dibuja redondo, sin raya, porque con la raya parecía una Ø.
- **Varios estilos a la vez:** además de `current_font()` hay `font_for(style)`. La usan `fantasy_painter.gd` y `style_gallery.gd`, que pueden dibujar un estilo que no es el actual.

### 5. Poner y quitar la letra al cambiar de estilo
`StyleManager._set_current` aplica a `get_tree().root.theme` un `Theme` con `default_font = PixelFont.get_font()` cuando el pintor es `PIXEL`, y lo devuelve a `null` en los demás. Un `Theme` en la ventana raíz lo heredan todos los `Control`, también los creados por código, como `FloatingText`.

Para el texto dibujado a mano, `StyleManager.current_font() -> Font` devuelve la letra pixel o `ThemeDB.fallback_font`. La usan `menu_logo.gd`, `fantasy_painter.gd` y `style_gallery.gd`. `styled_button.gd` ya lee `get_theme_font("font")` y hereda el cambio.

### 6. Contornos en Pixel art
Las fuentes de mapa de bits no admiten contorno (`outline_size`) en Godot. En Pixel art:
- `FloatingText` cambia el contorno por una sombra dura: `font_shadow_color` = `outline_color` y desplazamiento de 4 px. Además encaja con el estilo.
- El logo cambia `draw_string_outline` por un `draw_string` desplazado con el color del contorno.

### 7. Anchura de los textos
El texto más largo es el título del selector: «ESTILO INICIAL: MINIMALISTA PASTEL», 34 caracteres a tamaño 32. Con el avance final de 6/11 ocupa unos 595 px y cabe en una línea. El ajuste de línea se deja de todas formas por seguridad. Se activa `autowrap_mode` en `StyleCaption` y se repite el test de encaje del menú con Pixel art. Los textos largos de la leyenda y de las tarjetas ya van en etiquetas con ajuste de línea.

## Risks / Trade-offs

- [La API de glifos de `FontFile` es poco común y fácil de usar mal (texels frente a unidades de tamaño)] → La primera tarea crea `PixelFont` con un test de que `has_char` es cierto para todos los caracteres pedidos y una captura del menú en Pixel art antes de tocar nada más.
- [Letra borrosa al reducirla mucho (tamaños de 20 o menos)] → Se genera a 72 y se reduce. Si a tamaño 20 se ve borrosa, se pone `texture_filter = NEAREST` solo en esos nodos.
- [Halo de Neón que ensucia el tablero lleno] → Alcance limitado al 22 % y captura con el tablero medio lleno. Si molesta, se baja `NEON_GLOW_SPREAD`.
- [Un texto con un carácter no previsto] → Sale con la letra normal gracias al respaldo, sin romper nada.
