# Proposal

## Why

El menú principal es lo primero que ve el jugador y ahora es la parte más pobre del juego. Es una pantalla estática, con el nombre en texto plano, botones planos y el tercio inferior vacío. La partida, en cambio, ya tiene bloques dibujados en 5 estilos, partículas y textos animados. Un menú con vida da mejor primera impresión y presenta el estilo artístico seleccionado antes de jugar.

## What Changes

- **Logo de bloques:** el nombre se dibuja con letras dentro de bloques de colores ("ROMPE" en una fila y "BLOQUES" en otra), en el estilo seleccionado. Sustituye al texto plano.
- **Fondo animado:** detrás del contenido caen despacio unos pocos bloques sueltos, tenues y en el estilo seleccionado. Al cambiar de estilo en el selector, pasan a dibujarse con el nuevo.
- **Animación de entrada solo al abrir la app:** los bloques del logo caen uno tras otro con un pequeño rebote y el resto del menú aparece con un fundido. Al volver al menú desde una partida, solo hay un fundido rápido.
- **El botón "Jugar" "respira":** crece y decrece muy suavemente en bucle para invitar a pulsarlo.
- **Selector con brillo:** el estilo seleccionado lleva un borde que late.
- Ninguna animación impide tocar los botones ni el selector.
- Queda fuera, para otro change: contador de colección ("2/5"), pistas en los estilos bloqueados y celebración de estilos recién desbloqueados.

## Capabilities

### New Capabilities

### Modified Capabilities
- `main-menu`: el nombre del juego pasa a mostrarse como logo de bloques y se añaden requisitos para el fondo animado, la animación de entrada y que las animaciones no bloqueen la interacción.

## Impact

- `scenes/menu.tscn` y `scripts/ui/menu_controller.gd`: logo, capa de bloques que caen y animaciones de entrada, del botón y del selector.
- Nuevos scripts de presentación en `scripts/ui/` para el logo y la lluvia de bloques, que dibujan con `BlockPainter`.
- `scripts/ui/main.gd`: indica al menú si es la primera vez que se abre en esta sesión de la app.
- `scripts/ui/style_swatch.gd`: brillo animado del estilo seleccionado.
- `tests/test_main_menu.gd`: la comprobación del título pasa a comprobar el logo.
- `README.md`: descripción del menú.
- Sin cambios en la lógica del juego, el guardado ni Android.
