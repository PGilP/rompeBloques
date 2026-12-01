# Design

## Context

- **Cabecera** (`game.tscn` > `HudArea`): un `PanelContainer` (`StyledPanel`) de 160 px con un `HBoxContainer` (`HudView`): caja con "RÉCORD" y su valor, la puntuación (`%ScoreValue`), la racha (`%StreakValue`) y el botón de pausa con el texto "II". `HudView.show_score(score, best, streak)` solo cambia textos; lo llama la señal `score_changed` de `GameState`.
- **Bandeja** (`TrayArea`): otro `StyledPanel` con `TrayView`. `TrayView._draw()` dibuja el hueco mágico como un rectángulo con borde (`slot_rect(SPELL_SLOT)`).
- **Pausa y fin de partida** (`PauseLayer`, `GameOverLayer`): un `ColorRect` oscuro y un `VBoxContainer` centrado con etiquetas (`StyledLabel`) y botones (`StyledButton`). Sin animación.
- **Dibujo por estilo**: `BlockPainter` (fondo, tablero, celdas, bloques) y `FantasyPainter` (criaturas, hechizos, runas) dibujan según `ArtStyle.painter` (NEON, PASTEL, PIXEL, WOOD, JELLY). `BlockPainter.draw_board` ya pinta un marco distinto en cada estilo.
- **Menú**: `%BestLabel` con el texto "Récord: N".
- **Zona segura**: `GameController.apply_safe_insets` agranda los márgenes de `$Margin`.

La motivación y el alcance están en `proposal.md`.

## Goals / Non-Goals

**Goals:**
- Que la partida se lea de un vistazo: iconos en vez de palabras, la puntuación junto al tablero y menos paneles.
- Que los iconos sigan el estilo, como el resto del juego, sin assets externos.
- No tocar la lógica, los puntos ni el guardado.

**Non-Goals:**
- Rediseñar el menú principal (solo cambia el récord por la corona).
- Estadísticas de la partida en el fin de partida.
- Sonido.

## Decisions

### Pintor de iconos: `IconPainter`
Un pintor nuevo, `scripts/style/icon_painter.gd`, con funciones estáticas como los otros: `draw_icon(canvas, rect, id, style)` con los ids `crown`, `pause`, `play`, `book`, `home` y `replay`. Cada estilo los dibuja a su manera, con las mismas ayudas que `FantasyPainter` (halo en Neón, trazo suave en Pastel, cuadrados alineados a la rejilla en Pixel, grabado en Madera y brillo en Gominolas). Si alguna ayuda de `FantasyPainter` (`_polyline`, `_ring`, `_disc`...) hace falta, se saca a un sitio común en lugar de copiarla.

Para usarlos hay un nodo pequeño, `IconView` (Control), que dibuja un icono y se repinta con `StyleManager.style_changed`. La corona de la cabecera, la del lado de la puntuación, la del fin de partida y la del menú son `IconView`.

*Alternativa descartada*: texturas generadas una vez por estilo. Más trabajo para nada: dibujar unas pocas líneas por frame es barato y así se escalan solas.

### Botones con icono
`StyledButton` gana una propiedad `icon_id` (texto vacío = sin icono). Si la tiene, dibuja el icono a la izquierda del texto con `IconPainter`, del color del texto del botón. El botón de pausa usa solo el icono, sin texto.

*Alternativa descartada*: la propiedad `icon` de `Button` con una textura. Obliga a crear texturas y no sigue el estilo.

### Cabecera y puntuación sin panel
`HudArea` desaparece. El `Layout` queda así:

```
Layout (VBox)
  TopBar (HBox): [IconView corona + BestValue]  ...  [PauseButton]
  ScoreBox (VBox, centrado): [ScoreRow: IconView corona (oculta) + ScoreValue]
                             [StreakValue]
  BoardArea
  TrayArea (Control, sin StyledPanel)
```

