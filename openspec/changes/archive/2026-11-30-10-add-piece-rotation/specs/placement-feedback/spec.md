# Spec Delta

## MODIFIED Requirements

### Requirement: Piezas que no caben atenuadas
Las piezas de la bandeja que no quepan en ninguna posición del tablero SHALL mostrarse atenuadas. En el modo con giro, una pieza solo SHALL atenuarse si no cabe en ninguna posición en ninguna de sus orientaciones. Siguen pudiendo arrastrarse.

#### Scenario: Pieza sin hueco
- **WHEN** el cuadrado 3x3 está en la bandeja y no hay ningún hueco de 3x3 libre
- **THEN** el cuadrado 3x3 se ve atenuado

#### Scenario: Vuelve a caber
- **WHEN** se eliminan líneas y la pieza atenuada vuelve a tener hueco
- **THEN** deja de verse atenuada

#### Scenario: Cabe solo girada
- **WHEN** en el modo con giro la línea de 4 vertical no cabe en el tablero pero sí cabría en horizontal
- **THEN** la pieza no se ve atenuada
