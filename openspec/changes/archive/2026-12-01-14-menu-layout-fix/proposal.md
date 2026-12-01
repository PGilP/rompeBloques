# Proposal

## Why

En una pantalla 9:16 el menú principal no cabe: con "Continuar" visible, la fila de arriba del logo queda cortada y la segunda fila del selector de estilos se sale por abajo. Además, "Continuar" y "Jugar" son dos botones idénticos que compiten entre sí. Y los botones de Neón, Pixel art y Madera comparten casi el mismo amarillo, que no encaja con ninguno de los tres.

## What Changes

- El menú principal cabe entero, sin recortes, en pantallas 9:16 o más altas, también con "Continuar" y "Leyenda" visibles:
  - Botones algo más bajos y menos separación entre elementos. El logo no cambia.
  - El selector de estilo pasa a una sola fila de 5 muestras más pequeñas, sin el nombre debajo de cada una. El nombre del estilo seleccionado se ve en el título del selector ("Estilo inicial: Neón").
- Jerarquía de botones: "Jugar" es el botón principal (relleno). "Continuar" y "Leyenda" pasan a ser secundarios: solo contorno, con el texto y el icono del mismo color que el contorno.
- Cada estilo tiene su propio color de botón, distinto de su color de acento: magenta en Neón, rojo retro en Pixel art y madera clara en Madera. Pastel y Gominolas mantienen el que tienen ahora. Afecta a todos los botones del juego (menú, pausa y fin de partida).

## Capabilities

### New Capabilities

(ninguna)

### Modified Capabilities

- `main-menu`: el menú cabe en la pantalla, botones principal y secundarios, y selector de estilo en una fila con el nombre del seleccionado en el título.
- `art-styles`: cada estilo define el color de sus botones.

## Impact

- `scenes/menu.tscn`: tamaños, separación y columnas del selector.
- `scripts/ui/styled_button.gd`: variante secundaria (contorno) y uso del color de botón del estilo.
- `scripts/style/art_style.gd` y `styles/*.tres`: nuevo color de botón por estilo.
- `scripts/ui/style_swatch.gd`: muestras sin nombre debajo.
- `scripts/ui/menu_controller.gd`: título del selector con el nombre del estilo seleccionado.
- Tests en `tests/test_main_menu.gd` y `tests/test_style_manager.gd`.
- Sin cambios en el guardado ni en la lógica del juego. Los interruptores siguen usando el color de acento.
