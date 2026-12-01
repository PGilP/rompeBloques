# Proposal

## Why

La pantalla de partida se ha quedado atrás respecto al resto del juego: el marcador es un panel con textos ("RÉCORD", "II"), la bandeja es otro panel y la pausa y el fin de partida son textos sueltos sobre un fondo oscuro. El jugador quiere un aspecto más limpio y más de juego, con iconos en vez de palabras y la puntuación donde se mira: justo encima del tablero.

## What Changes

- **Cabecera sin panel**: arriba a la izquierda una **corona** con el récord (en vez de la palabra "RÉCORD") y arriba a la derecha el botón de pausa con un icono. La **puntuación actual**, grande, va justo encima del tablero, y la racha "xN" debajo de ella. El tablero gana la altura del panel que desaparece.
- **Puntuación animada**: al ganar puntos, el número sube contando hasta el nuevo valor y da un salto, mayor cuantos más puntos se ganan.
- **Corona al batir el récord**: cuando la puntuación supera un récord anterior mayor que 0, la corona brilla y aparece también junto a la puntuación mientras siga por encima.
- **Iconos dibujados por código, a la manera de cada estilo** (como los dibujos de fantasía): corona, pausa, seguir (play), leyenda (libro), salir/menú (casa) y jugar otra vez (flecha circular).
- **Tablero con marco propio de cada estilo** y celdas vacías más sutiles.
- **Bandeja sin panel**: las piezas flotan sobre el fondo con una sombra suave. El **hueco mágico** del modo fantasía pasa a ser un círculo con un aura que late cuando guarda un hechizo.
- **Pausa y fin de partida como tarjetas** centradas, que aparecen con un fundido y un pequeño zoom, con botones de icono y texto. En el fin de partida la puntuación cuenta desde 0 y el récord se muestra con la corona; si es nuevo récord, la corona baja con un destello.
- **Menú principal**: solo cambia "Récord: N" por la corona y el número. El resto del menú no se toca.
- No cambian las reglas, los puntos ni lo guardado.

## Capabilities

### New Capabilities

(ninguna)

### Modified Capabilities
- `app-shell`: las zonas de la pantalla de juego pasan a ser cabecera (récord y pausa), puntuación, tablero y bandeja, sin paneles.
- `scoring`: el marcador muestra el récord con una corona y la puntuación encima del tablero, con animación al sumar y la corona al batir el récord; el fin de partida muestra la corona.
- `game-session`: la pantalla de fin de partida es una tarjeta con botones de icono.
- `main-menu`: nuevo requisito para el récord del menú con la corona; la pausa es una tarjeta con botones de icono.
- `piece-tray`: la bandeja sin panel, con piezas flotando y el hueco mágico circular.
- `art-styles`: cada estilo dibuja a su manera los iconos y el marco del tablero.

## Impact

- Escenas: `scenes/game.tscn` (cabecera, pausa y fin de partida reorganizados) y `scenes/menu.tscn` (récord con corona).
- Scripts de interfaz: `hud_view.gd`, `tray_view.gd`, `game_controller.gd`, `menu_controller.gd`, `styled_button.gd` y un pintor nuevo de iconos en `scripts/style/`. Los pintores de cada estilo dibujan el marco del tablero.
- Tests de interfaz que buscan textos o nodos del marcador y del fin de partida ("Récord: N", `%FinalBestLabel`, etc.).
- Sin cambios en la lógica (`scripts/logic/`), en el guardado ni en los puntos.