`HudView` pasa a ser un script de `Control` que conoce sus etiquetas por nombre único, como ahora. La racha sigue reservando su sitio (transparente cuando no se ve), para que el tablero no salte.

### Animación de la puntuación
`HudView` guarda el último valor mostrado. Al recibir `show_score` con más puntos, crea un Tween que llama a un método con el valor intermedio (`tween_method`) durante `COUNT_TIME = 0.35 s`, y otro que escala `ScoreValue` hasta `1 + min(ganados / 400, 0.35)` y vuelve. Si llega otro `show_score` mientras cuenta, se mata el Tween y se empieza desde el valor que se ve. Si la puntuación baja (partida nueva), se pone de golpe sin animar. El pivote de escala es el centro de la etiqueta, como en el botón Jugar del menú.

### Corona al batir el récord
`HudView` guarda `best_at_start`, el récord al empezar la partida (lo fija `GameController` en `start_new_game` y al continuar). Cuando `score > best_at_start` y `best_at_start > 0`, la corona junto a la puntuación se muestra (con un pequeño salto) y la corona de la cabecera hace un destello una sola vez.

Al continuar una partida guardada no se sabe el récord que había al empezarla. Se usa el récord guardado de esa combinación: si la puntuación ya lo iguala (`score >= best` y `score > 0`), se entiende que se batió y la corona sale desde el principio. Es una aproximación aceptable; no merece la pena guardar un dato más.

### Tarjetas de pausa y fin de partida
Las dos capas conservan su `ColorRect` oscuro, y su `VBoxContainer` pasa a ir dentro de un `StyledPanel` (la tarjeta). Al mostrarse, un Tween lleva el `modulate.a` de 0 a 1 y la escala de la tarjeta de 0.9 a 1 en 0.2 s. Como la pausa congela el árbol, la capa de pausa ya es `PROCESS_MODE_ALWAYS` y su Tween corre igual.

- Pausa: título "Pausa", la puntuación actual y los botones Seguir (play), Leyenda (libro, solo en fantasía) y Salir al menú (casa).
- Fin de partida: título, puntuación que cuenta desde 0 (mismo mecanismo que el marcador), fila corona + récord, "¡Nuevo récord!" y los botones Jugar otra vez (replay) y Menú (casa). Con nuevo récord, la corona cae desde arriba con un destello (escala y brillo).

### Bandeja sin panel
`TrayArea` pasa a ser un `Control` simple. `TrayView` dibuja bajo cada pieza una sombra suave (una elipse oscura semitransparente) y no dibuja nada en los huecos vacíos. El hueco mágico se dibuja como un círculo: tenue si está vacío; con hechizo, un aura (círculos concéntricos semitransparentes) cuya opacidad late con un Tween en bucle.

### Marco del tablero y celdas vacías
`BlockPainter.draw_board` ya dibuja un marco por estilo; se refuerza (más grosor y contraste) ahora que el tablero no tiene paneles alrededor. `draw_empty_cell` baja el contraste de las celdas vacías en los estilos donde hoy se parecen demasiado a un bloque. Se comprueba con capturas de los 5 estilos.

### Menú
`%BestLabel` pasa a una fila con un `IconView` corona y la etiqueta con solo el número.

## Risks / Trade-offs

- **Tests de interfaz que buscan textos o rutas de nodos** ("Récord: N", `GameOverLayer/Center/Box/...`, `HudArea`) → se actualizan a los nombres únicos nuevos; donde se pueda se usa `%Nombre` para no depender de rutas.
- **La animación de la puntuación hace que el texto no sea el final al momento** → los tests esperan al final del Tween o leen el valor objetivo que guarda `HudView`.
- **Sin paneles, la legibilidad depende del fondo de cada estilo** (Madera y Gominolas tienen fondos con dibujo) → capturas de los 5 estilos; si hace falta, una sombra suave bajo la puntuación.
- **Más cosas dibujadas por código** → el pintor de iconos se prueba como los otros: dibujar todos los iconos en todos los estilos sin errores.
