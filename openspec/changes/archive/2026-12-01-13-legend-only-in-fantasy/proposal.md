# Proposal

## Why

El botón "Leyenda" del menú principal se ve siempre, aunque el interruptor "Modo fantasía" esté apagado. La leyenda solo explica casillas del modo fantasía, así que sin ese modo el botón no sirve para nada y ensucia el menú.

## What Changes

- El botón "Leyenda" del menú principal solo se muestra cuando el interruptor "Modo fantasía" está activado.
- Al mover el interruptor, el botón aparece o desaparece al momento, sin dejar hueco en el menú.
- Al abrir el menú, el botón se muestra u oculta según cómo quedó guardado el interruptor.
- No cambia la leyenda en sí ni el botón "Leyenda" de la pausa, que ya solo sale en las partidas de fantasía.

## Capabilities

### New Capabilities

(ninguna)

### Modified Capabilities

- `main-menu`: nuevo requisito para que el botón "Leyenda" se vea solo con el modo fantasía activado, y el escenario "Abrir el menú" pasa a exigir ese modo activado.
- `fantasy-mode`: la leyenda se abre desde el menú principal solo cuando el modo fantasía está activado.

## Impact

- `scripts/ui/menu_controller.gd`: mostrar u ocultar el botón según el interruptor, al abrir el menú y al moverlo.
- `tests/test_main_menu.gd`: el test de la leyenda desde el menú tiene que activar antes el modo fantasía, y hacen falta tests nuevos para el botón oculto.
- Sin cambios en el guardado, en la leyenda ni en la pantalla de juego.
