# Proposal

## Why

En las capturas de la partida se ven cuatro detalles que restan:
- Las piezas de la bandeja salen a la mitad del tamaño del tablero y queda hueco libre debajo, así que se ven pequeñas y cuesta más agarrarlas.
- El Neón no brilla: los bloques tienen un halo casi invisible y el fondo es prácticamente plano, porque su rejilla está al 6 % de opacidad.
- En Pixel art los textos pasan a mayúsculas, pero siguen con la letra redondeada de siempre, que no pega con el estilo.

## What Changes

- **Bandeja más grande:** las piezas pasan de la mitad a unos dos tercios del tamaño del tablero, y la bandeja aprovecha el hueco libre de debajo. Las piezas grandes se siguen reduciendo si no caben en su hueco.
- **Neón que brilla:** los bloques de Neón (en el tablero, la bandeja, el logo y las muestras) tienen un halo de luz claramente visible alrededor, del color de su familia.
- **Fondo de Neón con profundidad:** rejilla "synthwave" en perspectiva hacia un horizonte y un par de resplandores suaves de color. Se ve en el menú y en la partida. Los demás estilos no cambian.
- **Letra pixel en Pixel art:** todos los textos del estilo Pixel art (etiquetas, botones, textos flotantes, logo y números de las casillas de fantasía) usan una letra de píxeles dibujada por código, sin recursos externos. Los demás estilos siguen con la letra actual.

## Capabilities

### New Capabilities

(ninguna)

### Modified Capabilities

- `piece-tray`: nuevo requisito sobre el tamaño de las piezas en la bandeja.
- `art-styles`: nuevos requisitos para el brillo de los bloques y el fondo de Neón, y para la letra pixel de Pixel art.

## Impact

- `scripts/ui/tray_view.gd` y `scenes/game.tscn`: escala de la bandeja y altura de su zona.
- `scripts/style/block_painter.gd`: halo de los bloques de Neón y fondo de Neón.
- Nuevo `scripts/style/pixel_font.gd`: crea por código la letra de píxeles.
- `scripts/style/style_manager.gd` (o `main.gd`): pone o quita la letra pixel al cambiar de estilo.
- `scripts/ui/menu_logo.gd`, `scripts/style/fantasy_painter.gd`, `scripts/ui/floating_text.gd`: usan la letra del estilo actual.
- Tests en `tests/test_style_manager.gd`, `tests/test_gameplay_ui.gd` y `tests/test_app_shell.gd`.
- Sin cambios en la lógica del juego ni en el guardado.
