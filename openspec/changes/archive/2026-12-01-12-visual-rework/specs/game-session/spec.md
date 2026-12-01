# Spec Delta

## MODIFIED Requirements

### Requirement: Pantalla de fin de partida
Al terminar la partida SHALL mostrarse sobre el tablero una tarjeta de fin de partida, que aparece con un fundido y un pequeño zoom, con un botón "Jugar otra vez" y un botón "Menú", cada uno con su icono (flecha circular y casa) y su texto. Mientras se muestra, no SHALL poder arrastrarse ninguna pieza.

#### Scenario: Jugar otra vez
- **WHEN** el jugador pulsa "Jugar otra vez" en la pantalla de fin de partida
- **THEN** empieza una partida nueva

#### Scenario: Piezas bloqueadas
- **WHEN** se muestra la pantalla de fin de partida y el jugador intenta arrastrar una pieza
- **THEN** la pieza no se mueve

#### Scenario: Botones con icono
- **WHEN** se muestra la pantalla de fin de partida
- **THEN** "Jugar otra vez" lleva una flecha circular y "Menú" una casa, dibujadas con el estilo actual
