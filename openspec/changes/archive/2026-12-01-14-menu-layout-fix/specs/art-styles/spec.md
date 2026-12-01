# Spec Delta

## ADDED Requirements

### Requirement: Color de botón de cada estilo
Cada uno de los 5 estilos SHALL definir su propio color de botón, que usan todos los botones del juego (menú, pausa y fin de partida). Ese color SHALL encajar con el estilo, SHALL contrastar con su fondo y con el texto del botón, y en Neón, Pixel art y Madera SHALL ser distinto entre los tres.

#### Scenario: Botones de Neón
- **WHEN** se muestra el menú con el estilo Neón
- **THEN** "Jugar" se ve con un color de neón (magenta), no amarillo

#### Scenario: Colores distintos
- **WHEN** se muestra el menú con Neón, con Pixel art y con Madera
- **THEN** los botones de los tres estilos tienen colores distintos entre sí

#### Scenario: Texto legible
- **WHEN** se muestra cualquier botón con cualquiera de los 5 estilos
- **THEN** su texto y su icono se leen con claridad sobre el color del botón

#### Scenario: Cambio de estilo en la partida
- **WHEN** el tablero se vacía y el juego pasa a otro estilo
- **THEN** el botón de pausa pasa a usar el color de botón del nuevo estilo
