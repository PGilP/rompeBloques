# Proposal

## Why

Ahora las piezas nunca se giran: cada orientación es una pieza distinta y hay que colocarla tal cual sale. Es la gracia del modo clásico, pero a veces apetece una partida más relajada en la que se pueda girar la pieza para encajarla. El jugador quiere poder elegir antes de cada partida si juega con giro o sin él.

## What Changes

- Nuevo interruptor **"Girar piezas"** en el menú principal, junto al botón "Jugar". Se recuerda entre sesiones. "Jugar" empieza la partida en el modo que esté marcado.
- En el modo con giro, **tocar** una pieza de la bandeja sin arrastrarla la gira 90° en sentido horario, con una animación rápida (unos 0,12 s). Arrastrar sigue colocándola como ahora. En el modo clásico, tocar no hace nada. En los dos modos, tocar ya no levanta la pieza: solo se levanta cuando el dedo se mueve.
- En el modo con giro, una pieza solo se ve atenuada si no cabe en el tablero **en ninguna de sus orientaciones**, y la partida solo termina si ninguna pieza de la bandeja cabe en ninguna orientación.
- **Récord separado por modo**: uno para el clásico y otro para el modo con giro. El menú, el marcador y la pantalla de fin de partida muestran el del modo correspondiente. El récord actual pasa a ser el del modo clásico.
- Los puntos se calculan igual en los dos modos. El generador de piezas no cambia.
- "Continuar" reanuda la partida guardada en el modo en que se empezó, aunque el interruptor esté en el otro modo.
- La partida guardada y el perfil guardan los datos nuevos (modo de la partida, preferencia del interruptor y récord del modo con giro). Los perfiles y partidas guardados antes de este cambio se siguen leyendo: cuentan como modo clásico.

## Capabilities

### New Capabilities

### Modified Capabilities
- `piece-catalog`: la regla "Sin rotación" pasa a aplicarse solo al modo clásico.
- `piece-tray`: se añade el giro de una pieza al tocarla en el modo con giro.
- `main-menu`: interruptor "Girar piezas", récord del modo elegido y "Jugar" en ese modo.
- `game-session`: en el modo con giro, el fin de partida tiene en cuenta todas las orientaciones.
- `placement-feedback`: en el modo con giro, el atenuado tiene en cuenta todas las orientaciones.
- `scoring`: un récord para cada modo.
- `persistence`: se guardan el modo de la partida, la preferencia del interruptor y el récord del modo con giro, de forma compatible con los datos ya guardados.

## Impact

- `scripts/logic/piece_catalog.gd`: tabla con la pieza que resulta de girar cada una 90° (se calcula a partir de las formas, sin escribirla a mano).
- `scripts/logic/game_state.gd`: modo de la partida, girar la pieza de un hueco, "cabe en alguna orientación" para el fin de partida y el atenuado, y el modo en `to_dict` / `from_dict`.
- `scripts/ui/tray_view.gd`: distinguir un toque de un arrastre, girar con animación y atenuar según el modo.
- `scenes/menu.tscn` y `scripts/ui/menu_controller.gd`: interruptor y récord según el modo.
- `scripts/save/save_service.gd`, `scripts/ui/main.gd` y `scripts/ui/game_controller.gd`: récord por modo, preferencia del interruptor y modo de la partida.
- Tests headless nuevos y ampliados (catálogo, estado de la partida, bandeja, menú y guardado).
- `README.md`: explicación del modo con giro y de los datos nuevos del perfil.
