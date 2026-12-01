# Design

## Context

El menú (`scenes/menu.tscn`) es un `CenterContainer` con un `VBoxContainer` (`Box`, separación 36) que contiene en orden: logo, récord, "Continuar", "Jugar", los dos interruptores, "Leyenda", el título "Estilo inicial" y un `GridContainer` de 3 columnas con muestras de 190×190, cada una con su nombre debajo. `apply_safe_insets` mete el `CenterContainer` dentro de la zona segura. En la base de 720×1280, con todo visible, el contenido suma unos 1450 px. El `CenterContainer` lo desborda por arriba y por abajo, y por eso se cortan el logo y la segunda fila de muestras.

Todos los botones son `StyledButton` y se rellenan con `style.accent_color`. Ese color también lo usan el marco de Madera, la corona, los textos de efectos, los interruptores y el borde de la muestra seleccionada, así que no se puede cambiar solo para los botones.

## Goals / Non-Goals

**Goals:**
- Que el menú quepa en 720×1280 con todo visible, ajustando tamaños y no con desplazamiento.
- Un color de botón por estilo, independiente del acento.
- Una variante secundaria de `StyledButton` que se pueda reutilizar.

**Non-Goals:**
- Cambiar el logo, los interruptores (siguen con el acento) o la pantalla de juego, salvo el color de sus botones.
- Tablets o pantallas más anchas que 9:16.

## Decisions

### 1. Que quepa: menos altura, no `ScrollContainer`
Cambios en `menu.tscn`:
- Separación de `Box`: de 36 a 24.
- "Continuar" y "Jugar": de 460×130 a 460×110, con letra de 52.
- "Leyenda": de 300×80 a 300×72.
- `StyleGrid`: 5 columnas, `h_separation` de 14.

Las muestras pasan a 120×120 sin franja para el nombre: se quitan `NAME_HEIGHT` y el `draw_string` del nombre en `style_swatch.gd`. 5×120 + 4×14 = 656 px de ancho. La altura total estimada queda en unos 1000 px, con margen para la zona segura. El `CenterContainer` sigue centrando en pantallas más altas.

Alternativa descartada: un `ScrollContainer`. Esconde el selector bajo el pliegue y en un menú de una sola pantalla se nota poco que se puede desplazar.

### 2. Título del selector con el nombre
`menu_controller.gd` escribe el título como `style.format_text("Estilo inicial: %s" % StyleManager.selected_start.display_name)`:
- al abrir el menú,
- al elegir otro estilo,
- cuando cambia el estilo (señal `style_changed`), para que en Pixel art salga en mayúsculas.

`follow_uppercase` de `StyleCaption` pasa a `false`, porque ahora el texto lo pone el código (lo pide así el comentario de `StyledLabel`). Sin el nombre debajo, un estilo bloqueado solo se reconoce por el candado, que ya lo indica.

### 3. `button_color` en `ArtStyle`
Nuevo `@export var button_color: Color` en el grupo "Textos y efectos", con un valor en cada `.tres`. `StyledButton` lo usa en lugar de `accent_color`, y el texto oscuro o claro se sigue eligiendo por luminancia. Valores iniciales, ajustables a ojo:

| Estilo | Color | Texto |
|---|---|---|
| Neón | magenta `#FF3FB4` | blanco |
| Pixel art | rojo retro `#D9483B` | blanco |
| Madera | madera clara `#D9A866` | oscuro |
| Pastel | el acento actual | igual que ahora |
| Gominolas | el acento actual | igual que ahora |

Alternativa descartada: reutilizar `highlight_color`. En Madera también es amarillento, y además se usa para otras cosas.

### 4. Variante secundaria de `StyledButton`
Nuevo `@export var secondary: bool = false`. Con `true`:
- El fondo es `button_color` con alfa 0,12.
- El borde es de 4 px en `button_color`.
- El texto y el icono van en `button_color`.

Hover y pressed cambian la opacidad del fondo (0,22 y 0,32).

El texto y el borde de un secundario van sobre el fondo de la pantalla, no sobre un relleno. Por eso usan `secondary_color_for(style)`: el `button_color` aclarado (si el fondo es oscuro) u oscurecido (si es claro) en pasos de 0,1, hasta tener contraste WCAG ≥ 3 con `bg_top` y con `bg_bottom`. Hizo falta en Pixel art, Madera, Pastel y Gominolas: con el color tal cual se quedaban entre 2,5 y 2,7. En `menu.tscn` se marca `secondary = true` en `ContinueButton` y `LegendButton`. El latido de "Jugar" (`_start_breathing`) no cambia.

### 5. Tests
- `test_main_menu.gd`, con partida guardada y fantasía activada, a 720×1280:
  - cada hijo visible de `Box` queda dentro del rectángulo del `CenterContainer`;
  - las 5 muestras tienen la misma `position.y`;
  - el título del selector cambia al elegir otro estilo;
  - "Continuar" y "Leyenda" son `secondary` y "Jugar" no.
- `test_style_manager.gd`:
  - Neón, Pixel art y Madera tienen `button_color` distintos entre sí;
  - en los 5 estilos, el contraste entre `button_color` y el color de texto del botón es suficiente (ratio WCAG ≥ 3).

## Risks / Trade-offs

- [Un botón secundario poco legible sobre fondos claros, por ejemplo el rosa de Gominolas sobre su fondo rosado] → Comprobación manual con captura de los 5 estilos. Si alguno falla, se oscurece el borde y el texto de ese estilo con `darkened()`.
- [Muestras de 120 px más difíciles de distinguir] → Siguen dibujando el tablero en miniatura. 120 px en la base son unos 0,9 cm en un móvil normal, suficiente para tocarlas.
- [Los tests que dependen del nombre o del tamaño de las muestras] → No hay ninguno que lea el nombre. Se ajustan si aparece alguno.
