# Spec Delta

## ADDED Requirements

### Requirement: Tamaño de las piezas en la bandeja
Las piezas de la bandeja SHALL mostrarse a unos dos tercios del tamaño de celda del tablero (entre el 60 % y el 70 %), siempre que quepan enteras en su hueco. Una pieza que a ese tamaño no quepa SHALL reducirse lo justo para caber. La bandeja SHALL caber en pantalla junto al tablero en proporciones 9:16 o más altas.

#### Scenario: Pieza pequeña en la bandeja
- **WHEN** la bandeja muestra un cuadrado de 2×2
- **THEN** cada celda de la pieza mide entre el 60 % y el 70 % de una celda del tablero

#### Scenario: Pieza que no cabe
- **WHEN** la bandeja muestra una línea de 5 en la partida de fantasía (con el hueco mágico)
- **THEN** la línea se ve entera dentro de su hueco, algo más pequeña que las demás piezas

#### Scenario: Pantalla 9:16
- **WHEN** se muestra la partida en una pantalla 9:16
- **THEN** la cabecera, la puntuación, el tablero y la bandeja caben sin solaparse
